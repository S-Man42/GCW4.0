# Neues eigenständiges Tool = Ordner + Generator? (Claude Opus 5.5)

Hinweis: KI-unterstützter Review, nicht reviewt
Status: Entwurf · Datum: 2026-12-01 · Betrifft: T1, T2, U5, P2

**Fall:** ein gänzlich neues, eigenständiges Tool wie ROT-13, Beispiel **Morse** (`lib/tools/<kat>/morse/` mit `definition.dart`, `model.dart`, `run.dart` inklusive `createEntry()`). Keine Familie, kein Beitrag, keine Assets.

**Prüfung:** statisch und nur lesend am Prototyp `refactoring/arc/prototype/packages/**`; keine Builds und keine Tests von mir. Den Lauf des Maintainers mit `echo_probe` habe ich nicht wiederholt. Statisch nachvollzogen sind:
- Der Hash von `gcw_core.dart` ist jetzt `B09314F5…48DE7` = Angabe.
- Der Probe-Ordner ist entfernt (`Test-Path lib/tools/math/echo_probe` = False).
- `tool_entries.g.dart` enthält keinen `echo_probe`-Eintrag mehr.

## 1. Urteil

**Lauffähig: erfüllt.** Für ein lauffähiges Morse-Tool in App (Liste, Suche, Tool-Seite, Tabs, Deeplink, Verlauf) und Server (`GET /tools`, `POST /tools/morse`) genügen **ein neuer Ordner + `dart run tool/gen.dart`**. `gcw_core.dart` bleibt unverändert; keine andere Produktionsdatei muss angefasst werden. Nichts scheitert hart, wenn Texte fehlen.

**Merge-fähig (grüne Pipeline): erfüllt mit Auflagen.** Eine **zwingende Handänderung außerhalb des Ordners** bleibt: Der Server-Test `gcw_server/test/api_test.dart:63` erwartet hart `hasLength(7)` Tools. Mit Morse sind es 8, der Test wird rot, CI-005 blockiert den Merge. Der Probe-Lauf des Maintainers („18/18 grün“) betraf nur `gcw_core`; den Server-Test hat er nicht ausgeführt.

**Für gute Qualität** braucht es zusätzlich Einträge in der zentralen App-Datei `gcw_app/lib/src/l10n.dart`, sonst erscheinen Schlüssel bzw. die ID. Diese Schlüssel werden zur Laufzeit **zusammengesetzt**, was L10N-002 widerspricht und dem Handbuch widerspricht (§4).

## 2. Kette für Morse

| Glied | Mechanismus | Beleg | Ergebnis |
|---|---|---|---|
| Ordner → Generator | `gen.dart` sammelt **jede** `lib/tools/**/run.dart`, sortiert sie und erzeugt `import … as tN;` + `tN.createEntry()` | `gcw_core/tool/gen.dart` (`_files('lib/tools', … endsWith('/run.dart'))`; Schleife über `runs`) | ✓ automatisch, **ein Befehl** nötig |
| Konvention | `run.dart` MUSS eine Top-Level-Funktion `createEntry()` haben. Fehlt sie, scheitert der Compile laut, nicht still | generierte Zeile `t<N>.createEntry(),` | ✓ (Spec-Lücke, §5) |
| `toolEntries` → öffentliche API | `gcw_core.dart` exportiert nur Verträge + `tool_entries.g.dart` | `gcw_core/lib/gcw_core.dart:8–18` | ✓ unverändert (Hash) |
| App-Liste | `toolEntries.where(_matches)`; Titel = `tr('tool.<id>')`, sonst ID | `gcw_app/lib/src/home_page.dart:62–63, 115–121` | ✓ erscheint |
| Suche | Treffer über `meta.id`, `meta.category`, `meta.keywords` (aus der Definition) | `home_page.dart:40–46` | ✓ (lokalisierter Titel wird nicht durchsucht) |
| Icon | `switch` über die Kategorie mit Fallback `_ => Icons.build_outlined` | `home_page.dart:49–56` | ✓ kein Absturz; bekannte Kategorie (`crypto`) → passendes Icon |
| Tool-Seite | `FormBody` generisch; Titel-Fallback auf ID; Feld-Label `tr('field.<id>.<feld>')` | `tool_page.dart:286–289, 336, 458` | ✓ läuft, zeigt aber den Schlüssel als Label |
| Tabs | `ToolEntry` wird geöffnet, kein toolspezifischer Code | `tab_host.dart` | ✓ |
| Deeplink | Schleife über `toolEntries`, Vergleich `meta.id == target.toolId` | `tab_host.dart:71–72` | ✓ `/tool/morse?…` |
| Verlauf | Wiederöffnen über die Schleife `toolEntries` / `meta.id` | `tab_host.dart:116–117` | ✓ |
| Server-Katalog | `GET /tools` iteriert `toolEntries` | `gcw_server/lib/server.dart:87–92` | ✓ |
| Server-Ausführung | `POST /tools/<id>`; `omitted` → 404 | `server.dart:150–160` | ✓ |
| Exposure-Default | `this.server = ServerExposure.exposed` | `gcw_core/lib/src/tool.dart:80` | ✓ ohne Angabe exponiert |
| `GET /tools/<id>` | **nicht implementiert**: Nur `POST /tools/<id>` und `POST …/jobs` sind geroutet | `server.dart` (Routing ab Z. ~95: `segments.length == 2 && method == 'POST'`) | ✗ allgemeine Lücke (BUILD-007), nicht Morse-spezifisch |
| `pubspec.yaml` | Morse ohne Assets braucht keinen Eintrag; `gcw_core/pubspec.yaml` hat keinen Asset-Block | `gcw_core/pubspec.yaml` | ✓ (mit Assets: §3) |

