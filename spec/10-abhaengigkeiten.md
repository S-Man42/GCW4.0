# 10 · Abhängigkeiten

Status: Entwurf (Runde 4) · Datum: 2026-12-01 · Betrifft: Q4

## 1. Auswahl und Versionen

| ID | Regel | Bezug | Prüfweg |
|---|---|---|---|
| DEP-001 | Bordmittel (SDK, dart.dev, flutter.dev, Google) MÜSSEN Vorrang haben. | Q4 | Review |
| DEP-002 | Eine neue Abhängigkeit MUSS gegen Maintainer, Pflege, Lizenz, transitive Last, Plattformen und Ersetzbarkeit geprüft werden. | Q4 | Review |
| DEP-003 | Reguläre Abhängigkeiten MÜSSEN Caret-Constraints (`^x.y.z`) nutzen; exakte Pins nur für `material_ui` und Git-Abhängigkeiten; `any` ist unzulässig. | Q4, ADR-0027 | `pubspec_test.dart` |
| DEP-004 | `pubspec.lock` MUSS eingecheckt sein und zur `pubspec.yaml` passen. | Q4, ADR-0027 | `pubspec_test.dart` |
| DEP-005 | Git-Abhängigkeiten MÜSSEN auf einen Commit gepinnt oder vendored sein. | Q4, ADR-0027 | `pubspec_test.dart` |
| DEP-006 | Ein Paket darf nur in einer Version vorkommen. | Q4 | `pubspec_test.dart` |

## 2. Kapselung

| ID | Regel | Bezug | Prüfweg |
|---|---|---|---|
| DEP-007 | Jedes Paket der Klasse **a** MUSS hinter einem Wrapper liegen. Klasse **b** (reines Dart) darf direkt genutzt werden, wenn es keine Plattform-/UI-Abhängigkeit hat; die Ausnahmen stehen in ADR-0011. | Q4 | `imports_test.dart` |
| DEP-008 | Klasse **a** (Plugin/Plattform) darf nur in `platform/` und `ui_kit/` stehen; Klasse **b** (reines Dart) auch in `core`. | Q4, ADR-0002 | `imports_test.dart` |
| DEP-009 | Ein Tool DARF NICHT direkt ein Paket der Klasse a importieren. | Q4 | `imports_test.dart` |
| DEP-010 | Jede Ausnahme trägt an der Importstelle `// EXCEPTION(<pkg>): <Grund>`. | Q4, ARC-9 | Lint/Review |
| DEP-011 | Die Lizenz MUSS mit GPLv3 vereinbar sein. | Q4 | Review |

## 3. Prüfung und Liste

| ID | Regel | Bezug | Prüfweg |
|---|---|---|---|
| DEP-012 | Ein Architekturtest MUSS `pubspec.lock` gegen die Klassenlisten prüfen. | Q4 | `pubspec_test.dart` |
| DEP-013 | Die Paketliste MUSS in `packages/DEPENDENCIES.md` geführt werden; ADR-0011 bleibt die Begründung. | Q4 | Review |
| DEP-014 | Die Pakete `provider`, `prefs`, `universal_html`, `cached_network_image` und `http_parser` MÜSSEN im Zielcode fehlen. | Q4, D2 | `pubspec_test.dart` |
| DEP-015 | `shelf` darf nur in `gcw_server` stehen, nie in der App. | Q4 | `pubspec_test.dart` |
| DEP-016 | CI und lokal MÜSSEN mit `dart pub get --enforce-lockfile` auflösen. | Q4, ADR-0027 | Pipeline-Lauf |
| DEP-017 | Die Lizenzliste MUSS aus `pubspec.lock` erzeugt werden (Name, Version, Quelle, Lizenz). | Q4, ADR-0027 | `license_report` |
| DEP-018 | Die App MUSS `package:material_ui/material_ui.dart` importieren; `package:flutter/material.dart` ist abgelöst. `deprecated_member_use` DARF NICHT global unterdrückt werden. | Q4, U1, UI-Spec R1, ADR-0041 | `flutter analyze` (0 Hinweise) |

## 4. Bekannte Risiken

| Paket | Risiko | Maßnahme |
|---|---|---|
| `r_scan` | letztes Release 2021, `has:error` | Wrapper, Fork auf Commit, Ersatz prüfen |
| `unrar_file` | letztes Release 2021, kein Publisher | Wrapper, vendoren oder Ersatz prüfen |
| `material_ui` | häufige Releases | exakt pinnen, ein Importpunkt |
| `flutter_midi_engine` | kleiner Publisher | Audio-Adapter, Capability |
| `code_text_field`, `flutter_dtmf` | eigene Forks | Commit pinnen, Wrapper |
