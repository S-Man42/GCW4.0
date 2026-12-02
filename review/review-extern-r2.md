# Review Runde 2: Architektur-Neubau GC Wizard 4.0

Hinweis: KI-unterstützter Review, nicht von Maintainern geprüft
Status: Vorschlag · Datum: 2026-12-01 · Betrifft: alle · Vorgänger: `review-extern.md`

## Gesamturteil
Die meisten Befunde aus Runde 1 sind behoben und am Code verifiziert. Die Architektur trägt das Projekt unter Bedingungen. Es bleiben drei Gruppen offener Punkte:
1. Die Pipeline würde beim ersten Lauf scheitern (Formatprüfung).
2. ADR-0038/0039/0040 sind nicht durch alle Dokumente gezogen (Spezifikation, Handbuch, ältere ADRs, READMEs widersprechen sich).
3. Mehrere „umgesetzt“-Aussagen gelten nur halb: der typisierte Tool-Vertrag, das Deferred Loading, die Symboltabellen und die Flavors.

Korrektur zu Runde 1: Die Aussage „kein generischer Smoke je Tool“ war falsch. `app_test.dart` enthält einen `ValueVariant`-Smoke über alle 8 Tools. Der Titel stand in einer Mehrzeilen-`testWidgets(` und ist mir entgangen.

## 1. Was ich ausgeführt habe
| Prüfung | Ergebnis |
|---|---|
| `flutter analyze`, `dart analyze` (Core, Server), `flutter analyze` (App) | sauber (aber siehe N2) |
| `gen.dart --check` | ok: 8 Tools, 1 Format, 48 Texte, **0 Symboltabellen** |
| Tests Core / Server / App | 31 / 13 / 26 grün |
| `flutter build web` | ok. `main.dart.js` 2,77 MB plus 17 Teildateien (je 0–4 KB). Wasm-Dry-Run scheitert weiter an `flutter_secure_storage`. |
| `flutter build apk --debug --flavor gold` | ok. App-ID `net.gcwizard.app.gold`, Label „GC Wizard Gold“ (per `aapt2` geprüft) |
| Server per HTTP | kaputtes JSON → 400, falscher Typ → 422, kein Exception-Text. `GET /tools` zeigt nur `exposed`-Tools. |
| Link-Check über das HTML-Handbuch | 10.795 relative Links, 0 echte Fehler (5 Treffer sind Codebeispiele in den kopierten UI-Dateien) |
| `dart format --output=none --set-exit-if-changed` | **47 von 82 Dateien würden geändert** (N1) |
| Strengere Analyse in einer Kopie (strict-casts, strict-raw-types, Lints) | keine Cast-Fehler. 14 `deprecated_member_use`, 3 `strict_raw_type`, 2 `avoid_catching_errors`, 1 `unawaited_futures`, 1 `cancel_subscriptions`. Die 314 `public_member_api_docs`-Hinweise bleiben unberücksichtigt. |
| Nicht geprüft | iOS (kein `ios/`), App auf Gerät/Emulator, Flutter-UI visuell, Dart2js-Verhalten bei ~1.000 deferred Modulen |

## 2. Status der Befunde aus Runde 1
| Befund | Stand |
|---|---|
| A2 `coords.dart` importiert Gesamt-Registry | **behoben** (`format_registry.g.dart`) |
| D1 Multitool/Zahlenfolge in `src/` | **behoben**. Mitglieder liegen in `members.dart` der Tool-Ordner. In `src/` bleiben nur Typen. Offen: N4. |
| ROT-13 doppelt | **behoben** (`_common/rot13.dart`) |
| D5 Server 500 | **behoben**. Offen: N7. |
| D2 Tabs: jedes Öffnen = Tab, keine Persistenz | **behoben**: Vorschau ohne Tab, Tabs als `v1/tabs/<id>`, Test „Tab überlebt einen Neustart“. Offen: N6. |
| Theme/Sprache nicht persistiert | **behoben** (`v1/settings/locale`, `theme`) |
| D3 `deferred` | **zum Teil**: `tool_summaries.g.dart` + `loadTool`, 17 Teildateien. Offen: N3, N4. |
| D4 Flavors | **zum Teil**: Android-Flavors funktionieren. Kein Logo je Flavor, kein iOS, kein CI-Stage. |
| D6 stille Defaults, Fehlerdialog, `back`, Titel-Schlüssel, Suche | **zum Teil**: `Tool<M>.parse` und lokalisierte Dialoge sind da. Offen: N5. |
| D8 Architekturtest | **besser** (Kommentare, `dart:io`, Tool-zu-Tool). Offen: N10. |
| `ToolPage` zerlegen / Renderer-Registry | **offen**, bewusst zurückgestellt (N9) |
| Generator nicht einchecken | **umgesetzt** (ADR-0040), aber nicht durchgezogen (N3) |
| Spec-Verdichtung (37 → 40 ADRs, 463+ Regeln) | **offen**. Es gibt nur einen Index (`adr/README.md`), und drei weitere ADRs sind hinzugekommen. |
| Symboltabelle mit Assets / T6 | **offen** (N8) |
| Handbuch: falsche Aussagen | **großteils behoben**. Offen: Abschnitt 5. |
| Echte Screenshots des Flutter-Prototyps | **bewusst abgelehnt** (`05-ui-ueberblick.md` §3). Siehe Abschnitt 5. |

