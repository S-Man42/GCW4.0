# Review Runde 3: Architektur-Neubau GC Wizard 4.0

Hinweis: KI-unterstützter Review, nicht von Maintainern geprüft
Status: Vorschlag · Datum: 2026-12-01 · Betrifft: alle · Vorgänger: `review-extern.md`, `review-extern-r2.md`

## Gesamturteil
Die P0- und P1-Punkte aus Runde 2 sind überwiegend umgesetzt und laufen. Das gilt auch für einen frischen Checkout. Dabei sind vier neue Fehler entstanden, einer davon ein **Datenverlust beim Schließen eines Tabs**. Zwei Handbuch-Kapitel (12 und 15) sind kaputt, weil ein Codeblock nicht geschlossen ist, und der Prüfer meldet sie trotzdem als „ok“. Zwei früher behobene Punkte sind zurückgekehrt: die doppelte Pflege der Multitool-Decoder und die der Zahlenfolgen. Eine Begründung der Gegenseite ist nachweislich falsch (`material_ui`).

## 1. Was ich ausgeführt habe
| Prüfung | Ergebnis |
|---|---|
| `flutter analyze` im Workspace | sauber |
| `dart format --output=none --set-exit-if-changed` (CI-Pfade) | 89 Dateien, 0 Abweichungen |
| `gen.dart --check` | ok: 8 Tools, 1 Format, 48 Texte, 0 Symboltabellen |
| Tests Core / Server / App | 32 / 14 / 40 grün |
| **Frischer Checkout** (Kopie ohne `*.g.dart`, `.dart_tool`, `build`) | Vor dem Setup erwartungsgemäß Analysefehler (`toolTexts`, `coordinateFormats` undefiniert). Nach `tool/setup.ps1`: Analyse sauber, Format ok, alle Tests grün, Web-Build ok (15 `main.dart*`-Dateien). |
| Server mit 10 HTTP-Proben | Details in N4 |
| `check.py` | meldet „Hashes, relative Links, Struktur ok“, siehe aber N2 |
| Strengere Analyse in der Kopie | 34 Hinweise: 16 `deprecated_member_use`, 3 `avoid_catching_errors`, 3 `strict_raw_type`, 7 `prefer_const_constructors`, je 1 `unawaited_futures`, `cancel_subscriptions`, `avoid_catches_without_on_clauses` |
| Nicht erneut geprüft | Android-Build (Flavor-Dateien unverändert), iOS (fehlt), App auf Gerät, Flutter-UI visuell, dart2js mit ~1.000 deferred Modulen |

## 2. Status der P0/P1-Punkte aus Runde 2
| Punkt | Stand |
|---|---|
| N1 Format/Pipeline | **behoben**: 0 Abweichungen; Android-Stage ergänzt (`--flavor normal`). Die Pipeline selbst wurde nie ausgeführt. |
| N3 ADR-0040 durchziehen | **großteils behoben**: TOOL-010, `spec/14`, Handbuch 90 sind angepasst, `setup.ps1/.sh` existieren und funktionieren. Reste: N6. |
| N3 `inMemory()` in `lib/` | **behoben** (`test/support/test_services.dart`) |
| N5 stille Defaults | **behoben** für Zahl (Rohwert → `parse` meldet Fehler), Modus-Typ und fehlendes Asset (`error_symbol_asset`). Neue Reste: N5. |
| N6 Tabs: sensible Felder, nur ein Tab schreiben, Vorschau | **umgesetzt**, aber mit neuem Fehler (N1) |
| N7 Server: eine Validierung | **behoben**: einheitlich `error_field_type`, `GET /openapi.json` neu. Reste: N4. |
| N9 `TabsController`, Renderer-Registry | **umgesetzt**: `tabs_controller.dart` (7 Tests), `field_renderer.dart` (2 Tests). Reste: N7. |
| N4 Definitionen logikfrei | **behoben, aber mit Rückschritt** (N3) |
| N2 `deprecated_member_use` | **Begründung falsch** (N8) |
| N8 Assets/Symboltabellen | unverändert (Datei in `gcw_app/assets`, 0 Symboltabellen im Generator), als Zielbild dokumentiert |
| Hygiene `prototype/README.md` | **teilweise**: `\n` (Zeile 42), „Das Prototyp“ (13 Treffer im Bestand), „Schließen per Kreuz“ stehen weiter |
| `check.py` um Links/Struktur | erweitert, erkennt aber den Fehler in N2 nicht |

