# Spike S-10 – Job-Stream, Isolate-Adapter, Server-Jobs

Hinweis: KI-unterstützter Entwurf, nicht reviewt

**Frage:** Trägt ein Job-Modell aus **einem Stream typisierter Ereignisse** (statt `JobSink` +
`CancellationToken` + `SendPort`-Rohdaten) in App und Server – inklusive Fortschritt, Abbruch und
responsivem Server? (U3, Q2, P2, ADR-0024/0034)

**Code:** Reines Dart-Paket ohne Abhängigkeiten.

- `lib/core/job.dart`: `sealed JobEvent` (`JobProgress(done, total, phase)`, `JobDone(result)`,
  `JobFailed(code, message)`), `RunContext.pause()` (VM/Server No-op, Web Makrotask-Yield),
  `runJob(input, ctx)` als `async*` mit CPU-Schleife und Fortschritt alle 1.000 Schritte.
- `lib/core/isolate_runner.dart`: ~60-Zeilen-Adapter, der `runJob` per `Isolate.spawn` startet, die
  Ereignisse in den Hauptisolate spiegelt und `cancel()` auf `Isolate.kill` abbildet.
- `bin/server.dart`: `dart:io`-Server mit `POST /jobs` (202 + Status-URL), `GET /jobs/<id>`,
  `DELETE /jobs/<id>`, `GET /health`; jeder Job läuft im Isolate, Zustand im RAM.

**Ergebnis (2026-12-01, Dart 3.14.0):**

```
core:    21 Ereignisse, JobDone(2858); Abbruch nach 2 Ereignissen in 4 ms
isolate: 21 Ereignisse, JobDone(2858); Abbruch in 2 ms
server:  POST /jobs → 202 id=job_1
         GET /jobs (läuft) → {"state":"running","done":5452000,"total":80000000}
         /health während des Jobs → 200 in 3 ms
         DELETE → {"state":"cancelled"}; danach keine weiteren Fortschritte
         DELETE auf fertigen Job → 409 {"error":"not_running"}, Zustand bleibt "done"
```

**Ergebnis in 3 Zeilen:** Fortschritt, Teilergebnis und Ergebnis passen in **einen** `Stream<JobEvent>`;
Abbruch ist strukturell (`subscription.cancel()`), ohne Token, ohne `throwIfCancelled`, und stoppt
Generator bzw. Isolate in 2–4 ms. Derselbe Vertrag funktioniert im Server: ein Job läuft isoliert,
`/health` antwortet in 3 ms, `DELETE` bricht ab, ein fertiger Job bleibt „done“ (409 statt Zustands-
überschreibung). Auf Web entfällt das Isolate; dort ist `ctx.pause()` der Makrotask-Yield.

**Entscheidung:** ADR-0034 „Job-Stream“ ersetzt den `JobSink`/`CancellationToken`-Teil von ADR-0024.
Kurze Tools bleiben `Result<ToolOutput> run(model)`; lange Tools liefern `Stream<JobEvent>`;
der Server bekommt für `longRunning`-Tools den Job-Endpunkt (202/GET/DELETE/409).

**Grenze:** Kein Web-Lauf gemessen (dort kein Isolate); kein SSE-Streaming; Job-Speicher ist RAM und
überlebt keinen Neustart; `Isolate.kill` ist hart (kein `finally` im Isolate).
