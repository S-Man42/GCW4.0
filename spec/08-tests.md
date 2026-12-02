# 08 · Tests

Status: Entwurf (Runde 4) · Datum: 2026-12-01 · Betrifft: Q2, Q3, Q5

## 0. Leitlinie

Tests sind **fallgetrieben**: Eingabe und Erwartung stehen nebeneinander, jeder Fall ist ein eigener
`test`/`testWidgets`. Die Tabellen sind typisiert (TEST-026). Bestehende `Map`-Tabellen müssen nicht
umgebaut werden; sie werden bei Gelegenheit umgestellt.

## 1. Ebenen

| ID | Regel | Bezug | Prüfweg |
|---|---|---|---|
| TEST-001 | Es MÜSSEN vier Ebenen existieren: Kern-Unit, Contract, Widget/Smoke, Architektur/Integration. | Q2, ADR-0009 | Review |
| TEST-002 | Jedes Tool MUSS einen Logiktest und mindestens eine Beispieleingabe (`examples`) haben; der GUI-Smoke läuft generisch über die Registry. | Q2 | `coverage_test.dart` |
| TEST-003 | Kern-Tests MÜSSEN mit `package:test` laufen und dürfen kein Flutter importieren. | Q3 | `imports_test.dart` |
| TEST-004 | Contract-Tests MÜSSEN dieselbe Eingabe gegen Kern, UI-Harnisch und REST prüfen. | Q2, P2 | `contract_test.dart` |

## 2. UI-Harnisch

| ID | Regel | Bezug | Prüfweg |
|---|---|---|---|
| TEST-005 | UI-Tests eines Tools MÜSSEN `pumpTool(tester, toolId, values: {...})` aus `test/support/pump.dart` nutzen, Rahmen-Tests `pumpApp`; eigene `MaterialApp`-Setups sind unzulässig. | Q2, D12, ADR-0042 | `field_renderer_test.dart` |
| TEST-006 | Ein generischer Test MUSS **jedes** Tool aus `toolEntries` öffnen und für jedes Feld sein Widget finden (Schlüssel `field.<id>`); ein neues Tool ist damit ohne eigenen Testcode abgedeckt. Logiktests nutzen `runOk`/`runErr` aus `test/support/run_tool.dart` (über `runValues`, inkl. Feldprüfung). | Q2, Q3, ADR-0042 | `field_renderer_test.dart`, `family_coords_test.dart` |
| TEST-007 | Erwartete Fehler MÜSSEN über den Fehlercode geprüft werden (`runErr(...).code`, im UI der übersetzte Text am Feld); Vergleiche auf Exception-Text sind unzulässig. | Q2, D12 | Review |
| TEST-008 | Ein Smoke-Test MUSS öffnen, Beispieleingabe setzen, Ergebnis/Fehler prüfen und auf Überlauf achten. | Q2 | `smoke_test.dart` |

## 3. Determinismus und Daten

| ID | Regel | Bezug | Prüfweg |
|---|---|---|---|
| TEST-009 | Der Standardlauf MUSS deterministisch in der Breite 360 dp (compact) und Textskala 1.0 laufen; `pumpTool` nutzt 360 × 1400, damit Tool-Seiten ohne Scrollen bedienbar sind. Die volle Matrix (2 Größen × 1.0/3.0) läuft nur in der CI. | Q2 | `test/support/pump.dart` |
| TEST-010 | Familien MÜSSEN parameterisiert über alle Mitglieder getestet werden. | T4, Q2 | `family_test.dart` |
| TEST-011 | Symboltabellen MÜSSEN auf ladbare ZIPs, Anzahl und Pflichtsymbole getestet werden. | T6 | `symbol_tables_test.dart` |
| TEST-012 | Golden-Tests sind nur für `ui_kit`-Bausteine Pflicht. | Q2 | `golden_test.dart` |

## 4. Struktur und Befehle

