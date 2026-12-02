# 65 · Server: derselbe Kern als REST-API
Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Entwurf (Neubau nach Review R4) · Datum: 2026-12-02 · Betrifft: P2, Q1, T1
Verbindlich: [`spec/09-build-server.md`](../../spec/09-build-server.md) (BUILD-006 bis BUILD-015, BUILD-022 bis BUILD-027), [`spec/15-jobs.md`](../../spec/15-jobs.md) (JOB-016 bis JOB-026), [`spec/06-fehler.md`](../../spec/06-fehler.md) (ERR-012, ERR-013), [ADR-0010](../../adr/ADR-0010-varianten-server.md), [ADR-0030](../../adr/ADR-0030-server-katalog.md), [ADR-0034](../../adr/ADR-0034-job-stream.md), [ADR-0042](../../adr/ADR-0042-feldmodell-tool-arten.md)

Dieses Kapitel zeigt, wie aus dem Kern von GC Wizard ohne Oberfläche ein Webdienst wird: Ein Programm nimmt eine
HTTP-Anfrage mit JSON entgegen, ruft **dieselbe** Tool-Funktion auf wie die App und schickt das Ergebnis als JSON
zurück. Du lernst die Endpunkte, das Format der Anfragen und Antworten, die Abbildung von Fehlern auf HTTP-Statuscodes,
wie das OpenAPI-Dokument aus den Feldbeschreibungen entsteht, wie lange Tools als Job laufen und wie der Server ohne
globalen Zustand gebaut ist. Du kannst den Server starten, mit `Invoke-RestMethod` und `curl` ausprobieren und
verstehst, warum ein neues Tool keine Zeile im Server braucht (Szenario 11). Der Kern steht in
[Kapitel 12](12-tool-modell.md), Jobs in [Kapitel 45](45-jobs.md), Fehler in [Kapitel 40](40-fehler.md), Tests in
[Kapitel 60](60-tests.md).

## 1. Wozu ein Server, und warum geht das überhaupt?
Die Anforderung [P2](../../anforderungen.md) lautet: Es soll eine Variante ohne Oberfläche geben, die per REST Logik
aufruft und JSON liefert. **REST** heißt hier nur: Man spricht den Dienst über normale HTTP-Adressen und
HTTP-Methoden (`GET`, `POST`, `DELETE`) an. **JSON** ist das Textformat, in dem Daten ausgetauscht werden,
zum Beispiel `{"input": "Hello"}`.

Der Bestand kann das kaum. Sein `gcw_server` erreicht fünf Tools über handgeschriebene Mapper und importiert eine
Datei mit Flutter-Oberflächen-Importen ([`bestand.md`](../../bestand.md), P2). Der Neubau macht es anders: Der Kern
`gcw_core` ist reines Dart ohne Flutter ([Kapitel 10](10-architektur.md)), und **jedes** Tool ist über denselben Einstieg
`ToolEntry.runValues` aufrufbar. Der Server muss also nichts über einzelne Tools wissen. Er ist ein dünner Adapter, der
HTTP in einen Aufruf von `runValues` übersetzt und das Ergebnis zurück in JSON.

```mermaid
%% caption: Der Server als Adapter. Er hängt nur vom Kern ab, nie von der App oder von Flutter.
flowchart TB
  C["Client: curl, Skript, Browser"] --> S["gcw_server: HTTP und JSON"]
  S --> K["gcw_core: toolEntries und runValues"]
  A["gcw_app: Flutter-Oberfläche"] --> K
  K --> L["Tool-Logik: run.dart je Ordner"]
```

Dass der Server wirklich ohne Flutter auskommt, ist durch einen Test belegt: `packages/gcw_server/test/architecture_test.dart`
liest alle Dateien unter `lib/` und verlangt, dass keine `package:flutter`, `package:material_ui` oder
`package:gcw_app` importiert ([BUILD-006](../../spec/09-build-server.md)). Das Server-Paket hat genau eine
Abhängigkeit, den Kern:

```yaml
# packages/gcw_server/pubspec.yaml
dependencies:
  gcw_core:
    path: ../gcw_core
dev_dependencies:
  test: ^1.25.0
```

Es gibt kein Paket wie `shelf`. Der Prototyp nutzt nur `dart:io` ([DEP-015](../../spec/10-abhaengigkeiten.md) verbietet
`shelf` in der App, im Server wäre es erlaubt, aber nicht nötig). Weniger Abhängigkeiten sind weniger Pflege
([Kapitel 75](75-abhaengigkeiten.md)).

## 2. Aufbau: je Rolle eine Datei, kein globaler Zustand
Der Server besteht aus sechs kleinen Dateien. Jede hat eine Aufgabe ([BUILD-027](../../spec/09-build-server.md)):

