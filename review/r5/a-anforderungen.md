# Review R5 · Teil A: Entspricht die Spezifikation den Requirements?

Hinweis: KI-unterstützter Review-Entwurf, nicht von Maintainern geprüft
Status: Vorschlag · Datum: 2026-12-02 · Betrifft: T1–T6, U1–U8, Q1–Q5, P1–P6, Szenarien 1–14

Geprüft: `refactoring/arc/spec/` (inkl. `spec/ui/`), `adr/`, `zielbild.md`, `anforderungen.md`.
Gegen: AGENTS.md §4/§8, `refactoring/ui/doc/spec/` (05, 06, 08, 09, 03), `offene-fragen.md`, `ui-abgleich.md`,
`handbuch/anforderungen-handbuch.md`, Issue #130.

## 0. Prüfumfang und Grenzen

- Gelesen: alle 18 Spec-Dateien + `spec/ui/*` vollständig; ADR-0040/0008/0011/0021/0004 gezielt; UI-Spec-Kapitel 05/06/08/09/03 gezielt (Überschriften, §8, §12, §1.1/§2).
- **Nicht** geprüft: UI-Handbuch-HTML, HTML-Prototyp (`gcw-paper-prototype.html`), Prototyp-Code außer Testdateinamen und `ToolDefinition`-Feldern, Issue #131. Issue #130 nur die ersten ca. 4 KB (Abschnitt „Einbauen“, „Registry“, „Pubspec“, „UI unflexibel“), die Diskussion nicht. Rückfall: AGENTS §4 (deckt sich mit dem Gelesenen).
- Messungen (PowerShell, read-only): 573 Regelzeilen in `spec/`; Regel-IDs per Regex `^\| <PRÄFIX>-<NNN> \|`; Prüfweg-Testnamen gegen `prototype/**/*_test.dart` (19 Dateien).
- Unverifiziert: Existenz/Versionen von `package:material_ui` (DEP-018), HTTP-Zuordnung je `ErrorKind` (nur ADR-0010:28 angerissen).

## 1. Kurzfazit

1. Die Spezifikation deckt T1–T6, Q1–Q4, P1–P4 überwiegend mit prüfbaren, nummerierten Regeln ab; die Szenarien 1, 7, 8, 11, 12, 13 sind sauber durchspielbar.
2. Der Kernmechanismus T1/T2/T6 (Generator, generierter `pubspec`-Block, `--check`) ist in sich widersprüchlich (A-01); lokal bleibt ein manueller Generator-Schritt, den AGENTS §9 als Rückfrage-Thema nennt.
3. Symboltabellen (376 von ~1.056 Tools, Szenario 2) und Kategorien (neun, mit Seiten und IDs) sind in der Spec nicht als nutzersichtbare Objekte geregelt (A-02, A-03); die Tool-Definition kennt Beschreibung/Beispiel nicht, die die UI verlangt (A-05).
4. Es gibt echte Widersprüche zur führenden UI-Spec bei Datenschutz im Verlauf, Tab-Wiederherstellung und Einstellungs-Gliederung (A-04, A-09) sowie ADR↔Spec-Widersprüche (Schlüsselschema, Drift-Check, `^`-Verbot).
5. Prüfbarkeit: 96 von 113 benannten Prüfweg-Tests existieren nicht; `imports_test.dart` (35 Regeln) heißt im Prototyp `architecture_test.dart` (A-06). Rückverfolgung in `anforderungen.md` ist an mehreren Stellen veraltet oder doppelt (A-20), README der Spec enthält zerstörten Text und falsche Zählung (A-18, A-19).

## 2. Konzepttabelle

Status: **V** vollständig · **T** teilweise · **F** fehlt · **W** widersprüchlich. „UI“ = `refactoring/ui/doc/spec/`.

