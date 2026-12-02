# ADR-0018: Multitool-Einträge

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Vorschlag   Klasse: C   Datum: 2026-12-01
Betrifft: T4

## Entscheidung

Ein Multitool-Eintrag ist eine **Deklaration im Tool-Ordner** des Decoders:
`MultiToolMember` mit `id`, Name/Textschlüssel, Dekodierfunktion, `requiresKey`/`optionalKey`,
Optionsschema (Name, Typ, Default, Wertebereich), Beispiel und Sortierschlüssel. Der Generator sammelt
alle Deklarationen; die Multitool-UI baut Auswahl und Konfiguration daraus. Persistenz (gewählte
Decoder, Optionen, Reihenfolge) ist typisiert (ADR-0004). Es gibt **keine** zentrale Liste.

## Kontext

Bestand: 50 `md_tool_*.dart`-Adapter, zentrale Konstante `_mdtToolsRegistry`, eigenes
Persistenzmodell (`MultiDecoderToolEntity`), Konfigurations-UI und ein Pref-Schlüssel. Ein neuer
Eintrag braucht Adapterdatei **und** zentrale Liste; Optionen sind untypisierte Maps.

## Optionen

| Option | Deckt IDs ab | Wartbarkeit | Abhängigkeiten | Migration | Web/Performance |
|---|---|---|---|---|---|
| 1. Adapter + zentrale Liste (Status quo) | T4 nein | zwei Stellen, untypisiert | keine | keine | unverändert |
| 2. **Deklaration im Tool-Ordner + Generator** | T4 | eine Stelle, typisiert | Generator | 50 Einträge | gleich |
| 3. Je Decoder ein eigenes Paket | T4 | stark isoliert, aber 50 Pakete | Workspace | hoch | unklar |

## Begründung

Option 2 macht den Eintrag zum Teil des Tools, das ihn implementiert: Wer den Decoder ändert, ändert
seine Deklaration. Das Optionsschema ersetzt die untypisierten Maps und erlaubt Validierung sowie
Server-Schema (ADR-0010). Option 3 ist für 50 kleine Einträge zu schwer.

## Konsequenzen und Risiken

- **Optionsschema** muss die bestehenden Optionen abbilden (Schalter, Zahl, Text, Auswahl); fehlende
  Typen werden ergänzt, nicht als `dynamic` weitergereicht.
- **Reine Dekodierfunktionen** liegen im Kern. Decoder, die Flutter brauchen (z. B. Koordinaten- oder
  Segmentanzeige-Rendering), sind Ausnahmen mit `CustomBody`-Renderer in der App; ihre Deklaration
  bleibt im Tool-Ordner.
- **Reihenfolge** im Multitool ist explizit (`sortKey`), nicht Registry-Reihenfolge.
- **Persistenz** migriert `multidecoder_tools` in typisierte Records; unbekannte Decoder-IDs werden
  beim Laden verworfen und gemeldet (kein stilles Löschen).
- **Tests**: jeder Eintrag mit Beispieleingabe, Optionen, Fehlerfall; die Sammlung wird generiert.

## Umkehrbarkeit / Überprüfen, wenn

Hoch: Deklarationen sind additiv; die zentrale Liste kann als Rückfall generiert werden. Überprüfen,
wenn ein Decoder Optionen braucht, die das Schema nicht abbildet (dann Schema erweitern).

## Annahmen

A-04, Q-08 (Prototyp zeigt keinen Multitool-Eintrag). Keine neuen Annahmen.