| Datei | Aufgabe |
|---|---|
| [`bin/server.dart`](../../prototype/packages/gcw_server/bin/server.dart) | Einstiegspunkt: Port aus der Umgebung lesen, Server starten, Hinweis ausgeben. |
| [`lib/server.dart`](../../prototype/packages/gcw_server/lib/server.dart) | `startServer` und `GcwApi`: Port binden, Route wählen, Tool aufrufen. |
| [`lib/src/config.dart`](../../prototype/packages/gcw_server/lib/src/config.dart) | `ServerConfig`: Asset-Ordner, Job-Limit, Zeitlimits. |
| [`lib/src/jobs.dart`](../../prototype/packages/gcw_server/lib/src/jobs.dart) | `JobRegistry`: lange Tools im Hintergrund, Status, Abbruch. |
| [`lib/src/json.dart`](../../prototype/packages/gcw_server/lib/src/json.dart) | Ausgabe und Fehler in JSON; die **einzige** Stelle, die einen Fehler einem HTTP-Status zuordnet. |
| [`lib/src/openapi.dart`](../../prototype/packages/gcw_server/lib/src/openapi.dart) | OpenAPI-Dokument aus den Tool-Definitionen. |

(Dazu kommt `lib/file_asset_source.dart`, der Dateisystem-Adapter für Assets, siehe Abschnitt 8.)

Die Verdrahtung ist **eine** Kette ohne globale Variablen: `ServerConfig` (Einstellungen) wird an `GcwApi` (die Routen)
übergeben, und `GcwApi` baut seine eigene `JobRegistry`. Zwei Server im selben Prozess, etwa in Tests, teilen sich
deshalb keine Jobs. Das ist die Composition Root des Servers ([ARCH-007](../../spec/18-architekturqualitaet.md)):

```dart
// packages/gcw_server/lib/server.dart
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
```

`HttpServer.bind` öffnet den Port, `listen` ruft für jede Anfrage `api.handle` auf. `port: 0` lässt das
Betriebssystem einen freien Port wählen; die Tests nutzen das. Beachte `config.host`: Der Standard ist `127.0.0.1`, der Server
lauscht also nur auf dem eigenen Rechner und ist aus dem Netz nicht erreichbar. Wer `HOST` setzt, öffnet ihn bewusst. Der Standard ist Absicht, denn
Authentifizierung und Ratenbegrenzung sind nicht Teil des Auftrags, der Server darf **nicht öffentlich** betrieben werden
([BUILD-014](../../spec/09-build-server.md)).

### Das Klassendiagramm
```mermaid
%% caption: Die Klassen des Servers. GcwApi hält ServerConfig und JobRegistry, json.dart und openapi.dart sind reine Funktionen.
classDiagram
  class ServerConfig {
    +String host
    +String logLevel
    +String assetRoot
    +int maxConcurrentJobs
    +Duration jobTtl
    +Duration syncTimeout
    +Duration jobTimeout
  }
  class GcwApi {
    +handle(HttpRequest)
  }
  class JobRegistry {
    +start(entry, values, ctx)
    +cancel(job)
  }
  class Job {
    +String id
    +JobState state
    +int done
  }
  class FileAssetSource {
    +loadString(path)
  }
  GcwApi --> ServerConfig
  GcwApi --> JobRegistry
  GcwApi --> FileAssetSource
  JobRegistry --> Job
```

## 3. Endpunkte
Die Routen stehen in der Methode `GcwApi.handle` als Pattern-`switch`. Das ist ein Dart-3-Merkmal: Ein `switch`
kann auf **Muster** prüfen. Hier wird ein Record aus HTTP-Methode und Pfadsegmenten verglichen. Ein Pfadsegment
ist ein Teil der Adresse zwischen den Schrägstrichen: `/tools/divide` hat die Segmente `['tools', 'divide']`.

```dart
// packages/gcw_server/lib/server.dart (in GcwApi.handle)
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
    // ...
  default:
    writeProblem(response, HttpStatus.notFound, 'not_found', request.uri.path);
}
```

`final id` in einem Muster **bindet** den Pfadteil an eine Variable `id`. `['tools', final id, 'jobs']` passt nur
auf genau drei Segmente. Jede Route ist eine Zeile, es gibt keine Router-Bibliothek und keine Tool-spezifische
Zeile. Der `default`-Zweig am Ende ist hier richtig, denn die Menge möglicher Pfade ist offen (die Regel
[ARCH-015](../../spec/18-architekturqualitaet.md) verbietet `default` nur bei `switch` über `sealed`-Typen).

| Methode und Pfad | Zweck | Erfolg |
|---|---|---|
| `GET /health` | Lebt der Server? | 200 `{"status":"ok"}` |
| `GET /tools` | Liste der exponierten Tools | 200 `{"tools":[...]}` |
| `GET /tools/<id>` | Kurzbeschreibung eines Tools (`id`, `titleKey`, `category`, `codec`, `longRunning`) | 200 |
| `POST /tools/<id>` | Kurzes Tool ausführen | 200 mit Ausgabe |
| `POST /tools/<id>/jobs` | Langes Tool als Job starten | 202 mit Job |
| `GET /jobs/<id>` | Zustand eines Jobs | 200 |
| `DELETE /jobs/<id>` | Job abbrechen | 200, wenn er lief, sonst 409 |
| `GET /openapi.json` | Beschreibung der ganzen Schnittstelle | 200 |

Das entspricht [BUILD-007](../../spec/09-build-server.md). Welche Tools erreichbar sind, bestimmt allein die
Definition: `ToolDefinition.server` ist `exposed` (Standard) oder `omitted`. Ein `omitted`-Tool ist **nicht Teil der
API**. Ruft jemand es direkt auf, antwortet der Server mit 404 wie bei einem unbekannten Tool, nicht mit 501
([BUILD-011](../../spec/09-build-server.md), [ADR-0030](../../adr/ADR-0030-server-katalog.md)). Das erledigt
`_find`, das nur exponierte Tools findet:

