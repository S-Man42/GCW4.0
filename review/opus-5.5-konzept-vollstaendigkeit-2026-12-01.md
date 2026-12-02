# Konzept-Vollständigkeit #130 + UI + Erweiterungspunkte + Prototyp (Claude Opus 5.5)

Hinweis: KI-unterstützter Review, nicht reviewt
Status: Entwurf · Datum: 2026-12-01 · Betrifft: T1–T6, U1–U7, Q1–Q4, P1–P5, Z1–Z2

**Quellen**
- Arc-Stand: Dateien mit Zeitstempel ab 11:10, darunter `spec/17-erweiterungen.md` (EXT-001–030), `adr/ADR-0036-erweiterungspunkte.md` und `prototype/`.
- Frühere Matrizen: `review/opus-5.5-nachpruefung-2026-12-01.md` §3 (112 UI-Konzepte) und `…-r3-…`.
- Altcode read-only: `lib/application/{settings,main_menu,webapi,tools,theme,_common,navigation,permissions}`, `lib/common_widgets/` (Verzeichnisliste), `settings/logic/preferences.dart` (42 Pref-Schlüssel), Koordinaten, Zahlenfolgen und Multitool (§8 im Erweiterungs-Review).
- `lib/tools/_common/` existiert nicht (`Test-Path` = False).

**Methode:** gezielte Lesungen und `Select-String`; jedes Pref- bzw. Altcode-Konzept gegen die UI-Spec und gegen `arc/spec` gesucht.

## 1. Urteil

1. **Nein, noch nicht alle.** Von **123** erfassten UI- und Code-Konzepten sind **97 als Arc-Regel vorhanden**. 19 gelten nur über die Sammelklausel bzw. den Detailkatalog, **2 fehlen**, **5 sind widersprüchlich**.
2. Bei #130 sind alle 24 IDs mit ADR und Regeln verortet. **7 Teilaspekte fehlen** jedoch: Tool-Konfiguration im Tool-Ordner (T1), geheime Nutzereinstellungen, Nutzungszähler (U4/U5), Generator-Konventionen und Reihenfolge der Erweiterungspunkte (T2/T3), Identität der Familienmitglieder (U2), konkrete Altdaten-Migration für die Erweiterungspunkte (P5).
3. **Erweiterungspunkte:** Die Codebefunde sind zu rund drei Vierteln eingearbeitet (EXT-022–030). Offen bleiben der Ort der Formatliste, Art D im Kern, „eine Quelle für fünf Familien“, falsch gelesene Parse-Modi und veraltete Vertragszeilen in der Tabelle.
4. **Prototyp:** Job, Theme-Palette (Werte = ui:02 Z.15–26), i18n, Tabs, Server und Generator sind belegt. Familie, Koordinaten und Verlauf setzen die Spec **nicht** um. Fehlerfang, Deeplinks und Feld-Kopie fehlen, obwohl das README sie aufzählt.
5. Ein **Prozessblocker:** Die Flutter-Werkzeuge liefen im umbenannten `prototype/` statt im von AGENTS §2.6 freigegebenen `mini/`. Ohne Maintainer-Bestätigung ist das ein Regelkonflikt (AGENTS §2.5).

## 2. #130 – Konzept je ID

