# Architektur-Review R5 (B): Clean Architecture, SOLID, Komplexität, Erweiterbarkeit
Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Review-Bericht · Datum: 2026-12-02 · Betrifft: Z1, T1–T6, U1–U7, Q1–Q4, P1–P5, AGENTS §5.1/§5.8/§8

Methode: Spec (`spec/01, 02, 03, 15, 17, 18`, Teile von `05, 13`), `zielbild.md`, ADR-0036/0037/0040 und die
Prototyp-Quellen (`prototype/packages/gcw_core|gcw_app|gcw_server`, `gcw_core/tool/gen.dart`) per Suche und
Stichprobe gelesen. Nicht gelesen: alle 43 ADRs vollständig, Handbuch (844 Dateien), `spec/ui/`. Nichts ausgeführt
(keine Builds/Tests). Zählungen stammen aus `Get-Content`/`Select-String` auf den genannten Pfaden.
Zeilennummern beziehen sich auf den Stand am Berichtsdatum und können um ±2 abweichen (Dateien wurden ohne
Zeilenmarker gelesen; wo ich keine genaue Zeile ermitteln konnte, steht nur der Dateiname).

## 1. Kurzfazit

**Note 3 (befriedigend), Tendenz 2–.** Der Kerngedanke ist tragfähig und für ein Hobbyprojekt richtig gewählt:
flutterfreier Kern, Tool als Datenbeschreibung (`ToolDefinition`/`FieldSpec`) plus kleine Verhaltensklasse,
`sealed` für Tool-Art, Feldart, Ausgabe und Job-Ereignis, Ports (`KeyValueStore`, `AssetSource`, `SecretStore`),
eine Composition Root je Auslieferung, ein Server ohne Tool-spezifische Zeile. Der Prototyp belegt das mit 11 Tools.

Abzüge, kurz:

1. **Der Beleg ist schmal, die Regelmenge riesig.** 472 Spec-Regeln und 43 ADRs (3.156 Zeilen) stehen 11 Tools,
   2 `ToolBody`-Varianten (Spec: 8) und ~20 Testdateien gegenüber. Die Spec nennt ~110 verschiedene Testdateien als
   Prüfweg; im Prototyp gibt es etwa 20 davon. Ein Großteil der "MUSS"-Regeln ist heute nicht prüfbar.
2. **Der innere Kern hängt von seinen Plugins ab.** `src/fields.dart` importiert die generierten Registries
   (`format_registry.g.dart`, `unit_registry.g.dart`, `alphabet_registry.g.dart`), die wiederum die Tool-Ordner
   importieren. Das verletzt die Abhängigkeitsregel innerhalb des Kerns und macht den Kern ohne Generatorlauf
   nicht kompilierbar.
3. **Zielbild ist teilweise veraltet** (Diagramme §3–§5 beschreiben `ToolModel/ToolField/ToolHost/Repositories`,
   ADR-0042 hat das ersetzt). Die Doku ist als Nachtragskette gewachsen; die ADRs 0003/0010/0011/0021/0024/0028/0036/0037
   sind "teilweise ersetzt". Wer das Tool-Modell verstehen will, muss mindestens ADR-0003, 0020, 0033, 0039, 0042,
   Spec 02, 17 und Zielbild §16 zusammenlesen.
4. **Erweiterbarkeit ist nicht ganz "ein Eintrag".** Multitool-Eintrag und Zahlenfolge brauchen je zwei Listen
   mit denselben IDs plus ARB-Text; das Multitool hat zusätzlich eine dritte Liste (`defaultValue` in der Definition).
   Koordinatenformate, Einheiten, Alphabete haben keine explizite Reihenfolge, obwohl TOOL-035/EXT-032 sie verlangen.
5. **Tool-Arten sind nicht orthogonal.** `CodecTool` kann weder asynchron (Assets) noch lang laufend sein.

Stark: Fehlerkonzept (`Result`/`AppException`, zentrale Validierung), Job-Stream (Abbruch = Abo kündigen), Server
(ein Weg über `ToolEntry.runValues`), Generator ohne Fremdabhängigkeit (352 Zeilen), `architecture_test.dart`
als Wächter, Verzicht auf Reflection/`build_runner`.

## 2. Frage 1: Clean Architecture und SOLID

### 2.1 Clean Architecture

| Aspekt | Beleg | Urteil |
|---|---|---|
| Flutterfreier Kern | `gcw_core/pubspec.yaml` ohne Flutter-Dependency; `gcw_core/test/architecture_test.dart` prüft `package:flutter`, `dart:ui`, `dart:io`, `gcw_app`, `gcw_server` per Textsuche | erfüllt. Prüfung ist Textsuche mit grober Kommentarentfernung (`stripComments`, trennt an `//` auch in Strings wie `'https://…'`); ausreichend, aber nicht robust |
| Abhängigkeitsregel app/server → core | Imports in `gcw_app/lib` und `gcw_server/lib` zeigen nur auf `package:gcw_core/gcw_core.dart`; `gcw_server/test/architecture_test.dart` prüft Flutter/App | erfüllt |
| Schichten *innerhalb* des Kerns | Domain, Anwendungsfälle (`ToolEntry.runValues`, `validateValues`), Tool-Plugins (`tools/**`), generierte Verdrahtung (`*.g.dart`) und Ports liegen in **einem** Paket `gcw_core` ohne Richtungsprüfung außer "Tool importiert kein Tool" und "definition.dart importiert nur Daten" | **teilweise.** Siehe B-02, B-03 |
| Frameworks hinter Schnittstellen | `KeyValueStore`/`PrefsKeyValueStore`, `AssetSource`/`RootBundleAssetSource`/`FileAssetSource`, `SecretStore`/`SecureSecretStore` (`flutter_secure_storage` nur dort) | erfüllt. Ausnahme: `material_ui` wird direkt in allen App-Dateien importiert (Austauschbarkeit des UI-Frameworks ist kein Ziel, das ist vertretbar) |
| Composition Root | `gcw_app/lib/src/services.dart` (`AppServices.standard()`), `gcw_app/lib/main.dart`; `gcw_server/lib/server.dart` (`GcwApi`) | erfüllt für die Plattformadapter. **Aber** die generierte Tool-Verdrahtung (`tool_summaries.g.dart`, `tool_entries.g.dart`) liegt im Kern. ARC-005 ("Composition Root ausschließlich in app/server") ist damit streng genommen verletzt. Ist begründet (T2: Generator pro Paket, Tools liegen im Kern), steht aber nicht als Abweichung im ADR-0002/Spec 01 |
| Pragmatik ("Reine Funktion bleibt Funktion") | `divide/run.dart`: 36 Zeilen, ein `if`; ROT-13: 5 Dateien (`definition`, `model`, `run`, `codec`, `l10n/en.arb`) + `_common/rot13.dart` | **Zeremonie für triviale Tools**, siehe B-07 |

### 2.2 SOLID (je Buchstabe)

| | Beleg in der Spec | Beleg im Code | Urteil |
|---|---|---|---|
| **S** | ARCH-008; `tool_page.dart` Kopfkommentar listet `ToolForm`, `buildField`, `JobController` | `ToolPage` 359 Z. mit `_ToolPageState` (~244 Z.) vereint Lifecycle, Snapshot-Debounce, Verlauf-Speichern, Layout. `_TabHostState` in `tab_host.dart` (Zeilen ~55–387, ~330 Z.) hält Ziel, Verlauf, Nutzung, Favoriten-Listener, Link-Öffnen, Koordinaten-Default und Shell-Layout | teilweise (B-12). Kern: `fields.dart` (313 Z.) enthält Feldarten **und** Validierung **und** `FieldValues`; vertretbar, weil `sealed` eine Datei erzwingt |
| **O** | ARCH-009; EXT-001ff.; TOOL-001 | Neues Tool/Format/Folge/Einheit: kein Edit an zentralen Dateien (Generator). Aber: neue `FieldKind` = `fields.dart` + `_check` + `field_renderer.dart` + `openapi.dart` (4 Stellen, bewusst breit per ARCH-014). Neuer Erweiterungspunkt = Zeile in `gen.dart` (`_extensionPoints`) + Typdatei + `FieldKind` + `FieldValues`-Getter + Renderer + OpenAPI | erfüllt für Einträge, **nicht** für neue Erweiterungspunkte (B-09) |
| **L** | ARCH-010, TOOL-024 | `CodecTool`/`CalcTool`/`JobTool` sind keine austauschbaren Untertypen, sondern drei Geschwister unter `sealed Tool`. `ToolEntry.runValues` macht `switch (tool)`. Das ist sauber (kein LSP-Bruch), aber `CodecTool` hat engeren Vertrag (sync, kein `ctx`) als `CalcTool` (B-06). `InMemoryAssetSource` wirft `StateError` bei fehlendem Pfad, `FileAssetSource` (Server) wirft vermutlich `FileSystemException` (**unverifiziert**): kein einheitlicher Fehlervertrag für `AssetSource` | teilweise (B-14) |
| **I** | ARCH-011 (≤ 5 Methoden) | `KeyValueStore` hat 6 Methoden (`readString`, `writeString`, `readStringList`, `writeStringList`, `remove`, `keys`), überschreitet ARCH-011 selbst. `AppServices` ist ein 11-Felder-Bündel (`history, usage, favorites, secrets, clipboard, storage, assets, now, newId, tools, loadTool`), das `ToolPage`, `TabsController`, `JobController` komplett erhalten | verletzt (B-11) |
| **D** | ARCH-012, ARCH-013 | `Clock`, `IdGenerator`, `ToolLoader` als Funktionstypen injiziert; Stores nehmen `KeyValueStore`. Aber: `FavoritesStore`, `HistoryStore`, `UsageStore` sind konkrete Klassen im Bag, `FavoritesStore extends ChangeNotifier` (Flutter) hängt am Port; globale Zustände in `main.dart` (`messengerKey`, `_lastNotice`, `_dialogOpen`) und `l10n.dart` (`_catalogs`) | erfüllt für Persistenz und Zeit, schwach für UI-Zustand (B-13) |

### 2.3 Begründete und unbegründete Abweichungen

