# Review Runde 4: Gesamtprüfung gegen den ursprünglichen Auftrag

Hinweis: KI-unterstützter Review, nicht von Maintainern geprüft
Status: Vorschlag · Datum: 2026-12-01 · Betrifft: alle · Vorgänger: `review-extern.md`, `-r2.md`, `-r3.md`

**Befangenheit:** Die Korrekturen nach R3 und der Neubau des Handbuchs stammen von mir selbst. Dieser
Bericht prüft sie mit derselben Strenge wie die Arbeit der anderen AI. Mehrere Befunde unten
(A1, A2, C1, C3) betreffen Lücken, die ich in Runde 3 übersehen oder selbst nicht aufgelöst habe.

## 0. Gesamturteil

Die Kernarchitektur ist tragfähig und **im Code belegt**: flutterfreier Kern, ein Tool-Vertrag für
App und Server, generierte statt gepflegter Listen, typisierte Fehler, Tabs mit Persistenz, Lazy
Loading im Web. Der Prototyp läuft jetzt im Web, als Android-App (auf dem Emulator geprüft) und als
Server.

Drei Probleme verhindern, dass das Ergebnis schon als verbindliche Vorlage für den Umbau taugt:

1. **Zwei unvereinbare Tool-Modelle (A1, kritisch).** UI-Spezifikation und Arc-Spezifikation
   verlangen `ToolField<T>`/`ToolModel` (TOOL-004, FW-9–11, ARC-026). Prototyp und Handbuch nutzen
   `FieldSpec` + `parse(Map)`. Dazu gibt es keine Delta-Zeile und keinen ADR.
2. **Fehlende Sammel-Erweiterungspunkte (A2, hoch).** Einheiten, Konstanten und Alphabete fehlen
   in Spezifikation und Handbuch, ebenso die Feldarten, die die UI-Spec dafür vorsieht.
3. **Die Spezifikation widerspricht sich und dem Prototyp in mehreren Pflichtregeln (A3).**

## 1. Was ich ausgeführt habe

| Prüfung | Ergebnis |
|---|---|
| `flutter analyze` (strikte Casts/Raw-Types, keine Unterdrückung) | 0 Hinweise |
| `dart format --set-exit-if-changed` (CI-Pfade) | 0 Abweichungen |
| `gen.dart --check` | ok (8 Tools, 49 Texte, 2 Sprachen) |
| Tests Kern / Server / App | 37 / 18 / 41 grün |
| Web-Build | ok (JS + Teildateien; Wasm-Dry-Run scheitert an `flutter_secure_storage`) |
| **Android auf Emulator** (Pixel 6 Pro, API 36, `--flavor normal`) | installiert, startet, Toolliste korrekt; Flaggen-Nachschlagen lädt das Asset (`DE` → „Germany (DE)“) |
| Server | in R3 per HTTP geprüft, Code seitdem unverändert |
| Handbuch `check.py` | grün; 522 Spec-IDs, alle Handbuch-Links auf IDs auflösbar |
| Nicht geprüft | iOS (kein `ios/`), echter Pipeline-Lauf, Handbuch im Browser bis auf drei Seiten |

## A. Spezifikation gegen Anforderungen

### A0. Konzept für Konzept