## 3. Neue und weiter offene Befunde
**N1 Pipeline scheitert (hoch).** `.woodpecker.yml` führt `dart format --set-exit-if-changed packages` aus. 47 von 82 Dateien sind nicht formatiert, auch `gen.dart` und alle Tests. Die Pipeline wurde nie ausgeführt. Außerdem verlangt `prototype/README.md` eine Android-Stage, die in der Datei fehlt. Lokal bricht `dart format packages` auf Windows an langen `build/`-Pfaden ab. Der Befehl braucht explizite Pfade.

**N2 Deprecation unterdrückt (hoch).** `analysis_options.yaml` setzt `deprecated_member_use: ignore`. Dadurch sind 14 Importe von `package:flutter/material.dart` unsichtbar. Dieses Paket ist laut Analyzer seit v3.47 deprecated (Ersatz: `material_ui`). Die Begründung „Ink-Shader fehlt im Test-Bundle“ ist nicht belegt. Es gibt keine Lint-Konfiguration (kein `lints`-Include).

**N3 ADR-0040 nicht durchgezogen (hoch).**
- Widerspruch: TOOL-010 („Drift-Test MUSS“), `spec/14` Zeile „Generator-Drift“, `handbuch/src/90-build-pipeline.md` (Stage mit `--check`, Fehlerbild „DRIFT … committen“), ADR-0002/0003/0035 („eingecheckt“) und `HOWTO.md` (Zeilen 15, 55, 239) beschreiben noch den alten Stand. ADR-0003 trägt keinen „ergänzt/ersetzt“-Vermerk.
- Ein frischer Checkout ist nicht analysierbar. Der im ADR genannte „Run-Hook“ existiert nicht.
- Drei generierte Dateien zählen alle Tools auf: `tool_entries.g.dart` (eager), `tool_summaries.g.dart` (inkl. 1 `case` und 1 `deferred`-Import je Tool) und `toolTexts`. `tool_entries.g.dart` importiert jede `run.dart` zusätzlich **nicht-deferred**. `AppServices.inMemory()` in `lib/` referenziert die eager Registry. Die Aufteilung hält nur, solange dart2js diese Methode wegoptimiert.
- Unverifiziert: Compile-Zeit und Verhalten mit ~1.000 deferred Bibliotheken. S-4b maß nur den Generator.

**N4 Definition ist nicht logikfrei.** `multi_tool/definition.dart` und `number_sequences/definition.dart` importieren `members.dart` (Decoder- und Rechenfunktionen). `tool_summaries.g.dart` importiert alle Definitionen statisch. Damit landet Logik im Startbundle. Das verletzt TOOL-002/ADR-0026 und entwertet das Deferred Loading. Die Schlüssel `options`/`optionLabels` sollten als reine Daten in der Definition stehen.

**N5 Tool-Vertrag nur halb typisiert.**
- `ToolSummary` ist `ToolMeta` unter neuem Namen (Feld-für-Feld-Kopie von `ToolDefinition`). `ToolEntry` ist ein Adapter mit 8 Durchreich-Gettern um `Tool<dynamic>`. `ToolBody<M>` und `ToolDefinition.schema: Object` sind weiter ungenutzt.
- `ToolEntry.runValues`: `(values[modeField] as String?) ?? 'encode'` ist ein stiller Default und wirft bei falschem Typ. Der Server fängt das vorher ab, die UI nicht.
- `tool_page.dart:159`: `num.tryParse(raw) ?? 0` macht aus „abc“ stillschweigend 0. ADR-0039 und ERR-004 verbieten das ausdrücklich. Divide zeigt dann „Division durch Null“ für eine ungültige Eingabe.
- `flag_lookup/run.dart` fängt `on Object` und meldet `error_symbol_not_found`. Ein fehlendes oder kaputtes Asset sieht damit aus wie ein unbekannter Code. Das ist das „Schlucken“, das Q1 verbietet.