```dart
// packages/gcw_server/lib/server.dart
ToolEntry _find(String id) {
  for (final entry in toolEntries) {
    if (entry.id == id && entry.definition.server == ServerExposure.exposed) {
      return entry;
    }
  }
  throw _ApiProblem(HttpStatus.notFound, 'unknown_tool', id);
}
```

## 4. Anfrage und Antwort
### 4.1 Der flache JSON-Body
Der Body einer `POST`-Anfrage ist ein **flaches JSON-Objekt**: Jeder Schlüssel ist die ID eines Feldes
(`FieldSpec.id`), jeder Wert ist der Rohwert. Es gibt keine Verschachtelung wie `{"fields": {...}}`. Die Schlüssel sind
dieselben, die auch App, Tabs und Deeplinks verwenden ([Kapitel 13](13-feldmodell.md)). Reservierte Schlüssel sind
`member` (Familienmitglied), `mode` (`encode` oder `decode` bei Codecs), `format` und `subtype` (Koordinaten).

```json
{"input": "Hello", "mode": "encode"}
```

Der Server liest den Body, aber **prüft ihn nicht selbst**. Er prüft nur, ob es ein JSON-Objekt ist (sonst 400). Die
Feldprüfung (Typ, Bereich, bekannter Schlüssel, Pflichtfeld) macht der Kern in `runValues`, für App und Server
gleich, und meldet Fehler als 422 ([TOOL-041](../../spec/02-tool.md), [ADR-0042](../../adr/ADR-0042-feldmodell-tool-arten.md)).
Dadurch kann der Server nicht von der App abweichen. Ein leerer Body zählt als `{}`.

### 4.2 Antworten
Ein Erfolg ist ein JSON-Objekt mit `type` und `value`. Die `switch`-Ausdrücke in `json.dart` laufen über die `sealed`-Klasse
`ToolOutput`; eine neue Ausgabeart ohne JSON-Abbildung kompiliert nicht:

```dart
// packages/gcw_server/lib/src/json.dart (gekürzt)
Map<String, Object?> outputJson(ToolOutput output) => {
  'type': outputType(output),
  'value': switch (output) {
    TextOutput(:final value) => value,
    NumberOutput(:final value) => value,
    // Tabelle: Spaltenköpfe bleiben Textschlüssel (der Client übersetzt).
    TableOutput(:final columnKeys, :final rows) => {'columns': columnKeys, 'rows': rows},
    SectionsOutput(:final sections) => [
      for (final s in sections) {'label': s.labelKey, 'output': outputJson(s.output)},
    ],
  },
};

String outputType(ToolOutput output) => switch (output) {
  TextOutput() => 'text',
  NumberOutput() => 'number',
  TableOutput() => 'table',
  SectionsOutput() => 'sections',
};

/// Beispiel je Ausgabeart, damit `openapi.dart` die Varianten aufzählen kann.
final List<ToolOutput> outputSamples = [
  const TextOutput(''),
  const NumberOutput(0),
  TableOutput(const [], const []),
  const SectionsOutput([]),
];

// outputValueSchema: je Art ein Schema (string, number, {columns, rows},
// Liste aus {label, output}); vollständig in json.dart.
```

`outputSamples` ist `final` statt `const`: Der Konstruktor von `TableOutput` prüft per `assert`, dass jede Zeile so viele Zellen wie Spalten hat, und ist deshalb nicht `const`.

Ein Aufruf von ROT-13 zeigt beide neuen Arten auf einmal ([Kapitel 07, Abschnitt 7.1](07-ui-tool-seite.md)). `SectionsOutput` ruft `outputJson` für jeden Abschnitt erneut auf, darum steckt in jedem Abschnitt wieder ein vollständiges `{type, value}`. Gekürzte Antwort auf `POST /tools/rotation_rot13` mit `{"input": "Hello"}`:

```json
{"type": "sections", "value": [
  {"label": "result", "output": {"type": "text", "value": "Uryyb"}},
  {"label": "rotation_rot13.all_rotations", "output": {"type": "table", "value": {
    "columns": ["rotation_rot13.col_shift", "rotation_rot13.col_text"],
    "rows": [["0", "Hello"], ["1", "Ifmmp"]]}}}
]}
```

Die Zeilenliste ist hier nach zwei von 26 Zeilen gekürzt. Labels und Spaltenköpfe sind Textschlüssel; ein Client übersetzt sie selbst oder zeigt sie roh.

`outputType`, `outputSamples` und `outputValueSchema` sind **eine Quelle** für die Antwort und das OpenAPI-Dokument
([BUILD-015](../../spec/09-build-server.md)): `openapi.dart` zählt `outputSamples` auf und baut daraus je Art ein Schema.
Eine neue `ToolOutput`-Art kompiliert erst, wenn sie in den `switch`-Ausdrücken steht. Der Test „jede Ausgabeart steht genau einmal im OpenAPI (BUILD-015)“ in `api_test.dart` prüft, dass alle vier Arten im Schema stehen; ein zweiter Test prüft die ROT-13-Antwort mit Abschnitten und Tabelle.

