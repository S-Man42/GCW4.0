# Review: Architektur-Neubau GC Wizard 4.0 (`refactoring/arc/`)

Hinweis: KI-unterstützter Review, nicht von Maintainern geprüft
Status: Vorschlag · Datum: 2026-12-01 · Betrifft: alle (T1–T6, U1–U8, Q1–Q5, P1–P6)

## Gesamturteil
Die Dokumentation ist breit und konsistent organisiert. Der Kern (flutterfrei, `Result`, `Stream<JobEvent>`, Server auf demselben Kern) trägt. Die **Hauptaussage „ein Tool = ein Ordner, sonst nichts“ gilt aber weder in der Spezifikation noch im Prototyp** (Befunde A1 und A2).

Der Prototyp belegt mehrere zentrale Szenarien nicht: 5 (Multitool), 7 (Tabs nach Neustart), 9 (Deeplink), 10 (Flavors) und 2 (Symboltabelle mit Bildern). Mehrere Handbuch- und README-Aussagen widersprechen dem Code. Die Architektur ist komplexer als nötig (Abschnitt B).

## Was geprüft wurde
| Prüfung | Ergebnis |
|---|---|
| `flutter analyze` im Workspace | sauber |
| `gen.dart --check` | ok (8 Tools, 1 Format, 48 Texte, 1 Symboltabelle) |
| Tests Kern / Server / App | 28 / 10 / 25 grün |
| `flutter build web` | ok. Ein einziges `main.dart.js` (2,7 MB), keine Teildateien. Der Wasm-Dry-Run scheitert an `flutter_secure_storage` (Legacy-Web-Imports). |
| Server gestartet, per HTTP angefragt, Prozess beendet | funktioniert (Details bei D5) |
| Handbuch-Seite `10-architektur.html` in Headless-Chrome | rendert, Dark-Theme und Diagramm ok |
| Handbuch `check.py` | meldet nur „Mermaid-Hashes ok“. Die Link- und Strukturprüfung zeigt der Ausgabeausschnitt nicht. |
| Android und iOS | **nicht geprüft**, kein Gerät. Es gibt kein `ios/`-Verzeichnis. |
| Flutter-UI visuell | nicht verglichen |
| Doc-Umfang | `ui/doc/spec` (ca. 800 KB) nur über `README` und `ENTSCHEIDUNGEN` erfasst. Die arc-ADRs und die Spezifikation stichprobenartig gelesen, nicht vollständig. |

## A. Spezifikation gegen Anforderungen

### A1. Konzeptabdeckung
| Konzept | Spec/ADR | Prototyp belegt? |
|---|---|---|
| T1 Tool = Ordner | ja, aber 4–5 Dateien plus eingechecktes `.g.dart` | teilweise (A2) |
| T2 keine Registry | generierte Registry **eingecheckt** | `tool_entries.g.dart` importiert alle `run.dart`, nicht deferred |
| T3 Reihenfolge | ja (`order`, `sortMode`) | nein |
| T4 Plugin im Kleinen | Spec ja | **Multitool und Zahlenfolge widerlegen es** (D1) |
| T5 Encode/Decode | `codecModeField` plus `ToolCodec` | ja, gut |
| T6 Assets | generierter `pubspec`-Block | **nicht belegt**, keine Assets im Prototyp |
| U3 Tabs, Verlauf | ja | Tabs nicht persistiert (D2) |
| U5 i18n | ARB je Tool plus Generator | ja. Suchbegriffe stehen aber noch hartkodiert in der Definition. |
| Q1 Fehler | ja | Dialog hartkodiert Deutsch, kein Opt-in-Bericht (D6) |
| Q2 UI-Tests | `pumpTool`-Harnisch | **kein Harnisch**, nur eigenständige `testWidgets` |
| P1 Flavors | ADR-0022 | **nicht vorhanden** (`com.example.gcw_app`, keine `productFlavors`, kein iOS) |
| P2 Server | ja | läuft, aber **kein Schema je Tool** (D5) |
| P3 Deeplink | ja | nur `parseToolLink(Uri.base)`, keine Routen, kein `go_router` |
| P4 Lazy Loading | `deferred` je Tool | **keinerlei `deferred`** im Code |
| U7 Spezialkomponenten | ADR-0012 bis 0018 | Koordinaten ok, Karte, Tabelle und Painter fehlen. Der Status steht selbst auf „(Papier, unverifiziert)“. |

