# Review R5-D: Prototyp (`refactoring/arc/prototype/`)
Hinweis: KI-unterstütztes Review, nicht durch Maintainer geprüft
Status: Vorschlag · Datum: 2026-12-02 · Betrifft: P1, P2, P4, Q2–Q4, T1–T5, U1–U8

## 1. Kurzfazit

**Note: 2** (gut, mit sauberen Lücken in Doku-Konsistenz und Demonstrationsumfang).

- Alles läuft: Analyse 0 Hinweise, alle Tests grün, Generator-Check ok, Web-Build, drei Android-Flavors (Debug), Server mit
  allen geprüften Endpunkten. iOS und Gerät/Emulator **nicht geprüft** (kein `ios/`, kein Gerät).
- Architektur (flutterfreier Kern, `sealed` Tool-Arten, zentrale Feldprüfung, typisierte Fehler, Composition Root, ID-basierte
  Tabs) ist sauber und gut kommentiert. Palette stimmt: alle 27 Farbwerte aus `theme.dart` stehen in `refactoring/ui/`.
- Hauptmängel: (a) `README.md`/`HOWTO.md` des Prototyps sind veraltet und widersprechen dem Code (Testzahlen, `secret_store`,
  `flutter_secure_storage`, „keine Unterdrückung“); (b) Fehlerbericht-Opt-in wird nur vorgetäuscht; (c) Handbuch-Ausschnitte
  weichen vom Code ab; (d) einige tote Zustandsschlüssel und eine Leerdatei; (e) viele reale Konzepte fehlen (Abschnitt 5).

## 2. Lauf-Tabelle

Arbeitsverzeichnis `refactoring/arc/prototype/`, Windows, PowerShell. Ausgaben gekürzt.

| Befehl | Ergebnis | Dauer / Bemerkung |
|---|---|---|
| `flutter --version` | Flutter 3.50.0 (stable, Rev. ab2912035e), Dart 3.14.0, DevTools 2.61.0 | AGENTS.md nennt 3.50.1 als Maintainer-Stand; installiert ist **3.50.0**. Nicht aktualisiert (§2.6). |
| `dart test packages/gcw_core` | `+83: All tests passed!` | 3 s. **README sagt 76** |
| `dart test packages/gcw_server` | `+22: All tests passed!` | 4 s. **README sagt 20** |
| `flutter test` (in `packages/gcw_app`) | `+72: All tests passed!` | 29 s. **README sagt 58** |
| `dart run tool/gen.dart --check` (in `packages/gcw_core`) | `check-ok: 11 Tools, 165 Texte in 2 Sprachen, Erweiterungen coordinate_formats=1, unit_categories=1, constants=1, alphabets=1` | **README sagt 136 Texte**; „4 Erweiterungspunkte“ stimmt |
| `flutter analyze` (Wurzel) | `No issues found! (ran in 1.9s)` | ok |
| `flutter build web` (in `packages/gcw_app`) | `Built build\web`, 54 s | Hinweis: `WebAssembly compilation failed due to legacy web imports (dart:html, dart:js ...)`. Das Wasm-Ziel scheitert; Verursacher nicht von Hand ermittelt, in `pubspec.lock` steht `flutter_secure_storage_web` (Verdacht, **unverifiziert**). `main.dart.js` 2,998 MB + 19 Teildateien `main.dart.js_N.part.js` mit zusammen ca. 30 KB. |
| Server `dart run packages/gcw_server/bin/server.dart` | startet: „läuft auf http://127.0.0.1:8080“ | Start < 5 s |
| `GET /health` | 200 `{"status":"ok"}` | ok |
| `GET /openapi.json` | 200, `openapi` 3.0.3 | ok |
| `GET /tools` | 200, Liste mit `id, titleKey, category, codec, longRunning` | ok |
| `POST /tools/rotation_rot13 {"input":"abc"}` | 200 `{"type":"sections","value":[{"label":"result","output":{"type":"text","value":"nop"}}, …Tabelle…]}` | Feldname ist `input` (mein erster Versuch mit `text` → 422 `error_field_unknown`, korrekt) |
| `POST /tools/divide {"numerator":1,"denominator":0}` | 422 `{"type":"about:blank","title":"error_divide_by_zero","code":…,"kind":"input","fields":{"field":"denominator"}}` | Fehlerfall ok |
| `POST /tools/divide {"numerator":6,"denominator":3}` | 200 `{"type":"number","value":2.0}` | ok |
| `POST /tools/divide` mit Zusatzfeld `x` | 422 `error_field_unknown` | strenge Prüfung ok |
| `POST /tools/nope {}` | 404 `unknown_tool` | ok |
| `POST /tools/slow_counter {"limit":1000}` | 409 `use_job_endpoint` | ok |
| `POST /tools/slow_counter/jobs {"limit":2000000}` | 202 `{"id":"…","state":"running","done":0,"total":null,"statusUrl":"/jobs/…"}` | Job-Endpunkt ok (GET/DELETE per `api_test`) |
| Server beenden | `Stop-Process`, danach kein `dart`-Prozess | ok |
| `flutter build apk --debug --flavor normal` | `Built app-normal-debug.apk` (168,5 MB) | 35 s |
| `… --flavor gold` | `Built app-gold-debug.apk` (**199,5 MB**) | 22 s. 31 MB größer als die anderen, Ursache ungeklärt (vermutlich ältere Artefakte; unverifiziert) |
| `… --flavor nightly` | `Built app-nightly-debug.apk` (168,5 MB) | 21 s |
| Headless-Chrome-Screenshot (`python -m http.server`, 1280x800 und 390x800) | beide erzeugt | siehe Abschnitt 4 |
| Emulator/Gerät, iOS | nicht geprüft | nicht vorhanden |