| Aufruf | Antwort |
|---|---|
| `POST /tools/rotation_rot13` mit `{"input":"abc"}` | `200` `{"type":"text","value":"nop"}` |
| `POST /tools/number_sequences` mit `{"member":"fibonacci","query":"nth","index":10}` | `200` `{"type":"number","value":55}` |
| `POST /tools/unit_converter` mit `{"category":"temperature","value":0,"from":"celsius","to":"kelvin"}` | `200` `{"type":"number","value":273.15}` |

Die Werte der letzten beiden Zeilen stammen aus den Tests `family_coords_test.dart` und `api_test.dart`. Die Spezifikation
sieht darüber hinaus Tabellen, Koordinaten, Listen und Bytes als Ausgabe vor
([BUILD-009](../../spec/09-build-server.md)); der Prototyp kennt nur Text und Zahl.

### 4.3 Fehler als `application/problem+json`
Ein Fehler ist ein JSON-Objekt nach dem Standard „Problem Details“ (RFC 9457) mit dem Medientyp
`application/problem+json`. Die Datei `json.dart` ist die **einzige** Stelle, die weiß, wie eine `AppException`
zu einem HTTP-Status wird. Der Kern kennt kein HTTP ([ERR-012](../../spec/06-fehler.md)):

```dart
// packages/gcw_server/lib/src/json.dart
int statusFor(AppException error) => switch (error.kind) {
  ErrorKind.input => HttpStatus.unprocessableEntity,
  ErrorKind.capability => HttpStatus.badRequest,
  ErrorKind.io => HttpStatus.badGateway,
  ErrorKind.limit => HttpStatus.gatewayTimeout,
  ErrorKind.internal => HttpStatus.internalServerError,
};

Map<String, Object?> problemJson(AppException error) => {
  'type': 'about:blank',
  'title': error.code,
  'code': error.code,
  'kind': error.kind.name,
  if (error.limitKind != null) 'limit': error.limitKind!.name,
  if (error.fields.isNotEmpty) 'fields': error.fields,
};
```

| `ErrorKind` | HTTP-Status | Beispiel |
|---|---|---|
| `input` | 422 Unprocessable Content | Division durch 0, falscher Feldtyp, unbekanntes Feld |
| `capability` | 400 | Gerät kann etwas nicht (im Server selten) |
| `io` | 502 | fehlendes Asset |
| `limit` | 504 | Zeitlimit eines kurzen Tools |
| `internal` | 500 | Programmfehler |

Dazu kommen Fehler des **Protokolls**, die nicht aus einem Tool stammen und mit `writeProblem` entstehen:

| Status | `code` | Ursache |
|---|---|---|
| 400 | `invalid_json` | Body ist kein JSON-Objekt |
| 404 | `unknown_tool`, `unknown_job`, `not_found` | ID oder Pfad unbekannt, auch für `omitted`-Tools |
| 409 | `use_job_endpoint` | langes Tool wurde synchron aufgerufen |
| 409 | `not_a_job_tool` | kurzes Tool wurde als Job gestartet |
| 409 | `not_running` | `DELETE` auf einen Job, der nicht mehr läuft |
| 429 | `too_many_jobs` | Job-Limit erreicht (Header `Retry-After: 5`) |
| 500 | `error_internal` | unerwartete Ausnahme, **ohne** Stacktrace und ohne Text der Ausnahme |

Ein Beispiel für `POST /tools/divide` mit `{"numerator":1,"denominator":0}`, Status 422:

```json
{
  "type": "about:blank",
  "title": "error_divide_by_zero",
  "code": "error_divide_by_zero",
  "kind": "input",
  "fields": { "field": "denominator" }
}
```

Der Client bekommt also denselben `code`, den die App in der Oberfläche an das Feld `denominator` hängt
([Kapitel 40](40-fehler.md)). Texte liefert der Server **nicht**: Ergebnisdaten bleiben unübersetzt, der `code` ist der
Schlüssel für eine Übersetzung auf Clientseite. Die fehlenden Details zur Ausnahme sind Absicht: Ein Stacktrace
verrät Interna, deshalb fängt `handle` am Rand zum Netz alles ab und meldet nur `error_internal`
([ERR-013](../../spec/06-fehler.md)):

```dart
// packages/gcw_server/lib/server.dart (Ende von GcwApi.handle)
} on _ApiProblem catch (p) {
  writeProblem(response, p.status, p.code, p.detail);
} on Object {
  // Bewusst breit (Grenze zum Netz): Kein Fehler darf den Prozess beenden
  // oder Interna verraten – 500 ohne Stacktrace (ERR-013).
  writeJson(response, HttpStatus.internalServerError, { /* error_internal */ });
}
```

Merke: Dieses `catch` über alles ist an dieser einen Stelle richtig, weil hier die Grenze zum Netz liegt. In der Logik
des Kerns wäre es verboten ([Kapitel 40](40-fehler.md)).

### 4.4 Der Ablauf eines Aufrufs
```mermaid
%% caption: REST-Aufruf eines kurzen Tools. Der Server prüft nur das JSON, die Feldprüfung und die Rechnung macht der Kern.
sequenceDiagram
  participant C as Client
  participant H as GcwApi.handle
  participant F as _find
  participant R as ToolEntry.runValues
  participant J as json.dart
  C->>H: POST /tools/divide mit JSON
  H->>F: Tool zur ID suchen
  F-->>H: ToolEntry oder 404
  H->>H: Body lesen, kein JSON-Objekt gibt 400
  H->>R: runValues(Werte, RunContext)
  R->>R: validateValues, create, run
  R-->>H: JobDone oder JobFailed
  H->>J: outputJson oder problemJson mit statusFor
  J-->>C: 200 JSON oder 422 problem+json
```

