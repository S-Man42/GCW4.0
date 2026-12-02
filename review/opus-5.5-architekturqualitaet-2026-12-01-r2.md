# Architekturqualität r2 (Claude Opus 5.5)

Hinweis: KI-unterstützter Review, nicht reviewt
Status: Entwurf · Datum: 2026-12-01 · Betrifft: alle

**Grundlage:** `review/opus-5.5-architekturqualitaet-2026-12-01.md`, aktueller Arc-Stand (`spec/`, `adr/ADR-0037`) und Prototyp `prototype/packages/**` (Dateien bis 12:51).

**Methode:** gezielte Lesungen und `Select-String`, nur lesend.

## 1. Vollständigkeit (V-1 … V-10)

| Punkt | Status | Beleg | Rest |
|---|---|---|---|
| V-1 ADR-0037 | **geschlossen – mein Befund war falsch.** Die Datei existiert (`adr/ADR-0037-secrets-tokens.md`, 12:19). Mein Suchmuster `-Filter 'ADR-003[7-9]*'` unterstützt keine Zeichenklassen | ADR-0037 | Die Prüfung von `flutter_secure_storage` nach 5.6 ist nur ein Satz („aktiv, BSD-3“). Maintainer-Lage und Release-Takt sind **unverifiziert** |
| V-2 Bereiche | geschlossen | STATE-008 (`usage`, `v1/<bereich>/<familie>/<member>`, Secrets nicht im `KeyValueStore`), STATE-023 | – |
| V-3 Zwischenablage | geschlossen | STATE-030 = 10/7 | – |
| V-4 Delta Familie | geschlossen | DELTA-031 | – |
| V-5 Mitgliedszustand | geschlossen | STATE-031 | – |
| V-6 Symboltabellen | geschlossen | TOOL-032 (`TableBody`/`PainterBody`, `SymbolTableView` als Renderer) | – |
| V-7 Ellipsoid/API | geschlossen | EXT-023 | – |
| V-8 Pfadkollision | geschlossen, **neuer Widerspruch** | EXT-036 | EXT-036 nennt eine „`FamilyBody`-Familie“; TOOL-028/ADR-0033 kennen **keinen** `FamilyBody` (0 Treffer in `spec/02-tool.md`, `ADR-0033`). Der Prototyp führt ihn als `ToolBody`-Variante (`gcw_core/lib/src/tool.dart:22`) |
| V-9 Bereiche | **offen** | `zielbild.md:309` EXT-001–034 (Ist ≥ 036); `spec/README.md:31/32/42/46` TOOL-…032 (Ist 035), STATE-…030 (031), DELTA-…030 (031), EXT-…035 (036); `handbuch/README.md:15/16/22/28` ARC-…027, TOOL-…032, STATE-…022, EXT-001–018 | nachziehen |
| V-10 Alle Daten löschen | **offen** | STATE-021 nennt weiter nur „Einstellungen, Tool-Zustände, Verlauf, Tabs und Favoriten“ und den falschen Rückverweis `ui:ST-233–236` | Zähler, geteilte Daten, Zwischenablage, `SecretStore` ergänzen |

**Urteil Vollständigkeit: inhaltlich ja, redaktionell nein.** Alle Konzeptlücken mit Gewicht (V-1–V-8) sind geschlossen. Offen sind zwei redaktionelle Punkte (V-9, V-10) und ein neuer Minor-Widerspruch (`FamilyBody`). Teil 2 folgt.

**Prototyp-Nachweis:**
- Verlauf: Record je Schlüssel, Speichern beim Schließen bzw. Pausieren, sensible Felder gefiltert.
- Fehlerfang: alle drei Hooks (`main.dart:22/35/39`).
- Multitool: alle ausgewählten Decoder (`multi_tool/run.dart:16–18`).
- Zahlenfolgen: `compute` je Mitglied, kein `switch` (`sequence_family.dart`).
- Koordinaten: `parts`, Untertypen GK1–5, `CoordinateParseMode.whole/prefix` (`coords.dart:8, 70–100`).

Rest-Abweichungen der Demo (keine Spec-Lücken):
- `CoordinatePart` ist nur `numeric: bool`, nicht nach EXT-022 typisiert.
- Die Multitool-Liste liegt zentral in `src/multitool.dart` und liefert `String → String`; Optionen fehlen.
- Server-Jobs laufen im Hauptisolat (kein `Isolate` in `server.dart`, vgl. JOB-011 für die App).

