# Vollständiger Projekt-Review (Claude Opus 5.5)
Hinweis: KI-unterstützter Review, nicht reviewt
Status: Entwurf · Datum: 2026-12-01 · Betrifft: alle

Bewertet wird der Arc-Stand **vor** den parallelen Build-Pipeline-Ergänzungen (Dateien mit Zeitstempel nach
01:17: `adr/ADR-0023-build-pipeline.md`, `spec/14-build-pipeline.md`, `handbuch/**`, `prototype/README.md`, Nachträge in
`README.md`, `anforderungen.md`, `zielbild.md`, `offene-fragen.md`, `spec/12`, `spec/README`). Diese Dateien sind
„parallel geändert“ und wurden nicht bewertet.

## 1. Urteil

Der Entwurf ist im **Regelfall tragfähig**: Das Bestandsinventar der UI-Spezifikation (612 STANDARD-Tools) deckt sich mit
der eigenen Vollzählung (579–616 schemafähige Einträge), 95 % der Logikdateien sind schon heute UI-frei, und Familien
plus Symboltabellen machen 747 der 1.056 echten Tools generierbar. Die Vollsicht zeigt aber **einen Blocker**: Der
Ausführungsvertrag `run(M) → Result<ToolOutput>` ist synchron, während 233 Registry-Einträge über `GCWAsyncExecuter`
laufen, Assets nur asynchron ladbar sind und die UI-Spezifikation ein vollständiges Job-Modell (ERR-77…88) vorgibt, das in
`refactoring/arc/` nirgends vorkommt. Dazu kommen blinde Flecken, die nur bei Vollzählung sichtbar werden: Der 501-Anteil
des Servers liegt bei **42,0 %** (Schwelle ADR-0010: 20 %), 42 % der Tool-Wurzeln importieren andere Tools (ARC-008
verbietet das), das Modell „Tool = Ordner“ gilt wörtlich nur für ~309 Einzeltools, und die Unterseiten der UI-Spec
(TL-67) widersprechen der abschließenden Routenliste NAV-002. Die Statusangaben sind zu optimistisch: Ich komme auf
**8 adressiert / 16 teilweise** statt 11/13; T1, T2, U5, P2 und P5 sind teilweise **umgedeutet**. Eine CI ist **zwingend**,
weil T2 (Generator „automatisch im Build“) und der P2-Nachweis „Kern ohne Flutter“ ohne sie nicht prüfbar sind.

## 2. Projektinventar

| Bereich | Dateien | Kategorien/Familien | Auffälligkeit |
|---|---|---|---|
| gesamt (git) | 3.753 versioniert + `AGENTS.md`, `refactoring/`, `tmp/` unversioniert | 2.171 `.dart`, 584 `.png`, 380 `.zip` | `git ls-files`; `rg` nicht installiert |
| `lib/tools` | 2.446 (1.532 `.dart`) | 10 Kategorieordner, **506 Tool-Wurzeln** (Eltern von `logic/`/`widget/`), 889 Ordner mit `.dart` | „889 Tool-Ordner“ (`bestand.md:16`) zählt `logic/`+`widget/`-Ordner mit; 16 Dateien > 300 KB = 21,7 MB |
| `lib/application` | 230 (161 `.dart`, 899 KB) | 13 Bereiche, `category_views` 120 | `registry.dart` 12.446 Z., 454 Tool-Importe; `all_tools_view.dart` 293 Tool-Importe |
| `lib/common_widgets` | 98 | – | 12 Dateien importieren Tools (`unit_converter`, `hex_viewer`, `qr_code` …) → Zyklus UI-Kit ↔ Tools |
| `lib/utils` | 29 | – | 8 importieren Flutter/App/Tools; `coordinate_utils.dart` importiert 4 Tools, `variable_string_expander.dart` `dart:isolate` + `common_widgets` |
| Registry | 1.182 Einträge | 810 `GCWTool` + 372 `GCWSymbolTableTool`; 118 Selections, 8 App-Seiten → **1.056 echte Tools** | 565 `GCWTool` ohne Kategorie; 22 IDs nicht `snake_case`; 2 doppelte IDs |
| Familien (UI-CSV) | 375 Mitglieder | 25 Familien (Zahlenfolgen 5×37, Hashes 51, Segmente 23, BCD 16 …) | `refactoring/ui/doc/spec/tools/family_members.csv` |
| `test` | 583 (348 `.dart`) | 9 Kategorien | 869 `test(`, 816 `group(`, **0** aktive `testWidgets`; 322 × `flutter_test`, 0 × `package:test`; 6 verwaiste Dateien |
| Assets | 386 `pubspec`-Zeilen | 374 Symbol-Ordner, 377 ZIP, **85** `config.file`, 374 `logo.png` | Bundle: i18n 12,3 MB, Symboltabellen 12,1 MB, Quadgramme 11,7 MB |
| i18n | 23 JSON à ~530 KB, 24 Suchdateien | 17 aktive Locales | 3.851 `i18n(context,…)`, davon **496 nicht-literal** (12,9 %) |
| `android/` | 26 | eine `applicationId` | `res/icons_gold`, `res/icons_nightly` existieren schon (manueller Tausch), keine Flavors |
| `ios/` | 92 | 9 `.lproj` | `Podfile.lock` versioniert, `pubspec.lock` nicht |
| `fastlane/` | 21 | nur `metadata/android` | kein Fastfile; Layout passt zu F-Droid (unverifiziert) |
| `gcw_server/` | 5 | 5 Mapper | hängt an `flutter: sdk` und `gc_wizard: path` (`gcw_server/pubspec.yaml`) |
| `web/`, CI | 0 | – | `web` und `/pubspec.lock` in `.gitignore:84–85`; keine `.woodpecker*`/`.forgejo/` |
| Abhängigkeiten | `pubspec.lock` lokal, 188 Pakete | 54 direkt, 2 dev, 1 override, 131 transitiv | Lock **veraltet** gegenüber `pubspec.yaml` (s. M8) |
| `external_helpers/`, `doc/` | 81 / 95 | C#-Werkzeuge (5 `.exe`), Crowdin, Store-Texte gold/normal | Referenz (Q-07) |
| `refactoring/arc/` | 50 (vor Parallelstand) | 22 ADR, 13 Spec-Kapitel + Landkarte, 6 Spike-READMEs | – |