| # | Konzept | Quelle | Spec-Regeln | Status | Lücke / Befund |
|---|---|---|---|---|---|
| 1 | Tabs parallel, kopieren, Eingaben übernehmen, Neustart | U3, UI 05 §7, 06 §9 | STATE-012–016/032/033/036/037, NAV-008–011, UIX-APP-013/014 | **T** | Sehr gut belegt (Tests im Prototyp). Konflikt: `restore_tabs`-Einstellung fehlt, STATE-036 unbedingt (A-04). |
| 2 | Verlauf | UI 05 §6.3, 06 §8 | STATE-010/015/025/038, UIX-APP-011 | **T** | Einstellungen „Verlauf speichern/automatisch löschen/vertrauliche Felder“ (APP-168) ohne Regel; STATE-025 widerspricht (A-04, A-17). |
| 3 | Favoriten | UI APP-1, ST-121 | STATE-034, UIX-APP-010 | **V** | Menge von IDs, alphabetisch; Prüfweg `app_test.dart` existiert. |
| 4 | Zuletzt / Häufig | UI APP-90, §3.3 | STATE-023, UI-028 | **T** | „Häufig“ im Prototyp „bewusst weggelassen“ (README Änderungsprotokoll) ohne DELTA-Zeile (A-21). „Fortsetzen“-Pille/`last` ohne Regel (A-17). |
| 5 | Suche & Suchbegriffe | U5, UI 05 §4 | L10N-012–015, TOOL-018, EXT-034, UIX-APP-009 | **T** | „Synonyme“ ohne Quelle, „Zuletzt gesucht“ fehlt, `search_test.dart` existiert nicht (A-23). |
| 6 | Eine UI für compact/medium/expanded | U1, UI 05 §1.1 | UI-002/003/016, UIX-APP-001/002/008, UIX-SCR-012 | **V** | Schwellen 600/1100 stimmen mit UI überein. Prüfweg `layout_test.dart` fehlt (Ziel). |
| 7 | Rahmen/Theme austauschbar | U1, Szenario 13 | UIX-THM-009, ARCH §5, UI-001/006/007 | **T** | Prüfweg `golden_test.dart` beweist „kein Tool-Ordner geändert“ nicht; nötig ist ein Importtest (A-31). |
| 8 | Ein Ordner pro Tool (T1) | T1 | TOOL-001/014–016/028/029 | **T** | `CustomBody`-View liegt in `gcw_app` (UI-009), Pubspec-Block in versionierter Datei (A-01), Symboltabellen (A-02). |
| 9 | Keine monolithische Registry (T2) | T2 | TOOL-008/009/031/036/038, ARC-010 | **T** | Generator läuft lokal manuell (CHK-007); `--check`-Semantik widersprüchlich (A-01). |
| 10 | Reihenfolgen explizit (T3) | T3 | TOOL-012/035, EXT-032 | **T** | Koordinatenformate: Auto-Erkennungsreihenfolge = Dateipfad-/Listenreihenfolge, `priority` nur Zielbild (A-11). Reihenfolge der Kategorien undefiniert (A-03). |
| 11 | Encode/Decode als Eigenschaft (T5) | T5 | TOOL-006/024/030, UI-004/024 | **T** | `CodecTool` und `JobTool` schließen sich aus; langer Codec nicht modellierbar (A-10). |
| 12 | Assets/Symboltabellen ohne pubspec (T6) | T6 | TOOL-014/015/019/021/037 | **T** | Generierter Block in `pubspec.yaml` (A-01); TOOL-014 (`assets/`) ↔ TOOL-019 (Ordnerwurzel) (A-02). |
| 13 | Koordinatenformate | T4/U7 | COMP-001–005, EXT-012/013/022–024 | **T** | Neues Format = Eintrag in gemeinsamer Datei (A-11); Untertypen/Priorität Zielbild. |
| 14 | Multitool | T4 | TOOL-020, EXT-016/027/029/035 | **T** | Zwei Dateien + Text statt „Einzeiler“; bewusst „teilweise“. |
| 15 | Konstanten, Einheiten, Alphabete | T4 | EXT-038–041 | **V** | Konsistent; Prüfweg `fields_test.dart` existiert. |
| 16 | Zahlenfolgen (n-te Zahl, Vorkommen) | T4 | TOOL-013, COMP-015/019, EXT-014/025 | **V** | Alias-Ableitung für alte 5×37 IDs (UI TL-9/TL-11) nicht regelhaft; **unverifiziert**, ob `<familie>_<member>` (TOOL-034) die Altformen `<prefix>_numbersequence_nth` abdeckt. |
| 17 | Irrationale Zahlen | T4 | COMP-021, EXT-017 | **V** | Als Datensatz; Alias-Frage wie Nr. 16. |
| 18 | Symboltabellen als Tool-Typ | T6, UI 09 §6 | TOOL-019/032/037, COMP-020 | **F/T** | Nicht in `toolEntries`; Suche, Favoriten, Verlauf, Deeplink, Kategorie unspezifiziert (A-02). |
| 19 | Feldmodell, IDs, Persistenz | U2/U4 | TOOL-003/004/039/043/044, STATE-001–011 | **V** | `KeyValueStore`-Port und Adapter (`SharedPreferencesWithCache`) stehen nur im ADR (A-29). |
| 20 | i18n / Crowdin | U5 | L10N-001–011/022–026, TOOL-016 | **T** | Crowdin-Upload (`app_en.arb`) ohne Spec-Regel; Pfad `common_en.arb` dreifach unterschiedlich; Beispiel verletzt L10N-002 (A-07, A-13). |
| 21 | Theme-Konstanten | U6 | UI-011–014, UIX-THM-001–012 | **V** | Prüfweg Review/Lint; `theme_test.dart` fehlt (Ziel). |
| 22 | Spezialkomponenten | U7 | COMP-001–021 | **T** | Papier; Karte/Tabelle/Painter/Formel nur Zielbild (Prototyp-Beleg fehlt, „unverifiziert“ laut anforderungen.md:31). |
| 23 | Fehlerkonzept, globaler Abfang, Opt-in-Bericht | Q1 | ERR-001–021, ARC-016/017 | **V** | Prüfwege `error_boundary_test`, `report_test` fehlen (Ziel). Versandkanal offen (bewusst). |
| 24 | UI-Tests | Q2 | TEST-005–009, UIX-TST-001–014 | **V** | `pumpTool` existiert; Goldens nur Ziel. |
| 25 | Logiktests, Bestandstests migrierbar | Q3 | TEST-003/026–030, COMP-014 | **T** | Keine Regel, wie die 874 Bestandstests (mit `flutter_test`) nach `package:test` kommen (A-22). |
| 26 | Abhängigkeiten | Q4 | DEP-001–018 | **T** | Code-Extraktion fehlt in DEP-002; Klasse-b ohne Wrapper (A-15). |
| 27 | Build-Varianten | P1 | BUILD-001–005/020/021 | **V** | iOS manuell (CI-012), bewusst. |
| 28 | Server | P2 | BUILD-006–015/022–027, ERR-012, JOB-016–026 | **T** | Default `exposed` ↔ „standardmäßig omitted“; `ErrorKind`→HTTP-Tabelle fehlt (A-14). |
| 29 | Deeplinks | P3 | NAV-003–007/017/018/019 | **T** | Alte `/<id>`-Form, `/?`→`/api`, Kategorie-/Favoriten-Routen, reservierte Namen fehlen (A-08). |
| 30 | Web, Lazy Loading | P4 | NAV-012–016, BUILD-016–019, TOOL-040 | **T** | `manifest.json`/`index.html`-Skript (UI WEB-36–38) ohne Regel; nur NAV-012 „web/ versioniert“. |
| 31 | Migration | P5 | STATE-017, ARC-027, COMP-014, EXT-031, CHK-034 | **T** | Kein Kapitel; README verweist auf nicht existierendes `15-migration.md` (Name belegt durch `15-jobs.md`) (A-19, A-22). |
| 32 | Zwischenablage + Kontextmenü, Rechtsklick Web | UI D7, ST-131–137 | STATE-030/039, UI-027, UIX-KIT-010/014, UIX-SCR-006 | **V** | Gut; Prüfweg `clipboard_test`, `ui_kit_test` existieren. |
| 33 | Lange Jobs / Fortschritt | UI ERR-77–88 | JOB-001–026, UI-020/021, UIX-APP-017 | **T** | Dubletten JOB-015/NAV-011/UIX-APP-014; Konflikt mit Codec (A-10). |
| 34 | Einstellungen | UI 05 §8.2, APP-162–170 | UIX-SCR-002/003, L10N-020, UIX-THM-011/012 | **W** | Gliederung widerspricht UI (A-09). |
| 35 | Profile / Willkommen | UI 05 §2/§3 | UIX-APP-005–007, UIX-SCR-001/010 | **V** | Verweis auf UI-Spec; Prüfweg `app_test.dart` existiert. |
| 36 | Barrierefreiheit, Schriftgrößen | UI 02 §3, THM-33/34 | UI-015/016, UIX-THM-003/007/012, UIX-KIT-005 | **V** | `a11y_test.dart` fehlt (Ziel). Fokus/Tastatur nur UIX-KIT-007 (allgemein). |
| 37 | Listen mit Buchstabentrennern | UI APP-90–96 | UI-028 | **V** | Sehr detailliert, Test existiert (`ui_kit_test`). |
| 38 | Datenschutz | UI A14, 06 §15 | STATE-004/021/024/025, NAV-006, ERR-010 | **W** | Konflikt „vertrauliche Felder im Verlauf“ (A-04). |
| 39 | AI-Hinweise | UI spec-ai-*, DELTA-027 | AI-001–011 | **V** | Prüfweg meist „Review“. |
| 40 | Kategorien | UI 09 §2, TL-14–16 | nur `category: String` (TOOL-002) | **F** | Siehe A-03. |
| 41 | Teilen/Info/Mehr-Sheet, Tipp-Karte | UI 05 §6 | UIX-APP-011/016/022 | **T** | Nur Verweis; Tipp-Quelle (Text je Tool) nicht in Definition (A-05). |
| 42 | Changelog, Mithelfen, Handbuch-Menü | UI APP-160/172/173 | – | **F** | Nur über DELTA-017 (Blanket-Verweis). Kein Prüfweg. |
| 43 | Safe-Mode | UI APP-4, 06 §12.2 | ARC-019, STATE-011/019 | **V** | Hinweis im Rahmen dauerhaft: nur „sichtbarer Hinweis“, kein UIX-Pendant (niedrig). |
| 44 | Tool-Info (Lizenzen, Quellen) | UI 09 §9, TL | TOOL-017, UIX-SCR-005 | **V** | – |
| 45 | Capability/Plattformfähigkeit | UI FW-13 | ARC-015/028, UIX-KIT-012 | **V** | – |

## 3. Szenario-Tabelle (AGENTS §8)

Sollwert: nur der eigene Tool-Ordner (plus Assets/Texte) und generierte Dateien. Quelle der Dateiliste: `zielbild.md:230–256`, gegen Spec geprüft.

