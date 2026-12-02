# Bestand – Kennzahlen und Befunde

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Entwurf (Runde 0) · Datum: 2026-11-30 · Betrifft: alle (Grundlage für T1–T6, U1–U7, Q1–Q4, P1–P5)

Alle Zahlen sind mit den genannten Befehlen im Projektwurzelverzeichnis ermittelt. „Unverifiziert" heißt:
nicht durch Ausführung bestätigt, nur aus Code gelesen.

## 1. Kennzahlen

| Kennzahl | Wert | Ermittlung |
|---|---|---|
| Registry | 12.314 Zeilen, 499.601 Bytes, 584 `import`-Zeilen | `Measure-Object -Line`, `Length` |
| Registry-Einträge | **810** `GCWTool(` + **372** `GCWSymbolTableTool(` = **1.182** = **1.056 Tools** + 118 Selections + 8 App-Seiten | `Select-String`; Review-Vollzählung |
| Lizenzangaben in der Registry | 1.158 `ToolLicense*`-Vorkommen | `Select-String 'ToolLicense'` |
| Tool-Ordner | 889 Ordner mit `.dart`, 1.532 `.dart`-Dateien, **506 Tool-Wurzeln** (Eltern von `logic/`/`widget/`) | `Get-ChildItem lib/tools -Recurse`, Review |
| `widget/`- bzw. `logic/`-Ordner | 480 bzw. 353 | `-Filter widget` / `logic` |
| Kategorien | 10 Verzeichnisse, `ToolCategory`-Enum mit 9 Werten | `lib/tools`, `gcw_tool.dart:27` |
| Hauptliste | `_mainToolTypes` ≈ 328 Typen, `_categoryToolTypes` 9 Typen | `all_tools_view.dart:629–970` |
| i18n | 23 Sprachdateien, **17 aktive Locales** (`SUPPORTED_LOCALES`), `en.json` 530.950 Bytes, **8.359 Schlüssel**, **0** `.arb` | `i18n/assets`, `supported_locales.dart`, `Select-String` |
| `i18n(...)`-Aufrufe | **3.697** | `Select-String '\bi18n\('` |
| Suchtexte | 24 JSON-Dateien (common + 23 Locales), je ~50 KB, getrennt von i18n | `searchstrings/assets` |
| Asset-Einträge in `pubspec.yaml` | **386** (davon ~374 Symboltabellen-Ordner) | `Select-String '^    - (assets\|lib)/'` |
| Symboltabellen | 374 Ordner, 377 ZIPs (`*_encryption.zip`), **85** mit `config.file`, 372 Registry-Einträge | Dateizählung |
| Tests | 583 Dateien (348 `.dart`), **874** `test(`, **2** `testWidgets(` – beide auskommentiert, **0 aktive UI-Tests** | `Select-String`, Datei gelesen |
| Fehlerbehandlung | 209 `try {`, 174 `catch (`, **52** `catch (e) {}`; **kein** `FlutterError.onError`, `ErrorWidget.builder`, `runZonedGuarded` | `Select-String` |
| Persistenz | 42 Pref-Konstanten, 303 `Prefs.`-Aufrufe, 24 Tool-Dateien mit `Prefs.` | `preferences.dart`, `Select-String` |
| Abhängigkeiten | 57 `dependencies` + 7 `dev_dependencies`, **4 Git-Abhängigkeiten** | `pubspec.yaml` |
| Koordinatenformate | 30 Formatordner, 37 `part`-Direktiven, 30 Einträge in `allCoordinateWidgetInfos` | `gcw_coords.dart` |
| Zahlenfolgen | 37 `NumberSequencesMode`-Werte, 37 Einträge in `NUMBERSEQUENCES`, 222 Registry-IDs `numbersequence_*` | `number_sequence.dart:86` |
| Multitool (MultiDecoder) | 50 Adapter-Dateien, zentrale Liste `_mdtToolsRegistry` | `multi_decoder/widget` |
| Deep Links | Schema `BASE_URL + '/#/' + (alias\|id)`, Query-Parameter | `deeplink_utils.dart` |
| Lazy Loading | **0** `deferred as`-Importe | `Select-String` |
| Web-Plattform | Verzeichnis `web/` fehlt und ist in `.gitignore` (Zeile 84); `/pubspec.lock` ebenfalls ignoriert | `.gitignore` |
| Build-Varianten | keine `productFlavors`, feste `applicationId`, kein App-Link-Intent-Filter | `android/app/build.gradle.kts`, `AndroidManifest.xml` |
| Server | `gcw_server/`: 36 + 51 Zeilen, 5 API-Mapper, shelf auf `localhost:4044` | `gcw_server/**` |