| # | Konzept (Quelle) | Spezifikation | Prototyp | Handbuch | Urteil |
|---|---|---|---|---|---|
| 1 | Ein Ordner je Tool, keine zentrale Änderung (T1) | TOOL-001, ARCH-004 | ja (8 Ordner, Coverage-Test) | 12, 20 | **erfüllt**; die Rest-Last liegt in generierten Dateien |
| 2 | Keine monolithische Registry, Generator im Build (T2) | TOOL-008–010, ADR-0040 | ja, nicht eingecheckt, Setup-Skript | 15, 90 | **erfüllt** |
| 3 | Explizite Reihenfolge (T3) | TOOL-012/035, EXT-032 | **nein** (Dateireihenfolge) | 1 Treffer | teilweise |
| 4 | Encode/Decode als Eigenschaft (T5) | TOOL-006 | ja (ROT-13, Base64) | 12, 20 | **erfüllt** |
| 5 | Assets ohne `pubspec`-Pflege (T6) | TOOL-014/015/019 | **nein** (Hand-Eintrag, JSON statt Ordner) | 22 | teilweise |
| 6 | Zahlenfolgen (T4) | EXT-014/025 | n-te Zahl, 3 Mitglieder | 21 | teilweise: Bereich, Vorkommen, Prüfen fehlen; `source`-Arten (EXT-025) nicht umgesetzt |
| 7 | Koordinatenformate (T4, U7) | EXT-012/013/022–024 | 4 Formate, Teilfelder aus Daten | 23 | teilweise: Auto-Erkennung beim Einfügen fehlt |
| 8 | Multitool (T4) | TOOL-020, EXT-016/027–029/035 | Decoder-Liste | 23 | teilweise: Optionen, Presets, Instanzen (EXT-027/029/035) fehlen; „Einzeiler“ sind 2 Zeilen |
| 9 | Irrationale Zahlen (T4, #130) | EXT-017 (eine Zeile) | – | nur erwähnt | **nur Papier** |
| 10 | **Einheiten** (Nutzerwunsch, 16 Kategorien, 11+ Tools mit `GcwUnitInput`) | **fehlt** | – | **fehlt** | **Lücke** (A2) |
| 11 | **Konstanten** (physikalisch, mathematisch) | **fehlt** | – | **fehlt** | **Lücke** (A2) |
| 12 | **Alphabete** (geteilte Datenart, `GcwAlphabetChoice`) | nur STATE-029 (Speicher) | – | 1 Treffer | **Lücke** |
| 13 | Symboltabellen (372) | TOOL-019/032, ADR-0025 | JSON-Ersatz | 22 | teilweise |
| 14 | Auswahlgruppen (118) | TOOL-012 | – | 1 Treffer | **nur Papier** |
| 15 | Eine UI für alle Größen (U1) | UI-001/002, UIX-APP | 3 Fensterklassen | 05, 55 | **erfüllt** |
| 16 | GUI austauschbar ohne Tool-Ordner (U1) | UI-008 | ja | 05, 16 | **erfüllt** |
| 17 | Feld-IDs, zentrale Speicherung, kein Riesen-JSON (U2, U4) | STATE-006/008 | Records `v1/…` | 30 | **erfüllt** |
| 18 | Tabs von Anfang an (U3, D16) | STATE-012–016/032/033 | Vorschau, Kopie, Persistenz | 30 | erfüllt; Navigation ≠ D24 (4 Ziele) |
| 19 | Verlauf | STATE-010/015/025 | ja (50 Einträge) | 30 | erfüllt |
| 20 | i18n ohne Context-Ballast, statische Schlüssel, Crowdin (U5) | L10N-001–026 | ARB je Tool, Fallback | 50 | teilweise: Rahmen-Texte als Dart-Map, Suchindex fehlt |
| 21 | Theme-Konstanten (U6) | UI-011–014, UIX-THM | Palette, Rollen | 05, 55 | erfüllt |
| 22 | Sprache/Theme/Schrift ad hoc (U8) | UIX-THM-011/012 | ja | 50, 55 | erfüllt |
| 23 | Spezialkomponenten (U7): Karte, Tabelle, Painter, Formelrechner | COMP-001–021 | – | 80 | **nur Papier** |
| 24 | Fehlerkonzept (Q1) | ERR-001–019, TOOL-041 | ja, ohne Bericht und ohne `ErrorBoundary` | 40 | teilweise |
| 25 | UI-Tests (Q2) | TEST-005–009 (`pumpTool`) | Widget-Tests, **kein Harnisch** | 60 | teilweise; Spec-MUSS nicht erfüllt |
| 26 | Logiktests (Q3) | TEST-026–030 | Records, `ValueVariant` | 60 | erfüllt |
| 27 | Schlanke Abhängigkeiten (Q4) | DEP-001–018 | 3 Pakete, gekapselt | 75 | erfüllt; `flutter_secure_storage` ungenutzt (D4) |
| 28 | Build-Varianten (P1) | BUILD-001–005 | Android ID+Name | 70 | teilweise: kein Logo, kein iOS |
| 29 | Server (P2) | BUILD-006–026 | REST, Jobs, OpenAPI | 65 | **erfüllt** |
| 30 | Deeplinks Browser + App (P3) | NAV-003–019 | Parser, Vorbefüllung | 35 | teilweise: keine App Links, kein `go_router` |
| 31 | Web schnell, Lazy Loading (P4) | NAV-012–016, TOOL-040 | `deferred` je Tool | 15, 35 | erfüllt (8 Tools); 1.000 Module ungemessen |
| 32 | Migration (P5) | ARC-027, EXT-031 | – | 85 (alt) | **nur Papier**, Runde 7 offen |
| 33 | Pipeline (P6) | CI-001–024 | Datei, nie gelaufen | 90 | teilweise |
| 34 | Zwischenablage, Willkommen/Profile, Favoriten, Sichern/Laden, Teilen/QR (UI-Spec D4/D7/D17/D19) | STATE, UIX-SCR | – | nur Zielbild-Bilder | **nur Papier** |
| 35 | Capabilities (A4 der UI-Spec) | ARC-028 | – | erwähnt | **nur Papier** |

### A1. Zwei Tool-Modelle (kritisch)

| Quelle | Modell |
|---|---|
| UI-Spec `03-framework` FW-9–11 | `ToolField<T> extends ValueNotifier<T>`, `ToolModel` mit Fabrikmethoden, `enum FieldKind { text, integer, decimal, flag, choice, pick, dateTime, stringList, keyValues }` |
| Arc-Spec TOOL-004 | „`model.dart` MUSS alle Eingaben als `ToolField<T>` … deklarieren“ |
| Arc-Spec ARC-026, DELTA-025 | Reaktivität im Kern über `GcwObservable` statt `ValueNotifier` |
| Arc-Spec UI-023, UIX-KIT-015 | sealed `FieldKind` mit `text, number, coordinate, multi` |
| Arc-Spec TEST-006 | Harnisch setzt „Text, Zahl, Schalter, Auswahl, Datum, Liste, Schlüssel/Wert, Koordinate“ |
| Prototyp, Handbuch 12/20 | `FieldSpec` in der Definition, unveränderliche Modellklasse, handgeschriebenes `parse(Map)`; kein `ToolField`, kein `GcwObservable` |

Es gibt also drei Feldart-Listen und zwei Modellansätze, ohne Delta-Zeile und ohne ADR. Ein neues
Teammitglied liest im eingebetteten UI-Handbuch (`ui/12-tool-modell.html`) das eine Modell und
im Architektur-Handbuch das andere.

**Maßnahme:** einen ADR „Feldmodell“ schreiben und eine Option wählen:

| Option | Vorteil | Nachteil |
|---|---|---|
| a) `FieldSpec<T>` typisiert + **generisches** Parsen aus der Feldart; Modell bleibt Klasse | kein handgeschriebenes `parse` je Tool (spart ×1.000 Boilerplate), Server-Schema und UI aus einer Quelle | Abweichung von FW-11 muss als DELTA stehen |
| b) `ToolField<T>`/`ToolModel` wie UI-Spec, `GcwObservable` im Kern | UI-Spec bleibt unverändert | reaktiver Zustand im Kern, Prototyp muss umgebaut werden |

