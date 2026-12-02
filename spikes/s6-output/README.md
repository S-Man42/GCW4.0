# S-6 · Schema und Ausgabe

Status: ausgeführt (2026-12-01) · Ergebnis: **bestanden**

## Frage

Lassen sich Eingabeschema, Ausführung und Ausgabe so modellieren, dass UI und REST dasselbe Ergebnis
verwenden und Fehler typisiert nach JSON abbildbar sind?

## Aufbau

Reines Dart-Paket mit `ToolField`/`ToolSchema`, `sealed ToolOutput` (`Text`, `Number`, `Coordinate`),
`Result`/`AppException`, drei Tools (ROT-13, Division, Fibonacci) und JSON-Roundtrip.

## Ergebnis

- `dart run bin/check.dart`: `output-contract-ok`.
- ROT-13: `HELLO` → `URYYB`, Text-JSON roundtrip.
- Division durch Null: `Err` mit `code = toolDivisionByZero`, Feld `b`, Problem-JSON.
- Division 1/4: `{"type":"number","value":0.25}`.
- Fibonacci Index 10: `55`.
- Schema-JSON enthält Feld `input`.

## Entscheidung

ADR-0020 bestätigt. `run()` + `ToolOutput` reichen für die drei Musterfälle; weitere Varianten
(Tabelle, Bytes, PainterScene) bleiben additiv.