## 3. Abdeckungsmatrix

| ID | Anspruch | Status laut `anforderungen.md` | Bewertung | Beleg |
|---|---|---|---|---|
| T1 | Tool = ein Ordner | teilweise | **teilweise, umgedeutet** | Gilt wörtlich nur für ~309 Einzeltools; 747 Familien-/Symbolmitglieder haben keinen Ordner; Symboltabelle liegt in zwei Ordnern (`zielbild.md:181`); 214/506 Wurzeln importieren fremde Tools |
| T2 | keine Registry, Generator nur automatisch | teilweise | **teilweise, umgedeutet** | Drift nur über `flutter test` (ADR-0021 §5), keine CI im Repo |
| T3 | Reihenfolge explizit | adressiert | adressiert | TOOL-012, `order`/`sortMode` |
| T4 | Plugin im Kleinen | teilweise | teilweise | Familien tragen (375 Mitglieder), Multitool 47 Adapter (`multidecoder_adapters.csv`) |
| T5 | Encode/Decode als Eigenschaft | adressiert | adressiert (Konzept) | TOOL-006; offen: Verhältnis `codec` ↔ `run()` (m7) |
| T6 | Assets ohne `pubspec`-Pflege | teilweise | teilweise | generierter Block; aber nur 85/374 `config.file` (TOOL-019 verlangt sie) |
| U1 | Rahmen austauschbar, eine GUI | adressiert | **teilweise** | 72 Tool-Ausnahmen / 684 = 10,5 % > Schwelle ADR-0006:58; Q-11 offen |
| U2 | IDs, zentraler Zustand | adressiert | adressiert | ADR-0004, STATE-001–005 |
| U3 | Tabs von Anfang an | adressiert | **teilweise** | NAV-011 bricht „Jobs“ ab, die es im Arc-Vertrag nicht gibt (B1); S-7 offen |
| U4 | Persistenz neu bewerten | adressiert | adressiert | `SharedPreferencesWithCache`, Records |
| U5 | i18n ohne Context, statische Schlüssel | teilweise | **teilweise, umgedeutet** | L10N-011 „typisierte Zugriffe“ vs. `lookup(String)` (ADR-0019:16); 496 nicht-literale Aufrufstellen; Locale-Nachladen fehlt (M6) |
| U6 | Theme-Konstanten | adressiert | adressiert | UI-011–014 |
| U7 | Spezialkomponenten | adressiert | adressiert (Papier) | ADR-0012–0018; kein Spike für Karte/Painter |
| Q1 | Fehlerkonzept | teilweise | teilweise | ADR-0007; Ursache im Bestand: `empty_catches: ignore` (`analysis_options.yaml`) |
| Q2 | UI-Tests | teilweise | teilweise | 0 aktive `testWidgets`; Smoke-Laufzeit S-9 offen |
| Q3 | Logiktests | adressiert | adressiert | 322 Testdateien brauchen nur Import-Tausch; 15 verwaiste Tests (m4) |
| Q4 | schlanke Abhängigkeiten | adressiert | **teilweise** | Lock veraltet, Forks ohne Commit, Lizenzprüfung nur Stichprobe (ADR-0011:41) |
| P1 | Varianten per Konfiguration | teilweise | teilweise | ADR-0022 korrekt; iOS ohne macOS-Runner nicht automatisierbar |
| P2 | Server REST/JSON | teilweise | **teilweise, Strukturlücke** | 501-Anteil 42,0 % (§5); `run()` synchron (B1); S-1b offen |
| P3 | Deeplinks Web + App | teilweise | teilweise | Hosting-Abhängigkeit; Unterseiten-Links fehlen in NAV-002 (M4) |
| P4 | Web schnell, Lazy Loading | teilweise | teilweise | Wasm-`deferred` braucht `--enable-deferred-loading` (UI WEB-40), S-3 offen; Textkatalog aller Locales im Start (M6) |
| P5 | Migration hoch automatisiert | teilweise | **teilweise, umgedeutet** | Deskriptor erzwingt Neuformulierung aller Views (§5); 613 Cross-Tool-Importe |
| Z1 | Rebuild? | adressiert | adressiert | ADR-0001 |
| Z2 | Stand der Technik | teilweise | adressiert | `stand-der-technik.md` mit geprüften Versionen (3.50.0; Maintainer nennt 3.50.1) |