| Nr. | Szenario | Angefasste Dateien (laut Spec) | Sollwert | Befund |
|---|---|---|---|---|
| 1 | Neues Tool mit Encode/Decode | `tools/<kat>/<id>/{definition,model,run}.dart`, `l10n/en.arb`, Test | **ja** | CHK-001–009 nennen `run.dart`/`createEntry()` nicht (A-16). Kategorie steht doppelt (Ordner und `category:`) (A-03). |
| 2 | Neue Symboltabelle | `symbol_tables/<key>/{config.file,zip,logo.png,l10n}`, `pubspec`-Block | **teilweise** | Generierter Block ändert versionierte `pubspec.yaml` (A-01); Registrierung in Suche/Liste/Kategorie nicht spezifiziert (A-02). |
| 3 | Neue Zahlenfolge | `number_sequences/{members_data,members}.dart`, `l10n/en.arb` | **teilweise** | Es sind gemeinsame Dateien eines bestehenden Ordners (Merge-Hotspot), zwei Dateien statt „eine Definition“; n-te/Vorkommen entstehen automatisch (TOOL-013). |
| 4 | Neues Koordinatenformat | `coordinate_format/contrib/coordinate_formats.dart`, `l10n/en.arb` | **teilweise** | Gemeinsame Listendatei; Erkennungsreihenfolge implizit (A-11). Untertypen/`priority` nur Zielbild (EXT-013). |
| 5 | Neuer Multitool-Eintrag | `multi_tool/{members_data,members}.dart`, `l10n/en.arb` | **teilweise** | Zwei Dateien (TOOL-020); in `anforderungen.md` als „teilweise“ ehrlich benannt. |
| 6 | Zweite Sprache / Übersetzung ändern | `app_<locale>.arb` (Crowdin), generiert `texts_<locale>.g.dart`, **`ios/Runner/Info.plist`** | **teilweise** | `Info.plist`-Liste ist zweite Quelle für Locales (L10N-010 verbietet handgepflegte Liste) (A-12). Crowdin-Upload-Schritt ungeregelt (A-07). |
| 7 | Zwei Tabs, Eingaben übernehmen, Neustart | keine neuen Dateien | **ja** | STATE-014/036/037, NAV-009. Konflikt `restore_tabs` (A-04). Prototyp-Tests belegen. |
| 8 | Logikfehler / Widget-Fehler | `logic/<tool>.dart` | **ja** | ERR-001–011/020/021, UI-025. Vollständig. |
| 9 | Deeplink Browser + App | `routes.dart`, `deeplink.dart`, Manifest/Entitlements, Hosting | **ja** (Betrieb) | NAV-003–007/017/018. Altformen und reservierte Namen fehlen (A-08). Prüfweg „Gerätetest“ nicht belegt. |
| 10 | Gold-/Nightly-Build | Gradle, xcconfig, Logos, CI | **ja** (Einmal-Setup) | BUILD-001–005/020/021. iOS manuell (CI-012). |
| 11 | REST-Aufruf | Server-Dateien nur beim Setup | **ja** | BUILD-006–015/026. Default-Widerspruch exposed/omitted (A-14). |
| 12 | UI-Test für ein Tool | `test/…` | **ja** | TEST-005/006: generischer Test deckt neues Tool ohne Code. Ort der Tests (`test/tools/<kat>/<tool>/`, TEST-013) liegt außerhalb des Tool-Ordners (zulässig nach CHK-028). |
| 13 | Rahmen/Theme tauschen | `app/frame/*`, `ui_kit/theme/*` | **ja** | Prüfweg schwach (A-31). |
| 14 | Externe Lib tauschen | `platform/<bereich>/<adapter>.dart` | **teilweise** | Nur für Klasse a; Klasse b (reines Dart) darf direkt im Kern importiert werden (DEP-007/008) (A-15). |

## 4. Befunde

Schweregrad: kritisch · hoch · mittel · niedrig. Pfade relativ zu `refactoring/arc/`.

### A-01 · kritisch · Generator, `pubspec`-Block und `--check` widersprechen sich

- **Fundstelle:** `spec/02-tool.md:25–26,61–62` (TOOL-009/010/014/015), `spec/12-checklisten.md:15,61` (CHK-007/028), `adr/ADR-0040-generierte-dateien.md:8–10`, `adr/ADR-0021-kern-infrastruktur.md:87`, `offene-fragen.md` Q-06 (ab Zeile 136), `spec/12-checklisten.md` CHK-030 (`--check` in der Pipeline).
- **Befund:** TOOL-009 verlangt `gen.dart --check`, TOOL-010/ADR-0040 sagen „Drift-Check entfällt“, ADR-0021:87 „`--check` nur lokales Diagnosewerkzeug“, Q-06 und CHK-030 machen `--check` zur CI-Pflicht (laut Q-06 prüft er den `pubspec`-Block). Der einzige generierte Inhalt in einer versionierten Datei ist der `pubspec`-Block (TOOL-014): Er ist damit entweder eingecheckt (dann Merge-Hotspot, genau das Argument von ADR-0040 gegen eingecheckte Generate, und `--check` hat einen Gegenstand) oder nicht (dann ist `pubspec.yaml` nach `git clone` unvollständig). Zudem bleibt lokal ein manueller Schritt (`dart run tool/gen.dart`, CHK-007). AGENTS §9 nennt „manueller Generator-Schritt“ ausdrücklich als Rückfragegrund; Q-10 entscheidet nur die CI. ADR-0040 ist Klasse B, berührt aber T2 (querschnittlich, Klasse C).
- **Vorschlag:**
  1. `spec/02-tool.md` TOOL-010 ersetzen: „`*.g.dart` DÜRFEN NICHT eingecheckt werden. Der markierte Asset-Block in `packages/gcw_core/pubspec.yaml` ist die einzige eingecheckte Generatorausgabe; er MUSS eingecheckt sein, weil Flutter ihn beim `pub get` braucht. `tool/gen.dart --check` prüft **ausschließlich** diesen Block (Abweichung = Fehler).“ Prüfweg: `gen.dart --check`, CHK-030.
  2. TOOL-009: „…; `--check` siehe TOOL-010“ statt „Ausgabe wird nicht eingecheckt“ ohne Ausnahme.
  3. `CHK-028`: „…außer dem generierten Asset-Block der `pubspec.yaml`“.
  4. `adr/ADR-0040`: Abschnitt „Ausnahme `pubspec`-Block“ ergänzen; `ADR-0021:87` angleichen. Klasse auf C ändern.
  5. Neue Regel `TOOL-045`: Lokal MUSS ein Befehl (`tool/setup`) Generator und `pub get` ausführen; `flutter test`/`dart test` im Harness SOLLEN bei fehlenden `*.g.dart` mit einer Meldung „bitte `dart run tool/gen.dart`“ abbrechen (Prüfweg `test_env_test.dart`).
  6. In `offene-fragen.md` als Frage an die Maintainer eintragen (AGENTS §9: Generator-Schritt = dauerhafter Aufwand), Empfehlung und Standardverhalten nennen.

### A-02 · hoch · Symboltabellen (T6, Szenario 2) sind als sichtbare Tools nicht spezifiziert

- **Fundstelle:** `spec/02-tool.md:36` (TOOL-037: „keine Tools, erscheinen nicht in `toolEntries`“), `:61` vs `:66` (TOOL-014 `assets/` ↔ TOOL-019 Wurzelordner), `:30–45` (TOOL-031: `symbol_tables.g.dart` nur „Zielbild, bei Bedarf“), `spec/11-spezialkomponenten.md:43`, `zielbild.md:238`; UI `09-tools.md` §2 (376 Mitglieder in `category_symbol_tables`), §6 `SymbolTableDefinition`.
- **Befund:** Die UI behandelt Symboltabellen als Tools (Kategorie, Suche, Favoriten, Verlauf, `/tool/<id>`, Aliase). Die Spec sagt nur, was sie *nicht* sind. Offen: ID-Schema, Aufnahme in `toolDefinitions` (Suche/Listen, TOOL-040), Favoriten/Tabs/Verlauf, Zuordnung zur Kategorie, Alias-Übernahme der 377 Alt-Einträge. TOOL-032 verweist auf `SymbolTableView`; der Prototyp belegt das nicht (`flag_lookup` ist `FormBody`). Der Ablageort der ZIPs (in `assets/` oder direkt im Ordner) ist uneinheitlich.
- **Vorschlag:** Neue Regeln in `spec/02-tool.md` (Abschnitt 3): `TOOL-045` Jede Symboltabelle MUSS in `toolDefinitions` mit generierter `ToolDefinition` (`id = symboltables_<key>`, `category = symbolTables`, `body = TableBody|PainterBody`, `server = omitted`) erscheinen; `TOOL-046` Alias-Pflicht für Alt-IDs; `TOOL-047` ZIP/Logo/Config liegen in `symbol_tables/<key>/assets/` (TOOL-019 anpassen). Prüfweg: `registry_coverage_test.dart` (jede Tabelle in Suche, Kategorie, `/tool/<id>`). TOOL-037 ändern zu „erscheinen nicht in `toolEntries` (Laufzeit), wohl aber in `toolDefinitions`“. `symbol_tables.g.dart` aus der Zielbild-Zeile von TOOL-031 in die Pflichttabelle verschieben.

