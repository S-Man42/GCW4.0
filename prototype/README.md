# Prototyp

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: umgesetzt (Runde 6, korrigiert nach Review R4) · Datum: 2026-12-02 · Betrifft: P1, P2, P4, Q2, Q3, T1–T5, U1–U8

Der Prototyp ist **Live-Anschauung** und **nicht fürs Repository** bestimmt (vor jedem Commit über
`.git/info/exclude` ausschließen). Er zeigt die Architektur an elf Tools mit einem flutterfreien
Kern, einer Flutter-App (Web, Android) und einem REST-Server. Erklärt wird er im Handbuch:
Rundgang mit Screenshots (`handbuch/html/01-rundgang.html`) und Code (`handbuch/html/02-prototyp.html`).

## Stand (2026-12-02)

| Prüfung | Ergebnis | Befehl |
|---|---|---|
| Analyse (strikte Casts/Raw-Types, 4 Lints, eine begründete Unterdrückung: `cancel_subscriptions` in `gcw_server/lib/src/jobs.dart`) | 0 Hinweise | `flutter analyze` |
| Format | 0 Abweichungen | Pfade wie in `.woodpecker.yml` |
| Tests Kern / Server / App | alle grün (Anzahl siehe Ausgabe) | `dart test packages/gcw_core`, `dart test packages/gcw_server`, `flutter test packages/gcw_app` |
| Generator | 11 Tools, 165 Texte, 2 Sprachen, 4 Erweiterungspunkte (Formate, Einheiten, Konstanten, Alphabete) | `dart run tool/gen.dart --check` (in `packages/gcw_core`) |
| Frischer Checkout | Setup → Analyse, Tests, Web-Build grün | `tool/setup.ps1` |
| Web | JS-Build mit Teildatei je Tool-Modul | `flutter build web` |
| Android | `app-gold-debug.apk`, Paket `de.sman42.gc_wizard_gold` | `flutter build apk --debug --flavor gold` |
| Server | 400/422/502/404/409/429, OpenAPI | `dart run packages/gcw_server/bin/server.dart` |
| iOS, Gerät/Emulator | **nicht geprüft** (kein `ios/`, kein Gerät) | – |

## Tools

| Tool | Konzept |
|---|---|
| ROT-13 | Codec (symmetrisch), gemeinsamer Code in `tools/crypto/_common/` |
| Base64 | Codec mit zwei Richtungen und Fehlerpfad |
| Division | `CalcTool`, typisierter Fehler am Feld |
| Zahlenfolgen | Familie; `Choice`-Daten + Funktionen; „n-te Zahl“ und „Vorkommen suchen“ für jede Folge |
| Koordinatenformat | Erweiterungspunkt Format, Teilfelder aus Daten |
| Multitool | Decoder als `Choice` + Funktion, Auswahl über `MultiFieldKind` |
| Einheiten umrechnen | Erweiterungspunkt Einheiten (`factor`/`offset`), abhängiges Feld `UnitFieldKind(categoryField)` |
| Konstanten | Erweiterungspunkt Konstanten (`ConstantInfo`) |
| Buchstabenwerte | Erweiterungspunkt Alphabete, `AlphabetFieldKind` |
| Flaggen-Nachschlagen | Asset über `AssetSource`, IO-Fehler getrennt von „nicht gefunden“ |
| Langsamer Zähler | Job: Fortschritt, Abbruch, Server-Job |

## Starten

```powershell
cd refactoring/arc/prototype
./tool/setup.ps1                                  # einmal nach jedem Checkout (sh tool/setup.sh)
cd packages/gcw_app
flutter run -d chrome                             # Web
flutter run --flavor normal -d emulator-5554      # Android (Flavor ist Pflicht)
cd ../..
dart run packages/gcw_server/bin/server.dart      # REST auf :8080, PORT/GCW_ASSET_ROOT optional
```

**In Android Studio** den Ordner `packages/gcw_app` öffnen (nicht `packages`, nicht `prototype`)
und den Flutter-SDK-Pfad setzen. Details und Fehlerbilder: [`HOWTO.md`](HOWTO.md).

## Abhängigkeiten