### A2. Widersprüche innerhalb der Spezifikation
- **TOOL-006** sagt „kein Runner“. **TOOL-031** führt `tool_runners.g.dart` (`id → run`). Der Prototyp tut beides: ROT-13 hat keinen Runner, die anderen Tools haben einen.
- **TOOL-031** sagt, `tool_entries.g.dart` importiert nur Definitionen. Der Prototyp importiert alle `run.dart`. Der „Hinweis zur Umsetzung“ erklärt das für zulässig. Das ist aber genau die „Datei mit Abhängigkeit auf alle Tools“, die T2 verbietet.
- **TOOL-016** verlangt `tool<Id>…`-Schlüssel. Der Prototyp nutzt `tool.rotation_rot13`, `member.x` und `divide.numerator`.
- **TOOL-002** nennt `texts`, `groups` und `order`. Der Prototyp hat `titleKey`. `groups`, `order`, `capabilities`, `subRoutes` und `examples` gibt es nicht.
- **Neues Koordinatenformat** hat drei verschiedene Antworten: `zielbild` §9 sagt `coords/formats/<name>/…` als Feldtyp. `zielbild` §15 sagt `logic/coordinate_formats.dart`. Der Prototyp nutzt `contrib/coordinate_formats.dart`.
- **Multitool:** `zielbild` Szenario 5 sagt `tools/crypto/<decoder>/multi_tool.dart` plus generierte `multi_tool_members.g.dart`. Der Prototyp hat eine zentrale Datei `core/src/multitool.dart`.
- **Zielbild-Aufbau:** `zielbild.md` hat 327 Zeilen und besteht ab §12 aus „Nachtrag“-Protokollen. Der Kopf nennt „ADR-0001…0034“, es gibt aber 37. Das ist kein bereinigtes Zielbild.
- **`anforderungen.md`:** Der Kopf nennt U1–U8, Q1–Q5 und P1–P6. Die Summentabelle zählt 25 IDs, ohne U8 und Q5. `README.md` nennt „11 adressiert, 16 teilweise“, `anforderungen.md` nennt 9/16. **T1, die Kernanforderung, steht nur auf „teilweise“.**
- **Abweichungen von AGENTS.md:** `prototype/` statt `mini/`. `ADR-0036` hat 9,5 KB (Vorgabe: 1–2 Seiten). `review/` und `uebergabe.md` sind zusätzliche Ablagen. Das Handbuch enthält Arbeitsdokumente (`ui-abgleich`, `bestand`, `offene-fragen`).
- **Spikes:** Der Code wurde gelöscht, nur die READMEs bleiben (AGENTS 5.4 verlangt kleinsten Code plus README). S-8 „drei Flavors bauen“ ist damit nicht nachvollziehbar, und der Prototyp hat keine Flavors.

### A3. Szenarien 1–14 gegen den Prototyp
| Nr. | Stand |
|---|---|
| 1 | ok, aber 5 Dateien plus generierte Datei (`definition`, `model`, `run`, `codec`, `en.arb`) |
| 2 | **nicht belegt.** `flags/data.dart` ist eine Dart-Konstante, keine Bilder, kein `config.file`. `flag_lookup` ist von Hand geschrieben, nicht generiert (ADR-0025). |
| 3 | **teilweise.** Ein neues Mitglied berührt zwei Listen plus ARB. „Vorkommen suchen“ fehlt. |
| 4 | ok, am besten belegt |
| 5 | **nicht erfüllt** (D1) |
| 6 | ok (ARB). Crowdin-Roundtrip nicht gezeigt. |
| 7 | **nicht erfüllt** (D2) |
| 8 | teilweise (D6) |
| 9 | nur Parsing |
| 10 | nicht belegt |
| 11 | ok |
| 12 | teilweise (kein Harnisch) |
| 13 | nicht belegt |
| 14 | `SecretStore` und `KeyValueStore` als Wrapper vorhanden, ok |