## 2. Architektururteil (5 Zeilen)

1. Die **Schichtung ist sauber und prüfbar:** flutterfreier Kern, App und Server hängen nur nach innen, Adapter hinter Kern-Schnittstellen (`SecretStore`, `AssetSource`, `KeyValueStore`), Architekturtests vorhanden.
2. **OCP ist die Stärke:** Erweiterungspunkte, generierte Register und `sealed`-Varianten machen „neue Sache = ein Eintrag“ messbar.
3. **SRP und DIP sind die Schwäche im Konkreten:** Die Tool-Seite droht zum Gott-Widget zu werden (Prototyp `tool_page.dart` 612 Zeilen). Der Prototyp umgeht `KeyValueStore` und die Zeitquelle. Handgepflegte Exportlisten sind ein zentraler Punkt je Tool.
4. Zentrale geschlossene Typen (`ToolOutput`, `ToolBody`, `FieldKind`) sind bewusste Knoten: Eine neue Variante berührt Renderer, Server-Serialisierer, Schema und Tests. Das ist stabil, aber teuer und muss als Playbook festgehalten sein.
5. **Gesamt: tragfähig für 800+ Tools und wenige Maintainer, mit Auflagen.** Reifegrad 3,6/5. Die Auflagen sind klein (§5); die größten Restrisiken liegen in Generator, Migration und der Regelmenge, nicht in der Struktur.

## 3. Bewertung

| Kriterium | Note (1–5) | Belege (Regel/Code) | Risiko |
|---|---|---|---|
| **Clean Architecture** | **4** | ARC-001–005/012–014 (Pakete, Importrichtung, Composition Root); Architekturtests `gcw_core/test/architecture_test.dart`, `gcw_server/test/architecture_test.dart` (kein `flutter`, `dart:ui`, `gcw_app`); `SecretStore` im Kern (`src/secrets.dart`), Adapter in der App (`secret_store.dart`); ADR-0021 `AssetSource` | **Durchbrüche im Prototyp:** `history.dart`/`usage.dart` rufen `SharedPreferences.getInstance()` direkt auf statt `KeyValueStore`; die Stores entstehen im Widget-State (`tab_host.dart:43`) statt in der Composition Root (`main.dart`). Die Spec ist korrekt, der Prototyp zeigt das Muster nicht |
| **SRP** | **3** | Spec: Rahmen/`ui_kit` rendern, Tools liefern Daten (UI-008/018/022, ADR-0033); `run.dart` vs. `definition.dart` (ADR-0028) | Prototyp `tool_page.dart` (612 Zeilen): Formular, Koordinatenfeld mit Untertypen/Teilfeldern (`:467–555`), Mitgliederliste, Mehrfachauswahl, Job-Abo, Verlauf-Speichern, Ausgabeformatierung. Es fehlt eine Spec-Regel, die Renderer je `FieldKind`/Body in eigene `ui_kit`-Dateien zwingt |
| **OCP** | **4** | EXT-001–036, EXT-030 (Architekturtest gegen zentrale Listen), TOOL-031/035, generierte Register | Geschlossene Mengen `FieldKind` (`tool.dart:37`), `ToolBody`, `ToolOutput` sind gewollt nicht erweiterbar. **Prototyp-Bruch:** `gcw_core.dart` exportiert Modelle/Runner **je Tool von Hand** (16 Zeilen `export 'tools/…'`). Damit ist jedes neue Tool eine zentrale Änderung (T1/T2) |
| **LSP** | **4** | `run` und `runJob` als ein `Stream<JobEvent>` (JOB-002); `sealed JobEvent`/`ToolOutput`/`ToolBody`, exhaustives `switch` in Server (`server.dart:214/300`) und App (`tool_page.dart:166/272`); Multitool-/Familienmitglieder austauschbar über `compute`/`decode` | gering; Teilverträge ohne Laufzeitprüfung (z. B. Monotonie, EXT-025) verletzen LSP stillschweigend → Contract-Tests je Eintrag (EXT-011) |
| **ISP** | **4** | `SecretStore` (3 Methoden), `AssetSource` (2), `RunContext` (`assets` + `pause`), `ToolRunner`/`JobToolRunner` getrennt (`tool.dart:86/91`) | `ToolDefinition` ist ein Metadatensack (~17 Felder, TOOL-002). Zusammen mit Familien-/Erweiterungsfeldern droht ein „Alles-Objekt“; Gruppierung in Unterobjekte (`presentation`, `server`, `runtime`) empfehlenswert |
| **DIP** | **3** | Spec: Kern definiert Schnittstellen, App/Server implementieren (ARC-005/007, STATE-026, ADR-0004/0021/0037) | Zeitquelle und IDs nicht injiziert (Prototyp `tool_page.dart:253` `DateTime.now().microsecondsSinceEpoch` als ID); `KeyValueStore` im Prototyp nicht genutzt |
| **Kopplung/Kohäsion** | **3** | Zyklenverbot ARC-009; Cross-Tool-Verbot ARC-008/027; generierte Dateien mit fester Rolle (TOOL-031) | **Wissensduplikate:** Mitgliederlisten doppelt (Prototyp `multi_tool/definition.dart` + `src/multitool.dart`, ebenso Zahlenfolgen); Regeldubletten TOOL-020/EXT-016, COMP-021/EXT-017, UI-xxx/UIX-xxx. **UI weiß zu viel:** `ToolPage` kennt Koordinaten-Untertypen. Knoten: `ToolOutput` (App-Renderer + Server-Serialisierer + Schema) |
| **Testbarkeit** | **4** | Kern mit `package:test` ohne Flutter (TEST-003); `FakeJobRunner`, geskripteter Server-Stream (TEST-021–025); Harnisch `pumpTool`; Architekturtests; S-9 (122 ms/Tool); Prototyp: Kern 15 / Server 8 / App 12 Tests | **Lücken:** keine injizierte Uhr (Determinismus bei Verlauf/Nutzung/TTL); Migrationstests (EXT-031) noch ohne Korpus; keine Tests für generierte Exporte/Deferred; Web-Job manuell |
| **Stabilität/Langlebigkeit** | **3** | IDs + Aliase (TOOL-003, TOOL-034, EXT-031, A-08); versionierte Records (STATE-006/011); Drift-Check (TOOL-010, CI); Lockfile (ADR-0027); Wrapper-Pflicht (DEP) | `sealed`-Erweiterungen brechen absichtlich alle `switch` (gut erkennbar, aber teuer); Generator als Single Point of Failure; Abhängigkeiten mit Upgrade-Risiko: `material_ui` (Prototyp musste wegen Ink-Shader auf SDK-Material ausweichen, README), `flutter_secure_storage` (5.6 unvollständig), `go_router`, Karten-Libs; `deferred` bei 1.056 Modulen unverifiziert (F7) |

