/// GUI-loser REST-Server des Prototyps (P2, ADR-0010, ADR-0030, ADR-0034).
///
/// Warum gibt es ihn?
/// - Er belegt P2: dieselbe Tool-Logik läuft ohne Flutter und liefert JSON.
/// - Er belegt ADR-0030: nur `exposed`-Tools sind erreichbar; `omitted` → 404.
/// - Er belegt ADR-0034: lange Tools laufen als Job (202 + Status + Abbruch).
///
/// Aufbau – eine Datei je Aufgabe:
///
/// | Datei              | Aufgabe                                       |
/// |--------------------|-----------------------------------------------|
/// | `server.dart`      | Port binden, Route wählen (diese Datei)       |
/// | `src/config.dart`  | Ports, Limits, Asset-Ordner                   |
/// | `src/jobs.dart`    | lange Tools im Hintergrund                    |
/// | `src/json.dart`    | Ausgabe/Fehler → JSON und HTTP-Status         |
/// | `src/openapi.dart` | Schnittstellenbeschreibung aus den Definitionen |
///
/// Der Server hat **keine Tool-spezifische Zeile**: Er kennt Tools nur über
/// `toolEntries` und ruft immer `ToolEntry.runValues` auf – wie die App.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/all_tools.dart';

import 'file_asset_source.dart';
import 'src/config.dart';
import 'src/jobs.dart';
import 'src/json.dart';
import 'src/openapi.dart';

export 'src/config.dart' show ServerConfig;

/// Startet den Server. `port: 0` lässt das Betriebssystem einen freien Port
/// wählen (praktisch für Tests).
Future<HttpServer> startServer({
  int port = 8080,
  ServerConfig config = const ServerConfig(),
}) async {
  final server = await HttpServer.bind(config.host, port);
  final api = GcwApi(config);
  // `listen` verarbeitet jede Anfrage asynchron; ein langer Job blockiert nicht.
  server.listen(api.handle);
  return server;
}

/// Die REST-Schnittstelle. Eine Instanz je Server, kein globaler Zustand.
final class GcwApi {
  GcwApi(this._config)
    : _jobs = JobRegistry(_config),
      _assets = FileAssetSource(_config.assetRoot);

  final ServerConfig _config;
  final JobRegistry _jobs;
  final AssetSource _assets;

  /// Verteilt eine Anfrage auf die Route. Fehler werden hier zentral zu JSON.
  Future<void> handle(HttpRequest request) async {
    final response = request.response;
    try {
      // Dart-3-Pattern über (Methode, Pfadsegmente): jede Route eine Zeile.
      switch ((request.method, request.uri.pathSegments)) {
        case ('GET', ['health']):
          writeJson(response, HttpStatus.ok, {'status': 'ok'});
        case ('GET', ['openapi.json']):
          writeJson(response, HttpStatus.ok, openApi(_exposed));
        case ('GET', ['tools']):
          writeJson(response, HttpStatus.ok, {
            'tools': [for (final tool in _exposed) _summary(tool)],
          });
        case ('GET', ['tools', final id]):
          writeJson(response, HttpStatus.ok, _summary(_find(id).definition));
        case ('POST', ['tools', final id]):
          await _runSync(request, _find(id));
        case ('POST', ['tools', final id, 'jobs']):
          await _startJob(request, _find(id));
        case ('GET', ['jobs', final id]):
          writeJson(response, HttpStatus.ok, jobJson(_job(id)));
        case ('DELETE', ['jobs', final id]):
          final job = _job(id);
          if (await _jobs.cancel(job)) {
            writeJson(response, HttpStatus.ok, jobJson(job));
          } else {
            writeProblem(response, HttpStatus.conflict, 'not_running', id);
          }
        default:
          writeProblem(
            response,
            HttpStatus.notFound,
            'not_found',
            request.uri.path,
          );
      }
    } on _ApiProblem catch (p) {
      writeProblem(response, p.status, p.code, p.detail);
    } on Object {
      // Bewusst breit (Grenze zum Netz): Kein Fehler darf den Prozess beenden
      // oder Interna verraten – 500 ohne Stacktrace (ERR-013).
      writeJson(response, HttpStatus.internalServerError, {
        'type': 'about:blank',
        'title': 'error_internal',
        'code': 'error_internal',
      });
    }
  }

