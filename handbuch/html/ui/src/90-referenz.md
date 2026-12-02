# Kurzreferenz

## 1. Prototyp

Führend für Design, Farben, Formen und Verhalten: **https://s-man42.de/gcwizard/ui/prototyp/gcw-paper-prototype.html**

## 2. Kapitel der Spezifikation

| Nr. | Datei | Kürzel | Inhalt |
|---|---|---|---|
| 01 | `01-architektur.md` | ARC | Plattform, Pakete, Ordner, Schichten, Importregeln, Startsequenz, Befehle |
| 02 | `02-theme-schrift-sprache.md` | THM | Farben, Tokens, Formen, Typografie, Schriften, Internationalisierung |
| 03 | `03-framework.md` | FW | Felder, Modell, Definition, Eintrag, Registry, Host, Loader, Link, Router, Fähigkeiten |
| 04 | `04-ui-kit.md`, `04a-ui-kit-abloese.md` | UI | 61 Bausteine, Fachwidgets, Ablöse der Altklassen |
| 05 | `05-app-rahmen.md` | APP | Navigation, Seitenleiste, Willkommen, Startseite, Listen, Tool-Seite, Tabs, Menüs |
| 06 | `06-zustand.md` | ST | Speicher, Repositories, Verlauf, Tabs, Zwischenablage, Migration, Sichern/Laden |
| 07 | `07-fehler.md` | ERR | Fehlertypen, Result, Anzeige, ErrorBoundary, ErrorCenter, Jobs |
| 08 | `08-web-und-plattform.md` | WEB | Teilen-Link, App Links, Web-Build, Lazy-Loading, Adapter |
| 09 | `09-tools.md`, `09a-ausnahmen.md`, `09b-familien-und-gruppen.md` | TL | Bestand, Gruppen, Familien, Symboltabellen, Generatoren, Ausnahme-Tools |
| 10 | `10-tests.md`, `10a-test-rezepte.md` | TST | Harnisch, Schema, Konzepttests, Rezepte, Testkatalog |
| – | `ai/ENTSCHEIDUNGEN.md` | D, A | verbindliche Entscheidungen |
| – | `ai/OFFEN.md` | S, W | Spike-Annahmen mit Rückfall, offene Arbeiten |

Kennungen: Anforderung `<Kürzel>-<n>` (z. B. `FW-112`), Test `T-<Kürzel>-<n>`, Entscheidung `D<n>`/`A<n>`, Spike `S<n>`.

## 3. Bestand

| Größe | Wert | Quelle |
|---|---|---|
| Registry-Einträge der Altapp | 1182 | `tools/id_map.csv` |
| neue Symboltabellen | 2 (`symboltables_birkenbihl`, `symboltables_ita1_1929`) | `tools/id_map.csv`, Klasse `NEW` |
| Altroute | 1 (`clipboard_editor`) | `tools/id_map.csv`, Klasse `ROUTE` |
| Katalog-Tools (`ToolRegistry.tools`) | 1057 | `09-tools.md` |
| Auswahlgruppen | 118 (110 Gruppen + 8 Kategorien) | `09b-familien-und-gruppen.md` |
| Familien | 25 mit 375 Mitgliedern | `09b-familien-und-gruppen.md` |
| Symboltabellen | 374 (+ `zamoniannumbers` als Symboltabellen-Art) | `09-tools.md` |
| Ausnahme-Zeilen | 94 | `09a-ausnahmen.md` |
| Bausteine im `ui_kit` | 61 (55 Widgets, 5 Funktionen, 1 Hilfsklasse) | `04-ui-kit.md` |

## 4. Ordner der neuen App

| Ordner | Inhalt |
|---|---|
| `lib/app/` | Bootstrap, App, Router, Rahmen, Seiten, Dienste |
| `lib/core/` | reines Framework: Tool-Vertrag, Fehler, Jobs, Speicher, Theme, Lokalisierung, Zwischenablage-Dienst |
| `lib/ui_kit/` | Bausteine `Gcw…`, Ablage `lib/ui_kit/<kategorie>/gcw_<name>.dart`, Barrel `ui_kit.dart` |
| `lib/platform/` | Adapter für Datei, Zwischenablage, Audio, Standort, Teilen, URL, Karte, Info; einzige Stelle für Plattformabfragen |
| `lib/tools/<kategorie>/<tool>/` | `logic/` (reines Dart), Modell, `definition.dart`, View |
| `lib/tools/generated/` | erzeugte Einträge, Gruppen, Familien, Symboltabellen (`*.g.dart`) |
| `tool/` | Generatoren (Dart) |
| `test/` | Tests nach `10-tests.md` |

