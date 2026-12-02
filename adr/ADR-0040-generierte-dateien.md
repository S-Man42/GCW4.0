# ADR-0040: Generierte Dateien werden nicht eingecheckt

Status: Vorschlag · Klasse: B · Datum: 2026-12-01
Betrifft: T1, T2, CI-006, TOOL-031

## Entscheidung

Die generierten Dateien (`*.g.dart`) werden **nicht** versioniert. Jeder Build und jede CI-Stage
erzeugt sie zuerst mit `dart run tool/gen.dart`; ein Commit mit generierten Dateien ist unzulässig.
**Ausnahme:** Der markierte Asset-Block in `packages/gcw_core/pubspec.yaml` ist eingecheckt, weil Flutter ihn beim
`pub get` braucht. `gen.dart --check` prüft in der CI genau ihn (TOOL-010). Eine feste `pubspec`-Zeile kann ihn nicht
ersetzen: Ein Verzeichniseintrag umfasst nur Dateien direkt darin, Unterordner brauchen eigene Einträge
(docs.flutter.dev „Adding assets and images“, geprüft 2026-12-02).

## Kontext

Eingecheckte Generat-Ausgaben sind ein Merge-Hotspot: Jeder Tool-PR ändert dieselben zentralen
Dateien. Der Review hatte das als T2-Verstoß markiert. Gleichzeitig braucht die IDE die Dateien
lokal, damit Importe auflösen.

## Optionen

| Option | T2 | Merge-Konflikt | Einstiegshürde |
|---|---|---|---|
| A: eingecheckt + Drift-Check (vorher) | teilweise | hoch | niedrig (Dateien da) |
| **B: nicht eingecheckt, im Build erzeugt** | ja | keiner | ein Befehl mehr |
| C: `build_runner`-Hook | ja | keiner | neue Abhängigkeit/Toolchain |

## Begründung

B beseitigt den Hotspot ohne neue Abhängigkeit. Der Generator ist deterministisch und läuft in
Sekunden; ein zusätzlicher Setup-Befehl ist für ein Hobbyprojekt vertretbar. C würde mehr „Magie“
und Pflege einführen (Q4).

## Konsequenzen

- `.gitignore` schließt `packages/gcw_core/lib/*.g.dart` aus.
- CI erzeugt die Dateien vor `analyze`/`test`; `--check` prüft danach den eingecheckten Asset-Block.
- Ein Tool mit neuem `assets/`-Ordner ändert den generierten Block in `pubspec.yaml` (bewusste Ausnahme von T1).
- `README`/`HOWTO` nennen `dart run tool/gen.dart` als ersten Schritt.
- Ein frischer Checkout ist ohne Generatorlauf **nicht** analysierbar; das ist gewollt und
  dokumentiert.
- Der Coverage-Test prüft weiterhin, dass alle Ordner im generierten Stand landen.

## Umkehrbarkeit / Überprüfen, wenn

Wenn Contributor ohne Dart-Setup nur lesen wollen, kann ein Release-Artefakt die generierten
Dateien mitliefern – ohne sie zu versionieren.

## Annahmen

- Der Generator bleibt schnell (< 5 s) und ohne Netz.
- CI und lokale Entwicklung nutzen dieselbe Dart-Version (Lock/Constraints).