## 5. Kurze Tools: synchron mit Zeitlimit
Ein kurzes Tool antwortet direkt auf die Anfrage. `_runSync` lässt `runValues` laufen und wartet auf das erste
Ereignis, das ein Ende ist (`JobDone` oder `JobFailed`). Ein Zeitlimit von standardmäßig 10 Sekunden schützt vor
Tools, die hängen ([BUILD-012](../../spec/09-build-server.md)); es endet mit 504:

```dart
// packages/gcw_server/lib/server.dart (Ausschnitt aus _runSync)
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
```

Der `switch` über die `sealed`-Klasse `JobEvent` kommt ohne `default` aus. Ein langes Tool darf **nicht** im Request
laufen: Ruft jemand `POST /tools/slow_counter` auf, kommt 409 `use_job_endpoint`
([JOB-016](../../spec/15-jobs.md)).

## 6. Lange Tools: Jobs
Ein langes Tool (`longRunning: true`) rechnet vielleicht Minuten. Die Anfrage soll nicht so lange offen bleiben. Darum
gibt es ein Zwei-Schritt-Muster: Der Client startet einen **Job** und bekommt sofort `202 Accepted` mit einer Job-ID.
Danach fragt er den Zustand ab (`GET /jobs/<id>`) oder bricht ab (`DELETE /jobs/<id>`). Streaming per SSE ist
ausdrücklich nicht vorgesehen ([BUILD-012](../../spec/09-build-server.md)). Die Tool-Seite der Jobs
(`JobTool`, `Stream<JobEvent>`) erklärt [Kapitel 45](45-jobs.md); hier geht es um die Verwaltung im Server.

```mermaid
%% caption: Zustände eines Jobs im Server. Ein beendeter Job bleibt bis zum Ablauf der TTL abrufbar.
stateDiagram-v2
  [*] --> running
  running --> done: JobDone
  running --> failed: JobFailed oder Zeitlimit
  running --> cancelled: DELETE
  done --> [*]
  failed --> [*]
  cancelled --> [*]
```

Die `JobRegistry` hält alle Jobs **im Arbeitsspeicher**. Beim Neustart sind sie weg; eine Datenbank wäre für die
Anschauung zu viel (Annahme A-22). `start` prüft zuerst das Limit gleichzeitiger Jobs (Standard 2), legt dann den
`Job` an und abonniert den Strom von `runValues`. Der Abbruch ist genau das Kündigen dieses Abonnements
(`subscription.cancel()`), das Tool selbst braucht dafür keinen Code ([JOB-008](../../spec/15-jobs.md)):

```dart
// packages/gcw_server/lib/src/jobs.dart
StartResult start(ToolEntry entry, Map<String, Object?> values, RunContext ctx) {
  _prune();
  final running = _jobs.values.where((j) => j.state == JobState.running);
  if (running.length >= _config.maxConcurrentJobs) return TooManyJobs();
  final job = Job(_newId(), entry);
  _jobs[job.id] = job;
  job._subscription = entry
      .runValues(values, ctx)
      .listen(
        (event) => _apply(job, event),
        onError: (Object error) => _fail(job, const AppException('error_internal')),
        cancelOnError: true,
      );
  // Sicherheitsnetz: Kein Job läuft ewig (JOB-024).
  Timer(_config.jobTimeout, () { /* ... bricht ab und meldet limit/time */ });
  return Started(job);
}

/// Bricht einen laufenden Job ab; `false`, wenn er nicht mehr läuft.
Future<bool> cancel(Job job) async {
  if (job.state != JobState.running) return false;
  await job._subscription?.cancel();
  job.state = JobState.cancelled;
  return true;
}
```

`StartResult` ist selbst eine `sealed`-Klasse mit den Fällen `Started` und `TooManyJobs`. Die Route wertet sie mit
einem `switch` ohne `default` aus: `Started` ergibt `202`, `TooManyJobs` ergibt `429` mit `Retry-After: 5`. Die
Job-ID erzeugt `Random.secure()`, damit sie nicht erratbar ist. Beendete Jobs entfernt `_prune` nach der TTL
(Standard 10 Minuten), damit der Speicher nicht wächst. Nach 10 Minuten (`jobTimeout`, JOB-026) bricht ein Sicherheitsnetz den
Job ab und meldet ihn als `failed` mit einem Limit-Fehler.

Die JSON-Darstellung eines Jobs zeigt Zustand und Fortschritt, und je nach Zustand die Ausgabe oder das Problem:

```json
{ "id": "…", "state": "running", "done": 1200000, "total": null }
```

Beim Start kommt zusätzlich `"statusUrl": "/jobs/<id>"` hinzu. Der zweite `DELETE` auf denselben Job liefert 409
`not_running`, der Zustand bleibt unverändert ([TEST-024](../../spec/08-tests.md)).

## 7. OpenAPI aus den Feldbeschreibungen