**README-Befehle:** Alle genannten Befehle laufen. Falsch/veraltet: Testzahlen (76/20/58 → 83/22/72), „136 Texte“ (→165),
„`secret_store.dart` ist nur noch ein Kommentar“ (→ 49 Zeilen, aktiv genutzt), Abhängigkeitstabelle (ohne `flutter_secure_storage`),
„keine Unterdrückung“ (→ `jobs.dart:34`). `90-build-pipeline.md:364` räumt die Zahlen-Abweichung bereits selbst ein.

## 3. Architektur und UI/UX gegen Zielbild

Geprüft: Code gelesen (`tool.dart`, `tab_host.dart`, `tool_page.dart`, `tabs_controller.dart`, `main.dart`, `services.dart`,
`deeplink.dart`, `flavor.dart`, Pubspecs), Tests und Server live; Spezifikationstexte nicht Zeile für Zeile verglichen (Stichprobe).

| Bereich | Urteil |
|---|---|
| Schichten / flutterfreier Kern (spec 01) | ok. `gcw_core` und `gcw_server` ohne Flutter-Import (Server baut und läuft in reinem Dart; `architecture_test` in beiden). Kleinigkeit: `gcw_core/pubspec.yaml` enthält einen `flutter:`-Abschnitt (Assets), funktioniert, aber der „flutterfreie“ Kern ist dadurch kein reines Dart-Paket mehr (D-14). |
| Tool-Modell (02, T1–T5) | ok. Ein Ordner je Tool (`definition/model/run/l10n`), generierte `*.g.dart`, Tool-Art als `sealed`. Schwäche: `ToolDefinition.codec` ist **zusätzlich** ein Schalter neben der Tool-Art `CodecTool` (D-12). |
| Zustand/Tabs (03, 15 STATE) | ok. Tabs mit ID, `IndexedStack` mit `ValueKey`, Snapshot entprellt, Verlauf 1.000. Schwäche: tote Schlüssel (D-05). |
| Navigation/Deeplink (04) | nur Parser und Vorbefüllen (`deeplink.dart`, `tab_host.dart:100`); Browser-Deeplink nicht live belegt (D-09). |
| UI-Rahmen (05, 06) | Seitenleiste 248 dp, untere Leiste mit Zählerkasten, vier Ziele, Menü unten: entspricht der Beschreibung im Code. Screenshot breit (1280 px): Layout, Farben (Creme `F5F3ED`, Orange `FF9800`), Sortierumschalter, A–Z-Rail stimmen mit dem UI-Zielbild-Charakter überein. Abweichungen siehe D-10. |
| Fehler (06) | Hooks, Snackbar → Dialog, Sperre 10 s: vorhanden. Opt-in-Bericht nur Attrappe (D-03). |
| Build/Server (09) | Flavors und Server belegt. Logo je Flavor und iOS fehlen (README nennt es als bekannte Abweichung). |
| Theme (UI-Spec) | Alle 27 Hexwerte aus `theme.dart` kommen in `refactoring/ui/doc|prototyp` vor (Befehl: Regex-Suche je Wert, 0 fehlend). |

**Screenshots (nur Eindruck, Temp-Ordner gelöscht):** Breit: Seitenleiste, Suchfeld, A–Z/Recent, gruppierte Liste mit Buchstaben-Rail,
rechts „Open tools“-Karte, die **vertikal mittig** statt oben sitzt. Schmal: headless Chrome erzwingt eine Mindestbreite von
ca. 500 px, daher schneidet das 390-px-Bild rechts ab (Karten und „Recent“ abgeschnitten, 4. Ziel „Tabs“ nicht sichtbar). Das ist sehr
wahrscheinlich ein Artefakt der Aufnahme, **nicht** als Fehler gewertet, aber das 360-dp-Verhalten bleibt damit visuell **ungeprüft**
(die `app_test`-Widgettests decken es teilweise ab).