| Abweichung | begründet? |
|---|---|
| `FieldKind` geschlossen (`sealed`) statt offener Widget-Registrierung | begründet (ADR-0042, Compiler erzwingt Vollständigkeit) |
| `ValueNotifier` aus UI-Spec FW-11 durch App-seitige `ToolForm` ersetzt | begründet (DELTA-032) |
| Generierte Verdrahtung im Kern | begründet implizit, aber nicht als Abweichung von ARC-005 dokumentiert (B-03) |
| `fields.dart` → `*.g.dart` | **nicht begründet**, Gegenteil der Leitplanke (B-02) |
| `KeyValueStore` mit 6 Methoden vs. ARCH-011 | nicht begründet (B-11) |
| JOB-011 (Isolate) vs. Prototyp (Hauptisolate) | nicht begründet im Code, Prototyp-Lücke (B-20) |
| Zielbild §3/§5 vs. ADR-0042 | Dokumentationsfehler (B-04) |

## 3. Frage 2: Optimierung und Komplexität

### 3.1 Wo die Architektur Komplexität hat, die Maintainer bezahlen

Konzeptzählung (Spec/Prototyp): 3 Tool-Arten (+`CustomBody`-Ausnahmeliste ≤ 15), 8 `ToolBody`-Varianten
(Prototyp: 2), 9 `FieldKind`s, 4 `ToolOutput`-Varianten (Spec: mehr), 4 `JobEvent`, 4 Erweiterungspunkte
mit je eigenem Typ + Generator-Eintrag, Familien (`FamilyBody`), `subRoutes`, 6 generierte Dateitypen + Asset-Block
in `pubspec.yaml`, 470 Regel-IDs in 17 Namensräumen, 43 ADRs. Für ~800 Tools ist "Daten statt Code" richtig; die
**Menge der Konzepte** ist aber höher als nötig.

Die größten Kosten-Treiber:

| Treiber | Kosten für Maintainer | Verlustfreie Vereinfachung |
|---|---|---|
| Zweilisten-Muster `members_data.dart` + `members.dart` (Zahlenfolge, Multitool) | je Eintrag zwei Dateien mit gleicher ID, Konsistenztest nötig (`members_consistency_test.dart`); der Grund (definition.dart darf keine Logik ziehen, TOOL-023) betrifft nur Deferred-Ladung kleiner Funktionen | B-08: Eine Quelle, Generator oder Test leitet die andere ab, oder Funktionen ins Startbundle |
| Drei "Referenz"-Feldarten `UnitFieldKind`, `AlphabetFieldKind`, `CoordinateFieldKind` + je Getter in `FieldValues` + je Fall in `_check`/Renderer/OpenAPI | jeder neue Erweiterungspunkt = 6 Änderungsstellen | B-09: ein `RefFieldKind(point)` mit Katalog-Lookup, Katalog als Parameter |
| Codec/Calc/Job als drei Basisklassen mit unterschiedlichen Signaturen | Tool-Autor muss Art wählen; falsche Wahl später = Umbau (B-06) | Eine Basisklasse mit `modes` (Richtungen) und einheitlichem `run`, `longRunning` als Metadatum |
| Vier getrennte Spec-Prüfwege, die nicht existieren | Regeln sind nicht durchsetzbar; Review-Kapazität ist der Engpass | B-01: Regelzahl auf prüfbare Regeln reduzieren |
| Dokumentationsumfang: 43 ADRs (3.156 Z.), Spec 1.342 Z. in 19 Dateien, Zielbild 337 Z. mit 5 Nachtragsabschnitten, Handbuch 844 Dateien | Reviewkapazität; mehrere Quellen für dieselbe Aussage | B-04, B-05 |
| Generator-Ausgabe nicht eingecheckt (ADR-0040) | Frischer Checkout ist ohne `dart run tool/gen.dart` nicht analysierbar; IDE-Start, `flutter run`, CI und Agents müssen es kennen | B-10 |
| Konstanten-/Alphabet-/Einheiten-Beiträge liegen in beliebigen Tool-Ordnern (`contrib/`) | "Wo liegt die Konstante π?" ist nur per Suche beantwortbar | B-15 |

### 3.2 Wo Struktur fehlt

- Kein Codegenerator-Vertrag für `contrib`-Dateien außer Namenskonvention + Regex (`gen.dart`: `…Contributions` per `contains`). Eine umbenannte Liste fällt erst bei `gen.dart` auf; das ist ok, aber der Prüfer ist ein Regex (B-16).
- Kein typsicherer Zusammenhang zwischen `FieldSpec('input', …)` in `definition.dart` und `values.text('input')` in `run.dart` (zwei String-Literale je Feld, 800 Tools). Fehler wird erst zur Laufzeit/Test sichtbar (B-17).
- Persistenzschlüssel (`'v1/settings/locale'`, `'v1/tabs/…'`, `'v1/favorites'`) stehen als Literale in `main.dart`, `tab_host.dart`, `tabs_controller.dart`, `favorites.dart`, `history.dart`, `usage.dart`; kein Schlüsselkatalog, obwohl STATE-008 ein Schema vorgibt (B-18).
- Fehlerkonzept: Spec verlangt `ErrorCenter`, `AppLog` (ARC-016/017); im Prototyp gibt es beides nicht, die Logik steckt als Top-Level-Zustand in `main.dart` (B-19).

### 3.3 Kostenbewertung nach AGENTS §1/§5.1 (kleines Team, Review knapp)

Positiv: "Standard vor Eigenbau" ist eingehalten (kein `build_runner`, kein `get_it`, kein `go_router` im Prototyp,
nur `shared_preferences`, `flutter_secure_storage`, `material_ui`). Der Generator ist ein Skript ohne Abhängigkeit.

Negativ: Die Dokumentationslast ist hoch. Jede Entscheidung existiert in ADR, Spec, Zielbild und Handbuch. Das
widerspricht §12.1 Nr. 2 ("Verweisen statt kopieren") und §7.1 ("Nichts doppelt schreiben"). Ein neuer Maintainer
braucht realistisch mehrere Stunden, bis er das Tool-Modell sicher bedient; die **Checkliste Neues Tool**
(`spec/12-checklisten.md`) ist der wichtigste Einstieg, nicht die ADRs.

## 4. Frage 3: Erweiterbarkeit am Code geprüft

Alle Pfade relativ zu `prototype/packages/gcw_core/lib/`. "Generiert" = `*.g.dart`/Asset-Block (nicht eingecheckt bzw. vom Generator geschrieben).

| Szenario | Dateien, die der Autor anfasst | Zentrale/versteckte Stellen | Urteil |
|---|---|---|---|
| Neues Tool (z. B. ROT-13) | neuer Ordner `tools/<kat>/<id>/` mit `definition.dart`, `model.dart`, `run.dart`, `l10n/en.arb` (+ `codec.dart`, `logic/` nach Bedarf). ROT-13 real: 5 Dateien + `_common/rot13.dart` | Generator: `tool_summaries.g.dart`, `tool_entries.g.dart`, `texts*.g.dart`; **Gruppe `group.letter_codes` muss als Textschlüssel in `common_en.arb` existieren** (Gruppen-ID = Schlüssel, TOOL-012). Eine neue Gruppe berührt also eine zentrale ARB-Datei (unverifiziert, ob `group.*` in `l10n/common_en.arb` steht: Datei hat 80 Zeilen; ich habe sie nicht geöffnet) | erfüllt, mit Zeremonie (B-07) |
| Neue Zahlenfolge | `members_data.dart` (1 Zeile `Choice`), `members.dart` (1 Map-Eintrag + Funktion), `l10n/en.arb` (`member.<id>`) im Ordner `tools/numbers/number_sequences/` | keine; "n-te Zahl" und "Vorkommen suchen" entstehen aus `NumberSequenceTool.run` | erfüllt (3 Stellen in 3 Dateien). `findInSequence` setzt **monoton steigende** Folgen voraus und bricht bei 10.000 ab; nicht-monotone Folgen (z. B. Collatz) brauchen eigenen Code. Das ist Tool-Inhalt, aber die Familienabstraktion trägt nicht jede Folge (B-21) |
| Neues Koordinatenformat | Eintrag `CoordinateFormatInfo` in `tools/coords/coordinate_format/contrib/coordinate_formats.dart` (oder neue `contrib/coordinate_formats.dart` in beliebigem Ordner) + `coord.*` Texte in `l10n/en.arb` | **Reihenfolge = Pfadreihenfolge** der Beitragsdateien (`gen.dart`, `_files(...)..sort()`); `validateValues` nimmt `coordinateFormats.first.key` als Default (`fields.dart`), `tab_host.dart` ebenfalls (`_coordinateFormat = coordinateFormats.first.key`). Ein neuer Ordner, der alphabetisch vor `coordinate_format/` sortiert, ändert still den Default und die Auto-Erkennung | **erfüllt für Einträge, T3 verletzt** (B-05) |
| Multitool-Eintrag | `members_data.dart` (`Choice`), `members.dart` (Map-Eintrag + Funktion), `l10n/en.arb`, **und** `definition.dart` (`defaultValue: ['rot13','atbash']`, dritte ID-Liste) wenn er vorausgewählt sein soll | `defaultValue` in `multi_tool/definition.dart` ist eine dritte, von Hand zu pflegende Liste derselben IDs | **T4 ("Einzeiler") nicht erfüllt**: 3 Dateien, 3 ID-Nennungen (B-08) |
| Konstante / Einheit / Alphabet | Eintrag in `contrib/constants.dart` / `unit_categories.dart` / `alphabets.dart` irgendeines Tool-Ordners + Texte `constant.<key>`, `unit.<key>`, `alphabet.<key>` in dessen `en.arb` | Reihenfolge = Pfadreihenfolge, kein `order`-Feld in `ConstantInfo`/`UnitCategory`/`AlphabetInfo` (Suche `order` in `src/constants.dart`, `alphabets.dart`, `units.dart`, `coords_types.dart`: 0 Treffer), obwohl TOOL-035 und EXT-032 ein explizites `order` verlangen | Eintrag leicht, Reihenfolge nicht explizit (B-05) |
| Symboltabelle | Prototyp: `flag_lookup` als **`FormBody`-Tool** mit `assets/flags.json`; Zielbild: Ordner `symbol_tables/<key>/` mit `TableBody`/`PainterBody`. Weder `TableBody`, `PainterBody`, `symbol_tables/` noch Bild-ZIP-Pfad existieren im Prototyp (Suche: 0 Treffer) | Asset-Block in `gcw_core/pubspec.yaml` wird vom Generator geschrieben (`gen.dart` Abschnitt 4). Das ist eine **versionierte Datei, die der Generator ändert**, steht aber in ARC-010 unter "nicht eingecheckt" (Widerspruch, B-10) | **nicht belegt** für die 300+ Tabellen (B-22) |
| Zweite Sprache | `l10n/app_<locale>.arb` im Kern; Generator erzeugt `texts_<locale>.g.dart` (deferred) | keine | erfüllt |
| Externe Lib tauschen | `flutter_secure_storage` nur in `secret_store.dart`, `shared_preferences` nur in `prefs_key_value_store.dart` | keine | erfüllt |

