/// Job-Verwaltung des Servers (ADR-0034, JOB-016–026).
///
/// Ein Job ist ein langes Tool, das im Hintergrund läuft. Der Client bekommt
/// sofort `202` mit einer Job-ID und fragt den Zustand später ab. Jobs leben
/// nur im Arbeitsspeicher (A-22); eine Datenbank wäre für die Anschauung zu viel.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:gcw_core/gcw_core.dart';

import 'config.dart';

/// `running` → `done` | `failed` | `cancelled` (JOB-018).
enum JobState { running, done, failed, cancelled }

/// Zustand eines Jobs. Wird nur von [JobRegistry] verändert.
final class Job {
  Job(this.id, this.entry);

  final String id;
  final ToolEntry entry;
  JobState state = JobState.running;
  int done = 0;
  int? total;
  ToolOutput? output;
  AppException? error;
  DateTime touched = DateTime.now();

  /// Über diese Subscription wird abgebrochen. Sie lebt so lange wie der Job;
  /// `cancel` und das Zeitlimit beenden sie.
  // ignore: cancel_subscriptions
  StreamSubscription<JobEvent>? _subscription;
}

/// Ergebnis von [JobRegistry.start]: entweder ein Job oder „zu viele“.
sealed class StartResult {}

final class Started extends StartResult {
  final Job job;
  Started(this.job);
}

final class TooManyJobs extends StartResult {}

/// Alle Jobs einer Server-Instanz. Kein globaler Zustand: Zwei Server im
/// selben Prozess (z. B. in Tests) teilen sich keine Jobs.
final class JobRegistry {
  JobRegistry(this._config);

  final ServerConfig _config;
  final Map<String, Job> _jobs = {};
  final Random _random = Random.secure(); // nicht vorhersagbare IDs

  Job? operator [](String id) => _jobs[id];

  /// Startet [entry] mit [values]. `RunContext.pause` gibt der Event-Loop
  /// Luft, damit `/health` auch während eines Jobs antwortet.
  StartResult start(
    ToolEntry entry,
    Map<String, Object?> values,
    RunContext ctx,
  ) {
    _prune();
    final running = _jobs.values.where((j) => j.state == JobState.running);
    if (running.length >= _config.maxConcurrentJobs) return TooManyJobs();

    final job = Job(_newId(), entry);
    _jobs[job.id] = job;
    job._subscription = entry
        .runValues(values, ctx)
        .listen(
          (event) => _apply(job, event),
          onError: (Object error) =>
              _fail(job, const AppException('error_internal')),
          cancelOnError: true,
        );
    // Sicherheitsnetz: Kein Job läuft ewig (JOB-024).
    Timer(_config.jobTimeout, () {
      if (job.state == JobState.running) {
        unawaited(job._subscription?.cancel());
        _fail(job, AppException.limit(kind: LimitKind.time));
      }
    });
    return Started(job);
  }

  /// Bricht einen laufenden Job ab; `false`, wenn er nicht mehr läuft.
  Future<bool> cancel(Job job) async {
    if (job.state != JobState.running) return false;
    await job._subscription?.cancel();
    job.state = JobState.cancelled;
    return true;
  }

  void _apply(Job job, JobEvent event) {
    job.touched = DateTime.now();
    switch (event) {
      case JobProgress(:final done, :final total):
        job
          ..done = done
          ..total = total;
      case JobPartial(:final output):
        job.output = output; // nur das letzte Teilergebnis (JOB-017)
      case JobDone(:final output):
        job
          ..output = output
          ..state = JobState.done;
      case JobFailed(:final error):
        _fail(job, error);
    }
  }

  void _fail(Job job, AppException error) {
    job
      ..error = error
      ..state = JobState.failed;
  }

  /// Entfernt beendete Jobs nach der TTL, damit der Speicher nicht wächst.
  void _prune() {
    final now = DateTime.now();
    _jobs.removeWhere(
      (_, job) =>
          job.state != JobState.running &&
          now.difference(job.touched) > _config.jobTtl,
    );
  }

  String _newId() => base64Url
      .encode(List<int>.generate(12, (_) => _random.nextInt(256)))
      .replaceAll('=', '');
}