Größte Dart-Dateien (Byte): `primes.dart` 7,2 MB, `iata_icao.dart` 1,3 MB, `lucky_numbers.dart` 1,1 MB,
`pi/phi/e/sqrt*/silver_ratio` je ~1,0–1,1 MB. Diese Daten liegen als Dart-Quelltext vor, nicht als Asset.

## 2. Ist-Architektur (Schichten)

```
lib/
├─ main.dart                 Start, Prefs.init, Sprache, Provider, MaterialApp
├─ application/              Registry, Navigation, Tabs, i18n, Suche, Theme, Settings, Web-API,
│                            alle Selector-Listen und Tool-Lizenz-Widgets   (230 Dateien)
├─ common_widgets/           „UI-Kit" ohne eigenen Vertrag                     (98 Dateien)
├─ tools/<kategorie>/<tool>/{logic,widget,persistence,api_mapper}
└─ utils/                    Hilfsfunktionen, teils Flutter-abhängig           (29 Dateien)
```

Es gibt **keine** Schichtengrenze: `registry.dart` importiert 584 Dateien aus `tools/` und
`category_views/`; `app_localizations.dart` importiert die Registry; Tools importieren `application/i18n`,
`common_widgets` und `utils`; `utils/ui_dependent_utils` importiert Material. Es entstehen Zyklen
(`tools → application/i18n → registry → tools`), die nur durch globale Variablen und `part`-Dateien
beherrschbar bleiben.

**Globaler Zustand:** `registeredTools` (global, veränderlich), `AppLanguage`, `TabsModel`,
`NavigationService.instance`, `multiDecoderTools`, `themeColors()`-Funktion, `Prefs`-Singleton.
`refreshRegistry()` setzt die Liste auf `[]` (`registry.dart:12444`); bei jedem Sprachwechsel wird sie
über `initializeRegistry(context)` neu aufgebaut (`app_localizations.dart:42`).
`refreshToolLists()` leert die gecachten Listen (`all_tools_view.dart:975`).

## 3. Tool-Modell und Registrierung (T1–T6)

**Ein Tool ist ein `GCWTool`-Eintrag**, kein Ordner. Der Eintrag hält: Widget-Instanz, `id`,
optionale `id_prefix`, `categories`, `searchKeys`, `iconPath`, `licenses`, `deeplinkAlias`,
`toolBarItemList`, `isBeta`, `helpSearchString`, Anzeige-Flags. `longId = className + '_' + id`
(`gcw_tool.dart:135`) ist der Schlüssel für Favoriten und Nutzungszähler.
`toolName`, `description`, `example` werden beim Registry-Aufbau aus `id + '_title'|'_description'|'_example'`
gesetzt (`registry.dart:12425–12438`), fehlende Texte werden mit `try/catch {}` verschluckt.

**Was ein neues Tool heute anfassen muss** (belegt an ROT-13 und Zahlenfolgen):

| Stelle | Aufwand |
|---|---|
| `lib/application/registry.dart` | 1 Import + 1 Eintrag (bei Symboltabellen: `GCWSymbolTableTool`) |
| `lib/application/category_views/all_tools_view.dart` | 1 Import + 1 Typ in `_mainToolTypes` (sonst nicht auf der Startseite) |
| Selector-Liste der Familie | 1 Import + 1 Typ im `filterTools`-Set (Reihenfolge = Registry-Reihenfolge) |
| `lib/application/i18n/assets/en.json` (+ alle 22 Locales) | 2–3 Schlüssel, 8.359 Schlüssel gesamt |
| `lib/application/searchstrings/assets/*.json` | optionale Suchbegriffe, 24 Dateien |
| `pubspec.yaml` | Asset-Ordner, 386 Einträge |
| ggf. `gcw_tool.dart`/`all_tools_view.dart`-Sets | weitere zentrale Listen |

Damit ist **T1 (ein Ordner) klar verletzt**. **T2** ebenfalls: die Registry ist ein 12k-Zeilen-Literal,
`all_tools_view.dart` ein zweites 983-Zeilen-Register derselben Tools.