Summe: **8 adressiert** (T3, T5, U2, U4, U6, Q3, Z1, Z2), **16 teilweise**, davon 5 umgedeutet.

## 4. Findings

### BLOCKER

**B1 – Ausführungsvertrag synchron, Job-Modell fehlt.** Beleg: `ADR-0020:16` `Result<ToolOutput> run(M model)`;
`ADR-0021:20–21` `AssetSource` nur `Future`; `spec/02-tool.md:40` (TOOL-021: Daten > 100 KB als Asset);
`spec/04-navigation.md:24` (NAV-011 „laufenden Job abbrechen“); Suche `GcwTask|ToolJobController|FutureOr` in
`refactoring/arc/` → 0 Treffer; UI-Spec `07-fehler.md` §11 (ERR-77…88: `JobSink`, `checkpoint()`, `ToolJobController`,
Web-Läufer ohne Isolate). Bestand: 233 Einträge mit `GCWAsyncExecuter` (`tool_inventory.csv`: 185 Zahlenfolgen,
24 Prüfziffern, 7 Basen …), 44 Logikdateien mit `Future<`, 26 mit `SendPort`/`GCWAsyncExecuterParameters`.
Auswirkung: `run()` kann weder Asset-Daten (Symboltabellen, nach TOOL-021 auch Pi/Primzahlen/IATA) noch lange
Berechnungen ausführen; Server, Web (kein Isolate) und Harnisch haben keinen gemeinsamen Abbruch-/Fortschrittsweg. S-6 hat
nur den synchronen Fall geprüft. Fix: ADR „ersetzt teilweise 0020“:
`FutureOr<Result<ToolOutput>> run(M model, RunContext ctx)` mit `ctx.assets`, `ctx.sink` (`JobSink` aus UI ERR-78) und
Zeitlimit; `ToolJobController` der UI-Spec übernehmen, `ChangeNotifier` durch `GcwObservable` ersetzen; Server bildet
`CancelledException`/`LimitExceeded` auf 504 ab. Spike S-6b (asynchrones `run` + Asset + Abbruch in VM, Web, Server).

### MAJOR

**M1 – 501-Anteil über der eigenen Schwelle, gezählt.** Beleg: §5-Tabelle; `ADR-0010:70–72` („> ~20 %“); A-18. 444 von
1.056 Tools = 42,0 % (372 Symboltabellen + 72 Ausnahmen); ohne Symboltabellen 10,5 %. Auswirkung: Der Review-Auslöser
von ADR-0010 ist erreicht; P2 „alle schemafähigen Tools“ hängt allein an der Symboltabellen-Ausgabe. Fix: A-18 entscheiden:
Symboltabellen liefern `List` von Symbolschlüsseln (Kodieren) bzw. `Text` (Dekodieren aus Schlüsselliste) → 10,5 %.

**M2 – „Tool = Ordner“ widerspricht Familien und Symboltabellen.** Beleg: `spec/02-tool.md:9` (TOOL-001 verlangt je Tool
`definition.dart`, `model.dart`, `logic/`, `l10n/en.arb`) vs. TOOL-013/COMP-015 (fünf Werkzeuge je Folge generiert);
`zielbild.md:181` (Assets unter `symbol_tables/_common/assets/<key>/`, Texte unter `symbol_tables/<key>/l10n/`).
Auswirkung: Für 747 von 1.056 Tools ist TOOL-001 nicht erfüllbar; `tool_layout_test.dart` würde sie alle melden.
Fix: Begriffe „Einzeltool“, „Familie“, „Familienmitglied (Datensatz)“ in TOOL-001 trennen; Symboltabelle = ein Ordner.