| ID | Konzept erklärt + belegt? | Beleg | Lücke |
|---|---|---|---|
| T1 | teilweise | TOOL-001/028/029, EXT-002, ADR-0026/0033/0036 | **Tool-Konfiguration** (AGENTS §4 T1: „… Assets und Konfiguration liegen dort“): Tool-eigene Einstellungen liegen heute zentral (`settings/widget/settings_tools.dart`; Schlüssel wie `EAN_DEFAULT_OPENGTIN_APIKEY`, `WHERIGOANALYZER_EXPERTMODE`, `MAYACALENDAR_CORRELATION`, `IMAGECOLORCORRECTIONS_MAXPREVIEWHEIGHT`, `SYMBOLTABLES_COUNTCOLUMNS_*`, `DEFAULT_LENGTH_UNIT`). Es gibt keine Regel, dass ein Tool seine Einstellungen als Schema im Ordner deklariert und die Einstellungsseite sie generisch rendert. Außerdem liegt die Formatliste zentral (§4) |
| T2 | teilweise | TOOL-008–011/031, EXT-003, ADR-0021/0023 | Generator-Konventionen je Erweiterungspunkt (Dateiname, Top-Level-Konstante) fehlen (früher M4) |
| T3 | teilweise | TOOL-012, EXT-012/024 | Reihenfolge für Familienmitglieder, Multitool-Decoder und Irrationale fehlt (früher M9); „Presets/Reihenfolge“ steht nur in ADR-0036:128, nicht als Regel |
| T4 | teilweise | EXT-001–030, COMP-015–021 | eine Quelle → 5 Familien (früher M1); Multitool-**Einzeiler** (`fromTool`) fehlt; Art D im Kern nicht baubar (§4) |
| T5 | ja | TOOL-006, UI-004 | – |
| T6 | ja | TOOL-014/015/019/021, EXT-026 | – (Ordner-Assets bleiben ein generierter Block; bewusst) |
| U1 | teilweise | UI-001–022, UIX-*, ADR-0006/0033 | CustomBody ≤ 15 unbelegt (Zuordnung ui:09a fehlt) |
| U2 | teilweise | TOOL-003/004, STATE-001, EXT-006/029 | **Familienmitglieder-IDs** (ui:TL-40/42; heute 185 Registry-IDs `<folge>_numbersequence_<art>`) vs. „Mitgliederauswahl“ (spec/17 §5, ADR-0036:70) ungeklärt |
| U3 | teilweise | STATE-012–016, NAV-008–011, JOB-015 | F3 (Tab-Wechsel beendet lange Jobs) offen |
| U4 | teilweise | STATE-006–022, EXT-029 | `STATE-008` schließt die Bereiche ab (`settings, tool_state, history, tabs, favorites, recents, tool_data, meta`). Der **Nutzungszähler** (ui:06 `usage.counts`, ui:05 APP-90 „Häufig“; Altcode `TOOL_COUNT`, `TOOL_COUNT_SORT`) hat keinen Platz. **Geheime Werte** (API-Schlüssel) passen weder zu STATE-004 (sensibel = nur RAM) noch zu einem Bereich |
| U5 | ja (Kern) | L10N-001–021, TOOL-018 | Suchbegriffe für **generierte** Mitglieder (Familien, Symboltabellen) nicht geregelt |
| U6 | ja | UI-011–014, UIX-THM | – |
| U7 | ja (Papier) | ADR-0012–0018, COMP-001–021, EXT-022–024 | Koordinaten-Widersprüche siehe §4 |
| Q1 | teilweise | ERR-001–019, JOB-023 | Berichtskanal offen; geschluckte Fehler im Altcode (Multitool, Parser) nicht als Migrationspflicht genannt |
| Q2 | teilweise | TEST-001–025, UIX-TST-001–014 | – |
| Q3 | ja | TEST-003/018 | – |
| Q4 | teilweise | DEP-001–017, ADR-0011/0027 | Prototyp: `shared_preferences` ohne Prüfung nach Checkliste 5.6 im README (AGENTS §7.5) |
| P1 | teilweise | BUILD-001–005/020/021, S-8 | iOS manuell |
| P2 | teilweise | BUILD-006–025, JOB-016–026 | Workspace mit reinem Dart-SDK unverifiziert (F6) |
| P3 | teilweise | NAV-003–007/017–019 | Hosting/Verifikation ist Betrieb (bewusst) |
| P4 | teilweise | BUILD-016–019, NAV-015/016, UIX-APP-012/019/020 | `deferred` in echter Größe unverifiziert (F7) |
| P5 | teilweise | ADR-0001, STATE-017, COMP-014, EXT-026 | Konkrete Altdaten-Migration der Erweiterungspunkte fehlt: `PREFERENCE_MULTIDECODER_TOOLS` → `MultiToolInstance` (lokalisierte Namen!), 185 Folgen-IDs → Mitglieds-IDs, Dart-Literale → Assets (≈ 12 MB). Kein Migrationsplan (Runde 7 optional) |
| Z1 | ja | ADR-0001 | – |
| Z2 | ja | `stand-der-technik.md` | – |

