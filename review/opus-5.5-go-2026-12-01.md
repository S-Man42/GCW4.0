# GO/NO-GO für die HTML-Ausgabe (Runde 5) – Claude Opus 5.5

Hinweis: KI-unterstützter Review, nicht reviewt
Status: Entwurf · Datum: 2026-12-01 · Betrifft: Handbuch (AGENTS §7.3/7.4), T5, U5, Q2/Q3

## Urteil

**GO mit Bedingungen.** Die Inhalte sind vollständig genug: 26 Kapiteldateien, die Konzeptliste im README ist vollständig. Die HTML-Ausgabe wird aus `handbuch/src/*.md` erzeugt; spätere Textkorrekturen kosten also nur einen Neubau.

**Vor dem Start** müssen zwei Dinge entschieden sein:
- **B1:** der Codec-Widerspruch zwischen Spec, ADRs und Handbuch,
- **B2:** die Werkzeugkette für Markdown → HTML, Diagramme und Screenshots.

**Vor der Freigabe des HTML-Handbuchs** gelten außerdem die Bedingungen 3–5 (§5). Ohne B1 würde das Handbuch zwei gegensätzliche Codec-Modelle lehren. Ohne B2 ist Runde 5 nicht reproduzierbar (ADR-0035 lässt Konverter und Renderer offen, und es gibt **keinen** Screenshot-Mechanismus).

## 1. Widerspruchsfreiheit

| Prüfpunkt | Ergebnis | Beleg |
|---|---|---|
| TOOL-006 ↔ ADR-0003 ↔ Prototyp | konsistent | TOOL-006 (`spec/02-tool.md:14`); ADR-0003:75–79 (`ToolDefinition.codec`, Kern wählt per `runValues`, Runner unzulässig); Prototyp `base64/definition.dart` (`codec: base64Codec`), `rotation_rot13/` ohne Runner |
| TOOL-006 ↔ ADR-0028/ADR-0020 | **Widerspruch** | ADR-0028:13 („`run.dart`: … optional `ToolCodec`“), :16 („`ToolDefinition` enthält **kein** `run`/`codec`“), :43 („`ToolCodec` liegt in `run.dart` … `run()` delegiert“); ADR-0020:9 („`run`/`codec` liegen in `run.dart`“), :28 (`ToolCodec<M>? get codec`). Kein Nachtrag „ersetzt durch TOOL-006/ADR-0003“ |
| TOOL-006 ↔ TOOL-023 / ADR-0028 (Definition = nur Metadaten) | **Widerspruch** | TOOL-023: „`definition.dart` DARF NICHT `logic/`, `run.dart` oder Datendateien importieren“. Prototyp `base64/definition.dart` importiert `codec.dart` mit den Encode/Decode-Funktionen. Formal liegt `codec.dart` nicht in `logic/`, faktisch ist es Verhalten in der Definition. Damit zieht der Generator/Bootstrap die Logik aller Codec-Tools mit (vgl. das Ziel „Definition ohne Logik“ in S-4b und P4/deferred) |
| TOOL-006 ↔ TOOL-024 / JOB-001 | **Widerspruch** | TOOL-024 und JOB-001: „Jedes Tool MUSS genau eine der beiden Formen in `run.dart` anbieten (`run` oder `runJob`)“; TOOL-006: „ein Runner ist für Codec-Tools unzulässig“. Die Ausnahme fehlt |
| Spec-Beispiel | **alt** | `spec/02-tool.md:81–100` zeigt `Rot13Runner implements ToolRunner` mit `get codec` in `run.dart` |
| Handbuch | **Rest der alten Formulierung** | `handbuch/src/20-neues-tool.md:161–163`: „der Runner delegiert nur“. `12-tool-modell.md:142–147` legt die Codec-Funktionen in `codec.dart` und `run.dart` „createEntry(): body + codec + create, kein Runner“; das passt zu TOOL-006, nicht zu TOOL-023 |
| UI-004/UI-024 | konsistent | UI-004 (Rahmen rendert Umschalter), UI-024 (aus `codec.modeField`, ohne Codec kein Umschalter) |
| TEST-026 ↔ 874 Bestandstests | konsistent | `Map`-Tabellen bleiben erlaubt (TEST-026). TEST-027 („ein Test je Eintrag“) passt zum Bestandsmuster: 787 Dateien mit `for (var elem in _inputsToExpected)`, davon **782** mit `test(` direkt in der Schleife; die 5 übrigen haben `continue` vor `test(` (z. B. `dfcigrid_test.dart`). Offen bleibt nur der bekannte Import-Tausch `flutter_test` → `package:test` (TEST-003) |
| L10N-022–026 ↔ Prototyp | **zwei Abweichungen** | (a) Rahmen-Texte als Dart-Maps `_en`/`_de` in `gcw_app/lib/src/l10n.dart:22/59`; L10N-022 verbietet „Übersetzungen in Dart-Maps“. (b) `toolTexts` enthält **alle Locales in einer Map** innerhalb der Registry-Datei (`gcw_core/lib/tool_entries.g.dart:34`); L10N-026 verlangt eine Katalogdatei je Locale. Tool-Quellen sind korrekt (`tools/**/l10n/en.arb`, `lib/l10n/app_de.arb`) |
| Kleinere Inkonsistenzen | – | TOOL-025 beschreibt weiter `tool_runners.g.dart` (im Prototyp nicht vorhanden). Die Präfixe `ARC-` (`spec/01`) und `ARCH-` (`spec/18`) liegen sehr nah beieinander; UI-023 verweist auf `ARCH-008`. `handbuch/README.md:6` enthält ein wörtliches `\n` |

