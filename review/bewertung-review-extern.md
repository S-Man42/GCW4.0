# Bewertung des externen Reviews (`review-extern.md`)

Status: Arbeitsdokument · Datum: 2026-12-01 · Betrifft: alle

Der externe Review ist **überwiegend zutreffend** und war für die Qualität nützlich. Einige Befunde
waren zum Prüfzeitpunkt bereits behoben (statische Textschlüssel, Base64 als asymmetrischer Codec,
`ValueVariant`-Smoke, ARB-Texte im Tool-Ordner); andere sind bestätigt und wurden jetzt abgearbeitet.
Die verbleibenden Punkte sind bewusst zurückgestellt und unten begründet.

## 1. Abgearbeitet (in dieser Sitzung)

| Befund | Maßnahme | Beleg |
|---|---|---|
| A2: `coords.dart` importiert die Gesamt-Registry (DIP) | Generator schreibt **zwei** Dateien: `format_registry.g.dart` und `tool_entries.g.dart`; `coords.dart` liest nur die Formate | `tool/gen.dart`, `src/coords.dart` |
| B2/D1: Tool-Inhalte in `src/` (Multitool, Zahlenfolgen) | Decoder nach `tools/crypto/multi_tool/members.dart`, Folgen nach `tools/numbers/number_sequences/members.dart`; Definitionen leiten daraus ab | `members.dart`, `definition.dart` |
| D1: ROT-13 doppelt implementiert | gemeinsame Funktion in `tools/crypto/_common/rot13.dart`; Einzeltool und Multitool nutzen sie | `_common/rot13.dart` |
| D5: Server 500 bei kaputtem JSON/falschem Typ | 400 `invalid_json`, 422 `field_type` als problem+json; keine Exception-Texte; `GET /tools` filtert `omitted` | `server.dart`, `api_test.dart` |
| D6/D7: Fehlerdialog hartkodiert, `back` englisch, Titel zusammengesetzt | Dialog und Tooltip lokalisiert; `_title` nutzt `titleKey`; Suche prüft übersetzten Titel | `main.dart`, `tool_page.dart`, `home_page.dart` |
| D8: Architekturtest prüft Kommentare/zu wenig | Kommentare werden entfernt; `dart:io` im Kern und Tool-zu-Tool-Importe (relativ und `package:`) geprüft | `architecture_test.dart` |
| A2: TOOL-016-Schlüssel passen nicht zum Code | Regel auf das tatsächliche Schema gebracht (`tool.<id>`, `<id>.<feld>`, `member.<id>`, `error_*`) | `spec/02-tool.md` |
| A2: TOOL-006 vs. TOOL-031 | TOOL-006 stellt klar: Codec-Tools haben keinen `tool_runners`-Eintrag; Prototyp bündelt in zwei Dateien | `spec/02-tool.md` |
| A2: Zielbild nennt ADR-0001…0034, doppelte Format-/Multitool-Pfade | ADR-Bereich auf 0037, Formatpfad auf die Beitragsdatei vereinheitlicht | `zielbild.md` |
| A2: Anforderungszählung 25/9/16 | Summe 27, Status 11/16, ADR-Bereich 0037 | `anforderungen.md` |
| C1: falsche Handbuchaussagen (6 Tools, `mini`, Theme, UI-Einbettung) | 8 Tools, `prototype/`, Theme/Schrift/Sprache persistiert, UI-Handbuch eingebettet | `00-einstieg.md`, `55-ui.md` |
| C1: „nur ein Ordner“ und stille Defaults | Dateizahl ehrlich benannt; Beispiel nutzt Pflichtfelder statt `?? 0`; `schema` als Platzhalter erklärt | `20-neues-tool.md` |
| C2: Screenshots ohne Quellenangabe, falsche Motive | Bildunterschriften mit „Zielbild (UI-Prototyp)“; irreführende Bilder in 21/58 entfernt | `21-familien.md`, `58-erweiterungen.md`, `build.py` |
| C2: keine UI-Übersicht | neues Kapitel `05-ui-ueberblick.md` (Spec, HTML-Prototyp, Flutter-Prototyp, Lücken) | Handbuch |
| D9: Prototyp-README veraltet | Status, 8 Tools, Testzahlen 29/12/26, Tab-/Job-Aussagen korrigiert; Abweichungstabelle ergänzt | `prototype/README.md` |
| D10/D2/D3/D4: fehlende UI-Teile, Tabs, deferred, Flavors | als **bewusste Abweichungen** dokumentiert (Tabelle im README) statt versteckt | `prototype/README.md` |

## 2. Bestätigt, aber bewusst zurückgestellt

| Punkt | Warum jetzt nicht | Nächster Schritt |
|---|---|---|
| **Tabs** | umgesetzt (ADR-0038): Vorschau, Persistenz, Restart-Test | – |
| **Tool<M>-Zusammenführung** | umgesetzt (ADR-0039): `Tool<M>` mit `parse`/`execute`, `ToolMeta`/`RunnerFn` entfallen | – |
| **`FieldKind`** | umgesetzt: sealed-Typ + Architekturtest | Renderer-Registry (UI-023) offen |
| **Generator nicht einchecken** | umgesetzt (ADR-0040, Setup-Skript, CI erzeugt) | – |
| **ADR-Last** | Index/Kernentscheidungen vorhanden (40 ADRs); Redaktion offen | „Spec-Kern“, IDs als `ENTFALLEN` |
| **Flavors, `deferred`, Symboltabellen** | Android/Web-Flavors, Lazy Loading und JSON-Assets umgesetzt | iOS-Schemes (macOS/Xcode) |
| **`src/symbols.dart`** | von JSON-Assets abgelöst, ungenutzt | bei nächster Berührung entfernen |
| **Kommentare in Tool-/Serverdateien** | Stilrunde; Kern ist bereits gut erklärt | bei nächster Berührung nachziehen |

## 3. Nicht bestätigt / überholt

- **„Kein generischer Smoke je Tool“** – existiert seit dem Testkonzept: `ValueVariant` über alle
  8 Tools in `app_test.dart`.
- **„Texte noch zentral“** – Tool-Texte liegen als `l10n/en.arb` im Ordner; nur Rahmen-Texte sind
  eine dokumentierte Prototyp-Abweichung.
- **„Titel zusammengesetzt“** – in der Sitzung behoben; die Regel L10N-002 gilt.

## 4. Prüfstand nach den Maßnahmen

```
Kern 32 Tests · Server 13 · App 27 · flutter analyze sauber
Generator: 8 Tools, 1 Format, 48 Texte, 0 Symboltabellen (Assets)
Handbuch: Build + check.py grün
```

## 5. Empfehlung

Tabs, Tool-Vertrag, Lazy Loading, Asset-Tabellen und Web-Flavors sind umgesetzt; offen sind nur
iOS-Schemes (macOS/Xcode) und redaktioneller Feinschliff. Alles andere läuft bei Berührung mit. Die Abweichungstabelle im Prototyp-README verhindert, dass „ungeprüft“ als „fertig“
gelesen wird.