**N6 Tab-Persistenz.**
- `onSnapshot` speichert `_values()` ungefiltert, also auch `sensitive`-Felder. Der Verlauf filtert sie, die Tabs nicht (STATE-004/025). Aktuell latent, weil kein Tool ein sensibles Feld hat.
- Jeder Snapshot schreibt alle Tabs (O(n) je Eingabe, entprellt mit 400 ms).
- Die Vorschau wird nicht persistiert („Fortsetzen“ aus UI-Spec D16 fehlt).

**N7 Server.** `_validate` (aus `FieldSpec`) liefert `field_type`/`invalid_json`, `Tool.parse` liefert `error_field_type` mit `kind`/`fields`. Ein fehlendes Feld und ein falscher Typ erzeugen also zwei verschiedene Fehlerformen. `server.dart` ist 15 KB mit globalem Zustand und einem `catch` ohne `on`. `schema` ist weiter ein Platzhalter-String, es gibt kein Schema je Tool.

**N8 Symboltabellen/Assets (T6, Szenario 2).** `flags.json` liegt in `gcw_app/assets/`. Der Server liest per Default `packages/gcw_app/assets` (relativ zum Arbeitsverzeichnis). Ein kompiliertes `server.exe` an anderer Stelle findet die Datei nicht und liefert dann die irreführende Meldung aus N5. Der Asset-Block in `gcw_app/pubspec.yaml` ist handgeschrieben. Der Generator findet 0 Symboltabellen. `flag_lookup` bleibt ein handgeschriebenes Tool mit festem Pfad `symbol_tables/flags.json`. Es gibt keinen Ordner mit `config.file`, ZIP und Logo. Szenario 2 ist damit weiter nicht belegt.

**N9 Struktur der App.** `tool_page.dart` hat 472 Zeilen und 19 Koordinaten-Bezüge, `tab_host.dart` 495 Zeilen mit Tabs, Verlauf, Zähler, Einstellungen, Deeplink und Rail. `FieldKind` ist jetzt `sealed`, aber es gibt keine Renderer-Registry. Die Seite schaltet weiter per `switch` über die Feldarten. Es gibt keinen `TabsController` (kanonischer Name aus der UI-Spec, `ENTSCHEIDUNGEN` §4). `ErrorWidget.builder` hat einen festen englischen Text, `FlutterError.onError` öffnet pro Fehler einen Dialog ohne Entdoppelung, es gibt kein Opt-in-Berichten (als Abweichung dokumentiert).

**N10 Tests.**
- Der Architekturtest arbeitet mit Strings. `line.split('//').first` kürzt Importe, die `//` in Strings enthalten. Er prüft keine App-Importe (z. B. Tool importiert `gcw_app`) über `package:`-Namen hinaus.
- Es fehlen Tests für: `omitted`-Tools am Server (kein Tool ist `omitted`), unbekannte ID bei `loadTool`, Reihenfolge und aktiven Tab nach Neustart, Verlauf-Obergrenze, `flag_lookup`-UI. Es gibt keine Golden-Tests (dokumentiert).
- Ich habe keine Mutationsprobe durchgeführt. Ob die Architekturtests echte Verstöße fangen, ist nicht belegt.

**N11 Flavors (P1).** Nur Android. Es gibt kein Logo je Flavor (P1 verlangt App-ID, Name und Logo), kein iOS, keine Stage in der CI. Die App-ID `net.gcwizard.app` weicht von UI-Spec D3 („gleich wie Altapp“) ab. Das ist über Q-03 entschieden, steht aber nicht im Delta-Dokument.

