# 48 · Katalog: Fachwidgets

Fachwidgets liegen nicht im `ui_kit`, sondern in `lib/tools/_shared/`. Sie bauen auf dem `ui_kit` auf und dürfen von mehreren Tools genutzt werden, damit kein Tool ein eigenes Raster oder eine eigene Karte baut. Sie importieren aus dem `ui_kit` nur den Barrel und kein Tool-Modul; die Übergabe zwischen Tools läuft über Routen und `ToolLink`. Für sie gelten die Regeln der Seite 40 (48 dp, Theme, Texte aus `l10n`, kein Überlauf bei 360 dp und Schrift 3.0). Die Parameter je Tool stehen in `09-tools.md §12.1`. Die Koordinaten-Hüllen sind am Ende dieser Seite beschrieben.

## GcwPainterView

![GcwPainterView](img/widgets/gcwpainterview-1.png "Zeichnung im Seitenverhältnis von size, mit Zoomknöpfen und PNG-Export.")

**Zweck:** Zeichnung mit Zoom und optionalem Export, für alle Tools, die ein Bild aus einem `CustomPainter` erzeugen (35 Tools).

**Basis:** `GcwZoomPanel`, `CustomPaint`, `GcwExportPanel`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter zeichnet mit [`CustomPaint`](https://api.flutter.dev/flutter/widgets/CustomPaint-class.html) und einem `CustomPainter`; Seitenverhältnis, Zoom und Export baust du selbst. `GcwPainterView` übernimmt das (Basis `GcwZoomPanel`). Der Painter rechnet in den logischen Koordinaten von `size`; die Fläche ist so breit wie die Seite, das Verhältnis folgt `size`.

**Konfiguration:** `GcwPainterView({required painter, required size, scale, exportName, semanticLabel})`. Das Seitenverhältnis folgt `size`, es gibt keine feste Breite in Pixeln. `semanticLabel` ist Pflicht für Bilder. Mit `exportName` erscheint ein `GcwExportPanel` für PNG.

**Worauf achten:** Der `painter` rechnet in logischen Koordinaten von `size`, nicht in Bildschirmpixeln. Die Berechnung der Zeichendaten bleibt in `logic/`.

**Falsch und richtig:** Ohne `semanticLabel` ist die Zeichnung für Screenreader leer.

```dart
// WRONG: no description of the picture
GcwPainterView(painter: MorsePainter(m.text.value), size: const Size(400, 120));

// RIGHT: semanticLabel is required for pictures
GcwPainterView(painter: MorsePainter(m.text.value), size: const Size(400, 120), semanticLabel: l10n.morseDrawing);
```

```dart
// The painter works in the logical coordinate space of `size` (400 x 120), not in screen pixels.
// The drawing data is computed in logic/; the painter only draws it.
GcwPainterView(
  painter: MorsePainter(m.symbols),
  size: const Size(400, 120),
  scale: m.zoom,                         // optional ValueNotifier<double> for the zoom
  exportName: 'morse',                   // adds a GcwExportPanel for PNG
  semanticLabel: l10n.morseDrawing,
)
```

Siehe auch: [`GcwZoomPanel`](47-katalog-medien.md#gcwzoompanel) · [`GcwExportPanel`](42-katalog-ausgabe.md#gcwexportpanel) · [`GcwTouchCanvas`](47-katalog-medien.md#gcwtouchcanvas) · [`GcwPixelGrid`](48-katalog-fachwidgets.md#gcwpixelgrid) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §10 (UI-403), 09-tools.md §12.1 (TL-105)

## GcwPixelGrid

![GcwPixelGrid](img/widgets/gcwpixelgrid-1.png "Raster als Eingabe: Zellen antippen oder ziehen, hier 16 × 10.")

**Zweck:** Raster als Eingabe (Game of Life, Tupper-Formel, Logik-Raster u. a.).

**Basis:** `GcwTouchCanvas`, `GcwPainterView`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Ein Raster aus einem Widget je Zelle ist in Flutter bei 640 × 480 Zellen viel zu langsam. `GcwPixelGrid` zeichnet über [`GcwTouchCanvas`](47-katalog-medien.md#gcwtouchcanvas) und bei großen Rastern in ein Offscreen-Bitmap; es rechnet die Position in eine Zelle um. Die Konstruktorparameter stehen in `09-tools.md §12.1` (TL-106) und sind dort noch nicht als Signatur festgelegt.

**Konfiguration:** Eine Zelle wird per Tippen oder Ziehen gesetzt; Zustände und Größe sind einstellbar. Zustandsfarben sind Datenfarben und tragen `// GCW-DATA-COLOR`.

**Worauf achten:** Große Raster (640 × 480) nutzen ein Offscreen-Bitmap und rechnen die Position in eine Zelle um, statt ein Widget je Zelle zu bauen. Rahmen und Fokus verwenden Theme-Tokens, nie die Datenfarbe.

**Typischer Fehler:** Zustandsfarben sind Datenfarben, Rahmen und Fokus sind Theme. Wer die Rasterfarben direkt als `Color(0xFF…)` schreibt, braucht die Vorzeile `// GCW-DATA-COLOR`; für Rahmen und Fokus gilt sie nicht, dort kommen die Theme-Farben.

Siehe auch: [`GcwTouchCanvas`](47-katalog-medien.md#gcwtouchcanvas) · [`GcwPainterView`](48-katalog-fachwidgets.md#gcwpainterview) · [`GcwBoardEditor`](48-katalog-fachwidgets.md#gcwboardeditor) · [`GcwZoomPanel`](47-katalog-medien.md#gcwzoompanel) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §10 (UI-404), 09-tools.md §12.1 (TL-106)

## GcwBoardEditor

![GcwBoardEditor](img/widgets/gcwboardeditor-1.png "Sudoku-Brett mit 48-dp-Zellen, markierter Zelle und Ziffernblock im Sheet.")

**Zweck:** Spielbrett mit Eingabe je Zelle (Sudoku, Wordoku, Tridoku, Zahlenpyramide, Nonogramm).

**Basis:** `GcwTouchCanvas`, `showGcwSheet`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutters [`FocusableActionDetector`](https://api.flutter.dev/flutter/widgets/FocusableActionDetector-class.html) gibt einem Widget Fokus, Hover und Tastaturaktionen; `GcwBoardEditor` nutzt ihn für jede Zelle. Die Ziffern wählt der Nutzer in einem `showGcwSheet`. Die Konstruktorparameter stehen in `09-tools.md §12.1` (TL-107).

**Konfiguration:** Jede Zelle ist fokussierbar (`FocusableActionDetector`) mit Hover und Tastatur. Der Ziffernblock ist ein `showGcwSheet`. Auf kompakten Fenstern sind die Zellen mindestens 48 dp; passt das Brett nicht, scrollt oder zoomt es.

**Worauf achten:** Vorgegebene Ziffern sind fett, eigene normal. Die Auswahl zeigt einen Rahmen, nicht nur eine Farbe.

**Typischer Fehler:** Ein Brett mit Zellen unter 48 dp ist auf dem Handy nicht bedienbar. Passt das Brett mit 48-dp-Zellen nicht in die Breite, soll es scrollen oder zoomen (`GcwZoomPanel`), nicht die Zellen verkleinern.

Siehe auch: [`showGcwSheet`](44-katalog-dialoge.md#showgcwsheet) · [`GcwTouchCanvas`](47-katalog-medien.md#gcwtouchcanvas) · [`GcwPixelGrid`](48-katalog-fachwidgets.md#gcwpixelgrid) · [`GcwZoomPanel`](47-katalog-medien.md#gcwzoompanel) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §10 (UI-405), 09-tools.md §12.1 (TL-107)

## GcwKeyPad

![GcwKeyPad](img/widgets/gcwkeypad-1.png "Tastenblock mit Pfeilen, Leerzeichen und Rücktaste unter einem Textfeld.")

**Zweck:** Tastenblock aus Pfeilen, Leerzeichen und Rücktaste (Tool `wasd`).

**Basis:** `GcwButton`, `GcwIconButton`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter bietet kein Tastenfeld. `GcwKeyPad` ordnet [`GcwButton`s](45-katalog-aktionen.md#gcwbutton) und [`GcwIconButton`s](45-katalog-aktionen.md#gcwiconbutton) in einem `Wrap` an. Nicht durchgereicht werden feste Maße wie 40 × 55 dp; jede Taste ist mindestens 48 dp groß. Einfügen und Löschen am Cursor übernehmen die Helfer der Eingabe.

**Konfiguration:** Die Tasten stehen in einem `Wrap` und sind mindestens 48 dp groß; feste 40 × 55 dp gibt es nicht. Einfügen und Löschen am Cursor laufen über die Helfer der Eingabe.

**Typischer Fehler:** Tasten mit festen Maßen laufen bei großer Schrift über. Keine festen Breiten und Höhen für Tasten setzen; der `Wrap` lässt sie umbrechen.

Siehe auch: [`GcwButton`](45-katalog-aktionen.md#gcwbutton) · [`GcwIconButton`](45-katalog-aktionen.md#gcwiconbutton) · [`GcwTextInput`](41-katalog-eingabe.md#gcwtextinput) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §10 (UI-406), 09-tools.md §12.1 (TL-108)

## GcwElementGrid

![GcwElementGrid](img/widgets/gcwelementgrid-1.png "Ausschnitt des Periodensystems: 18 Spalten, waagerecht scrollbar, Zoomanzeige.")

**Zweck:** Große Kachelfläche mit Scrollen und Zoom (Periodensystem, Elemente im Geocaching).

**Basis:** `GcwCard`, `InteractiveViewer`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Eine große Kachelfläche scrollt in Flutter mit [`SingleChildScrollView`](https://api.flutter.dev/flutter/widgets/SingleChildScrollView-class.html) und zoomt mit `InteractiveViewer`. `GcwElementGrid` folgt den Regeln von [`GcwZoomPanel`](47-katalog-medien.md#gcwzoompanel) und zeigt im Web einen sichtbaren `Scrollbar`. Es verwendet kein `auto_size_text`: Die Kachel wächst mit dem Text.

**Konfiguration:** Waagerecht scrollbar, im Web mit sichtbarem `Scrollbar`; Zoom nach den Regeln von `GcwZoomPanel`. Texte schrumpfen nicht per `auto_size_text`, die Kachel wächst.

**Worauf achten:** Die Kategorie-Farben der Kacheln sind Datenfarben.

**Typischer Fehler:** Schrift nicht mit `auto_size_text` verkleinern. Die Kachel wächst mit der Schrift. Ein Text, der in die feste Kachel passen soll, wird sonst bei Schriftfaktor 3.0 unlesbar.

Siehe auch: [`GcwZoomPanel`](47-katalog-medien.md#gcwzoompanel) · [`GcwCard`](43-katalog-struktur.md#gcwcard) · [`GcwTile`](46-katalog-listen.md#gcwtile) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §10 (UI-407), 09-tools.md §12.1 (TL-109)

## FormulaText

![FormulaText](img/widgets/formulatext-1.png "Formel mit Zahl, Operator, Variable und unterstrichener Fehlerstelle; darunter die Fehlermeldung.")

**Zweck:** Farbige Formel mit Auswahl (Tool `formulasolver`).

**Basis:** `GcwText`, `SelectableText.rich`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutters [`SelectableText.rich`](https://api.flutter.dev/flutter/material/SelectableText/SelectableText.rich.html) zeigt Text aus mehreren farbigen Teilen und lässt ihn markieren. `FormulaText` färbt Zahl, Operator, Variable und Fehler aus den Rollen des Themes. Es gibt keine Farbparameter. Fehlerstellen sind zusätzlich unterstrichen, damit sie nicht nur an der Farbe erkennbar sind.

**Konfiguration:** Farben aus den Formelrollen des Themes: Zahl `colorScheme.tertiary`, Operator `colorScheme.secondary`, Variable `GcwTokens.formulaVariable`, Fehler `colorScheme.error`. Auswahl und Kopieren folgen den Regeln der Textfelder.

**Worauf achten:** Fehlerstellen werden zusätzlich unterstrichen, damit sie nicht nur an der Farbe erkennbar sind. Der Name hat keinen Präfix `Gcw`.

**Typischer Fehler:** Farben nicht fest setzen. Keine `Colors.red` für Fehlerstellen: Die Fehlerfarbe kommt aus `colorScheme.error`, die Variablenfarbe aus `GcwTokens.formulaVariable`.

Siehe auch: [`GcwText`](42-katalog-ausgabe.md#gcwtext) · [`GcwTextInput`](41-katalog-eingabe.md#gcwtextinput) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §10 (UI-408), 09-tools.md §12.1 (TL-110)

## GcwMapView

![GcwMapView](img/widgets/gcwmapview-1.png "Karte mit schwebenden Knöpfen, Maßstab, Quellenangabe und Punkt-Editor als Sheet.")

**Zweck:** Karte, bearbeitbar oder nur lesend (Tool `coords_openmap`; andere Tools übergeben ein `MapRequest`).

**Basis:** `flutter_map` hinter `platform/map/`, `GcwMenuButton`, `showGcwSheet`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Eine Karte ist in Flutter ein Paket (hier `flutter_map`); `GcwMapView` kapselt es hinter `platform/map/`, damit Tools keinen Kartenanbieter kennen. Menü und Panels verzweigen nach [`WindowClass`](12-tool-modell.md#windowclass), die Karte bleibt vollflächig. Andere Tools öffnen sie nicht direkt, sondern übergeben ein `MapRequest` über `ToolHost.extra` (siehe [`ToolHost`](12-tool-modell.md#toolhost)).

**Konfiguration:** Ein `Stack` aus Karte und schwebenden Knöpfen. Das Menü ist ein `GcwMenuButton`. Punkt- und Linien-Editor sind auf kompakten Fenstern ein Sheet, ab mittel ein Seitenpanel. `MapPoint`, `MapPolyline`, `MapLine`, `MapCircle` sind reine Dart-Modelle in `logic/`.

**Worauf achten:** Die Quellenangabe (OpenStreetMap) ist Pflicht und verlinkt. Die Karte ist die einzige Ausnahme mit eigenem Verhalten je `WindowClass`, bleibt aber vollflächig. Das Mapbox-Token ist offen (Entscheidung D5).

**Typischer Fehler:** Die Quellenangabe der Karte darf nicht fehlen. Die Quellenangabe (OpenStreetMap) ist Pflicht und verlinkt. Ein Zuschneiden der Karte, das sie verdeckt, ist nicht erlaubt.

Siehe auch: [`showGcwSheet`](44-katalog-dialoge.md#showgcwsheet) · [`GcwMenuButton`](44-katalog-dialoge.md#gcwmenubutton) · [`GcwCoordinateOutput`](42-katalog-ausgabe.md#gcwcoordinateoutput) · [`GcwCoordinateInput`](41-katalog-eingabe.md#gcwcoordinateinput) · [`ToolHost`](12-tool-modell.md#toolhost) · [`WindowClass`](12-tool-modell.md#windowclass) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §10 (UI-409), 09-tools.md §12.1 (TL-111, TL-113)

## Koordinaten-Hüllen

![GcwCoordinateInput](img/widgets/gcwcoordinateinput-1.png "Eingabe-Hülle: Format wählen, Teilfelder des Formats.")
![GcwCoordinateOutput](img/widgets/gcwcoordinateoutput-1.png "Ausgabe-Hülle: ein Block je Format mit Kopierknopf.")

`GcwCoordinateInput` und `GcwCoordinateOutput` sind Bausteine des `ui_kit` (Seiten 41 und 42), aber Hüllen um Fachwissen: Sie enthalten keine Formatliste. Die 30 Koordinatenformate mit Schlüssel, Titel und Teilfeldern liefert `logic/` über `coordinateFormats()`. Formate mit Untertypen (z. B. Gauß-Krüger) zeigen den Untertyp als zweite `GcwChoice`. Die stabilen Schlüssel der Teilfelder sind noch offen (W1).

Siehe auch: [`GcwCoordinateInput`](41-katalog-eingabe.md#gcwcoordinateinput) · [`GcwCoordinateOutput`](42-katalog-ausgabe.md#gcwcoordinateoutput) · [`GcwMapView`](48-katalog-fachwidgets.md#gcwmapview) · [`ToolField`](12-tool-modell.md#toolfield) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §3.14, §4.10, §10; 09-tools.md §12.2