**M3 – Cross-Tool-Importe in großem Umfang.** Beleg: `spec/01-architektur.md:16` (ARC-008). Zählung (`import
'package:gc_wizard/tools/…'`, ohne `_common`): 613 Importzeilen, 214 von 506 Tool-Wurzeln importieren aus 157 fremden
Wurzeln; 186 Zeilen zielen auf fremde `widget/`, 163 kategorieübergreifend. Spitzen: `coords/map_view` 50,
`unit_converter` 34, `numeral_bases` 31, `substitution` 27, `distance_and_bearing` 24. Auswirkung: Migration braucht vorher
eine Extraktion gemeinsamer Module; Kopieren je Tool-Ordner bricht. Fix: Migrationsregel „geteilte Logik → `<kategorie>/_common/`
oder `core/domain/<thema>/`“ plus Liste der 157 Ziele (Runde 7); Übergaben nur über `ToolLink`/`ToolHost.extra` (UI TL-68).

**M4 – Unterseiten fehlen, Routenliste abschließend.** Beleg: `spec/04-navigation.md:10` (NAV-002 „Die Routen MÜSSEN
lauten: … `/tool/<id>` …“) vs. UI `09-tools.md` §7 TL-67 (`ToolSubRoute`, `/tool/<id>/…`, 13 STANDARD + 4 Ausnahmen).
`13-ui-delta.md` nennt den Punkt nicht. Auswirkung: Formelrechner, Zufallslisten, Periodensystem, Multitool-Konfig verlieren
Links (P3). Fix: NAV-002 um `/tool/<id>/<subpath>` ergänzen, `subRoutes` in TOOL-002 aufnehmen.

**M5 – Generator-Laufzeit mit echten Daten unbelegt.** Beleg: `spikes/s4-generator/README.md` (1.200 synthetische Ordner,
3,1 s); `ADR-0021:60`. Real importiert die Bootstrap-Datei Definitionen, die über `run()` Logik und bis zu 23,4 MB
Dart-Daten erreichen (23 Dateien > 100 KB, `primes.dart` 7,2 MB). Fix: Regel „`definition.dart` importiert keine
Daten-/Logikdatei, `run` wird über einen generierten Lader gebunden“ oder Bootstrap je Kategorie; S-4 mit Datendateien wiederholen.

**M6 – Textkatalog lädt alle Sprachen.** Beleg: ADR-0019 (kein Nachladen erwähnt) vs. UI `08-web-und-plattform.md`
WEB-42 (`use-deferred-loading` je Sprache). 23 × ~530 KB JSON = 12,3 MB. Auswirkung: Als generierte Dart-Konstanten landen
alle Locales im Web-Start (P4). Fix: `text_catalog_<locale>.g.dart` je Sprache, `deferred` geladen; Kern-API bleibt `lookup`.

**M7 – Keine CI, T2 und P2 bleiben unprüfbar.** Beleg: kein CI-Ordner im Root; `ADR-0021:35–36` („Ohne CI bleibt T2
teilweise“); Q-10 offen; UI `10-tests.md` TST-17–25 setzt PR- und Nachtstufen voraus. Fix: §6.

**M8 – Abhängigkeitsstand nicht reproduzierbar.** Beleg: `pubspec.yaml:16,30,59,66` vier Git-Quellen ohne `ref`;
lokales `pubspec.lock` führt `code_text_field` als *hosted* 1.1.0 und `material_ui` als *transitive*, obwohl `pubspec.yaml:76`
`material_ui: any` direkt nennt → Lock passt nicht zur `pubspec`. `unrar_file` im Lock 1.0.0, in ADR-0011 1.1.0.
`js 0.7.2` transitiv (Wasm-Risiko, Verursacher unverifiziert). Fix: Q4 auf „teilweise“; Lock im neuen Repo versionieren,
`dart pub get --enforce-lockfile` in CI; Forks auf Commit; Lizenzliste aus Lock erzeugen statt Stichprobe.

**M9 – Symboltabellen-Datenmodell passt nicht zum Bestand.** Beleg: TOOL-019 (`config.file` Pflicht) vs. 85 von 374
Ordnern mit `config.file`; `birkenbihl` ohne `pubspec`-Zeile und Registry, `ita1_1929` ohne Registry; i18n je Bild
zusammengesetzt (`symboltables_<key>_<image>`, `bestand.md:149`). Fix: `config.file` optional mit Defaults; Bildtexte als
generierte Datentabelle (L10N-005), nicht als ARB-Schlüssel je Bild.

