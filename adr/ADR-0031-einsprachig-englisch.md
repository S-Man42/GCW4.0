# ADR-0031: Einsprachig Englisch

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Vorschlag – **ersetzt durch ADR-0032** (Missverständnis: „eine Sprache“ betraf den Ladeumfang, nicht das Produkt) · Datum: 2026-12-01
Betrifft: U5, P4
Ersetzt teilweise: ADR-0008, ADR-0019

## Entscheidung

GC Wizard 4.0 wird **einsprachig Englisch**:

- Nur `l10n/en.arb` je Tool/Common ist Quelle; der Generator erzeugt **einen** `TextCatalog`
  (Schlüssel → englischer Text).
- Keine Locale-Map, kein Sprachwechsel, kein `Accept-Language`, kein `gen-l10n`, keine
  Übersetzungs-Bundles.
- UI, Fehlertexte und Server antworten Englisch.
- Die 17 aktiven Locales, `app_<locale>.arb`, Crowdin und der Sprachwahl-Dialog entfallen.
- Die UI-Spezifikation D1/R4/THM (Mehrsprachigkeit) wird an dieser Stelle **bewusst überstimmt**.

## Kontext

Der Maintainer will den Aufwand minimieren. Mehrsprachigkeit kostet: 23 Dateien, 8.359 Schlüssel,
Crowdin-Prozess, Fallback, Locale-Nachladen, Tests. Eine Sprache spart 12,3 MB im Web-Start und
entfernt eine ganze Fehlerklasse. Die UI-Spec fordert Mehrsprachigkeit; das ist eine Produktentscheidung,
keine technische Notwendigkeit.

## Optionen

| Option | Deckt IDs ab | Wartbarkeit | Abhängigkeiten | Migration | Web/Performance |
|---|---|---|---|---|---|
| 1. 17 Sprachen (bisher) | U5, D1 | aufwändig | Crowdin | – | 12,3 MB |
| 2. **Nur Englisch** | U5 (ohne Übersetzung) | minimal | keine | Texte bleiben | klein |
| 3. Aktuell + Englisch, Rest deferred | U5 | mittel | Crowdin | – | klein |

## Begründung

Option 2 ist die einfachste Lösung und erfüllt den Wunsch nach minimalem Aufwand. Sie ist umkehrbar:
Wenn später Mehrsprachigkeit gewünscht ist, wird sie über einen neuen ADR mit dem dann gültigen
Katalogmodell wieder eingeführt (die englischen Schlüssel bleiben stabil).

## Konsequenzen und Risiken

- **Produktverlust:** Nicht-englische Nutzer sehen Englisch; die UI-Spec und D1 sind verletzt.
- **Crowdin** entfällt; die 23 Dateien werden nicht mehr gebündelt.
- **U5** bleibt für statische Schlüssel/Suche erfüllt, der Teil „Crowdin bleibt“ ist **begründet
  verworfen** (Q-18).
- **Server** ist Englisch; kein `Accept-Language`.
- **Prototyp** hat nur eine Sprache (die frühere „zwei Sprachen“-Anforderung entfällt).
- **Tests** prüfen Katalogvollständigkeit, Platzhalter, Plural; keine Locale-Fälle.

## Umkehrbarkeit / Überprüfen, wenn

Hoch: Die Schlüssel bleiben; eine spätere Locale-Schicht ist additiv. Überprüfen, wenn internationale
Nutzer oder Stores Mehrsprachigkeit verlangen.

## Annahmen

Q-18 (nur Englisch), A-07/A-15 entfallen. Review M6 (Textkatalog) wird durch die Entscheidung
gegenstandslos.
