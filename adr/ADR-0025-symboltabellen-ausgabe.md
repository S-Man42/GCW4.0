# ADR-0025: Symboltabellen als Text/Schlüssel-Ausgabe

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Vorschlag   Klasse: C   Datum: 2026-12-01
Betrifft: T6, P2, U7
Ersetzt teilweise: ADR-0003, ADR-0010

Hinweis: Die **Server-Ausgabe** ist durch ADR-0030 ersetzt: Symboltabellen werden nicht exponiert
(omitted, 404). Ordner/Config/Textmodell bleiben.

## Entscheidung

Eine Symboltabelle ist **ein Ordner** `symbol_tables/<key>/` mit `config.file` (optional), ZIP(s),
`logo.png` und `l10n/en.arb`. Der Server liefert:
- **Kodieren:** `List<String>` der Symbolschlüssel (z. B. `['A','B','C']`),
- **Dekodieren:** `Text` aus einer Schlüsselliste.
Bilder bleiben UI-only; der Server liefert keine Bildbytes. `config.file` ist optional; fehlt sie,
gelten Defaults (Groß-/Kleinschreibung, Sortierung, keine Sondermappings).

## Kontext

Der Review zählt **444 von 1.056 Tools (42,0 %)**, die als 501 gelten müssten – davon 372
Symboltabellen. Die eigene Schwelle in ADR-0010 liegt bei 20 %. Nur **85 von 374** Ordnern haben
heute eine `config.file`; TOOL-019 verlangt sie aber. Symboltabellen liegen heute in zwei Orten
(Assets unter `_common/assets/<key>`, Texte separat). Mit Textausgabe sinkt der 501-Anteil auf 10,5 %.

## Optionen

| Option | Deckt IDs ab | Wartbarkeit | Abhängigkeiten | Migration | Web/Performance |
|---|---|---|---|---|---|
| 1. Bilder als base64 | P2 teilweise | groß, langsam | `dart:ui` | – | unbrauchbar |
| 2. **Schlüssel/Text** | T6, P2 | klein, testbar | keine | 372 Ordner | gut |
| 3. Alle Symboltabellen 501 | P2 nein | einfach, aber 42 % Lücke | – | – | – |

## Begründung

Schlüssel/Text ist die fachlich richtige Ausgabe: Ein Server-Nutzer will „A B C“ als Symbole, kein
PNG. Die UI zeigt weiterhin Bilder. Ein Ordner je Tabelle macht Assets, Config und Texte
zusammenführbar und den Generator einfach.

## Konsequenzen und Risiken

- **Datenmodell:** `SymbolTableDefinition` mit `encode(List<String>) -> List<String>` und
  `decode(List<String>) -> String`; die UI mappt Schlüssel auf Bilder.
- **Config:** fehlende `config.file` → Defaults; ein Test prüft alle 374 Tabellen.
- **Texte:** Bildtexte werden als generierte Datentabelle geführt (L10N-005), nicht als ARB-Schlüssel
  je Bild.
- **Server:** Symboltabellen sind UI-only und werden nicht exponiert (ADR-0030).
- **Assets:** ZIP/Logo bleiben im Ordner; `AssetSource` liefert Bytes für die UI.

## Umkehrbarkeit / Überprüfen, wenn

Hoch: Textausgabe ist additiv; Bilder bleiben UI. Überprüfen, wenn ein Server-Nutzer Bildbytes
braucht (dann separater Download-Endpunkt, nicht Teil von P2).

## Annahmen

A-18 (Symboltabellen-Text), 85/374 Config, Review M1/M9.
