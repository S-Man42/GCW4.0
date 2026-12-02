# ADR-0041: Korrekturen aus Review Runde 3 (strenge Eingaben, Tab-IDs, Mitgliederdaten, material_ui)
Status: Vorschlag   Klasse: C   Datum: 2026-12-01
Betrifft: T4, U3, Q1, Q4, P2, U1 · Ergänzt: ADR-0038, ADR-0039, ADR-0036, ADR-0011, ADR-0040

Hinweis: KI-unterstützter Entwurf, nicht reviewt

## Entscheidung
Sechs Korrekturen gelten für Zielbild und Prototyp:

| Nr. | Entscheidung | Regel |
|---|---|---|
| 1 | Ein Tab wird über seine **ID** adressiert, nie über den Listenindex. Rückrufe eines entfernten Tabs sind wirkungslos. | STATE-033 |
| 2 | Erweiterungspunkte mit Funktionen (Multitool-Decoder, Familienmitglieder) haben **eine** Datendatei `members_data.dart` (ID, Textschlüssel). Definition und Funktionsdatei lesen beide daraus. Ein Test hält Daten, Funktionen und Texte deckungsgleich. | EXT-037 |
| 3 | `ToolEntry.runValues` nimmt nur die Schlüssel aus `acceptedKeys` an (aus dem Body abgeleitet). Unbekannte Schlüssel, Kommazahlen für ganzzahlige Felder und unbekannte Mitglieder/Decoder sind Eingabefehler (`422`), nie still ignoriert oder abgeschnitten. | TOOL-041 |
| 4 | Ein unbekanntes Tool beim Laden ist `UnknownToolException` (eigener `Exception`-Typ), kein `StateError`. | TOOL-042 |
| 5 | Das OpenAPI-Dokument beschreibt Eingabe (`additionalProperties: false`, `required`, Enums), Ausgabe (`ToolOutput` als `oneOf`), Fehler (`400/422/504` als problem+json) und Jobs. | BUILD-026 |
| 6 | Die App importiert `package:material_ui/material_ui.dart` (pub.dev, Herausgeber flutter.dev). `deprecated_member_use` wird nicht unterdrückt. Die Feld-Renderer wählen per `switch` über die sealed `FieldKind`. | DEP-018, UIX-KIT-015 |

## Kontext
Der externe Review Runde 3 (`review/review-extern-r3.md`) hat einen reproduzierbaren Datenverlust
(Tab schließen überschreibt den Nachbarn), eine zurückgekehrte Doppelpflege (Decoder und Folgen in
zwei Listen), stille Eingabe-Koerzierung am Server und eine falsche Begründung zu `material_ui`
belegt. Die Behauptung „`material_ui` existiert in Flutter 3.50.0 nicht“ beruhte auf der falschen
URI `package:flutter/material_ui.dart`. Das Paket heißt `package:material_ui` und ist auf pub.dev
veröffentlicht (Quelle: <https://pub.dev/packages/material_ui>, abgerufen 2026-12-01).

## Optionen
| Option | Deckt IDs | Wartbarkeit | Abhängigkeiten | Migration | Web |
|---|---|---|---|---|---|
| **A: Korrekturen wie oben** | T4, U3, Q1, P2, Q4 | eine Quelle je Erweiterungspunkt, Compiler prüft Renderer | +`material_ui` (flutter.dev) | Mechanisch: Importtausch, `members_data.dart` je Familie | Definition bleibt logikfrei |
| B: Mitglieder in Definition, Funktionen per Generator | T4 | keine zweite Datei, aber Generator muss Funktionen zuordnen | keine | Generator-Ausbau | gleich |
| C: Status quo, nur dokumentieren | – | Datenverlust bleibt | keine | keine | gleich |

## Begründung
A behebt die Ursachen statt Symptome und kommt ohne neue Werkzeuge aus. Option B wäre eleganter,
verschiebt die Zuordnung ID → Funktion aber in Generator-„Magie“ (5.1 Nr. 2). Die zweite Datei in A
kostet eine Zeile je Mitglied; der Konsistenztest macht vergessene Seiten sofort sichtbar.
`material_ui` stammt von flutter.dev (Q4-Checkliste: Organisation, BSD-3, alle Plattformen) und ist
der offizielle Nachfolger von `package:flutter/material.dart`; die UI-Spezifikation verlangt es (R1).

## Konsequenzen und Risiken
- Clients müssen exakt die Schlüssel aus `acceptedKeys` senden. Die App tut das (`ToolPage._values`).
  Deeplinks mit unbekannten Parametern lösen beim Ausführen einen Fehler aus, nicht beim Öffnen.
- `material_ui` ist eine direkte Abhängigkeit von `gcw_app` mit Caret-Constraint und Lock (ADR-0027).
- Je Familie und je Multitool-artiger Sammlung gibt es eine Datei mehr (`members_data.dart`).

## Umkehrbarkeit / Überprüfen, wenn
Gut umkehrbar. Überprüfen, wenn der Generator Mitglieder ohnehin einsammelt (dann Option B) oder
`material_ui` die Plattform-Abdeckung ändert.

## Annahmen (→ `refactoring/arc/offene-fragen.md`)
- A-23: Strenge Schlüssel gelten auch für Deeplinks; ein Link mit Tippfehler zeigt den Fehler im Tool.