### MINOR

- **m1** `ARC-010` (`spec/01:18`: Generate „ausschließlich“ in drei `generated/`-Ordnern) vs. TOOL-014 (Block in
  `gcw_core/pubspec.yaml`) und L10N-006 (`app_en.arb`). Ausnahmen in ARC-010 aufzählen.
- **m2** Szenario 6 ändert `ios/Runner/Info.plist` von Hand (`zielbild.md:185`) vs. L10N-010 (Locales abgeleitet). Generator
  oder Test für `CFBundleLocalizations` (schon im Vor-Review m12, unverändert).
- **m3** IDs: 22 nicht `snake_case` (`hashes_sha3.224`, `rsa_e.checker`, `mersenne-fermat_*`), 2 doppelte volle IDs
  (`iau_constellation` 2×, `registry.dart:2649`; `TauDecimalRange` mit Präfix `pi_`, `registry.dart:11829`). TOOL-003/016
  brauchen dafür Aliase; `id_map.csv`/`id_collisions.csv` (216 Zeilen) der UI-Spec werden im Arc nur in `ui-abgleich.md:101` genannt.
- **m4** 6 Testdateien ohne `_test.dart` mit 15 `test(` laufen nie (`ip_address.dart`, `jabcode.dart`, `judoon-test.dart` …).
- **m5** Zahl „~1.182 Tools“ überzeichnet: 118 Selections + 8 App-Seiten sind keine Tools (1.056).
- **m6** Spec-Verben: `MUSS NICHT` heißt im Deutschen „braucht nicht“; zugleich stehen „darf nicht“, „unzulässig“,
  „dürfen nur“ als Pflichten (z. B. ARC-003, BUILD-004) gegen `spec/README` („nur diese Verben“). Auf `DARF NICHT` vereinheitlichen.
- **m7** Zwei Ausführungswege: `codec.encode/decode` (TOOL-006) und `run()` (TOOL-022); welcher wird bei Modus-Tools gerufen?
  Festlegen: `run()` delegiert an `codec` nach `modeField`.
- **m8** Dateien: ADR-0010 „Dateien → 501“ vs. ADR-0020 `Bytes` base64. Eine Grenze festlegen (z. B. ≤ 1 MB base64 erlaubt).
- **m9** `assets/tokens/` ist in `pubspec.yaml:110` deklariert, der Inhalt (`/assets/tokens/mapbox`) gitignored: frischer Clone
  baut nicht ohne Token-Datei, und das Token liegt im Web-Bundle offen. ADR-0013 sagt nur „Token außerhalb des Widgets“.
- **m10** Exakte Pins (DEP-003) plus Lockfile = Doppelpflege (Vor-Review m10, unverändert).

## 5. Muster über alle Kategorien

| Kategorie | Tools | STANDARD | Ausnahmen (→ 501) | 501-Anteil | Logik-Wurzeln mit Tests | UI-gekoppelte Logikdateien |
|---|---|---|---|---|---|---|
| crypto_and_encodings | 205 | 191 | 14 | 6,8 % | 97/113 | 6 |
| science_and_technology | 387 | 361 | 26 | 6,7 % | 37/136 | 9 |
| coords | 37 | 36 | 1 | 2,7 % | 44/65 | 7 |
| images_and_files | 17 | 0 | 17 | 100 % | 8/15 | 11 |
| games | 15 | 7 | 8 | 53 % | 12/14 | 4 |
| general_tools | 14 | 12 | 2 | 14 % | 2/2 | 1 |
| wherigo / formula_solver / uncategorized | 4 / 1 / 2 | 3 / 0 / 2 | 1 / 1 / 0 | – | 2/3, 1/1, 0/2 | 1 / 0 / 0 |
| symbol_tables | 374 | 0 | 372 Daten + 2 Vollbild | 100 % | 1/2 | 2 |
| **Summe** | **1.056** | **612** | **444** | **42,0 %** | **204/353 (58 %)** | **41/806 (5,1 %)** |

Quellen: `tool_inventory.csv` (Klassifikation), eigene Zählung über alle 1.532 Tool-Dateien (Importe von `material_ui`,
`flutter`, `dart:ui`, `application/`, `common_widgets/`, `Prefs.`), `test/tools/**`. Eigene Marker-Zählung bestätigt die
Größenordnung: 579 (Ordnerebene) bis 616 (Dateiebene) Einträge ohne Karte/Painter/Datei/Audio.

