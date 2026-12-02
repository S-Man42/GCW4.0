# Übergabe an die nächste AI-Sitzung

Status: Stand 2026-12-01 · Gilt für `<projektpfad>/refactoring/arc/`

Diese Datei ist der Einstieg für eine andere AI. Sie ersetzt **nicht** `AGENTS.md`; die Regeln dort
gelten vollständig. Hier steht nur, was du wissen musst, um ohne Rückfragen weiterzuarbeiten.

## 1. Auftrag in einem Absatz

Entwurf einer neuen Architektur für GC Wizard 4.0 unter `refactoring/arc/`: ADRs, Spezifikation,
Zielbild, Handbuch (HTML) und ein lauffähiges Mini-Projekt. Der Bestand ist Referenz, kein Vorbild.
Schreiben ist **nur** unter `refactoring/arc/` erlaubt; `lib/`, `test/`, `refactoring/ui/`, `.git/`
und `AGENTS.md` bleiben unangetastet. Nicht committen.

## 2. Stand

| Runde | Ergebnis |
|---|---|
| 0 | [`bestand.md`](bestand.md), [`anforderungen.md`](anforderungen.md), [`ui-abgleich.md`](ui-abgleich.md), [`offene-fragen.md`](offene-fragen.md) |
| 1–2 | 41 ADRs (`adr/ADR-0001…0041`), [`stand-der-technik.md`](stand-der-technik.md) |
| 3 | [`zielbild.md`](zielbild.md) (Architektur-Freeze, Szenarien) |
| 4 | `spec/` – 464 Teil-A-Regeln + 74 UIX-Regeln |
| 6 | `prototype/` – 8 Tools, Server, Tests, Pipeline-Beispiel |
| 5 | `handbuch/` – 26 Kapitel, HTML-Ausgabe, Review abgenommen (Auflagen erfüllt) |
| 7 | **nicht begonnen** (Migration, nur auf Wunsch) |

**Verifikation (zuletzt grün):**

```
Kern 37 Tests · Server 18 · App 41 · flutter analyze sauber (ohne Unterdrückung, material_ui)
Generator: 8 Tools, 1 Format, 48 Texte in 2 Sprachen, 1 Symboltabelle (--check grün)
HTML: 156 Seiten · 36 SVG-Diagramme · Hashes/Links/Struktur ok
```

## 3. Wichtige Entscheidungen (nicht neu aufrollen)

- **Pakete:** `gcw_core` (flutterfrei), `gcw_app`, `gcw_server`; Ports/Adapter, Composition Root.
- **Tool:** ein Ordner mit `definition.dart`, `model.dart`, `run.dart` (`createEntry()`), optional
  `codec.dart`, `settings.dart`, `l10n/en.arb`, `assets/`. Keine zentrale Registry.
- **Generator:** sammelt Tools (`run.dart`), Formatbeiträge (`contrib/coordinate_formats.dart`),
  Texte (`l10n/en.arb` + `l10n/app_<locale>.arb`) und Symboltabellen (`symbol_tables/*/data.dart`).
- **Codec (T5):** `codec: true` in der Definition, `CodecTool` (ADR-0042); Funktionen **in `run.dart`** (nachladbar);
  der Kern (`ToolEntry.runValues`) wählt; kein Runner, Modell ohne Modus.
- **Texte:** nur `en.arb` handgepflegt; Übersetzungen ausschließlich aus `app_<locale>.arb`
  (Crowdin), Katalog generiert, je Locale eine Datei (Zielbild).
- **Tests:** fallgetrieben, ein Test je Fall, neue/geänderte Tabellen typisiert (Records),
  Widgets mit `ValueVariant`; Bestand darf `Map`-Tabellen behalten (Q5/TEST-026–030).
- **Erweiterungen:** Beitragsarten A–D (Format, Folge, Decoder, eigenes Tool), ADR-0036.
- **Familien:** Tool-ID bleibt die Familie, `memberId` im Datensatz, Alias `<familie>_<member>`.
- **Jobs:** `Stream<JobEvent>`, Abbruch per `subscription.cancel()`, Server 202/GET/DELETE.
- **Secrets:** öffentliche Tokens in Build-Konfiguration, private im OS-Keystore (`SecretStore`).

## 4. Dateien, die du zuerst liest

1. `AGENTS.md` (Regeln, Budget, Abschluss-Check).
2. `refactoring/arc/README.md` (Stand, nächster Schritt).
3. `refactoring/arc/spec/README.md` (Landkarte: Thema → Datei → IDs).
4. `refactoring/arc/handbuch/README.md` (Kapitel, Konzeptabdeckung, Build).
5. Nur die Kapitel/ADRs, die dein Auftrag berührt.

## 5. Handbuch bauen

```bash
cd refactoring/arc
python handbuch/tool/build.py      # baut handbuch/html (Diagramme werden gecacht/gerendert)
python handbuch/tool/check.py      # Hashes, relative Links, Struktur
```

- Werkzeugkette **vom Maintainer bestätigt**: Python 3 (nur Standardbibliothek); Pygments für
  Syntaxhervorhebung (`pip install pygments`, optional – ohne bleibt der Code lesbar); Node/`npx` mit
  `@mermaid-js/mermaid-cli` **nur lokal** zum Neurendern, nicht in der CI.
- Einstieg: `handbuch/html/index.html`; Navigation: `handbuch/nav.json`.
- Screenshots: Hell/Dunkel-Paare aus `refactoring/ui/doc/handbuch/img/screens/`, eingebettet
  unter `handbuch/html/ui/`.
- Diagramme: `handbuch/html/diagrams/*.svg` mit `<!-- mermaid-sha256: … -->`. Alle 36 wurden am
  2026-12-01 mit der bestätigten Werkzeugkette vollständig neu gerendert (H1).