## 3. UI- und Code-Konzepte

Grundlage ist die 112er-Matrix aus `opus-5.5-nachpruefung-2026-12-01.md` §3, mit Statusänderungen seit r3. Die Konzepte 113–123 kommen neu aus dem Altcode bzw. aus Pref-Schlüsseln, die in der Doku nur als Mapping stehen.

### 3.1 Statusänderungen gegenüber der 112er-Matrix

| # | Konzept | alt → neu | Beleg |
|---|---|---|---|
| 6 | Web-Kontextmenü | D → **V** | UIX-KIT-014 |
| 7 | Web-Build-Ziel | W → **V** | DELTA-028, CI-009 |
| 8 | Basis-Pfad | F → **V** | BUILD-019 |
| 31 | `ToolErrorState` | D → **V** | DELTA-030 |
| 46 | Daten löschen | D → **V** | STATE-021 |
| 47 | Flush bei `paused` | D → **V** | STATE-022 |
| 68 | Fachwidget-Namen | W → **V** | DELTA-029, AI-002 |
| 98 | Fehlertyp Zeitlimit | W → **V** | ERR-003 (`limit`), JOB-021 |
| 108 | kanonische Namen | D → **V** | AI-002 |
| 109 | Kapitelvorlage | F → **V** | AI-011 |
| 81 | Familien | V → **W** | ui:TL-40 (eigene ID je Mitglied) vs. spec/17 §5 / ADR-0036:70 („Mitgliederauswahl“) |
| 84 | Symboltabellen-UI | D → **W** | TOOL-032 („ohne eigene View“) vs. ADR-0036:88 (`SymbolTableView`) |
| 93 | Koordinaten-UI | V → **W** | spec/17:21 (`logic/coordinate_formats.dart`, Einzeldatei) vs. EXT-002/003, COMP-003, TOOL-031 `format_registry.g.dart`, Szenario 4 |

### 3.2 Neue Konzepte aus Altcode und UI-Mapping

