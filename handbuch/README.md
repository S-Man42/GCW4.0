# Begleithandbuch (Entwurf)

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Entwurf (Stand nach Review R5) · Datum: 2026-12-02 · Betrifft: alle

Das Handbuch erklärt die Spezifikation (`refactoring/arc/spec/`), das Zielbild und den Prototyp.
Es enthält **keine neuen Regeln**; bei Widerspruch gilt die Spezifikation, für Sichtbares die
UI-Spezifikation. HTML, Navigation, Diagramme und die Einbettung des UI-Handbuchs folgen
[ADR-0035](../adr/ADR-0035-handbuch-technik.md).

## Kapitel

| Teil | Kapitel | Datei | Inhalt |
|---|---|---|---|
| Einstieg | Einstieg | [`src/00-einstieg.md`](src/00-einstieg.md) | Rollen der Dokumente, Lesepfade, Prototyp starten |
| | Konzepte | [`src/01-konzepte.md`](src/01-konzepte.md) | alle Konzepte auf einen Blick mit Kapitelverweis |
| | Rundgang | [`src/02-rundgang.md`](src/02-rundgang.md) | jeder Bildschirm des Flutter-Prototyps mit dem Konzept dahinter |
| | Prototyp von innen | [`src/03-prototyp.md`](src/03-prototyp.md) | Dateien, Datenfluss eines Laufs, Composition Root, was belegt ist |
| UI/UX: was man sieht | UI-Konzepte | [`src/10-ui-ueberblick.md`](src/10-ui-ueberblick.md) | Rangfolge der Quellen, Fensterklassen, Anatomie der Tool-Seite, Tabs, Theme, Zielbild |
| | Design | [`src/11-ui-design.md`](src/11-ui-design.md) | Tokens, Farben, Typografie, Schriftstufen, Abstände |
| | Start und Listen | [`src/12-ui-start-listen.md`](src/12-ui-start-listen.md) | Willkommen, Startseite, Suche, Werkzeuglisten mit Buchstabentrennern, Favoriten |
| | Tool-Seite | [`src/13-ui-tool-seite.md`](src/13-ui-tool-seite.md) | Eingabe, `GcwChoice`, Ergebnis und Tabelle, Verlauf, Teilen |
| | Zwischenablage | [`src/14-zwischenablage.md`](src/14-zwischenablage.md) | App-Zwischenablage, eigenes Kontextmenü, Rechtsklick im Web |
| | Tabs, Menü, Einstellungen | [`src/15-ui-tabs-menue.md`](src/15-ui-tabs-menue.md) | Tabs, Kopie, Neustart, Menü, Einstellungen, Capabilities |
| UI-Technik: wie es gebaut ist | UI und Architektur | [`src/20-ui-und-architektur.md`](src/20-ui-und-architektur.md) | wer regelt was zwischen UI-Handbuch und Architektur |
| | UI-Technik | [`src/21-ui.md`](src/21-ui.md) | Renderer-`switch`, Fensterklassen im Code, Theme-Rollen, Schriftskala, `material_ui` |
| | Objektkatalog | [`src/22-objektkatalog.md`](src/22-objektkatalog.md) | Baustein → Feldart/Body, Ort im Neubau, Stand im Prototyp |
| | Spezialkomponenten | [`src/23-spezial.md`](src/23-spezial.md) | Karte, Tabelle, Painter, Formelrechner (Ausblick) |
| Architektur-Grundlagen | Architektur | [`src/30-architektur.md`](src/30-architektur.md) | Pakete, Schichten, Ports/Adapter, Composition Root, Architekturtests |
| | Tool-Modell | [`src/31-tool-modell.md`](src/31-tool-modell.md) | Definition, `Tool<M>`, `ToolEntry`, `acceptedKeys`, Codec, Body-Varianten |
| | Feldmodell | [`src/32-feldmodell.md`](src/32-feldmodell.md) | `FieldSpec`, Feldarten, zentrale Prüfung |
| | Generator | [`src/33-generator.md`](src/33-generator.md) | drei generierte Dateien, Lazy Loading, Setup |
| | Erweiterungspunkte | [`src/34-erweiterungen.md`](src/34-erweiterungen.md) | Entscheidungsbaum, Beitragsarten, Grenzen |
| Querschnittskonzepte | Zustand | [`src/40-zustand.md`](src/40-zustand.md) | Records, Tabs, STATE-033, Verlauf |
| | Navigation | [`src/41-navigation.md`](src/41-navigation.md) | Routen, Deeplinks, Web-Auslieferung |
| | Fehler | [`src/42-fehler.md`](src/42-fehler.md) | `Result`, Fehlercodes, globaler Fang, HTTP-Abbildung |
| | Jobs | [`src/43-jobs.md`](src/43-jobs.md) | Ereignisstrom, Abbruch, Server-Jobs |
| | i18n | [`src/44-i18n.md`](src/44-i18n.md) | ARB, Crowdin, Fallback, Sprachwechsel |
| HowTos | Neues Tool | [`src/50-neues-tool.md`](src/50-neues-tool.md) | Atbash Schritt für Schritt inkl. Tests und Checkliste |
| | Familien | [`src/51-familien.md`](src/51-familien.md) | `members_data.dart`, neue Zahlenfolge |
| | Symboltabellen | [`src/52-symboltabellen.md`](src/52-symboltabellen.md) | Asset-Port, Zielbild Ordner/ZIP |
| | Format und Decoder | [`src/53-coord-multitool.md`](src/53-coord-multitool.md) | neues Koordinatenformat, neuer Multitool-Decoder |
| | Einheiten, Konstanten, Alphabete | [`src/54-daten-erweiterungen.md`](src/54-daten-erweiterungen.md) | Beiträge zu Erweiterungspunkten |
| Qualität, Auslieferung, Betrieb | Tests | [`src/60-tests.md`](src/60-tests.md) | Ebenen, Konsistenz- und Regressionstests, Falltabellen |
| | Server | [`src/61-server.md`](src/61-server.md) | Endpunkte, flacher JSON-Body, OpenAPI |
| | Varianten | [`src/62-varianten.md`](src/62-varianten.md) | Flavors, Web-Präfix |
| | Pipeline | [`src/63-build-pipeline.md`](src/63-build-pipeline.md) | Stages, Setup, frischer Checkout |
| | Abhängigkeiten | [`src/64-abhaengigkeiten.md`](src/64-abhaengigkeiten.md) | Policy, Prototyp-Pakete, `material_ui`-Befund |
| Bewertung und Weiterarbeit | Architekturanalyse | [`src/70-architektur-qualitaet.md`](src/70-architektur-qualitaet.md) | Clean Architecture und SOLID am Prototyp, Abweichungen, Änderungsimpact |
| | Migration | [`src/71-migration.md`](src/71-migration.md) | Grundsatz, Klassifikation, DoD |
| | AI-Agents | [`src/72-ai.md`](src/72-ai.md) | Regeln, Lehren aus den Reviews |
| Referenz | Glossar, Dart/Flutter | [`src/90-glossar.md`](src/90-glossar.md), [`src/91-dart-flutter-referenz.md`](src/91-dart-flutter-referenz.md) | Begriffe, Sprachmittel |

