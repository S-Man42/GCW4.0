# Nachprüfung Runde 3 (Claude Opus 5.5)

Hinweis: KI-unterstützter Review, nicht reviewt
Status: Entwurf · Datum: 2026-12-01 · Betrifft: §6 aus `review/opus-5.5-nachpruefung-2026-12-01.md`

**Umfang:** nur Dateien mit Zeitstempel ≥ 03:40 (23 Dokumente + 4 `pubspec.yaml` im Prototyp-Gerüst) und die sieben Prüfpunkte aus dem Auftrag.

**Methode:** gezieltes Lesen, `Select-String` auf die Stale-Muster, ID-Zählung mit `^\| <PRÄFIX>-<NNN> \|`.

## 1. Freigabe-Urteil

**mini-bereit: ja.** Kein offener Punkt verhindert den Mini-Bau. Zwei Einzeiler sollten trotzdem **vor dem Bau des Job- bzw. ROT-13-Beispiels** geklärt werden, weil den Prototyp sie sonst ad hoc entscheidet:

1. **JOB-021, Semantik des Zeitlimits:** „Abbruch und Zeitlimit sind kein Fehler; ein Zeitlimit wird als `AppException.limit(kind: time)` gemeldet“ ist in sich widersprüchlich. Unklar bleibt, ob der Lauf als `JobFailed` endet (Fehleransicht mit „Wiederholen“) oder auf idle zurückfällt. Außerdem kennen ERR-001/003 und ADR-0007 keinen Konstruktor `AppException.limit` (0 Treffer für „limit“). Empfehlung: Abbruch → idle, Zeitlimit → `JobFailed(AppException.limit(kind: time))`, und die Taxonomie in ERR-003 um `limit` ergänzen.
2. **TOOL-002 vs. Beispiel:** TOOL-002 nennt `describe()` als Metadatum, das Beispiel in `spec/02-tool.md` §4 nutzt den Konstruktorparameter `schema: Rot13Schema()`. Eine Form festlegen; Empfehlung: Feld `schema`, `describe()` entfällt aus der Liste.

## 2. Prüfpunkte

| # | Punkt | Status | Beleg | Rest |
|---|---|---|---|---|
| 1 | Web-Ziel | **geschlossen** | CI-009 (JS MUSS, Wasm KANN) = BUILD-016; DELTA-028 ersetzt ui:ARC-2; BUILD-019 mit `--base-href` | – |
| 2a | TOOL-031 vollständig | **geschlossen** (Kleinigkeit) | 14 Dateien inkl. `exceptions.g.dart`, `search_index.g.dart`, `openapi.g.dart` | Nicht gelistet: das gemergte `app_en.arb` (laut ARC-010 generiert) und `CFBundleLocalizations` (Zielbild Szenario 6, „generiert“). `assets.g.dart` steht neben TOOL-014 („Generator schreibt den markierten Block in `pubspec.yaml`“): Datei **oder** Block, eines festlegen |
| 2b | Definition als Konstante, Metadaten | **teilweise** | TOOL-002 (`body`, `longRunning`, `timeLimit`), TOOL-030 (`timeLimit` `Duration?`); Beispiel `spec/02` §4 und `45-jobs.md:196` nutzen beide `const toolDefinition = ToolDefinition(...)`; `extends ToolDefinition` kommt nicht mehr vor | `describe()` vs. `schema:` (siehe §1.2) |
| 3a | `45-jobs.md` | **geschlossen** | :106 „Zustand idle“, :76 „zeitbasiertes Yield“, :94 JOB-009 korrekt | :81 „ohne Makrotask“ ist als Erklärung in Ordnung |
| 3b | ADR-0009 | **geschlossen** | :74 „Balken/Zähler/Cancel“ | – |
| 3c | `prototype/README.md` | **geschlossen** | :16/34/35/37 `GcwJobArea`, „Cancel“; :40/:78 Web nur manuell, kein Belegversprechen mehr | – |
| 3d | TEST-005 | **geschlossen** | `pumpTool(tester, toolId, start: {...}, jobRunner: ...)` | – |
| 3e | JOB-021 / `timeLimit` | **teilweise** | `ToolDefinition.timeLimit` referenziert | Semantik und Taxonomie (siehe §1.1) |
| 3f | ERR-017 | **geschlossen** | ENTFALLEN, nur noch Verweise auf JOB-021 und ERR-012 | – |
| 4a | DELTA-024 verschärft, DELTA-028–030 | **geschlossen** | DELTA-024 nur für „widerspruchsfreie Reste“, Konflikte in DELTA-025–030 | DELTA-029 verweist auf TOOL-032 statt auf ADR-0033/AI-002 (kosmetisch) |
| 4b | UIX-KIT-014 | **geschlossen** | Kontextmenü und Zwischenablage über `*_web.dart` | – |
| 4c | STATE-021/022 | **geschlossen** (Kleinigkeit) | „Alle Daten löschen“; Flush bei `paused`/`hidden`/`detached` | STATE-021 verweist auf ui:ST-233–236 (das ist der Lebenszyklus-Abschnitt), richtig wäre die Löschregel aus ui 06 §15 |
| 4d | TOOL-032 | **geschlossen** | Liste = `TableBody`, Raster = `PainterBody`, kein `SymbolTableBody` | Ob `TableData` Bildzellen trägt (ADR-0014: Text/Zahl/Icon), ist **unverifiziert**; im Prototyp mit dem Symboltabellen-Ausschnitt prüfen |
| 4e | UIX-APP-021 | **geschlossen** | MUSS; Felder dürfen Listen und Koordinaten enthalten | – |
| 4f | AI-011 / AI-002 | **geschlossen** (Kleinigkeit) | Vorlage für Handbuchkapitel; kanonische Namen inkl. `GcwMap`/`GcwPainter`/`GcwTable`, `ToolRunner`/`JobRunner` | AI-002 verbietet „`Error`“ als Synonym, obwohl `Error` in Dart der Typ für Programmierfehler ist (ERR-002). Präzisieren: „`Error` nicht als Synonym für `AppException`“ |
| 5 | ADR-0035 | **geschlossen** (Kleinigkeit) | Entscheidung, Optionen (Option 2 „kein Renderer im Build“), Begründung, Konsequenzen und CHK-039 sind stimmig; kein Node/Chromium in CI | Der „dokumentierte lokale Schritt“ (:14/:51) nennt kein Werkzeug. Wer Diagramme ändert, braucht lokal weiterhin einen Mermaid-Renderer: Die Toolchain ist **verlagert, nicht entfallen**. Werkzeug benennen; wer den Hash-Marker schreibt, ist offen (z. B. `check.dart --stamp`). CHK-039 hat keine CI-Regel in `spec/14`. `handbuch/tool/check.dart` existiert noch nicht (erwartbar) |
| 6 | Zählungen und Ranges | **teilweise** | Zählung: 380 Teil A + 71 UIX, keine Duplikate oder Lücken. `spec/README.md`-Summe stimmt | **Veraltete Bereiche** in der Landkarte `spec/README.md`: TOOL-001–030 (Ist: 032), STATE-001–020 (022), DELTA-001–023 (030), AI-001–010 (011), UIX-KIT-001–013 (014). In `handbuch/README.md`: TOOL-001–030, CHK-001–038 (Ist: 039), STATE-001–020 |
| 7 | Stale-Suche | **geschlossen** | `S-10b` 0, „Zustand cancelled“ 0, `` `GcwJob` `` 0, „Wasm und JS“ 0, `MUSS NICHT` nur in einer Feststellung (`offene-fragen.md:257`); „Ring“ nur ADR-0034:73 (Bestandsbeschreibung); `dart-define=CHANNEL` nur `95-glossar.md:112` (Gegenüberstellung falsch → richtig) | – |