Meine Empfehlung ist **a)**. Dann gehören TOOL-004, ARC-026, UI-023 und TEST-006 auf eine Liste
gebracht, ergänzt um DELTA-Zeilen zu FW-9/FW-11. Außerdem muss die Feldart-Liste den 14
Eingabebausteinen der UI-Spec zugeordnet werden (u. a. `GcwUnitInput`, `GcwAlphabetChoice`,
`GcwDateTimeInput`, `GcwColorInput`, `GcwFileInput`, `GcwListEditor`, `GcwSwitch`, `GcwChoice`).

### A2. Fehlende Erweiterungspunkte

Im Bestand gemessen:
- `unit_converter/logic/` hat 16 Kategorien in `unit_category.dart`. 17 Dateien referenzieren die
  Kategorien.
- `gcw_unit_input` nutzen 11 Dateien, darunter Koordinaten-Werkzeuge und Wetter-Tools.
- `physical_constants` ist eine `Map<String, PhysicalConstant>`, `mathematical_constants` hat 157
  Zeilen.
- `alphabet_values` wird von 7 Dateien genutzt.

Spezifikation (EXT-Tabelle) und Handbuch nennen nur Formate, Folgen, Multitool, irrationale
Zahlen, Symboltabellen und Prüfziffern.

**Maßnahme:**
- In `spec/17-erweiterungen.md` Verträge ergänzen: `UnitCategory`/`Unit` (Kern), Feldart `unit`
  (Renderer `GcwUnitInput`), `PhysicalConstant`/`MathConstant` als Familie, `Alphabet` als geteilte
  Datenart (STATE-029) mit Feldart `alphabet`.