!wide[proto](proto-server-openapi "GET /openapi.json im Browser: Pfad /tools/coordinate_format mit Feldern, Formatliste aus dem Erweiterungspunkt und Startwert")
OpenAPI ist ein Standardformat, das eine HTTP-Schnittstelle maschinenlesbar beschreibt. Werkzeuge können daraus
Dokumentation oder Client-Code erzeugen. `GET /openapi.json` liefert das Dokument. Es ist **nicht handgeschrieben**,
sondern entsteht in `openapi.dart` aus denselben Daten, die auch App und Tests nutzen
([BUILD-008, BUILD-015, BUILD-026](../../spec/09-build-server.md)): ein Eintrag je exponiertem Tool, das Eingabe-Schema
aus den `FieldSpec`s, das Ausgabe-Schema aus `ToolOutput` und die Fehlerantworten.

```dart
// packages/gcw_server/lib/src/openapi.dart
Map<String, Object?> fieldSchema(FieldSpec field) => {
  ...switch (field.kind) {
    TextFieldKind() || CoordinateFieldKind() => {'type': 'string'},
    IntegerFieldKind(:final min, :final max) => {
      'type': 'integer',
      'minimum': ?min,
      'maximum': ?max,
    },
    DecimalFieldKind() => {'type': 'number'},
    FlagFieldKind() => {'type': 'boolean'},
    ChoiceFieldKind(:final options) => _enum([for (final o in options) o.id]),
    MultiFieldKind(:final options) => {
      'type': 'array',
      'items': _enum([for (final o in options) o.id]),
    },
    UnitFieldKind(:final category) => _enum([ /* alle Einheiten der Kategorie */ ]),
    AlphabetFieldKind() => _enum([for (final a in alphabets) a.key]),
  },
  'default': ?field.defaultValue,
};
```

Der `switch` läuft über die `sealed`-Klasse `FieldKind`. Wer eine neue Feldart einführt, bekommt hier einen
Compilerfehler, bis das Schema für sie festgelegt ist. Das `?min` ist ein Dart-Sprachmittel („null-aware element“): Der
Eintrag wird nur in die Map aufgenommen, wenn der Wert nicht `null` ist. `Pflicht` sind genau die Felder ohne
`defaultValue` ([TOOL-043](../../spec/02-tool.md)). Das Eingabe-Schema setzt `additionalProperties: false`, spiegelt also
die Regel, dass unbekannte Schlüssel ein Fehler sind ([TOOL-041](../../spec/02-tool.md)). Jede Tool-Route nennt ihre Fehlerantworten als `problem+json`
(`400` und `422`, bei kurzen Tools zusätzlich `504`, bei Jobs `429`); lange Tools erscheinen nur unter `/tools/<id>/jobs` und dazu
`/jobs/{id}`. Dass das stimmt, prüft der Test `OpenAPI beschreibt Eingabe, Ausgabe, Fehler und Jobs` in `api_test.dart`.

Konsequenz für dich: Ein neues Tool mit Feldern erscheint **ohne weitere Arbeit** korrekt in der Beschreibung. Wer ein
Feld umbenennt, ändert damit automatisch die Schnittstelle.

## 8. Konfiguration
`ServerConfig` bündelt alles, was ein Betreiber ändern will. Die Standardwerte stehen im `const`-Konstruktor, die
Umgebung liefert `ServerConfig.fromEnvironment()`:

```dart
// packages/gcw_server/lib/src/config.dart (gekürzt)
factory ServerConfig.fromEnvironment([Map<String, String>? environment]) {
  final env = environment ?? Platform.environment;
  const defaults = ServerConfig();
  final timeout = int.tryParse(env['GCW_TIMEOUT_MS'] ?? '');
  return ServerConfig(
    host: env['HOST'] ?? defaults.host,
    assetRoot: env['GCW_ASSET_ROOT'] ?? defaults.assetRoot,
    maxConcurrentJobs:
        int.tryParse(env['GCW_JOB_MAX'] ?? '') ?? defaults.maxConcurrentJobs,
    syncTimeout: timeout == null ? defaults.syncTimeout : Duration(milliseconds: timeout),
    logLevel: env['GCW_LOG_LEVEL'] ?? defaults.logLevel,
  );
}
```

Ein `factory`-Konstruktor darf vor der Rückgabe rechnen, hier Umgebungsvariablen lesen. Fehlt eine Variable,
gilt der Standard. Der optionale Parameter `environment` erlaubt Tests, eine Map statt der echten Umgebung zu übergeben (so liest `api_test.dart` `HOST`).
Tests bauen auch direkt eine eigene `ServerConfig` (etwa mit kurzen Zeitlimits), ohne die Umgebung zu verändern.

| Einstellung | Wie | Standard |
|---|---|---|
| Port | Umgebungsvariable `PORT`, gelesen in `bin/server.dart` | 8080 |
| Adresse | `HOST` | `127.0.0.1` |
| Asset-Ordner | `GCW_ASSET_ROOT` | `packages/gcw_core` (relativ zum Arbeitsverzeichnis) |
| gleichzeitige Jobs | `GCW_JOB_MAX` | 2 |
| Zeitlimit kurzes Tool | `GCW_TIMEOUT_MS` (Millisekunden), sonst `syncTimeout` | 10 Sekunden |
| Protokollstufe | `GCW_LOG_LEVEL` wird gelesen, **ohne Wirkung** (der Prototyp protokolliert nichts) | `info` |
| Lebensdauer beendeter Jobs | `GCW_JOB_TTL_MS` (`jobTtl`) | 10 Minuten |
| Zeitlimit Job | `GCW_JOB_TIMEOUT_MS` (`jobTimeout`) | 10 Minuten |