## 3. Neue Befunde dieser Runde

| ID | Severity | Befund | Beleg | Empfehlung |
|---|---|---|---|---|
| R3-1 | Minor (vor dem Job-Demo) | Semantik von JOB-021 widersprüchlich; `AppException.limit` nicht definiert | `spec/15-jobs.md:30`, ERR-001/003, ADR-0007 | siehe §1.1 |
| R3-2 | Minor (vor ROT-13 im Prototyp) | `describe()` vs. `schema:` | TOOL-002, `spec/02-tool.md` §4 | siehe §1.2 |
| R3-3 | Minor | Landkarten-Bereiche veraltet (5 in `spec/README.md`, 3 in `handbuch/README.md`) | siehe #6 | Bereiche nachziehen |
| R3-4 | Minor | Prototyp-Gerüst: `gcw_core` hat keine `dev_dependencies: test`, obwohl TEST-003 `package:test` verlangt | `prototype/packages/gcw_core/pubspec.yaml` | beim Bau ergänzen |
| R3-5 | Hinweis | Restdubletten: UIX-APP-014 = UIX-APP-018; UIX-APP-017 zitiert weiter „ARC-77-88“ statt `ui:ERR-77–88` | `spec/ui/22-rahmen.md` | vor dem Handbuch |

## 4. Vor dem Handbuch (darf bis nach dem Prototyp warten)

- Bereiche in den Landkarten (R3-3) und Restdubletten (R3-5).
- ADR-0035: lokales Render-Werkzeug benennen, wer den Hash-Marker stempelt, CI-Regel für CHK-039.
- TOOL-031: `app_en.arb` und `CFBundleLocalizations` aufnehmen, `assets.g.dart` vs. `pubspec`-Block klären.
- STATE-021-Rückverweis, DELTA-029-Verweis, AI-002 „`Error`“.
- Im Mini zu belegen, dann in die Spec zurück: Bildzellen in `TableData` (TOOL-032), Workspace mit reinem Dart-SDK (F6), Web-Zeitscheiben (F8), `rootBundle` im Hintergrund-Isolate (F9), `deferred` in echter Größe (F7).