## 4. Clean Architecture und SOLID
| Prinzip | Urteil | Beleg |
|---|---|---|
| Abhängigkeitsregel | gut | Core ohne Flutter/`dart:io` (Test), Server hängt nur vom Core, `format_registry` entkoppelt `coords` |
| S | gemischt | Core sauber. `ToolPage`, `TabHost` und `server.dart` bündeln mehrere Aufgaben (N7, N9). |
| O | gemischt | Neue Tools, Decoder, Folgen und Formate ohne Eingriff im Kern: ja. Neue Feldart: Kern-Enum plus `ToolPage` (N9). |
| L | gut | `Tool<M>`, `AssetSource`, `KeyValueStore`, `SecretStore` haben Fakes |
| I | gut | schmale Ports; `RunContext` nur `assets` und `pause` |
| D | gemischt | Composition Root (`AppServices`) ist da. `inMemory()` hängt aber in `lib/` an der eager Registry (N3). |
| Stabilität | mittel | Fehler typisiert, Server validiert. Stille Defaults in UI und `runValues` (N5). |
| Langlebigkeit | mittel | Drei generierte Tool-Listen, 40 ADRs, 16 Spec-Kapitel plus Korrekturketten (Pflegelast für wenige Maintainer) |
| Testbarkeit | gut | Fakes, `ValueVariant`-Smoke je Tool, Falltabellen, Server-Tests mit echtem HTTP. Logik in `State`-Klassen (`TabHost`) nur per Widget-Test erreichbar. |

Trägt die Architektur 800+ Tools? Die Kernidee ja (Ordner, Generator, flutterfreier Kern, ein Vertrag für App und Server). Offene Risiken: (1) 1.056 deferred Importe in einer Datei sind ungemessen (N3), (2) die Spec ist 40 ADRs und 500+ Regeln schwer, (3) die Migration ist ohne die Symboltabellen- und Asset-Variante (N8) nicht erprobt, (4) Karte, Tabelle, Painter und Formelrechner sind nur Papier.

## 5. Dokumentation, Screenshots, Diagramme
**Konsistenz (Auswahl):**
- `README.md` Zeile 18 sagt „11 adressiert“, Zeile 118 „9 IDs adressiert“.
- `prototype/README.md`: Überschrift „(Plan)“, „vier Tools“, „Das Prototyp“ (13 Treffer im Bestand), Testzahlen 28/12/26 (real 31/13/26), „Symboltabelle: Datensatz im Tool-Ordner“, Rest-`\n` im Markdown, „Der Code … entsteht in Runde 6“, Tabs „per Kreuz schließen“.
- `05-ui-ueberblick.md` sagt „Tabs (im RAM)“. Sie sind inzwischen persistiert.
- `ADR-0039`: Optionstabelle wählt B und nennt C „groß“, der Text sagt „Phase 2 umgesetzt“. Tippfehler „gelöschten Adapter“.
- `ADR-0038` sagt „Persistenz umgesetzt“, `review/bewertung-review-extern.md` §2 führt Tabs-Persistenz und `Tool<M>` noch als „zurückgestellt“.
- Spezifikation kennt `ToolSummary`, `tool_summaries.g.dart` und `loadTool` nicht (nur Handbuch-Kapitel 15). TOOL-031 ist damit nicht „vollständig“. `96-dart-flutter-referenz.md` nennt noch `ToolMeta` und `RunnerFn`.
- `handbuch/README.md` und `uebergabe.md` schreiben `check.py` die Prüfung von „Hashes, Links, Struktur“ zu. Die Ausgabe zeigt nur „Mermaid-Hashes ok“.

**Screenshots.** 37 Screens (je hell/dunkel) stehen zur Verfügung, **8 sind eingebunden**. Ungenutzt: Willkommen, Favoriten, Suche (3 Varianten), Einstellungen, Zwischenablage (2), Listenvarianten (7), Start-Varianten, Menüs, Info/Mehr, QR-Teilen, `tool-neu`, `tools-wurzel`, `tabs-leer`. Kein Screenshot zeigt den Flutter-Prototyp. Das ist als Entscheidung dokumentiert, nimmt dem Leser aber den Vergleich „Zielbild ↔ Prototyp“. Kapitel ohne Bild und Diagramm: **05-ui-ueberblick (ausgerechnet das UI-Kapitel)**, 75, 88, 95, 96. Kapitel ohne passendes Bild: 40-fehler (kein Fehlerdialog), 45-jobs (keine Fortschrittsanzeige), 50-i18n (kein Einstellungs-Sheet).