## 4. Konzepttabelle (was der Prototyp zeigt)

Handbuch-Kapitel = Dateien in `refactoring/arc/handbuch/src/`. Spalte „korrekt?“: Stichprobe Ausschnitt gegen Code.

| Konzept | Datei(en) | im Handbuch erklärt? Kapitel | korrekt? |
|---|---|---|---|
| Flutterfreier Kern, Pakete, Abhängigkeitsrichtung | `gcw_core/lib/gcw_core.dart`, `test/architecture_test.dart` | 02, 10, 16 | ja |
| Tool = Ordner, `definition/model/run` | `gcw_core/lib/tools/*/*` | 12, 20 | ja |
| Tool-Arten `CalcTool`/`CodecTool`/`JobTool` (sealed) | `src/tool.dart` | 12 | ja (Ausschnitte `sealed class ToolBody`, `CalcTool` passen) |
| Feldmodell `FieldSpec`/`FieldKind`, zentrale Prüfung | `src/fields.dart`, `app/fields/field_renderer.dart` | 13 | ja |
| `Result`/`Err`/`AppException`, kein stiller Default | `src/result.dart`, `tools/crypto/base64/codec.dart` | 40 | ja |
| Generator (Tool-Liste, Texte, Erweiterungen, `--check`) | `tool/gen.dart` | 15 | Zeilenzahl veraltet (Handbuch „320“, real 352; `02-prototyp.md:92`) |
| Lazy Loading per `deferred as` (Tools, Sprachen) | `tool_summaries.g.dart`, `texts.g.dart` | 02, 35, 50 | ja; Nutzen im Prototyp gering (30 KB von 3 MB) |
| Familien (Zahlenfolgen, Mitglieder aus Daten) | `tools/numbers/number_sequences/*`, `src/sequence_family.dart` | 21 | ja |
| Multitool | `tools/crypto/multi_tool/*` | 23 | ja |
| Koordinatenformat als Erweiterungspunkt | `tools/coords/coordinate_format/contrib`, `src/coords*.dart`, `fields/coordinate_field.dart` | 23, 24 | ja |
| Einheiten/Konstanten/Alphabete als Daten-Erweiterung | `contrib/*.dart`, `src/units.dart`, `constants.dart`, `alphabets.dart` | 24, 58 | ja |
| Asset-Zugriff über Port (Symboltabelle/Flaggen) | `src/assets.dart`, `flag_lookup/run.dart`, `root_bundle_asset_source.dart`, `file_asset_source.dart` | 22 | ja (vereinfacht: eine JSON-Datei, README nennt es) |
| Jobs: Fortschritt, Abbruch (Stream) | `src/job.dart`, `job_controller.dart`, `job_area.dart`, `server/src/jobs.dart` | 45 | ja; Jobs laufen **kooperativ auf dem Hauptisolate**, kein `Isolate` (siehe D-16) |
| Tabs mit ID, `IndexedStack`, `ValueKey`, Persistenz | `tabs_controller.dart`, `tab_host.dart` | 30, 35, 08(UI), 08-ui-tabs-menue | ja |
| Speicher hinter `KeyValueStore` (SharedPreferences) mit Umschlag `{v,data}` | `key_value_store.dart`, `prefs_key_value_store.dart`, `history.dart` | 30 | ja |
| Verlauf, Favoriten, Nutzung | `history*.dart`, `favorites.dart`, `usage.dart` | 30 | ja |
| Zwischenablage-Dienst | `src/clipboard.dart`, Nutzung in `result_view.dart`, `gcw_text_input.dart` | 31 | Dienst ja; kein Editor/Verwaltungsseite im UI |
| Geheimnisse hinter `SecretStore` | `src/secrets.dart`, `secret_store.dart`, `settings_page.dart` | 02, 30, 75 | Handbuch ja, **README widerspricht** (D-02) |
| Globaler Fehlerfang, Snackbar → Dialog, `ErrorWidget.builder` | `main.dart` | 40 | ja; Bericht-Opt-in nur Attrappe (D-03) |
| i18n: ARB, generierte Texte, `tr(locale,key)`, Sprachen deferred | `l10n/*.arb`, `texts*.g.dart`, `l10n.dart` | 50 | ja |
| Theme/Tokens, Hell/Dunkel, 3 Schriftstufen | `theme.dart`, `tokens.dart`, `main.dart` | 09-ui-design | ja |
| UI-Kit (`GcwChoice`, `GcwTable`, `GcwTextInput` …) | `ui_kit/*.dart` | 55, 56, 57 | nicht Zeile für Zeile geprüft |
| Composition Root | `services.dart` | 02 §6 | **Ausschnitt veraltet** (`secrets:` fehlt) (D-11) |
| Deeplink-Parsing (`/tool/<id>/<member>?feld=wert`) | `deeplink.dart`, `tab_host.dart:100` | 35 | ja |
| Build-Varianten Normal/Gold/Nightly (Android-Flavor, Web `--dart-define`) | `android/app/build.gradle.kts`, `flavor.dart` | 70 | ja, belegt (3 APKs) |
| REST-Server, OpenAPI, problem+json, Statuscodes | `gcw_server/lib/*` | 65 | ja (live bestätigt) |
| Teststrategie (Kern-/Server-/Widget-Tests, Konsistenz-/Architekturtests, generischer Test über alle Tools) | `*/test/*` | 60 | Zahlen im Handbuch nicht geprüft |
| CI-Beleg `.woodpecker.yml` | `prototype/.woodpecker.yml` | 90 | ja (auf Codeberg nicht ausgeführt, laut HOWTO) |
| Responsives Layout (Fensterklassen 600/1100) | `tab_host.dart` build, `tool_page.dart` LayoutBuilder | 05, 07 | ja |

