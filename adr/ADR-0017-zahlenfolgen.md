# ADR-0017: Zahlenfolgen als Familie

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Vorschlag   Klasse: C   Datum: 2026-12-01
Betrifft: T4, U7

## Entscheidung

Eine Zahlenfolge ist **ein Datensatz** plus Logikklasse: `NumberSequenceDefinition` mit `id`,
Anzeigename/Textschlüssel, Logik (Generator/Prüfer), Grenzen (`maxIndex`, `maxDigits`), Beispielen und
Suchbegriffen. Der Generator erzeugt daraus automatisch die fünf Werkzeuge (n-te Zahl, Vorkommen,
Bereich, Ziffern, Prüfen) und die Auswahlgruppe. Neue Folge = eine Definition + eine Logikklasse.

## Kontext

Bestand: 37 `NumberSequencesMode`-Werte, zentrale `NUMBERSEQUENCES`-Map, fünf Widget-Klassen je Folge
(185 Klassen), je Folge eine Selector-Liste, 222 Registry-Einträge und Einträge in
`NumberSequenceSelection`. Neue Folge = Änderungen an ~8 Stellen (T4-Kernkritik).

## Optionen

| Option | Deckt IDs ab | Wartbarkeit | Abhängigkeiten | Migration | Web/Performance |
|---|---|---|---|---|---|
| 1. Enum/Map/Widgets je Folge (Status quo) | T4 nein | 8 Stellen je Folge | keine | keine | unverändert |
| 2. **Definition + generierte Familien** | T4 | eine Stelle je Folge | Generator (ADR-0003) | 37 Folgen | gleich |
| 3. Ein einziges generisches Tool | T4 teilweise | einfach, aber fünf Einstiege fehlen | keine | hoch | gleich |

## Begründung

Option 2 erhält die fünf sinnvollen Einstiege (die Nutzer suchen „n-te Fibonacci-Zahl" oder
„kommt 123 in Pi vor") und entfernt die zentrale Registrierung. Option 3 würde die Auffindbarkeit
verschlechtern und die UI-Spec-Familien (fünf Familien × 37 Mitglieder) brechen.

## Konsequenzen und Risiken

- **Generator** erzeugt Definitionen für fünf Familien aus einer Quelle; Reihenfolge über `order`.
- **Grenzen** (`maxIndex`, `maxDigits`) sind Teil der Definition, nicht im Widget hartcodiert.
- **Große Daten** (Primzahlen 7 MB) bleiben Datenassets/Logik im Kern; Lazy Loading je Familie.
- **Tests** laufen parameterisiert über alle Mitglieder (erstes/letztes Element, ungültiger Index).
- **Texte** je Folge (Titel, Beispiel) kommen aus dem Tool-Fragment (ADR-0008).

## Umkehrbarkeit / Überprüfen, wenn

Hoch: Die generierten Definitionen sind Artefakte; die Quelle bleibt die Definition. Überprüfen, wenn
eine Folge eine völlig andere UI braucht (dann Ausnahme, nicht Familie).

## Annahmen

Q-08 (Prototyp zeigt n-te Zahl/Vorkommen), A-04. Keine neuen Annahmen.