- Build-Artefakt ist `handbuch/html/`; Quellen sind `handbuch/src/*.md`.
- Das UI-Handbuch ist eine **unveränderte Kopie** (Rang 1); nur der Prototyp-Link wird auf die
  lokale Kopie umgeschrieben.

## 6. Prototyp

```bash
cd refactoring/arc/prototype
dart test packages/gcw_core
dart test packages/gcw_server
flutter test packages/gcw_app
flutter analyze
cd packages/gcw_core && dart run tool/gen.dart --check
```

Bewusste Vereinfachungen (dokumentiert, nicht „reparieren“ ohne Auftrag):

- Rahmen-Texte liegen als Dart-Map in `gcw_app/lib/src/l10n.dart` (Abweichung von L10N-022).
- Texte: `englishTexts` immer geladen, andere Sprachen deferred über `loadTexts` (L10N-026 erfüllt, ADR-0042).
- Verlauf ist auf 50 Einträge begrenzt (Spec: 1.000); Tabs werden als Records gespeichert (Vorschau ohne Tab ist umgesetzt).
- Kein `go_router`; Deeplinks werden über URL + `toolEntries` aufgelöst.
- Drei generierte Dateien: `format_registry.g.dart`, `tool_entries.g.dart` (eager, Server/Tests),
  `tool_summaries.g.dart` (deferred je Tool).

## 7. Offen

1. **H2 – Browser-Sicht:** Diagramme hell/dunkel, `foreignObject`-Beschriftungen in Chrome/Firefox/
   Safari, Theme-Umschaltung mit Screenshots, mobile Sidebar. Nur ein Mensch kann das beurteilen.
2. **Maintainer-Feedback** abwarten. Ohne Rückmeldung nichts ändern.
3. **iOS-Schemes/Associated Domains**: braucht macOS + Xcode, unter Windows nicht pr?fbar.
4. Optional Runde 7: Migrationsplan (`migration/`), Klassifikation, Pilotliste, DoD.
5. Reviewer-Session **nicht** weiter anfragen (Wunsch des Maintainers); das letzte Urteil steht in
   `review/opus-5.5-handbuch-2026-12-01.md` (§9 Nachprüfung: abgenommen, Auflagen erfüllt).

## 8. Arbeitsweise (Kurzfassung)

- Erst messen/suchen, dann lesen, dann schreiben; bestehende Dateien ergänzen statt neu schreiben.
- Jede Aussage belegen (Datei/Zeile/Befehl); Unsicheres als **unverifiziert** markieren.
- Keine neuen Abhängigkeiten ohne Q4-Checkliste (Maintainer, Pflege, Lizenz, Last, Ersetzbarkeit).
- IDs stabil lassen; Regeln nicht löschen, sondern `ENTFALLEN (siehe …)`.
- Länge nach Erklärbedarf, keine künstlichen Zeilenlimits.
- Am Ende: Tests, Generator-Check, `git status` (nur `refactoring/arc/`), keine temporären Ordner,
  keine laufenden Prozesse.

## 9. Externer Review (2026-12-01)

`review/review-extern.md` ist ausgewertet in `review/bewertung-review-extern.md`. Abgearbeitet:
Generator trennt Formate, Tool-Inhalte aus `src/`, gemeinsame ROT-13, Server 400/422, lokalisierte
Fehler/Tooltips, Suche über Titel, bessere Architekturtests, Handbuch-Korrekturen.

Zusätzlich umgesetzt: `FieldKind`-sealed, Generator-Policy (ADR-0040), Summary-Registry mit
Lazy Loading je Tool, Symboltabellen als Asset, Web-Flavors mit Speicher-Präfix, ADR-Index.

**Review R2** (`review/bewertung-review-extern-r2.md`): P0 erledigt (Format/Pipeline, ADR-0040,
stille Defaults, logikfreie Definitionen), P1 größtenteils (Tabs, Server, Assets, Doku).
P2: Tab-Zustand (`TabsController`) und Feld-Renderer-Registry umgesetzt, Server liefert `/openapi.json`.
**Offen:** iOS-Schemes (macOS/Xcode), ADR-Redaktion.

## 10. Nächster sinnvoller Schritt

Auf Feedback warten. Kommt es, zuerst [`README.md`](README.md) und diese Datei aktualisieren, dann die betroffene
Stelle in Spec/Handbuch ändern und erneut bauen/prüfen. Kein Vorarbeiten an Runde 7.

## 10. Stand nach Review Runde 3 (2026-12-01)

- Korrekturen: ADR-0041; neue Regeln TOOL-041/042, STATE-033, EXT-037, BUILD-026, DEP-018, CHK-041;
  präzisiert UIX-KIT-015, L10N-002, CHK-007/012/024 (Protokoll in [`spec/README.md`](spec/README.md)).
- Handbuch neu gebaut: neue Kapitel `01-rundgang`, `02-prototyp`; Screenshot-Kurzschrift
  `!shot[proto](…)` in `handbuch/tool/build.py`; Prototyp-Bilder in `handbuch/assets/img/proto/`.
- Screenshots neu erzeugen: Web-Build (`flutter build web --no-web-resources-cdn`), lokaler Server
  mit Rewrite auf `index.html`, Chrome headless über das DevTools-Protokoll (Skript lag in einem
  temporären Ordner und ist gelöscht; Vorgehen in [`handbuch/README.md`](handbuch/README.md) beschrieben).
- Offen: iOS, Pipeline-Lauf auf Codeberg, `ToolPage`/`server.dart` schneiden, Symboltabellen-Ordner.