## 5. Fehlende Konzepte

Wichtig für das reale Refactoring und im Prototyp **nicht** gezeigt:

| Fehlt | Bedeutung |
|---|---|
| Profile, Willkommen, Kategorie-/Gruppenseiten mit eigenen Routen | `go_router` nicht eingesetzt; Navigation per `Navigator` + eigener Zustand |
| Echte Deeplinks im Browser/App Links | nur Parser; ein statischer Server (`python -m http.server`) liefert `/tool/..` als 404, SPA-Rewrite nur im Server-Paket laut README (nicht von mir geprüft) |
| Symboltabellen als Ordner (`config.file`, ZIP, Logo, generierter Asset-Block, T6) | nur eine JSON-Datei |
| Karte (`GCWMapView`), Formelrechner, `CustomPainter`-Basis, Tabellen-Ausgabe mit Spaltenlogik im großen Stil | keine; nur `GcwTable` (einfach) |
| Zahlenfolgen „n-te Zahl“/„Vorkommen suchen“ für viele Folgen | vorhanden, aber nur wenige Mitglieder (`members_data.dart`, 15 Zeilen) |
| Fehlerbericht-Opt-in mit `ReportSink` | nur Kommentar und Attrappen-Button |
| Zwischenablage-Editor-Seite | nur Dienst (`clipboard.dart`) |
| Logo/Name je Flavor in iOS-Schemes, iOS überhaupt | kein `ios/` |
| Suchindex je Locale aus ARB-Schlüsseln | Suche über `keywords`-Wörter |
| Echte Isolates für rechenintensive Tools | Job läuft im Hauptisolate (kooperativ) |
| Lazy Loading mit messbarem Nutzen | Mechanismus ja, Teildateien aber nur 0,4–8 KB |
| Wasm-Ziel | Build meldet Fehler (legacy web imports) |
| Barrierefreiheit im Test (Semantics-Tests), Golden-Tests | nur `Semantics` an zwei Stellen (`tab_host.dart:461`, `gcw_grouped_list.dart:130`); keine Goldens (nicht vollständig geprüft) |

## 6. Kommentar-Bewertung je Datei (Kurz)

Methode: Kommentarzeilen-Anteil (`//`, `///`) gemessen, Dateien gelesen: `tool.dart`, `tab_host.dart`, `tool_page.dart`,
`tabs_controller.dart`, `main.dart`, `services.dart`, `flavor.dart`, `deeplink.dart`, `secret_store.dart`, `jobs.dart` (Auszug),
`fields.dart` (Kopf). Übrige Dateien nur über Kommentardichte bewertet (**keine** vollständige Inhaltsprüfung).