## B. Architekturqualität und Vereinfachung

**Stärken:**
- Der Kern ist flutterfrei, `Result` und `JobEvent` sind sealed.
- Es gibt eine einheitliche Ausführung für Tool, Server und Job.
- Das Codec-Prinzip (die Richtung wird einmal im Kern ausgewertet) ist gut.
- Die Rückverfolgung über ADR-, Regel- und Test-IDs ist durchgängig.

**Verstöße gegen Clean Architecture und SOLID, am Code belegt:**
1. **Dependency Inversion.** `core/src/coords.dart` importiert `tool_entries.g.dart`. Ein Vertrag hängt damit von der Generator-Ausgabe ab, die alle Tools kennt.
2. **`src/` mischt Verträge und Fachinhalt.** `multitool.dart` (Decoder), `sequence_family.dart` (Folgen) und `symbols.dart` sind konkrete Tool-Inhalte im Kern-Verzeichnis. Das macht T4 zunichte.
3. **Open/Closed.** `FieldKind` ist ein geschlossenes Enum (`coordinate`, `multi`, …). Ein neuer Feldtyp ändert Kern-Enum und `ToolPage`.
4. **Single Responsibility.** `ToolPage` ist 15 KB und kennt Koordinatenzustand (`_coordFormat`, `_partController`). Sie enthält tief verschachtelte Ternaries und feste Schlüssel wie `'member'`, `'format'`, `'subtype'`, `'mode'`.
5. **Typisierung.** `ModelFactory = Object Function(Map)`, im Tool dann `model as XModel`. `ToolBody<M>` und `ToolDefinition.schema: Object` sind faktisch ungenutzt.

**Komplexität, die ohne Funktionsverlust wegfallen kann:**
- **Zu viele Typen für einen Tool-Vertrag.** Es gibt `ToolDefinition`, `ToolMeta`, `ToolEntry`, `ToolRunner`, `JobToolRunner`, `ToolCodec`, `RunnerFn` und `ModelFactory`. `ToolMeta` kopiert `ToolDefinition` Feld für Feld. Eine typisierte Klasse `Tool<M>` mit `parse(Map) → Result<M>` und `run`/`runJob` genügt. Das behebt außerdem D5 und D6.
- **Zu viele generierte Artefakte.** Die Spezifikation führt 14 Dateien (`*.g.dart`, `text/*.g.dart`, `openapi.g.dart` und weitere). Sie sind eingecheckt. Jeder Tool-PR ändert damit eine zentrale Datei, was ein Merge-Hotspot ist und gegen T1 und T2 spricht. Besser: **nicht einchecken**. Ein Generatorlauf als Setup-Schritt, als Pre-Run-Hook und in der CI. Der Drift-Test entfällt dann.
- **Zu viele Rollen und Regeln.** 37 ADRs, 463 plus 74 Regeln, 16 Spec-Kapitel für Teil A. Sieben ADRs sind Korrekturen früherer ADRs (0024→0034, 0031→0032 und weitere). Sie gehören in die Ursprungs-ADRs gefaltet. Die Spezifikation sollte auf eine „Pflichtkern“-Liste (ca. 60 Regeln) reduziert werden.
- **Das Muster `definition.dart` / `model.dart` / `run.dart` / `codec.dart` / `en.arb`** ist bei trivialen Tools zu schwer. Das Modell kann ein Record sein. Die Trennung `definition` / `run` ist nur für Deferred Loading nötig und sollte so begründet werden.
- **Mehrere Pfade für eine Sache.** `execute()` (Runner), `codec.apply` (Kern) und `createEntry().run` sind drei Wege, ein Ergebnis zu erzeugen.

## C. Handbuch

