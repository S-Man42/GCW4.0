# 15 · Lang laufende Tools (Jobs)

Status: Entwurf (Runde 5.1) · Datum: 2026-12-01 · Betrifft: U3, Q2, P2

Ein Tool rechnet entweder **kurz** (`run`, reine Funktion) oder **lang** (`runJob`, Stream). Beides
geht durch denselben Runner; nach außen ist jedes Tool ein `Stream<JobEvent>`.

| ID | Regel | Rückverweis | Prüfweg |
|---|---|---|---|
| JOB-001 | Ein Tool MUSS entweder `FutureOr<Result<ToolOutput>> run(M model, RunContext ctx)` oder `Stream<JobEvent> runJob(M model, RunContext ctx)` implementieren, nie beides. Beide Formen erhalten denselben `RunContext`. | U3, ADR-0034 | `tool_contract_test.dart` |
| JOB-002 | Der Tool-Runner MUSS jedes Tool als `Stream<JobEvent>` ausliefern; bei `run` ist das genau ein `JobDone`. | U3, ADR-0034 | `runner_test.dart` |
| JOB-003 | `JobEvent` MUSS `sealed` sein und die Varianten `JobProgress`, `JobPartial`, `JobDone`, `JobFailed` haben; weitere Varianten brauchen einen ADR. | Q2, ADR-0034 | `job_event_test.dart` |
| JOB-004 | `JobProgress` MUSS `done` (int) und `total` (int?) führen; `total == null` bedeutet unbestimmt. Ein Prozentwert (`double`) ist unzulässig. | U3, ADR-0034 | `job_event_test.dart` |
| JOB-005 | Fortschritt SOLL etwa alle 1.000 Arbeitsschritte gemeldet werden; feiner als 100 ist unzulässig, gröber als 10.000 unbrauchbar. Ein Arbeitsschritt ist eine Iteration der äußeren Schleife. | Q2, S-10 | Review, `job_perf_test.dart` |
| JOB-006 | Ein Job MUSS mit genau einem `JobDone` **oder** `JobFailed` enden; danach dürfen keine Ereignisse folgen. | Q1, ADR-0034 | `job_stream_test.dart` |
| JOB-007 | `RunContext` DARF nur `assets` und `pause()` enthalten; Locale, UI, Isolate, Zeit und Zufall sind unzulässig. | P2, ADR-0024/0034 | `imports_test.dart` |
| JOB-008 | Abbruch MUSS durch `StreamSubscription.cancel()` erfolgen; ein `CancellationToken`, `throwIfCancelled()` oder `checkpoint()` ist unzulässig. | U3, ADR-0034 | `job_cancel_test.dart` |
| JOB-009 | Nach `cancel()` DARF der Job keine Ereignisse mehr liefern; auf VM/Server MUSS das Isolate beendet sein (im Web: keine weiteren Ereignisse). | U3, S-10 | `job_cancel_test.dart` |
| JOB-010 | `ctx.pause()` MUSS auf VM und Server ein No-op sein; im Web MUSS der Adapter nur dann wirklich yielden, wenn seit dem letzten Yield mindestens 8 ms Rechenzeit vergangen sind (zeitbasiert, nicht je N Schritte). | P4, ADR-0034, S-10 (Web ungemessen) | `job_web_test.dart` |
| JOB-011 | Die App MUSS `runJob` in einem Isolate ausführen und die Ereignisse als Stream spiegeln; das Tool DARF kein Isolate starten. | U3, P2 | `isolate_runner_test.dart` |
| JOB-012 | Die UI MUSS **eine** `GcwJobArea` **inline im Ergebnisbereich** verwenden (kein modaler Dialog); tool-eigene Fortschrittsanzeigen sind unzulässig. | U1, Q2, UI ERR-87 | Review, `job_ui_test.dart` |
| JOB-013 | `GcwJobArea` MUSS den Fortschritt als `LinearProgressIndicator` zeigen (determiniert bei `total`, sonst unbestimmt) und die Zustände `idle`, `running`, `done`, `failed` darstellen; Abbruch führt zurück auf `idle`. | U3, UI ERR-83/88, UI-021 | `golden_test.dart` |
| JOB-014 | Ändert sich eine Eingabe während des Laufs, MUSS neu gestartet werden; nur der **neueste** Lauf DARF Ergebnis und Zustand schreiben. `GcwJobArea` DARF NICHT navigieren und Abbruch ist kein Fehler. | U3, UI ERR-82, Q-01 | `job_ui_test.dart`, Review |
| JOB-015 | Ein Tab-Wechsel MUSS das Abonnement kündigen und den Job abbrechen; Eingaben bleiben. | U3, NAV-011 | `tabs_test.dart` |
| JOB-016 | Ein Tool mit `longRunning: true` MUSS im Server über den Job-Endpunkt laufen; ein synchroner Aufruf ist unzulässig. `runJob` ohne `longRunning` wird vom Server bis `JobDone` innerhalb `GCW_TIMEOUT_MS` konsumiert. | P2, ADR-0034 | `api_test.dart` |
| JOB-017 | `POST /tools/<id>/jobs` MUSS `202` mit `id` und `statusUrl` liefern; `GET /jobs/<id>` Zustand, `done`, `total`, das letzte `JobPartial` und bei Abschluss das Ergebnis. | P2 | `api_test.dart` |
| JOB-018 | `DELETE /jobs/<id>` MUSS einen laufenden Job abbrechen (`cancelled`); auf einem beendeten Job MUSS `409` kommen, der Zustand bleibt. | P2, S-10 | `api_test.dart` |
| JOB-019 | Die Job-Registry MUSS begrenzt sein (Standard: 2 gleichzeitige Jobs, Aufbewahrung 10 min, RAM); Job-IDs MÜSSEN zufällig sein, nicht fortlaufend. | P2, A-22 | `job_limit_test.dart` |
| JOB-020 | `GCWAsyncExecuter`, `JobSink`, `CancellationToken`, `PROGRESS`/`PROGRESS_COUNT` und `webProgress` DÜRFEN im Neubau nicht vorkommen. | T4, ADR-0034 | `forbidden_api_test.dart` |
| JOB-021 | Ein Lauf MUSS nach 30 s abgebrochen werden (App, ui:ERR-82), sofern `ToolDefinition.timeLimit` nichts anderes deklariert. Abbruch führt die UI zurück auf `idle`; das Zeitlimit endet als `JobFailed(AppException.limit(kind: time))`. | U3, ADR-0034 | `job_timeout_test.dart` |
| JOB-022 | `runJob` MUSS ein unveränderliches Snapshot-Modell erhalten; Assets MUSS der Host vor dem Start laden oder den Messenger initialisieren, nie das Tool selbst. | P2, Q1 | `isolate_runner_test.dart` |
| JOB-023 | Ein Isolate-Fehler oder `onExit` ohne Abschluss MUSS `JobFailed(InternalException)` auslösen und im `ErrorCenter` landen (`handled: true`). | Q1, ADR-0034 | `isolate_error_test.dart` |
| JOB-024 | Ein dritter gleichzeitiger Job MUSS `429` mit `Retry-After` liefern (keine Warteschlange); die maximale Server-Laufzeit ist `GCW_JOB_TIMEOUT_MS`. | P2, A-22 | `job_limit_test.dart` |
| JOB-025 | Ein abgelaufener oder unbekannter Job MUSS `404` liefern; `failed` wird als `{"state":"failed","problem":{…}}` (problem+json) ausgegeben. | P2 | `api_test.dart` |
| JOB-026 | Server-Jobs MÜSSEN über `GCW_JOB_MAX`, `GCW_JOB_TTL_MS` und `GCW_JOB_TIMEOUT_MS` konfigurierbar sein (Defaults 2, 600000, 600000). | P2, ADR-0034 | `config_test.dart` |