| Datei | Anteil | Bewertung |
|---|---|---|
| `gcw_core/src/tool.dart` | 27 % | sehr gut: Tabelle, sealed/Typlöschung/`FutureOr` erklärt. |
| `gcw_core/src/fields.dart`, `result.dart`, `job.dart`, `alphabets/units/constants/sequence_family/multitool` | 25–75 % | gut (nur Kopf und Dichte geprüft) |
| `gcw_core/src/key_value_store.dart`, `clipboard.dart`, `symbols.dart`, `assets.dart` | 14–30 % | ausreichend |
| `gcw_core/tool/gen.dart` | 10 % (352 Z.) | zu knapp für 352 Zeilen Codegenerierung; Einsteiger finden kaum Erklärung zu `dart:io`-Dateihandling und Schreibformat |
| `gcw_server/lib/src/openapi.dart` | 5 % | zu knapp |
| `gcw_server/lib/src/jobs.dart` | 13 % | ok, aber `// ignore: cancel_subscriptions` ohne Begründung (D-06) |
| `gcw_server/lib/server.dart`, `json.dart`, `config.dart` | 13–28 % | ok |
| `gcw_app/lib/main.dart` | 19 % | gut. Kleinigkeit: „genau drei Dinge“, tatsächlich auch `BrowserContextMenu`; `'GC Wizard Prototyp'` vs. sichtbarer Titel englisch |
| `gcw_app/lib/tab_host.dart` | 7 % (558 Z.) | Kopf sehr gut, Rest dünn: `_Sidebar`, `_openMenu`, `_duplicate` kaum erklärt |
| `tool_page.dart` | 12 % | Kopf sehr gut, ok |
| `tabs_controller.dart` | 12 % | `TabSnapshot`, `TabsController`, `load`, `open` ohne `///`; Index-Konvention (0 = kein Tab) nur bei `select` |
| `settings_page.dart` | 7 % (250 Z.) | zu knapp |
| `destination_pages.dart` | 8 % | zu knapp |
| `fields/coordinate_field.dart` | 5 % | zu knapp (komplexestes Feld) |
| `tool_tile.dart`, `member_list.dart`, `root_bundle_asset_source.dart`, `file_asset_source.dart` | 6–9 % | klein, ok |
| `job_controller.dart` (Stream/`StreamSubscription`) | 9 % | zu knapp für das Thema Streams |
| `ui_kit/*.dart` | 10–17 % | mittel |
| übrige `app/src/*.dart` | 11–29 % | mittel bis gut |

Falsche/veraltete Kommentare gefunden: `secret_store.dart` ist laut README ein Kommentar (stimmt nicht); `tabs_controller.dart:~37` sagt,
die Vorschau „überlebt den Neustart nicht“, während `_persistPreview` sie schreibt (nie gelesen); `main.dart` Kopf „genau drei Dinge“.
Isolates, `Key`s (nur `ValueKey` erklärt) und Slivers kommen im Code nicht vor und werden daher (richtig) nicht kommentiert.

## 7. Befundliste

Schwere: kritisch 0 · hoch 3 · mittel 9 · niedrig 6 (insgesamt 18).