| Paket | Paket des Prototyps | Begründung (Q4) |
|---|---|---|
| `material_ui` | `gcw_app` | flutter.dev; Nachfolger von `package:flutter/material.dart`; UI-Spec R1, DEP-018 |
| `shared_preferences` | `gcw_app` | flutter.dev; Speicher hinter `KeyValueStore` |
| `flutter_secure_storage` | `gcw_app` | Demo für den Port `SecretStore` (Maintainer-Entscheid); kleines Maintainer-Team, daher nur hinter dem Adapter `secret_store.dart` (5.6) |
| `test` | Kern, Server (dev) | dart.dev |

## Korrekturen nach Review R3 (ADR-0041)

| Befund | Korrektur | Test |
|---|---|---|
| Tab schließen überschrieb den Nachbarn | Snapshot per Tab-ID (STATE-033) | `tabs_controller_test`, `tabs_close_regression_test` |
| Decoder/Folgen doppelt gepflegt | `members_data.dart` (EXT-037) | `members_consistency_test`, `architecture_test` |
| stille Koerzierung, unbekannte Felder | `acceptedKeys`, strenge `parse` (TOOL-041) | `api_test` |
| `StateError` als Steuerfluss | `UnknownToolException` (TOOL-042) | `app_test` |
| OpenAPI unvollständig | Eingabe, Ausgabe, Fehler, Jobs (BUILD-026) | `api_test` |
| Renderer-Map ohne Compilerprüfung | `switch` über sealed `FieldKind` (UIX-KIT-015) | `field_renderer_test` |
| `material.dart` + Unterdrückung | `material_ui`, keine Unterdrückung (DEP-018) | `flutter analyze` |
| fehlendes Asset als „nicht gefunden“ | `error_symbol_asset` (io) | `flag_asset_test` |
| Verlauf zeigte technische ID | Titel aus `titleKey` | `app_test` |
| „Medium“ brach in 360 dp um | `showSelectedIcon: false` | Screenshot |
| zweimal „Cancel“ | nur noch in `GcwJobArea` | `app_test` |
| Feldlabels „Format“/„Subtype“ fest | `tr(locale, 'coord.format')` | – |

## Bekannte Abweichungen vom Zielbild (bewusst)

| Punkt | Prototyp | Zielbild |
|---|---|---|
| Navigation | vier Ziele, Tabs-Seite, Seitenleiste; Kategorie-/Gruppenseiten als Abschnitte (DELTA-033) | eigene Routen je Liste (`go_router`) |
| Start | Toolliste mit Suche | Willkommen, Profile, Favoriten, Kategorien |
| Deeplinks | Parser + Vorbefüllen, Server-Rewrite | `go_router`, App Links / Universal Links |
| Symboltabellen | eine JSON-Datei in `gcw_app/assets` | Ordner mit `config.file`, ZIP, Logo, generierter Asset-Block |
| Varianten | Android-Flavors (ID, Name), Web-Präfix | zusätzlich Logo je Flavor, iOS-Schemes |
| Suche | Wörter in `keywords` | ARB-Schlüssel, Suchindex je Locale |
| Fehlerbericht | Dialog, kein Versand | Opt-in über `ReportSink` |
| Weitere offene Punkte | siehe `../review/r4-umsetzung-offen.md` | – |
| Verlauf | 50 Einträge | 1.000 (STATE-010) |

## Korrekturen nach Review R4 (ADR-0042)

| Befund | Korrektur | Test |
|---|---|---|
| zwei Tool-Modelle, Typprüfung je Tool | `FieldSpec`/`FieldKind`, zentrale Prüfung, Tool-Arten `CalcTool`/`CodecTool`/`JobTool` | `fields_test`, `rot13_test` |
| Einheiten, Konstanten, Alphabete fehlten | drei Daten-Erweiterungspunkte, drei Demo-Tools | `fields_test`, `api_test` |
| Standard-Koordinatenformat wirkte nicht (D2.1) | `ToolForm(defaultCoordinateFormat:)` | `app_test`, `tool_form_test` |
| Rahmen-Texte im Code | `lib/l10n/common_en.arb`, Sprachen deferred | `registry_coverage_test` |
| nur zwei Ziele im Rahmen | Start, Tools, Favoriten, Tabs (APP-1) | `app_test` |
| `SecretStore`-Adapter ungenutzt | bleibt als Demo (Einstellungen, „Demo-Token“), Plugin nur im Adapter | `app_test` |
| `ToolPage`/`server.dart` zu groß | `ToolForm`, Renderer; Server in `config`/`jobs`/`json`/`openapi` | – |
| mehrere Fehlerdialoge, Dialog kam verspätet | Sperre + `scheduleFrame` (ERR-020) | `app_test` |

