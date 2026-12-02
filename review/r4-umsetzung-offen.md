# Umsetzung R4: Abweichungen und Stand
Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: weitgehend erledigt · Datum: 2026-12-02 · Betrifft: alle

Beim Neuschreiben des Handbuchs aufgefallene Abweichungen und ihre Erledigung (Prototyp, Spezifikation,
Handbuch nachgezogen).

## Prototyp gegen Spezifikation

| Nr. | Thema | Erledigung | Regel |
|---|---|---|---|
| O-01 | Speicherschlüssel Verlauf/Nutzung | **behoben:** `v1/history/…`, `v1/usage/<toolId>` mit `{v, data}` | STATE-038 |
| O-02 | Verlaufsgrenze, kaputte Daten | **behoben:** 1.000 + 512 KiB, `fromJson` → `null` | STATE-010, ERR-004 |
| O-03 | Verlauf bei Pause | **behoben:** nur Tab-Snapshot | ui:ST-68 |
| O-04 | Tab-Auswahl per Position, Limit | **behoben:** `selectId`, Limit 20 mit Hinweis | STATE-033, STATE-016 |
| O-05 | Tab kopieren | **behoben:** Kopie hinter Original, Seite bleibt | ui:APP-139, STATE-037 |
| O-06 | Neustart | **behoben:** Startseite, Tabs geladen | ui:ST-113, STATE-036 |
| O-07 | Feldfehler bei Schalter/Segmenten/Mehrfachauswahl | **behoben:** `_withError` | UI-025 |
| O-08 | Feld-IDs ungeprüft | **behoben:** Test in `fields_test.dart` | TOOL-004 |
| O-09 | Untertyp ungeprüft | **behoben:** gegen `subtypes` | TOOL-039 |
| O-10 | Suchbegriffe als Wörter | **behoben:** ARB-Schlüssel `<id>.keywords` | L10N-012 |
| O-11 | Server-Variablen | **behoben:** `HOST`, `GCW_JOB_MAX`, `GCW_TIMEOUT_MS`, `GCW_LOG_LEVEL` | BUILD-013 |
| O-12 | Versionen, Lockdatei | **behoben:** Caret + Lock eingecheckt, `material_ui` exakt, `--enforce-lockfile` | DEP-003/004/016 |
| O-13 | relative Importe | **Spec angepasst:** innerhalb eines Pakets relativ | ARC-011 |
| O-14 | OpenAPI-Ausgabe handgeschrieben | **behoben:** eine Quelle in `json.dart` | BUILD-015 |
| O-15 | Asset-Ort `flags.json` | **behoben:** im Tool-Ordner, Generator schreibt den Asset-Block der Kern-`pubspec.yaml` | TOOL-014/015 |
| O-16 | feste Abstände, Farben | **behoben:** `GcwMetrics`, `GcwTokens`, `TextTheme`, Schriften | U6, THM-* |
| O-17 | Testfläche, Testablage | **Spec angepasst:** 360 dp breit; flache Ablage im Prototyp | TEST-009/013 |
| O-18 | Pipeline nie auf Codeberg gelaufen | **offen:** braucht Maintainer | CI |

## Dokumente untereinander

| Nr. | Erledigung |
|---|---|
| D-01 | STATE-034: Favoriten als Menge (ui:ST-121) |
| D-02 | ERR-020: Snackbar mit „Details“ (ui:ERR-38), Prototyp umgestellt |
| D-03 | NAV-015 nennt `tool_summaries.g.dart` |
| D-04 | NAV-019 verweist auf EXT-033/036 |
| D-05 | STATE-002/003 auf `ToolForm` |
| D-06 | Widget-Schlüssel `field:<id>` wie ui:FW-122 |
| D-07 | DELTA-034 (kein stiller Default aus Links) |
| D-08 | ARC-010 und ADR-0021 (Vermerk) angepasst |
| D-09 | ADR-0010 Vermerk „teilweise ersetzt“ |
| D-10 | ADR-0011 Vermerk „teilweise ersetzt durch ADR-0027“ |
| D-11 | CHK-003/005/011/016 aktualisiert |
| D-12 | EXT-013/022: `priority`/`exclusive`/typisierte Teile als Zielbild |
| D-13 | ERR-001: `final class AppException` |
| D-14 | TOOL-002: `allowTabs`, `menuItems` im Zielbild |
| D-15 | DELTA-035: Ort der Fachwidgets |

## Kleine Restpunkte

- Noto Sans liegt im Bestand nur als Regular vor; Fett wird synthetisiert, `OFL.txt` für Noto fehlt (THM-45).
- `GcwTokens.copyWith` deckt nur drei Felder ab; `monoStyle` wird noch nicht genutzt.