| ID | Schwere | Fundstelle | Befund | Änderungsvorschlag |
|---|---|---|---|---|
| D-01 | hoch | `prototype/README.md` „Stand“, `prototype/HOWTO.md` §1 | Testzahlen 76/20/58 und „136 Texte“ stimmen nicht mehr (Ist: 83/22/72, 165). | Zahlen aktualisieren oder Zahlen aus den Tabellen entfernen und nur Befehl nennen; HOWTO ebenso. Hinweis in `handbuch/src/90-build-pipeline.md:364` danach streichen. |
| D-02 | hoch | `README.md` „Korrekturen nach R4“ (Zeile „SecretStore-Adapter ungenutzt“), Abhängigkeitstabelle; `gcw_app/pubspec.yaml` (`flutter_secure_storage: ^9.2.4`); `secret_store.dart`; `services.dart:20,78`; `settings_page.dart:36,138,176,184` | README behauptet: Adapter und Plugin entfernt, Datei nur Kommentar. Tatsächlich aktiv, Plugin in `pubspec.yaml`, in Dependency-Tabelle fehlt es. Das Plugin ist zudem ein Verdachtskandidat für den Wasm-Fehler (`flutter_secure_storage_web` in `pubspec.lock`) und für 5.6 (Maintainer Einzelperson/klein, Wrapper vorhanden). | Entscheiden: (A) Plugin + `SecureSecretStore` + „Demo-Token“ entfernen, `InMemorySecretStore` und Port behalten, README stimmt dann; oder (B) README korrigieren, Plugin in die Abhängigkeitstabelle mit 5.6-Bewertung aufnehmen. Empfehlung A (kein Tool braucht es). |
| D-03 | hoch | `main.dart` `_showDetails` (Buttons `error_report` und `close`, beide `Navigator.pop`); `main.dart` ca. Z. 148; `handbuch/src/40-fehler.md:641` | Der Button „Bericht senden“ tut nichts außer schließen; `ReportSink` existiert nur als Kommentar (Handbuch behauptet eine Schnittstelle „deren Standard nichts tut“). Opt-in (Q1) wird nicht demonstriert. Zudem zeigt der Dialog immer nur `error_internal`, nie Typ/Meldung. | In `gcw_core/lib/src/` `abstract interface class ReportSink { Future<void> send(ErrorReport r); }` + `NoopReportSink` anlegen, in `AppServices` ablegen, im Button aufrufen und in `app_test` prüfen (Aufruf nur nach Tipp). Alternativ Button entfernen und Handbuch/README ehrlich als „nicht umgesetzt“ führen. |
| D-04 | mittel | `main.dart:~57` (`PlatformDispatcher.instance.onError`) | Rückgabe `true` ohne Log: Fehler und Stack verschwinden still (bei Async-Fehlern, z. B. `unawaited` Speicherfehler). Widerspricht „nicht schlucken“ (Q1). | Vor `showErrorDialog()` `debugPrint('$error\n$stack');` (oder `FlutterError.presentError(FlutterErrorDetails(exception: error, stack: stack))`) einfügen. |
| D-05 | mittel | `tabs_controller.dart:233,239,243` (`v1/tabs/active`, `v1/tabs/preview`) | Schlüssel werden geschrieben, aber nirgends gelesen (Grep: nur in dieser Datei). Kommentar `load()` sagt, die Vorschau überlebe den Neustart nicht. Tote Schreiblast und Irreführung. | `_persistPreview`, `v1/tabs/active` und zugehörige `remove`-Aufrufe löschen (Vorschau ist nicht persistent). Wenn die Persistenz gewollt ist (STATE-012), stattdessen in `load()` lesen und testen. |
| D-06 | mittel | `gcw_server/lib/src/jobs.dart:34` | `// ignore: cancel_subscriptions` mit Kommentar-Erklärung vom Typ „Sie lebt so lange wie der Job“, aber README behauptet „keine Unterdrückung“. | Entweder Begründung in einem Satz direkt am `ignore` ergänzen und README anpassen („eine begründete Unterdrückung“) oder Feld so umbauen, dass der Lint nicht anschlägt (z. B. `cancel` im selben Scope). |
| D-07 | mittel | `prototype/coordinate_formats.dart` (0 Byte, 2026-12-01 19:56) | Leere Streudatei im Prototyp-Wurzelordner, in keinem Paket. | Datei löschen (Review darf nicht schreiben/löschen, daher Umsetzung durch anderen Agenten/Maintainer). |
| D-08 | mittel | `services.dart` `AppServices.standard` (`newId: () => DateTime.now().microsecondsSinceEpoch.toString()`) | Im Web hat `DateTime.now()` Millisekundenauflösung, d. h. zwei IDs in derselben ms sind gleich (z. B. Tab öffnen + sofort kopieren, mehrere Verlaufseinträge beim Schließen). Tab-ID ist Schlüssel für Speicher und `ValueKey` (STATE-033). Auch im Handbuch (`02-prototyp.md` Ausschnitt) so dargestellt. | ID aus Zähler + Zufall: `'${now.microsecondsSinceEpoch.toRadixString(36)}${_counter++}'` oder `Random.secure()`-Teil; Test mit zwei Aufrufen hintereinander ergänzen; Handbuch-Ausschnitt anpassen. |
| D-09 | mittel | `tab_host.dart:100`, `deeplink.dart`; Build mit statischem Server | Browser-Deeplink (P3) nur als Parser getestet. Ein statischer Server liefert `/tool/rotation_rot13` als 404; `Uri.base` wird nur einmal beim Start gelesen. Der Prototyp belegt die Bedingungen (Rewrite, Hash-vs-Pfad-Strategie) nicht live. Nicht von mir im Browser geprüft. | In `prototype/HOWTO.md` einen Befehl für einen Static-Server mit Rewrite auf `index.html` (oder Server-Paket-Route) ergänzen und einen Widgettest „Start mit `/tool/divide?numerator=6`“ in `app_test` ergänzen. Außerdem klären, dass Query-Werte als Strings ankommen (`values: Map<String, Object?>` mit `String`) und wie `validateValues` Zahlen akzeptiert (nicht geprüft). |
| D-10 | niedrig | `tab_host.dart` `_OpenTools`/`build` (`Row` ohne `crossAxisAlignment`), Titel `main.dart` `'GC Wizard Prototyp'`, Sidebar `'GC Wizard'` hartkodiert | Screenshot breit: „Open tools“-Karte sitzt vertikal mittig; Kopfzeile zeigt „GC Wizard Prototype“ (Übersetzung) aber Seitenleiste „GC Wizard“ (fest); hartkodierter Text widerspricht L10N-Regeln. | `Row(crossAxisAlignment: CrossAxisAlignment.start, …)` bzw. `Align(alignment: Alignment.topCenter)` um `_OpenTools`; `'GC Wizard'` als Textschlüssel `app.name`. |
| D-11 | mittel | `handbuch/src/02-prototyp.md` (Ausschnitte `AppServices.standard()`, `main()`) | Ausschnitte weichen vom Code ab: `secrets: SecureSecretStore()` fehlt, `main()` lässt `if (kIsWeb) await BrowserContextMenu.disableContextMenu();` aus. Auch die Sätze zu `gen.dart` („320 Zeilen“, Z. 92) stimmen nicht (352). Weitere Kapitel nicht Zeile für Zeile geprüft. | Ausschnitte aus dem Code neu einkopieren (am besten mit kleinem Skript/Test, das Ausschnitte per `grep` gegen die Quellen prüft); Zahl „320“ entfernen. |
| D-12 | mittel | `gcw_core/lib/src/tool.dart` (`ToolDefinition.codec`, `longRunning`), Test `rot13_test` | Zusätzlich zur Tool-Art (`CodecTool`/`JobTool`) existieren die Schalter `codec` und `longRunning` in der Definition. Genau den „Schalter“ wollte der Kommentar vermeiden („Die Art ist ein Typ, kein Schalter“); Konsistenz hält nur ein Test. Doppelte Wahrheit (SSOT). | Entweder im Generator `codec`/`longRunning` aus dem Tool-Typ ableiten (Registry kennt die Art) und aus `ToolDefinition` entfernen, oder im Kommentar offen schreiben: „Daten für Liste ohne geladenes Modul; Konsistenz per Test“. |
| D-13 | niedrig | `gcw_app/lib/src/tabs_controller.dart` `closeCurrent` (Z. ~125) vs. `closeTab` (Z. ~145) | Zwei Schließwege mit unterschiedlicher Folgeauswahl (`closeCurrent` wählt Nachbarn, `closeTab` geht zur Startseite, wenn der aktive Tab geschlossen wird). Index-Arithmetik schwer lesbar (`index = index > tabs.length ? tabs.length : index - 1`). | `closeCurrent` auf `closeTab(tabs[index-1].id)` zurückführen (eine Logik), Verhalten festlegen, Test ergänzen. |
| D-14 | niedrig | `gcw_core/pubspec.yaml` (`flutter: assets:`) | Der „flutterfreie“ Kern trägt einen Flutter-Abschnitt. Funktioniert, aber `dart pub`-Nutzer des Pakets sehen ihn nicht als reines Dart-Paket; Asset-Auslieferung hängt an dieser Eigenheit. | In Handbuch (Kap. 22) und `spec/01` einen Satz ergänzen („`flutter:assets` ist nur Metadaten, kein Flutter-Import“) oder Assets in die App verlagern (T1 verlangt Tool-Ordner, daher Ergänzung wahrscheinlicher). |
| D-15 | niedrig | `tabs_controller.dart` `_persist*` (Aufrufe `services.storage.writeString(…)` ohne `await`/`unawaited`), `tab_host.dart:_toolPage` | Schreibfehler asynchroner Speicherzugriffe landen unbeobachtet im globalen Handler (siehe D-04). `_persistTabs` schreibt bei jedem `select` alle Tabs. | `unawaited(...)` mit Kommentar oder `Future`-Rückgabe sammeln; `_persistTabs` nur den Index schreiben (Tab-Werte schreibt `snapshotTab`). |
| D-16 | mittel | `gcw_server/lib/src/jobs.dart` (kooperativer Job, `RunContext.pause`), `slow_counter/run.dart` | Das Handbuch/Prototyp erklärt Jobs als Stream, aber echte CPU-Last würde Server und UI-Thread blockieren; `Isolate.run`/`compute` fehlt als Konzept. Für reale Tools mit schwerer Rechnung (Primzahlen etc.) wäre das wichtig. | Im Handbuch (Kap. 45) einen Abschnitt „Wann Isolate nötig ist“ mit 10-Zeilen-Beispiel ergänzen; optional ein Test/Tool, das `Isolate.run` hinter `RunContext` nutzt. |
| D-17 | niedrig | `flutter build web`-Ausgabe | Wasm-Hinweis: „WebAssembly compilation failed due to legacy web imports“. Ursache nicht verifiziert (Verdacht `flutter_secure_storage_web`). Beeinflusst P4-Zukunft (Wasm). | Nach D-02 (A) Build wiederholen; falls Hinweis bleibt, mit `flutter build web --wasm` die verursachende Bibliothek ermitteln und im ADR notieren. |
| D-18 | niedrig | `gcw_app/build/app/outputs/flutter-apk/app-gold-debug.apk` | 199,5 MB gegenüber 168,5 MB bei normal/nightly. Ursache offen (evtl. Altlast aus früheren Builds). | Bei Bedarf `flutter clean` (im Prototyp erlaubt) und neu bauen; sonst ignorieren. |