Harte Fehlerquellen geprüft: `firstWhere`, `.single`, `!` und fehlende Map-Einträge. Kein Treffer betrifft `toolEntries` oder Tool-IDs. Das einzige `firstWhere` (`main.dart:97`) läuft über `FontSizeLevel`; die `!` in `result_view.dart:74`, `tool_page.dart:194` und `server.dart:257–258` sind durch Null-Prüfungen abgesichert. `tr()` fällt auf Englisch und dann auf den Schlüssel zurück (`l10n.dart:186–188`).

## 3. Zwingend vs. Qualität

| Stelle | Datei:Zeile | Zwingend für | Einstufung |
|---|---|---|---|
| Generator ausführen | `dart run tool/gen.dart` | lauffähig (sonst ist Morse nicht im Register) | **zwingend, Werkzeugschritt** (kein Handedit; CI-Gate `prototype/.woodpecker.yml:17` `--check` und `registry_coverage_test.dart` fangen das Vergessen ab) |
| Hartkodierte Tool-Anzahl im Server-Test | `gcw_server/test/api_test.dart:63` `hasLength(7)` (Testname: „alle vier Tools“) | grüne Pipeline/Merge | **zwingend (Gegenbeispiel)**, Handänderung außerhalb des Ordners |
| Texte (Titel, Feld-Labels, Fehlercodes) | `gcw_app/lib/src/l10n.dart` (z. B. `:46` `tool.divide`, `:62–63` `field.divide.*`, `:67` `error_divide_by_zero`) | Qualität (Fallback: ID bzw. Schlüssel) | **nur Qualität**, aber zentrale App-Datei (verletzt TOOL-016/L10N-001: Texte gehören in `l10n/en.arb` im Tool-Ordner) |
| Logiktest + Beispiele | neuer Test unter `gcw_core/test/…` | Spec-Konformität (TEST-002 MUSS) | **Spec-Pflicht**, Ablage außerhalb des Ordners ist zulässig (TEST-013) |
| Icon für **neue** Kategorie | `home_page.dart:49–56` | Qualität (Fallback-Icon) | nur bei neuer Kategorie; zudem ein UI-`switch` über Schlüssel (vgl. EXT-005) |
| Assets (z. B. Audio für Morse) | `gcw_core/pubspec.yaml` | lauffähig **nur bei Assets** | zwingend bei Assets: Der Generator erzeugt keinen Asset-Block (TOOL-014 nicht umgesetzt) |
| Handbuch | `handbuch/src/20-neues-tool.md` | – | Doku, nicht nötig |

## 4. Gefundene Widersprüche

| ID | Befund | Beleg | Auswirkung |
|---|---|---|---|
| G-1 | **Zusammengesetzte Textschlüssel zur Laufzeit.** Titel `'tool.${id}'`, Feld-Labels `'field.${id}.${field.id}'`. `FieldSpec.labelKey` aus der Definition (z. B. `'divide.numerator'`) wird für Text- und Zahlfelder **ignoriert** | `home_page.dart:115`, `tool_page.dart:286/336/458`; `divide/definition.dart` `FieldSpec('numerator', 'divide.numerator', …)` vs. `l10n.dart:62` `field.divide.numerator` | L10N-002/U5 verletzt (Schlüssel nicht statisch auffindbar); die Definition gibt Schlüssel vor, die nie gelesen werden |
| G-2 | **Handbuch widerspricht dem Code.** `20-neues-tool.md:43–45` sagt „Diff zeigt nur den neuen Ordner plus die generierte Datei“; §3.4 (`:137–151`) verlangt Einträge in der zentralen Map. Die Beispielschlüssel (`'divide.title'`, `'divide.numerator'`) **passen nicht** zu den Laufzeitschlüsseln (`tool.divide`, `field.divide.numerator`) | `handbuch/src/20-neues-tool.md:43, 143–146` | Wer dem Handbuch folgt, sieht Rohschlüssel |
| G-3 | **TOOL-031 beschreibt eine andere Datei.** Laut Tabelle importiert `tool_entries.g.dart` „alle `definition.dart`“, nicht deferred; die Runner liegen getrennt in `tool_runners.g.dart` (deferred). Der Prototyp importiert **alle `run.dart`** direkt, enthält zusätzlich `coordinateFormats` und Symboltabellen-Exporte, und es gibt kein `tool_runners.g.dart` | `spec/02-tool.md:40`; `gcw_core/lib/tool_entries.g.dart:5–20` | Spec zu optimistisch; Lazy Loading (P4/NAV-015) ist im Prototyp nicht belegt |
| G-4 | `createEntry()` ist die tatsächliche Naht (Handbuch `:135`), steht aber in **keiner** Spec-Regel; TOOL-025 spricht von `tool_runners.g.dart` mit `id → run` | `spec/02-tool.md` TOOL-025; `handbuch/src/20-neues-tool.md:120, 135` | Konvention nur im Handbuch, nicht normativ |
| G-5 | TOOL-037: Symboltabellen werden **nur exportiert**, nicht als Tools registriert; eine neue Tabelle erscheint nicht in der App. TOOL-019 erwartet generierte Definitionen. Der Export `symbol_tables/flags/data.dart` aus der Kern-API wird von niemandem genutzt (0 Treffer für `flagEntries` in App und Server) | `tool_entries.g.dart:17`; TOOL-019/036/037 | betrifft nicht Morse; aber die These „neue Symboltabelle = Ordner“ ist damit **nicht** belegt |
| G-6 | Der Modell-Konstruktor in `createEntry()` liest Feldwerte per String-Schlüssel und fällt still auf Defaults zurück (`?? 0`, `?? ''`). Ein Tippfehler in der Feld-ID gegenüber `FieldSpec` bleibt unentdeckt | `divide/run.dart` (`values['numerator'] as num? ?? 0`) | Wissensduplikat Definition ↔ Factory; ERR-004 („kein stiller Default“) |