Navigation und Reihenfolge stehen in `nav.json`.

## Bilder

| Art | Quelle | Kurzschrift in den Quellen |
|---|---|---|
| Flutter-Prototyp (32 Motive, hell/dunkel) | `assets/img/proto/*.png` | `!shot[proto](name "Text")`, `!shots[…](a "…"; b "…")`, `!wide[…](…)` |
| UI-Zielbild (aus dem UI-Handbuch) | `html/ui/img/screens/*.png` | `!shot[ui](name "Text")` |
| UI-Bausteine (aus dem UI-Handbuch) | `html/ui/img/widgets/*.png` | `!shot[widget](name "Text")` |
| Architekturdiagramme | Mermaid im Kapitel → `html/diagrams/*.svg` | ```` ```mermaid ```` mit `%% caption:` |

Die Prototyp-Bilder sind echte Aufnahmen der Web-Variante (Chrome headless über das DevTools-Protokoll,
412 × 860 bzw. 1280 × 800 CSS-Pixel, Faktor 2, `prefers-color-scheme` hell/dunkel). Alle Bilder
sind anklickbar und folgen dem Theme-Schalter.

## HTML bauen und prüfen

```bash
cd refactoring/arc
python handbuch/tool/build.py          # baut handbuch/html, rendert geänderte Diagramme
python handbuch/tool/check.py          # Code-Fences, Platzhalter, Hashes, Links, Struktur
```

- Ausgabe: `handbuch/html/index.html` (offline, relative Links).
- Mermaid: lokal über `npx @mermaid-js/mermaid-cli`; die SVGs liegen mit Hash in `html/diagrams/`.
- Codeblöcke: Pygments erzeugt das Syntax-Highlighting; Blöcke über 14 Zeilen sind eingeklappt.
- `check.py` prüft seit Review R3 auch eine gerade Zahl von Code-Fences je Quelle und das Fehlen
  interner Platzhalter (`@@BLOCK`) im HTML ([CHK-041](../spec/12-checklisten.md)).

## Regeln für dieses Handbuch

- Regel-IDs als Text mit relativem Link auf die Spezifikation; keine Regel neu formulieren.
- How-To-Stil: Warum → Konzept → Beispiel → Diagramm → Schritt für Schritt → häufige Fehler.
- Code stammt aus dem Prototyp oder ist ausdrücklich als Zielbild markiert; Kommentare erklären
  Dart- und Flutter-Begriffe.
- Zahlen (Tests, Dateien, Größen) stammen aus einem echten Lauf, nicht aus dem Plan.
- Jeder Fachbegriff, der nicht selbsterklärend ist, steht im Glossar ([CHK-038](../spec/12-checklisten.md)).