**T3 (Reihenfolge):** `sortTools` sortiert alphabetisch oder nach Nutzungszähler
(`gcw_tool.dart:380–420`). Selector-Listen und `filterTools` behalten dagegen die
**Registry-Reihenfolge** (`gcw_toollist.dart:199`). Die Reihenfolge ist damit implizit an die
Einfügereihenfolge im Literal gebunden; die Startseiten-Sets sind zusätzlich unsortiert deklariert
und werden erst durch `sortTools` normalisiert.

**T4 (Plugin im Kleinen):**
- *Multitool:* `MultiDecoder` hat 50 eigene Adapter-Dateien (`md_tool_*.dart`) mit je einem
  `AbstractMultiDecoderTool` (Callback `onDecode`, `requiresKey`, `optionalKey`, `options`),
  einer zentralen Konstante `_mdtToolsRegistry` (`md_tools.dart`) und einem eigenen
  Persistenzmodell (`MultiDecoderToolEntity`, Pref `multidecoder_tools`).
  Ein neuer Eintrag braucht Adapterdatei + Eintrag in der zentralen Liste + ggf. Übersetzung.
- *Zahlenfolgen:* 37 `NumberSequencesMode`-Werte, eine zentrale `Map<Mode, (title, sequence)>`,
  je Folge 5 Widget-Klassen (Check/Digits/Range/Nth/Contains) in einer Datei, je Folge eine
  Selector-Liste, 222 Registry-IDs, Einträge in `NumberSequenceSelection`. Neue Folge = Änderungen
  an ~8 Stellen. Der Familien-Gedanke existiert, die Registrierung ist aber zentral.
- *Irrationale Zahlen:* je Zahl ein eigenes Tool mit ~1 MB Dart-Daten (`pi.dart`, `e.dart`, `phi.dart` …).
- *Koordinatenformate:* 30 Formate als `part` der einen Datei `gcw_coords.dart` (37 `part`-Zeilen),
  je Format ein `GCWCoordWidgetInfo`-Eintrag in `allCoordinateWidgetInfos` plus Enum/Formatdefinition.
  Neues Format = zentrale Datei ändern.

**T5 (Encode/Decode):** Es gibt keinen Tool-Vertrag dafür. `AbstractRotation` kapselt Rotationen
(`base_rot.dart`, Funktion `rotate`), andere Tools haben `GCWOnOffSwitch`/`GCWTwoOptionsSwitch` und
eigene `if`-Zweige. Web-API-Mapper kennen ein `mode`-Enum (`api_mapper.dart`), aber nur 5 Tools haben
einen Mapper. Tools ohne Struktur sind nicht unterscheidbar.

**T6 (Assets):** Symboltabellen werden als ZIP je Ordner geladen; die Dateiliste kommt aus
`AssetManifest.listAssets()` (`symbol_table_data.dart:176–184`) – das ist die einzige echte
„alle Dateien aus Ordner"-Mechanik im Bestand. Trotzdem: 374 `pubspec`-Zeilen, je Tabelle ein
Registry-Eintrag, `logo.png`-Konvention, i18n-Schlüssel je Bild (`symboltables_<key>_<image>`).

## 4. UI, Zustand, Navigation (U1–U7)

**U1 (Rahmen):** `GCWTool` ist gleichzeitig Seite und Rahmen: `Scaffold` + `AppBar` + Popup-Menü +
Scroll-View (`gcw_tool.dart:207–228`). Jedes Tool ist ein `StatefulWidget` und baut seine Oberfläche
selbst aus `common_widgets` und direkten Material-Widgets. Ein GUI-Austausch ohne Anfassen der
Tool-Ordner ist nicht möglich. `GCWSelection` ist eine leere Marker-Basisklasse (`gcw_selection.dart`).

**U2 (IDs/Zustand):** Tool-IDs sind stabil (`id`), Feld-IDs existieren nicht. Eingabewerte liegen in
`State`-Feldern und `TextEditingController`s; sie werden beim Tab-Wechsel nicht zentral gespeichert.
Nur 24 Tool-Dateien nutzen `Prefs` – überwiegend für Listen (Multitool, Formelrechner, Karten,
Randomizer), nicht für Eingabewerte. Ein „gigantisches JSON" gibt es heute nicht, dafür gar keinen
einheitlichen Eingabespeicher.

