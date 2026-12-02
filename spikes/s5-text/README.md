# S-5 · Reiner Dart-Textkatalog

Status: ausgeführt (2026-12-01) · Ergebnis: **bestanden**

## Frage

Kann ein Generator aus ARB-Dateien einen reinen Dart-Katalog erzeugen, der in App und Server
Platzhalter, Fallback und Plural abbildet – ohne Flutter?

## Aufbau

Zwei ARB-Dateien (`en`, `de`), ein Generator, ein `TextCatalog` mit `lookup`, `format`, `plural`.
Prüfprogramm ohne Flutter.

## Ergebnis

- `tool/gen_text.dart`: 2 Locales, Katalog erzeugt.
- `bin/check.dart`: `text-catalog-ok`.
- Geprüft: `Hello {name}` / `Hallo {name}`, fehlender Schlüssel in `de` fällt auf `en` zurück,
  fehlender Schlüssel liefert `null`, Plural `_one`/`_other` in beiden Sprachen.

## Entscheidung

ADR-0019 bestätigt. `gen-l10n` bleibt aus dem Kern; der Katalog ist die gemeinsame Textquelle für
App und Server. Volles ICU ist nicht nötig; bei Bedarf später `intl`-MessageFormat.
