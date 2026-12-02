# S-4 · Generator-Mechanik und Laufzeit

Status: ausgeführt (2026-12-01) · Ergebnis: **bestanden**

## Frage

Kann ein Generator 1.200 Tool-Ordner ohne dynamische Imports finden, deren Definitionen ausführen und
daraus eine Registry erzeugen – deterministisch und in vertretbarer Zeit?

## Aufbau

1.200 Ordner `tools/t0001…t1200`, je mit einer Top-Level-Konstante `toolDefinition`.
`tool/gen.dart` scannt die Ordner, schreibt eine Bootstrap-Datei mit 1.200 Imports, führt sie über
`dart run` aus, liest JSON und schreibt `lib/generated/tool_entries.g.dart`.
`--check` erzeugt erneut und vergleicht.

## Ergebnis

- Erstlauf (inkl. Bootstrap-Kompilierung): **3,1 s** auf dieser Maschine.
- `--check`: `OK 1200`, identische Ausgabe.
- Kein `package:analyzer`, keine Mirrors, keine dynamischen Imports.

## Entscheidung

ADR-0021 (Bootstrap-Mechanik, ein Generator-Einstieg) bestätigt. Die Laufzeit bleibt deutlich unter
dem Abbruchkriterium von 30 s. Bei 1.182 echten Definitionen mit Logik ist mit mehr Zeit zu rechnen;
die Mechanik selbst trägt.