## 2. Vollständigkeit für Runde 5

| Fehlt | Warum zwingend | Beleg |
|---|---|---|
| **Markdown → HTML-Konverter** (Werkzeug, Aufruf, Ausgabeordner) | ADR-0035 regelt Diagramme, Einbettung und Hell/Dunkel, aber nicht, **womit** `src/*.md` zu HTML wird. Wie das UI-Vorbild sein HTML erzeugt, ist unbekannt | ADR-0035 §Entscheidung 1–4; kein Skript unter `handbuch/` (nur `README.md`, `src/`) |
| **Lokaler Mermaid-Renderer + Hash-Stempel** | ADR-0035:14/51 nennt „dokumentierten lokalen Schritt“ ohne Werkzeug; `handbuch/tool/check.dart` (CHK-039) existiert noch nicht | ADR-0035; `Get-ChildItem handbuch -Recurse` |
| **Screenshot-Erzeugung hell/dunkel** | UIX-TST-011 und ADR-0035 §3 verlangen Paare; im Prototyp gibt es **0** `matchesGoldenFile`/`toImage`, im Arc-Baum **0** PNG/SVG außerhalb der Plattformordner | `prototype/packages/gcw_app/test/*.dart`; Dateisuche `*.png,*.svg` |
| **Navigationsquelle** (eine Datei mit Kapitelreihenfolge + Titeln) | Die README-Reihenfolge (10, **16**, 12, 15, 20 …) weicht von der Dateinummerierung ab (10, 12, 15, 16 …); das HTML braucht eine eindeutige Reihenfolge | `handbuch/README.md:14–19` |
| Einbettung UI-Handbuch: Ziel- und Linkschema | ADR-0035 §2 (Kopie nach `handbuch/ui/`, Links umschreiben): Skript und Regeln für Querverweise Arc ↔ UI fehlen | ADR-0035:15–18 |
| CSS/JS-Basis | Nach AGENTS §7.3 „einmal aus dem Vorbild ableiten“; Quelle ist `refactoring/ui/doc/handbuch/assets/handbuch.{css,js}`, die Übernahme ist nicht beschrieben | `refactoring/ui/doc/handbuch/assets/` |

Glossar (`95-glossar.md`) und Sprachreferenz (`96-…`) sind vorhanden.

## 3. Handbuch-Struktur

| Befund | Beleg | Empfehlung |
|---|---|---|
| Reihenfolge README ≠ Dateinummern | `handbuch/README.md:15–17` | README nach Dateinummern sortieren **oder** 16 in 11 umbenennen; diese Reihenfolge wird zugleich die HTML-Navigation |
| **10 vs. 16 doppelt** | `10-architektur.md` §1/§3 (Pakete, Regeln) und `16-architektur-qualitaet.md` §1 („Schichten und Abhängigkeitsregel“); die Konzepttabelle verortet „Schichten“ in 16, nicht in 10 | 10 = Überblick (Pakete, Wo liegt was, Bootstrap), 16 = Vertiefung (Ports, SOLID, Impact); die Schichtregel nur in 10, 16 verweist darauf |
| **12 vs. 20 überlappend, 20 zu breit** | `20-neues-tool.md` hat 330 Zeilen und enthält Codec, Beiträge, Anti-Patterns und Checkliste; `12-tool-modell.md` zeigt die Base64-Dateistruktur (:142–147) | 12 = Modell (Begriffe, Bodies, Codec-Konzept), 20 = reines How-to; den Abschnitt „Beiträge“ in 20 durch einen Verweis auf 58 ersetzen |
| **Koordinaten/Multitool dreifach** | `23-coord-multitool.md` (How-to Format/Decoder), `58-erweiterungen.md` §4/§5 (How-to Format/Decoder), `80-spezial.md` (Coord); dazu Zahlenfolgen in `21` und `58` §3 | How-tos nur in 58; 21/23 werden zu fachlichen Vertiefungen oder entfallen; 80 nur Map/Tabelle/Painter/Formel |
| 60 vs. 90 | `60-tests.md` (Ebenen, Harnisch) und `90-build-pipeline.md` (Testlauf in CI) | 60 erklärt Tests, 90 nur Stages mit Verweis auf 60 |
| zu dünn | `70-varianten.md` (74 Zeilen, 0 Diagramme), `80-spezial.md` (78 Zeilen für fünf Komponenten), `88-ai.md` (74) | 80 je Komponente ein Abschnitt mit Datenmodell und Testweg; 70 mit Variantenmatrix |
| Einstieg | `00-einstieg.md` hat Lesehinweis und Prototyp-Start, aber keine Lesepfade je Rolle (UI-Vorbild hat „Lesepfade“) | Lesepfade aus `spec/README.md` („Lesereihenfolge“) übernehmen |