### A-03 · hoch · Kategorien sind nicht modelliert (Quelle doppelt, Seiten und IDs fehlen)

- **Fundstelle:** `spec/02-tool.md:9–10` (Ordner `<kategorie>` und Feld `category: 'crypto'`), `spec/04-navigation.md:10` (NAV-002); UI `09-tools.md` §2 TL-14–16, `03-framework.md` FW-163/165.
- **Befund:** UI: neun Kategorien, acht mit Seite `category_<snake_case>`, `formulaSolver` ohne Seite, Router nutzt nie den Enum-Namen. Spec: `category` ist ein freier String und zusätzlich der Ordnername (zwei Quellen, T1/SPOT). Keine Regel zu Kategorie-IDs, Titeln (Textschlüssel), Reihenfolge (T3), Seiten-Route (`/category/<id>`), Mitgliedern. TOOL-011 verbannt die CSV, die UI als Quelle der Kategorie nennt (TL-16), ohne Ersatz.
- **Vorschlag:** Neue Regel `TOOL-048` (`spec/02-tool.md`): `category` MUSS ein Wert des `sealed`/Enum-Typs `ToolCategory(id, titleKey, order, hasPage)` sein; die neun Kategorien stehen **einmal** in `core/categories.dart` (feste Liste, kein Plugin-Punkt). `TOOL-049`: Der Ordnername unter `tools/` MUSS dem `ToolCategory.folder` entsprechen (Prüfweg `registry_coverage_test.dart`). Route siehe A-08. Zielbild/ADR-0003 um einen Absatz ergänzen.

### A-04 · hoch · Widerspruch zur UI-Spec bei sensiblen Feldern im Verlauf und Tab-Wiederherstellung

- **Fundstelle:** `spec/03-zustand.md:12,48,59` (STATE-004, STATE-025, STATE-036); UI `06-zustand.md:212` („sensible Felder im Verlauf aus“ als Standard), `:375` (ST-113 `restore_tabs`), `05-app-rahmen.md` APP-167/168.
- **Befund:** Die UI bietet die Einstellung „Vertrauliche Felder im Verlauf“ (Standard aus) und „Tabs wiederherstellen“/„Beim Start“. Die Spec kennt weder, STATE-004 verbietet sensible Werte im Verlauf absolut, STATE-036 lädt Tabs unbedingt und startet immer auf der Startseite. Kein DELTA-Eintrag (DELTA-016 verlangt einen). UI ist für Sichtbares führend.
- **Vorschlag:** STATE-025 ändern: „…MUSS sensible Felder entfernen, **außer** die Einstellung `history_sensitive` (Standard aus, ui:APP-168) ist an; Sicherung und Link bleiben unberührt (STATE-004).“ STATE-036: „Mit `restore_tabs = true` (Standard) … sonst leere Tab-Liste; `last` bleibt (ui:ST-113). Startziel nach `start_target` (Start, zuletzt, fest; ui:APP-167).“ DELTA-Zeile „übernommen“ ergänzen. Prüfweg `settings_test.dart`/`app_test.dart`.

### A-05 · hoch · `ToolDefinition` und Textschlüssel kennen Beschreibung, Beispiel, Platzierung nicht

- **Fundstelle:** `spec/02-tool.md:10` (TOOL-002), `:63` (TOOL-016), `spec/07-i18n.md:36` (L10N-013 „Titel, Beschreibung, Keywords, Synonyme“), `spec/ui/22-rahmen.md:15`; UI `05-app-rahmen.md` APP-97 (Beschreibung und Beispiel in Zeilen), §6.7 Tipp-Karte, §8.3 (`placement`, `allowTabs`, `AppPage`).
- **Befund:** Pflichtfelder in TOOL-002: `id, titleKey, category, body, codec, longRunning, server, keywords, groups, order`. Beschreibung, Beispiel, Tipp, `placement` (catalog/appMenu/linkOnly), `also_in_groups` fehlen oder stehen nur als „Zielbild“ (`examples`, `isBeta`, `icon`, `allowTabs`). Schlüsselschema TOOL-016 hat kein `<id>.description`. „Synonyme“ in L10N-013 haben keine Quelle. Der Prototyp (`ToolDefinition`) hat die Felder ebenfalls nicht (geprüft in `prototype/…/tool.dart`).
- **Vorschlag:** TOOL-002 um `descriptionKey` (Pflicht, Schlüssel `<id>.description`), `exampleKey` (optional), `tipKey` (optional) und `placement` (`catalog`|`appMenu`|`linkOnly`, Standard `catalog`) erweitern; TOOL-016 um die Schlüssel ergänzen; „Synonyme“ in L10N-013 streichen oder durch „Keywords“ ersetzen (Keywords sind die Synonyme). Prüfweg: `registry_coverage_test.dart` (jeder Schlüssel hat Text).

### A-06 · hoch · Prüfwege benennen überwiegend nicht existierende oder anders benannte Tests

- **Fundstelle:** alle `spec/*.md`, Spalte „Prüfweg“; `spec/README.md:26–34` (Konvention „Zieltest“).
- **Befund (Messung):** 113 verschiedene `*_test.dart` in Prüfweg-Spalten, 17 davon existieren im Prototyp (19 Testdateien). Häufigste fehlende: `imports_test.dart` (35 Regeln; der Prototyp hat `architecture_test.dart` in drei Paketen, das offenbar Importregeln prüft, **unverifiziert**), `l10n_test.dart` (14), `tabs_test.dart` (11; Prototyp `tabs_controller_test.dart`), `pubspec_test.dart` (9), `widget_test.dart` (9), `bootstrap_test.dart` (8), `router_test.dart` (7), `storage_test.dart` (6), `search_test.dart` (4), `a11y_test.dart`. Gleiche Prüfung ist teils unter zwei Namen geführt (`api_test` ↔ `api_error_test`/`schema_test`). Die README-Konvention („existiert → heute, sonst Ziel“) macht Namensabweichungen unsichtbar; ein Agent kann nicht erkennen, ob er `imports_test.dart` neu anlegen oder `architecture_test.dart` erweitern soll.
- **Vorschlag:** In `spec/README.md` einen Abschnitt „Prüfweg-Index“ ergänzen: Tabelle `Testdatei | Paket | Status (vorhanden/Ziel) | Regeln`. Bei jeder Regel mit vorhandener Entsprechung den Namen angleichen (`imports_test.dart` → `architecture_test.dart` oder umgekehrt, einmalig per Suchen/Ersetzen). Zieltests mit `(Ziel)` im Prüfweg kennzeichnen.

### A-07 · hoch · Crowdin-Workflow und Schlüsselschema: Spec ↔ ADR-0008/0019 widersprüchlich

- **Fundstelle:** `spec/07-i18n.md:9,19,46–56`, `spec/02-tool.md:63` (TOOL-016); `adr/ADR-0008-i18n-suche.md:13–16,52`, `adr/ADR-0019-textkatalog.md:55`.
- **Befund:** (1) Upload der gemergten `app_en.arb` an Crowdin steht in ADR-0008/0019 und Szenario 6, aber in **keiner** Spec-Regel (`grep app_en spec/` findet nur DELTA-010); ob die Datei erzeugt, eingecheckt oder nur in CI gebaut wird, ist offen. U5 verlangt „Übersetzungsworkflow bleibt bedienbar“. (2) ADR-0008:13–15 nennt `gen-l10n`, Zugriffe `l.toolRot13Title` und Schlüssel `tool<Id>…`, die Spec verbietet `gen-l10n` (L10N-006) und fordert `tool.<id>`; ADR-0008 ist nicht als „teilweise ersetzt durch ADR-0019/0032“ markiert. (3) Das JSON-Beispiel `spec/07-i18n.md:48–56` verwendet `toolRotationRot13Title` und verletzt damit L10N-002.
- **Vorschlag:** Neue Regel `L10N-027`: „`tool/gen.dart` MUSS `app_en.arb` (Crowdin-Quelle) aus `common_en.arb` und allen `tools/**/l10n/en.arb` erzeugen; die Datei wird nicht eingecheckt; CI (Release/`main`) lädt sie hoch (`crowdin.yml` im Repo-Root), der Download legt `app_<locale>.arb` ab.“ Beispiel in 07-i18n.md auf `tool.rotation_rot13`, `rotation_rot13.mode` umstellen. `ADR-0008` Status: „Vorschlag (Mechanik ersetzt durch ADR-0019/0032)“ und Schlüsselschema korrigieren.