- Je ein Szenario „neue Einheit“ und „neue Konstante“ in `zielbild.md` §9 aufnehmen.
- Ein HowTo im Handbuch schreiben.
- Optional einen Prototyp-Beleg bauen (eine Einheitenkategorie mit zwei Einheiten).

### A3. Widersprüche in der Spezifikation (Pflichtregeln)

| Regel | sagt | Wirklichkeit / andere Regel |
|---|---|---|
| TOOL-001 | Ordner MUSS `logic/` enthalten | kein Tool im Prototyp hat `logic/`; Handbuch 20 auch nicht |
| TOOL-002 | Konstante MUSS `toolDefinition` heißen | Prototyp: `divideDefinition` usw.; der Generator sucht per Regex |
| TOOL-004 | `ToolField<T>` | siehe A1 |
| TOOL-023 | Definition DARF keine Datendateien importieren | EXT-037 erlaubt `members_data.dart` |
| TOOL-025 | `tool_runners.g.dart` MUSS `id → Tool` enthalten | Prototyp: `tool_summaries.g.dart` mit `loadTool` (TOOL-040) |
| TOOL-030 | `longRunning` nur mit `runJob` | `runJob` ist kein Vertragsteil mehr (TOOL-024) |
| ARC-026 | `GcwObservable` MUSS | nicht vorhanden, nicht nötig im FieldSpec-Modell |
| TEST-005–007 | `pumpTool`, `h.errors.take<T>()` MUSS | nicht vorhanden; Handbuch markiert es als Zielbild, die Spec als Pflicht |
| Prüfwege | `registry_test.dart`, `imports_test.dart`, `model_test.dart` … | existieren nicht; es fehlt eine Kennzeichnung „Zielbild-Test“ vs. „im Prototyp vorhanden“ |

**Maßnahme:**
- Jede Zeile entweder anpassen oder per `ENTFALLEN (siehe …)` ersetzen.
- In `spec/README.md` eine Spalte bzw. Legende ergänzen: „Prüfweg existiert im Prototyp: ja/nein“.

### A4. Abweichungen von AGENTS.md

- **Mini-Projekt:** Es liegt unter `refactoring/arc/prototype/` statt `refactoring/arc/mini/`
  (AGENTS 7.1, 2.6). Das ist nie per ADR oder Rückfrage geklärt.
- **Umfang:** 41 ADRs und 522 Regeln. AGENTS fordert kurze ADRs (1–2 Seiten); ADR-0036 hat 9,5 KB.
  Der ADR-Index hilft, die Last bleibt aber.
- **Begründet verworfen:** Kein Anforderungsstatus „begründet verworfen“ genutzt, obwohl z. B.
  iOS-Flavors faktisch vertagt sind.

## B. Architekturqualität

### B1. Was gut ist (belegt)

- Die Abhängigkeitsregel ist per Test erzwungen.
- Ports und Adapter für Speicher, Assets und Secrets, eine Composition Root.
- Es gibt einen Einstieg `runValues` für App und Server.
- Sealed Typen (`Result`, `JobEvent`, `ToolOutput`, `FieldKind`, `ToolBody`) machen Vollständigkeit
  zur Compilerfrage.
- Strenge Eingaben und typisierte Fehler.

### B2. Was schlechter ist als nötig