Zusatzbeobachtungen ohne Befund-Nummer: `main()` startet immer Englisch (nicht System-Sprache), Absicht laut Kommentar (UI-Tests).
`MediaQuery.of(context).copyWith` in `main.dart` funktioniert, es gibt leichtere APIs (`MediaQuery.withClampedTextScaling`), nicht geprüft.

## 8. Vereinfachung und Abhängigkeiten (Aufgabe 5)

| Thema | Vorschlag | Aufwand |
|---|---|---|
| `flutter_secure_storage` samt Adapter, Demo-Token-Feld, Test (D-02) | entfernen, Port `SecretStore` + `InMemorySecretStore` behalten | klein |
| Doppelte Wahrheit `codec`/`longRunning` (D-12) | ableiten | klein |
| Doppelte Schließlogik Tabs (D-13), tote Schlüssel (D-05) | zusammenführen / löschen | klein |
| `tab_host.dart` 558 Zeilen | `_Sidebar`, `_OpenTools`, `_TabCounter` nach `src/sidebar.dart` verschieben; Menü-Einträge aus einer Liste bauen (4 gleiche `ListTile`-Blöcke in `_openMenu`) | klein |
| `settings_page.dart` 250, `tool_page.dart` 359, `tool_form.dart` 211 | ok, kein Handlungsbedarf | – |
| Leerdatei `prototype/coordinate_formats.dart` (D-07) | löschen | trivial |
| `gcw_core` Generatorausgaben `texts_de.g.dart`/`texts_en.g.dart` neben `l10n/app_de.arb`, `common_en.arb` | keine Duplikate, sondern Ausgabe; ok | – |
| Pubspec Abhängigkeiten gegen §5.6 | `shared_preferences` (flutter.dev, gut), `material_ui` 1.12.0 (flutter.dev, exakt gepinnt, begründet), `test` (dart.dev), `flutter_secure_storage` (**Einzel-/Kleinmaintainer, Wrapper vorhanden, aber ohne Not eingesetzt**). Sonst keine Abhängigkeiten; Server nur `dart:io`. Die Lizenz-/Maintainer-Prüfung für `flutter_secure_storage` steht nicht in der README. | s. D-02 |

