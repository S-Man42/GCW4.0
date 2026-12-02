# ADR-0015: CustomPainter-Basis

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Vorschlag   Klasse: B   Datum: 2026-12-01
Betrifft: U7

## Entscheidung

`GcwPainter` ist eine Basis für **deklarative Szenen** (Segmente, Pixel, Raster, Pfade, Trefferzonen)
und trennt Modell von `CustomPainter`. Die Szene (`PainterScene`) ist reines Dart im Kern und
testbar; `GcwPainter` im `ui_kit` zeichnet sie und liefert Treffer über das Modell. Segmentanzeigen
(7/14/16) und Symboltabellen nutzen Daten, nicht eine Klasse je Variante.

## Kontext

Die Segmentanzeige hat einen `SegmentDisplayPainter` mit Asset-Bildern, je Segmentanzahl eigene
Widgets; andere Tools bauen eigene Painter. U7 verlangt eine Painter-Basis, damit die Segmentanzeige
nicht „Vorbild für alles" bleibt.

## Optionen

| Option | Deckt IDs ab | Wartbarkeit | Abhängigkeiten | Migration | Web/Performance |
|---|---|---|---|---|---|
| 1. Painter je Tool (Status quo) | U7 nein | dupliziert | keine | keine | unverändert |
| 2. **`GcwPainter` + Szenenmodell** | U7 | ein Muster, testbar | keine | Painter migrieren | gleich |
| 3. Canvas-Bibliothek (z. B. `touchable`) | U7 teilweise | externe Abhängigkeit | Lib | hoch | unklar |

## Begründung

Ein Szenenmodell erlaubt Tests ohne Pixelvergleich (Trefferzonen, Segmentzustände) und hält
Zeichenlogik aus den Tools. `touchable` bleibt als Adapter für Berührung, nicht als Architektur.

## Konsequenzen und Risiken

- **Sonderfälle** (Piet, Nonogramm, Karte) bleiben eigene Painter; sie erben die Basis, nicht das
  Layout.
- **Assets** (Segmentbilder, Symbole) werden über den Asset-Service geladen, nicht im Painter.
- **Performance**: Szenen werden bei Änderung neu aufgebaut; bei großen Rastern Caching einplanen.
- **Barrierefreiheit**: Trefferzonen und Semantik kommen aus dem Modell.

## Umkehrbarkeit / Überprüfen, wenn

Hoch: Painter sind UI-lokal. Überprüfen, wenn ein Tool Pixel-genaue Interaktion braucht, die das
Szenenmodell nicht abbildet.

## Annahmen

Keine neuen.