### A-08 · mittel · Routen, Aliase und reservierte Namen decken die UI-Spec nicht ab

- **Fundstelle:** `spec/04-navigation.md:10,12,15` (NAV-002/004/007), `spec/02-tool.md` (TOOL-003); UI `03-framework.md` §12 (FW-163–170), `09-tools.md` TL-6–13.
- **Befund:** NAV-002 kennt weder `/category/<id>`, `/tools`, `/favorites`, `/welcome` noch die Altform `/<id>` (UI: Umleitung, nicht nur `/#/<id>`) oder `/?`→`/api`. NAV-007 reserviert nur `_tab`, `_resume`; FW-163 hat eine Liste reservierter Pfadnamen, TOOL-003 verbietet keine Tool-ID wie `tools`, `settings`, `api`. `/404` ist in NAV-002 eine Route, die UI nutzt `NotFoundPage` ohne eigenen Pfad. Die 1.559 Alt-Aliase (TL-11) und deren Kollisionsregeln (TL-9) sind nur über TOOL-003 („MÜSSEN als aliases geführt werden“) berührt.
- **Vorschlag:** NAV-002 um `/category/<id>`, `/tools`, `/favorites`, `/tabs`, `/welcome` ergänzen und `/404` streichen (NotFound ohne Route). Neue Regel `NAV-020`: Altform `/<id-oder-alias>` (ein Segment, nicht reserviert) leitet auf `/tool/<id>` um, Query bleibt. `TOOL-003` ergänzen: „`id` DARF NICHT in `Routes.reserved` stehen (`tool, tools, favorites, tabs, symbols, welcome, settings, api, category, group, search`)“; Prüfweg `registry_coverage_test.dart`.

### A-09 · mittel · UIX-SCR-002 widerspricht der UI-Gliederung der Einstellungen

- **Fundstelle:** `spec/ui/23-bildschirme.md:8` (UIX-SCR-002), `:9` (UIX-SCR-003); UI `05-app-rahmen.md` APP-162–170.
- **Befund:** Spec: „Allgemein, Darstellung, Sprache, Koordinaten, Tools, Sichern/Laden“. UI: Einstellungen-Sheet (Profil, Schriftgröße) plus Seiten `settings_general` (Sprache, Helligkeit, Schriftgröße, Beim Start, Tabs wiederherstellen, Abschnitt „Daten“), `settings_coordinates`, `settings_tools`, `clipboard_editor`, `settings_saverestore`. Eigene Abschnitte „Darstellung“ und „Sprache“ gibt es nicht. Changelog, Mithelfen, Handbuch-Eintrag (APP-160/172/173) fehlen in Teil B.
- **Vorschlag:** UIX-SCR-002 neu: „Das Einstellungen-Sheet MUSS Profil und Schriftgröße zeigen und die Seiten `settings_general`, `settings_coordinates`, `settings_tools`, `clipboard_editor` verlinken (ui:APP-162–164); Sprache und Helligkeit stehen in `settings_general` (ui:APP-167).“ UIX-SCR-003 auf „in `settings_general`“ präzisieren. Zeile `UIX-SCR-013`: Hauptmenü mit Handbuch, Changelog, Über, Mithelfen nach ui:APP-160.

### A-10 · mittel · Encode/Decode (T5) und Jobs (JOB-001) schließen sich aus

- **Fundstelle:** `spec/02-tool.md:70` (TOOL-024) und TOOL-030 (Abschnitt 3), `spec/15-jobs.md:10` (JOB-001).
- **Befund:** TOOL-024: Tool erbt von `CalcTool` **oder** `CodecTool` **oder** `JobTool`; TOOL-030 koppelt `longRunning` und `codec` an genau diese Klassen. JOB-001 kennt nur `run` oder `runJob`, ohne `encode`/`decode`. Ein lang laufendes Encode/Decode-Tool (z. B. rechenintensive Brute-Force-Decoder) ist nicht modellierbar; wie `CodecTool` auf `JobEvent` abgebildet wird (JOB-002 „jedes Tool als Stream“) ist offen.
- **Vorschlag:** JOB-001 und TOOL-024 um „`CodecTool` liefert `encode`/`decode` als `FutureOr<Result<ToolOutput>>`; der Runner wählt die Richtung nach `mode` und wandelt in genau ein `JobDone`“ ergänzen und festlegen: „Ein Codec-Tool mit `longRunning` ist nicht vorgesehen; ein solches Tool MUSS zwei `JobTool`s mit eigener `mode`-Auswahl sein“ (oder `JobCodecTool` einführen). Prüfweg `contract_test.dart`.

### A-11 · mittel · Reihenfolge und Teilen gemeinsamer Dateien bei Koordinatenformaten (T3/T4)

- **Fundstelle:** `spec/17-erweiterungen.md:36,46–47` (EXT-002/012/013), `spec/02-tool.md` (TOOL-035), `zielbild.md:240`.
- **Befund:** EXT-002 verlangt „Eintrag im Ordner des Erweiterungspunkts“, Abschnitt 1 und EXT-038 erlauben `tools/**/contrib/<punkt>.dart` in „beliebigem Tool-Ordner“. EXT-012 macht die Listenreihenfolge zur Auto-Erkennung beim Einfügen; die Reihenfolge entsteht aus Pfad- und Dateireihenfolge (TOOL-035). `priority`/`exclusive` sind „Zielbild“ (EXT-013). Ein neues Format muss laut Szenario 4 in die gemeinsame Datei `coordinate_formats.dart` eingetragen werden (T3: „darf nicht zufällig sein“, Sollwert „eigener Ordner“ verfehlt, Merge-Hotspot).
- **Vorschlag:** EXT-012 ändern: Jedes `CoordinateFormatInfo` MUSS `priority` (int, eindeutig je Erweiterungspunkt) führen; der Generator sortiert nach `priority`, dann `key`; Doppelwerte brechen den Generator. Gemeinsame Datei durch „je Format eine Datei `contrib/coordinate_formats/<key>.dart`“ ersetzen (Generator sammelt). Szenario 4 im `zielbild.md` anpassen.

### A-12 · mittel · Szenario 6: zweite Locale-Quelle in `Info.plist`

- **Fundstelle:** `zielbild.md:242` (Szenario 6), `spec/07-i18n.md` (L10N-010).
- **Befund:** Das Szenario listet `ios/Runner/Info.plist` (`CFBundleLocalizations`, „generiert/getestet“). Keine Spec-Regel erzeugt oder prüft diese Liste; L10N-010 verbietet gerade handgepflegte Locale-Listen. Damit gibt es zwei Quellen und eine zentrale Datei im Pfad „neue Sprache“.
- **Vorschlag:** Neue Regel `L10N-028`: „Eine Prüfung (`l10n_test.dart`) MUSS `CFBundleLocalizations` gegen die vorhandenen `app_<locale>.arb` vergleichen; Abweichung bricht den Test.“ Alternativ Generator schreibt die Liste (wie `pubspec`-Block, siehe A-01).

### A-13 · mittel · L10N-Regeln untereinander inkonsistent

- **Fundstelle:** `spec/07-i18n.md:9` (L10N-001: `core/l10n/common_en.arb`), `:19` (L10N-006: `lib/l10n/common_en.arb`), `spec/02-tool.md:63` (TOOL-016: `lib/l10n/common_en.arb`), `offene-fragen.md` Q-04 (`core/l10n/`); `spec/07-i18n.md:9` („Übersetzte Locale-Dateien sind zulässig“) ↔ `:22` (L10N-009 „zentral bleiben“).
- **Befund:** Drei Pfadangaben für dieselbe Datei; L10N-001 lässt Übersetzungen im Tool-Ordner zu, L10N-009 und Q-04 verbieten das („Übersetzer ändern keine Tool-Ordner“). L10N-017 enthält ein zerstörtes Zeichen („nie `'`“, vermutlich `''`).
- **Vorschlag:** Einen Pfad festlegen (`packages/gcw_core/lib/core/l10n/common_en.arb`, nach Q-04) und in TOOL-016, L10N-006 angleichen. L10N-001: Satz „Übersetzte Locale-Dateien sind zulässig“ streichen. L10N-017: „nie `''`“.

