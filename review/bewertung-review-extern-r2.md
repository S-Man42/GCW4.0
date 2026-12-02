# Bewertung Review Runde 2 (`review-extern-r2.md`)

Status: Arbeitsdokument · Datum: 2026-12-01 · Betrifft: alle

Der R2-Review ist **überwiegend zutreffend**. Die P0-Punkte sind abgearbeitet, die P1-Punkte
größtenteils; die P2-Punkte bleiben bewusst offen. Der Reviewer hat außerdem die falsche
R1-Behauptung zum fehlenden Smoke-Test korrigiert – das war fair und richtig.

## 1. P0 – erledigt

| Befund | Maßnahme | Beleg |
|---|---|---|
| N1 Pipeline/Format | 82 Dateien formatiert; `dart format --set-exit-if-changed` mit expliziten Pfaden; Android-Stage (`--flavor normal`) ergänzt | `.woodpecker.yml`, `dart format` exit 0 |
| N3 ADR-0040 nicht durchgezogen | TOOL-010, spec/14, Handbuch 90/15/20/50/58/85/88, HOWTO, ADR-0003/0021/0023 angepasst; Setup-Skript `prototype/tool/setup.ps1\|.sh`; CI erzeugt statt prüft | `spec/*`, `handbuch/src/*`, `tool/setup.*` |
| N5 stille Defaults | UI sendet bei ungültiger Zahl den Rohwert (Tool.parse → Fehler); `runValues` lehnt falschen Modus-Typ ab; fehlendes Asset meldet `error_symbol_asset` statt „nicht gefunden“ | `tool_page.dart`, `tool.dart`, `flag_lookup/run.dart` |
| N4 Definitionen nicht logikfrei | Multitool-Optionen und Familien-Mitglieder sind reine Daten; Funktionen liegen in `members.dart`; Architekturtest prüft Importe | `definition.dart`, `architecture_test.dart` |

## 2. P1 – erledigt oder begründet

| Befund | Stand |
|---|---|
| N2 Deprecation | Befristet dokumentiert **mit Beleg**: `package:flutter/material_ui.dart` existiert in Flutter 3.50.0 nicht (URI-Test). `analysis_options.yaml` begründet das Ignorieren; Zielbild bleibt `material_ui`. |
| N6 Tabs | Sensible Felder werden aus Snapshots entfernt; beim Tippen wird nur der geänderte Tab geschrieben; Vorschau wird als `v1/tabs/preview` gespeichert und beim Start fortgesetzt, wenn keine Tabs offen sind. |
| N7 Server | `_validate` entfernt; `Tool.parse` ist die einzige Validierung, Fehler kommen als `error_field_type` mit 422 problem+json. |
| N3 Deferred | `inMemory()` aus `lib/` in `test/support/test_services.dart` verlagert; Produktions-App referenziert die eager Registry nicht mehr. Summary-Registry lädt nur das geöffnete Modul. |
| N10 Tests | Neuer Test „Symboltabelle lädt aus dem Asset“ (UI) und Architekturtest „definition.dart bleibt logikfrei“. |
| Dokumentation | ToolSummary/`tool_summaries`/`loadTool` in TOOL-031/TOOL-040/BUILD-017; Zählungen, Testzahlen, Tabs-Aussagen, „(Plan)“-Reste korrigiert; `check.py` meldet jetzt Hashes, Links und Struktur. |
| N1/N8 Assets | JSON-Tabelle im App-Asset, `AssetSource`, Server mit `GCW_ASSET_ROOT`; `definition.dart`-Daten sind frei von Logik. Ordner mit `config.file`/ZIP/Logo bleibt Zielbild. |

## 3. P2 – erledigt oder begründet

- **ToolPage/TabHost zerlegen:** erledigt f?r den Tab-Zustand (`src/tabs_controller.dart`, STATE-032)
  und die Feldarten (`src/fields/field_renderer.dart`, UIX-KIT-015); Tests:
  `tabs_controller_test.dart` (7), `field_renderer_test.dart` (2). Die Tool-Seite selbst bleibt
  eine Datei; ein weiterer Schnitt bringt derzeit keinen Nutzen.
- **Mutationsprobe**: nicht eingef?hrt (kein Mutationswerkzeug im Budget); ersetzt durch
  gezielte Tests f?r Persistenz, Anzeige-Grenzen und Renderer-Abdeckung.
- **ADR-Verdichtung**: Index und Kernentscheidungen liegen vor; das Zusammenfalten der 40 ADRs ist
  Redaktionsarbeit und würde die Entscheidungsgeschichte zerstören.
- **iOS-Schemes, Logo je Flavor**: brauchen macOS/Xcode bzw. Asset-Arbeit.
- **Server-Schema/OpenAPI:** `GET /openapi.json` erzeugt Pfade und Feld-Schemas aus den exponierten
  Definitionen; ein vollständiges Schema je Tool bleibt Ausbau.

## 4. Prüfstand

```
Kern 32 Tests · Server 14 · App 40 · flutter analyze sauber
Generator: 8 Tools, 1 Format, 48 Texte, 0 Symboltabellen (Assets)
Format: 83 Dateien, 0 Abweichungen
Handbuch: Build + check.py (Hashes, Links, Struktur) grün
```

## 5. Empfehlung

Vor der nächsten Runde: **ToolPage/TabHost zerlegen** und **Server-Schema** entscheiden. Alles
andere ist bei Berührung mitzuziehen; die Architektur trägt die 800+ Tools.