Weil der Standard-Asset-Ordner relativ ist, startest du den Server aus dem Ordner `refactoring/arc/prototype`. Tools mit
Assets, zum Beispiel `flag_lookup`, lesen dann `packages/gcw_core/lib/tools/symbols/flag_lookup/assets/flags.json` über den
Dateisystem-Adapter `FileAssetSource`. Der Kern kennt nur den Port `AssetSource`; die App liefert dafür `rootBundle`, der
Server das Dateisystem ([T6](../../anforderungen.md), [ARCH-005](../../spec/18-architekturqualitaet.md)).

## 9. Ausprobieren (Szenario 11)
Alle Befehle laufen im Ordner `refactoring/arc/prototype`, nachdem du `./tool/setup.ps1` ausgeführt hast
([Kapitel 90](90-build-pipeline.md)).

**Server starten:**

```powershell
dart run packages/gcw_server/bin/server.dart
# Ausgabe: GCW Prototyp-Server läuft auf http://127.0.0.1:8080  (Beenden mit Strg+C)
```

Anderer Port:

```powershell
$env:PORT = 9090
dart run packages/gcw_server/bin/server.dart
```

**Mit `Invoke-RestMethod`** (PowerShell, in einem zweiten Fenster). Die Befehle stammen aus [`HOWTO.md`](../../prototype/HOWTO.md) des Prototyps:

```powershell
# Gesundheit und Tool-Liste
Invoke-RestMethod http://127.0.0.1:8080/health
Invoke-RestMethod http://127.0.0.1:8080/tools

# Kurzes Tool: ROT-13
Invoke-RestMethod -Method Post -ContentType 'application/json' `
  -Body '{"input":"Hello"}' http://127.0.0.1:8080/tools/rotation_rot13

# Fehlerpfad: Division durch 0 (HTTP 422)
Invoke-RestMethod -Method Post -ContentType 'application/json' `
  -Body '{"numerator":1,"denominator":0}' http://127.0.0.1:8080/tools/divide
```

`Invoke-RestMethod` löst bei einem HTTP-Fehler eine Ausnahme aus. Den Statuscode und den Body holst du so:

```powershell
try {
  Invoke-RestMethod -Method Post -ContentType 'application/json' `
    -Body '{"numerator":1,"denominator":0}' http://127.0.0.1:8080/tools/divide
} catch {
  $_.Exception.Response.StatusCode.value__   # 422
}
```

**Einen Job starten, beobachten, abbrechen** (aus [`HOWTO.md`](../../prototype/HOWTO.md)):

```powershell
$job = Invoke-RestMethod -Method Post -ContentType 'application/json' `
  -Body '{"limit":5000000}' http://127.0.0.1:8080/tools/slow_counter/jobs
$job                                                         # 202, id, state running
Invoke-RestMethod "http://127.0.0.1:8080/jobs/$($job.id)"    # done und total
Invoke-RestMethod -Method Delete "http://127.0.0.1:8080/jobs/$($job.id)"   # abbrechen
Invoke-RestMethod -Method Delete "http://127.0.0.1:8080/jobs/$($job.id)"   # 409, nicht mehr aktiv
```

**Mit `curl`.** Unter Windows PowerShell ist `curl` ein Alias für `Invoke-WebRequest`; rufe deshalb `curl.exe` auf.
Das Anführungszeichen-Problem von PowerShell umgehst du, indem du den Body über die Standardeingabe schickst. Diese
curl-Befehle sind aus dem Server-Code abgeleitet und im Prototyp nicht als Skript hinterlegt:

```powershell
'{"input":"Hello"}' | curl.exe -s -X POST -H "Content-Type: application/json" --data-binary "@-" http://127.0.0.1:8080/tools/rotation_rot13
curl.exe -s http://127.0.0.1:8080/openapi.json
```

In einer Bash- oder Zsh-Shell geht es kürzer:

```bash
curl -s -X POST -H 'Content-Type: application/json' -d '{"input":"Hello"}' http://127.0.0.1:8080/tools/rotation_rot13
curl -s -i -X POST -H 'Content-Type: application/json' -d '{"numerator":1,"denominator":0}' http://127.0.0.1:8080/tools/divide
```

Der zweite Aufruf mit `-i` zeigt die Kopfzeilen, darunter `content-type: application/problem+json` und den Status
422. Probiere auch Fehler aus: `{ ` als Body ergibt 400 `invalid_json`, `{"input":"abc","extra":1}` ergibt 422
`error_field_unknown`, `{"numerator":"eins","denominator":2}` ergibt 422 `error_field_type`.

**Als eigenständige Datei.** Der Server braucht kein Flutter, deshalb lässt er sich zu einem Programm übersetzen
(Beleg für P2, aus [`HOWTO.md`](../../prototype/HOWTO.md) und `.woodpecker.yml`):

```powershell
dart compile exe packages/gcw_server/bin/server.dart -o build/server.exe
.\build\server.exe
```