**U3 (Tabs):** `TabsModel` (198 Zeilen) hält `List<TabInfo>` im Speicher, je Tab ein eigener
`Navigator` mit `GlobalKey`, Darstellung über `IndexedStack` (`all_tools_view.dart:561–566`).
Ein Tab entsteht per Langdruck auf einen Listeneintrag (`gcw_toollist.dart:96–101`) oder per
„In neuen Tab kopieren" (`gcw_tool.dart:294–302`). `clone()` erzeugt einen neuen `GCWTool` um
**dasselbe** Tool-Widget. Persistiert wird nur der zuletzt gewählte Startseiten-Reiter
(`tabs_last_viewed_tab`), nicht der Tab-Inhalt. „Eingaben von Tab A nach Tab B übernehmen" existiert
nicht – nur die App-Zwischenablage.

**Jobs (U3/Q2, Messung 2026-12-01):** **23** asynchrone Job-Funktionen in **20** Dateien
(`Future<…> …Async(GCWAsyncExecuterParameters`), 25 × `DoubleText(PROGRESS, …)`, 3 ×
`IntegerText(PROGRESS_COUNT, …)`, **144** Treffer auf `sendAsyncPort`, 96 auf
`GCWAsyncExecuterParameters`. `gcw_async_executer.dart` hat **224** Zeilen: ein globales `_isolate`,
`Isolate.spawn` + `ReceivePort`, drei fast identische Fortschrittsringe, feste Farben/Maße
(`Colors.amber`, 230 × 150), `Navigator.pop` im `build()` und einen Web-Sonderpfad (`webProgress`).
Die Logik führt globale Zähler (`_currentCombination`, `_nextSendStep`) und kennt den `SendPort`.
→ ADR-0034 (Job-Stream) ersetzt `JobSink`/Token/`checkpoint` aus ADR-0024.

**U4 (Persistenz):** `prefs` 4.2.0 (Wrapper um `shared_preferences`), flache String-Schlüssel,
`ALL_PREFERENCES` als Liste für Sicherung/Wiederherstellung (`preferences.dart:44`), Sicherung als
JSON-Dump aller Prefs (`settings_saverestore.dart`). Keine Schema-Version, keine typisierten Records,
keine Trennung von Einstellungen/Tool-Daten/Verlauf. 303 `Prefs.`-Aufrufe im Code.

**U5 (i18n/Suche):** 8.359 Schlüssel in `en.json`, geladen als `Map<String,String>`
(`app_localizations.dart:50–62`), Zugriff über die globale Funktion
`i18n(context, key, parameters: [...])` mit `%s1`-Substitution. Schlüssel werden **zusammengesetzt**:
`tool.id + '_title'` (`registry.dart:12426`), `'symboltables_' + symbolKey + '_' + imageKey`
(`symbol_table_data.dart:158`). Fehlt ein Schlüssel, liefert `i18n` `''` (kein Fehler).
Suche: je Eintrag `searchKeys`, separat geladene JSON-Dateien, beim Start zu einem
`indexedSearchStrings`-String zusammengebaut (`search_strings.dart:51–83`); die Suche filtert
`registeredTools` per Substring (`all_tools_view.dart:616–626`). Kein ARB, kein `intl`-Message-Format,
keine generierte Typsicherheit.

**U6 (Theme):** `theme.dart` mischt Konstanten (`DEFAULT_MARGIN`, `DEFAULT_LISTITEM_SIZE`) und
Funktionen (`gcwTextStyle()` mit festem `fontFamily: 'Roboto'`), Farben kommen aus
`themeColors()`/`ThemeColors`. Keine zentrale Metrics-/Token-Klasse.