  Iterable<ToolDefinition> get _exposed => toolEntries
      .map((e) => e.definition)
      .where((d) => d.server == ServerExposure.exposed);

  Map<String, Object?> _summary(ToolDefinition tool) => {
    'id': tool.id,
    'titleKey': tool.titleKey,
    'category': tool.category,
    'codec': tool.codec,
    'longRunning': tool.longRunning,
  };

  /// Sucht ein exponiertes Tool; sonst 404 (auch für `omitted`, ADR-0030).
  ToolEntry _find(String id) {
    for (final entry in toolEntries) {
      if (entry.id == id && entry.definition.server == ServerExposure.exposed) {
        return entry;
      }
    }
    throw _ApiProblem(HttpStatus.notFound, 'unknown_tool', id);
  }

  Job _job(String id) =>
      _jobs[id] ?? (throw _ApiProblem(HttpStatus.notFound, 'unknown_job', id));

  /// Kurzes Tool: ausführen und auf `JobDone`/`JobFailed` warten.
  Future<void> _runSync(HttpRequest request, ToolEntry entry) async {
    if (entry.definition.longRunning) {
      // Lange Tools dürfen nicht im Request laufen (JOB-016).
      throw _ApiProblem(HttpStatus.conflict, 'use_job_endpoint', entry.id);
    }
    final values = await _readBody(request);
    final ctx = RunContext(assets: _assets, catalogs: catalogs);
    try {
      final event = await entry
          .runValues(values, ctx)
          .where((e) => e is JobDone || e is JobFailed)
          .first
          .timeout(_config.syncTimeout);
      switch (event) {
        case JobDone(:final output):
          writeJson(request.response, HttpStatus.ok, outputJson(output));
        case JobFailed(:final error):
          writeJson(request.response, statusFor(error), problemJson(error));
        case JobProgress() || JobPartial():
          break; // durch `where` ausgeschlossen
      }
    } on TimeoutException {
      final error = AppException.limit(kind: LimitKind.time);
      writeJson(request.response, statusFor(error), problemJson(error));
    }
  }

  /// Langes Tool: Job starten und sofort `202` antworten (JOB-017).
  Future<void> _startJob(HttpRequest request, ToolEntry entry) async {
    if (!entry.definition.longRunning) {
      throw _ApiProblem(HttpStatus.conflict, 'not_a_job_tool', entry.id);
    }
    final values = await _readBody(request);
    // Im Server darf `pause()` wirklich warten, damit `/health` antwortet.
    final ctx = RunContext(
      pause: () => Future<void>.delayed(Duration.zero),
      assets: _assets,
      catalogs: catalogs,
    );
    switch (_jobs.start(entry, values, ctx)) {
      case Started(:final job):
        writeJson(request.response, HttpStatus.accepted, {
          ...jobJson(job),
          'statusUrl': '/jobs/${job.id}',
        });
      case TooManyJobs():
        request.response.headers.set('Retry-After', '5');
        throw _ApiProblem(
          HttpStatus.tooManyRequests,
          'too_many_jobs',
          entry.id,
        );
    }
  }

  /// Liest den JSON-Body als Werte-Map; ein leerer Body ist `{}`.
  /// Die Feldprüfung macht der Kern (422), hier nur „ist es ein JSON-Objekt?“ (400).
  Future<Map<String, Object?>> _readBody(HttpRequest request) async {
    final raw = await utf8.decoder.bind(request).join();
    if (raw.trim().isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, Object?>) return decoded;
    } on FormatException {
      // fällt durch zu 400
    }
    throw const _ApiProblem(HttpStatus.badRequest, 'invalid_json', 'body');
  }
}

/// Protokollfehler mit HTTP-Status; `handle` macht daraus problem+json.
final class _ApiProblem implements Exception {
  final int status;
  final String code;
  final String detail;
  const _ApiProblem(this.status, this.code, this.detail);
}