**Gut:**
- 26 Kapitel mit einheitlichem Kopf (Status, „Betrifft“, Spec-Links).
- Hell/Dunkel-Umschalter, einheitliches Layout, Diagramme rendern.
- Dart/Flutter-Referenz und Glossar sind für Einsteiger sinnvoll.
- Die Kommentare in `result.dart`, `job.dart` und `server.dart` erklären Sprachmittel gut.

**Mängel:**
1. **Aussagen widersprechen dem Code.**
   - `00-einstieg.md`: „sechs Tools“ (es sind 8) und `cd refactoring\arc\mini` (existiert nicht).
   - `55-ui.md` §6: „Theme-Wahl wird gespeichert“ (nein). §8: „UI-Spezifikation noch nicht Teil des Handbuchs“ (ist sie, unter `html/ui/`).
   - `20-neues-tool.md`: „Ein neues Tool ist ein Ordner. Sonst nichts.“ (3 bis 5 Dateien plus Generatorlauf plus geänderte Generatordatei.)
   - `20-neues-tool.md`: Das Beispiel nutzt `?? 0` für Eingaben, obwohl dasselbe Kapitel „keine stillen Defaults“ lehrt.
   - `20-neues-tool.md`: `schema: 'DivideSchema'` bleibt unerklärt, es ist ein Platzhalter-String.
   - `20-neues-tool.md` §3.4: „Texte im Prototyp noch zentral“ (der Generator sammelt sie bereits).
2. **Screenshots.** Alle 330 stammen aus dem HTML-Papierprototyp, **keiner aus dem Flutter-Prototyp**. Angesehen: `liste-alle-handy`, `tool-caesar-einstellungen-handy`, `symboltabellen-raster-handy`. Die Zuordnung ist teils schwach:
   - `symboltabellen-raster-handy` passt zu Kapitel 22.
   - `liste-alle-handy` (A–Z-Liste von Chiffren, mit Favoriten und Häufig/Zuletzt) steht in Kapitel 21 „Familien“, zeigt aber keine Familie.
   - `tool-caesar-einstellungen-handy` steht in Kapitel 58 „Erweiterungspunkte“ und zeigt nur die Einstellungen eines Tools.
   - `start-neu-web` suggeriert Favoriten und Zuletzt, die der Prototyp nicht hat.

   Bildunterschriften müssen „Zielbild (UI-Prototyp)“ vs. „Flutter-Prototyp“ unterscheiden. Echte Screenshots des Flutter-Prototyps (Headless-Chrome reicht) fehlen. Außerdem fehlt eine Seite „UI-Refactoring im Überblick“, die Bestandsaufnahme, Konzept und Prototyp verbindet und auf das eingebettete UI-Handbuch verweist.
3. **Lücken im Handbuch** (ohne Treffer in `handbuch/src`, in der Spec aber vorhanden): Zwischenablage, Willkommen/Profile, Sichern und Laden, Startseite und Suche als UI. Favoriten tauchen nur dreimal auf. Karte und Tabelle sind nur kurz behandelt.
4. **Redundanz.**
   - Arbeitsdokumente als HTML-Seiten (ca. 130 KB: `ui-abgleich`, `bestand`, `anforderungen`, `offene-fragen`).
   - `index.html` ist identisch mit `00-start.html` im UI-Unterordner, und `handbuch.css` liegt dreimal vor.
   - Überschneidungen: 10/16/18 (Architektur, Qualität), 12/20/21/58 (Tool-Modell, neues Tool, Familien, Erweiterungen), `zielbild` §9 und die Kapitel.

## D. Prototyp

**Läuft:** Web-Build, Server (`dart run`), Tests, Analyse. Android und iOS sind ungeprüft (iOS fehlt ganz).