Für Einsteiger ist die Reihenfolge Einstieg → Architektur → Tool-Modell → Neues Tool → Querschnitt (Zustand, Navigation, Fehler, Jobs, i18n, UI) → Spezial → Betrieb → Glossar tragfähig, sobald die Doppelungen aufgelöst sind.

## 4. Illustrationen (max. 10 Lücken)

Zählung `mermaid`/Bilder je Datei: `00`, `23`, `58`, `70`, `75`, `80`, `88` haben **0** Diagramme; Screenshots gibt es in **keinem** Kapitel (`22` nennt nur `logo.png` im Dateibaum).

| # | Kapitel | Fehlt | Art |
|---|---|---|---|
| 1 | `00-einstieg.md` | Startseite (hell/dunkel) | Screenshot-Paar |
| 2 | `55-ui.md` | Fensterklassen compact/medium/expanded (Bottom-Nav, Seitenleiste, „Offene Tools“) | 3 Screenshot-Paare |
| 3 | `20-neues-tool.md` | Tool-Seite mit Codec-Umschalter (ROT-13/Base64) | Screenshot-Paar |
| 4 | `58-erweiterungen.md` | Eintrag → Generator → Provider → generischer Renderer; Beitragsarten A–C | Diagramm |
| 5 | `23-coord-multitool.md` (bzw. 58) | Teilfelder DMM + Untertyp GK; Multitool mit mehreren Decodern | Screenshot-Paar |
| 6 | `45-jobs.md` | `GcwJobArea` laufend (determiniert/unbestimmt) und nach Abbruch | Screenshot-Paar |
| 7 | `40-fehler.md` | Fehleransicht/Fehlerdialog (global abgefangen) | Screenshot-Paar |
| 8 | `30-zustand.md` | Tabs + Verlauf (Wiederöffnen) | Screenshot-Paar |
| 9 | `70-varianten.md` | Variantenmatrix normal/gold/nightly → ID, Name, Icon, Speicherpräfix | Diagramm |
| 10 | `80-spezial.md` | Komponenten Karte (`MapScene`/`MapSurface`/`GcwMap`) und Painter (`PainterScene`) | Diagramm |

## 5. Bedingungen (max. 5)

| Nr. | Bedingung | Wann |
|---|---|---|
| 1 | **Codec-Modell vereinheitlichen.** Entweder Codec in `definition.dart` (TOOL-006/ADR-0003) mit Ausnahme in TOOL-023/TOOL-024/JOB-001 und Nachträgen in ADR-0020/0028 („Codec-Funktionen dürfen in der Definition stehen; sie sind rein und klein“). Oder Codec in `run.dart`, die Definition trägt nur `modeField`. Danach `spec/02-tool.md:81–100` und `handbuch/src/20-neues-tool.md:161–163` angleichen | **vor Start** |
| 2 | **Werkzeugkette in ADR-0035 nachtragen:** Konverter Markdown → HTML (Dev-Werkzeug, nicht in der App), lokaler Mermaid-Renderer + `check.dart --stamp`, Navigationsdatei (Kapitelreihenfolge), CSS/JS-Quelle aus `ui/doc/handbuch/assets/`, Skript zur Einbettung | **vor Start** |
| 3 | **Screenshot-Mechanismus im Prototyp** (Test, der Bildschirme in hell/dunkel als PNG rendert, UIX-TST-011) für die 10 Lücken aus §4 | vor HTML-Freigabe |
| 4 | **Struktur bereinigen:** README-Reihenfolge = Navigation, 10/16 und 12/20 abgrenzen, Koordinaten-/Multitool-How-tos nur in 58, `README.md:6` `\n` entfernen | vor HTML-Freigabe |
| 5 | **Prototyp-i18n an L10N-022/026 angleichen** (Rahmen-Texte als ARB, je Locale eine Katalogdatei) **oder** in `50-i18n.md` als bewusste Prototyp-Vereinfachung kennzeichnen, weil Beispiele und Screenshots aus dem Prototyp stammen | vor HTML-Freigabe |

## 6. Offene Punkte

| Nr. | Frage | Stand |
|---|---|---|
| G1 | Codec in Definition (eager) oder in `run.dart` (deferred)? Bei 1.056 Tools ist das relevant für den Bundle-Start (P4) | offen, Maintainer |
| G2 | Konverter Markdown → HTML: Dart-Skript (z. B. Paket `markdown` als Dev-Abhängigkeit, 5.6-Prüfung) oder ein externes Werkzeug? | offen (ADR-0035-Nachtrag) |
| G3 | Wie entstehen die HTML-Seiten des UI-Vorbilds (manuell oder per Skript)? Davon hängt die Wiederverwendung ab | **unverifiziert** |
| A6/A7, F6–F10, E4 | wie zuvor | offen |
