# ADR-0012: Koordinateneingabe und -formate

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Vorschlag   Klasse: C   Datum: 2026-12-01
Betrifft: U7, T4

## Entscheidung

Jedes Format ist eine **Definition** in seinem Ordner: `CoordinateFormat` mit `id`, Parser
(String → `Coordinate`), Formatter (`Coordinate` → String), Eingabe-Deskriptor, Erkennungsmuster für
die Auto-Erkennung, Genauigkeit und Beispielen. Parser/Formatter sind reines Dart im Kern; die
Eingabe-Widgets liegen im `ui_kit`. Die Registry der Formate wird generiert, nicht als `part`-Kette
gepflegt. `GcwCoordinateInput` rendert den Deskriptor; die Karte konsumiert `Coordinate`-Werte.

## Kontext

Bestand: 30 Formate als `part` der einen Datei `gcw_coords.dart` (37 `part`-Zeilen), zentrale Liste
`allCoordinateWidgetInfos`, Format-Enum, Auto-Erkennung im Paste-Button. Neues Format = zentrale
Dateien ändern (T4/U7). Parsing und UI sind vermischt; Tests je Format fehlen.

## Optionen

| Option | Deckt IDs ab | Wartbarkeit | Abhängigkeiten | Migration | Web/Performance |
|---|---|---|---|---|---|
| 1. `part`-Kette + zentrale Liste (Status quo) | T4/U7 nein | eine Riesendatei | keine | keine | unverändert |
| 2. **Definition je Format + generierte Registry** | T4, U7 | ein Ordner je Format | keine | 30 Formate | gleich |
| 3. Ein universeller Parser | T4 nein | falsch für Sonderformate | keine | hoch | gleich |

## Begründung

Option 2 macht das Format zu einer Einheit aus Logik, UI-Deskriptor und Tests. Die Auto-Erkennung
nutzt die Erkennungsmuster der Definitionen (priorisiert), nicht eine zweite Liste. Option 3 ist für
Formate wie Reverse Wherigo, MapCode oder SwissGridPlus nicht tragfähig.

## Konsequenzen und Risiken

- **30 Format-Ordner** statt einer Datei; jeder mit Parser-, Formatter- und Roundtrip-Test.
- **Auto-Erkennung** kann mehrdeutig sein (z. B. kurze Zahlen): Priorität und Konfidenz sind Teil der
  Definition; die UI zeigt die erkannten Formate zur Auswahl.
- **Sonderformate** (Reverse Wherigo, MapCode) bleiben eigene Logik, keine Sonderfälle im Rahmen.
- **Karte** erhält nur `Coordinate`, keine Formatabhängigkeit (ADR-0013).

## Umkehrbarkeit / Überprüfen, wenn

Hoch: Format-Definitionen sind additiv; die generierte Registry kann jederzeit durch eine Liste
ersetzt werden. Überprüfen, wenn ein Format ohne UI-Deskriptor nicht abbildbar ist (dann CustomBody).

## Annahmen

A-04 (mehrere Dateien je Tool), Q-08 (Prototyp zeigt ein Koordinatenformat). Keine neuen Annahmen.
