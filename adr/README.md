# ADR-Index und Kernentscheidungen

Status: Arbeitsdokument · Datum: 2026-12-01 · Betrifft: alle

Die 41 ADRs sind ausführlich; dieser Index verdichtet sie auf die **tragenden Entscheidungen** und
zeigt, welche ADRs nur Korrekturen oder Zwischenstände sind. IDs bleiben stabil; nichts wird
gelöscht, höchstens als „ersetzt“ markiert (AGENTS 12.1).

## 1. Der Kern (was das Projekt trägt)

| Thema | Entscheidung | ADRs |
|---|---|---|
| Neubau statt Umbau | Rebuild, Bestand als Referenz, Migration in Wellen | 0001 |
| Pakete/Schichten | `gcw_core` flutterfrei, `gcw_app`, `gcw_server`; Ports/Adapter | 0002 |
| Tool-Modell | ein Ordner, Definition/Modell/Logik/Texte; Generator statt Registry; strenge Schlüssel | 0003, 0021, 0028, 0036, 0038, 0039, 0040, 0041, 0042 |
| Körper | Form/Familie/Map/Painter/Table/File/Editor, `CustomBody` als Ausnahme | 0033, 0025 |
| Zustand | Records je Schlüssel, Tabs/Verlauf/Nutzung getrennt, Tabs persistiert | 0004, 0038 |
| Navigation | Pfad-URLs, Deeplinks, Tabs als `_tab`, Web-Rewrite | 0005 |
| UI | Rahmen + Renderer, Breakpoints, Tokens, sofortige Sprach-/Theme-/Schriftwechsel | 0006, 0032 |
| Fehler | `Result`/`AppException`, UI entscheidet, globaler Fang, Opt-in-Bericht | 0007 |
| i18n | `en.arb` im Tool-Ordner, Crowdin, Katalog generiert, Fallback Englisch | 0019, 0032 |
| Tests | vier Ebenen, Harnisch, Falltabellen, Architekturtests | 0009 |
| Server | derselbe Kern, REST/Jobs, problem+json, keine Auth im Auftrag | 0010, 0030, 0034 |
| Abhängigkeiten | Bordmittel zuerst, Wrapper für Plugins, Lock/Pins | 0011, 0027 |
| Spezialkomponenten | Daten im Kern, Renderer im `ui_kit`, Adapter in `platform/` | 0012–0018 |
| Varianten/Pipeline | Flavors, `appFlavor`, CI-Stages | 0022, 0023 |
| Erweiterungspunkte | Beiträge A–D im Tool-Ordner, Generator sammelt | 0036 |
| Secrets | öffentliche Tokens restringiert, private im Keystore | 0037 |

## 2. Korrektur- und Zwischenstände

| ADR | Verhältnis | Warum im Index |
|---|---|---|
| 0024 | teilweise ersetzt durch 0034 | Job-Stream hat den älteren Sink-Vertrag abgelöst |
| 0031 | ersetzt durch 0032 | „eine Sprache“ betraf die Logik, nicht die UI |
| 0039 | Phase 2 in 0039 selbst | Typ-Zusammenführung ersetzt die Fabrik, nicht die Regel |
| 0040 | ergänzt 0021 | generierte Dateien werden nicht mehr eingecheckt |
| 0038 | ergänzt 0004/0005 | Tabs-Vorschau + Persistenz konkretisiert |
| 0041 | ergänzt 0011/0036/0038/0039/0040 | Korrekturen aus Review R3: Tab-IDs, `members_data.dart`, strenge Eingaben, OpenAPI, `material_ui` |
| 0042 | ersetzt teilweise 0003/0028/0036/0037 | Korrekturen aus Review R4: Feldmodell `FieldSpec`/`FieldKind`, Tool-Arten `CalcTool`/`CodecTool`/`JobTool`, Einheiten/Konstanten/Alphabete |

## 3. Lesereihenfolge für Neueinsteiger

1. `ADR-0001` (Rebuild) → `ADR-0002` (Pakete) → `ADR-0003` (Tool).
2. `ADR-0039` (Tool-Vertrag) → `ADR-0038` (Tabs) → `ADR-0004` (Zustand).
3. `ADR-0005` (Navigation) → `ADR-0006` (UI) → `ADR-0032` (Sprache/Theme).
4. `ADR-0007` (Fehler) → `ADR-0009` (Tests) → `ADR-0010`/`0034` (Server/Jobs).
5. `ADR-0036` (Erweiterungen) → `ADR-0037` (Secrets) → `ADR-0040` (Generator) → `ADR-0041` (Korrekturen R3) → `ADR-0042` (Korrekturen R4).

## 4. Warum nicht alles zusammengeschmolzen?

Mehrere ADRs dokumentieren **verworfene Alternativen** und die Begründung. Sie zu löschen würde die
Entscheidungsgeschichte und die Review-Rückverfolgung zerstören. Die Verdichtung passiert hier im
Index; die Einzel-ADRs bleiben Nachschlagewerk. Wer eine Entscheidung ändert, legt einen neuen ADR an
und markiert den alten als „ersetzt durch“ – nie durch stilles Umschreiben.