## 9. Belege (gekürzt)

- `flutter --version`: `Flutter 3.50.0 • channel stable … Tools • Dart 3.14.0 • DevTools 2.61.0`
- `dart test packages/gcw_core`: `00:00 +83: All tests passed!` · server `+22: All tests passed!` · app `+72: All tests passed!`
- `dart run tool/gen.dart --check`: `check-ok: 11 Tools, 165 Texte in 2 Sprachen, Erweiterungen coordinate_formats=1, unit_categories=1, constants=1, alphabets=1`
- `flutter analyze`: `No issues found! (ran in 1.9s)`
- `flutter build web`: `Compiling lib\main.dart for the Web... 50,9s`, Hinweis Wasm, `Built build\web`; `main.dart.js` 2.998.245 Byte, 19 Teile
- APKs: `app-normal-debug.apk 168548740`, `app-gold-debug.apk 199548449`, `app-nightly-debug.apk 168548668`
- Server: Antworten wie in Abschnitt 2; Zeilenzahlen per `Get-Content … .Count`; Kommentaranteil per `^\s*//`-Zählung je Datei.
- Farbabgleich: 27 Hexwerte aus `theme.dart` per Regex gegen `refactoring/ui/**/*.md|html` → keiner fehlt.

## 10. Prozess- und Temp-Ordner-Check

- Server (PID 23140) und `python -m http.server` (PID 19672) beendet; danach kein `dart`-, `python`- oder `chrome`-Prozess mehr (Abfrage ergab leer).
- `C:\workspace\GCWizard\_tmp_agent_r5d\` (Screenshots) gelöscht, `Test-Path` ergab `False`.
- Selbst angelegte Hilfsdateien `srv.out.txt`/`srv.err.txt` im Prototyp-Wurzelordner entfernt (Abfrage danach ohne Treffer).
- Geschrieben nur: diese Datei. Tool-Nebenwirkungen im Prototyp (`build/`, `.dart_tool`, `pubspec.lock`, APK-Dateien) erlaubt (§2.6).
- Hinweis: `git status` zeigt im Root auch `tmp/` (nur `.keep`, 2026-11-28) und `AGENTS.md` als untracked; beides nicht von mir, nicht angefasst.
