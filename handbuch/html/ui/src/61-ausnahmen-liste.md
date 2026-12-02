# Ausnahme-Tools: vollständige Liste

Alle 94 Tools, die nicht dem Standardschema folgen, mit Klasse, Grund, Kurzform der Lösung und Testrezept. Die Übersicht der Gruppen und die Arbeitsweise stehen auf der Seite [Tools bauen](60-tools-bauen.md#8-ausnahme-tools).

> **Achtung:** Diese Tabelle ist eine Kurzfassung. Maßgeblich ist je Tool die Zeile in der Spezifikation (`09a-ausnahmen.md`), dort stehen Bausteine, Fähigkeiten und Webverhalten vollständig. Vor dem Umbau eines Tools die Altquelle lesen und die Zeile prüfen.

Klassen: `FULLSCREEN` (eigene Vollfläche), `SPECIAL` (Sonderlösung im Standardrahmen), `UNKNOWN` (nicht zuordenbar, meist einfach), `ROUTE` (nur Route), `STANDARD` (Standardschema mit Unterseiten oder Übergabe).

## Painter und Raster (31)

| ID | Klasse | Grund | Lösung (Kurzform) | Rezept |
|---|---|---|---|---|
| `babylonnumbers` | SPECIAL | Keilschrift-Ziffern als Grafik (SegmentDisplayOutput). | `FormBody` | P1 · web: run |
| `binary2image` | SPECIAL | Binärfolge zu Bild (Bildausgabe, Export, Vollbild-Route). | `FormBody` | P1 · web: run |
| `braille` | SPECIAL | Braille-Punkte als Grafik, Punkte antippbar (SegmentDisplayOutput). | `FormBody` | P1 · Golden · web: run |
| `brailledotnumbers` | SPECIAL | Braille-Punktnummern als Grafik (SegmentDisplayOutput). | `FormBody` | P1 · web: run |
| `cistercian` | SPECIAL | Zisterzienser-Ziffern als Grafik (Painter, Canvas-Eingabe). | `FormBody` | P1 · web: run |
| `lueneburg_calculation_table` | SPECIAL | Rechentafel als Grafik mit Addition/Subtraktion. | `FormBody` | P1 · web: run |
| `mayacalendar` | SPECIAL | Maya-Kalender mit Glyphen-Grafik. | `FormBody` | P1 · web: run |
| `mayanumbers` | SPECIAL | Maya-Ziffern als Glyphen-Grafik. | `FormBody` | P1 · Golden · web: run |
| `music_notes` | SPECIAL | Notenschlüssel/Noten als Grafik, Segment-Eingabe. | `FormBody` | P1 · web: run |
| `predator` | SPECIAL | Predator-Glyphen als Grafik. | `FormBody` | P1 · web: run |
| `punchtape` | SPECIAL | Lochstreifen als Grafik (Text/Grafik, dezimal/binär). | `FormBody` | P1 · Golden · web: run |
| `segmentdisplay_14segments` | SPECIAL | 14-Segment-Anzeige (Painter, Segmente antippbar). | `FormBody` | P1 · web: run |
| `segmentdisplay_16segments` | SPECIAL | 16-Segment-Anzeige (Painter). | `FormBody` | P1 · web: run |
| `segmentdisplay_7segments` | SPECIAL | 7-Segment-Anzeige (Painter). | `FormBody` | P1 · Golden · web: run |
| `semaphore_telegraph` | SPECIAL | Flaggenalphabet als Grafik (Id kollidiert mit der Symboltabelle). | `FormBody` | P1 · web: run |
| `shadoksnumbers` | SPECIAL | Shadok-Ziffern als Grafik. | `FormBody` | P1 · web: run |
| `telegraph_chappe` | SPECIAL | Chappe-Telegraf: Codebuch, Text/Grafik, Grafik-Eingabe. | `FormBody` | P1 · Golden · web: run |
| `telegraph_chappe_foybreguet` | SPECIAL | Foy-Breguet-Telegraf. | `FormBody` | P1 · web: run |
| `telegraph_edelcrantz` | SPECIAL | Edelcrantz-Telegraf. | `FormBody` | P1 · web: run |
| `telegraph_murray` | SPECIAL | Murray-Telegraf. | `FormBody` | P1 · web: run |
| `telegraph_ohlsen` | SPECIAL | Ohlsen-Telegraf. | `FormBody` | P1 · web: run |
| `telegraph_pasley` | SPECIAL | Pasley-Telegraf. | `FormBody` | P1 · web: run |
| `telegraph_popham` | SPECIAL | Popham-Telegraf. | `FormBody` | P1 · web: run |
| `telegraph_prussia` | SPECIAL | Preußischer Telegraf. | `FormBody` | P1 · web: run |
| `telegraph_steinheil` | SPECIAL | Steinheil-Telegraf. | `FormBody` | P1 · web: run |
| `triangle_euclidic` | SPECIAL | Dreieck mit Bildausgabe (987 Zeilen, Zeichnung). | `FormBody` | P1 · web: run |
| `grid` | FULLSCREEN | Konfigurierbares Raster als Zeichenfläche (Root-Expanded, Painter + Touch). | `CustomBody` mit einem Modell | P2 · web: run |
| `gameoflife` | SPECIAL | Zellraster-Painter mit Schrittsteuerung, RLE-Import und -Export. | `FormBody` | P2 · web: run |
| `logicalsupporter` | SPECIAL | Logik-Rätsel-Raster (Painter, Touch), Import/Export, Zwischenablage. | `FormBody` | P2 · web: run |
| `machine_identification_code` | SPECIAL | Punktraster (Maschinen-ID) als Eingabe-Painter mit Parity-Prüfung. | `FormBody` | P2 · web: run |
| `tupper_formula` | FULLSCREEN | Pixelraster als Eingabe und Ausgabe (Touch-Canvas), Bild-Export. | `FormBody` | P2 · web: run |

## Datei (21)

| ID | Klasse | Grund | Lösung (Kurzform) | Rezept |
|---|---|---|---|---|
| `animated_image` | SPECIAL | Zerlegt animierte Bilder (Datei-Eingabe, Galerie, Tabelle, Export). | `FormBody` | F1 · web: partial |
| `animated_image_morse_code` | SPECIAL | Liest Morse aus der Blinkfolge eines animierten Bildes (Datei-Eingabe, Async-Job). | `FormBody` | F2 · web: partial |
| `bundeswehr_talkingboard_auth` | SPECIAL | Lange Eingabe mit Tabellen (aufklappbar), Maskenfelder, Tabellen-Export. | `FormBody` | F1 · web: partial |
| `bundeswehr_talkingboard_code` | SPECIAL | Wie `auth`: Tabellen, Export, Dialoge. | `FormBody` | F1 · web: partial |
| `exif` | SPECIAL | Datei-Eingabe, Ausgabe als Sektionenliste (Vorschau, Tabellen, Karte, Koordinaten). | `FormBody` | F1 · web: partial |
| `hexstring2file` | SPECIAL | Hex-Text zu Datei: Ausgabe je nach erkanntem Typ (Bild, Text, Ton, Archiv). | `FormBody` | F1 · web: partial |
| `hexviewer` | SPECIAL | Datei-Eingabe, seitenweise Hex-Ansicht mit Seiten-Spinner. | `FormBody` | F1 · web: partial |
| `hiddendata` | SPECIAL | Modus-Schalter blendet zwei fast unabhängige Unter-UIs ein (Verbergen/Finden), zwei Dateieingaben. | `FormBody` | F1 · web: partial |
| `image_colorcorrections` | FULLSCREEN | Vorschau muss oben fixiert bleiben, Optionen scrollen darunter | `CustomBody` mit zwei Bereichen: auf `compact` Vorschau oben angeheftet (höchstens 40 % der Höhe) und scrollende Regler, ab `medium` Vorschau links und Regler rechts | X10 · web: partial |
| `image_fliprotate` | SPECIAL | Bild laden, drehen/spiegeln, Export. | `FormBody` | F1 · web: partial |
| `image_stretchshrink` | SPECIAL | Bild laden, dehnen/stauchen, Export. | `FormBody` | F1 · web: partial |
| `jab_code` | SPECIAL | Bild/Code lesen und erzeugen (Datei, Export). | `FormBody` | F1 · web: partial |
| `magic_eye` | SPECIAL | Autostereogramm per Bild-Datei lösen (Async-Job). | `FormBody` | F2 · web: partial |
| `midi_coding` | SPECIAL | Erzeugt MIDI-Datei und Notengrafik, Wiedergabe. | `FormBody` | A1 · web: partial |
| `piet` | SPECIAL | Bild-Programmiersprache: Bild laden, interpretieren. | `FormBody` | F1 · web: partial |
| `qr_code` | SPECIAL | Lesen aus Bilddatei und Erzeugen (Bild-Ausgabe, Export). | `FormBody` | F1 · web: partial |
| `stegano` | SPECIAL | Daten in Bildern verstecken/lesen, Verschlüsselung. | `FormBody` | F1 · web: partial |
| `symbol_replacer` | FULLSCREEN | Bild-basierter Ersetzer mit Auswahl, eigener Scroll-/Expanded-Struktur, Suche über Symboltabellen (Async-Job). | `CustomBody` | X9 · web: partial |
| `visual_cryptography` | SPECIAL | Zwei Bilder überlagern/zerlegen (Async). | `FormBody` | F2 · web: partial |
| `wasd` | FULLSCREEN | Eingabe hängt vom Modus ab (Kodieren/Dekodieren, Tastensatz, 4/8 Richtungen, bis zu 8 eigene Tasten), Bildausgabe mit Export. Kein Painter, kein … | `FormBody` | X11 · web: partial |
| `waveform` | SPECIAL | Audio laden, Wellenform darstellen/erzeugen. | `FormBody` | A1 · web: partial |

## Karte (1)

| ID | Klasse | Grund | Lösung (Kurzform) | Rezept |
|---|---|---|---|---|
| `coords_openmap` | FULLSCREEN | Vollflächige Karte, eigenes Layout, kein Eingabe/Ausgabe-Schema | `CustomBody` | M1 · web: partial |

## Spiele-Solver (5)

| ID | Klasse | Grund | Lösung (Kurzform) | Rezept |
|---|---|---|---|---|
| `sudokusolver` | SPECIAL | Spielfeld ist zugleich Eingabe und Ausgabe, Seiten-Spinner für Lösungen. | `FormBody` | P2 · Golden · web: run |
| `wordokusolver` | SPECIAL | Wordoku-Spielfeld als Eingabe und Ausgabe. | `FormBody` | P2 · web: run |
| `tridokusolver` | SPECIAL | Tridoku-Spielfeld als Eingabe und Ausgabe. | `FormBody` | P2 · web: run |
| `numberpyramidsolver` | SPECIAL | Zahlenpyramide als Eingabe-Painter. | `FormBody` | P2 · web: run |
| `nonogramsolver` | SPECIAL | Nonogramm-Raster als Eingabe und Lösungsanzeige. | `FormBody` | P2 · web: run |

## Jobs und Interpreter (3)

| ID | Klasse | Grund | Lösung (Kurzform) | Rezept |
|---|---|---|---|---|
| `verbal_arithmetic` | SPECIAL | Async-Löser für Buchstabenrechnungen mit Fortschritt. | `FormBody` | J1 · web: run |
| `gcwizard_script` | SPECIAL | Code-Editor (BASIC) mit resumierbarem Interpreter (INPUT/PRINT/OPENFILE/SAVEFILE unterbrechen den Lauf), Grafik-/Karten-/Tonausgabe … | `CustomBody` | X2 · web: skip-partial |
| `wherigo` | SPECIAL | GWC-Cartridge-Analyse: 8 Ansichten (Benutzer) bzw. 17 (Experte), Isolate-Analyse, PopScope-Rückfrage, Karte, Medien-Export. 1449 Zeilen in einem … | `CustomBody` | X3 · web: skip-partial |

## Unterseiten (4)

| ID | Klasse | Grund | Lösung (Kurzform) | Rezept |
|---|---|---|---|---|
| `elementsofgeocaching` | SPECIAL | Kachel-Raster mit Detailseiten (Navigator.push). | `FormBody` | R1 · web: run |
| `periodictable` | SPECIAL | Periodensystem-Raster mit Detailseiten. | `FormBody` | R1 · web: run |
| `multidecoder` | SPECIAL | Führt konfigurierbar viele andere Tools aus (47 Adapter), Konfiguration als eigene Unterseite mit Persistenz, Web-API | `FormBody` | M2 · web: run |
| `formulasolver` | SPECIAL | Mehrseitiges Tool (Gruppen, Formeln, Werte), eigene Persistenz, Web-API mit JSON-Parameter. | `CustomBody` | X1 · web: run |

## App-Seiten (9)

| ID | Klasse | Grund | Lösung (Kurzform) | Rezept |
|---|---|---|---|---|
| `settings_general` | UNKNOWN | App-Einstellungen allgemein (Sprache, Theme, Schrift). | `CustomBody(reason: 'app page')` | X5 · web: run |
| `settings_coordinates` | UNKNOWN | App-Einstellungen Koordinaten (Teil der Einstellungen-Seite). | `CustomBody(reason: 'app page')` | X5 · web: run |
| `settings_tools` | UNKNOWN | App-Einstellungen Tools (Symboltabellen-Spalten, Vorschau u. a.). | `CustomBody(reason: 'app page')` | X5 · web: run |
| `settings_saverestore` | SPECIAL | Einstellungen sichern/wiederherstellen (Datei). | `CustomBody(reason: 'app page')` | X5 · web: run |
| `mainmenu_changelog` | UNKNOWN | Versionsverlauf (Menüpunkt, Liste aufklappbarer Einträge). | `CustomBody(reason: 'app page')` | X5 · web: run |
| `mainmenu_about` | SPECIAL | Info-Seite der App (Menüpunkt). | `CustomBody(reason: 'app page')` | X5 · web: run |
| `mainmenu_callforcontribution` | SPECIAL | Aufruf zur Mitarbeit (Menüpunkt). | `CustomBody(reason: 'app page')` | X5 · web: run |
| `licenses` | SPECIAL | Lizenzliste der App und Pakete (Menüpunkt, keine Tool-Seite). | `CustomBody(reason: 'app page')` | X5 · web: run |
| `clipboard_editor` | ROUTE | Eigene Seite ohne Standardschema und ohne Registry-Eintrag der Altapp (D13). | `CustomBody(reason: 'app page')` mit lokalem `ToolModel` ohne Felder | X5 · web: run |

## Sonstige (7)

| ID | Klasse | Grund | Lösung (Kurzform) | Rezept |
|---|---|---|---|---|
| `autokey` | UNKNOWN | Klassifikations-Artefakt: Wrapper `Vigenere(autoKey: true)`, kein eigenes UI. | `FormBody` | S1 · web: run |
| `bingo_calls` | UNKNOWN | Nachschlagetabelle ohne Eingabe (nur Ausgabetabelle). | `FormBody` ohne Eingabe (`input == null`) | X4 · web: run |
| `countries_flags` | UNKNOWN | Flaggenauswahl per Dropdown mit Bild (kein Output-Widget). | `FormBody` | X4 · web: run |
| `dna_aminoacids_table` | UNKNOWN | Nachschlagetabelle Aminosäuren. | `FormBody` ohne Eingabe | X4 · web: run |
| `recycling` | UNKNOWN | Nachschlagetabelle Recycling-Codes. | `FormBody` ohne Eingabe | X4 · web: run |
| `zamoniannumbers` | FULLSCREEN | Unterklasse von `SymbolTable` (symbolKey `zamonian`) mit Umrechnungs-Hooks (decodeZamonian/encodeZamonian), `alwaysIgnoreUnknown: true` | `SymbolTableDefinition(symbolKey: zamonian, afterDecode, beforeEncode, alwaysIgnoreUnknown: true)` mit `SymbolTableView` | X7 · web: run |
| `symboltablesexamples` | FULLSCREEN | Mehrfachauswahl aus 372 Symboltabellen mit Matrix | `CustomBody` | X8 · web: run |

## STANDARD mit Unterseiten oder Übergabe (13)

| ID | Klasse | Grund | Lösung (Kurzform) | Rezept |
|---|---|---|---|---|
| `randomizer_lists` | STANDARD | Unterseiten für Listen, Elemente, Mischen und Gruppen. | Wurzel `FormBody` | R1 · web: run |
| `uic_wagoncode` | STANDARD | Übergabe an vier Schwester-Tools. | `FormBody` | R1 · web: run |
| `mathematical_constants` | STANDARD | Detailseite je Konstante. | `FormBody` | R1 · web: run |
| `pantonecolorcodes` | STANDARD | Übergabe der Farbe an `colors`. | `FormBody` | R1 · web: run |
| `ralcolorcodes` | STANDARD | Übergabe der Farbe an `colors`. | `FormBody` | R1 · web: run |
| `xkcdcolorcodes` | STANDARD | Übergabe der Farbe an `colors`. | `FormBody` | R1 · web: run |
| `textanalysis_letterfrequencies` | STANDARD | Übergabe des Textes an `substitution`. | `FormBody` | R1 · web: run |
| `substitutionbreaker` | STANDARD | Übergabe von Text und Schlüssel an `substitution`. | `FormBody` | R1 · web: run |
| `coords_variablecoordinate` | STANDARD | Unterseiten für Formelgruppen und Formeln | `FormBody` | R1 · web: run |
| `iau_constellation` | STANDARD | Detailansicht als eigenes Tool `iau_constellation_single`. | `FormBody` | R1 · web: run |
| `periodictable_dataview` | STANDARD | Detailseite je Element. | `FormBody` | R1 · web: run |
| `elementsofgeocaching_dataview` | STANDARD | Detailseite je Element. | `FormBody` | R1 · web: run |
| `randomizer_color` | STANDARD | Übergabe der Farbe an `colors`. | `FormBody` | R1 · web: run |