Versteckte zentrale Stellen (zusammengefasst):

1. `gen.dart` `_extensionPoints` (4 Zeilen) für jeden neuen Erweiterungspunkt.
2. `FieldKind`-`switch`es in `fields.dart` (`_check`), `field_renderer.dart` (`buildField`), `openapi.dart` (Zeile ~137), `tool_form.dart` (2×, Zeilen 31/170).
3. `ToolOutput`-`switch`es: `result_view.dart` (2×), `json.dart` (3×: `outputJson`, `outputType`, `outputValueSchema`), plus Server/Test-Stellen. Neue Ausgabeart = ≥ 6 Stellen (bewusst, ARCH-014, aber die drei Server-Switches in `json.dart` sind zusammenlegbar, B-23).
4. `tool_tile.dart` Zeile 23: `static IconData iconFor(String category) => switch (category) {…}`: **zentrale Fallunterscheidung über Kategorien** in der App (String-Switch, nicht erschöpfend prüfbar). Neue Kategorie = Edit an App-Datei. Das widerspricht ARCH-009 und TOOL-008 (keine zweite Liste). Siehe B-24.
5. `AppDestination { start, tools, favorites, tabs }` und `_destinationPage()`: Rahmen, gewollt.

## 5. Frage 4: Konsistenz Spec ↔ ADR ↔ Zielbild ↔ Code

| Nr | Spec/ADR sagt | Code/Zielbild sagt | Fundstelle |
|---|---|---|---|
| a | `ARC-016/017`: `ErrorCenter` und `AppLog` vor allem anderen installieren | Beide Typen existieren nicht (0 Treffer). `installErrorHandlers()` in `main.dart:50`, Zustand als Top-Level-Variablen | B-19 |
| b | `UI-023`: Renderer `GcwNumberInput`, `GcwSwitch`, `GcwUnitInput`, `GcwAlphabetChoice`, `GcwCoordinateInput` | Es gibt `GcwTextInput`, `GcwChoice`, `GcwCoordinateField`, `GcwMultiSelectField`. Flag/Zahl/Einheit/Alphabet rendern mit `SwitchListTile`/Standardfeldern (`field_renderer.dart:76`) | B-25 |
| c | `STATE-034`: Favoriten sind eine **Menge ohne eigene Reihenfolge**, alphabetisch angezeigt | `favorites.dart` Z. 3: "geordnete Liste … neue Favoriten ans Ende" | B-26 |
| d | `JOB-011`: `runJob` in einem Isolate | `job_controller.dart` ruft `runValues` auf dem UI-Isolate (0 Treffer für `Isolate`/`compute`) | B-20 |
| e | `TOOL-035`/`EXT-032`: Erweiterungspunkte mit explizitem `order` | Typen haben kein `order`; Generator nutzt Pfadsortierung | B-05 |
| f | `ARC-010`: generierte Dateien nie eingecheckt; zusätzlich der markierte Asset-Block in `pubspec.yaml` | Der Asset-Block steht in der eingecheckten `gcw_core/pubspec.yaml` und wird vom Generator **überschrieben** (`gen.dart`: `File('pubspec.yaml').writeAsStringSync`) | B-10 |
| g | `TOOL-009` und `TOOL-010` sagen dasselbe (Ausgabe nicht einchecken, Generator vor Analyse); `STATE-038` kommt in Spec 03 **zweimal** vor (Zeile 61 und 63); 472 Regelzeilen, 470 eindeutige IDs | Dubletten | B-27 |
| h | `ADR-0037` Zeile 5: "App-Adapter `flutter_secure_storage` entfällt bis zum ersten Bedarf" (teilweise ersetzt durch ADR-0042) | `gcw_app/pubspec.yaml` enthält `flutter_secure_storage: ^9.2.4`, `secret_store.dart` und `_SecretTokenCard` in `settings_page.dart` existieren | B-28 |
| i | Zielbild §3 Sequenzdiagramm `ToolHost→ToolModel.createModel()`, §4 Flowchart mit `ToolRegistry`, `tool_runners.g.dart`, `server_catalog.g.dart`, `families.g.dart`, `app_en.arb`; §5 `ToolModel/ToolField/Repositories` | Spec 02 (TOOL-031): `tool_summaries.g.dart`, `tool_entries.g.dart`, `texts*.g.dart`, `<punkt>_registry.g.dart`; ARC-026 ENTFALLEN ("Kern hält keinen reaktiven Zustand") | B-04 |
| j | `ADR-0042`/Spec 02 TOOL-006: Codec-Richtung nur über `mode` | `validateValues` setzt `mode ?? 'encode'` (`fields.dart`). Das ist ein im ADR benannter Startwert, wirkt aber wie ein stiller Default und widerspricht dem Wortlaut von Q1 ("keine stillen Default-Werte"). Server/OpenAPI zeigt es als nicht-`required` | B-29 |
| k | Spec 18 Kopf: "`ui_kit`" und "`platform`" als Schichten (ARC-003/006/007) | `gcw_app/lib/src/ui_kit/` existiert, `platform/` nicht (Adapter liegen flach in `src/`) | niedrig, in B-12 enthalten |
| l | `ARC-027`: Zielbild zählt "ADR-0001…0040"; Repo hat 43 ADR-Dateien (inkl. 0041, 0042 nach Freeze) | Zielbild Kopf `zielbild.md` Z. 4 | in B-04 enthalten |
| m | Spec nennt ~110 Prüf-Testdateien | Prototyp: 20 Testdateien. Existiert nicht u. a.: `imports_test`, `bootstrap_test`, `capability_test`, `generated_test`, `forbidden_api_test`, `services_test`, `permission_test`, `pubspec_test`, `golden_test`, `isolate_runner_test`, `job_*_test` (außer Server-`api_test`) | B-01 |

Bestätigt konsistent: Persistenzschlüssel `v1/history/index|<id>`, `v1/usage/<toolId>`, `v1/tabs/…` (Spec STATE-008/038, Code
`history.dart:67`, `usage.dart:18`, `tabs_controller.dart`); Server-Schema (`/tools`, `/tools/<id>`, `/tools/<id>/jobs`,
`/jobs/<id>`, problem+json, 202/409/429) entspricht JOB-016…025 laut `server.dart`; Fehlerabbildung `statusFor(error.kind)` in `json.dart:85`.

## 6. Frage 5: Code-Qualität aus Architektursicht

| Thema | Befund |
|---|---|
| Größte Dateien | `tab_host.dart` 558, `tool_page.dart` 359, `gen.dart` 352, `fields.dart` 313, `app_test.dart` 300, `api_test.dart` 310, `main.dart` 269, `settings_page.dart` 250, `tabs_controller.dart` 250, `theme.dart` 244. Keine Datei sprengt 600 Zeilen. Bei 800 Tools wachsen aber nur Tool-Ordner, nicht diese Dateien |
| Importe | Keine Cross-Tool-Importe, `definition.dart` importiert nur `tool.dart`, `fields.dart`, `members_data.dart`, `*_registry.g.dart` (Test erzwingt). Keine Flutter-Importe im Kern. `services.dart` importiert `gcw_core.dart` doppelt (`as core` und ungeprefixt); kosmetisch |
| Dokumentationskommentare | Sehr hoch (Einsteigerkommentare in Kern und App). Gut für Neueinsteiger; erhöht aber Dateigröße (z. B. `tool.dart` zur Hälfte Kommentar) und Pflegeaufwand. Kommentar in `tool_summaries`-Doku über `1056` Tools stammt aus früheren Messungen (nicht mit 800 aus AGENTS §1 abgeglichen) |
| Duplikat | `ToolDefinition.acceptedKeys` (`tool.dart`) und `validateValues` (`fields.dart`) berechnen dieselbe Menge zulässiger Schlüssel unabhängig (`member`, `mode`, `format`, `subtype`). Zwei Wahrheiten, TOOL-041 verlangt eine (B-17b) |
| Unnötige Abstraktion | `ToolEntry` als getypter Adapter ist nötig (Typlöschung). `resultEvents(...)` verpackt auch synchrone Codec-Ergebnisse in `Stream<JobEvent>`; für den Server-Sync-Pfad wird danach `.where(...).first.timeout(...)` benutzt, um den Stream wieder in ein Ergebnis zu verwandeln (`server.dart` `_runSync`). Ein `Future<Result>`-Pfad für Nicht-Job-Tools wäre einfacher (B-06) |
| Fehlende Abstraktion | Schlüsselkatalog für Persistenz (B-18), `ErrorCenter` (B-19), Katalog-Parameter für `validateValues` (B-02) |
| Typsicherheit | `(checked as Ok<Object>).value` (`fields.dart`, Ende von `validateValues`) ist ein Cast statt Pattern-Match; `FieldValues.text()` castet mit `!`. Laufzeitfehler bei Tippfehler in Feld-ID. `AppException.fields` ist `Map<String, Object?>` (untypisiert, aber klein) |
| Testbarkeit | Gut: `InMemoryKeyValueStore`, `InMemoryAssetSource`, `test_services.dart` (feste Uhr/IDs). `architecture_*_test` lesen Quelltext per `Directory('lib')`/`Directory('packages/…')`-Fallback (CWD-abhängig). Tests der App nutzen `toolEntries` (alle Tools sofort) statt `loadTool` (`test_services.dart:27`): testet den Deferred-Pfad nicht |
| Textkatalog | `texts_*.g.dart` sind `const Map<String,String>` je Sprache. Englisch ist immer im Hauptbundle; bei ~800 Tools × ~5 Texte ≈ 4.000+ Einträge (Schätzung, **unverifiziert**). Für Web-Startgröße relevant (P4), Spike S-5 steht in `spikes/`, Messung am echten Umfang fehlt |
| Müll im Prototyp | Leere Datei `prototype/coordinate_formats.dart` (0 Byte) neben `pubspec.yaml`, offenbar Versehen (B-30) |

## 7. Befundliste

Schwere-Legende: kritisch = Architekturziel verfehlt oder Entscheidungsbasis falsch; hoch = prüfbare Regel/Anforderung
nicht erfüllt oder Wartungskosten dauerhaft hoch; mittel = Konsistenz/Struktur; niedrig = Kosmetik.
Pfade relativ zu `refactoring/arc/`; `P/` = `prototype/packages/`.