### A-14 · mittel · Server: widersprüchliche Standardwerte, fehlende Fehlerabbildung

- **Fundstelle:** `spec/02-tool.md:15` (TOOL-007 „Default: exposed“) ↔ `spec/09-build-server.md:24` (BUILD-011 „Symboltabellen, Karte, Painter, Dateien standardmäßig omitted“); `spec/06-fehler.md:39` (ERR-012); `spec/09-build-server.md:45` (BUILD-027) ↔ `zielbild.md:254`; `ui-abgleich.md:231` (§5 nennt noch 501).
- **Befund:** Der Standard hängt unausgesprochen vom Body ab. ERR-012 listet Statuscodes, aber nicht, welche `ErrorKind` (`input`, `capability`, `io`, `limit`, `internal`) welchen Code ergibt; nur ADR-0010:28 deutet das an (Details **unverifiziert**). BUILD-027 nennt Server-Dateien `config/jobs/json/openapi`, Szenario 11 `routes/schema/errors`. `ui-abgleich.md` §5 enthält die überholten 501 und `dart-define`.
- **Vorschlag:** TOOL-007: „Default: `exposed` für `FormBody`/`FamilyBody`, `omitted` für alle anderen Bodies (BUILD-011).“ ERR-012 um Tabelle ergänzen: `input`→422 (Syntaxfehler 400), `capability`→501 bzw. 404 (nach ADR-0030 prüfen), `io`→502/500, `limit(time)`→504, `limit(size)`→413, `internal`→500, Job-Konflikt 409, Limit 429. Dateinamen in `zielbild.md` Szenario 11 an BUILD-027 anpassen. `ui-abgleich.md` §5 mit Verweis auf §10 versehen.

### A-15 · mittel · Q4: Abhängigkeitsregeln lückenhaft gegenüber AGENTS §5.6 und Szenario 14

- **Fundstelle:** `spec/10-abhaengigkeiten.md:10,11,20` (DEP-002/003/007), `adr/ADR-0011-abhaengigkeiten.md:76`.
- **Befund:** (1) DEP-002 nennt nicht die Prüfung „Code-Extraktion statt Abhängigkeit bei erlaubender Lizenz“ (AGENTS §5.6, Q4). (2) DEP-007 erlaubt Klasse b (reines Dart) ohne Wrapper; AGENTS verlangt Wrapper für alles, was nicht von Flutter/Google/etablierten Teams stammt; Szenario 14 („nur der Wrapper ändert sich“) gilt dann nur für Klasse a. (3) ADR-0011:76 lässt den Audit-Test `^`/`any` verbieten, DEP-003 verlangt Caret (ADR-0027); ADR-0011 ist nicht als geändert markiert. (4) DEP-018 `package:material_ui` ist **unverifiziert** (nicht gegen pub.dev geprüft).
- **Vorschlag:** DEP-002 um „Code-Extraktion bei erlaubender Lizenz erwogen und begründet“ erweitern. DEP-007: Klasse b nur für Pakete von Dart/Google/etablierten Teams ohne Wrapper, alle anderen mit Wrapper; Liste in ADR-0011/`DEPENDENCIES.md`. ADR-0011:76 anpassen („Caret nach ADR-0027“). DEP-018 mit Quelle (pub.dev-Link, Version) im ADR belegen.

### A-16 · mittel · Checkliste „Neues Tool“ unvollständig und redundant

- **Fundstelle:** `spec/12-checklisten.md:9–17` (CHK-001–009), `:81–84` (CHK-038/039/041).
- **Befund:** TOOL-001/024/038 verlangen `run.dart` mit `createEntry()`; CHK-001–009 erwähnen weder `run.dart` noch `CalcTool/CodecTool/JobTool` noch den Codec-Schritt (T5). CHK-003 und CHK-004 beschreiben beide `definition.dart`. Handbuch-Prüfungen (CHK-038/039/041) stehen in der Definition of Done für Tool-Code, nicht in einer eigenen Doku-Checkliste.
- **Vorschlag:** CHK-003/004 zusammenführen; neuer Schritt „`run.dart`: genau eine Klasse (`CalcTool`/`CodecTool`/`JobTool`) und `createEntry()` (TOOL-024/038)“; „bei Encode/Decode `codec: true` und `CodecTool`“. CHK-038/039/041 nach „9. Handbuch“ verschieben. IDs bleiben (nur Text/Abschnitt ändern).

### A-17 · mittel · „Fortsetzen“, letzter Stand, Suchverlauf, Verlaufs-Einstellungen ohne Regel

- **Fundstelle:** `spec/04-navigation.md:17` (NAV-010 `_resume` nur URL), `spec/03-zustand.md:44` (STATE-021), `:21` (STATE-008); UI `05-app-rahmen.md` APP-66/103/104/123, `06-zustand.md` §7.
- **Befund:** Kein Spec-Text legt fest, wann `last` (Schlüssel `v1/tool_state/<id>`) geschrieben wird, Größe, Pille „Fortsetzen · <wann>“, „Letzte Stände löschen“. „Zuletzt gesucht“ (APP-66) und „Zähler löschen“ (APP-168) fehlen in STATE-008 (Schlüsselbereiche) und STATE-021 (Löschumfang). Abdeckung nur über DELTA-017 (Blanket-Verweis ohne Prüfweg).
- **Vorschlag:** Neue Regeln `STATE-040` (letzter Stand je Tool unter `v1/tool_state/<id>`, geschrieben beim Verlassen/Pause, ohne sensible Felder, Prüfweg `history_test.dart`), `STATE-041` (Suchverlauf unter `v1/recents/search`, Limit, löschbar), STATE-021 um beide ergänzen.

### A-18 · mittel · Doppelte Regel-IDs; „keine Duplikate“ im Konsistenzcheck ist falsch

- **Fundstelle:** `spec/03-zustand.md:61,63` (STATE-038 zweimal identisch), `spec/05-ui.md:49,52` (UI-026 zweimal identisch), `spec/README.md:74`.
- **Befund:** Zwei IDs stehen doppelt. Der README-Check behauptet „keine Duplikate, keine Lücken“. Messung: `grep`-Zählung ergibt 573 Regelzeilen (Teil A 498 inkl. L10N, Teil B 75), nicht 466 + 75.
- **Vorschlag:** `spec/03-zustand.md:63` und `spec/05-ui.md:52` löschen (jeweils zweite Kopie). `spec/README.md:74`: „498 Teil-A-Regeln + 75 UIX-Regeln“. In der Spalte „ID-Bereich“ (`README.md:46`) `DELTA-001–035` statt `–033`.

### A-19 · mittel · `spec/README.md` enthält zerstörten Text und einen toten Verweis

- **Fundstelle:** `spec/README.md:78–98` (Konsistenzcheck-Zeilen „Tool-Modell“ und „Jobs“: Zeichen `n`/`r` durch Zeilenumbrüche ersetzt, z. B. „ei / Ord / er“), `:128–129` (Änderungsprotokoll R3: „Review R3 (⏎eview/review-extern-r3.md)“), `:103–104` (Verweis auf `15-migration.md`, der Name ist durch `15-jobs.md` belegt), `spec/ui/README.md:12` („Teil A … 01–14“, tatsächlich 01–18).
- **Befund:** Die Tabellen rendern defekt; die Migrations-Verheißung kollidiert mit der Nummerierung.
- **Vorschlag:** `spec/README.md:78–98` ersetzen durch:
  `| Tool-Modell | ADR-0033: ein Ordner, Body-Varianten, CustomBody ≤ 15; Metadaten/Runner getrennt |` und
  `| Jobs | ADR-0034: runJob als Stream<JobEvent>, Abbruch per cancel(), Server-Jobs 202/GET/DELETE |`;
  Zeile 128–129 zu einer Zeile verbinden („Review R3 (`review/review-extern-r3.md`)“); `15-migration.md` → „`19-migration.md`“; `spec/ui/README.md:12` „01–18“.

