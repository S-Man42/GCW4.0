# 47 · Katalog: Medien

Die Medienbausteine liegen in `lib/ui_kit/media/`: eine zoombare Fläche und eine Hilfsklasse für Zeichnungen mit antippbaren Formen. Die Fachwidgets, die darauf aufbauen (`GcwPainterView`, `GcwPixelGrid`, `GcwBoardEditor`), stehen auf Seite 48.

## GcwZoomPanel

![GcwZoomPanel](img/widgets/gcwzoompanel-1.png "Gezoomter Ausschnitt mit Zoomanzeige und den Knöpfen Verkleinern, Vergrößern, Zurücksetzen.")

**Zweck:** Zoombare Fläche für Zeichnungen, Bilder und Symboltabellen.

**Flutter-Basis:** `InteractiveViewer` für Zoom und Verschieben, dazu 48-dp-Knöpfe als Overlay.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutters [`InteractiveViewer`](https://api.flutter.dev/flutter/widgets/InteractiveViewer-class.html) kann Zoomen, Verschieben und Begrenzen mit einem `TransformationController`, hat aber keine Bedienknöpfe. `GcwZoomPanel` ergänzt Knöpfe für Verkleinern, Vergrößern und Zurücksetzen. Den Zoom steuerst du über einen `ValueNotifier<double>` (`scale`), nicht über den Controller. Es gibt keinen Zoom-Schieber und keine eigenen Randfarben.

**Funktionsweise und Konfiguration:** `child`, `scale` (`ValueNotifier<double>?`, steuert den Zoom von außen), `minScale` (0,5), `maxScale` (8), `showControls` (Standard `true`). Zwei-Finger-Zoom, Mausrad und Ziehen bewegen den Inhalt; der Zoom bleibt zwischen `minScale` und `maxScale`. Die Knöpfe „Verkleinern“, „Vergrößern“ und „Zurücksetzen“ (`commonZoomOut`, `commonZoomIn`) sind je 48 dp groß. Ein Zoom-Schieber entfällt.

**Farben und Formen:** Rahmen `hairline`, Radius 12 dp; Knöpfe auf `surface` mit `hairline`-Rand; Zoomanzeige als Plakette in `accent-soft`.

**Worauf achten:**

- Der Inhalt braucht eine Semantik-Beschreibung vom Aufrufer.
- Leerer Inhalt: nichts anzeigen.
- Bei großer Schrift bleiben die Knöpfe 48 dp groß; sie haben Tooltips.
- Mausrad-Zoom und Ziehen gelten auch im Web.

**Falsch und richtig:** Ein Inhalt ohne Beschreibung ist für Screenreader leer.

```dart
// WRONG: bare image inside the panel
GcwZoomPanel(child: Image.memory(m.image.bytes));

// RIGHT: the content brings its own semantics label
GcwZoomPanel(child: Semantics(label: l10n.symbolTableImage, child: Image.memory(m.image.bytes)));
```

**Standardfall: Bild zoomen**

```dart
GcwZoomPanel(
  child: Semantics(label: l10n.symbolTableImage, child: Image.memory(m.image.bytes)),
)
```

**Sonderfall: Zoom von außen steuern**

```dart
// The zoom value is view state; share it with other widgets through the notifier.
final zoom = ValueNotifier<double>(1);

GcwZoomPanel(
  scale: zoom,                  // external control: set zoom.value to zoom in code
  minScale: 0.5,
  maxScale: 6,
  showControls: true,           // "-", "+" and reset as 48 dp buttons
  child: Semantics(label: l10n.chart, child: ChartView(data: m.data)),
)

// e.g. a button that jumps to 200 %
GcwButton(label: l10n.zoom200, onPressed: () => zoom.value = 2)
```

Siehe auch: [`GcwTouchCanvas`](47-katalog-medien.md#gcwtouchcanvas) · [`GcwImageView`](42-katalog-ausgabe.md#gcwimageview) · [`GcwPainterView`](48-katalog-fachwidgets.md#gcwpainterview) · [`GcwElementGrid`](48-katalog-fachwidgets.md#gcwelementgrid) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [5.6 Symboltabellen](50-bildschirme.md#56-symboltabellen), [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §9.1

## GcwTouchCanvas

![GcwTouchCanvas Segmentanzeige](img/widgets/gcwtouchcanvas-1.png "Antippbare Siebensegmentanzeige.")
![GcwTouchCanvas Raster](img/widgets/gcwtouchcanvas-2.png "Antippbares Raster (Pixelbild, Nonogramm).")

**Zweck:** Hilfsklasse für Zeichnungen mit antippbaren Formen. Sie ist kein Widget, zählt aber zu den 61 Bausteinen.

**Flutter-Basis:** `Canvas`, `CustomPainter` und ein umhüllender `GestureDetector`. Das Paket `touchable` entfällt.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter erkennt Berührungen am Widget, nicht an einzelnen Formen in einem [`CustomPainter`](https://api.flutter.dev/flutter/widgets/CustomPainter-class.html). Üblich ist dafür das Paket `touchable`; es entfällt. `GcwTouchCanvas` merkt sich beim Zeichnen Form und Rückruf, und ein umhüllender `GestureDetector` findet bei einem Tippen die oberste getroffene Form (`Path.contains`). Unterstützt ist nur `onTapDown`.

**Funktionsweise und Konfiguration:** `GcwTouchCanvas(context, canvas)` wird im `paint` eines `CustomPainter` erzeugt. `drawRect`, `drawPath` und `drawCircle` mit `onTapDown` zeichnen und merken Form und Rückruf. Der umhüllende `GestureDetector` prüft in umgekehrter Zeichenreihenfolge `Path.contains(position)` und ruft den Rückruf der obersten Form. Unterstützt ist nur `onTapDown`; Hover und Tastaturbedienung je Zelle liefert `GcwBoardEditor`.

**Farben und Formen:** Zeichenfarben sind Datenfarben und tragen die Vorzeile `// GCW-DATA-COLOR`, sonst kommen sie aus dem Theme. Pixelkonstanten stammen aus `GcwMetrics`.

**Worauf achten:**

- Überlappende Formen: die oberste gewinnt. Tippen außerhalb aller Formen ruft nichts auf.
- Große Raster (640 × 480 Zellen) sind per Test abgesichert; der Rückfall ist ein Offscreen-Bitmap mit Positionsrechnung.
- Die Zeichnung braucht eine Beschreibung vom Aufrufer (`GcwPainterView.semanticLabel`).

**Falsch und richtig:** Wer nur zeichnen will, braucht `GcwTouchCanvas` nicht.

```dart
// WRONG: touch canvas for a drawing without any tappable shape
touch.drawPath(path, paint);          // no onTapDown: pointless wrapper

// RIGHT: plain canvas for pure drawing; touch canvas only for tappable shapes
canvas.drawPath(path, paint);
touch.drawPath(path, paint, onTapDown: (_) => toggle(i));
```

```dart
class SegmentPainter extends CustomPainter {
  SegmentPainter(this.on, this.toggle);
  final Set<int> on;
  final void Function(int) toggle;
  @override
  void paint(Canvas canvas, Size size) {
    final touch = GcwTouchCanvas(context, canvas);
    for (var i = 0; i < kSegments.length; i++) {
      touch.drawPath(kSegments[i].shift(size), on.contains(i) ? onPaint : offPaint, onTapDown: (_) => toggle(i));
    }
  }
  @override
  bool shouldRepaint(SegmentPainter old) => old.on != on;
}
```

> **Achtung:** `context` muss dem Painter übergeben werden (Konstruktorparameter); das Beispiel kürzt das ab.

Siehe auch: [`GcwZoomPanel`](47-katalog-medien.md#gcwzoompanel) · [`GcwPixelGrid`](48-katalog-fachwidgets.md#gcwpixelgrid) · [`GcwBoardEditor`](48-katalog-fachwidgets.md#gcwboardeditor) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §9.2