### B-01 · hoch · Spec-Prüfwege sind größtenteils nicht vorhanden
Fundstelle: `spec/*.md` (Spalte "Prüfweg"), `P/*/test/` (20 Dateien).
Befund: Die Spec nennt ~110 verschiedene Testdateien als Prüfweg (u. a. `imports_test`, `bootstrap_test`, `capability_test`,
`generated_test`, `forbidden_api_test`, `services_test`, `permission_test`, `pubspec_test`, `golden_test`, `isolate_runner_test`).
Der Prototyp enthält 20 Testdateien. 472 Regeln mit "MUSS" sind damit zum großen Teil nur Behauptung.
Vorschlag:
1. In `spec/README.md` je Regel-Namensraum eine Spalte "Prüfstatus: Prototyp belegt / Zielbild offen".
2. Regeln ohne realistischen Prüfweg streichen oder als "SOLL" markieren (nicht umnummerieren, `ENTFALLEN (siehe …)`, AGENTS §7.2).
3. Eine Sammeldatei `imports_test.dart` (ein Test für ARC-002…014, ARC-025, TOOL-023, ARCH-002/003) im Prototyp ergänzen, die die verstreuten `architecture_*_test`-Dateien ersetzt.
Betrifft: `spec/01, 02, 08, 15, 18`, `P/gcw_core/test/architecture_test.dart`.

### B-02 · hoch · Innerer Kern importiert generierte Plugin-Listen (Abhängigkeitsregel verletzt)
Fundstelle: `P/gcw_core/lib/src/fields.dart` Z. ~20–22 (`import '../alphabet_registry.g.dart'; '../format_registry.g.dart'; '../unit_registry.g.dart';`), `src/coords.dart` (`export '../format_registry.g.dart'`).
Befund: Der Vertrag (`validateValues`, `_check`) hängt an den Plugin-Beiträgen. Folge: (a) `fields.dart` kompiliert nicht ohne Generatorlauf, (b) der Kern ist nicht in Isolation testbar (Tests mit eigenen Formaten/Einheiten unmöglich), (c) Layer-Richtung innen→außen. Der Zyklus wird nur durch die Dateitrennung `coords_types.dart` umgangen (Kommentar dort belegt das).
Vorschlag: `validateValues` und `acceptedKeys` bekommen einen Parameter `Catalogs` (Record oder kleine Klasse: `coordinateFormats`, `unitCategories`, `alphabets`). `ToolEntry.runValues` erhält ihn aus dem Konstruktor (`ToolEntry(tool, catalogs)`), die generierte `tool_entries.g.dart`/`tool_summaries.g.dart` reicht ihn durch. Dann importiert `src/` keine `.g.dart` mehr. `architecture_test.dart` um die Regel "`lib/src/**` importiert keine `*.g.dart`" erweitern. Neue Regel-ID `ARC-030` in `spec/01-architektur.md`, ADR-0002 um Abschnitt "Abweichung/Regel" ergänzen.
Betrifft: `P/gcw_core/lib/src/fields.dart`, `src/tool.dart`, `src/coords.dart`, `tool/gen.dart`, `P/gcw_app/lib/src/tool_form.dart` (nutzt `coordinateFormats`).

### B-03 · mittel · Generierte Verdrahtung im Kern verletzt ARC-005 ohne dokumentierte Abweichung
Fundstelle: `spec/01-architektur.md` ARC-005; `P/gcw_core/lib/tool_entries.g.dart`, `tool_summaries.g.dart`; `P/gcw_core/lib/gcw_core.dart` Z. 33–36.
Befund: ARC-005 verlangt Composition Root nur in app/server. `gcw_core.dart` exportiert aber `toolEntries` (importiert **alle** `run.dart`
nicht deferred) für jeden Importeur, auch die App. Ob dart2js die ungenutzte Variable entfernt und damit Deferred-Chunks erhält, ist
**unverifiziert** (Spike S-3 testete laut Zielbild §14 deferred, aber nicht diese Konstellation: `toolEntries` und `loadTool` importieren dieselben Bibliotheken einmal normal, einmal deferred). Test `P/gcw_app/test/support/test_services.dart:27` nutzt `toolEntries` in der App-Testumgebung.
Vorschlag:
1. `tool_entries.g.dart` **nicht** aus `gcw_core.dart` exportieren, sondern als eigener Einstieg `package:gcw_core/all_tools.dart` (nur Server, Tests). Regel `ARC-031`: "`gcw_app/lib` importiert `all_tools.dart` nicht" (Test per `grep`).
2. In ARC-005/ADR-0002 die Ausnahme "generierte Tool-Verdrahtung liegt im Kern" ausdrücklich aufführen.
3. Web-Release-Build einmal messen: Chunk-Liste enthält pro Tool einen deferred Teil (Kosten: ein Lauf `flutter build web`, nur im Mini-Projekt erlaubt, AGENTS 2.6).
Betrifft: `P/gcw_core/lib/gcw_core.dart`, `tool/gen.dart`, `P/gcw_server/lib/server.dart`, `P/gcw_app/test/support/test_services.dart`, `spec/01`, `spec/02` (TOOL-036).

### B-04 · hoch · Zielbild widerspricht dem aktuellen Architekturstand
Fundstelle: `zielbild.md` Z. 45–69 (§3, `ToolModel`, `createModel`, `onChanged`), Z. 70–92 (§4, `ToolRegistry`, `tool_runners.g.dart`, `server_catalog.g.dart`, `families.g.dart`, `app_en.arb`), Z. 93–131 (§5, `ToolModel`/`ToolField`/`Repositories`), Z. 4 ("ADR-0001…0040"), Z. 258 (Freeze-Liste ohne 0036–0042).
Befund: Das Zielbild ist laut eigenem Kopf die maßgebliche Gesamtübersicht ("bei Widerspruch gilt das ADR"), zeigt aber drei Diagramme, die ADR-0042 und Spec 02/ARC-026 widersprechen. Die Korrekturen stehen nur als Nachträge §12–§16 am Ende. Ein Leser sieht zuerst das Falsche. AGENTS §12.1 Nr. 2 und §7.1 ("nichts doppelt, verweisen") sind verletzt.
Vorschlag: §3–§5 des Zielbilds neu zeichnen, entsprechend `spec/02-tool.md` (TOOL-031-Tabelle) und `spec/03-zustand.md`; §12–§15 auf je zwei Zeilen mit Verweis kürzen oder streichen. Kopfzeile auf "ADR-0001…0042" ändern. Das erzeugt keine neuen Regeln. Nach Änderung per `grep -n "ToolModel\|ToolHost\|tool_runners\|server_catalog\|families.g" zielbild.md` auf 0 Treffer prüfen.
Betrifft: `zielbild.md`.

### B-05 · hoch · Reihenfolge in Erweiterungspunkten ist implizit (T3 verletzt)
Fundstelle: `P/gcw_core/tool/gen.dart` (`_files(... )..sort()`, Sammelschleife der Erweiterungspunkte), `P/gcw_core/lib/src/fields.dart` (`coordinateFormats.first.key`), `P/gcw_app/lib/tab_host.dart` Z. ~60 (`coordinateFormats.first.key`), `src/constants.dart`, `alphabets.dart`, `units.dart`, `coords_types.dart` (kein `order`); `spec/02-tool.md` TOOL-035, `spec/17-erweiterungen.md` EXT-032.
Befund: Spec: "Erweiterungspunkte MÜSSEN explizite Reihenfolge (`order`, sonst `id`) liefern". Code: Reihenfolge = alphabetischer Dateipfad der Beitragsdatei. Beim Koordinatenformat bedeutet die Reihenfolge Auto-Erkennung (EXT-012/024) und Standardformat. Ein neuer Ordner kann beides still verändern. EXT-012 ("Reihenfolge ist die Auto-Erkennung") und EXT-032 stehen zudem im Widerspruch zueinander.
Vorschlag: `order` (int, Default 0) in `CoordinateFormatInfo`, `UnitCategory`, `ConstantInfo`, `AlphabetInfo` ergänzen; Generator sortiert danach `order`, dann `key` (nicht nach Pfad). Standardformat als Feld `isDefault` im Format (genau eines, Generator bricht sonst ab) statt `.first`. Auto-Erkennung: `detectPriority` getrennt von Anzeigereihenfolge. EXT-012 anpassen, Test in `registry_coverage_test.dart`.
Betrifft: `P/gcw_core/lib/src/{coords_types,units,constants,alphabets}.dart`, `tool/gen.dart`, `fields.dart`, `P/gcw_app/lib/tab_host.dart`, `spec/02`, `spec/17`.

### B-06 · hoch · Tool-Arten sind nicht orthogonal (Codec kann weder async noch lang laufen)
Fundstelle: `P/gcw_core/lib/src/tool.dart` (`CodecTool`: `Result<ToolOutput> encode(M)`, `decode(M)` ohne `ctx`, synchron; `CalcTool.run` hat `FutureOr` und `ctx`; `JobTool.runJob`), `ToolEntry.runValues` (`switch (tool)`); `spec/02` TOOL-006/024/030; `spec/15` JOB-001.
Befund: Richtung (Encode/Decode), Ausführungsart (sync/async/lang) und Assetzugriff sind in einer Klassenhierarchie vermischt. Typische GC-Tools (Symboltabellen-Decoder mit Assets, Brute-Force-Decoder) sind Codec **und** async/lang. Sie wären im Modell nicht ausdrückbar; das erzwingt entweder `CalcTool` mit `mode`-Feld (Rückfall in das `if (switch)`-Muster, das T5 verbieten soll) oder eine vierte Basisklasse. `CodecTool` hat zudem keinen `RunContext`, also keinen `ctx.assets`. Das Server-Sync-Pfad-Konstrukt (`_runSync`: Stream → `.where().first.timeout`) ist Folge davon, dass jedes Tool als `Stream<JobEvent>` modelliert wird.
Vorschlag: Zwei Basisklassen statt drei: `Tool<M>` mit `FutureOr<Result<ToolOutput>> run(M, RunContext)` und `JobTool<M>`. Richtung ist Metadatum in der Definition (`directions: Directions.encodeDecode`), `create(values)` bekommt die Richtung **nicht**; stattdessen implementiert ein `CodecTool<M>` (Mixin/Basisklasse) `encode`/`decode` mit `FutureOr` und `ctx`, `run` ist dort `final` und wählt anhand des geprüften `mode`. Minimaler Eingriff: in `CodecTool` beide Methoden auf `FutureOr<Result<ToolOutput>> encode(M, RunContext)` ändern und `ToolEntry.runValues` entsprechend. ADR-0042 um "Kompositionstest Codec × async × lang" ergänzen, `rot13_test` + neuer Test mit Asset-Codec (`flag_lookup` als Codec-Beispiel).
Betrifft: `P/gcw_core/lib/src/tool.dart`, `P/gcw_core/lib/tools/crypto/{rotation_rot13,base64}/run.dart`, `spec/02` (TOOL-006, TOOL-024, TOOL-030), `spec/15` (JOB-001), ADR-0042.

