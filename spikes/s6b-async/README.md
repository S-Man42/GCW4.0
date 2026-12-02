# Spike S-6b – Async `run`, Fortschritt, Abbruch, Timeout

Hinweis: KI-unterstützter Entwurf, nicht reviewt

**Frage:** Trägt der Vertrag aus ADR-0024 (`Future`-`run`, `JobSink`, `CancellationToken`, Timeout) ohne
Flutter, in der VM und damit auch im Server? (Q3, P2, ADR-0024)

**Code:** Reines Dart-Paket ohne Abhängigkeiten. `RunContext` mit `JobSink.onProgress`,
`checkpoint()`, `CancellationToken.throwIfCancelled()` und optionalem `timeout`; ein Dummy-Tool mit 10
Schritten, das Fortschritt meldet und an Checkpoints abbricht. Prüfungen: Summe, 10 Fortschrittswerte,
Abbruch nach dem 3. Schritt, Timeout über `Future.timeout`.

**Ergebnis (2026-12-01, Dart 3.14.0):**

```
dart pub get   → Got dependencies
dart run bin/check.dart → async-job-ok
```

**Ergebnis in 3 Zeilen:** Normale Ausführung, Fortschritt (10 Werte, letzter 1.0), Abbruch über den
Token und Timeout funktionieren in reinem Dart ohne Flutter. `checkpoint()` ist der einzige Punkt, an
dem die Logik die Kontrolle abgibt; damit bleiben Tools kooperativ abbrechbar.

**Entscheidung:** ADR-0024 bestätigt. Der Timeout wird **außerhalb** der Logik durchgesetzt
(`Future.timeout` im Aufrufer, HTTP-504 im Server); die Logik kennt nur `cancel`. Kein neuer ADR.

**Offen (Runde 6):** Web-Verhalten von `checkpoint()` und die 504-Abbildung im Prototyp-Server.