| # | Befund | Beleg | Verbesserung |
|---|---|---|---|
| B2.1 | Jedes Tool schreibt `parse` von Hand (5–15 Zeilen `is!`-Prüfungen) | 8 von 8 `run.dart` | generisches Parsen aus typisiertem `FieldSpec<T>` (A1a); Tool liefert nur `M Function(FieldValues)` |
| B2.2 | `ToolSummary` kopiert sieben Felder der Definition | `tool.dart` | Summary = Definition ohne Generics (`ToolDefinition<dynamic>` direkt verwenden) |
| B2.3 | `schema: 'XSchema'` ist ein Pflichtfeld ohne Funktion | alle Definitionen | streichen; OpenAPI entsteht aus `FieldSpec` |
| B2.4 | Zwei Dateien je Erweiterungspunkt (`members_data` + `members`) | EXT-037 | Generator ordnet Funktionen per Namenskonvention zu, **oder** Daten als `const` neben einem `Map<String, Function>`; dazu Kosten/Nutzen im ADR offen vergleichen |
| B2.5 | `ToolPage` 473 Zeilen, kennt Koordinatenformat/-untertyp | `tool_page.dart` | Koordinatenzustand in einen eigenen Controller im Feld-Widget; Verlauf über einen `ToolSession`-Dienst |
| B2.6 | `TabHost` 381 Zeilen mischt Rahmen, Verlauf, Nutzung, Einstellungen | `tab_host.dart` | Einstellungen in einen `SettingsController`, Verlauf in den Controller |
| B2.7 | `server.dart` 637 Zeilen mit globalem Zustand | `server.dart` | Router, `JobRegistry`, `OpenApiBuilder` getrennt; Zustand als Objekt statt Top-Level-Variablen |
| B2.8 | Drei generierte Listen aller Tools (`tool_entries`, `tool_summaries`, `toolTexts`) | `*.g.dart` | `tool_entries` nur für Server/Tests; Texte je Locale in eigene Dateien (L10N-018) |
| B2.9 | `FieldRenderContext` trägt Koordinaten- und Mehrfachauswahl-Parameter für alle Renderer | `field_renderer.dart` | je Feldart ein kleiner Kontext oder ein Feld-Controller je Art |

### B3. Komplexität sparen, ohne Anforderungen zu verlieren

1. **Feldmodell vereinheitlichen** (A1). Das spart je Tool `parse`, eine Feldart-Liste und
   mehrere Regeln.
2. **ADR-Bestand verdichten:** Korrektur-ADRs (0024→0034, 0031→0032, 0038–0041) in die
   Ursprungs-ADRs einarbeiten und die alten auf „ersetzt“ setzen. Ziel: höchstens 20 gültige ADRs.
3. **Spezifikation in „Pflichtkern“ und „Zielbild-Katalog“ teilen:** etwa 80 MUSS-Regeln, die ein
   Tool-Autor kennen muss, getrennt von Plattform- und Migrationsdetails.
4. **`flutter_secure_storage` aus dem Prototyp entfernen:** Der Port bleibt, der Adapter ist
   ungenutzt (`secrets` wird nirgends gelesen), blockiert Wasm und stammt von einer Einzelperson.

## C. Handbuch

### C1. Spiegelt es die Spezifikation?

**Teilweise.** Es spiegelt den **Prototyp** genau. Wo Spezifikation und Prototyp auseinanderlaufen
(A1, A3), erklärt das Handbuch die Prototyp-Variante, ohne den Widerspruch zu nennen. Dazu
kommt: Das eingebettete UI-Handbuch (`ui/12-tool-modell.html`, `ui/60-tools-bauen.html`) lehrt
`ToolField`/`ToolModel` mit eigenen Code-Beispielen. Ein Neueinsteiger hat damit zwei
widersprüchliche Anleitungen „Neues Tool bauen“.

**Maßnahme:**
- Nach der Entscheidung zu A1 eine Seite „UI-Handbuch und Architektur: was gilt wo“ schreiben, mit
  einer Tabelle der Begriffe (UI-Handbuch-Begriff → Architektur-Begriff → Status).
- In Kapitel 12 und 20 einen deutlichen Hinweis auf die abweichenden Kapitel des UI-Handbuchs
  setzen.

### C2. Aufbau, Logik, Umfang

| Punkt | Bewertung |
|---|---|
| Lesepfade, Rollen der Dokumente, Start | gut (Kapitel 00) |
| Rundgang mit Konzept je Bildschirm | gut (Kapitel 01) |
| Code-Kapitel zum Prototyp mit Datenfluss | gut (Kapitel 02) |
| How-Tos mit Schritt-für-Schritt und Fehlerbildern | gut (12, 20, 21, 23) |
| SOLID/Clean-Architecture-Analyse mit offenen Abweichungen | gut (16) |
| **Fehlend:** Einheiten, Konstanten, Alphabete, Auswahlgruppen, Capabilities, Feldarten der UI-Spec | Lücke (A2) |
| **Veraltet:** 80 (Spezialkomponenten), 85 (Migration) unverändert seit Runde 6 | prüfen |
| **Redundanz:** 01 und 05 zeigen dieselben Bilder mit ähnlichem Text; 12/20/21/23/58 erklären `members_data` mehrfach | Text kürzen, auf eine Stelle verweisen |
| Zielbild-Code mitten in Prototyp-Kapiteln (`pumpTool`, `FakeJobRunner`) | markiert, aber verwirrend; eigener Abschnitt „Zielbild“ je Kapitel |
| Umfang | ≈ 27.000 Wörter in 29 Kapiteln plus das eingebettete UI-Handbuch; für Neueinsteiger viel, eine „15-Minuten-Fassung“ fehlt |