### B-07 · mittel · Zeremonie pro Tool (5 Dateien für ROT-13, 4 für Division)
Fundstelle: `P/gcw_core/lib/tools/crypto/rotation_rot13/` (`definition.dart` 21 Z., `model.dart` 8, `run.dart` 33, `codec.dart` 31, `l10n/en.arb` 8), `tools/math/divide/` (`definition`, `model`, `run`, `l10n/en.arb`).
Befund: `model.dart` ist bei den meisten Tools eine Ein-Feld-Klasse, die nur `create(values)` und `run(model)` verbindet. `codec.dart` und `run.dart` splitten 2 reine Funktionen. Die Dateipflicht (TOOL-001: `definition`, `model`, `run`, `l10n/en.arb`) kostet bei 800 Tools 3.200+ Pflichtdateien. AGENTS §5.8 nennt Zeremonie, die ein Tool teurer macht, rechtfertigungspflichtig (T1); ADR-0003 begründet `model.dart` nicht gegen die Alternative "Funktion `run(FieldValues)`".
Vorschlag: `model.dart` optional machen (TOOL-001 anpassen: Tool-Autor darf `FieldValues` direkt in `run` lesen oder ein Modell einführen, `Tool<M>` bekommt Default `M = FieldValues`). Reine Funktions-Tools sollen in **zwei** Dateien passen (`definition.dart` + `run.dart`) plus ARB. Optional `ToolEntry` aus einer Konstanten statt `createEntry()`-Funktion (`ToolEntry createEntry()` ist reine Zeremonie; der Generator könnte `const`-Top-Level `tool` suchen). Geschätzt: −1 Datei und −8 Zeilen pro Tool. Migration der 11 Prototyp-Tools nicht nötig (abwärtskompatibel).
Betrifft: `spec/02` TOOL-001/024/038, `P/gcw_core/lib/src/tool.dart`, `tool/gen.dart`, ADR-0003/0042.

### B-08 · hoch · "Einzeiler" für Multitool und Zahlenfolge sind Dreifach-Pflege (T4)
Fundstelle: `P/gcw_core/lib/tools/crypto/multi_tool/{members_data,members,definition}.dart`, `tools/numbers/number_sequences/{members_data,members}.dart`; `spec/02` TOOL-013/020, `P/gcw_core/test/members_consistency_test.dart`.
Befund: Multitool-Eintrag: `Choice` in `members_data.dart` **und** Funktion in `members.dart` **und** (falls vorausgewählt) `defaultValue: ['rot13','atbash']` in `definition.dart` **und** Text in `l10n/en.arb`. Das sind 3 Dateien und 3 ID-Nennungen in einem Ordner; T4 verlangt "Einzeiler". Konsistenz hängt an einem Test. Der Grund für die Trennung (definition.dart darf keine Logik importieren, damit das Startbundle klein bleibt) ist für Einzelfunktionen von ≤ 20 Zeilen kaum relevant; die Funktionen können auf `logic/`-Code zeigen, der dann ins Startbundle käme (das ist der echte Preis).
Vorschlag (Rangfolge nach Kosten):
1. Sofort: `defaultValue` für Mehrfachauswahl als `defaultValue: 'all'` (Sentinel, in `validateValues` aufgelöst) oder `FieldSpec(..., preselected: true)` pro `Choice`: entfernt die dritte Liste.
2. Mittel: `members.dart` bleibt Quelle; der **Generator** erzeugt `members_data.dart` (ID + Schlüssel `member.<id>` ergibt sich aus Map-Schlüssel, per Regex wie `createEntry`), oder umgekehrt der Test entfällt. Spannung zu "Schlüssel nie zusammensetzen" (L10N-002): Generator darf den Schlüssel erzeugen, wenn er statisch in den generierten Daten steht und der Test auf ARB prüft.
3. Alternativ: Ein `Decoder`-Datensatz `MultiToolEntry(id, labelKey, fn)` in **einer** `const`-Liste in `members.dart`, die `definition.dart` importieren darf, wenn `fn` nur auf Funktionen aus `_common/` verweist (ARCH-Regel: "definition darf `members.dart` importieren, wenn diese nur `_common/` importiert").
Betrifft: `spec/02` (TOOL-013, TOOL-020, TOOL-023), `spec/17` (EXT-037), `multi_tool/*`, `number_sequences/*`, ADR-0026/0036/0042.

### B-09 · mittel · Neue Erweiterungspunkte kosten 6 Änderungsstellen; drei Feldarten sind im Kern dasselbe Muster
Fundstelle: `P/gcw_core/lib/src/fields.dart` (`UnitFieldKind`, `AlphabetFieldKind`, `CoordinateFieldKind`; `FieldValues.unit/alphabet`), `tool/gen.dart` `_extensionPoints`, `gcw_app/.../field_renderer.dart`, `gcw_server/lib/src/openapi.dart` Z. ~137.
Befund: "Referenz auf Katalog-Eintrag" ist dasselbe Konzept (`String`-ID gegen eine generierte Liste prüfen); es hat drei Feldarten, drei Prüfzweige und Sonderlogik (`format`/`subtype`-Schlüssel nur bei Koordinaten, `categoryField` nur bei Einheiten) in `validateValues`. Irrationale Zahlen/Prüfziffern/Symboltabellen (Zielbild §15) würden je ein weiteres Kind verlangen.
Vorschlag: Ein `CatalogFieldKind(pointId)` plus Katalogschnittstelle `Catalog { String id; bool contains(String key); List<Choice> options(Map values) }`; Koordinaten-Sonderfall bleibt als eigener Kind (hat Teilfelder), Einheit/Alphabet/Konstante werden `CatalogFieldKind`. Spart je neuem Punkt Renderer-/OpenAPI-/Validierungszweig. Nur umsetzen, wenn ≥ 4 Punkte real werden (YAGNI); bis dahin in ADR-0042 als "Erwogen" vermerken.
Betrifft: `fields.dart`, `field_renderer.dart`, `openapi.dart`, `gen.dart`, `spec/05` (UI-023), `spec/17`.

### B-10 · hoch · Generator-Ausgabe nicht eingecheckt: manueller Schritt und Widerspruch zum eingecheckten `pubspec.yaml`-Block
Fundstelle: `adr/ADR-0040-generierte-dateien.md` ("Ein frischer Checkout ist ohne Generatorlauf **nicht** analysierbar; das ist gewollt"), `P/.gitignore` (`packages/gcw_core/lib/*.g.dart`), `P/tool/setup.sh`, `spec/01` ARC-010, `P/gcw_core/pubspec.yaml` Z. 12–19, `tool/gen.dart` Abschnitt 4.
Befund: (a) AGENTS §4/T2 lässt einen Generator nur zu, wenn er "im Build automatisch läuft". `flutter run`, IDE-Läufe, `flutter test` und `dart analyze` rufen `gen.dart` nicht auf; ohne Setup schlagen sie mit hunderten Importfehlern fehl. AGENTS §9 nennt "manueller Generator-Schritt" ausdrücklich als Eskalationsgrund; ADR-0040 hat das als Klasse B entschieden, ohne Eskalation. Ob es in `offene-fragen.md` als Annahme steht, habe ich nicht gefunden (Suche nach `gen.dart|Generator|setup` in `offene-fragen.md` zeigt A-03/A-04/Q-10 zu Assets/CI, nicht zu diesem Schritt; **unverifiziert**). (b) `ARC-010` sagt, Erzeugtes (inkl. Asset-Block) wird nicht eingecheckt, aber `pubspec.yaml` ist eingecheckt; der Generator verändert eine versionierte Datei, ein Tool-PR mit Asset ändert damit die zentrale `gcw_core/pubspec.yaml` (T1: "keine Änderung an `pubspec.yaml`"). (c) Neu hinzugekommene Assets werden nur nach Generatorlauf im Build sichtbar, Flutter meldet fehlende Assets zur Laufzeit.
Vorschlag:
1. In `offene-fragen.md` als Frage an Maintainer eintragen (Klasse "manueller Schritt", Standardverhalten: Setup-Skript + CI).
2. Alternativen prüfen und im ADR gegenüberstellen: (i) Dart **Build Hooks** (`hook/build.dart`, in Dart 3.10+/Flutter ≥ 3.38 stabil; im Workspace-Snapshot existiert `.dart_tool/hooks_runner` im Hauptprojekt, also vorhanden; **eignet sich laut Doku für native Assets, nicht zum Erzeugen von Dart-Quelltext, unverifiziert**); (ii) eingecheckte Ausgabe mit CI-Drift-Check (merge-konfliktanfällig, ADR-0040 verwarf es); (iii) wie jetzt mit `pre-commit`-freiem README-Befehl. Ehrliche Empfehlung: (iii) beibehalten, aber `flutter`-Wrapper `tool/run.sh|ps1` (Generator + Befehl) und einen Fehlertext in `gcw_core.dart`-Importfehlern nicht möglich, daher README-Zeile ganz oben.
3. Assets: statt Blockgenerierung eine **feste Glob-Zeile** in `pubspec.yaml` prüfen. Flutter unterstützt nur direkte Verzeichniseinträge, keine rekursiven Globs (Flutter-Doku "Adding assets": jede Ebene einzeln; **unverifiziert für 3.50**, vor Entscheidung in Doku prüfen). Wenn unterstützt, entfällt Generator-Abschnitt 4 und der `pubspec`-Widerspruch.
Betrifft: ADR-0040, `spec/01` ARC-010, `spec/02` TOOL-009/010/014/015, `offene-fragen.md`.