### A-20 · mittel · `anforderungen.md`: Zähler, Status und Quellen widersprechen sich

- **Fundstelle:** `anforderungen.md:7` („ADR-0001…0040“, tatsächlich bis 0042), `:86–93` (§7), `:111–112` (§8 „11 adressiert, 16 teilweise“), `:183` (§11 „9 adressiert“), `:213–237` (§13), `:14–17`, `:35`.
- **Befund:** §7 führt U=7 (4/3) und Q=4 (1/3); die Tabellen haben U1–U8 (5 adressiert/3 teilweise) und Q1–Q5 (2/3); die Zeilensumme (6+7+4+6+2=25) passt nicht zur ausgewiesenen 27. §8 sagt 11/16, §11 sagt 9/16. §13 meldet für T1, T2, T4, U3, P2, P4 „adressiert“, die Tabellen 1–5 „teilweise“; zwei Statuswerte je ID ohne Freigabe-Mechanik. T2 gilt in §13 „adressiert“, obwohl A-01 offen ist. Spalte „Spec“: T3 und T4 listen `TOOL-012` bzw. `TOOL-013` doppelt. Q5, U8, P6 sind Zusatz-IDs (nur P6 als solche markiert).
- **Vorschlag:** Eine Statusspalte („Status (Maintainer)“ und „Vorschlag“) in Tabellen 1–5; §7 aus den Tabellen neu zählen (T 2/4, U 5/3, Q 2/3, P 0/6, Z 2/0, Summe 27 = 11/16); §8 und §11 auf diese Zahlen und `ADR-0001…0042` bringen; Dubletten in der Spalte „Spec“ entfernen; Q5/U8 als „Zusatz-ID (keine AGENTS-ID)“ kennzeichnen; T2 in §13 bis zur Lösung von A-01 „teilweise“.

### A-21 · mittel · Abweichung „Häufig“ ohne DELTA-Eintrag

- **Fundstelle:** `spec/README.md` Änderungsprotokoll, letzte Zeile („Häufig bewusst weggelassen“), `spec/13-ui-delta.md:44` (DELTA-033 reduziert nur APP-1), `spec/13-ui-delta.md:52–54` (DELTA-015/016); UI APP-90.
- **Befund:** UI verlangt drei Sortierungen (A–Z, Häufig, Zuletzt). Der Prototyp lässt „Häufig“ weg; DELTA-016 verlangt eine DELTA-Zeile **bevor** eine Abweichung im Code erscheint. STATE-023 führt die Zähler trotzdem.
- **Vorschlag:** `DELTA-036` ergänzen: „APP-90 Sortierung A–Z/Häufig/Zuletzt | Prototyp ohne ‚Häufig‘; Zähler werden geführt (STATE-023) | **reduziert (nur Prototyp)**“. README-Zeile um Verweis `DELTA-036` ergänzen.

### A-22 · mittel · P5/Q3: Bestandstests und Migration ohne Regelwerk

- **Fundstelle:** `spec/08-tests.md:17,55` (TEST-003, TEST-026), `spec/11-spezialkomponenten.md:32` (COMP-014), `spec/README.md:103–104`, `anforderungen.md:40,52`.
- **Befund:** Q3 verlangt „Bestandstests (z. B. Formelrechner) bleiben migrierbar“. TEST-003 schreibt `package:test` ohne Flutter vor, TEST-026 lässt `Map`-Tabellen bestehen; wie Bestandstests (heute `flutter_test`) in den Kern kommen, ist ungeregelt. P5 hat nur verstreute Regeln (STATE-017, ARC-027, EXT-031, CHK-034) und kein Kapitel; „Automatisierungsgrad“ nicht prüfbar. Runde 7 ist laut AGENTS optional, die Spec muss dennoch Q3 belegen.
- **Vorschlag:** `TEST-031`: „Ein Bestandstest, der nur reine Logik prüft, MUSS beim Umzug auf `package:test` umgestellt werden (Import `flutter_test` → `test`); die Fälle bleiben inhaltlich unverändert (TEST-026).“ Prüfweg `imports_test.dart`/`architecture_test.dart`. P5 in `anforderungen.md` bleibt „teilweise“ mit Verweis auf Runde 7.

### A-23 · mittel · Suche: Quelle der Synonyme, Suchverlauf, kein existierender Test

- **Fundstelle:** `spec/07-i18n.md:36–39` (L10N-013–015), `spec/ui/22-rahmen.md:15` (UIX-APP-009), `spec/17-erweiterungen.md:68` (EXT-034).
- **Befund:** L10N-013 und UIX-APP-009 nennen „Synonyme“, TOOL-018/L10N-012 kennen nur `keywords`. Diakritikfrei ist gefordert, Rangfolge, Präfix- vs. Teilwortsuche, Mindestlänge sind offen; UI APP-66/69 (Treffer hervorgehoben, „N Treffer“) nicht abgedeckt. Prüfweg `search_test.dart` existiert nicht, `search_index_test.dart` (EXT-034) ebenso nicht. U5 fordert „einfacher und intuitiver“, die Spec belegt es nur durch „ein Schlüssel `<id>.keywords`“.
- **Vorschlag:** „Synonyme“ streichen oder als `keywords` definieren. Neue Regel `L10N-029`: Suchreihenfolge `Titel-Präfix` > `Titel-Teil` > `Keyword` > `Beschreibung`, Normalisierung (Kleinschreibung, Diakritika), Prüfweg `search_test.dart` mit Tabelle (Eingabe → erwartete Treffer-IDs).

### A-24 · niedrig · `ui:`-Präfix nicht durchgehalten; zerstörte Zeichen

- **Fundstelle:** `spec/04-navigation.md:25,31,33,34` (TL-67, ARC-36, ARC-2, ARC-54), `spec/05-ui.md:19` (ARC-62), `spec/10-abhaengigkeiten.md:23` (ARC-9), `spec/15-jobs.md:21–23` (ERR-87/83/82), `spec/ui/20-theme.md:7`, `spec/ui/21-ui-kit.md:8,20,21` (ARC-30, WEB-81, „04 ?1.2“).
- **Befund:** README:63 verlangt `ui:` für UI-Quell-IDs; `ARC-2` und `ARC-002` unterscheiden sich nur durch Nullen, `ERR-82` kollidiert mit der Arc-ID-Form.
- **Vorschlag:** Suchen/Ersetzen in den genannten Zeilen: `ARC-36`→`ui:ARC-36` usw.; `04 ?1.2` → `04 §1.2`.

### A-25 · niedrig · Normative Sprache nicht durchgängig

- **Fundstelle:** `spec/README.md:12–14` (Konvention), Messung über `spec/**`.
- **Befund:** 43 Nicht-CHK-Regeln ohne MUSS/SOLL/KANN/DARF NICHT (z. B. ARC-003, ARC-010, ARC-020, STATE-007/013/019, NAV-007, UI-007/017, TEST-012/014, BUILD-004/011/022, DEP-006/008/010/015, COMP-020, EXT-009/010, ARCH-006/011/012, UIX-APP-002/008/013–015, UIX-TST-002–006/012). 78 Regeln nutzen „unzulässig/darf nicht/dürfen nur“, obwohl README sie als zu ersetzen führt. AGENTS §7.2 nennt „MUSS NICHT“; die Spec nutzt `DARF NICHT` (README erklärt das, abweichend von AGENTS).
- **Vorschlag:** Einmaliger redaktioneller Durchgang: „unzulässig“ → „DARF NICHT“, `darf nicht` → `DARF NICHT`; fehlende Verben ergänzen (z. B. BUILD-004: „Ein Variantenwechsel DARF keine Quellcode- oder Bildänderung erfordern.“). Optional Lint-Skript (`grep`) in `handbuch/tool/check.py`.