| Nr. | Befund | Beleg |
|---|---|---|
| D1 | Multitool: neuer Decoder = `core/src/multitool.dart` + `options`/`optionLabels` in der Definition + zwei ARB-Zeilen. ROT-13 ist zweimal implementiert (`rot13Text`, `rotate13`). Zahlenfolgen analog: `definition.dart` und `sequence_family.dart` führen dieselben Mitglieder. | `multitool.dart`, `multi_tool/definition.dart` |
| D2 | **Jedes Öffnen eines Tools erzeugt einen Tab** (`_openTool` → `_open.add`). Das verletzt D16 („öffnet ohne Tab“). Tabs und Felder werden nicht persistiert, das gilt auch für Theme und Sprache (nur die Schriftstufe wird gespeichert). Die Bottom-Bar listet alle Tabs, das skaliert nicht. | `tab_host.dart`, `main.dart` |
| D3 | Kein Deferred Loading, Web = ein Bundle. P4 ist unbelegt. | `grep deferred` nur in Kommentaren |
| D4 | Flavors, iOS und Deeplink-Routing fehlen. `flutter_secure_storage` ist eingebunden (Wasm-Blocker, Einzelmaintainer-Risiko), aber ohne UI-Demo. | `build.gradle.kts`, Build-Ausgabe |
| D5 | Server: `schema` ist nur ein Platzhalter-String. Defektes JSON liefert **500** (`FormatException`). Ein falscher Typ (`{"input":5}`) liefert **500** und gibt die Exception-Meldung zurück. Erwartet wären 400/422. Zudem gilt: Die Listen-Route `GET /tools` filtert `omitted` nicht, ungetestet, da kein Tool `omitted` ist. | HTTP-Tests, `server.dart` |
| D6 | Stille Defaults: `num.tryParse(raw) ?? 0`, `values[...] as String? ?? ''`. Der Fehlerdialog (`main.dart`) ist hartkodiert Deutsch, der Text bei `FlutterError.onError` ist leer (`'Framework-Fehler: '`), es gibt kein Opt-in-Berichten. | `tool_page.dart`, `main.dart` |
| D7 | `ToolPage._title` baut `'tool.${id}'` zusammen, entgegen L10N-002. Die Suche prüft nicht den übersetzten Titel, nur ID, Kategorie und englische `keywords`. Dazu der Tooltip `'back'` (Englisch, nicht lokalisiert). | `tool_page.dart`, `home_page.dart` |
| D8 | Tests: Es gibt weder `pumpTool` noch einen generischen Smoke je Tool. Die in `prototype/README.md` genannten `job_test.dart` und `job_ui_test.dart` existieren nicht. Die Architekturtests prüfen per Substring (auch in Kommentaren). Sie prüfen weder `dart:io` im Kern noch Tool-zu-Tool-Importe. | `architecture_test.dart` |
| D9 | `prototype/README.md` ist veraltet: „sechs Tools“, Tests 20/8/14 (real 28/10/25), „Tabs mit gespeichertem Zustand“, „Tab-Wechsel bricht ab“ (`IndexedStack` hält Tabs lebendig), ein Rest-`\n` im Markdown. | README |
| D10 | UI-Nähe nach AGENTS 7.5 nicht erreicht. Es gibt keine Willkommensseite, keine Favoriten, keine A–Z-Liste, keine Sheets (Teilen, Verlauf) und keine 4-Ziele-Navigation. Die Sprache wird über einen AppBar-Knopf umgeschaltet. Die bewussten Abweichungen (`flutter/material` statt `material_ui`, Texte in einer Dart-Map) sind dokumentiert und vertretbar. Noto Sans und Courier Prime in `theme.dart` nicht gefunden. | `tab_host.dart`, `theme.dart` |
| D11 | Kommentare: Kern-Dateien sind gut für Einsteiger erklärt. In `tool.dart`, `tool_page.dart`, den Tool-`run.dart` und dem Server-Router stehen kaum Erklärungen zu Flutter-Konzepten. Kommentare sind deutsch (UI-Spec R4: Englisch). Querverweise wie `TL-39`, `EXT-022` oder `THM-33` sind ohne Spec nicht lesbar. | Quelltext |

Zusatz: Der Server ist eine 12-KB-Datei mit globalem Zustand und handgeschriebenem Router. Für ein Anschauungsobjekt ist das ok, ein Hinweis im Code dazu fehlt.