### B-11 · mittel · Schnittstellen zu breit: `KeyValueStore` (6 Methoden) und `AppServices` (11 Felder)
Fundstelle: `P/gcw_core/lib/src/key_value_store.dart`; `P/gcw_app/lib/src/services.dart` Z. 30–60; `spec/18` ARCH-011 (≤ 5 Methoden).
Befund: Der eigene Grenzwert wird überschritten. `ToolPage`, `TabsController`, `JobController`, `HistoryStore` erhalten das ganze Bündel (`services`), obwohl sie 1–3 Teile brauchen. Das ist ein Service-Locator mit Konstruktorinjektion; Tests brauchen ein vollständiges `inMemoryServices()`.
Vorschlag: `KeyValueStore` in `StringStore` (`read/write/remove/keys`) + `StringListStore` aufteilen oder Listen als JSON-String speichern (`readStringList` entfällt: spart 2 Methoden, kleineres Prefs-Mapping); alternativ ARCH-011 auf "typisch ≤ 7, Begründung bei mehr" lockern (billiger). `ToolPage(entry, services)` auf die benötigten Teile (`history`, `usage`, `clock`) beschränken. Nicht vor Mini-Projekt-Rückfluss priorisieren.
Betrifft: `key_value_store.dart`, `prefs_key_value_store.dart`, `services.dart`, `tool_page.dart`, `spec/18`.

### B-12 · mittel · App-Rahmen: God-Widgets `_TabHostState` (~330 Z.) und `_ToolPageState` (~244 Z.)
Fundstelle: `P/gcw_app/lib/tab_host.dart` Z. 55–387; `P/gcw_app/lib/src/tool_page.dart` Z. 81–325.
Befund: `_TabHostState` hält Ziel, Verlauf, Zuletzt-benutzt, Standardkoordinatenformat, Link-Öffnen, Favoritenlistener und Shell-Layout. Das widerspricht ARCH-008 ("Tool-Seite MUSS nur zusammensetzen"). Zudem fehlen im Prototyp die Verzeichnisse `platform/` und der Spec-Name `ui_kit` ist zwar vorhanden, aber nur ein Teil der Bausteine (B-25).
Vorschlag: `ShellController extends ChangeNotifier` für Ziel/Verlauf/Zuletzt/Koordinaten-Default; `TabHost` nur Layout. Das `_openFromLink()` in `deeplink.dart` (33 Z.) belassen. Priorität niedrig bis Mini-Projekt abgeschlossen; sonst Nachtrags-Zeile in `spec/05` statt Umbau.
Betrifft: `tab_host.dart`, `tool_page.dart`, `spec/05`, `spec/18` ARCH-008.

### B-13 · mittel · Globaler UI-Zustand außerhalb von Widgets (Fehlerhinweis, Sprache)
Fundstelle: `P/gcw_app/lib/main.dart` (`messengerKey`, `_lastNotice`, `_dialogOpen`, `navigatorKey`, `installErrorHandlers`, `showErrorDialog`, `resetErrorNoticeForTest`); `P/gcw_app/lib/src/l10n.dart` (`_catalogs`, `tr(locale, key)`).
Befund: Mutierbare Top-Level-Variablen (mit Test-Reset-Funktion) sind ein Testbarkeits- und DIP-Mangel; `showErrorDialog` öffnet eine Snackbar, nicht einen Dialog (Namensdrift). `tr(locale, key)` verlangt an jeder Aufrufstelle ein `locale` (aus `AppScope`), was U5 ("kein Funktionsaufruf-Ballast pro String") nur halb löst; ein Extension-Getter (`context.t('key')`) wäre kürzer, hätte aber statische Auffindbarkeit nur wenn `key` Literal bleibt.
Vorschlag: `ErrorCenter` (B-19) als Klasse mit Zustand; `tr` über `AppScope`-Extension (`context.tr('key')`), Schlüsselkonstanten bleiben Literale. Keine Änderung der ARB-Struktur.
Betrifft: `main.dart`, `l10n.dart`, `spec/06`, `spec/07`.

### B-14 · niedrig · `AssetSource`-Fehlervertrag uneinheitlich
Fundstelle: `P/gcw_core/lib/src/assets.dart` (`InMemoryAssetSource` wirft `StateError`), `P/gcw_server/lib/file_asset_source.dart`, `P/gcw_app/lib/src/root_bundle_asset_source.dart`.
Befund: ARC-029/TOOL-042 verbieten `StateError` für erwartete Fälle; der Port hat keinen dokumentierten Fehlertyp (LSP, ARCH-010 "gleiche Fehler"). Fehlende Datei im Server/Bundle liefert jeweils eigene Ausnahmen (**unverifiziert**, Dateien nicht geöffnet).
Vorschlag: `AssetNotFoundException(path)` im Kern; alle drei Adapter übersetzen; Contract-Test `asset_source_contract_test.dart` in `gcw_core/test` mit gemeinsamer Testfunktion.
Betrifft: `assets.dart`, beide Adapter, `spec/18` ARCH-010.

### B-15 · mittel · Besitz von Beitragsdaten unklar (`contrib/` in beliebigen Tool-Ordnern)
Fundstelle: `P/gcw_core/lib/tools/science/constants/contrib/constants.dart`, `tools/science/unit_converter/contrib/unit_categories.dart`, `tools/crypto/alphabet_values/contrib/alphabets.dart`, `tools/coords/coordinate_format/contrib/coordinate_formats.dart`; `spec/17` EXT-021/022.
Befund: Das Alphabet "az" liegt im Tool `alphabet_values`, wird aber von allen Alphabet-Feldern genutzt; die Einheiten liegen in `unit_converter`, wirken aber auf "über zehn Tools" (`units.dart`-Kommentar). Löscht jemand das Tool `alphabet_values`, verschwinden Alphabete anderer Tools. Das widerspricht dem Ordner-Prinzip ("Tool = Ordner") und ARC-008 im Geist (verdeckte Kopplung).
Vorschlag: Katalogdaten, die mehrere Tools nutzen, in `tools/<kat>/_common/contrib/` oder eigenen Ordner `catalogs/<punkt>/` legen; Generator sammelt beide Orte. Regel in `spec/17`: "Beitrag gehört dem Tool, das ihn fachlich besitzt; geteilte Daten in `_catalogs/`".
Betrifft: `spec/17` (EXT-021/022), `gen.dart`, Ordnerstruktur.

### B-16 · niedrig · Generator liest per Regex (`createEntry`, `id:`, `ToolDefinition(`, `…Contributions`)
Fundstelle: `P/gcw_core/tool/gen.dart` `_toolId` (`RegExp(r"\bid:\s*'([^']+)'")`), `_definitionName`, `contains('ToolEntry createEntry()')`.
Befund: `_toolId` nimmt das **erste** `id: '…'` der Definitionsdatei. Eine künftige Definition mit einem Feld, das vor `id:` einen benannten Parameter `id:` trägt (z. B. in `Choice(id: …)` oder Helper), liefert die falsche ID; die ID-Eindeutigkeit wird dann unbemerkt falsch geprüft. Dateien mit `ToolEntry  createEntry()` (zwei Leerzeichen) schlagen ebenfalls fehl. Der Generator liest keine Dateien mit `package:analyzer` (bewusst, 0 Abhängigkeiten); das ist vertretbar, aber die Grenze gehört in die Spec.
Vorschlag: In `spec/02` eine Regel "Die erste Zeile mit `id:` in `definition.dart` ist die Tool-ID und steht in der `ToolDefinition`" + Test in `registry_coverage_test.dart`, der `toolDefinitions.id` gegen die Regex-ID vergleicht (existiert teilweise: Reihenfolge gleich). Kein Umbau nötig.
Betrifft: `gen.dart`, `spec/02` TOOL-038, `registry_coverage_test.dart`.

### B-17 · mittel · Feld-IDs als doppelte String-Literale; doppelte Schlüssel-Logik
Fundstelle: z. B. `tools/numbers/number_sequences/definition.dart` (`FieldSpec('query'…)`) und `run.dart` (`values.choice('query')`); `ToolDefinition.acceptedKeys` (`tool.dart`) vs. `validateValues` (`fields.dart`).
Befund: Tippfehler in `values.integer('indx')` werfen erst zur Laufzeit (`!`-Cast auf null); die Spec sagt "findet der erste Test". Bei 800 Tools muss jedes Tool einen Lauftest haben (UI-Test pro Tool laut AGENTS §7.5, im Prototyp nur Smoke). Außerdem existiert die Menge zulässiger Schlüssel zweimal.
Vorschlag: (a) `acceptedKeys` löschen und `validateValues` nutzt `definition.acceptedKeys` (eine Quelle). (b) Optional: `const _input = 'input';` pro Tool; Generator-Test, der **jedes** Tool einmal mit `defaultValue`-Eingaben läuft (`all_tools_smoke_test.dart`, Spec Test-Pflicht `TEST-…`). Vorhandene `field_renderer_test.dart` iteriert über `toolEntries`, prüft aber Renderer, nicht Läufe (unverifiziert).
Betrifft: `tool.dart`, `fields.dart`, `spec/08`.

### B-18 · mittel · Persistenzschlüssel verstreut, kein Katalog
Fundstelle: `main.dart` Z. 202–229 (`'v1/settings/locale'`, `…/theme`, `…/font.level`), `tab_host.dart` Z. 77 (`'v1/settings/coord.default'`), `tabs_controller.dart` (8 Stellen `'v1/tabs/…'`), `favorites.dart:17`, `history.dart:67–68`, `usage.dart:18`; `spec/03` STATE-008.
Befund: STATE-008 gibt das Schema vor, aber jede Stelle baut den Schlüssel selbst; es gibt keine zentrale Stelle für Migration/Prune (`KeyValueStore.keys()` ist dafür gedacht, ohne Bereichsliste nutzlos). Settings werden direkt über `services.storage` gelesen, ohne `SettingsStore`.
Vorschlag: `src/storage_keys.dart` im Kern mit `abstract final class StorageKeys { static const settings = 'v1/settings/'; … }` und `SettingsStore` (typisiert: `locale`, `theme`, `fontLevel`, `defaultCoordinate`). Kleine Änderung (~60 Zeilen), ermöglicht Test "alle Schlüssel haben Präfix `v1/`".
Betrifft: `main.dart`, `tab_host.dart`, `tabs_controller.dart`, `favorites.dart`, `history.dart`, `usage.dart`, `spec/03`.

