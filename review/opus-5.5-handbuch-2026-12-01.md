# Prüfung HTML-Handbuch (Runde 5) – Claude Opus 5.5

Hinweis: KI-unterstützter Review, nicht reviewt
Status: Entwurf · Datum: 2026-12-01 · Betrifft: AGENTS §7.3/§7.4, ADR-0035, UIX-TST-011

**Prüfgegenstand:**
- `handbuch/html/**` (32 Arc-Seiten, `spec/` 25, `adr/` 37, `spikes/` 13, `prototype/` 2, `ui/` 398 Dateien, `diagrams/` 32 SVG),
- die Quellen `handbuch/src/*.md`, `nav.json`, `tool/build.py`, `tool/check.py`.

**Methode:** nur lesend. Struktur- und Inhaltsprüfung per Textsuche (Überschriften, `<img>`/`alt`/`<figcaption>`, externe URLs, SVG-Attribute, Glossarbegriffe). Die Darstellung im Browser konnte ich nicht ansehen; visuelle Aussagen sind als **unverifiziert** markiert.

## 1. Urteil

**Abnahmefähig mit Auflagen.** Vollständigkeit, Navigation, Offline-Betrieb und Theme-Mechanik stehen. Alle 26 Kapitel sind gebaut, die 24 Diagramme sind eingebunden, die Hell/Dunkel-Paare tragen Alt-Texte, und im Arc-Teil gibt es keine externen Ressourcen.

Die Auflagen sind klein, aber sichtbar:
- ein kaputter HTML-Absatz in Kapitel 60,
- die vermutlich schlechte Lesbarkeit der Diagramme im Standard-Dunkelmodus,
- einheitliche, nichtssagende Alt-Texte für alle Diagramme,
- zwei der zehn angekündigten Screenshot-Stellen fehlen (21, 23),
- große Glossarlücken,
- einige Bildunterschriften, die nicht zum Bild passen.

## 2. Vollständigkeit

| Prüfpunkt | Ergebnis | Beleg |
|---|---|---|
| Kapitel aus `handbuch/README.md` | alle 26 vorhanden, alle in `nav.json` | `html/*.html`; `nav.json` |
| Spec-Seiten | vollständig (19 Teil A + 6 Teil B) | `html/spec/` (25) |
| ADRs, Spikes, Prototyp-HOWTO | vorhanden | `html/adr/` (37), `html/spikes/` (13), `html/prototype/` (2) |
| Quellen-Dokumente | `anforderungen`, `bestand`, `offene-fragen`, `stand-der-technik`, `zielbild` gebaut; **`ui-abgleich.md` fehlt**, wird aber viermal genannt | `anforderungen.html:52`, `offene-fragen.html:46/105` (als `<code>ui-abgleich.md</code>`, ohne Link) |
| Linkziele | 0 `href="….md"` im Arc-Teil; `check.py` grün (laut Maintainer) | Textsuche |
| Navigation „Quellen“ | nur Spezifikation, UI-Handbuch, Anforderungen. Zielbild, ADR-Index, Spikes, Prototyp-HOWTO, Bestand und Offene Fragen sind **nur über Fließtext** erreichbar; das Zielbild ist im ganzen Arc-Teil nur **einmal** verlinkt | `20-neues-tool.html:23–27` (Sidebar), Linkzählung |
| UI-Handbuch eingebettet | vorhanden; enthält **125 externe Links**, u. a. auf den Online-Prototyp (`ui/00-start.html:16/30`). Offline führen sie ins Leere; der Prototyp liegt lokal unter `refactoring/ui/prototyp/`, ist aber nicht mitkopiert | `html/ui/00-start.html:16` |

## 3. Logischer Aufbau

**Reihenfolge `nav.json`:** Einstieg → 10 → 16 → 12 → 15 → 20 → 21/22/23 → 30 … → 95/96. Das ist für Einsteiger tragfähig: erst Pakete, dann Qualität, dann Tool-Modell und Generator, dann das How-to, dann Querschnitt und Betrieb.