### Was für ein neues Tool zu tun ist
Nichts. Lege den Tool-Ordner an, lasse den Generator laufen, und das Tool ist unter `/tools/<id>` erreichbar, steht in
`GET /tools` und im OpenAPI-Dokument. Das ist Szenario 11. Willst du es **nicht** anbieten, setzt du in der
`ToolDefinition` `server: ServerExposure.omitted` (Symboltabellen, Karte und Painter sind standardmäßig `omitted`,
[COMP-020](../../spec/11-spezialkomponenten.md)). Der Server selbst enthält keine Tool-spezifische Zeile
([BUILD-027](../../spec/09-build-server.md)).

## 10. Tests des Servers
`packages/gcw_server/test/api_test.dart` startet den echten Server mit `startServer(port: 0)` und spricht ihn über
HTTP an. Der Test prüft also JSON, Statuscodes und Job-Zustände, nicht nur eine Funktion. Ein Auszug:

```dart
// packages/gcw_server/test/api_test.dart
test('Fehlerpfad: Division durch Null → 422 + problem+json', () async {
  final response = await _call('POST', '/tools/divide', {
    'numerator': 1,
    'denominator': 0,
  });
  expect(response['httpStatus'], 422);
  expect(response['code'], 'error_divide_by_zero');
  expect(response['kind'], 'input');
});
```

Die Datei prüft außerdem: Liste der exponierten Tools (die Erwartung wird aus `toolEntries` abgeleitet, damit ein neues
Tool die Pipeline nicht rot macht), 404 für unbekannte Tools, 409 für ein langes Tool ohne Job-Endpunkt, den Ablauf
202 → Zustand → Abbruch → 409, strenge Eingaben (Kommazahl als Index, unbekanntes Feld, unbekannter Decoder) und den
Inhalt von OpenAPI. Das Muster, Tests ohne Prozessstart und ohne festen Port, steht in [Kapitel 60](60-tests.md).

## 11. Abweichungen zwischen Spezifikation und Prototyp
Bei Widerspruch gilt die Spezifikation. Der Prototyp ist ein Beleg, kein vollständiger Server.

| Punkt | Spezifikation | Prototyp |
|---|---|---|
| Konfiguration ([BUILD-013](../../spec/09-build-server.md)) | `HOST`, `PORT`, `GCW_TIMEOUT_MS`, `GCW_LOG_LEVEL`, `GCW_ASSET_ROOT`, `GCW_JOB_MAX`, `GCW_JOB_TTL_MS`, `GCW_JOB_TIMEOUT_MS` | gelesen werden `HOST`, `PORT`, `GCW_TIMEOUT_MS`, `GCW_ASSET_ROOT`, `GCW_JOB_MAX` und `GCW_LOG_LEVEL` (ohne Wirkung); `GCW_JOB_TTL_MS` und `GCW_JOB_TIMEOUT_MS` fehlen, beide Zeitlimits nur über den Konstruktor |
| Ausgabeschema ([BUILD-009](../../spec/09-build-server.md)) | Text, Zahl, Tabelle, Koordinate, Liste, Bytes | nur Text und Zahl |
| `GET /tools/<id>` ([ADR-0010](../../adr/ADR-0010-varianten-server.md)) | ADR: Ein-/Ausgabeschema je Tool | Kurzbeschreibung; das Schema steht im OpenAPI-Dokument |
| Body-Form (ADR-0010) | ADR: `{"fields": {...}, "mode": ...}` | flacher Body ([ADR-0042](../../adr/ADR-0042-feldmodell-tool-arten.md)); das ADR ist hier überholt |
| Jobs (ADR-0010) | ADR: „keine Jobs/Streaming“ | Jobs über [ADR-0034](../../adr/ADR-0034-job-stream.md); das ADR-0010 ist überholt |
| Binary ([CI-020](../../spec/14-build-pipeline.md)) | Binary bauen **und ausführen** | `dart compile exe` in der Pipeline, ohne Ausführung (siehe [Kapitel 90](90-build-pipeline.md)) |

## 12. Häufige Fehler
| Fehler | Richtig |
|---|---|
| Der Server wird aus einem anderen Ordner gestartet, `flag_lookup` meldet 502. | Aus `refactoring/arc/prototype` starten oder `GCW_ASSET_ROOT` setzen. |
| Der Body ist verschachtelt (`{"fields": {...}}`). | Flaches Objekt, Schlüssel sind Feld-IDs. |
| Ein langes Tool wird mit `POST /tools/<id>` aufgerufen. | `POST /tools/<id>/jobs`, dann `GET /jobs/<id>`. |
| Der Server wird im Netz erreichbar gemacht. | Nicht öffentlich betreiben ([BUILD-014](../../spec/09-build-server.md)). Der Prototyp bindet standardmäßig an `127.0.0.1` (`HOST` ändert das). |
| In `GcwApi` wird eine Zeile für ein bestimmtes Tool ergänzt. | Nie. Die Definition steuert alles ([BUILD-027](../../spec/09-build-server.md)). |
| Ein Fehler wird mit dem Text der Ausnahme beantwortet. | Nur `code`, `kind`, `fields` ([ERR-013](../../spec/06-fehler.md)). |

## 13. Verweise
Kern und Tool-Arten: [Kapitel 12](12-tool-modell.md). Felder und Schlüssel: [Kapitel 13](13-feldmodell.md). Generator:
[Kapitel 15](15-generator.md). Jobs: [Kapitel 45](45-jobs.md). Fehler: [Kapitel 40](40-fehler.md). Anforderung:
[P2](../../anforderungen.md).
