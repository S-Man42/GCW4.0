# ADR-0008: i18n und Suche

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Vorschlag   Klasse: C   Datum: 2026-12-01
Betrifft: U5, T1

Nachtrag (Runde 4.1): Die Textmechanik wird durch ADR-0019 ersetzt (reiner Dart-Katalog statt `gen-l10n` im Kern).
Nachtrag (Runde 4.5): Die Mehrsprachigkeit bleibt; es gilt ADR-0032 (aktuelle Locale + Englisch, Rest auf Bedarf).

## Entscheidung

**Texte:** Jedes Tool hat `l10n/en.arb` im Tool-Ordner; übergreifende Texte liegen in
`core/l10n/common_en.arb`. Ein Generator führt beide zu `app_en.arb` zusammen (Crowdin-Quelle);
`gen-l10n` erzeugt typisierte Zugriffe (`l.toolRot13Title`). Übersetzte Locales bleiben zentral
(`app_<locale>.arb`, Crowdin-Ausgabe). Schlüssel sind statisch, präfixiert (`tool<Id>…`), nie zur
Laufzeit zusammengesetzt; Platzhalter über ARB/ICU, nicht `%s`. Ein fehlender Schlüssel in `en` ist
ein Build-/Testfehler; fehlt er in einer Übersetzung, fällt er je Schlüssel auf Englisch zurück (D1),
nie auf `''`.

**Suche:** Suchbegriffe stehen in der Definition (`keywords`) und werden zusammen mit Titel,
Beschreibung und Synonymen vom Generator in einen **Index zur Build-Zeit** geschrieben. Die Suche
läuft über diesen Index (diakritikfrei, tokenisiert), nicht über separate Suchdateien und nicht über
`i18n(context)`.

## Kontext

Bestand: 8.359 Schlüssel, 23 Sprachdateien (17 aktive Locales), 3.697 `i18n(context, …)`-Aufrufe,
zusammengesetzte Schlüssel (`tool.id + '_title'`, `'symboltables_' + key + '_' + bild`), fehlend → `''`.
Suche: 24 separate JSON-Dateien, `searchKeys` je Registry-Eintrag, Startindex per Substring. Das
verletzt U5 (kein Context-Ballast, statisch auffindbar, einfacher) und T1 (zentrale Dateien).

## Optionen

| Option | Deckt IDs ab | Wartbarkeit | Abhängigkeiten | Migration | Web/Performance |
|---|---|---|---|---|---|
| 1. JSON-Maps + `i18n(context)` (Status quo) | U5/T1 nein | unsichtbare Schlüssel, `''` | keine | keine | linear, aber groß |
| 2. **ARB je Tool + Commons, Generator, `gen-l10n`** | U5, T1 | typisiert, eine Quelle | `intl`, `gen-l10n` | Texte aufteilen | Bundle je Locale |
| 3. Nur zentrale `app_en.arb` (UI-Spec ARC-68) | U5 teilweise, T1 nein | einfach, aber 8k-Datei | wie 2 | keine | wie 2 |

## Begründung

Option 2 ist die einzige, die T1 (Quelle im Tool-Ordner) und U5 (statische, typisierte Schlüssel)
gleichzeitig erfüllt. Der Generator hält Crowdin bei einer Datei; Übersetzer sehen weiterhin nur
`app_en.arb`. Option 3 würde jedes neue Tool eine zentrale 8k-Datei ändern lassen. Die Suchbegriffe
gehören zum Tool (T4/T1) und werden zur Build-Zeit indexiert; das entfernt die 24 Suchdateien und den
Startaufwand.

## Konsequenzen und Risiken

- **Build-Schritt**: `dart run tool/gen.dart text` (ADR-0019); ein Drift-Test erzwingt die Aktualität.
  Ohne Schritt schlägt der Test fehl, nicht die Laufzeit.
- **Crowdin**: Upload der gemergten `app_en.arb`; Download der Locale-Dateien. Übersetzer ändern
  keine Tool-Ordner.
- **Schlüsselprüfung**: Kollision (gleicher Schlüssel, anderer Text) bricht den Build; doppelte
  gleiche Texte sind zu vermeiden (Common).
- **Datenschlüssel** (D21: Elemente, Farben, Wetter, UIC …) werden als generierte Tabellen aus
  Datenfragmenten erzeugt, nicht von Hand in ARB gepflegt.
- **Inaktive Locales**: 6 vorhandene Dateien ohne `SUPPORTED_LOCALES`-Eintrag werden nicht gebündelt;
  ob sie im Repo bleiben, entscheidet die Migration (A-07).

## Umkehrbarkeit / Überprüfen, wenn

Hoch: ARB ist Standard; der Generator ist ein Skript. Überprüfen, wenn `gen-l10n` mit Fragmenten
bzw. ICU-Platzhaltern nicht sauber zusammenspielt oder wenn die merged Datei für Crowdin zu groß wird.

## Annahmen

A-07 (17 aktive Locales; 6 inaktive Dateien), Q-04 (Fragment + Commons), R4 (Crowdin). Keine neuen
Annahmen.