| Paar | Rollen klar? | Beleg | Befund |
|---|---|---|---|
| 10 ↔ 16 | ja | 10 (Pakete, „Wo liegt was?“, Bootstrap) verweist auf 16; 16 vertieft (Ports, Composition Root, SOLID, Impact) | Die Schichtregel steht in beiden (`10` §3, `16` §1); vertretbar als Überblick und Vertiefung |
| 12 ↔ 20 | ja | 12 = Modell (Definition, Bodies, Codec/Runner/Job, Base64 von oben nach unten), 20 = How-to (Division, Testen, Checkliste) | 20 ist mit 344 Zeilen breit, aber gut gegliedert |
| 21/23 ↔ 58 ↔ 80 | ja | 58 = How-tos (Folge, Format, Decoder) mit Verweis auf 23/80; 23 = Fachteil Koordinaten/Multitool (Instanzen, Grenzen); 80 = Karte/Tabelle/Painter/Formel | Die frühere Dreifachung ist aufgelöst |
| 60 ↔ 90 | teilweise | 60 verweist auf 90 (`60-tests.md:7`); **90 verweist nicht zurück** und hat als einziges Kapitel unnummerierte Abschnitte und kein „Verwandte Kapitel“ | `90-build-pipeline.md` (Abschnittsliste) |
| Nummerierung | Fehler | `80-spezial.md` beginnt mit „## 2.“; `60-tests.md` hat zwei „## 3.“, der erste („Vergleich der Möglichkeiten“) ist **leer** | `60-tests.html` (`h2#3-vergleich-der-moeglichkeiten` direkt gefolgt von `h2#3-urteil…`) |

## 4. Verständlichkeit (Stichprobe 20, 30, 60)