## 5. Befehle

| Zweck | Befehl |
|---|---|
| Formatieren | `dart format lib test -l 120` |
| Analyse | `flutter analyze` |
| Tests (VM) | `flutter test` |
| Tests (Browser) | `flutter test --platform chrome` |
| Web-Build | `flutter build web --wasm` |
| Abdeckung des Bestands | `python ui\doc\spec\tools\coverage_check.py` |
| Prüfung der Spezifikation | `python ui\doc\spec\tools\spec_check.py` |
| Handbuch bauen | `python ui\doc\spec\tools\build_handbook.py` |
| Bilder neu erzeugen | `python ui\doc\spec\tools\render_images.py` (alle Bilder hell und dunkel) |

## 6. Wichtige Regeln auf einen Blick

| Regel | Kurz |
|---|---|
| Eine UI | eine View je Tool; der Rahmen entscheidet nach Fensterbreite, nie nach Plattform |
| Bausteine | Tool-Views nutzen nur `ui_kit` und `core`; Label über dem Feld; Tippziel 48 dp |
| Darstellung | `style: auto`; Abweichung nur mit `// GCW-STYLE: <Grund>` |
| Farben | nur aus Theme und Tokens; feste Werte nur für Daten mit `// GCW-DATA-COLOR` |
| Plattform | `kIsWeb`, `dart:io`, `dart:html` nur in `lib/platform/` |
| Logik | `logic/` ohne Flutter; erwartete Fehler als `Result`/`AppException`, keine leeren `catch` |
| Texte | nur über ARB; neue Schlüssel nur in `app_en.arb` |
| Tabs | nur auf Wunsch; Tippen öffnet ein leeres Tool ohne Tab |
| Links | `https://gcwizard.net/tool/<id>?<feld>=<wert>`; öffnet Web oder App |
| Tests | jedes Tool und jeder Baustein; Überlauf bei 360 dp × Faktor 3.0 |

## 7. Index der Begriffe

Alle Begriffe des Handbuchs an einer Stelle, mit Link zur Erklärung. Namen im Code stehen unverändert, die Beschreibung ist eine Zeile. Die Begriffe stehen auch als automatische Links im Text: Ein `Bezeichner` in Code-Schreibweise verweist beim ersten Auftreten je Abschnitt auf seine Erklärung.

### 7.1 Framework-Begriffe (Seite 12)

Die Klassen und Typen, aus denen ein Tool besteht. Ausführlich erklärt in [Das Tool-Modell](12-tool-modell.md).