**Diagramme.** 36 SVG. Es fehlen: ein Klassendiagramm des Tool-Vertrags (`ToolDefinition`, `Tool<M>`, `ToolEntry`, `ToolSummary`; das Diagramm in `12-tool-modell` zeigt nur den Fluss), eine Sequenz „Tool öffnen → `loadTool` → Modul laden“ und eine Übersicht der drei generierten Dateien mit ihren Rollen.

## 6. Maßnahmen (nach Priorität)
**P0**
1. Formatierung (N1): Dateien formatieren, in der Pipeline explizite Pfade nutzen, Pipeline einmal real ausführen oder lokal nachstellen. Android-Stage (Flavor) ergänzen oder aus der README streichen.
2. ADR-0040 durchziehen (N3): TOOL-010, `spec/14`, `90-build-pipeline`, `HOWTO`, ADR-0002/0003/0035 anpassen oder mit „ergänzt durch ADR-0040“ kennzeichnen. Ein Setup-/Pre-Run-Schritt wirklich bereitstellen oder den Satz im ADR streichen.
3. Stille Defaults entfernen (N5): `num.tryParse … ?? 0` durch Eingabefehler ersetzen. `flag_lookup` darf kein fehlendes Asset als „nicht gefunden“ melden.
4. Definitionen logikfrei machen (N4): Mitgliederlisten nur als Daten (IDs, Labels) in der Definition, Funktionen in `run.dart`/`members.dart`. Ein Architekturtest „`definition.dart` importiert nur `src/tool.dart`, `model.dart` und Daten“.

**P1**
5. `deprecated_member_use` nicht ignorieren (N2): entweder auf `material_ui` umstellen oder den Rationale mit Beleg dokumentieren. Lints einbinden (`lints`/`flutter_lints`).
6. Tab-Persistenz (N6): sensible Felder filtern, nur den geänderten Tab schreiben, Vorschau („Fortsetzen“) ergänzen.
7. Server (N7): eine Validierung (`Tool.parse`) und ein Fehlerformat. Je Tool ein Schema aus `FieldSpec` ableiten. Router und Jobs in getrennte Dateien.
8. Assets/Symboltabellen (N8): `symbol_tables/<key>/` im Core, generierter Asset-Block, Server mit `GCW_ASSET_ROOT` und klarem Fehler. Optional: `flag_lookup` aus der Tabelle erzeugen.
9. Deferred prüfen (N3): `inMemory()` aus `lib/` in den Test verlagern. Messen mit 1.000 synthetischen Tool-Ordnern (Compile-Zeit, Teildateien).
10. Spezifikation nachziehen: `ToolSummary`, `tool_summaries.g.dart`, `loadTool` in TOOL-031 und BUILD-017. Widersprüche aus Abschnitt 5 beheben.

**P2**
11. `ToolPage`/`TabHost` zerlegen: Renderer-Registry (UI-023), `TabsController` als eigene Klasse. Koordinatenzustand ins Feld-Widget.
12. Tests (N10): Mutationsprobe für die Architekturtests, `omitted`-Test, Neustart mit Reihenfolge und aktivem Tab, `loadTool`-Fehlerfall.
13. Handbuch: `05-ui-ueberblick` bebildern (mindestens Willkommen, Favoriten, Suche, Einstellungen), Fehlerdialog in 40, Fortschritt in 45, Klassendiagramm des Tool-Vertrags, echte Screenshots des Flutter-Prototyps mit klarer Beschriftung. `check.py` um Link-/Strukturprüfung erweitern.
14. ADR-Last senken: Korrektur-ADRs in die Ursprungs-ADRs falten oder klar als „ersetzt“ markieren. Spec auf einen Pflichtkern verdichten.
15. P1 vervollständigen: Logo je Flavor, iOS-Schemes, CI-Stage; D3-Abweichung im Delta-Dokument festhalten.

## 7. Abschluss-Check
`git status --porcelain` zeigt nur `AGENTS.md`, `refactoring/` und `tmp/`. Mein temporärer Ordner `_tmp_agent_review` (Prüfskripte, Projektkopie für die strenge Analyse) ist gelöscht. Es laufen keine Dart-, Java- oder Chrome-Prozesse. Ich habe im Projekt nichts außer dieser Datei geschrieben. Web-Build und APK liegen unter `refactoring/arc/prototype/packages/gcw_app/build/` und sind durch `.gitignore` ausgeschlossen.