## E. Maßnahmen für die andere AI (nach Priorität)
1. **Prototyp korrigieren (Szenarien belegen):**
   - Decoder- und Folgenlisten in die Tool-Ordner verlegen, je eine Quelle, Optionen aus der Mitgliederliste ableiten, `src/multitool.dart` und `src/sequence_family.dart` entfernen. Den Generator um `contrib/multi_tool.dart` erweitern.
   - Tab-Verhalten nach D16: Tool öffnen ohne Tab, „In neuem Tab“, Persistenz von Tabs und letztem Stand pro Tool (`v1/…`) mit Restart-Test.
   - Theme und Sprache persistieren.
2. **Typisierten Tool-Vertrag einführen** (`Tool<M>` mit `parse → Result<M>`). Damit entfallen die Casts, die stillen Defaults und die Server-500er. Server und Handbuch (`20-neues-tool`) anpassen.
3. **Serverfehler:** Defektes JSON → 400, falscher Typ oder falsches Feld → 422 problem+json, keine Exception-Texte. Je Tool ein Schema aus `FieldSpec` ableiten und Tests ergänzen.
4. **Generator-Entscheidung** per neuem ADR: nicht einchecken, Run-Hook, `deferred` im Prototyp für mindestens zwei Tools nachweisen und die Web-Teildateien messen. Die Dateien aus TOOL-031 auf die tatsächlich genutzten reduzieren.
5. **`core/src` bereinigen:** nur Verträge dort. `coords.dart` darf die generierte Datei nicht importieren, sondern eine injizierte Liste nutzen.
6. **`ToolPage` zerlegen:** Feld-Renderer-Registry im `ui_kit` (sealed `FieldSpec` statt Enum). Den Koordinatenzustand in `GcwCoordinateField` verlagern. Lokalisierte Strings für Fehlerdialog und `back`. Fehlerdialog mit Opt-in-Bericht. Suche über übersetzte Titel und ARB-Keywords.
7. **Tests:** `pumpTool`-Harnisch plus ein generischer Smoke je Tool aus `toolEntries`. Die im README genannten Job-Tests ergänzen oder streichen. Architekturtest: `dart:io` im Kern, Tool-zu-Tool-Importe, Kommentare ausnehmen.
8. **P1, P3 und Symboltabellen** zeigen: Flavors (mindestens Android), Pfadrouten mit Deeplink-Test, eine Symboltabelle mit Asset-Ordner und generiertem Pubspec-Block. Sonst im Zielbild und im Handbuch ehrlich als „unbelegt“ kennzeichnen.
9. **Spezifikation:** Widersprüche aus A2 auflösen (TOOL-006/031, TOOL-016, Koordinatenformat-Ort, Multitool-Ort). Spec auf einen Pflichtkern verdichten. Die ADR-Korrekturketten in die Ursprungs-ADRs falten. `zielbild.md` auf das konsolidierte Bild reduzieren (§12–15 entfernen). `anforderungen.md` auf eine Zählung bringen und `README` angleichen.
10. **Handbuch:**
    - Die falschen Aussagen aus C1 korrigieren.
    - Bildunterschriften „Zielbild“ vs. „Prototyp“ ergänzen und echte Screenshots des Flutter-Prototyps einfügen.
    - Kapitel „UI-Refactoring im Überblick“ und die Lücken aus C3 ergänzen.
    - Arbeitsdokumente aus dem Handbuch nehmen oder in einen „Anhang“ verschieben.
    - Kapitel 10/16/18 und 12/20/21/58 zusammenführen oder klar gegeneinander abgrenzen.
    - Die Kapitel mit „Ein Ordner, sonst nichts“ ehrlich zählen.
11. **Hygiene:** `prototype/README.md` und `00-einstieg.md` aktualisieren (Pfad, Zahlen). Spike-Code wieder ablegen oder die Aussage in `spikes/README.md` abschwächen. Entscheiden, ob `flutter_secure_storage` im Prototyp bleibt.