| # | Konzept | UI-Quelle | Altcode | Arc-Ort | Status | Empfehlung |
|---|---|---|---|---|---|---|
| 113 | Tool-eigene Einstellungen (Schema im Tool, generische Einstellungsseite) | ui:05 APP-169, ui:06 ST-16x | `settings_tools.dart`, 10 Tool-Schlüssel | – | **F** | TOOL-033: `settings: List<ToolField>` in der Definition, Bereich `v1/settings/tool/<id>/…`, Einstellungsseite generiert (T1) |
| 114 | Eigene Alphabete (Nutzerdaten, toolübergreifend) | ui:06 ST-127/199, ui:04 UI-129 | `ALPHABET_CUSTOM_ALPHABETS`, `…_DEFAULT_ALPHABET` | – | D | als „geteilte Nutzerdaten“ (`tool_data/shared/…`) benennen |
| 115 | Nutzungszähler, Sortierung „Häufig“ | ui:06 `usage.counts`, ui:05 APP-90 | `TOOL_COUNT`, `TOOL_COUNT_SORT` | STATE-008 (Bereich fehlt) | **W** | Bereich `usage` in STATE-008 aufnehmen oder Delta |
| 116 | Listenoptionen (Beschreibung/Beispiele anzeigen) | ui:06 ST-167/168 | `TOOLLIST_SHOW_*` | – | D | genügt |
| 117 | Grenzen der Zwischenablage (max. Einträge, Aufbewahrungstage) | ui:06 ST-133 | `CLIPBOARD_MAX_ITEMS`, `…_KEEP_ENTRIES_IN_DAYS` | – | D | genügt |
| 118 | Koordinaten-Voreinstellungen (Ellipsoid, Format/Untertyp, Hemisphäre, Genauigkeit) | ui:06 ST-183 ff. | `COORD_DEFAULT_*`, `ellipsoid_picker.dart` | EXT-023 („das Format trägt Ellipsoid, Genauigkeit“) | **W** | Ellipsoid/Genauigkeit sind **Nutzereinstellungen** und Parameter von `format(...)`, keine Format-Metadaten |
| 119 | Geheime Nutzerwerte (API-Schlüssel, z. B. OpenGTIN) | – (0 Treffer) | `EAN_DEFAULT_OPENGTIN_APIKEY` | – (STATE-004: sensibel = nur RAM) | **F** | Konzept „Secret“: persistiert über einen Plattform-Adapter, nie in Sicherung, Link oder Bericht (Klasse B) |
| 120 | Berechtigungen (Speicher, Standort) | ui:01 ARC-44 (`permission_handler`) | `permissions/{storage,user_location}.dart` | ARC-015 (Capability), ADR-0013 | D | Ablauf „Berechtigung anfragen“ als Capability-Stufe benennen |
| 121 | Tool-Info mit Web-API-Pfad/Info | ui:04 §6.8 `GcwToolInfoSheet` | `webapi/deeplinks/deeplinks_toolinfo.dart` | BUILD-015 (OpenAPI), ohne UI-Bezug | D | Verweis „Info-Sheet zeigt REST-Pfad aus `server_catalog.g.dart`“ |
| 122 | Changelog, Mitwirkungsaufruf (Startzähler) | ui:05 | `changelog.dart`, `call_for_contribution.dart`, `APP_COUNT_OPENED` | UIX-SCR-011, ARC-020 | V | – |
| 123 | Multitool-Instanzen, Presets | ui:09 §10 | `md_tools.dart:292 ff.`, `persistence/model.dart` | EXT-029 (Instanzen), ADR-0036:128 (Presets) | V (Presets nur ADR) | EXT-Regel für Presets/Reihenfolge |

### 3.3 Zählung

| Gruppe (ui-Kapitel) | Konzepte | V | D | F | W |
|---|---|---|---|---|---|
| Rahmen/Plattform (05 §1, 08) | 13 | 13 | 0 | 0 | 0 |
| Start/Profile/Suche/Listen/App-Seiten | 10 | 8 | 2 | 0 | 0 |
| Tool-Seite | 10 | 9 | 1 | 0 | 0 |
| Tabs | 7 | 7 | 0 | 0 | 0 |
| Zustand/Verlauf/Einstellungen | 13 | 12 | 1 | 0 | 0 |
| Theme/Sprache | 9 | 8 | 1 | 0 | 0 |
| UI-Kit/Katalog | 8 | 4 | 4 | 0 | 0 |
| Tool-Modell/Framework | 9 | 9 | 0 | 0 | 0 |
| Tools/Familien/Ausnahmen/Spezial | 15 | 10 | 2 | 0 | 3 |
| Fehler | 4 | 4 | 0 | 0 | 0 |
| Tests | 8 | 7 | 1 | 0 | 0 |
| AI/Doku | 6 | 4 | 2 | 0 | 0 |
| **Code-Konzepte (113–123)** | 11 | 2 | 5 | 2 | 2 |
| **Summe** | **123** | **97** | **19** | **2** | **5** |

