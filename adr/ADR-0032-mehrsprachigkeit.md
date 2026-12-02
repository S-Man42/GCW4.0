# ADR-0032: Mehrsprachigkeit – aktuelle Locale + Englisch, Rest auf Bedarf

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Vorschlag   Klasse: C   Datum: 2026-12-01
Betrifft: U5, P4

Ersetzt: ADR-0031 (Missverständnis: „eine Sprache“ betraf den Ladeumfang, nicht das Produkt).

## Entscheidung

Die Mehrsprachigkeit bleibt:

- 17 aktive Locales, Crowdin, `app_<locale>.arb` bleiben.
- Beim Start werden **die aktuelle Locale und Englisch** als Fallback geladen.
- Weitere Sprachen werden **bei Bedarf** (Sprachwechsel) als eigener Katalog `deferred` geladen.
- Der Server nutzt `Accept-Language` und fällt je Schlüssel auf Englisch zurück.
- Es gibt **keinen** Startbundle mit allen 17 Sprachen (12,3 MB).
- Fehlt ein Schlüssel in `en`, bricht der Build; fehlt er in einer Übersetzung, greift Englisch.

## Kontext

Der vorherige ADR-0031 hatte „eine Sprache reicht“ als Produktentscheidung gelesen und die 17 Locales
gestrichen. Das war ein Missverständnis: Gemeint war, pro Laufzeit nur eine Sprache zu laden, nicht
die Übersetzungen abzuschaffen. Die UI-Spec (D1/R4/THM) und U5 verlangen Crowdin und Fallback.

## Optionen

| Option | Deckt IDs ab | Wartbarkeit | Abhängigkeiten | Migration | Web/Performance |
|---|---|---|---|---|---|
| 1. Alle 17 Sprachen im Start | U5 | einfach, aber groß | Crowdin | – | 12,3 MB |
| 2. **Aktuell + Englisch, Rest deferred** | U5, P4 | ein Katalog je Locale | Crowdin | – | klein |
| 3. Nur Englisch | U5 nein | minimal | – | – | klein |

## Begründung

Option 2 erfüllt D1/U5 und hält den Web-Start klein. Der Sprachwechsel lädt genau eine Datei nach;
Englisch ist immer vorhanden. Option 3 wurde verworfen, weil sie sichtbares Produktverhalten ohne
Notwendigkeit streicht.

## Konsequenzen und Risiken

- **Katalog:** `text_catalog_<locale>.g.dart` je Sprache; `lookup`/`format` mit Locale und
  Englisch-Fallback.
- **Start:** aktuelle Locale + Englisch; andere Sprachen erst beim Wechsel.
- **Sprachwahl:** App und Web haben eine manuelle Sprachwahl in den Einstellungen; die Wahl wird
  persistiert.
- **Tests:** UI-Tests laufen auf Englisch; Logiktests kennen keine Locale/Localizations.
- **Server:** `Accept-Language`, Fallback Englisch; keine Übersetzung der Ergebnisdaten.
- **Crowdin:** bleibt; Übersetzer ändern keine Tool-Ordner.
- **Tests:** Fallback, fehlende Übersetzung, Deferred-Laden, Sprachwechsel.

## Umkehrbarkeit / Überprüfen, wenn

Hoch: Locale-Schicht ist additiv; ein Wechsel auf „nur Englisch“ wäre ein neuer ADR.

## Annahmen

Q-19 (Mehrsprachigkeit), A-07/A-15 bleiben gültig. ADR-0031 ist ersetzt.