### B-19 · mittel · `ErrorCenter`/`AppLog` fehlen; Fehlerkonzept liegt in `main.dart`
Fundstelle: `spec/01` ARC-016/017, `spec/06-fehler.md`; `P/gcw_app/lib/main.dart` Z. 50–165.
Befund: Spec verlangt eine Startreihenfolge mit `ErrorCenter` vor allem anderen. Im Prototyp gibt es das nicht (0 Treffer), die Logik besteht aus Funktionen in `main.dart` mit globalem Zustand und UI-Code. Isolate-Fehler (JOB-023: "landen im `ErrorCenter`") sind mangels Isolate nicht umgesetzt. Unbehandelte Fehler im Kern (`AppException` mit `kind: internal`) werden nirgends protokolliert.
Vorschlag: `ErrorCenter` als Klasse (`report(Object, StackTrace, {handled})`, `Stream<ErrorReport>`) im Kern (reines Dart, Port `ErrorSink` für Senden); die App abonniert und zeigt Snackbar/Dialog; der Server nutzt denselben Typ für `500`. `showErrorDialog` in `showErrorNotice` umbenennen. Reihenfolge ARC-016 bleibt.
Betrifft: `main.dart`, `gcw_server/lib/server.dart` (`on Object`), `spec/01`, `spec/06`, ADR-0007.

### B-20 · mittel · Jobs laufen im Prototyp nicht im Isolate (JOB-011)
Fundstelle: `spec/15-jobs.md` JOB-011/021/023; `P/gcw_app/lib/src/job_controller.dart` (ruft `runValues` direkt; Suche nach `Isolate|compute`: 0 Treffer); `tools/jobs/slow_counter/run.dart`.
Befund: Der Prototyp belegt Abbruch per `cancel()` und Fortschritt, aber nicht den entscheidenden Punkt der Spec: CPU-lange Jobs blockieren auf Mobil sonst die UI. `pause()`-Yield (Web-Weg) wird verwendet, auf VM gäbe es Frame-Drops. Die Entscheidung, dass Tools keine Isolate-Kenntnis haben (JOB-007), hängt am Isolate-Adapter, der fehlt. Offener Punkt "Web-Job-Laufzeit" in Zielbild §11, Isolate-Pfad dort nicht genannt.
Vorschlag: Kleiner `IsolateJobRunner` im Mini-Projekt (≤ 80 Zeilen, `Isolate.run`+`ReceivePort` auf Mobil, direkter Pfad auf Web) oder JOB-011 als "Zielbild, nicht im Prototyp belegt" markieren. Letzteres kostet nichts und ist ehrlicher.
Betrifft: `job_controller.dart`, `spec/15`, `zielbild.md` §11.

### B-21 · niedrig · Familienvertrag Zahlenfolge setzt Monotonie voraus
Fundstelle: `P/gcw_core/lib/src/sequence_family.dart` (`findInSequence`, `limit = 10000`), `number_sequences/run.dart`.
Befund: "Vorkommen suchen" gilt für jede Folge (Anspruch T4), funktioniert aber nur für monoton steigende. Bei nicht-monotonen Folgen (z. B. Collatz-Länge, Zeckendorf) liefert die Suche falsche "nicht gefunden"-Fehler. Der Vertrag erlaubt keine Abweichung pro Mitglied (z. B. `find` überschreiben).
Vorschlag: `SequenceMember(fn, {monotonic = true, findFn})` als Datensatz statt nacktem `SequenceFunction`; bei `monotonic: false` nur Vollsuche bis `limit` mit Fehler `error_search_limit` statt `error_value_not_in_sequence`. Erst bei der ersten nicht-monotonen Folge nötig; als Hinweis in `spec/17` EXT-014 festhalten.
Betrifft: `sequence_family.dart`, `members.dart`, `spec/17`.

### B-22 · hoch · Symboltabellen (300+) sind im Prototyp nicht belegt; Zielbild-Modell ungetestet
Fundstelle: `spec/02` TOOL-019/032/037, `P/gcw_core/lib/tools/symbols/flag_lookup/` (`FormBody`, JSON-Asset), `src/symbols.dart` (20 Z., `SymbolEntry`), Suche `TableBody|PainterBody|CustomBody|symbol_tables`: 0 Treffer.
Befund: AGENTS §8 Szenario 2 und T6 sind der Hauptanlass für den Asset-Generator, und die Anzahl (300+ Tabellen, jeweils mehrere Bilder) ist der größte Skalierungsfaktor. Der Prototyp hat ein JSON mit Flaggen, kein Bild-ZIP, kein `TableBody`/`PainterBody`, keinen Symboltabellen-Renderer. Die Aussage "TOOL-032: `SymbolTableView` im ui_kit" ist ungeprüft; Asset-Zahl und Flutter-Asset-Verzeichnisregeln (keine Rekursion, jeder Ordner einzeln eingetragen) bei 300+ Ordnern → 300+ Zeilen im generierten `pubspec`-Block (**unverifiziert**, ob Flutter pro Eintrag Mehrkosten hat).
Vorschlag: Im Mini-Projekt eine Symboltabelle als `symbol_tables/<key>/` mit `config.file`, `logo.png`, einem ZIP mit 3 PNGs und `SymbolTableView` bauen (Szenario 2). Bis dahin TOOL-019/032/037 als "Zielbild, nicht belegt" markieren (Spec zeigt es bei TOOL-032 bereits, bei TOOL-019/037 nicht).
Betrifft: `spec/02`, Mini-Projekt, `gen.dart` Abschnitt 4, `zielbild.md` §9 (Szenario 2).

### B-23 · niedrig · Drei Server-Switches über `ToolOutput`
Fundstelle: `P/gcw_server/lib/src/json.dart` Z. 18 (`outputJson`), 36 (`outputType`), 53 (`outputValueSchema`).
Befund: Drei Funktionen mit je eigenem erschöpfenden `switch` müssen bei jeder neuen Ausgabeart gemeinsam geändert werden (ARCH-014). Ein einziger Datensatz `OutputCodec(type, schema, toJson)` je Variante würde nur einen Switch brauchen.
Vorschlag: Eine Funktion `OutputSpec describe(ToolOutput o)` mit `type`, `schema`, `json`; die anderen drei Aufrufer lesen daraus. Geringer Nutzen, nur bei Änderung mitnehmen.
Betrifft: `json.dart`, `openapi.dart`.

### B-24 · mittel · Zentrale Fallunterscheidung über Kategorien in der App
Fundstelle: `P/gcw_app/lib/src/tool_tile.dart` Z. 23 (`static IconData iconFor(String category) => switch (category) {…}`).
Befund: Neue Kategorie oder Icon pro Tool = Edit an App-Code mit `String`-Switch (kein Compilerschutz, Standardzweig). Das widerspricht ARCH-009 und TOOL-008. Spec/ADR nennen ein `icon`-Feld der Definition (TOOL-002 "im Zielbild: icon"), im Prototyp nicht vorhanden.
Vorschlag: `ToolDefinition.icon` (String-Name oder `IconRef` mit Codepoint) und `CategoryInfo` als generierter Erweiterungspunkt `contrib/categories.dart` (`order`, `iconKey`, `titleKey`); App mappt `iconKey → IconData` über eine `const Map` im ui_kit. Regel in `spec/05`.
Betrifft: `tool_tile.dart`, `tool.dart`, `gen.dart`, `spec/02`, `spec/05`.

### B-25 · mittel · UI-Kit-Bausteine weichen von UI-023 ab
Fundstelle: `spec/05-ui.md` UI-023 (Z. 46); `P/gcw_app/lib/src/fields/field_renderer.dart` Z. 12–128, `fields/coordinate_field.dart` (`GcwCoordinateField`), `ui_kit/*` (`GcwChoice`, `GcwGroupedList`, `GcwResult`, `GcwTable`, `GcwTextInput`).
Befund: Spec-Namen `GcwNumberInput`, `GcwSwitch`, `GcwUnitInput`, `GcwAlphabetChoice`, `GcwCoordinateInput` existieren nicht (0 Treffer); der Kopf von `field_renderer.dart` verweist selbst auf sie (Tabelle Z. 12), der Code nutzt Standardwidgets (`SwitchListTile`) und `GcwCoordinateField`. Weder Spec noch Code kennzeichnen das als Prototyp-Reduktion.
Vorschlag: Tabelle in `spec/05` um Spalte "Prototyp" ergänzen (belegt/ersetzt/offen) oder Namen in der Spec auf den Code anpassen (`GcwCoordinateField`). Der Rückfluss ist laut AGENTS §7.5 Teil von Runde 6.
Betrifft: `spec/05`, `field_renderer.dart`.

### B-26 · niedrig · Favoriten: Spec "Menge ohne Reihenfolge", Code "geordnete Liste"
Fundstelle: `spec/03-zustand.md` STATE-034; `P/gcw_app/lib/src/favorites.dart` Z. 3, 17–33.
Befund: Direkter Widerspruch. Der Code speichert Reihenfolge der Anlage, die Spec verbietet eine eigene Reihenfolge (UI-Quelle D17).
Vorschlag: Code anpassen (`Set<String>`, Anzeige alphabetisch nach Titel in der Favoritenseite) oder STATE-034 mit D17 abgleichen und in `ui-abgleich.md` vermerken. Prüfen, welche Seite führend ist (`refactoring/ui/` gilt für Sichtbares, daher Spec/UI führend).
Betrifft: `favorites.dart`, `spec/03`, `ui-abgleich.md`.

### B-27 · niedrig · Regel-Dubletten und Zahlen-Drift
Fundstelle: `spec/03-zustand.md` Z. 61 und 63 (STATE-038 doppelt); `spec/02` TOOL-009/TOOL-010 (gleicher Inhalt); `spec/18` ARCH-004 vs. TOOL-008; 10 `ENTFALLEN`-Zeilen; 472 Regelzeilen / 470 eindeutige IDs.
Befund: Dubletten untergraben die Aussage "stabile IDs". Der Zählstand ist je nach Dokument unterschiedlich (Zielbild nennt 1.056 Tools, AGENTS §1 800; `ToolDefinition`-Kommentare nennen 1.056).
Vorschlag: Zweites STATE-038 → `STATE-0xx` (nächste freie ID) oder `ENTFALLEN`; TOOL-010 als `ENTFALLEN (siehe TOOL-009)`. Zahlenbasis `bestand.md` zitieren statt jeweils eigene Zahl.
Betrifft: `spec/02`, `spec/03`, `spec/18`.