**Gesamt-Reifegrad:** (4 + 3 + 4 + 4 + 4 + 3 + 3 + 4 + 3) / 9 ≈ **3,6**. Die Spec allein läge bei etwa 4; der Prototyp zieht SRP, DIP und Kopplung herunter.

## 4. Änderungsimpact-Matrix (Zielbild laut Spec; Abweichungen des Prototyps in Klammern)

| Änderung | Betroffene Dateien/Module | Risiko |
|---|---|---|
| Theme/Tokens | `gcw_app/lib/ui_kit/theme/*`, Goldens der `ui_kit`-Bausteine; kein Tool-Ordner (UIX-THM-009, Szenario 13) | niedrig |
| Neues Tool (`FormBody`) | `tools/<kat>/<id>/{definition,model,run}.dart`, `logic/`, `l10n/en.arb`, Test; `G`: `tool_entries`, `tool_runners`, `server_catalog`, `search_index`, `openapi` (Prototyp: zusätzlich `gcw_core.dart`-Export von Hand) | niedrig (Prototyp: mittel wegen Export) |
| Neues Koordinatenformat | `coords/formats/<key>/format.dart` (parts, parse, format, subtypes, priority), Text, Test; `G`: `format_registry` | niedrig; mittel, falls ein neuer `CoordinatePart`-Typ nötig ist (→ `ui_kit`-Renderer) |
| Neue Zahlenfolge | `SequenceMember` in der Familienquelle (+ Asset bei Liste), Text, Test; `G`: Familien, Suchindex, Aliase | niedrig; mittel bei nicht-monotonen Folgen (Bereich/Prüfen) |
| Neuer Multitool-Decoder | `tools/<decoder>/multi_tool.dart` (Optionen, `keyMode`, Presets, `order`), Text, Test; `G`: `multi_tool_members` (Prototyp: zentrale Liste + Definition doppelt) | niedrig (Prototyp: mittel) |
| Neue `ToolOutput`-Variante | `gcw_core` (sealed), App-Renderer, Server-Serialisierer und OpenAPI-Schema, Harnisch/Goldens, ADR-0020-Nachtrag | **hoch** (alle exhaustiven `switch`, bewusst) |
| Neuer `FieldKind`/`CoordinatePart`-Typ | `gcw_core` (Enum/Typ), `ui_kit`-Renderer, Server-Schema (`describe()`), Harnisch `TEST-006` | mittel–hoch |
| Neue Body-Variante | ADR (TOOL-028 geschlossen), `ui_kit`-Renderer, Server-Default (ADR-0030), Tests | hoch (gewollt, ADR-pflichtig) |
| Neuer Server-Endpunkt | `gcw_server/lib/api/*`, OpenAPI (BUILD-015), `api_test`; kein Kern | niedrig–mittel |
| i18n: neue Sprache / Text | `app_<locale>.arb` (Crowdin) bzw. `l10n/en.arb` im Tool; `G`: Katalog; `ios/Info.plist` (generiert) | niedrig |
| Persistenz: neues Record-Schema | Repository + `v`-Migration (STATE-006/011), `migration_test`, ggf. Sicherung (STATE-020) | mittel (Safe-Mode bei Fehler) |
| Flutter-/Dart-Upgrade | Lockfile, `material_ui`-Pin, Web-Build (JS/deferred), Goldens | mittel (Belege: Ink-Shader-Problem im Prototyp) |