### C3. Bebilderung

- **Screenshots:** 17 Motive des Flutter-Prototyps (hell/dunkel), 14 des UI-Zielbilds. Inhaltlich
  passen sie: Fehlerkarte in Kapitel 40, Fortschritt in 45, Familie in 21, Format in 23, Tabs und
  Verlauf in 30.
- **Mehrfach verwendet:** `proto-start-compact` steht 4×, sechs weitere Motive 3×. Im Kapitel 50 (i18n)
  sind drei Bilder für eine Aussage zu viel.
- **Fehlende Motive:**
  - globaler Fehlerdialog (es gibt keinen Weg, ihn auszulösen; einen Debug-Schalter ergänzen oder
    das Bild aus dem Widget-Test erzeugen)
  - Koordinatenformat mit Untertyp (GK)
  - Multitool mit Fehler „unbekannter Decoder“
  - Android-Screenshot (jetzt möglich, Emulator vorhanden)
- **Diagramme:** 37 SVG. Breite `flowchart LR` mit vielen Knoten (Kapitel 21, 23) werden in
  ≈ 300 px Breite gerendert und sind ohne Zoom kaum lesbar. Diese auf `TB` umstellen oder teilen.
  Der Klassendiagramm-Text in Kapitel 12 ist ebenfalls klein.

### C4. Requirements verlinkt?

Regel-IDs: ja, durchgängig und geprüft (522 IDs, 0 tote). **R-IDs** (T1, U3 …) stehen im Kopf
jedes Kapitels, sind aber nicht auf `anforderungen.md` verlinkt. Ein Link je Kopfzeile genügt.

## D. Prototyp

### D1. Lauffähigkeit

| Variante | Stand |
|---|---|
| Web | Build ok; Screenshots aus echtem Lauf |
| Android | Build ok, **auf dem Emulator gestartet und bedient** (Liste, Tool, Asset-Laden) |
| Server | ok (R3); Code unverändert |
| iOS | fehlt |
| Windows-Desktop | nicht Ziel, nicht geprüft |

### D2. Fehler und tote Teile im Code

| # | Befund | Beleg | Schritt |
|---|---|---|---|
| D2.1 | **Standard-Koordinatenformat wirkungslos**: wird gespeichert, aber `ToolPage` nutzt immer `coordinateFormats.first` | `tab_host.dart` 38/113 vs. `tool_page.dart` `initState` | an `ToolPage` übergeben oder aus `services.storage` lesen; Widget-Test |
| D2.2 | `SecretStore` wird erzeugt, aber nie benutzt | `services.dart` | entfernen oder eine Demo (z. B. API-Token-Feld) |
| D2.3 | Untere Leiste zeigt Vorschau und Tabs als eigene Ziele | Screenshot `proto-tabs-compact` | auf 4 Ziele nach D24 oder in der README stärker als Abweichung kennzeichnen |
| D2.4 | `ErrorWidget.builder` mit festem englischem Text, `FlutterError.onError` öffnet je Fehler einen Dialog ohne Entdoppelung | `main.dart` | einen Dialog je Frame; Text aus dem Katalog per `PlatformDispatcher.locale` |
| D2.5 | `index`-Feld: UI sendet `num.tryParse` (kann `double` liefern); `parse` verlangt `int` | `tool_page.dart`, `number_sequences/run.dart` | richtig so, aber die Fehlermeldung „Feld prüfen“ sagt nicht „ganze Zahl“; eigener Code `error_field_integer` |
| D2.6 | Keine Reihenfolge (T3) | `gen.dart` sortiert nach Pfad | `order` in `ToolDefinition`, Generator sortiert |

### D3. Kommentare für Einsteiger

- **Gut erklärt:** `result.dart`, `job.dart`, `server.dart` (Kopf), `field_renderer.dart`,
  `tabs_controller.dart` (Warum-Teil), `prefs_key_value_store.dart`.
- **Dünn:** Die `run.dart` der Tools haben 2–4 % Kommentarzeilen
  (`coordinate_format/run.dart` 1 von 51, `multi_tool/run.dart` 2 von 59). `tab_host.dart` hat 3 %.