**Was sich wiederholt (trägt den Entwurf):** 612 STANDARD-Tools folgen „Column + GCWOutput“; 191 nutzen
`GCWTwoOptionsSwitch` (T5-Kandidaten), 331 `GCWColumnedMultilineOutput` (→ `TableData`), 137 `GCWDropDown`. Logik ist zu
95 % rein; Tests sind tabellengetrieben und brauchen nur den Import-Tausch. Familien decken 375 Mitglieder in 25 Familien.

**Was ausbricht:** (1) **Async**: 233 Einträge mit `GCWAsyncExecuter` (B1). (2) **Karte als Ausgabe**: 33 STANDARD-Tools
(30 in `coords`) zeigen `GCWMapView` – serverfähig über `Coordinate`, aber `CustomBody`-Anteil in der UI. (3) **Painter**:
36 Ausnahmen mit Painter-Marker, dazu 23 Segment-Familienmitglieder. (4) **Dateien/Bilder**: `images_and_files` komplett.
(5) **Cross-Tool-Kopplung** (M3) und `common_widgets → tools` (12 Dateien). (6) **Daten als Quelltext** in
`science_and_technology` (18 der 23 Dateien > 100 KB). (7) **Tests**: `science_and_technology` nur 27 % der Logik-Wurzeln.

**Migration (Frage 7)** – nach `family_members.csv` und `tool_inventory.csv`:

| Klasse | Anzahl | Automatisierbar | Bemerkung |
|---|---|---|---|
| Symboltabellen | 372 | hoch (Generator) | `config.file` optional machen (M9) |
| Familienmitglieder | 375 (352 STD, 22 SPECIAL, 1 UNK) | hoch nach 25 handgebauten Familien | Zahlenfolgen brauchen B1 (async) |
| Einzeltools STANDARD | 260 | mittel (skript- oder KI-gestützt) | Glue aus `build()` → `model`/`form`/`run` neu formulieren |
| Einzeltools Ausnahmen | 49 (37 SPECIAL, 8 FULLSCREEN, 4 UNKNOWN) | niedrig | Handarbeit, `CustomBody` |

Der Deskriptor **erzwingt eine Neuformulierung** jeder View: Widgets werden nicht „umgezogen“ (P5-Wortlaut), sondern aus
`build()` in Modell, Form und `run()` übersetzt. Logik (765 reine Dateien) und Tests sind kopierbar. Realistisch ~70 %
automatisiert (Symbol + Familie + Logik/Tests), ~30 % Handarbeit; das ist mit dem Entwurf vereinbar, wenn ADR-0001
„Umzug der Views“ ehrlich als „Neubau der Views, Umzug der Logik“ benennt.

**Risiken aus Daten und Libs (Frage 6):**

| Risiko | Beleg | Folge | Gegenmaßnahme |
|---|---|---|---|
| 23,4 MB Dart-Daten | 23 Dateien > 100 KB; `primes.dart` 7,2 MB + `primes_list.dart` 0,85 MB doppelt | Compile-Zeit, Generator (M5), Web-Bundle | TOOL-021 + async `run` (B1); Primzahldaten zusammenführen |
| 374 Symboltabellen, 12,1 MB | 377 ZIP, 85 `config.file` | Generator-Annahmen falsch (M9) | Schema mit Defaults, Datentest TEST-011 |
| 4 Git-Forks ohne `ref` | `pubspec.yaml:16–68` | nicht reproduzierbar, Lock veraltet | Commit-Pin, Lock versionieren |
| `material_ui: any` | `pubspec.yaml:76`; 696 Importdateien, 14 davon in `logic/` | Bruch bei Wochenrelease, Flutter-Import in „Logik“ | Pin + `ui_kit`-Barrel; Importtest muss `material_ui`/`cupertino_ui` mitprüfen |
| `r_scan`/`unrar_file` | Release 2021, Einzel-Forks (ADR-0011) | Plugin-Build bricht bei SDK-/AGP-Update | Wrapper + Capability; Ersatz oder Funktionsverzicht entscheiden (A-16) |

## 6. Build-Pipeline

**Bedarf: zwingend.** Gründe: (a) T2 verlangt einen Generator, der „im Build automatisch läuft“; eingecheckte Generate
(`tool_entries`, Familien, Katalog, `pubspec`-Block, OpenAPI) driften ohne Gate. (b) Nur ein Job **mit reinem Dart-SDK**
(ohne Flutter) beweist P2 „Kern flutterfrei“ dauerhaft – das löst zugleich S-1b und entschärft M3/M4 des Vor-Reviews (Q-11).
(c) `material_ui` erscheint wöchentlich; Web/Wasm-Bruch fällt sonst erst beim Release auf. (d) Drei Pakete, drei
Testbefehle – Hobby-Reviewer vergessen einen.