### B-28 · mittel · `flutter_secure_storage` im Prototyp trotz ADR-0042-Entfall
Fundstelle: `adr/ADR-0037-secrets-tokens.md` Z. 5; `P/gcw_app/pubspec.yaml` (`flutter_secure_storage: ^9.2.4`), `src/secret_store.dart`, `settings_page.dart` (`_SecretTokenCard`).
Befund: ADR-0042 hat den Adapter bis zum ersten Bedarf gestrichen; der Prototyp führt ihn samt UI. Das widerspricht AGENTS §5.1 ("Standard vor Eigenbau", Abhängigkeit nur bei Bedarf) und Q4 (schlanke Abhängigkeiten; das Paket hat laut ADR-0037 eigene Web-Besonderheiten über WebCrypto). Kein Tool im Prototyp nutzt ein Secret (Suche: nur Settings).
Vorschlag: Adapter und Settings-Karte aus dem Prototyp entfernen und `SecretStore`-Port nur als Schnittstelle + `InMemorySecretStore` belassen **oder** ADR-0037 aktualisieren ("im Prototyp belegt, Abhängigkeit akzeptiert"). Welche Variante gilt, entscheidet der Maintainer; die zweite spart Arbeit.
Betrifft: `gcw_app/pubspec.yaml`, `secret_store.dart`, `settings_page.dart`, ADR-0037, `spec/10`.

### B-29 · niedrig · Stiller Startwert `mode ?? 'encode'` und `coordinateFormats.first` in `validateValues`
Fundstelle: `P/gcw_core/lib/src/fields.dart` (`final mode = raw[modeKey] ?? 'encode';`, `raw[formatKey] ?? coordinateFormats.first.key`, `raw[subtypeKey] ?? subtypes.first`).
Befund: Drei kernseitige Ersatzwerte neben dem sauber deklarierten `defaultValue` an Feldern. Sie sind in ADR-0042 benannt, aber nicht im OpenAPI als `default` sichtbar (OpenAPI-Datei nicht geprüft; **unverifiziert**) und widersprechen dem Wortlaut von TOOL-043 ("Tools dürfen fehlende Werte nicht ersetzen" gilt nur für Tools, nicht für den Kern; Q1 verlangt "keine stillen Default-Werte" generell).
Vorschlag: Die drei Reservierten Schlüssel als echte `FieldSpec`s modellieren, die der Kern **automatisch** an die Feldliste hängt (`mode`: `ChoiceFieldKind([encode, decode], default: 'encode')`, `format`, `subtype`). Dann trägt der Default in `defaultValue` und OpenAPI, `acceptedKeys` entfällt (B-17), und die Sonderzweige in `validateValues` verschwinden.
Betrifft: `fields.dart`, `tool.dart`, `openapi.dart`, `spec/02` TOOL-039/041/043.

### B-30 · niedrig · Verirrte leere Datei im Prototyp-Wurzelordner
Fundstelle: `prototype/coordinate_formats.dart` (0 Byte).
Befund: Vermutlich Ergebnis eines Fehlkommandos; wird von `.gitignore` nicht erfasst und verwirrt neben `pubspec.yaml`.
Vorschlag: Datei durch den zuständigen Agenten/Maintainer löschen (außerhalb der Schreibrechte dieses Reviews).
Betrifft: `prototype/`.

### B-31 · mittel · ADR-Kette fragmentiert das Tool-Modell; Review-Last
Fundstelle: `adr/ADR-0003`, `0010`, `0011`, `0021`, `0024`, `0028`, `0031`, `0036`, `0037`, `0041`, `0042` (jeweils "Teilweise ersetzt durch …" oder "ersetzt durch").
Befund: Das Tool-Modell steht in ADR-0003 (121 Z.), 0020, 0026, 0028, 0033, 0034, 0039, 0042, Spec 02, Zielbild §16. Wer ADR-0003 liest, bekommt veraltete Aussagen (`ToolField`, `parse`). Die Anzahl akzeptierter Regeln pro ADR ist hoch, "Status Akzeptiert" setzt nur ein Maintainer (AGENTS §7.1): kein ADR ist akzeptiert (37× "Vorschlag"), das Review aller 43 ist Maintainer-Arbeit ohne Priorisierung.
Vorschlag: Eine Index-/Wegweiserdatei `adr/README.md` (existiert, 55 Z.) um Spalte "gilt noch / ersetzt" und "Pflichtlektüre in dieser Reihenfolge (≤ 6 ADRs)" ergänzen. Optional: ein **konsolidierter** "ADR-0043 Tool-Modell (Stand R5)", der 0003/0020/0026/0028/0033/0039/0042 ersetzt und kürzer ist (nur Entscheidung + Verweis auf Spec). Das widerspricht "nicht neu schreiben" (§12.1), verringert aber die Maintainer-Reviewlast spürbar.
Betrifft: `adr/README.md`, ADR-0003…0042.

### B-32 · niedrig · Server `500` fängt `on Object` und `GcwApi` bündelt Routing, Mapping und Ausführung
Fundstelle: `P/gcw_server/lib/server.dart` Z. 85–95, 112 `_exposed` (Neuberechnung je Request), `_find` (lineare Suche über `toolEntries` je Request).
Befund: Bei 800 Tools: O(n) je Request, vernachlässigbar. `on Object` ist als Netzgrenze begründet (Kommentar), das Fehlerereignis wird aber nirgends protokolliert (kein `AppLog`/`ErrorCenter`, B-19).
Vorschlag: Beim Start einmal `Map<String, ToolEntry>` der exponierten Tools bauen; im `on Object`-Zweig `stderr.writeln` mit Fehlerklasse (ohne Nutzerdaten).
Betrifft: `server.dart`.

## 8. Priorisierte Liste "Komplexität sparen"

| Prio | Maßnahme | Befund | Entfällt/Wirkung (Schätzung) | Aufwand |
|---|---|---|---|---|
| 1 | Zielbild §3–§5 korrigieren, Nachträge §12–§15 auf Verweise kürzen | B-04 | ~150 Zeilen weniger, eine statt zwei Wahrheiten; verhindert Fehlbild bei Neueinsteigern | niedrig |
| 2 | Spec-Prüfwege gegen vorhandene Tests abgleichen; unprüfbare Regeln zu SOLL/ENTFALLEN | B-01, B-27 | Regelzahl 470 → ~350 prüfbare; Review-Aufwand sinkt direkt | mittel (1 Durchgang) |
| 3 | `model.dart`-Pflicht aufheben, `createEntry()` durch Top-Level-Konstante ersetzen | B-07 | −1 Datei, ~−10 Zeilen je Tool (bei 800 Tools: ~800 Dateien) | niedrig (Generator + 2 Spec-Regeln) |
| 4 | Zweilisten-/Dreilisten-Muster beseitigen (`preselected`, Generator-abgeleitete `members_data`) | B-08 | Multitool/Zahlenfolge/Konverter: 1 ID-Quelle statt 2–3, Konsistenztest entfällt | mittel |
| 5 | `Catalogs` als Parameter statt `*.g.dart`-Import im Kern; `all_tools.dart` getrennt exportieren | B-02, B-03 | Kern kompilierbar ohne Generator, Plug-in-Tests möglich; Deferred-Risiko beseitigt | mittel |
| 6 | Codec/Calc zu einer Basisklasse mit `FutureOr` und `ctx` zusammenführen | B-06 | −1 Tool-Art, kein vierter Sonderfall bei Asset-Codecs, Server-Sync-Pfad ohne Stream-Umweg | mittel |
| 7 | `mode`/`format`/`subtype` als automatische `FieldSpec`s; `acceptedKeys` entfällt | B-29, B-17 | ~40 Zeilen Sonderlogik in `validateValues`, eine Wahrheit für Schlüssel | mittel |
| 8 | Asset-Block statt Generator: prüfen, ob eine feste `pubspec`-Zeile reicht | B-10 | entfällt Generator-Abschnitt 4 (~25 Zeilen) und `pubspec`-Widerspruch (nur falls Flutter es erlaubt, **unverifiziert**) | niedrig (Doku prüfen) |
| 9 | ADR-Wegweiser mit Pflichtlektüre ≤ 6; ggf. konsolidiertes Tool-Modell-ADR | B-31 | Einstieg 43 → 6 ADRs; kaum Codeänderung | niedrig/mittel |
| 10 | `flutter_secure_storage` und Settings-Karte aus Prototyp streichen oder ADR anpassen | B-28 | −1 Abhängigkeit (transitiv mehrere Plattformpakete) | niedrig |
| 11 | `CatalogFieldKind` für Einheit/Alphabet/Konstante (nur bei ≥ 4 Punkten) | B-09 | −2 Feldarten, −2 Getter, −2 Renderer-/OpenAPI-Zweige | mittel, **zurückstellen** |
| 12 | `KeyValueStore` auf 4 Methoden; `AppServices` aufteilen | B-11 | Testaufbau einfacher, ARCH-011 erfüllt | niedrig |

Nicht sparen (Struktur fehlt bzw. lohnt): `ErrorCenter` (B-19), Schlüsselkatalog (B-18), expliziter `order` (B-05), Symboltabellen-Beleg im Mini-Projekt (B-22). Diese Punkte **ergänzen** Struktur, weil sonst Anforderungen (Q1, U2, T3, T6) unbelegt bleiben.

## 9. Offene Annahmen und Unverifiziertes

- Ob `dart2js` die per `gcw_core.dart` exportierte, ungenutzte `toolEntries`-Variable aus dem Hauptbundle entfernt (B-03): nicht geprüft.
- Ob Flutter 3.50 rekursive Asset-Globs oder Verzeichnisregeln gegenüber 3.x ändert (B-10, B-22): Online-Doku nicht abgerufen (Budget); vor Entscheidung prüfen.
- Ob Dart Build Hooks Dart-Quelltext erzeugen dürfen (B-10): nicht geprüft.
- Inhalt der ARB-Dateien (`common_en.arb`, `app_de.arb`), `openapi.dart`, `file_asset_source.dart`, `root_bundle_asset_source.dart`, `job_controller.dart` (nur per Suche), ADR 0001–0035 (außer Auszügen) und Handbuch: nicht vollständig gelesen.
- Frühere Reviews (`review/*.md`) nur gelistet, nicht gelesen; Befunde können dort schon als erledigt geführt sein. Ich habe die genannten Stellen im Code selbst geprüft.
- Alle Aussagen zu Tool-Anzahl beziehen sich auf den Prototyp (11 Tools); Skalierung auf 800 Tools ist nur durch Spike-Angaben im Zielbild (S-4b: 1.056 Definitionen in 1,6 s) gestützt, nicht von mir geprüft.
