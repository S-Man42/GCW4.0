# ADR-0021: Kern-Infrastruktur (Generator, Assets, Observable, deferred Views)

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Vorschlag   Klasse: C   Datum: 2026-12-01
Teilweise ersetzt durch ADR-0040/0042: Ausgabe nach `lib/*.g.dart`, Definitionsname wird gelesen, keine Generator-Modi.
Betrifft: T1, T2, T6, P2, P4, U1
Ersetzt teilweise: ADR-0002, ADR-0003, ADR-0005

## Entscheidung

**1. Generator-Mechanik.** Jede `definition.dart` exportiert genau eine Top-Level-Konstante
`toolDefinition`. `tool/gen.dart` ist der **einzige** Einstieg (Modi: `entries`, `families`, `groups`,
`symbols`, `assets`, `text`, `search`, `openapi`, `unsupported`, `--check`). Er scannt die Ordner,
schreibt eine Bootstrap-Datei mit den Importen nach `.dart_tool/gen/`, führt sie aus und erzeugt die
Zieldateien. Kein dynamischer Import, keine Mirrors, kein `package:analyzer` als Pflicht.

**2. Assets.** Der Kern kennt nur `AssetSource`:

```dart
abstract interface class AssetSource {
  Future<Uint8List> load(String path);
  Future<String> loadString(String path);
}
```

Die App implementiert `RootBundleAssetSource`, der Server `FileAssetSource(root)` mit
`GCW_ASSET_ROOT`. Der Kern importiert weder `rootBundle` noch `dart:io`.

**3. Reaktivität.** Der Kern hat `GcwObservable`/`GcwChangeNotifier` (eigene, minimale API). Die App
adaptiert sie an `Listenable`/`ValueListenable`; `ToolModel` und `ToolField` hängen nicht von Flutter ab.

**4. Nachladen von CustomBody-Views.** `packages/gcw_app/lib/tools/generated/custom_views.g.dart`
enthält je Sonder-Tool einen `deferred as`-Import und eine Factory. Der Router lädt das Modul beim
Öffnen; der Kern bleibt frei von View-Code.

**5. Absicherung.** `tool/gen.dart --check` ist Teil von `flutter test`/`dart test`; zusätzlich SOLL ein
Pre-Commit-Hook und eine CI (Codeberg) den Lauf erzwingen. Ohne CI bleibt T2 „teilweise".

## Kontext

Der bisherige Entwurf sagte „der Generator importiert die Definitionen", konnte aber neu gefundene
Dateien nicht dynamisch importieren (Review M2). Asset-Laden, Reaktivität und das Nachladen der
Sonder-Views waren nicht spezifiziert (M5–M7).

## Optionen

| Option | Deckt IDs ab | Wartbarkeit | Abhängigkeiten | Migration | Web/Performance |
|---|---|---|---|---|---|
| 1. Analyzer parst Definitionen | T2 | mächtig, aber komplex | `analyzer` | – | – |
| 2. **Bootstrap + Ausführung** | T2 | nachvollziehbar, ein Skript | keine | – | – |
| 3. Pfade + JSON-Manifest je Tool | T2 teilweise | zweite Quelle | – | hoch | – |

## Begründung

Option 2 nutzt den Dart-Compiler als Parser und bleibt ohne Zusatzpaket. Die Bootstrap-Datei ist
generiert und wird nicht eingecheckt. Ein Analyzer (Option 1) wäre nur nötig, wenn Definitionen
nicht ausführbar sein dürfen; das sind sie. Option 3 würde eine zweite Metadatenquelle schaffen (T1/T2).

## Konsequenzen und Risiken

- **Laufzeit:** Der Generator kompiliert alle Definitionen inkl. großer Daten; Ziel < 30 s, sonst
  Aufteilung nach Kategorie (Spike S-4).
- **Determinismus:** Sortierung nach ID, keine Zeitstempel; `--check` vergleicht Bytes.
- **Assets:** Der Server braucht einen Asset-Wurzelpfad; fehlt er, sind assetbasierte Tools `omitted` (404).
- **Observable:** Eine kleine eigene API statt `ChangeNotifier`; die App darf sie adaptieren, der
  Kern nicht.
- **CustomBody:** Die App-Generatdatei ist erlaubt; ARC-010/NAV-015 werden entsprechend präzisiert.

## Umkehrbarkeit / Überprüfen, wenn

Mittel: Der Generator ist ein Werkzeug; die Konvention `toolDefinition` bleibt. Überprüfen, wenn die
Laufzeit > 30 s liegt oder wenn `--check` bei identischem Input abweicht.

## Spikergebnisse

- S-2: Kern-Assets erscheinen in `flutter test`, `flutter build bundle` und `flutter build web`.
- S-4: 1.200 Ordner in 3,1 s, `--check` deterministisch; Bootstrap ohne Analyzer/Mirrors.
Beide bestanden am 2026-12-01.

## Annahmen

A-03 (Assets im Tool-Ordner), Q-06. Review M2/M5/M6/M7.

## Nachtrag 2026-12-01

Generierte Dateien werden **nicht** eingecheckt; der Generator läuft vor Analyse und Tests
(ADR-0040). Ausnahme ist der Asset-Block der `pubspec.yaml`: Er ist eingecheckt, `--check` prüft ihn in der CI (TOOL-010).