| ID | Regel | Bezug | Prüfweg |
|---|---|---|---|
| TEST-013 | Im Zielrepository SOLLEN Tool-Tests unter `test/tools/<kategorie>/<tool>/` liegen; der Prototyp legt sie flach in `test/` (wenige Tools, generischer Test je Tool, TEST-006). | Q2 | Review |
| TEST-014 | Ein Test darf nicht ohne Issue-Referenz deaktiviert werden. | Q2 | Review |
| TEST-015 | Vor jedem Merge MÜSSEN `dart format -l 120`, `dart analyze`/`flutter analyze` und `dart test`/`flutter test` grün sein. | Q3 | Befehl |
| TEST-016 | Architekturtests MÜSSEN Importregeln, Klassenlisten, Generat-Drift, Assets und `.gitignore` prüfen. | Q1, Q4 | `architecture_test.dart` |
| TEST-017 | Der generische Smoke-Test MUSS alle Tools über `examples` öffnen und Ergebnis/Fehler prüfen; Einzeltests ergänzen nur Sonderfälle. | Q2 | `smoke_test.dart` |
| TEST-018 | Jede Testdatei MUSS auf `_test.dart` enden und von `dart test`/`flutter test` gefunden werden. | Q3 | `test_layout_test.dart` |
| TEST-019 | Job-Tools MÜSSEN mit einem Stream-Test geprüft werden: Fortschritt, genau ein `JobDone`/`JobFailed`, Abbruch ohne Folgeereignisse und Zeitlimit. | Q2, ADR-0034 | `job_test.dart` |
| TEST-020 | UI-Tests MÜSSEN auf Englisch laufen; Logiktests MÜSSEN ohne Localizations/Locale auskommen. | Q2/Q3, ADR-0032 | `test_env_test.dart` |
| TEST-021 | Ein Job-Test MUSS `runJob` direkt konsumieren und Ereignisse sammeln; echte Wartezeiten über 50 ms je Fall sind unzulässig. | Q2, ADR-0034 | `job_test.dart` |
| TEST-022 | Widget-Tests für Jobs MÜSSEN einen `FakeJobRunner` mit `StreamController<JobEvent>` injizieren; echte Isolates sind im Widget-Test unzulässig. | Q2, ADR-0009/0034 | `job_ui_test.dart` |
| TEST-023 | `GcwJobArea` MUSS alle vier Anzeigezustände und den Abbruch testen; Goldens nur für `running` (mit/ohne `total`). | Q2, ADR-0034 | `golden_test.dart` |
| TEST-024 | Server-Job-Tests MÜSSEN `runJob` durch einen geskripteten Stream ersetzen und 202 → running → done, DELETE → cancelled, zweites DELETE → 409 prüfen. | P2, ADR-0034 | `api_job_test.dart` |
| TEST-025 | Der echte Isolate-Adapter MUSS genau einen Integrationstest mit Tag `isolate` haben (Nachtlauf), der Ereignisse und Abbruch belegt. | Q2, ADR-0034 | `isolate_runner_test.dart` |
| TEST-026 | **Neue oder inhaltlich geänderte** Falltabellen MÜSSEN typisiert sein (Record oder Klasse). Bestehende `Map`-Tabellen dürfen unverändert bleiben und werden nur bei Gelegenheit umgestellt; ein Massenumbau ist nicht gefordert. | Q3 | Review |
| TEST-027 | Jeder Tabelleneintrag MUSS ein eigener `test(...)`/`testWidgets(...)` sein; ein einzelner Test mit interner Schleife über alle Fälle ist unzulässig. | Q3 | `test_layout_test.dart` |
| TEST-028 | Der Testname MUSS Fall und Erwartung knapp nennen (z. B. `A+B -> 23`), nicht die ganze Eingabe serialisieren. | Q3 | Review |
| TEST-029 | Widget-Fälle SOLLEN `testWidgets(..., variant: ValueVariant<T>)` nutzen, damit Flutter je Variante Baum und Zustand zurücksetzt. | Q2 | Review |
| TEST-030 | Falltabellen über ~100 Zeilen SOLLEN als `*_cases.dart` neben dem Test liegen; diese Datei enthält Daten und Hilfsfunktionen, keine `expect`-Aufrufe. | Q3 | Review |