## 5. Top-5-Verbesserungen (klein, konkret)

1. **`FamilyBody` entscheiden:** in TOOL-028/ADR-0033 als achte Datenvariante aufnehmen (der Prototyp nutzt sie, EXT-036 setzt sie voraus) oder EXT-036 umformulieren. Dazu V-9 (Bereiche) und V-10 (STATE-021) nachziehen.
2. **Keine handgepflegten Sammel-Exporte:** neue Regel „Tool-Modelle/Runner werden nicht über `gcw_core.dart` exportiert; Zugriff nur über generierte Register“. In EXT-030 als Architekturtest aufnehmen. Prototyp: Export-Block durch den Generator erzeugen.
3. **Tool-Seite zerlegen:** Regel „ein Renderer je `FieldKind`, `CoordinatePart`-Art und Body im `ui_kit`; die Tool-Seite komponiert nur“, Richtwert ≤ 200 Zeilen (Review). Prototyp: Koordinatenfeld und Mitgliederliste auslagern.
4. **Zeit, IDs und Stores injizieren:** `Clock`- und `IdGenerator`-Schnittstelle im Kern; `KeyValueStore`/`SecretStore` in der Composition Root (`main.dart`) bauen und herunterreichen. Neue STATE-/ARC-Regel mit Test „kein `DateTime.now()`/`SharedPreferences` außerhalb von `platform/`“.
5. **Playbook für Knoten-Typen:** CHK-Einträge „neue `ToolOutput`-/`FieldKind`-/Body-Variante = ADR-Nachtrag + Kern-Typ + App-Renderer + Server-Serialisierer + OpenAPI + Harnisch + Golden“. Dazu Lint `exhaustive switch` (keine `default`-Zweige über `sealed`-Typen).

## 6. Offene Punkte

| Nr. | Frage | Stand |
|---|---|---|
| A1 | `FamilyBody` als Body-Variante (Empfehlung) oder Familien ohne eigenen Body? | offen |
| A2 | Gruppierung der `ToolDefinition`-Metadaten (`presentation`/`server`/`runtime`), um ISP zu wahren? | offen, Empfehlung ja (additiv) |
| A3 | `Clock`/`IdGenerator` als Kern-Schnittstellen festschreiben? | offen, Empfehlung ja |
| A4 | Server-Jobs im eigenen Isolate auch im Prototyp belegen (JOB-011 analog)? | offen |
| A5 | 5.6-Prüfung `flutter_secure_storage` (Maintainer, Releases, Transitives) im ADR-0037 belegen | offen (unverifiziert) |
| F6, F7, F8, F9, F10, E4 | Reiner Dart-Workspace, `deferred` in Größe, Web-Zeitscheiben, `rootBundle` im Hintergrund-Isolate, ui:09a-Zuordnung, Teilfeld-Schlüssel | offen |