**Lücken mit Handlungsbedarf:** 2 F (#113, #119) + 5 W (#81, #84, #93, #115, #118). Die übrigen D (Katalogdetails, Testrezepte, Ablöse, Zwischenablage-Grenzen …) sind über DELTA-017/024 vertretbar.

## 4. Erweiterungspunkte – Status je Vertrag

| Vertrag | Erledigt (gegen Codeabgleich §8) | Offen |
|---|---|---|
| Koordinaten | typisierte `parts` (EXT-022), Untertypen mit Default (EXT-023), Priorität und exklusive Standardformate (EXT-024), API-Schlüssel; ADR-0036:107 „Art D hier nicht nötig“ | (a) **Parse-Modi falsch übernommen:** Im Code sind es „ganze Eingabe“ vs. „Präfix/erster Treffer“ (`coordinate_parser.dart:5–6`), beides freier Text; EXT-024 sagt „Teilfelder vs. freier Text“. (b) Parse-Ergebnis mit Zustand (`StateCode`) fehlt. (c) `format(LatLng, {subtype, ellipsoid, precision})`: EXT-023 macht Ellipsoid/Genauigkeit zu Format-Metadaten (#118). (d) Ort widersprüchlich (#93). (e) Die Vertragszeile `spec/17:21` ist veraltet (`parts, parse, format, builder?`) |
| Zahlenfolgen | drei Quellen + Index-Basis, Grenzen je Bedienmuster, Monotonie (EXT-025); Asset-Pflicht (EXT-026) | (a) EXT-014 sagt weiter „**entweder** Liste **oder** Funktion“, Widerspruch zu EXT-025. (b) **Eine Quelle → fünf Familien** nicht geregelt. (c) Mitglieds-IDs (#81). (d) Optionale optimierte Operationen (`firstPosition`, `withDigits`) fehlen; im Code überschreiben alle 37 Folgen sie. Generisch abgeleitet würde „Vorkommen“ bei Listen-Assets bis 7 MB teuer. (e) `longRunning`/Job je Bedienmuster fehlt (Bestand: async). (f) Vertragszeile `spec/17:22` veraltet (`kind, params, values/compute`) |
| Multitool | Optionsschema (EXT-027), `ToolOutput` (EXT-028), Instanzmodell (EXT-029) | (a) „Schlüsselmodus (z. B. Buchstabe/Zahl)“ (ADR-0036:126) ist falsch gelesen; im Code heißt es `requiresKey`/`optionalKey` → `keyMode: none/required/optional`. (b) Auswahllisten aus Daten (Choices-Provider) fehlen. (c) Presets/Reihenfolge nur im ADR. (d) Einzeiler `fromTool` fehlt. (e) Migration der Prefs-Liste (lokalisierte Namen) fehlt. (f) Vertragszeile `spec/17:23` veraltet (`id, labelKey, run`) |
| Allgemein | Architekturtest gegen zentrale Listen (EXT-030) | Art D weiter normativ (EXT-013/019/020, Beispiel `spec/17` §4 mit `BuildContext` im Kern-Eintrag). Laut Codeabgleich braucht keiner der drei Fälle Art D → Art D streichen oder auf das `gcw_app`-Register mit generierter Datei umstellen. Weiter offen: `SymbolTableView` (#84), Generator-Konventionen, Reihenfolge, Dubletten TOOL-020 = COMP-016 = EXT-016. Bereiche veraltet: `zielbild.md:309` und `handbuch/README.md:28` nennen EXT-001–018. `handbuch/src/58-erweiterungen.md` fehlt |

## 5. Prototyp – Demo-Abdeckung

| Konzept | Demo | Beleg | Befund |
|---|---|---|---|
| Job (`GcwJobArea`, Abbruch, Server 202/409/429) | ja | `job_area.dart`, `server.dart`, README:17–21 | – |
| Theme-Palette hell/dunkel | ja | `theme.dart:18–29` = ui:02 Z.15–26 (stichprobenhaft 7 Werte identisch) | – |
| i18n en/de, Sprachwechsel | ja | `l10n.dart` | Texte zentral in der App statt ARB im Tool-Ordner (TOOL-016) |
| Tabs (öffnen, schließen) | ja | `tab_host.dart` | **Feld-Kopie** zwischen Tabs fehlt (README „Umfang“ nennt sie) |
| Familie | teilweise | `sequence_family.dart` (unverändert, 96 Zeilen) | Enum + zentraler `switch`, doppelte Mitgliederliste, nur „n-te Zahl“; setzt EXT-014/015/025 **nicht** um |
| Koordinatenformate | teilweise | `coords.dart` (unverändert, 90 Zeilen) | keine `parts`, keine Untertypen, keine Auto-Erkennung, `format` immer Dezimal; setzt EXT-022–024 **nicht** um |
| Verlauf | teilweise | `history.dart`, `tool_page.dart:183–188` | Speichert **nach jedem erfolgreichen Lauf** statt beim Verlassen/Schließen (STATE-015/Q-05). Ein JSON-Array unter `history.v1` statt ein Record je Schlüssel `v1/history/<id>` mit `{"v","data"}` (STATE-006/008). Keine Ausfilterung sensibler Felder (STATE-004), keine 512-KiB-Grenze (STATE-010), Titel = `toolId` statt lokalisiertem Titel, Fallback `DateTime.now()` bei Parsefehler (ERR-004). Wiederöffnen mit Werten funktioniert (`tab_host.dart:73–75`) |
| Globaler Fehlerfang/Dialog | **nein** | 0 Treffer für `FlutterError.onError`/`ErrorWidget`/`PlatformDispatcher` | README „Umfang“ nennt ihn |
| Deeplinks/Router | **nein** | kein `go_router`, keine URL-Auswertung | README nennt „Deeplink-Parsing/Routing“ |
| Multitool | nein | – | T4-Einzeiler unbelegt |
| Favoriten, Zuletzt, Einstellungsseite, Zwischenablage, Teilen, Willkommen/Profile, 404, Lazy Loading (`deferred`), Flavors | nein | – | als Demo nicht nötig, außer Lazy Loading (P4) und Deeplink (Szenario 9, AGENTS §7.5 Pflicht) |

**Weitere Prototyp-Befunde:**
- `prototype/README.md:1/4` steht noch auf „(Plan)“ / „geplant“.
- Ein leeres Verzeichnis `mini/packages` ist übrig geblieben.
- `tool_entries.g.dart` importiert weiter `run.dart`, nicht deferred (TOOL-031).

## 6. Befunde

### Blocker

| ID | Befund | Beleg | Korrektur |
|---|---|---|---|
| K-B1 | **Regelkonflikt Werkzeugausführung.** AGENTS §2.6 erlaubt Flutter-/Dart-Werkzeuge **nur** in `refactoring/arc/mini/`. Das Projekt liegt jetzt in `prototype/` mit `.dart_tool/`, `build/`, `pubspec.lock`. In `offene-fragen.md`/`README.md` ist keine Freigabe der Umbenennung dokumentiert | AGENTS §2.5/2.6; `Get-ChildItem prototype -Force` | Maintainer bestätigt `prototype/` als Ersatz für `mini/` (Eintrag in `offene-fragen.md`, AGENTS-Anpassung durch Maintainer), sonst zurück nach `mini/`. Nicht selbst „aufräumen“ |

### Major

| ID | Befund | Beleg | Korrektur |
|---|---|---|---|
| K-M1 | Tool-Konfiguration nicht im Tool-Ordner (T1) | #113; `settings_tools.dart`; ui:05 APP-169 | TOOL-033 (Einstellungsschema in der Definition, generische Einstellungsseite) |
| K-M2 | Geheime Nutzerwerte ohne Konzept; widerspricht STATE-004 | #119; `EAN_DEFAULT_OPENGTIN_APIKEY` | Mini-ADR „Secrets“ (Adapter, nicht in Sicherung, Link, Bericht oder Log) |
| K-M3 | Familien: eine Quelle → fünf Familien und Mitglieds-IDs ungeklärt; EXT-014 vs. EXT-025 | #81; spec/17:45/70; ui:TL-40/42 | EXT-031 „ein `SequenceMember` speist alle Bedienmuster-Familien; ID `<art>_<member>` + Aliase“; EXT-014 → ENTFALLEN (siehe EXT-025) |
| K-M4 | Koordinaten: Ort, Parse-Modi, Ellipsoid-Zuordnung, veraltete Vertragszeile | #93, #118; §4 | Ordner je Format + Generator; EXT-024 auf „ganz/Präfix“ korrigieren; `format(LatLng, {subtype, ellipsoid, precision})`; Tabelle `spec/17` §1 aktualisieren |
| K-M5 | STATE-008 schließt den Bereich `usage` (Nutzungszähler) aus | #115; ui:06 `usage.counts` | Bereich ergänzen |
| K-M6 | Art D (`builder` mit `BuildContext`) im Kern weiter normativ, obwohl unnötig und nicht baubar | EXT-013/019/020; `spec/17` §4 Beispiel; ADR-0036:107 | Art D für Kern-Verträge streichen oder als `uiKey` + generiertes App-Register |
| K-M7 | Prototyp widerspricht Spec und eigenem README: Verlauf (STATE-015/006/004/010), Familie und Koordinaten im Vorstand, Fehlerfang und Deeplink fehlen | §5 | Prototyp an EXT-022–029/STATE angleichen oder README-Umfang ehrlich kürzen; Deeplink und Fehlerfang sind AGENTS-§7.5-Pflicht |

### Minor

| ID | Befund | Beleg |
|---|---|---|
| K-m1 | `SymbolTableView` vs. TOOL-032 | ADR-0036:88 |
| K-m2 | Multitool: `keyMode` falsch beschrieben, Presets/Reihenfolge nicht als Regel, Choices-Provider, `fromTool`, Prefs-Migration fehlen | ADR-0036:126–128; `md_tools.dart`; `persistence/model.dart` |
| K-m3 | Veraltete EXT-Bereiche; Handbuchkapitel 58 fehlt | `zielbild.md:309`, `handbuch/README.md:28` |
| K-m4 | Dubletten TOOL-020 = COMP-016 = EXT-016; COMP-021 ≈ EXT-017 | spec/02, 11, 17 |
| K-m5 | Generator-Konventionen und Reihenfolge der Erweiterungspunkte fehlen (T2/T3) | spec/17 |
| K-m6 | Prototyp: `shared_preferences` ohne Prüfung nach 5.6; README-Status „Plan“; leeres `mini/packages`; Generator nicht deferred | `prototype/README.md`, `packages/gcw_app/pubspec.yaml` |
| K-m7 | Suchbegriffe für generierte Mitglieder nicht geregelt | TOOL-018 |

## 7. Offene Punkte (aktualisiert)

| Nr. | Frage | Stand |
|---|---|---|
| F3 | Beendet ein Tab-Wechsel auch Minuten-Jobs? | offen |
| F6 | Workspace mit reinem Dart-SDK | offen, unverifiziert |
| F7 | `deferred` in echter Größe | offen, unverifiziert |
| F8 | Web-Zeitscheiben | offen (manuell im Prototyp) |
| F9 | `rootBundle` im Hintergrund-Isolate | offen |
| F10 | Zuordnung ui:09a (81 Ausnahmen) → Body-Typen, Grenze 15 | offen |
| E1/E2 | Familienmitglied = eigener Registry-Eintrag (`FormBody`) statt Auswahl/`FamilyBody`? | offen (K-M3) |
| E3 | Art D: streichen oder `uiKey` + generiertes App-Register? | offen (K-M6), Empfehlung: streichen |
| E4 | Stabile Teilfeld-Schlüssel (ui:OFFEN W1) | offen |
| E5 | Multitool-Demo im Prototyp | offen, Empfehlung: ein Einzeiler (ROT-13) |
| **N1** | **`prototype/` statt `mini/` (AGENTS §2.6)?** | **offen, Maintainer-Freigabe nötig** (K-B1) |
| **N2** | **Secrets-Konzept (API-Schlüssel)**: Plattform-Adapter vs. „Nutzer tippt bei Bedarf“ | offen (K-M2) |
| **N3** | **Tool-Einstellungen generisch** (Schema im Tool) oder weiterhin zentrale Seite? | offen (K-M1), Empfehlung: generisch |
