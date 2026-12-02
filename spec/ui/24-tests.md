# 24 · UI-Tests und Screenshots

Status: Entwurf (Runde 5.0) · Datum: 2026-12-01 · Betrifft: Q2, Q3

| ID | Regel | UI-Quelle | Prüfweg |
|---|---|---|---|
| UIX-TST-001 | UI-Tests MÜSSEN den Harnisch (`pumpTool`, `pumpApp`, `ToolHandle`) nutzen; eigene MaterialApp-Setups sind unzulässig. | 10 §4, TEST-005 | `harness_test.dart` |
| UIX-TST-002 | UI-Tests laufen auf Englisch; Logiktests ohne Locale/Localizations. | 10, TEST-020 | `test_env_test.dart` |
| UIX-TST-003 | Der Standardlauf nutzt 360 × 640 und Textskala 1.0; die volle Matrix läuft in CI. | 10 §3, TEST-009 | `test_env_test.dart` |
| UIX-TST-004 | Goldens sind für `ui_kit` und kritische Screens Pflicht, nicht für jede Tool-Seite. | 10 §1.2, TEST-012 | `golden_test.dart` |
| UIX-TST-005 | Jedes Tool MUSS eine Beispieleingabe und einen Smoke-Test über die Registry haben. | 10 §5, TEST-002/017 | `smoke_test.dart` |
| UIX-TST-006 | Fehler werden über den Fehlersammler (`h.errors`) geprüft, nicht über Textsuche. | 10 §4.4, TEST-007 | `harness_test.dart` |
| UIX-TST-007 | Adapter (Datei, Standort, Audio, Karte) MÜSSEN Fakes im Harnisch haben. | 10 §4.7 | `harness_test.dart` |
| UIX-TST-008 | Das Test-Schema (`ToolTestCase`) MUSS je Tool deklariert sein; fehlende Fälle brechen den Katalogtest. | 10 §5, TEST-002 | `coverage_test.dart` |
| UIX-TST-009 | Registry-, Vertrags- und Architekturtests MÜSSEN Teil des Standardlaufs sein. | 10 §7/8, TEST-016 | `architecture_test.dart` |
| UIX-TST-010 | Konzepttests für Tabs, Zwischenablage und Deeplinks MÜSSEN existieren. | 10 §9 | `flutter test` |
| UIX-TST-011 | Screenshots für das Handbuch MÜSSEN hell und dunkel erzeugt werden; die Umschaltung ist im HTML verfügbar. | 10, Handbuch | `render_screen_images` |
| UIX-TST-012 | Ein deaktivierter Test braucht eine Issue-Referenz; Flaky-Tests werden repariert. | 10, TEST-014 | Review |
| UIX-TST-013 | `GcwJobArea`-Tests MÜSSEN mit einem `FakeJobRunner` und gezieltem `pump()` laufen; echte Isolates und echte Wartezeiten sind unzulässig. | 10 §4, TEST-022 | `job_ui_test.dart` |
| UIX-TST-014 | Je `GcwJobArea`-Zustand MUSS ein Test existieren; Goldens nur für `running` mit und ohne `total`. | 10 §1.2, TEST-023 | `golden_test.dart` |