**Stufen** (an UI `10-tests.md` TST-17–19 angelehnt):

| Stufe | Auslöser | Pflicht | Prüfungen | Zielzeit |
|---|---|---|---|---|
| PR-Gate | jeder PR | **Pflicht** | `dart pub get --enforce-lockfile`; `dart format --set-exit-if-changed`; `dart run tool/gen.dart --check`; **Dart-Image**: `dart analyze` + `dart test` für `gcw_core`/`gcw_server`, `dart compile exe` Server; **Flutter-Image**: `flutter analyze`, `flutter test --exclude-tags golden,slow` (Smoke `sample`), Architektur-/Abhängigkeitstests | ≤ 15 min |
| main / Nacht | Merge oder Zeitplan | Pflicht (nicht blockierend) | volle Smoke-Matrix, Goldens, `flutter build web --wasm` + JS, Bundle-Report, Contract-Tests REST, `flutter build apk --flavor nightly` (unsigniert) | ≤ 60 min |
| Tag / Release | Tag `v*` | optional | signierte AAB `normal`/`gold`, Web-Artefakt, Server-Binary; iOS **manuell** (kein macOS-Runner) | – |

**Artefakte:** Web-Build (zip), Bundle-Report (Text), Server-Binary, OpenAPI-JSON, Testbericht; Release: AAB je Flavor.
**Caching:** Pub-Cache (Schlüssel: Hash von `pubspec.lock`), Flutter-SDK im Image fixiert, Gradle-Cache nur Nacht/Tag.
**Secrets:** Keystore + Passwörter nur in Tag-Pipeline, geschützte Tags; Mapbox-Token (m9) als Secret, in PRs durch Stub
ersetzt; Crowdin-Token nicht in CI (manueller Prozess bleibt). Keine Secrets in PR-Läufen aus Forks.
**Codeberg:** laut docs.codeberg.org/ci Woodpecker (Freischaltung nötig) und Forgejo Actions (gehostet eingeschränkt, enge
Ressourcen-/Zeitlimits), nur Linux. Konkrete Limits unverifiziert → PR-Gate klein halten, Nacht ggf. auf eigenem Runner.
**Prototyp in CI (Pflicht):** `gen --check`, Core/Server mit reinem Dart-Image (`dart test`, `dart compile exe`),
`flutter analyze` + `flutter test` (ein `pumpTool` je Tool), einmal `flutter build web --wasm`. Android/iOS-Builds nicht.
**Aufwand:** eine YAML-Datei (~100 Zeilen), zwei Images, einmalig ~1–2 Abende; laufend: Image-Update bei Flutter-Release.
**Nebenwirkung P1:** Falls F-Droid aus Tags baut (unverifiziert, `fastlane/metadata/android`), müssen Flavors dort nachgezogen werden.

## 7. Wartbarkeit für das Hobby-Team

1. **Job-Modell übernehmen statt erfinden:** UI ERR-77…88 ist fertig spezifiziert; Arc nur auf `GcwObservable` umstellen.
2. **Symboltabelle = ein Ordner** (Assets + Texte zusammen), `config.file` optional → 372 Ordner ohne Handarbeit.
3. **Definition ohne Daten-Import** (M5): Metadaten schnell generierbar, Daten nur über Lader/Assets.
4. **Ein Lockfile statt exakter Pins** (m10): Caret-Constraints + versioniertes Lock + `--enforce-lockfile`.
5. **Q-11 nach CI entscheiden:** Mit dem Dart-Image-Job ist „View im Tool-Ordner“ (ein Ort je Tool) prüfbar sicher; das spart
   den geteilten Tool-Ordner bei 72 Ausnahmen + 33 Karten-Tools.
6. **Gemeinsame Logik vorab extrahieren** (M3): eine Liste der 157 Ziele, dann Familien-Migration.
7. **Verbformen vereinheitlichen** (m6): Agents und Menschen lesen „MUSS NICHT“ unterschiedlich.
8. **Smoke-Matrix stufen** wie UI TST-17–19: PR `sample`, Nacht `full`.

## 8. Top 10 Empfehlungen

1. ADR „Asynchrone Ausführung“ (ersetzt teilweise 0020): `FutureOr<Result<ToolOutput>> run(model, ctx)` mit `AssetSource`,
   `JobSink`, Abbruch, Zeitlimit; Spike S-6b (B1).
