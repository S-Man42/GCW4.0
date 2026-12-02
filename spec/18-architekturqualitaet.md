# 18 · Architekturqualität (Clean Architecture, SOLID)

Status: Entwurf (Runde 6.4) · Datum: 2026-12-01 · Betrifft: alle (Leitplanken 5.8)

Diese Regeln machen die Qualitätsziele prüfbar. Erklärt werden sie im Handbuchkapitel
[`70-architektur-qualitaet.md`](../handbuch/src/70-architektur-qualitaet.md); hier stehen nur die Pflichten.

## 1. Schichten und Abhängigkeiten

| ID | Regel | Rückverweis | Prüfweg |
|---|---|---|---|
| ARCH-001 | Abhängigkeiten MÜSSEN nur nach innen zeigen: `gcw_app`/`gcw_server` → `gcw_core`; der Kern kennt weder App noch Server. | ARC-001, ADR-0002 | `architecture_test.dart` |
| ARCH-002 | Der Kern DARF NICHT `package:flutter`, `dart:ui`, `material_ui` oder App-/Server-Pakete importieren. | P2, Q3 | `architecture_test.dart` |
| ARCH-003 | Der Server DARF NICHT von der App oder Flutter abhängen. | P2 | `architecture_test.dart` |
| ARCH-004 | Ein neues Tool MUSS ohne Änderung an App, Server oder zentralen Listen nutzbar sein (Generator). | T1, T2 | `generated_test.dart` |

## 2. Ports und Adapter

| ID | Regel | Rückverweis | Prüfweg |
|---|---|---|---|
| ARCH-005 | Jede I/O-Fähigkeit (Assets, Speicher, Secrets, Dateien, Standort, Audio, Karte) MUSS im Kern als **schmale Schnittstelle** (Port) definiert sein. | 5.8, Q4 | Review |
| ARCH-006 | Die Umsetzung (Adapter) liegt in `gcw_app`/`gcw_server`; der Kern importiert keine Plattform-API. | Q4, P2 | `imports_test.dart` |
| ARCH-007 | Die Verdrahtung MUSS in **einer Composition Root** (`main.dart`/Server-Start) erfolgen; Widgets erzeugen keine Stores/Clients. | 5.8 | Review, `services_test.dart` |

## 3. SOLID

| ID | Regel | Rückverweis | Prüfweg |
|---|---|---|---|
| ARCH-008 | **SRP:** Jede Datei hat eine Verantwortung; eine Tool-Seite MUSS nur zusammensetzen, nicht Feldarten, Job und Verlauf selbst implementieren. | 5.8 | Review |
| ARCH-009 | **OCP:** Neue Tools, Formate, Folgen, Decoder und Symboltabellen MÜSSEN per Eintrag entstehen, nicht per Änderung zentraler Fallunterscheidungen. | T1, T4, ADR-0036 | `forbidden_api_test.dart` |
| ARCH-010 | **LSP:** Jede Implementierung eines Ports MUSS den Vertrag einhalten (gleiche Fehler, gleiche Semantik); Abweichungen sind Vertragsfehler. | 5.8 | Contract-Tests |
| ARCH-011 | **ISP:** Schnittstellen bleiben klein (typisch ≤ 5 Methoden); Sammel-Interfaces sind unzulässig. | 5.8 | Review |
| ARCH-012 | **DIP:** Fachliche Logik und Widgets hängen von Abstraktionen ab, nicht von konkreten Stores, Plugins oder Uhren. | 5.8 | Review, `services_test.dart` |

## 4. Nachvollziehbarkeit

| ID | Regel | Rückverweis | Prüfweg |
|---|---|---|---|
| ARCH-013 | Uhr, Zufall und ID-Erzeugung MÜSSEN injizierbar sein; `DateTime.now()`/`Random()` in Widgets oder Fachlogik sind unzulässig. | Testbarkeit | Review, `services_test.dart` |
| ARCH-014 | Jede neue Variante eines zentralen Typs (`ToolOutput`, `ToolBody`) MUSS die Checkliste CHK-040 durchlaufen. | Q3 | Review |
| ARCH-015 | Ein `switch` über `sealed` Typen MUSS ohne `default`/`_` auskommen. | Z2 | `dart analyze` |
| ARCH-016 | Für jedes Architekturkonzept (Schichten, Ports, SOLID, Erweiterungspunkte, Jobs) MUSS das Handbuch ein Beispiel **und** ein Diagramm enthalten. | AGENTS 7.4 | Review |

## 5. Änderungsimpact

| Änderung | erwarteter Impact |
|---|---|
| Theme/Sprache/Schriftgröße | nur App-Rahmen/Tokens |
| neues Tool | nur Tool-Ordner + generierte Dateien |
| neues Koordinatenformat / neue Folge / neuer Decoder | ein Eintrag |
| neue `ToolOutput`-Variante | Kern, UI, Server-JSON, Tests, Handbuch (bewusst breit) |
| neue `ToolBody`-Variante | Kern, UI-Renderer, Tests (bewusst breit) |
| neuer Server-Endpunkt | Server + Spec + Tests |

Ein Impact außerhalb dieser Spalten ist im PR zu begründen (Architektur-Review).