| Kapitel | Erst erklärt, dann benutzt? | Beispiele | Lücken |
|---|---|---|---|
| 20 Neues Tool | ja. „Die kurze Antwort“ → Vorbereitung → Schritt für Schritt → Testen → Sonderfälle → Checkliste. Die Begriffe stammen aus 12, das in der Navigation davor steht | 7 Dart-Blöcke, 2 Diagramme, 1 Screenshot-Paar | Bildunterschrift zum Umschalter ist **unverifiziert** (§5) |
| 30 Zustand | ja. Warum (Bestand mit 42 Prefs) → drei Ebenen als Tabelle → Record → Zeitpunkt → Tabs → Migration | nur JSON, **kein** Dart-Beispiel; 0 Glossar-Links | Die Tabelle nennt den Verlauf „letzte Läufe mit Vorschau“ (`30-zustand.md:20`); STATE-015 und die eigene Bildunterschrift sagen „beim Verlassen“ |
| 60 Tests | ja. Vier Ebenen → Muster Falltabelle mit richtig/falsch → Urteil zum Bestand → Formelrechner | 3 Dart-Blöcke | **Kaputtes HTML** in `60-tests.html` (Quelle `60-tests.md:7`: PowerShell-Rest `` `n `` → `steht in<code>n<a href="90-build-pipeline.html"></code>…`); leerer Abschnitt 3; `ValueVariant` ohne Glossareintrag |

**Glossar** (`95-glossar.md`): Von 51 geprüften Kernbegriffen fehlen **21**. Es fehlen `createEntry`, `ToolDefinition`, `FamilyBody`, `ToolCodec`, `codecModeField`, `runValues`, `ValueVariant`, Falltabelle, Erweiterungspunkt, Alias, Deeplink, Subroute, `ui_kit`, Safe-Mode, `SecretStore`, `toolTexts`, `tool_entries.g.dart`, `ToolOutput`, `AppException`, Capability, Exposure. Vorhanden sind u. a. `ToolEntry`, `FormBody`, `CustomBody`, Runner, `KeyValueStore`, Record, Snapshot, Verlauf, Harnisch, Drift, ARB, Crowdin, deferred, Isolate, sealed, Composition Root, Port/Adapter, Familie, Mitglied, `JobEvent`, `RunContext`, `appFlavor`.

## 5. Illustrationen

| Kapitel | Bild | Passt Bild zur Aussage? | Befund |
|---|---|---|---|
| 00 | `start-neu-web` hell/dunkel, mit Bildunterschrift | ja | – |
| 20 | `tool-caesar-web` | **unverifiziert**: Das UI-Handbuch beschreibt das Bild als „zweispaltig, vier Knöpfe und Stern im Kopf, rechts das Verlauf-Panel“ (`ui/doc/handbuch/src/50-bildschirme.md:652`), ein Encode/Decode-Umschalter wird nicht erwähnt. Die Bildunterschrift behauptet „Der Umschalter ist Teil des Rahmens“ | prüfen oder umformulieren |
| 21 | nur ein Diagramm, **kein Screenshot** | – | angekündigte Stelle fehlt |
| 22 | `symboltabellen-raster-handy` | ja | – |
| 23 | **weder Screenshot noch Diagramm** | – | angekündigte Stelle fehlt |
| 30 | `tabs-handy`, `sheet-verlauf-handy` | ja | – |
| 35 | `sheet-teilen-link-handy` | ja | – |
| 50 | `einstellungen-sheet-handy` | teilweise: Laut UI-Handbuch zeigt das Bild „Segment Profil, Segment Schriftgröße, Weitere Einstellungen“ (`50-bildschirme.md:998`), also **keine Sprachwahl**. Die Bildunterschrift spricht von „Sprach- und Theme-Wechsel“ | umformulieren („Schriftgröße in drei Stufen, UIX-THM-012“) |
| 55 | `nav-web-seitenleiste`, `nav-handy-leiste` | ja | Bildunterschriften zeigen rohe Backticks (`` `medium` ``/`` `expanded` ``/`` `compact` ``), Markdown wird in `<figcaption>` nicht umgesetzt (3 Treffer; 20: 1) |
| 58 | `tool-caesar-einstellungen-handy` | **nein**: Das Bild zeigt „Caesar mit offenen Einstellungen: Alphabet und Verschiebung“ (`50-bildschirme.md:625`), also Tool-Optionen, keinen Erweiterungspunkt. Die Bildunterschrift „Optionen und Presets kommen aus dem Tool-Ordner“ passt allenfalls zum Multitool | anderes Bild (Koordinaten-Teilfelder/Untertyp, Mitgliederliste) oder Bildunterschrift ändern |

**Diagramme (24 + 8 im Zielbild):**
- **Inhalt:** stichprobenartig richtig und auf dem aktuellen Stand (`12`, `15`, `20` #1/#2, `21`, `50`, `10`). Beispiele: Codec mit `codecModeField` → Kern `runValues` → `encode`/`decode`; Generator mit fünf Quellen → `tool_entries.g.dart`. `50` zeigt `toolTexts` als eine generierte Datei; das ist der Prototyp-Stand, als Abweichung von L10N-026 in `50-i18n.md` §9 benannt.
- **Alt-Texte:** alle 24 Kapitel-Diagramme haben denselben Alt-Text **„Architekturdiagramm“** und keine `<figcaption>`.
- **Dunkelmodus (Kontrast):** Die SVGs haben `background-color: transparent` und Texte in `#000`/`#333` (`diagrams/20-neues-tool-2.svg`). Der Standard ist **Dunkel** (`<html data-theme="dark">`, `handbuch.js:8`), und `handbuch.css` hat **keine** Regel für `.diagram`. Wahrscheinlich steht also dunkler Text auf dunklem Grund. **Unverifiziert** (keine Browseransicht).
- **`foreignObject`:** Die Mermaid-SVGs nutzen `foreignObject` für die Beschriftungen (33 Treffer in `20-neues-tool-2.svg`) und werden über `<img>` eingebunden. Ob alle Zielbrowser das rendern, ist **unverifiziert**.

## 6. Technik

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Überschriften | je Seite genau ein `h1`, keine Sprünge (26/26) | Zählung `<h1>`–`<h6>` |
| Tabellen/Code | Tabellen in `.table-wrap`, Code in `<pre>`; ein Fehler (`60-tests.html`) | s. §4 |
| Kopfzeile | „Hinweis …“ und „Status …“ verschmelzen zu **einem** Absatz | `20-neues-tool.html` (`<p>Hinweis: … nicht reviewt Status: Entwurf …`) |
| Theme-Schalter | Zwei Knöpfe, `localStorage`-Schlüssel `gcw-handbuch-theme` wie im UI-Vorbild (gemeinsamer Schalter); `.img-light/.img-dark` in CSS | `handbuch.css:192–197`, `handbuch.js:8–13` |
| CSS | identisch mit dem UI-Vorbild (Hash gleich) | `html/assets/handbuch.css` = `ui/doc/handbuch/assets/handbuch.css` |
| Offline / externe Ressourcen | Arc-Teil: keine externen `src`/`@import`/`url(http…)`. Nur 3 Literaturlinks (`offene-fragen.html:95/97`, `stand-der-technik.html:37`); UI-Teil: externe Links aus dem Vorbild (§2) | Textsuche |
| `check.py` | prüft Hashes und Linkziele, **nicht** die Wohlgeformtheit; das verschachtelte `<code>…<a>` ist durchgerutscht | `tool/check.py` |
| Werkzeugkette | `build.py`/`check.py` sind Python (Standardbibliothek), dazu `mmdc` lokal per `npx` (ADR-0035:75–86). ADR-0035:15 spricht noch von einem „kleinen **Dart**-Skript“ für die Einbettung. Python und Node sind eine neue Toolchain für das Dart-Projekt (AGENTS §9); ADR-0035:85 begründet sie mit „vorhanden auf Maintainer-Rechnern“ | ADR-0035 |

## 7. Korrekturen (max. 10)

| Nr. | Korrektur | Datei |
|---|---|---|
| 1 | Den PowerShell-Rest `` `n `` entfernen (kaputtes `<code><a>`), den leeren Abschnitt „3. Vergleich der Möglichkeiten“ füllen oder löschen und die doppelte „3.“ beheben | `handbuch/src/60-tests.md:7` und §3 |
| 2 | Diagramme im Dunkelmodus lesbar machen: CSS-Regel `.diagram { background: #fff; padding; border-radius }` **oder** dunkle SVG-Varianten mit `.img-light/.img-dark` | `handbuch/html/assets/handbuch.css` (bzw. Build-Vorlage in `tool/build.py`) |
| 3 | Aussagekräftige Alt-Texte und `<figcaption>` je Diagramm, z. B. aus einer Kommentarzeile über dem Mermaid-Block | `tool/build.py`, `src/*.md` |
| 4 | Fehlende Bildstellen ergänzen: 21 (Familie/Mitgliederliste), 23 (Teilfelder DMM + Untertyp, Multitool), dazu Diagramme in 23, 58, 70, 80 | `src/21-familien.md`, `23-coord-multitool.md`, `58-erweiterungen.md`, `70-varianten.md`, `80-spezial.md` |
| 5 | Bildunterschriften korrigieren: 50 (keine Sprachwahl im Bild), 58 (Bild zeigt Tool-Optionen, keinen Erweiterungspunkt), 20 (Umschalter prüfen); Markdown in `<figcaption>` umsetzen (rohe Backticks in 55/20) | `src/50-i18n.md`, `58-erweiterungen.md`, `20-neues-tool.md`, `55-ui.md`; `tool/build.py` |
| 6 | Glossar um die 21 fehlenden Kernbegriffe ergänzen (§4) | `src/95-glossar.md` |
| 7 | Sidebar „Quellen“ um Zielbild, ADR-Index, Spikes, Prototyp-HOWTO, Bestand und Offene Fragen erweitern; `ui-abgleich.md` mitbauen | `nav.json`/`tool/build.py` |
| 8 | Einheitliche Gliederung: `80` ab „1.“, `90` nummerieren + „Verwandte Kapitel“ (mit Rückverweis auf 60); in 30 „letzte Läufe“ → „Stände beim Verlassen/Schließen“ | `src/80-spezial.md`, `90-build-pipeline.md`, `30-zustand.md:20` |
| 9 | Kopfzeile: „Hinweis“ und „Status“ als zwei Absätze rendern (harter Zeilenumbruch in `build.py`) | `tool/build.py` |
| 10 | `check.py` um eine einfache Wohlgeformtheitsprüfung ergänzen (Tag-Balance, kein `<a>` in `<code>`); ADR-0035:15 („Dart-Skript“) an Python angleichen und die Python/Node-Toolchain von den Maintainern bestätigen lassen | `tool/check.py`, `adr/ADR-0035-handbuch-technik.md` |

## 8. Offene Punkte

| Nr. | Frage | Stand |
|---|---|---|
| H1 | Python + `npx mmdc` als dauerhafte Doku-Toolchain (AGENTS §9) | offen, Maintainer-Bestätigung |
| H2 | Darstellung der Diagramme im Dunkelmodus und `foreignObject`-Rendering in allen Browsern | **unverifiziert**, Sichtprüfung durch den Maintainer |
| H3 | Online-Prototyp-Links im eingebetteten UI-Handbuch: lokalen Prototyp mitkopieren (ohne die UI-Seiten zu ändern) oder Online-Abhängigkeit akzeptieren? | offen |

## 9. Nachprüfung (2026-12-01)

**Urteil: abgenommen mit zwei kleinen Auflagen.** Die Auflagen sind redaktionell (A1, A2) und brauchen keine erneute Vollprüfung. Sobald `check.py` danach grün ist, gilt Runde 5 als abgenommen.

**Methode:** nur lesend. Gezählt und durchsucht habe ich `handbuch/html/**` (156 HTML-Seiten, davon 106 außerhalb von `ui/`, 36 SVG) und `handbuch/src/*.md`; geprüft wurden Bytes, Überschriften-IDs, `<figure>`/`alt`/`<figcaption>` und die Sidebar.

### 9.1 Status der zehn Auflagen

| Nr. | Auflage | Status | Beleg |
|---|---|---|---|
| 1 | Kap. 60 reparieren | **erledigt** | `60-tests.html`: 0 × `<code>…<a`; `h2` 1–9 ohne Dublette/Leerstelle |
| 2 | Diagramme im Dunkelmodus | **erledigt** | `html/assets/extra.css:5–26` (`figure.diagram` heller Grund, Caption-Farben), eingebunden in 33/33 Kapitelseiten. Sichtprüfung offen (H2) |
| 3 | Alt-Texte + Captions | **teilweise** | 36 Diagramme, 0 ohne `<figcaption>`. **Rest:** Die 8 Diagramme in `zielbild.html` tragen weiter Alt-Text **und** Caption „Architekturdiagramm“ (Quelle `zielbild.md` ohne `%% caption:`). Siehe außerdem A1 |
| 4 | Bilder/Diagramme ergänzen | **erledigt** | `21-familien.html`: `liste-alle-handy` hell/dunkel; neue Diagramme `23-coord-multitool-1`, `58-erweiterungen-1`, `70-varianten-1`, `80-spezial-1` |
| 5 | Captions korrigieren | **erledigt** (Kleinigkeit) | 50: Bild entfernt; 20: „Der Rahmen rendert die Seite; das Tool liefert Beschreibung und Logik.“; 55 ohne Backticks. 58 zeigt weiter `tool-caesar-einstellungen-handy` (Caesar-Optionen Alphabet/Verschiebung) mit „Optionen und Presets sind Beitragsdaten“. Caesar ist ein eigenständiges Tool; seine Optionen sind keine Beiträge zu einem Erweiterungspunkt. Vertretbar, aber unscharf |
| 6 | Glossar | **erledigt** | alle 21 Begriffe in `src/95-glossar.md` vorhanden |
| 7 | Quellen/Navigation | **erledigt** | Sidebar: Spezifikation, ADR-Index, Zielbild, Anforderungen, UI-Abgleich, Spikes, Prototyp-HOWTO, UI-Handbuch; `ui-abgleich.html`, `adr/index.html`, `spikes/index.html` vorhanden; 0 Online-Prototyp-Links in `html/ui/**`, lokale Kopie `ui/prototyp/gcw-paper-prototype.html` vorhanden |
| 8 | Gliederung | **erledigt** | `80` 1–9, `90` 1–8 inkl. „Verwandte Kapitel“ (2 Links auf 60), `30` ohne „letzte Läufe“, mit Dart-Beispiel |
| 9 | Hinweis/Status | **erledigt** | `20-neues-tool.html`: zwei getrennte `<p>` |
| 10 | Technik | **erledigt** (Kleinigkeit) | `check.py:55–74` (eine `h1`, Sprünge, leere Überschriften, Markdown-Reste); ADR-0035:15/75/85 nennen Python. Die Prüfung auf Markdown-Reste sucht nur die Zeichenfolge `<code>n<a ` und drei Backticks; sie ist auf den einen bekannten Fehler zugeschnitten, keine allgemeine Prüfung der Tag-Balance |

### 9.2 Auflagen

| ID | Rest | Beleg | Korrektur |
|---|---|---|---|
| **A1** | **Umlaute in 14 von 28 Caption-Quellen durch `?` ersetzt.** Die Bytes sind wörtlich `0x3F`, z. B. `50-i18n.md:24` „Quelle im Tool-Ordner, ?bersetzung ?ber Crowdin“. Die Zeichen erscheinen sichtbar in `<figcaption>` **und** `alt` | `src/12-tool-modell.md:128`, `16-architektur-qualitaet.md:14/90`, `20-neues-tool.md:40/173`, `30-zustand.md:69/111`, `35-navigation.md:54`, `40-fehler.md:17`, `45-jobs.md:99/147`, `50-i18n.md:24`, `55-ui.md:56`, `60-tests.md:135`; HTML z. B. `55-ui.html` „Die Body-Beschreibung w?hlt …“ | Zeilen in UTF-8 neu schreiben (ä/ö/ü/Ü). `check.py` um eine Prüfung „kein `\w\?\w` in `alt`/`figcaption`“ ergänzen. Ändert sich der Mermaid-Block-Hash, die SVGs neu stempeln |
| **A2** | Zielbild-Diagramme ohne eigene Caption | `html/zielbild.html` (8 × `alt="Architekturdiagramm"`, gleiche Caption) | in `zielbild.md` je Diagramm eine `%% caption:` setzen, neu bauen |

Nicht als Auflage, nur zur Information: Die Seitenzahl ist 156 statt der genannten 152; die Bildunterschrift in Kap. 58 (s. Nr. 5) ist unscharf; `check.py` prüft Markdown-Reste nur eng (s. Nr. 10).

### 9.3 Verbleibende Maintainer-Punkte

| Nr. | Punkt |
|---|---|
| H1 | **Toolchain bestätigen** (AGENTS §9): Python 3 (Standardbibliothek) für `build.py`/`check.py`; Node/`npx mmdc` nur lokal zum Neurendern der Diagramme, nicht in CI (ADR-0035:75–86) |
| H2 | **Browser-Sichtprüfung:** Diagramme in Hell und Dunkel (heller Rahmen aus `extra.css`), `foreignObject`-Beschriftungen in Chrome, Firefox und Safari, Theme-Umschaltung inkl. Screenshot-Paare, mobile Sidebar |
| H3 | erledigt: Der Online-Prototyp-Link ist auf die lokale Kopie umgeschrieben. Die Umschreibung ist eine Build-Transformation der UI-Kopie, wie in ADR-0035 §2 vorgesehen; die Quelle `refactoring/ui/` bleibt unverändert |
