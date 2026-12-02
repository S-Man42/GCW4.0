# ADR-0019: Textkatalog für Kern und Server (ersetzt gen-l10n im Kern)

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Vorschlag   Klasse: C   Datum: 2026-12-01
Betrifft: U5, T1, P2
Ersetzt teilweise: ADR-0008

## Entscheidung

Texte werden aus den ARB-Quellen von einem **eigenen Generator** in einen **reinen Dart-Katalog**
übersetzt: Der Modus `text` von `tool/gen.dart` erzeugt
`packages/gcw_core/lib/core/l10n/generated/text_catalog.g.dart` mit

```dart
final class TextCatalog {
  String? lookup(String key);                 // null = fehlt
  String format(String key, Map<String,Object?> params);
  String plural(String oneKey, String otherKey, int count);
}
```

Die App kapselt den Katalog in einem `LocalizationsDelegate`; der Server nutzt denselben Katalog mit
`Accept-Language`. **`gen-l10n` entfällt**; `flutter_localizations` bleibt nur für Material-Widgets.

## Kontext

`gen-l10n` erzeugt Flutter-Code (`package:flutter/…`) und bietet keinen Lookup per Schlüssel. Der Kern
darf kein Flutter importieren (ARC-002), der Server braucht Texte nach Sprache. Der bisherige Entwurf
(ADR-0008) war damit nicht baubar (Review B1).

## Optionen

| Option | Deckt IDs ab | Wartbarkeit | Abhängigkeiten | Migration | Web/Performance |
|---|---|---|---|---|---|
| 1. `gen-l10n` im Kern (bisher) | U5/P2 nein | Flutter im Kern | Flutter | – | – |
| 2. **Eigener ARB→Dart-Katalog** | U5, P2, T1 | ein Generator, ein Format | keine (nur `dart`) | Texte bleiben ARB | klein |
| 3. Nur statische Schlüssel, keine Texte im Kern | U5 teilweise | Server ohne Texte | – | – | – |

## Begründung

ARB bleibt das Austauschformat zu Crowdin; der Generator liest dieselben Dateien und erzeugt reinen
Dart-Code. Damit haben App, Suche, Fehlertexte und Server **eine** Quelle. Option 3 würde den Server
stumm machen; Option 1 ist technisch unmöglich.

## Konsequenzen und Risiken

- **Platzhalter:** `{name}` wird unterstützt; **Plural** über explizite Schlüssel (`…_one`, `…_other`)
  und `plural()`, nicht über volles ICU. Reicht das nicht, wird `intl`-`MessageFormat` später ergänzt
  (neuer ADR), ohne die Schlüssel zu ändern.
- **Fehlender Schlüssel in `en`** bricht den Build; fehlt er in einer Übersetzung, greift `en`.
- **Suchbegriffe** sind ARB-Schlüssel (nicht Dart-Strings) und werden je Locale in den Index
  aufgelöst (behebt den D20-Konflikt).
- **Aktive Locales** werden aus den vorhandenen `app_<locale>.arb` abgeleitet, nicht aus einer
  handgepflegten Liste.
- **Crowdin:** Upload weiterhin `app_en.arb` (gemergt), Download `app_<locale>.arb`; Übersetzer
  ändern keine Tool-Ordner.
- **Tests:** Katalogvollständigkeit, Fallback, Platzhalter, Plural.

## Umkehrbarkeit / Überprüfen, wenn

Hoch: Der Katalog ist generiert; ein Wechsel zurück zu `gen-l10n` wäre nur für die App möglich, nicht
für den Server. Überprüfen, wenn Plural/ICU oder Datumsformate gebraucht werden (dann `intl`).

## Spikergebnis

S-5 (2026-12-01): ARB→Dart-Katalog mit Platzhalter, Fallback und Plural bestanden
(`text-catalog-ok`).

## Nachtrag Runde 4.4 (Voll-Review)

Der Katalog wird **je Locale** erzeugt (`text_catalog_<locale>.g.dart`) und im Web `deferred` geladen;
alle 23 Sprachen im Startbundle sind unzulässig (L10N-018). Die Kern-API bleibt `lookup`/`format`.

## Nachtrag Runde 4.5 (Mehrsprachigkeit)

**Präzisiert durch ADR-0032:** Es bleibt bei 17 Locales; gestartet werden aktuelle Locale + Englisch,
weitere Sprachen werden bei Bedarf geladen. Die Locale-Teile von L10N-008/009/010/016/018 gelten
wieder.

## Annahmen

A-07 (aktive Locales), Q-04 (Fragmente + Commons). Review B1.