2. A-18 entscheiden: Symboltabellen liefern Schlüsselliste/Text → 501-Anteil 10,5 % statt 42,0 % (M1).
3. CI-Pflicht beschließen (Q-10) mit PR-Gate inkl. reinem Dart-Image (§6, M7).
4. TOOL-001 nach Einzeltool/Familie/Datensatz trennen; Symboltabelle in einen Ordner (M2, M9).
5. NAV-002 um Unterrouten ergänzen, `subRoutes` in TOOL-002; DELTA-Zeile nachtragen (M4).
6. Textkatalog je Locale aufteilen und `deferred` laden (M6).
7. Migrationsvorstufe „Shared-Extraktion“ für 157 Cross-Import-Ziele in Runde 7 aufnehmen (M3).
8. S-4 mit realen Datendateien wiederholen; Regel „Definition importiert keine Daten“ (M5).
9. Abhängigkeiten reproduzierbar machen: Forks pinnen, Lock versionieren, Lizenzliste aus Lock generieren; Q4 → teilweise (M8).
10. Statusangaben korrigieren: U1, U3, Q4 → teilweise; Z2 → adressiert; T1/T2/U5/P2/P5 als „umgedeutet“ kennzeichnen (§3).

## 9. Nicht verifiziert

- Laufzeit des Generators mit echten 1.056 Definitionen und 23 MB Daten (nur aus S-4 synthetisch abgeleitet).
- Ob `flutter build web --wasm` `deferred` aufteilt (UI WEB-40; S-3 offen); welches Paket `js 0.7.2` zieht.
- Ob das lokale `pubspec.lock` älter oder neuer als `pubspec.yaml` ist; nur die Inkonsistenz ist belegt.
- Codeberg-CI-Limits (CPU/RAM/Zeit) und ob Flutter-Builds hineinpassen; Quelle nur Dokumentationsseiten, nicht getestet.
- F-Droid-Nutzung (nur aus `fastlane/metadata/android` geschlossen).
- Marker-Zählungen sind Regex-basiert (z. B. `CustomPainter|Canvas`); Dateien > 300 KB nur in den ersten 60 Zeilen geprüft.
  Abweichungen ±1 bei den Ausnahmen (72) durch PowerShell-Zählweise möglich.
- Lizenzen der 188 Lock-Pakete: nicht geprüft.

## 10. Prüfumfang

| Bereich | Umfang |
|---|---|
| Registry | `registry.dart` vollständig geparst: 1.182 Einträge, IDs, Präfixe, Kategorien, Lizenztypen (388 Einträge mit Lizenz), Beta, Aliase |
| Tool-Code | alle 1.532 `.dart` unter `lib/tools` auf Importe und 22 Marker gescannt (16 Großdateien nur Kopf); 506 Wurzeln, 10 Kategorien, 25 Familien |
| App/Kit/Utils | 161 + 98 + 29 Dateien auf Importe, Flutter-Kopplung, Tool-Importe, globale Hooks gescannt |
| Tests | 348 `.dart` + 235 Fixtures: Importe, `test(`/`group(`/`testWidgets(`, Benennung, Zuordnung zu Wurzeln |
| Build/Plattform | `pubspec.yaml` (500 Z.), `pubspec.lock` (1.498 Z.), `analysis_options.yaml`, `android/app/build.gradle.kts`, `gcw_server/pubspec.yaml` + Importe, `.gitignore` (Treffer), Dateilisten `android/`, `ios/`, `fastlane/`, `external_helpers/`, `doc/` |
| UI-Spec | Überschriften aller 15 Kapitel; Regelzeilen gezählt; vollständig gelesen: `10-tests.md` §2, `07-fehler.md` §11, `09-tools.md` §7; gezielte Suchen in 01/03/06/08/09; CSVs vollständig ausgewertet: `tool_inventory` (1.182), `exception_facts` (80), `family_members` (375), `id_collisions` (216), `multidecoder_adapters` (47), `group_members` (1.175) |
| Arc | vollständig: `README`, `bestand`, `anforderungen`, `zielbild`, ADR-0002/0003/0004/0005/0006/0008/0010/0011/0019/0020/0021/0022, Spec 01–13 + Landkarte, Spikes README/S-2/S-4; Entscheidungsteil: ADR-0001/0007/0009/0012–0018; Auszüge: `offene-fragen`, `stand-der-technik`, Vor-Review |
| Nicht gelesen | Handbuch/Prototyp der UI, UI-Spec 02/04/04a/05 inhaltlich, `ui-abgleich.md` (nur Treffer), Asset-Inhalte, sensible Dateien |

Befehle: `git ls-files`, PowerShell `Select-String`/`[IO.File]::ReadAllText`/`Import-Csv -Delimiter ';'`, `git status`,
`git log -1`. Abweichung von der Schreibregel: Während der Analyse wurden zwei Zwischendateien
(`reg.xml`, `files.xml`) im OpenCode-Temp-Ordner außerhalb des Projekts angelegt und sofort wieder gelöscht (geprüft).
