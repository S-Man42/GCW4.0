# ADR-0035: Handbuch-Technik (Diagramme, Einbettung, Hell/Dunkel)

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Vorschlag   Klasse: B   Datum: 2026-12-01
Betrifft: U1, U6, Q2

## Entscheidung

1. **Diagramme:** Die Quelle steht als **Mermaid** direkt im Markdown-Kapitel (`handbuch/src/*.md`).
   Das zugehörige **SVG wird einmalig vorgerendert und eingecheckt** (neben dem Kapitel oder in
   `handbuch/diagrams/`). Es gibt **keine** Renderer-Abhängigkeit in CI oder Build (kein Node, kein
   Chromium, kein Mermaid-JS zur Laufzeit). Ein `--check` vergleicht einen Hash des Mermaid-Blocks mit
   dem im SVG hinterlegten Marker (`<!-- mermaid-sha256: … -->`) und schlägt bei Drift fehl; die
   Neuerzeugung ist ein dokumentierter lokaler Schritt (z. B. `mmdc` lokal; nicht in der CI).
2. **UI-Handbuch:** Es wird **eingebettet**, nicht nur verlinkt. Ein kleines Build-Skript (Python) kopiert
   `refactoring/ui/doc/handbuch/` nach `handbuch/ui/` und schreibt die relativen Links so um, dass sie
   im Gesamtbuch funktionieren (Navigation, CSS, Bilder). Die UI-Seiten bleiben unverändert (Rang 1);
   die Kopie ist ein Build-Artefakt, keine zweite Quelle.
3. **Hell/Dunkel:** Das Gesamtbuch hat **einen** Theme-Schalter (hell/dunkel), gespeichert in
   `localStorage`. Screenshots werden **paarweise** erzeugt (`<name>.light.png`, `<name>.dark.png`) und
   über `<picture>`/CSS gewechselt; fehlt das dunkle Bild, gilt das helle. Der Schalter wirkt auf
   Seiten-CSS und Screenshots gemeinsam.
4. **Offline:** Alle Seiten, Bilder, Schriften und Diagramme liegen im Ordner; keine externen
   Ressourcen außer denen, die das UI-Vorbild selbst nutzt.

## Kontext

`AGENTS.md` §7.3/§7.4 verlangt ein eigenständig lesbares HTML-Handbuch mit Diagrammen und verweist auf
das Vorbild `refactoring/ui/doc/handbuch/`. Das Vorbild enthält **keine** Diagramme; damit ist ein
Mini-ADR nötig. Außerdem soll das UI-Handbuch laut Auftrag eingebettet werden, inklusive Screenshots mit
Hell/Dunkel-Umschaltung.

## Optionen

| Option | Offline | Wartbarkeit | Werkzeug | Risiko |
|---|---|---|---|---|
| 1. Mermaid-JS gebündelt | ja | eine Quelle, Rendering im Browser | JS-Datei ~1–3 MB | langsam, JS nötig |
| 2. **SVG vorgerendert + Hash-Check** | ja | eine Quelle (Mermaid) + eingechecktes SVG | kein Renderer im Build; lokaler Schritt | manuelles Neurendern, per Check erzwungen |
| 3. Bilder manuell | ja | zwei Quellen, Drift | Zeichenprogramm | veraltet schnell |

## Begründung

Option 2 hält die Quelle textbasiert und versionierbar (wie §7.4 verlangt), liefert statisches,
schnelles HTML und fügt dem Build **keine** neue Toolchain hinzu. Der Hash-Marker macht Drift
sichtbar: Ändert sich der Mermaid-Block, schlägt `--check` fehl, bis das SVG neu erzeugt wurde. Damit
ist der manuelle Schritt nicht vergessbar, aber CI und Beitragende brauchen weder Node noch Chromium.

## Konsequenzen und Risiken

- Das SVG wird **mit eingecheckt**; `handbuch/tool/check.dart` prüft den Hash je Diagramm.
- Wer ein Diagramm ändert, rendert es lokal neu (einmalig dokumentierter Befehl) und checkt das SVG ein.
- Kapitel 45 und das Zielbild nutzen dieselben Mermaid-Quellen; Kopien werden mit
  `Quelle: <Datei>` gekennzeichnet.
- Die eingebettete UI-Kopie wird bei jedem Bau neu erzeugt; Änderungen gehören ausschließlich in
  `refactoring/ui/`.
- Screenshot-Paare müssen existieren; ein Test prüft, dass jede Referenz mindestens ein Bild findet.
- **Risiko:** Veraltete SVGs werden nur erkannt, wenn der Check läuft (CI/Test), nicht beim Ansehen.

## Umkehrbarkeit / Überprüfen, wenn

Hoch: SVG bleibt SVG; ein späterer automatischer Renderer ändert nur den Erzeugungsschritt. Überprüfen,
wenn Diagramme sehr häufig ändern oder der lokale Renderer nicht mehr verfügbar ist.

## Annahmen

Vorbild ohne Diagramme (geprüft), Nutzerentscheidung „UI-Handbuch einbetten“, Offline-Pflicht aus
`AGENTS.md` §7.3.

## Nachtrag 2026-12-01: Werkzeugkette für die HTML-Ausgabe

**Entscheidung (konkret):**

| Teil | Festlegung |
|---|---|
| Markdown → HTML | eigenes Skript `handbuch/tool/build.py` (Python-Standardbibliothek, keine Pakete) |
| Navigation | `handbuch/nav.json`: Datei, Titel, Reihenfolge – eine Quelle für Sidebar und Pager |
| Mermaid | `mmdc` (einmalig lokal via `npx`), SVG nach `handbuch/diagrams/<kapitel>-<nr>.svg` |
| Hash-Check | `handbuch/tool/check.py --stamp` schreibt `<!-- mermaid-sha256: … -->`; `--check` vergleicht |
| CSS/JS | kopiert aus `refactoring/ui/doc/handbuch/assets/` (Vorbild, Rang 1) |
| UI-Handbuch | `refactoring/ui/doc/handbuch/` wird beim Bau nach `handbuch/ui/` kopiert |
| Screenshots | Hell/Dunkel-Paare aus dem UI-Handbuch (`ui/img/screens/`); Architektur als Mermaid-SVG |
| Spezifikation | `spec/*.md` wird mit demselben Konverter nach `handbuch/spec/*.html` erzeugt |
| ADRs | nach `handbuch/adr/*.html`, nur verlinkt |

**Begründung:** Keine zusätzliche Dart-Abhängigkeit, kein Node-Renderer zur Laufzeit. Python und
Node sind auf den Maintainer-Rechnern vorhanden; `mmdc` bleibt der einzige externe Schritt und ist
dokumentiert.
**Bestätigung (Maintainer, 2026-12-01):** Python 3 mit Standardbibliothek für `build.py` und
`check.py`; Node mit `npx @mermaid-js/mermaid-cli` ausschließlich lokal zum Neurendern der
Diagramme, nicht in der CI.