- **Nicht erklärt, obwohl häufig:** `mounted` (15 Verwendungen), `ValueKey` (13),
  `addPostFrameCallback` (2), `WidgetsBindingObserver`, `ChangeNotifier`/`notifyListeners`,
  `BuildContext`.
- **Sprache gemischt:** überwiegend Deutsch, einzelne englische Doc-Kommentare (`ToolEntry`).
  UI-Spec R4 verlangt Englisch für Code-Kommentare; eine Entscheidung fehlt.

**Maßnahme:**
- Je Datei einen Kopfkommentar nach dem Muster in `result.dart` schreiben („Was ist das“, „Warum
  so“, „Sprachliche Hinweise“).
- Die genannten Flutter-Begriffe an ihrer ersten Verwendung erklären.
- Die Sprache festlegen (Vorschlag: Englisch im Zielcode, Deutsch nur im Prototyp, als DELTA).

### D4. Taugt er als Anschauungsobjekt?

**Für die Kernarchitektur ja.** Tool-Vertrag, Generator, Erweiterungspunkte, Zustand, Fehler,
Jobs, Server und Lazy Loading sind vorhanden und getestet. **Für den Umbau nein, noch nicht**, aus
vier Gründen:
- Das Feldmodell weicht von beiden Spezifikationen ab (A1).
- Die häufigsten Sammeltypen des Bestands (Einheiten, Konstanten, Alphabete) fehlen.
- Keine Spezialkomponente (Karte, Tabelle, Painter) ist angefangen.
- Die vollständige Rahmen-UI fehlt (vier Ziele, Willkommen, Favoriten, Sheets).

Für die Migration fehlt ein Pilot-Tool **aus dem Bestand** (z. B. `alphabet_values` oder
`unit_converter`). Daran ließe sich der Migrationsweg (P5) zeigen.

## E. Maßnahmen (nach Priorität)

**P0**
1. **ADR „Feldmodell“:** A1 entscheiden, TOOL-004/ARC-026/UI-023/TEST-006 angleichen,
   DELTA-Zeilen zu FW-9/FW-11, Zuordnung der 14 Eingabebausteine zu Feldarten.
2. **Widersprüche aus A3 auflösen:** TOOL-001/002/023/025/030, TEST-005–007. Jede Regel bekommt
   die Kennzeichnung „Prüfweg vorhanden: ja/nein“.
3. **Einheiten, Konstanten, Alphabete** als Erweiterungspunkte spezifizieren (A2), mit Szenarien
   und HowTo.
4. **D2.1 beheben:** Standardformat wirken lassen, mit Test.

**P1**
5. Generisches Parsen aus `FieldSpec<T>` (B2.1), `schema` streichen (B2.3), `ToolSummary`
   vereinfachen (B2.2).
6. Handbuch: Seite „UI-Handbuch vs. Architektur“ (C1), Kapitel 80/85 aktualisieren, R-IDs
   verlinken, Redundanz 01/05 abbauen, breite Diagramme umbauen.
7. Kommentare nach D3 und eine Sprachentscheidung.
8. `SecretStore`-Adapter entfernen oder demonstrieren (D2.2, B3.4).
9. Reihenfolge `order` (T3) im Generator.

**P2**
10. `ToolPage`, `TabHost`, `server.dart` schneiden (B2.5–2.7).
11. Ein Pilot-Tool aus dem Bestand migrieren (`unit_converter` deckt A2 und P5 zugleich ab).
12. Rahmen nach D24 (vier Ziele), Fehlerdialog-Screenshot, Android-Screenshots.
13. ADR-Verdichtung und Spec-Teilung (B3.2/3).
14. AGENTS-Abweichung `prototype/` vs. `mini/` mit dem Maintainer klären.

## F. Abschluss-Check

`git status --porcelain` zeigt `AGENTS.md`, `refactoring/`, `tmp/` und weiterhin die zwei Dateien
`test/architecture_test.dart` und `test/members_consistency_test.dart` im Projekt-Root. Sie stammen
aus meiner vorigen Sitzung, liegen außerhalb des Schreibbereichs, und das Löschen hat die
Schutzregel blockiert. **Bitte von Hand entfernen.**

Den Emulator habe ich für diese Prüfung gestartet und wieder beendet, ebenso Gradle-Daemons und
den adb-Server. Mein temporärer Ordner `_tmp_agent_r4` ist gelöscht.