### A-26 · niedrig · Inhaltliche Dubletten

- **Fundstelle:** JOB-015 (`spec/15-jobs.md:24`) = NAV-011 = UIX-APP-014; UI-002 = UIX-APP-001 = DELTA-013; UI-006/UI-007 = UIX-KIT-001; UI-011 = UIX-THM-002; STATE-018 = DEP-014; TOOL-009 = TOOL-010 (teilweise).
- **Befund:** Mehrfachpflege widerspricht „Nichts doppelt schreiben, verlinken“ (AGENTS §7.1) und README:70 („UI-Regel ist maßgeblich, UIX darf gekürzt werden“). Bei Änderungen entsteht Drift.
- **Vorschlag:** In den sekundären Regeln den Text durch „siehe <ID>“ ersetzen (z. B. NAV-011: „Gilt nach JOB-015.“); IDs bleiben.

### A-27 · niedrig · Doppelte Frage-ID `Q-21`

- **Fundstelle:** `offene-fragen.md:234` („Q-21 · Reihenfolge Prototyp/Handbuch“) und `:271` („Q-21 · Ort des Prototyps…“); Q-22 steht vor Q-21 (`:227`).
- **Vorschlag:** Zeile 271 in `Q-24` umbenennen und Verweise (`grep -rn "Q-21"`) prüfen.

### A-28 · niedrig · Zielbild: Freeze-Liste ohne ADR-0036–0042, Umfang

- **Fundstelle:** `zielbild.md:258–272` (Freeze), 16 Abschnitte mit „Nachtrag“-Kapiteln.
- **Befund:** Freeze nennt ADR bis 0035; 0036–0042 (Erweiterungspunkte, Secrets, Tabs-Vorschau, validierender Vertrag, generierte Dateien, Review-Korrekturen, Feldmodell) stehen nicht darin, obwohl die Spec sie umsetzt. AGENTS §7.1: Architekturüberblick höchstens 3 Seiten; `zielbild.md` hat 284+ Zeilen mit fünf Nachträgen (Rückverweise statt Einarbeitung).
- **Vorschlag:** Freeze-Liste um 0036–0042 ergänzen (Status „Vorschlag“ bleibt, Freigabe durch Maintainer). Nachträge §12–16 in die Hauptkapitel einarbeiten oder auf `anforderungen.md` verweisen.

### A-29 · niedrig · U4: `KeyValueStore`-Port ohne Spec-Regel

- **Fundstelle:** `spec/01-architektur.md:34` (ARC-016 nennt ihn), `spec/17-erweiterungen.md:63` (EXT-029); `adr/ADR-0004-identitaet-zustand-persistenz.md:17,33`.
- **Befund:** Die Bewertung „bessere Bordmittel?“ (U4) endet im ADR bei `SharedPreferencesWithCache`; die Spec definiert weder den Port (Methoden, asynchron, Fehler) noch den Adapter, noch die Web-Variante (BUILD-020 Präfix).
- **Vorschlag:** `STATE-042`: „Der Kern MUSS `KeyValueStore` (`read`, `write`, `delete`, `keys(prefix)`, asynchron, Fehler als `Err`) definieren; der App-Adapter nutzt `SharedPreferencesWithCache`; im Server und in Tests gibt es ein In-Memory-Fake.“ Prüfweg `storage_test.dart`.

### A-30 · niedrig · Web-Auslieferung (UI WEB-36–38) ohne Regel

- **Fundstelle:** `spec/04-navigation.md:31–33` (NAV-012/013); UI `08-web-und-plattform.md` §3.3 (`index.html`, Hash-Link-Skript, `manifest.json`).
- **Befund:** NAV-004 verlangt den Redirect alter Hash-Links, aber nicht das Skript in `web/index.html` (WEB-37), das ihn vor dem Start ausführt; `manifest.json` fehlt. Abdeckung nur über DELTA-017.
- **Vorschlag:** `NAV-021`: „`web/index.html` MUSS vor dem Flutter-Start Hash-Links `#/<id>?…` per `history.replaceState` auf Pfad-URLs umschreiben (ui:WEB-37); `web/manifest.json` MUSS ui:WEB-38 entsprechen.“ Prüfweg `web_test.dart`.

### A-31 · niedrig · Prüfweg für Austauschbarkeit (Szenario 13) schwach

- **Fundstelle:** `spec/ui/20-theme.md:15` (UIX-THM-009: `golden_test.dart`), `spec/18-architekturqualitaet.md:36–45`.
- **Befund:** Golden-Tests belegen „Theme-Wechsel ohne Änderung an Tool-Ordnern“ nicht; das ist eine Importaussage.
- **Vorschlag:** Prüfweg zu „`architecture_test.dart`: `packages/gcw_core/lib/tools/**` importiert kein `ui_kit/theme` und keine Theme-Datei; `git diff`-Check im PR (CHK-028)“.

## 5. Stichprobe Regelqualität (Aufgabe 4)

| Kriterium | Ergebnis |
|---|---|
| Stabile IDs, keine Lücken | Lückenlos je Präfix; 2 Dubletten (A-18). |
| ENTFALLEN-Handhabung | Korrekt markiert: ARC-026, TOOL-022/025, NAV-014, ERR-017/019, COMP-016, UIX-APP-018 (mit Verweis). TOOL-010 „Drift-Test entfällt“ und TOOL-026 sind redundant, aber ohne Marker. |
| Rückverweis und Prüfweg | In allen Tabellen vorhanden (außer `13-ui-delta` Tabelle 1 ohne Prüfweg, DELTA-007/008/009/014/020/021/028/033/034, CI-004/005/014/016, ARCH-010 mit unspezifischem Prüfweg). |
| Prüfweg existiert | 17 von 113 Testnamen (A-06). |
| Erklärprosa | Gering; `spec/README.md` und `17-erweiterungen.md` §1/§5 enthalten Erläuterungen (zulässig, aber „Keine Erklärprosa“); Änderungsprotokoll im README bereits ADR-Inhalt. |
| Tote Verweise | `15-migration.md`, `ui:`-lose Quell-IDs (A-19, A-24). |

## 6. Rückverfolgung `anforderungen.md` → Spec (Stichprobe „adressiert“ ohne Spec-Regel)

| ID | Status | Prüfung | Ergebnis |
|---|---|---|---|
| T3 | adressiert | TOOL-012/035, EXT-032 vorhanden | **ok**, Kategorien-Reihenfolge fehlt (A-03). |
| T5 | adressiert | TOOL-006/024/030, UI-004/024 | ok, Job-Konflikt (A-10). |
| U2 | adressiert | TOOL-004/044, STATE-001–011 | ok. |
| U4 | adressiert | STATE-006–011/017–020 | ok; Port-Regel fehlt (A-29). |
| U6 | adressiert | UI-011–014, UIX-THM | ok. |
| U7 | adressiert (Papier) | COMP-001–021 | Regeln vorhanden, Belege fehlen; Status nur mit „Papier“ ok. |
| U8 | adressiert (Prototyp) | UIX-THM-011/012 | ok; Prüfweg `settings_live_test.dart` existiert nicht. |
| Q3 | adressiert | TEST-003/026–030 | **zu optimistisch** (A-22). |
| Z1/Z2 | adressiert | ADR-0001, `stand-der-technik.md` | nicht geprüft (kein Spec-Bezug). |
| T1/T2 (§13 „adressiert“) | Vorschlag | – | **nicht tragfähig** vor A-01/A-02. |

## 7. Nicht beanstandet (zur Einordnung)

Fehlerkonzept (Q1), Server/Jobs-Grundmodell (P2), Tab-Persistenz (U3), Zwischenablage/Kontextmenü, Listen mit Buchstabentrennern, Feldmodell (U2), Varianten (P1) sind in sich konsistent, mit Rückverweis und weitgehend mit existierenden Prototyp-Tests belegt. Die Delta-Tabelle (`13-ui-delta.md`) ist ein tragfähiger Mechanismus für den UI-Vorrang; ihre Lücken sind A-04, A-21.