**U7 (Spezialkomponenten):**
- `GCWCoords`: 30 Formate als `part`, je Format ein `GCWCoordWidgetInfo` (Widget + Logik + Parser).
  Auto-Erkennung beim Einfügen existiert (`gcw_coords_paste_button.dart`, „recognizedFormats").
- `GCWMapView`: 1.241 Zeilen in einer Datei; mischt Kartenlayer (OSM/Mapbox + Token aus
  `assets/tokens/`), Standortberechtigung, Zeichnen, Marker-Popups, Datei-Import (GPX/KML/KMZ/JSON),
  Persistenz (`MapViewPersistenceAdapter`). Nicht von Tool-Logik getrennt.
- `GCWColumnedMultilineOutput`: `List<List<Object?>>` mit TODO im Code („Is input data type correctly
  defined?"), `maxRowLimit` 150, `flexValues` als Layout-Parameter.
- Segmentanzeige: `segmentdisplay_painter.dart` + Asset-Bilder je Segmentanzahl, Logik in
  `_common/logic/segment_display.dart`; Painter ist direkt im Widget verankert.
- Formelrechner: `formula_parser.dart` (29 KB, reines Dart) und `formula_painter.dart` (30 KB),
  Widget 33 KB (`formula_solver_formulas.dart`, `part` der Gruppen-Datei). Für Parser und Painter
  existieren Tests (`test/tools/formula_solver/logic/`) – brauchbares Sicherheitsnetz.

## 5. Qualität (Q1–Q4)

**Q1 (Fehler):** Kein typisiertes Fehlermodell, keine globalen Hooks. 52 leere `catch`-Blöcke,
174 `catch` gesamt. Fehlende Übersetzungen werden still zu `''`. Fehler werden ad hoc als
`showSnackBar`/Dialog gezeigt; Logik liefert `null`, `''` oder Defaults. Ein Absturz im Widget-Baum
führt zum Flutter-Standard (roter Bildschirm), weil `ErrorWidget.builder` nicht gesetzt ist.

**Q2 (UI-Tests):** Die einzigen beiden `testWidgets` stehen **auskommentiert** in
`test/tools/coords/variable_coordinate/widget/variable_coordinate_testx.dart`; der Test-Helfer
`test/_test_utils/test_widget_utils.dart` ist ebenfalls vollständig auskommentiert. Es gibt **0 aktive
UI-Tests**, keinen Harnisch, keine Golden-Tests, keine Tool-GUI-Abdeckung.

**Q3 (Logiktests):** 874 `test(`-Aufrufe, tabellengetrieben über
`List<Map<String, Object?>>` (z. B. `abaddon_test.dart`), meist mit `flutter_test` auch für reine
Logik. Viele `logic/`-Dateien sind nicht flutterfrei: `symbol_table_data.dart` nutzt `dart:ui` und
`i18n(context)`, `number_sequence.dart` importiert `common_widgets/async_executer`.

**Q4 (Abhängigkeiten):** 57 `dependencies` + 7 `dev_dependencies`, 4 Git-Fork-Abhängigkeiten (`code_text_field`, `flutter_dtmf`,
`r_scan`, `unrar_file`), `material_ui: any` (aufgelöst 1.11.0) und `cupertino_ui: any` (1.0.2),
`prefs` 4.2.0, `provider` 6.1.5+1, `shelf` 1.4.3 **in der App**. `pubspec.lock` ist nicht versioniert
(`.gitignore`). Lizenz des Projekts: `LICENSE` (GPL, 41 KB) – Kompatibilität je Paket ungeprüft.

## 6. Plattform und Betrieb (P1–P5)

**P1 (Build-Varianten):** `android/app/build.gradle.kts` hat keine `productFlavors`, feste
`applicationId de.sman42.gc_wizard`; Gold/Nightly unterscheiden sich heute über App-Name/Logo
(`GCWPackageInfo`, `applogoFilename()`), nicht über Konfiguration. Kein `--dart-define`-Schema.

**P2 (Server):** `gcw_server` startet shelf auf `localhost:4044`, parst die URL und ruft
`APIMapper`-Instanzen auf (AlphabetValues, Morse, Reverse, RomanNumbers, Rotator). Die Mapper liefern
`Map<String,String>`. **Der Server importiert `application/webapi/deeplinks/deeplinks.dart` – eine
Datei mit Flutter-UI-Importen**; der Kommentar `//problem: dart.ui used` bei
`CoordsFormatconverterAPIMapper` belegt die Grenze. Kein gemeinsames Schema, keine Fehlerabbildung
auf HTTP-Status, kein Bezug zur Registry (die 1.056 Tools sind nicht erreichbar).

**P3 (Deeplinks):** Nur Web-Hash-URLs (`/#/<id>?feld=wert`), Alias-Liste je Tool,
`GCWWebStatefulWidget.webParameter` als Übergabekanal. Android-Manifest hat **keinen**
`VIEW`-Intent-Filter, iOS-`Info.plist` keine URL-Schemes/Associated Domains → „installierte App
öffnet Link" ist nicht umgesetzt. Ein Deeplink auf ein Tool ohne `GCWWebStatefulWidget` verliert die
Parameter.

**P4 (Web):** `web/` fehlt im Repository (`.gitignore` Zeile 84), 0 `deferred as`, eine große
`main.dart.js`. Zusätzlich ~15 MB Dart-Quelltext-Daten (Primzahlen, Pi, IATA) im Bundle.

**P5 (Migration):** Die Trennung `logic/` (353) vs. `widget/` (480) ist eine gute Grundlage, aber
nicht durchgängig: Logik enthält UI-Aufrufe, Widgets enthalten Logik (MapView, Formelrechner).
Automatisierbarkeit ist je Familie unterschiedlich.

## 7. Abhängigkeits-Inventar (Rohdaten für Q4/ADR-0011)

| Paket | Version | Art | Auffälligkeit |
|---|---|---|---|
| `material_ui` / `cupertino_ui` | 1.11.0 / 1.0.2 | hosted, `any` | wöchentliche Releases, `any`-Constraint, im Lock als „transitive" geführt |
| `prefs` | 4.2.0 | hosted | Wrapper um shared_preferences, API wird überall genutzt |
| `provider` | 6.1.5+1 | hosted | globaler Zustand (TabsModel, AppLanguage) |
| `shelf` | 1.4.3 | hosted | nur für `gcw_server`, steht in der App-`pubspec` |
| `code_text_field` | Git (GCWizard-Fork) | Git | eigener Fork |
| `flutter_dtmf` | Git (GCWizard-Fork) | Git | eigener Fork |
| `r_scan` | Git (masewo) | Git | Einzel-Fork |
| `unrar_file` | Git (Makarov96-Fork) | Git | Einzel-Fork |
| `flutter_map` | 8.3.2 (gepinnt) | hosted | Karte, Web-Token-Thema |
| `flutter_midi_engine` | 0.3.0 | hosted | Plattform-Plugin |
| `pointycastle`/`encrypt` | 3.9.1 / 5.0.3 | hosted | Krypto |
| `math_expressions` | 3.2.0 | hosted | Formelrechner |

Unverifiziert: Maintainer-Situation, Release-Kadenz, transitive Last und Lizenzkompatibilität der
einzelnen Pakete. Das ist Aufgabe von ADR-0011 (Runde 2), nicht von Runde 0.

## 8. Stichproben (5.7)

Gelesen und ausgewertet: `main.dart`, `registry.dart` (Anfang, Multitool, Zahlenfolgen,
Symboltabellen, Ende), `gcw_tool.dart`, `tabs.dart`, `all_tools_view.dart`, `gcw_toollist.dart`,
`navigation_service.dart`, `deeplinks.dart`, `api_mapper.dart`, `gcw_web_statefulwidget.dart`,
`app_localizations.dart`, `search_strings.dart`, `preferences.dart`, `default_settings.dart`,
`app_builder.dart`, `gcw_package_info.dart`, `theme.dart`, `gcw_clipboard.dart`,
`settings_saverestore.dart`, `gcw_selection.dart`, `gcw_textfield.dart`, `gcw_output.dart`,
`gcw_columned_multiline_output.dart`, `rot13` (Widget + `base_rot.dart`),
`multi_decoder` (Basis, `md_tools.dart`, Persistenzmodell), `number_sequence.dart`,
`fibonacci.dart`, `symbol_table_data.dart`, `gcw_symbol_table_tool.dart`, `gcw_coords.dart`,
`gcw_mapview.dart` (Kopf), `formula_solver_formulas.dart` (Kopf), `formula_parser.dart` (Kopf),
`gcw_server/*`, `abaddon_test.dart`, `test_widget_utils.dart`, `pubspec.yaml`,
`analysis_options.yaml`, `android/app/build.gradle.kts`, `AndroidManifest.xml`, `.gitignore`.

Nicht gelesen: die 374 Symboltabellen-Assets, alle 1.532 Tool-Dateien, `external_helpers/`,
`fastlane/`, `doc/`, generierte/build-Artefakte.

## 9. Folgen für die Architektur (Kurzschluss)

1. **Tool-Ordner als einzige Quelle** ist die größte Einzelmaßnahme (T1/T2); Registry, Startseiten-
   Sets, Suchtexte und i18n müssen daraus abgeleitet werden – ohne CSV als zweite Wahrheit.
2. **Flutterfreier Kern** ist heute nur in Teilen vorhanden (Formelparser ja, Symboltabellen nein);
   P2 verlangt ihn für alle Tools, nicht nur für 5 Mapper.
3. **Eingabezustand braucht ein Modell** (Feld-IDs, serialisierbar) – das ist zugleich die Grundlage
   für Tabs (U3), Persistenz (U2/U4) und REST (P2).
4. **Fehler und i18n** sind heute „still" (leerer String, leeres catch); beides muss typisiert werden,
   sonst bleiben Q1 und U5 Fassade.
5. **Web und Varianten** sind heute nicht konfiguriert (kein `web/`, keine Flavors, kein Lazy Loading);
   das ist Neubau, nicht Umbau.