| Begriff | Kurz erklärt | Erklärung |
|---|---|---|
| `ToolField` | ein Eingabewert mit Gedächtnis (`ValueNotifier`), gespeichert, teilbar, testbar | [12-tool-modell.md](12-tool-modell.md#toolfield) |
| `FieldKind` | die neun Feldarten (`text`, `integer`, `decimal`, `flag`, `choice`, `pick`, `dateTime`, `stringList`, `keyValues`) | [12-tool-modell.md](12-tool-modell.md#fieldkind) |
| `FieldMeta` | Metadaten eines Feldes: Art, Grenzen, `shareable`, `sensitive` | [12-tool-modell.md](12-tool-modell.md#fieldmeta) |
| `ChoiceField` | Auswahl aus einem Enum, gespeichert wird der Name | [12-tool-modell.md](12-tool-modell.md#choicefield) |
| `PickField` | Auswahl aus einer Schlüsselliste mit `legacyNames` | [12-tool-modell.md](12-tool-modell.md#pickfield) |
| `ToolModel` | Felder und abgeleitete Ergebnisse eines Tools | [12-tool-modell.md](12-tool-modell.md#toolmodel) |
| `ToolAssetSlot` | Binärdaten (Bild, Datei) nur im Arbeitsspeicher | [12-tool-modell.md](12-tool-modell.md#toolassetslot) |
| `ToolDefinition` | die vollständige Beschreibung eines Tools: ID, Kategorie, Texte, Modell, Körper | [12-tool-modell.md](12-tool-modell.md#tooldefinition) |
| `ToolTexts` | Titel, Beschreibung, Beispiel, Suchbegriffe | [12-tool-modell.md](12-tool-modell.md#tooltexts) |
| `ToolPlacement` | wo ein Tool erreichbar ist: `catalog`, `appMenu`, `linkOnly` | [12-tool-modell.md](12-tool-modell.md#toolplacement) |
| `ToolEntry` | der leichte Teil eines Tools, der sofort geladen wird; lädt das Modul nach | [12-tool-modell.md](12-tool-modell.md#toolentry) |
| `FormBody` | Körper des Standardformulars mit den Slots `input`, `options`, `output` | [12-tool-modell.md](12-tool-modell.md#formbody) |
| `CustomBody` | Körper für Ausnahmen: das Tool besitzt die ganze Fläche, `reason` ist Pflicht | [12-tool-modell.md](12-tool-modell.md#custombody) |
| `ToolPage` | Layout aus dem `FormBody`: eine Spalte oder zwei, angeheftete Ergebniszeile | [12-tool-modell.md](12-tool-modell.md#toolpage) |
| `WindowClass` | Fensterklasse `compact`, `medium`, `expanded` nach Breite | [12-tool-modell.md](12-tool-modell.md#windowclass) |
| `ToolRegistry` | das unveränderliche Verzeichnis aller Tools | [12-tool-modell.md](12-tool-modell.md#toolregistry) |
| `ToolLoader` | zeigt sofort den Rahmen und lädt das Tool-Modul | [12-tool-modell.md](12-tool-modell.md#toolloader) |
| `ToolHost` | Wirt des Modells: Start, Wiederherstellen, Speichern, Verlauf, Fehlergrenze | [12-tool-modell.md](12-tool-modell.md#toolhost) |
| `ToolLink` | erzeugt und liest Adressen `/tool/<id>?<feld>=<wert>` | [12-tool-modell.md](12-tool-modell.md#toollink) |
| `ToolFamily` | viele Tools mit einer View und einem Modell, Mitglieder sind Daten | [12-tool-modell.md](12-tool-modell.md#toolfamily) |
| `SelectionGroup` | eine Liste von Tools (alte Auswahlseite), reine Daten | [12-tool-modell.md](12-tool-modell.md#selectiongroup) |
| `SymbolTableDefinition` | eine Geheimschrift als Daten, alle teilen eine View | [12-tool-modell.md](12-tool-modell.md#symboltabledefinition) |
| `Capability` | was die Plattform kann (`camera`, `fileSystem`, `share` …), `requires` und `optional` | [12-tool-modell.md](12-tool-modell.md#capability) |

### 7.2 Bausteine des `ui_kit` (Seiten 41 bis 48)

Alle 61 Bausteine, geordnet nach Katalogseite. Der Link führt zum Eintrag mit Bild, Parametern und Regeln. Gemeinsame Regeln aller Bausteine stehen auf [Objektkatalog](40-objektkatalog.md).

**Seite 41: Eingabe** ([41-katalog-eingabe.md](41-katalog-eingabe.md))

| Baustein | Zweck | Eintrag |
|---|---|---|
| `GcwTextInput` | Ein- oder mehrzeiliges Textfeld mit Einfügen, Löschen und Tastaturvorgabe je Eingabeart. | [41-katalog-eingabe.md](41-katalog-eingabe.md#gcwtextinput) |
| `GcwCodeEditor` | Code-Eingabe mit Zeilennummern und Farbhervorhebung für LUA und BASIC. | [41-katalog-eingabe.md](41-katalog-eingabe.md#gcwcodeeditor) |
| `GcwListEditor` | Bearbeitbare Liste mit Zeile „Hinzufügen“ für Texte oder Schlüssel/Wert-Paare. | [41-katalog-eingabe.md](41-katalog-eingabe.md#gcwlisteditor) |
| `GcwNumberInput` | Eine Zahl, ganz oder dezimal, als Stepper, Zahlenfeld oder Schieber. | [41-katalog-eingabe.md](41-katalog-eingabe.md#gcwnumberinput) |
| `GcwPager` | Blättern in Seiten 1 bis n (Spiele, Bildfolgen). | [41-katalog-eingabe.md](41-katalog-eingabe.md#gcwpager) |
| `GcwChoice` | Auswahl aus 2 bis n Optionen; die Konfiguration bestimmt die Darstellung. | [41-katalog-eingabe.md](41-katalog-eingabe.md#gcwchoice) |
| `GcwAlphabetChoice` | Auswahl eines Alphabets (Standard, Sprache oder eigenes Alphabet). | [41-katalog-eingabe.md](41-katalog-eingabe.md#gcwalphabetchoice) |
| `GcwSwitch` | An/Aus-Zeile für einen `bool`. | [41-katalog-eingabe.md](41-katalog-eingabe.md#gcwswitch) |
| `GcwChoiceCard` | Große Auswahlkarte für eine Einzelwahl mit Erklärtext (Willkommensseite „Neu hier“ / „Erfahren“). | [41-katalog-eingabe.md](41-katalog-eingabe.md#gcwchoicecard) |
| `GcwDateTimeInput` | Datum, Uhrzeit und Dauer in einem Widget. | [41-katalog-eingabe.md](41-katalog-eingabe.md#gcwdatetimeinput) |
| `GcwColorInput` | Farbe wählen oder eingeben. | [41-katalog-eingabe.md](41-katalog-eingabe.md#gcwcolorinput) |
| `GcwFileInput` | Datei laden aus Datei, URL, Galerie oder Kamera. | [41-katalog-eingabe.md](41-katalog-eingabe.md#gcwfileinput) |
| `GcwUnitInput` | Zahl mit Einheit (Länge, Fläche …), optional mit Präfix. | [41-katalog-eingabe.md](41-katalog-eingabe.md#gcwunitinput) |
| `GcwCoordinateInput` | Koordinateneingabe in einem wählbaren Format. | [41-katalog-eingabe.md](41-katalog-eingabe.md#gcwcoordinateinput) |

**Seite 42: Ausgabe** ([42-katalog-ausgabe.md](42-katalog-ausgabe.md))

| Baustein | Zweck | Eintrag |
|---|---|---|
| `GcwResult` | Der eine Ergebnisblock jedes Tools: Karte mit Titel, Inhalt, Kopierknopf und Aktionsmenü. | [42-katalog-ausgabe.md](42-katalog-ausgabe.md#gcwresult) |
| `GcwTable` | Tabellen und Wertelisten mit Kopfzeile, Sortierung, Filter, Zähler und Kopierspalten. | [42-katalog-ausgabe.md](42-katalog-ausgabe.md#gcwtable) |
| `GcwText` | Text in festen Rollen statt eigener Stile. | [42-katalog-ausgabe.md](42-katalog-ausgabe.md#gcwtext) |
| `GcwNotice` | Hinweis-, Warn-, Fehler-, Erfolgs- und Tippbox. | [42-katalog-ausgabe.md](42-katalog-ausgabe.md#gcwnotice) |
| `GcwImageView` | Ein oder mehrere Bilder mit Werkzeugleiste. | [42-katalog-ausgabe.md](42-katalog-ausgabe.md#gcwimageview) |
| `GcwFileList` | Dateiliste als Ausgabe, z. | [42-katalog-ausgabe.md](42-katalog-ausgabe.md#gcwfilelist) |
| `GcwAudioPlayer` | Audio abspielen. | [42-katalog-ausgabe.md](42-katalog-ausgabe.md#gcwaudioplayer) |
| `GcwExportPanel` | Text als Text oder QR-Code speichern, kopieren, teilen. | [42-katalog-ausgabe.md](42-katalog-ausgabe.md#gcwexportpanel) |
| `GcwTask` | View-gebundene, rechenintensive Aufgabe mit Fortschritt und Abbruch, z. | [42-katalog-ausgabe.md](42-katalog-ausgabe.md#gcwtask) |
| `GcwCoordinateOutput` | Koordinate in den eingestellten Formaten ausgeben (Hülle; die Formate stehen in `09-tools.md §12.2`). | [42-katalog-ausgabe.md](42-katalog-ausgabe.md#gcwcoordinateoutput) |
| `GcwErrorView` | Zeigt eine `AppException` verständlich mit passenden Aktionen. | [42-katalog-ausgabe.md](42-katalog-ausgabe.md#gcwerrorview) |
| `GcwResultArea` | Der Standard-Ausgabeblock jeder synchronen Berechnung. | [42-katalog-ausgabe.md](42-katalog-ausgabe.md#gcwresultarea) |
| `GcwJobArea` | Ausgabeblock für Läufe mit Zustand im Modell (`ToolJobController`), etwa lange Suchen. | [42-katalog-ausgabe.md](42-katalog-ausgabe.md#gcwjobarea) |

**Seite 43: Struktur** ([43-katalog-struktur.md](43-katalog-struktur.md))

| Baustein | Zweck | Eintrag |
|---|---|---|
| `GcwSection` | Abschnittsüberschrift mit Linie, optional mit Aktion rechts; auch als reine Trennlinie. | [43-katalog-struktur.md](43-katalog-struktur.md#gcwsection) |
| `GcwSettings` | Einklappbare Optionsgruppe mit Kurzfassung für den Slot `options` eines Tools. | [43-katalog-struktur.md](43-katalog-struktur.md#gcwsettings) |
| `GcwCard` | Karte als Inhaltsfläche und Auswahlfläche. | [43-katalog-struktur.md](43-katalog-struktur.md#gcwcard) |
| `GcwStack` | Senkrechte Abstandsfolge von Kindern. | [43-katalog-struktur.md](43-katalog-struktur.md#gcwstack) |
| `GcwFieldRow` | Gleich breite Nebeneinanderstellung mit Umbruch. | [43-katalog-struktur.md](43-katalog-struktur.md#gcwfieldrow) |

**Seite 44: Dialoge, Sheets, Meldungen** ([44-katalog-dialoge.md](44-katalog-dialoge.md))

| Baustein | Zweck | Eintrag |
|---|---|---|
| `showGcwSheet` | Eine API für Sheets und Dialoge: kompakt unten, breit als Dialog. | [44-katalog-dialoge.md](44-katalog-dialoge.md#showgcwsheet) |
| `showGcwConfirm` | Ja/Nein-Rückfrage, auch für Löschen. | [44-katalog-dialoge.md](44-katalog-dialoge.md#showgcwconfirm) |
| `showGcwMessage` | Kurze Rückmeldung (Kopiert, Fehler) als Snackbar. | [44-katalog-dialoge.md](44-katalog-dialoge.md#showgcwmessage) |
| `showGcwSnack` | Kurzform von `showGcwMessage(kind: info)`. | [44-katalog-dialoge.md](44-katalog-dialoge.md#showgcwsnack) |
| `showGcwErrorSnack` | Zeigt eine `AppException` als Snackbar, für Nebenaktionen (Kopieren, Teilen, Export). | [44-katalog-dialoge.md](44-katalog-dialoge.md#showgcwerrorsnack) |
| `GcwMenuButton` | Knopf, der ein Menü öffnet. | [44-katalog-dialoge.md](44-katalog-dialoge.md#gcwmenubutton) |
| `GcwClipboardSheet` | Sheet „Zwischenablage“ mit den App-Einträgen zum Einfügen. | [44-katalog-dialoge.md](44-katalog-dialoge.md#gcwclipboardsheet) |
| `GcwToolMenu` | Inhalt des „Mehr“-Menüs im Tool: Favorit, Tabs, Eingaben zurücksetzen, Hilfe, Lizenzen, tool-eigene Einträge. | [44-katalog-dialoge.md](44-katalog-dialoge.md#gcwtoolmenu) |
| `GcwToolInfoSheet` | Info zu einem Werkzeug. | [44-katalog-dialoge.md](44-katalog-dialoge.md#gcwtoolinfosheet) |
| `GcwShareSheet` | Teilen eines Tool-Zustands als Link, QR-Code oder Text. | [44-katalog-dialoge.md](44-katalog-dialoge.md#gcwsharesheet) |
| `GcwHistorySheet` | Verlauf eines Tools zum Zurückholen früherer Eingaben; auf dem Handy ein Sheet, im Web ein Seitenpanel. | [44-katalog-dialoge.md](44-katalog-dialoge.md#gcwhistorysheet) |

**Seite 45: Aktionen** ([45-katalog-aktionen.md](45-katalog-aktionen.md))

| Baustein | Zweck | Eintrag |
|---|---|---|
| `GcwButton` | Der eine Knopf der App (Pille). | [45-katalog-aktionen.md](45-katalog-aktionen.md#gcwbutton) |
| `GcwIconButton` | Symbolknopf mit Pflicht-`tooltip`. | [45-katalog-aktionen.md](45-katalog-aktionen.md#gcwiconbutton) |
| `GcwPasteButton` | Einfügen-Knopf in Textfeldern: System-Einfügen oder App-Zwischenablage. | [45-katalog-aktionen.md](45-katalog-aktionen.md#gcwpastebutton) |
| `GcwActionBar` | Aktionsleiste im Tool mit Teilen, Verlauf, Tabs (n) und Mehr. | [45-katalog-aktionen.md](45-katalog-aktionen.md#gcwactionbar) |

**Seite 46: Listen und Navigation** ([46-katalog-listen.md](46-katalog-listen.md))

| Baustein | Zweck | Eintrag |
|---|---|---|
| `GcwListItem` | Listenzeile für ein Tool oder einen Eintrag mit Titel, Untertitel, Beispiel, Stern und Fortsetzen-Pille. | [46-katalog-listen.md](46-katalog-listen.md#gcwlistitem) |
| `GcwGroupedList` | Liste in Gruppen mit angehefteten Kopfzeilen und Buchstabenleiste. | [46-katalog-listen.md](46-katalog-listen.md#gcwgroupedlist) |
| `GcwReorderableList` | Sortierbare Liste. | [46-katalog-listen.md](46-katalog-listen.md#gcwreorderablelist) |
| `GcwSearchField` | Suchfeld mit Löschen-Knopf. | [46-katalog-listen.md](46-katalog-listen.md#gcwsearchfield) |
| `GcwChipBar` | Chipleiste für einen Ansichtsfilter. | [46-katalog-listen.md](46-katalog-listen.md#gcwchipbar) |
| `GcwSessionCard` | Tab-Karte mit Titel, Vorschau der Eingabe und des Ergebnisses. | [46-katalog-listen.md](46-katalog-listen.md#gcwsessioncard) |
| `GcwLicenseList` | Quellen und Lizenzen eines Tools („Namensnennung“). | [46-katalog-listen.md](46-katalog-listen.md#gcwlicenselist) |
| `GcwToolList` | Die eine Werkzeugliste. | [46-katalog-listen.md](46-katalog-listen.md#gcwtoollist) |
| `GcwTile` | Kachel für Kategorien, Absichten und die Kachelansicht der Startseite. | [46-katalog-listen.md](46-katalog-listen.md#gcwtile) |
| `GcwTileGrid` | Raster für `GcwTile` und `GcwIntentRow`. | [46-katalog-listen.md](46-katalog-listen.md#gcwtilegrid) |
| `GcwIntentRow` | Absichtszeile mit Symbolfläche, Titel, Untertitel und Chevron. | [46-katalog-listen.md](46-katalog-listen.md#gcwintentrow) |
| `GcwCardRail` | Waagerechte Reihe kleiner Karten, z. | [46-katalog-listen.md](46-katalog-listen.md#gcwcardrail) |

**Seite 47: Medien** ([47-katalog-medien.md](47-katalog-medien.md))

| Baustein | Zweck | Eintrag |
|---|---|---|
| `GcwZoomPanel` | Zoombare Fläche für Zeichnungen, Bilder und Symboltabellen. | [47-katalog-medien.md](47-katalog-medien.md#gcwzoompanel) |
| `GcwTouchCanvas` | Hilfsklasse für Zeichnungen mit antippbaren Formen. | [47-katalog-medien.md](47-katalog-medien.md#gcwtouchcanvas) |

**Seite 48: Fachwidgets** ([48-katalog-fachwidgets.md](48-katalog-fachwidgets.md))

| Baustein | Zweck | Eintrag |
|---|---|---|
| `GcwPainterView` | Zeichnung mit Zoom und optionalem Export, für alle Tools, die ein Bild aus einem `CustomPainter` erzeugen (35 Tools). | [48-katalog-fachwidgets.md](48-katalog-fachwidgets.md#gcwpainterview) |
| `GcwPixelGrid` | Raster als Eingabe (Game of Life, Tupper-Formel, Logik-Raster u. | [48-katalog-fachwidgets.md](48-katalog-fachwidgets.md#gcwpixelgrid) |
| `GcwBoardEditor` | Spielbrett mit Eingabe je Zelle (Sudoku, Wordoku, Tridoku, Zahlenpyramide, Nonogramm). | [48-katalog-fachwidgets.md](48-katalog-fachwidgets.md#gcwboardeditor) |
| `GcwKeyPad` | Tastenblock aus Pfeilen, Leerzeichen und Rücktaste (Tool `wasd`). | [48-katalog-fachwidgets.md](48-katalog-fachwidgets.md#gcwkeypad) |
| `GcwElementGrid` | Große Kachelfläche mit Scrollen und Zoom (Periodensystem, Elemente im Geocaching). | [48-katalog-fachwidgets.md](48-katalog-fachwidgets.md#gcwelementgrid) |
| `FormulaText` | Farbige Formel mit Auswahl (Tool `formulasolver`). | [48-katalog-fachwidgets.md](48-katalog-fachwidgets.md#formulatext) |
| `GcwMapView` | Karte, bearbeitbar oder nur lesend (Tool `coords_openmap`; andere Tools übergeben ein `MapRequest`). | [48-katalog-fachwidgets.md](48-katalog-fachwidgets.md#gcwmapview) |
| Koordinaten-Hüllen (`GcwCoordinateInput`, `GcwCoordinateOutput`) | Hüllen um Fachwissen; die Formate liefert `logic/`. | [48-katalog-fachwidgets.md](48-katalog-fachwidgets.md#koordinaten-hullen) |

Altnamen (`GCWTextField`, `GCWDefaultOutput` …) und ihre Nachfolger stehen auf [Ablöse der Altklassen](49-katalog-abloese.md).

### 7.3 Konzepte (Seiten 10 und 11)

| Konzept | Seite | Abschnitt |
|---|---|---|
| Eine UI für App und Web | 10 | [1. Eine UI für App und Web](10-konzepte.md#1-eine-ui-fur-app-und-web) |
| Aufbau eines Tools | 10 | [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) |
| Lebenszyklus und Speichern | 10 | [3. Lebenszyklus und Speichern](10-konzepte.md#3-lebenszyklus-und-speichern) |
| Tabs nur auf Wunsch | 10 | [4. Tabs nur auf Wunsch](10-konzepte.md#4-tabs-nur-auf-wunsch) |
| App-Zwischenablage | 10 | [5. App-Zwischenablage](10-konzepte.md#5-app-zwischenablage) |
| Teilen-Link und Deeplinks | 10 | [6. Teilen-Link und Deeplinks](10-konzepte.md#6-teilen-link-und-deeplinks) |
| Lazy-Loading | 10 | [7. Lazy-Loading](10-konzepte.md#7-lazy-loading) |
| Fehlerbehandlung | 11 | [8. Fehlerbehandlung](11-konzepte-rahmen.md#8-fehlerbehandlung) |
| Profile "Neu hier" und "Erfahren" und die Startseite | 11 | [9. Profile "Neu hier" und "Erfahren" und die Startseite](11-konzepte-rahmen.md#9-profile-neu-hier-und-erfahren-und-die-startseite) |
| Werkzeuglisten, Suche, Favoriten | 11 | [10. Werkzeuglisten, Suche, Favoriten](11-konzepte-rahmen.md#10-werkzeuglisten-suche-favoriten) |
| Sprachen und Texte | 11 | [11. Sprachen und Texte](11-konzepte-rahmen.md#11-sprachen-und-texte) |
| Registry, Familien, Gruppen, Symboltabellen | 11 | [12. Registry, Familien, Gruppen, Symboltabellen](11-konzepte-rahmen.md#12-registry-familien-gruppen-symboltabellen) |
| Speicherschicht, Repositories und Scopes | 11 | [13. Speicherschicht, Repositories und Scopes](11-konzepte-rahmen.md#13-speicherschicht-repositories-und-scopes) |

Weitere Begriffe ohne eigene Überschrift und die Stelle, die sie erklärt:

| Begriff | Erklärung |
|---|---|
| `Result`, `Ok`, `Err`, `AppException`, `ErrorBoundary`, `ErrorCenter`, `ToolJobController` | [Fehlerbehandlung](11-konzepte-rahmen.md#8-fehlerbehandlung) |
| `TabsController`, `TabEntry`, "Tab", "Fortsetzen" | [Tabs nur auf Wunsch](10-konzepte.md#4-tabs-nur-auf-wunsch) |
| `ClipboardService`, App-Zwischenablage | [App-Zwischenablage](10-konzepte.md#5-app-zwischenablage) |
| Teilen-Link, Deep Link, `_tab`, `_resume` | [Teilen-Link und Deeplinks](10-konzepte.md#6-teilen-link-und-deeplinks) |
| `deferred as`, Lazy-Loading | [Lazy-Loading](10-konzepte.md#7-lazy-loading) |
| `SettingsRepository`, `HistoryRepository`, `ToolStateRepository`, `KeyValueStore` | [Speicherschicht, Repositories und Scopes](11-konzepte-rahmen.md#13-speicherschicht-repositories-und-scopes) |
| Profil "Neu hier" und "Erfahren" | [Profile und Startseite](11-konzepte-rahmen.md#9-profile-neu-hier-und-erfahren-und-die-startseite) |
| `context.l10n`, ARB, `app_en.arb` | [Sprachen und Texte](11-konzepte-rahmen.md#11-sprachen-und-texte) |
| `style: auto`, Tokens, Farben | [Design](20-design.md) |
| `ChangeNotifier`, `ValueNotifier`, `go_router`, `testWidgets` | [Flutter-Grundlagen](30-flutter-grundlagen.md) |

### 7.4 Bildschirme (Seite 50)

| Bildschirm | Abschnitt |
|---|---|
| Navigation | [1. Navigation](50-bildschirme.md#1-navigation) |
| Handy: untere Leiste | [1.1 Handy: untere Leiste](50-bildschirme.md#11-handy-untere-leiste) |
| Web: Seitenleiste | [1.2 Web: Seitenleiste](50-bildschirme.md#12-web-seitenleiste) |
| Willkommen | [2. Willkommen](50-bildschirme.md#2-willkommen) |
| Startseite | [3. Startseite](50-bildschirme.md#3-startseite) |
| Profil "Neu hier" | [3.1 Profil "Neu hier"](50-bildschirme.md#31-profil-neu-hier) |
| Profil "Erfahren" | [3.2 Profil "Erfahren"](50-bildschirme.md#32-profil-erfahren) |
| Startseite anpassen | [3.3 Startseite anpassen](50-bildschirme.md#33-startseite-anpassen) |
| Suche | [4. Suche](50-bildschirme.md#4-suche) |
| Leere Suche | [4.1 Leere Suche](50-bildschirme.md#41-leere-suche) |
| Treffer | [4.2 Treffer](50-bildschirme.md#42-treffer) |
| Werkzeuglisten | [5. Werkzeuglisten](50-bildschirme.md#5-werkzeuglisten) |
| Tools-Wurzel | [5.1 Tools-Wurzel](50-bildschirme.md#51-tools-wurzel) |
| Alle Tools, Handy: die Serie | [5.2 Alle Tools, Handy: die Serie](50-bildschirme.md#52-alle-tools-handy-die-serie) |
| Optionen-Sheet (langes Drücken) | [5.3 Optionen-Sheet (langes Drücken)](50-bildschirme.md#53-optionen-sheet-langes-drucken) |
| Alle Tools im Web | [5.4 Alle Tools im Web](50-bildschirme.md#54-alle-tools-im-web) |
| Favoriten | [5.5 Favoriten](50-bildschirme.md#55-favoriten) |
| Symboltabellen | [5.6 Symboltabellen](50-bildschirme.md#56-symboltabellen) |
| Tool-Seite | [6. Tool-Seite](50-bildschirme.md#6-tool-seite) |
| Handy | [6.1 Handy](50-bildschirme.md#61-handy) |
| Tipp-Karte im Profil "Neu hier" | [6.2 Tipp-Karte im Profil "Neu hier"](50-bildschirme.md#62-tipp-karte-im-profil-neu-hier) |
| Web | [6.3 Web](50-bildschirme.md#63-web) |
| Sheets | [7. Sheets](50-bildschirme.md#7-sheets) |
| Info | [7.1 Info](50-bildschirme.md#71-info) |
| Teilen | [7.2 Teilen](50-bildschirme.md#72-teilen) |
| Verlauf | [7.3 Verlauf](50-bildschirme.md#73-verlauf) |
| Mehr | [7.4 Mehr](50-bildschirme.md#74-mehr) |
| Tabs | [8. Tabs](50-bildschirme.md#8-tabs) |
| Tabs-Seite | [8.1 Tabs-Seite](50-bildschirme.md#81-tabs-seite) |
| Leere Tabs-Seite | [8.2 Leere Tabs-Seite](50-bildschirme.md#82-leere-tabs-seite) |
| Menü und Einstellungen | [9. Menü und Einstellungen](50-bildschirme.md#9-menu-und-einstellungen) |
| Hauptmenü | [9.1 Hauptmenü](50-bildschirme.md#91-hauptmenu) |
| Einstellungen | [9.2 Einstellungen](50-bildschirme.md#92-einstellungen) |
| Zwischenablage | [10. Zwischenablage](50-bildschirme.md#10-zwischenablage) |
| Sheet | [10.1 Sheet](50-bildschirme.md#101-sheet) |
| Zwischenablage-Editor | [10.2 Zwischenablage-Editor](50-bildschirme.md#102-zwischenablage-editor) |

Bausteine, Abläufe und Code-Skizzen je Bildschirm stehen jeweils im Unterabschnitt "…: Bausteine, Abläufe, Code" am Ende des Bildschirms (1.3, 2.1, 3.4, 4.3, 5.7, 6.4, 7.5, 8.3, 9.3, 10.3).

### 7.5 Anleitungen

| Aufgabe | Seite |
|---|---|
| Ein Tool bauen, Schritt für Schritt | [Tools bauen, Abschnitt 2](60-tools-bauen.md#2-schritt-fur-schritt) |
| Familie, Symboltabelle, Ausnahme-Tool | [Abschnitt 6](60-tools-bauen.md#6-familien), [7](60-tools-bauen.md#7-symboltabellen), [8](60-tools-bauen.md#8-ausnahme-tools) |
| Ein Alt-Tool migrieren | [Abschnitt 9](60-tools-bauen.md#9-migration-eines-alt-tools-vorher-und-nachher) |
| Alle 94 Ausnahme-Tools | [Ausnahme-Tools: vollständige Liste](61-ausnahmen-liste.md) |
| Einen Test schreiben | [Testen](70-testen.md) |
| Eine Aufgabe an eine AI geben | [Mit AI arbeiten](80-mit-ai-arbeiten.md) |