## 5. Spec-Deckung

| Regel | These gedeckt? | Bemerkung |
|---|---|---|
| T1 (AGENTS §4) | **teilweise** | Funktional ja. „i18n-Texte … liegen dort“ ist im Prototyp nicht erfüllt (G-1); der Server-Test erzwingt eine Handänderung |
| T2 | ja, mit Werkzeugschritt | Ein Generator-Lauf ist nötig. „Automatisch im Build“ ist er nicht, wird aber durch CI `--check` und `registry_coverage_test.dart` abgesichert |
| TOOL-001 | ja | Prototyp ohne `logic/` und `l10n/en.arb` im Ordner (Spec verlangt beides) |
| TOOL-004 | teilweise | Feld-IDs stabil, aber doppelt in Definition und Factory gepflegt (G-6) |
| TOOL-031 | **nein** (veraltet) | G-3 |
| TOOL-036 | ja | `gcw_core.dart:8–18` |
| TOOL-037 | teilweise | G-5 |
| ADR-0021/0028 | teilweise | Bootstrap/Definition-only-Import (ADR-0021) und Metadaten-/Runner-Trennung mit deferred (ADR-0028) bildet der Prototyp nicht ab; er importiert `run.dart` direkt |

## 6. Minimale Korrekturen (max. 3)

1. **Server-Test entkoppeln:** `gcw_server/test/api_test.dart:63` gegen die Registry prüfen statt gegen eine Zahl, z. B. `hasLength(toolEntries.where((e) => e.meta.server == ServerExposure.exposed).length)`; Testnamen korrigieren. Danach gilt „Ordner + Generator“ auch für eine grüne Pipeline.
2. **Texte statisch und im Tool:** `titleKey` in `ToolDefinition` und `FieldSpec.labelKey` tatsächlich verwenden; keine Zusammensetzung `'tool.${id}'`/`'field.${id}.${field}'` in `home_page.dart`/`tool_page.dart`. Tool-Texte als `l10n/en.arb` (bzw. im Prototyp `l10n.dart`) **im Tool-Ordner** vom Generator einsammeln lassen. Handbuch §3.4 und `:43` angleichen.
3. **Spec an die Naht angleichen:** TOOL-025/031 um die Konvention `createEntry()` (oder eine Konstante `toolEntry`) ergänzen. Die Tabelle aktualisieren (`tool_entries.g.dart` importiert `run.dart`, enthält Beiträge; deferred-Trennung als Zielbild markieren). TOOL-037 klarstellen: Symboltabellen werden als Tools registriert, nicht nur exportiert. Zielbild-Ergänzung, nicht Prototyp-Pflicht: ein Asset-Block-Generator (TOOL-014).

**Formuliertes Urteil für den Maintainer:**
> Ein neues eigenständiges Tool (z. B. Morse) ist im Prototyp mit **einem neuen Ordner (`definition.dart`, `model.dart`, `run.dart` mit `createEntry()`) und `dart run tool/gen.dart`** in App und Server lauffähig; `gcw_core.dart` und alle anderen Produktionsdateien bleiben unverändert. Für eine grüne Pipeline muss heute zusätzlich `gcw_server/test/api_test.dart:63` angepasst werden (hartkodierte Tool-Anzahl). Ohne Einträge in `gcw_app/lib/src/l10n.dart` zeigt die App die ID bzw. die Schlüssel. Das ist funktional, aber nicht T1-konform.
