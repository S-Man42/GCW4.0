# ADR-0028: Metadaten und Runner getrennt

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Vorschlag   Klasse: C   Datum: 2026-12-01
Teilweise ersetzt durch ADR-0042: parse je Tool, Runner-Datei, ToolSummary.
Betrifft: T1, T2, T5, P2
Ersetzt teilweise: ADR-0020, ADR-0026

## Entscheidung

Ein Tool-Ordner enthält:
- `definition.dart`: **nur Metadaten** (ID, Kategorie, Texte, Keywords, Gruppen, `order`,
  `capabilities`, `server`, `subRoutes`, `describe()`, Lizenzen, Icon, Beta).
- `run.dart`: **Verhalten** (`run(M, RunContext)`, optional `ToolCodec`).
- `logic/`, `l10n/`, `assets/` wie gehabt.

`ToolDefinition` enthält **kein** `run`/`codec`. Ein Generator erzeugt
`tool_runners.g.dart` mit `id → run` (App: `deferred`, Server: direkt). App und Server rufen
`ToolEntry.run(model, ctx)` auf. Der Generator importiert **nur** `definition.dart`.

## Kontext

TOOL-002 verlangte `run()` in der Definition, TOOL-023/ADR-0026 verboten Logik-Importe in
`definition.dart`. Der Generator importierte dadurch potenziell 23 MB Daten (Review M5), und der
Ausführungsvertrag war widersprüchlich. Der Voll-Review fordert Metadaten ohne Daten.

## Optionen

| Option | Deckt IDs ab | Wartbarkeit | Abhängigkeiten | Migration | Web/Performance |
|---|---|---|---|---|---|
| 1. `run` in `definition.dart` | T2 nein | einfach, aber Datenimport | – | – | Generator langsam |
| 2. **Metadaten + `run.dart` + Runner** | T1, T2, P2 | klar getrennt | – | zwei Dateien | Generator schnell |
| 3. Lazy-Factory in der Definition | T2 teilweise | ein Ordner, aber Import | – | – | Datenrisiko |

## Begründung

Option 2 trennt, was unterschiedliche Zwecke hat: Der Generator braucht nur Metadaten, der Server
und die App brauchen die Ausführung. `run.dart` bleibt im selben Ordner, also bleibt T1 gewahrt.
Der generierte Runner ist die einzige Stelle, die ID und Verhalten verbindet.

## Konsequenzen und Risiken

- **ToolEntry** trägt `run`; `ToolDefinition` ist ein reines Metadatenobjekt.
- **`ToolCodec`** liegt in `run.dart`, nicht in der Definition; `run()` delegiert bei Modus-Tools.
- **App** lädt Runner `deferred`; **Server** bindet sie direkt (Binary).
- **Daten** gehören als Assets in den Ordner (TOOL-021); `run.dart` darf sie über `RunContext.assets`
  laden, nicht als Dart-Konstante importieren.
- **Generator** bleibt datenfrei; S-4b prüft die Laufzeit mit echten Definitionen.
- **Tests** prüfen Metadaten (Registry) und Verhalten (Runner) getrennt.

## Umkehrbarkeit / Überprüfen, wenn

Mittel: Die Trennung ist eine Datei- und API-Grenze; ein Zusammenlegen wäre möglich, würde aber das
Datenrisiko zurückbringen. Überprüfen, wenn ein Tool ohne `run.dart` auskommt (dann `EmptyRunner`).

## Annahmen

Q-11 ist entschieden (ADR-0033) (Paketform), diese Entscheidung gilt für beide Varianten. Review M5.

## Nachtrag 2026-12-01: Codec ohne Runner

**Entscheidung:** `ToolCodec` ist **keine** Runner-Eigenschaft. Ein Encode/Decode-Tool stellt in
`run.dart` direkt `encode`/`decode` bereit; die Definition führt nur `codecModeField`. Der Kern
(`ToolEntry.runValues`) wählt die Richtung. Ein `run()` gibt es bei Codec-Tools nicht.

**Grund:** Definitionen werden für Katalog und Suche **eager** geladen. Lägen die Funktionen dort,
wären sie im Startbundle – bei ~800 Tools ein messbarer Web-Nachteil (P4). Im `run.dart` bleiben sie
im nachladbaren Modul (TOOL-031).