## 3. Neue und weiter offene Befunde

**N1 Datenverlust beim Schließen eines Tabs (hoch, reproduziert).** `tab_host.dart:274` übergibt `onSnapshot: (values) => _tabs.snapshotTab(i, values)` mit dem Index `i` zum Bauzeitpunkt. Beim Schließen entfernt `closeCurrent` den Tab aus der Liste. Danach ruft `ToolPage.dispose()` über `_saveOnLeave` den alten Rückruf auf. Der Index zeigt nun auf den nachrückenden Tab und überschreibt dessen Werte mit denen des geschlossenen Tabs. Das wird gespeichert.
Reproduktion (Testkopie): zwei Tabs mit „AAA“ und „BBB“ anlegen, Tab „AAA“ aktivieren, schließen. Im Speicher steht für den verbleibenden Tab **AAA** statt BBB (`Expected: 'BBB'  Actual: 'AAA'`).
Kein vorhandener Test deckt das ab. Abhilfe: Snapshot über die Tab-ID statt über den Index, Rückruf beim Dispose nicht mehr aufrufen, wenn der Tab entfernt wurde. Dazu ein Regressionstest.

**N2 Kaputtes Handbuch (hoch).** In `handbuch/src/12-tool-modell.md` (ab Zeile 129) und `15-generator.md` (ab Zeile 50) fehlt das schließende ```` ``` ```` der neuen Mermaid-Blöcke. Folge: `12-tool-modell.html` zeigt Rohtext `@@BLOCK0@@mermaid flowchart LR …`, in `15-generator.html` fehlt das zweite Diagramm, und Zeilen 65/66 enthalten denselben Befehl doppelt. Genau diese zwei Quelldateien haben eine ungerade Zahl von Fences (12: 13, 15: 5); alle anderen sind ausgeglichen. `check.py` erkennt das nicht. Das Kapitel 12 ist das Kernkapitel zum Tool-Vertrag. Dazu: Der Bildtext nennt den `ToolEntry` „gelöscht“ (gemeint ist „typgelöscht/type-erased“). Das Klassendiagramm ist damit nie gerendert worden.

**N3 Doppelpflege ist zurück (hoch, T4).** `multi_tool/definition.dart` führt `options: const ['rot13','atbash']` und `optionLabels` von Hand, `number_sequences/definition.dart` die drei `FamilyMemberInfo`. Gleichzeitig führen `members.dart` dieselben IDs. Ein neuer Decoder oder eine neue Folge berührt wieder zwei Dateien plus ARB. Die Kommentare behaupten das Gegenteil („Optionen … leitet daraus ab“, „dupliziert sie nicht“). Kein Test prüft, dass beide Listen übereinstimmen. Ursache ist die Regel „Definition ohne Logik“, die den Import von `members.dart` verbietet. Lösung: die Mitglieder als reine Daten (ID, Label) in eine eigene Datei `members_data.dart` auslagern, die Definition und `members.dart` importieren. Die Funktionen bleiben im Modul. Der Architekturtest erlaubt dann diese Datei.

**N4 Server.**
- Gut: Einheitlicher Fehler `error_field_type`, 400 bei kaputtem JSON, flag-Asset funktioniert.
- `GET /openapi.json` ist unvollständig: Die Antwort `200` hat kein Schema. Familien-`member` und Koordinaten-`format` fehlen in den Properties. Es gibt nur `422`, kein `400` und keinen Jobs-Pfad.
- Stille Koerzierung und Ignorieren: `index: 1.5` wird zu `1` abgeschnitten, unbekannte Felder (`extra`) werden ignoriert, ein unbekannter Decoder im Multitool wird still übersprungen (`continue`). Das widerspricht ERR-004 („nie still“).
- `error_field_type` bei `divide` mit String nennt das Feld nicht (`fields` fehlt), bei ROT-13 schon.
- `server.dart` hat 511 Zeilen, globalen Zustand und zwei Lints (`cancel_subscriptions`, `catch` ohne `on`).

**N5 Tool-Vertrag, Reste.** `ToolSummary` kopiert weiter Feld für Feld `ToolDefinition`. `ToolEntry` ist ein Adapter mit acht Durchreich-Gettern um `Tool<dynamic>`. `ToolBody<M>` und `schema: Object` bleiben ungenutzt. Das Schema ist weiter ein Platzhalter-String (`'Rot13Schema'`). `tabs_controller.dart` fängt `StateError` (drei Stellen, `avoid_catching_errors`). Das Tool-Laden sollte einen eigenen Ausnahmetyp werfen.

**N6 ADR-0040, Reste.** Unverändert widersprüchlich sind `zielbild.md` Zeile 90 („werden eingecheckt; ein Drift-Test erzwingt Aktualität“) und Zeile 225/227, `spec/12-checklisten.md` (CHK-007, CHK-012 mit Prüfweg „Drift-Test“, CHK-024 „Generat-Drift“), `anforderungen.md` (P6, §10) und ADR-0003. ADR-0003 hat einen Vermerk („überholt“), der Rest nicht. Die Generator-Ausgabe ist nicht formatiert, deshalb formatiert `setup.ps1` und die CI die Dateien nachträglich. Der Generator sollte selbst formatiert schreiben.

**N7 Renderer-Registry und Tab-Controller.**
- `fieldRenderers` ist eine `Map<Type, Builder>` über eine **sealed** `FieldKind`. Das verbindet die Nachteile beider Ansätze: Eine neue Feldart verlangt eine Änderung der sealed Klasse im Kern und den Eintrag in der Map, und der Compiler prüft die Vollständigkeit nicht (Laufzeitfehler `StateError`, abgefangen nur von einem Test).
- `FieldRenderContext` ist breit: Jeder Renderer bekommt Koordinaten- und Mehrfachauswahl-Parameter. `_buildCoordinate` erzeugt bei fehlendem Controller einen neuen `TextEditingController()` im Build (Leck).
- `ToolPage` hat 476 Zeilen und enthält weiter 16 Koordinaten-Bezüge (`_coordFormat`, `_partController`), `TabHost` 374 Zeilen.
- `TabsController`: Felder `tabs`, `preview`, `index` sind öffentlich veränderbar, die Schreibvorgänge (`writeString`) sind nicht awaited und ohne Fehlerbehandlung. `load()` lädt die Tabs nacheinander.

**N8 `material_ui` (falsche Begründung).** `analysis_options.yaml` und die Bewertung behaupten, `material_ui` existiere in Flutter 3.50.0 nicht, getestet mit `package:flutter/material_ui.dart`. Das ist die falsche URI. Der Analyzer nennt selbst `package:material_ui/material_ui.dart`. `material_ui` ist ein **eigenes Paket** auf pub.dev (offiziell von flutter.dev, Quelle: <https://pub.dev/packages/material_ui>), ADR-0011 führt es als Abhängigkeit. Migration laut Paketseite: `dart fix --apply --code=migrate_design_widgets`. Das Ignorieren von `deprecated_member_use` versteckt weiter 16 Treffer. Außerdem belegt die frühere Ink-Shader-Begründung nichts.

**N9 Übrige Lücken.** Ordner mit `config.file`/ZIP/Logo für Symboltabellen, Logo je Flavor, iOS, Karte/Tabelle/Painter/Formelrechner bleiben offen und sind als Zielbild gekennzeichnet. Es gibt weiter keine Pipeline-Ausführung und keine Messung von dart2js mit vielen deferred Modulen.

## 4. Clean Architecture und SOLID (Änderung zu Runde 2)
- **S:** besser (TabsController ausgelagert, Renderer-Datei), aber `ToolPage`, `TabHost`, `server.dart` bleiben groß.
- **O:** Neue Tools, Formate: ja. Neue Decoder/Folge: wieder zwei Stellen (N3). Neue Feldart: Kern plus Map (N7).
- **D:** besser (Test-Services außerhalb `lib/`, `format_registry` getrennt).
- **Testbarkeit:** gut (72 Tests, Fakes, frischer-Checkout-Pfad ist reproduzierbar). Der Datenverlust in N1 zeigt jedoch, dass die Tab-Tests nur Controller-Methoden einzeln prüfen, nicht das Zusammenspiel mit dem Widget-Lebenszyklus.
- **Stabilität/Langlebigkeit:** mittel. Positiv: Setup-Skripte, Fehlerpfade, Persistenz. Negativ: stille Koerzierung am Server, ungenaue Doku-Prüfung (`check.py`), 40 ADRs plus Korrekturketten.
- **Trägt die Architektur 800+ Tools?** Ja, unter den Bedingungen aus Runde 2. Neu hinzu kommt: Die Pflege von Erweiterungspunkten (Decoder, Folgen) muss wirklich an einer Stelle liegen (N3), sonst widerlegt der Prototyp das T4-Versprechen.

## 5. Dokumentation, Screenshots, Diagramme
- **Screenshots:** 12 von 37 Screens sind eingebunden (vorher 8): das UI-Überblick-Kapitel `05` zeigt nun 4. Nicht eingebunden bleiben u. a. Willkommen/Profile-Varianten, Zwischenablage (2), Suche (3), Listenvarianten (7), Menüs, QR. Keine Aufnahme des Flutter-Prototyps (bewusst, siehe `05-ui-ueberblick.md` §3). Kapitel 40 (Fehler), 45 (Jobs), 50 (i18n) haben weiter kein passendes Bild.
- **Diagramme:** 37 SVG. Neu: Klassendiagramm des Tool-Vertrags (Kapitel 12), Sequenz „Tool öffnen → `loadTool`“ (Kapitel 15) – beide **nicht** im HTML (N2). `15-generator-2.svg` und `12-tool-modell-1.svg` wurden gerendert, aber nicht verlinkt bzw. das Kapitel ist defekt. Kapitel ohne Diagramm und Bild: 75, 88, 95, 96.
- **Verlinkung:** `check.py` ok. Mein eigener Prüflauf im Vorlauf fand keine toten Links. Der Fence-Fehler wird nicht erkannt.
- **Spezifikation:** TOOL-040, STATE-032, UIX-KIT-015 sind vorhanden. `ToolSummary` kommt in der Spezifikation nur in `tool_summaries`-Zeilen vor, nicht als eigene Regel.
- **Zählungen:** README/`uebergabe.md`/Bewertung nennen 32/14/40 Tests (stimmt).

## 6. Maßnahmen (nach Priorität)
**P0**
1. **N1 beheben:** Snapshot-Rückruf nach Tab-ID adressieren (nicht Index), im `dispose` eines entfernten Tabs nichts schreiben. Regressionstest als Widget-Test (zwei Tabs, einen schließen, Werte des anderen bleiben).
2. **N2 beheben:** Fences in `12-tool-modell.md` und `15-generator.md` schließen, doppelte Befehlszeile entfernen, Typo „gelöschter ToolEntry“ korrigieren, neu bauen. `check.py` um zwei Prüfungen ergänzen: gerade Zahl Fences je Quelldatei und kein `@@BLOCK` im HTML.
3. **N3 beheben:** gemeinsame Datendatei für Decoder und Folgenmitglieder, Definition leitet nichts ab, aber beide Seiten lesen dieselbe Quelle. Test, der eine Abweichung sofort rot macht.

**P1**
4. **N8:** `material_ui` einführen (`dart fix --apply --code=migrate_design_widgets`) oder die Begründung ersetzen. Die Behauptung „existiert nicht in 3.50.0“ entfernen.
5. **N4:** OpenAPI vervollständigen (Antwort-Schema, `member`/`format`, 400, Jobs). Keine stille Koerzierung (`1.5` ablehnen), unbekannte Felder und unbekannte Decoder melden. `fields` in jedem `error_field_type`.
6. **N6:** `zielbild.md`, CHK-007/012/024, `anforderungen.md` an ADR-0040 angleichen. Der Generator schreibt formatiert.
7. **N7:** Renderer-Vertrag über `switch` auf `sealed FieldKind` (Vollständigkeit vom Compiler) oder offene Basisklasse. Schmaleren `FieldRenderContext` bilden. `TextEditingController` nicht im Build erzeugen. `TabsController` kapseln und Schreibfehler behandeln.

**P2**
8. N5: `ToolSummary` aus der Definition ableiten statt zu kopieren, eigener Ausnahmetyp statt `StateError`.
9. README-Reste (Zeile 42 `\n`, „Das Prototyp“, „Schließen per Kreuz“). Mehr Screenshots (Fehlerdialog, Fortschritt, Einstellungen). Pipeline einmal real laufen lassen. dart2js-Messung mit vielen deferred Modulen.

## 7. Abschluss-Check
`git status --porcelain` zeigt nur `AGENTS.md`, `refactoring/` und `tmp/`. Mein Ordner `_tmp_agent_review` (frische Kopie, Testdatei, Probeskripte) ist gelöscht. Es laufen keine Dart-, Java- oder Chrome-Prozesse. Außerhalb dieser Datei habe ich im Projekt nichts geschrieben.
