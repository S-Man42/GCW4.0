/// Steuerung eines Tool-Laufs (SRP, JOB-001…015).
///
/// Warum eigenes Objekt? Abo, „latest wins“, Abbruch und Zustand sind Logik,
/// keine Darstellung. Die Tool-Seite hört nur zu und rendert.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:gcw_core/gcw_core.dart';

import 'services.dart';

class JobController extends ChangeNotifier {
  JobController(this.services);

  final AppServices services;

  StreamSubscription<JobEvent>? _subscription;
  int _runId = 0;

  bool running = false;
  int done = 0;
  int? total;
  ToolOutput? output;
  AppException? error;

  Future<void> start(ToolEntry entry, Map<String, Object?> values) async {
    final runId = ++_runId;
    // Altes Abo beenden, ohne den neuen Lauf zu blockieren: Der runId-Waechter
    // verwirft verspaetete Ereignisse des alten Laufs (JOB-014).
    if (_subscription != null) unawaited(_subscription!.cancel());

    running = true;
    done = 0;
    total = null;
    output = null;
    error = null;
    notifyListeners();

    // Mini-Vereinfachung: feste Pause je 1.000 Schritte; der Web-Adapter
    // würde zeitbasiert yielden (JOB-010).
    final ctx = RunContext(
      pause: () => Future<void>.delayed(const Duration(milliseconds: 8)),
      assets: services.assets,
      catalogs: catalogs,
    );

    _subscription = entry
        .runValues(values, ctx)
        .listen(
          (event) {
            if (runId != _runId) return; // neuerer Lauf gewinnt (JOB-014)
            switch (event) {
              case JobProgress(:final done, :final total):
                this.done = done;
                this.total = total;
              case JobPartial(:final output):
                this.output = output;
              case JobDone(:final output):
                running = false;
                this.output = output;
              case JobFailed(:final error):
                running = false;
                this.error = error;
            }
            notifyListeners();
          },
          onDone: () {
            if (runId == _runId && running) {
              running = false;
              error = const AppException('error_internal');
              notifyListeners();
            }
          },
        );
  }

  /// Setzt die Anzeige zurück (z. B. Mitgliederwechsel).
  void reset() {
    running = false;
    done = 0;
    total = null;
    output = null;
    error = null;
    notifyListeners();
  }

  Future<void> cancel() async {
    await _subscription?.cancel();
    _subscription = null;
    running = false;
    done = 0;
    total = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
