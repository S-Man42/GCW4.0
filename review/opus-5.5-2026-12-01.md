# Unabhängiger Review (Claude Opus 5.5)
Hinweis: KI-unterstützter Review, nicht reviewt
Status: Entwurf · Datum: 2026-12-01 · Betrifft: alle

## 1. Urteil

**Tragfähig mit Auflagen.** Die Richtung stimmt und ist gut belegt: Tool-Ordner als Quelle, Feld-IDs,
typisiertes `Result`, versionierte Records, `go_router` mit Pfad-URLs, ein Server über demselben Kern.
`bestand.md` misst sauber, statt zu raten. Zwei Grundpfeiler sind aber **nicht spezifiziert oder
technisch nicht machbar wie beschrieben**: (1) **i18n im flutterfreien Kern.** `gen-l10n` erzeugt
Flutter-Code, der Kern darf aber kein Flutter importieren (ARC-002). Definitionen im Kern können
deshalb weder `AppLocalizations` nutzen (UI-Spec FW-48/THM-53) noch typisierte Getter. (2) **Es gibt
keinen Ausgabe-/Ausführungsvertrag.** `FormBody` als Daten-Deskriptor und `ToolDefinition` (TOOL-002)
legen nicht fest, wie ein Tool rechnet und was es zurückgibt. Damit hängen generisches Rendering, das
REST-Ausgabeschema (BUILD-009) und Contract-Tests in der Luft. Dazu deuten mehrere „adressiert“-Stufen
die Anforderung nur um (T2, T6, P1, P4, P5). Die Architektur ist eingefroren, obwohl die tragenden
Spikes (Workspace, Assets im Dart-Paket, `deferred` aus dem Kern, Generator) noch nicht gelaufen sind.

## 2. Abdeckungsmatrix

| ID | Anspruch (kurz) | Status lt. `anforderungen.md` | Bewertung | Beleg |
|---|---|---|---|---|
| T1 | Neues Tool = ein Ordner | teilweise | korrekt, Begründung unvollständig | Nicht nur CustomBody-Views liegen außerhalb, sondern auch Tests (TEST-013), Symboltabellen (zwei Ordner, `zielbild.md` §9 Nr. 2) und Koordinaten-Widgets (`ui_kit`, Nr. 4) |
| T2 | Keine Datei mit Abhängigkeit auf alle Tools; Generator nur, wenn er automatisch läuft | adressiert | **falsch → teilweise** | ADR-0003: Generator wird von Hand gestartet, abgesichert nur durch einen Drift-Test; im Repo gibt es keine CI (kein `.woodpecker/`, `.forgejo/`, `.github/`). `tool_entries.g.dart` importiert alle Tools. Abw-04 selbst nennt den manuellen Schritt einen „T2-Verstoß“ |
| T3 | Reihenfolgen explizit | adressiert | korrekt mit Mängeln | `sortMode` je Definition ergibt keinen Sinn (TOOL-002); `order` als Ganzzahl über verstreute Ordner führt zu Umnummerierungen |
| T4 | Plugin im Kleinen (Multitool-Einzeiler, Folge, Format, irrationale Zahlen) | adressiert | zu optimistisch | `MultiToolMember` braucht ≥ 7 Angaben (ADR-0018), ist also kein Einzeiler; ein Format braucht ggf. eine Datei im `ui_kit` (Szenario 4) |
| T5 | Encode/Decode als Eigenschaft | adressiert | korrekt | `codec`, TOOL-006/UI-004; Name kollidiert mit `dart:convert.Codec`; Ausgabetyp fehlt (B2) |
| T6 | Assets ohne `pubspec`-Überfrachtung | adressiert | **zu optimistisch → teilweise** | ~380 Zeilen bleiben, jetzt generiert (ADR-0003 „eine Zeile je Verzeichnis“). Die UI-Spec ARC-34 (flach, **eine** Zeile) löst T6 besser und wurde verworfen (Abw-05) |
| U1 | Rahmen nach UI, GUI austauschbar | adressiert | korrekt mit Einschränkung | Gilt nur für FormBody; ≥ 94 Ausnahmen + Symboltabellen-View (UI `09a` §2, FW-106) bleiben Tool-Code |
| U2 | IDs, zentraler Speicher, kein Riesen-JSON | adressiert | korrekt | STATE-001–008; Schlüsselschema widerspricht UI ST-14/17 (§4) |
| U3 | Tabs, Werte übernehmen | adressiert | korrekt | Q-05 („verschieben“ entfällt, Maintainer-Entscheidung) |
| U4 | Persistenz neu bewerten | adressiert | korrekt | ADR-0004 mit drei Optionen |
| U5 | i18n ohne Context-Ballast, statische Schlüssel, Crowdin, Suche | adressiert | **falsch → teilweise** | B1; Suchbegriffe als `keywords` in Dart (TOOL-018) widersprechen D20 (Suchbegriffe in ARB, übersetzbar) |
| U6 | Theme-Konstanten zentral | adressiert | korrekt | UI-011–014 |
| U7 | Spezialkomponenten | adressiert | korrekt | ADR-0012–0018, COMP-001–018 |
| Q1 | Typisierte Fehler, globaler Fang, Opt-in-Bericht | adressiert | zu optimistisch | Sendekanal für den Bericht nicht definiert (UI ERR-10: Reporter = no-op); ERR-001 widerspricht ADR-0007 |
| Q2 | UI-Tests einfach, je Tool prüfbar | adressiert | zu optimistisch | 1.182 Smoke-Tests × 4 Konfigurationen (TEST-009) ohne CI; Ablage außerhalb des Tool-Ordners widerspricht CHK-028 |
| Q3 | Zeitgemäße Logiktests | adressiert | korrekt | `package:test` im Kern (TEST-003) |
| Q4 | Schlanke Abhängigkeiten, Wrapper | adressiert | korrekt mit Widersprüchen | DEP-007 vs. ADR-0011-Tabelle (kein Wrapper für `latlong2`/`image`/`archive`) |
| P1 | Varianten per Konfiguration | adressiert | **zu optimistisch** | `--dart-define` ändert weder Launcher-Icon noch -Name noch App-ID; native Flavor-Ressourcen fehlen (M9) |
| P2 | Server: Einstieg, Schema, Fehler, Konfiguration | adressiert | **zu optimistisch** | B2 (kein Ausgabevertrag), M7 (Assets im Server), M10 (501-Anteil) |
| P3 | Deeplinks Web + App | adressiert | teilweise | Konzept korrekt; Hosting, Zertifikats-Fingerprints für drei IDs, AASA nicht geklärt, keine offene Frage dazu |
| P4 | Web schnell, Lazy Loading | adressiert | **zu optimistisch** | CustomBody-Views nicht nachladbar (NAV-015/ARC-010); `deferred` unter Wasm unverifiziert; Sprachdaten 8.359 × 17 ohne `use-deferred-loading` |
| P5 | Migration hoch automatisiert, Widget-Umzug | adressiert | **zu optimistisch → teilweise** | Runde 7 optional; der Deskriptor erzwingt eine Neuformulierung aller GUIs statt eines Umzugs |
| Z1 | Rebuild oder Evolution | adressiert | korrekt | ADR-0001 mit Messwerten |
| Z2 | Stand der Technik | adressiert | teilweise | Es fehlen: gen-l10n ist Flutter-gebunden, Build-Hooks/Data Assets, `appFlavor`, Workspace-Auflösung braucht das Flutter-SDK, `deferred` unter dart2wasm |

## 3. Findings

### BLOCKER

**B1 · i18n im flutterfreien Kern ist so nicht baubar.** Beleg: ADR-0008 („`gen-l10n` erzeugt
`l.toolRot13Title`“), ARC-010 (`core/l10n/generated/` im Kern), ARC-002 (kein Flutter im Kern). Die
Ausgabe von gen-l10n importiert `flutter/widgets`, `flutter/foundation` und `flutter_localizations`.
Die UI-Spec löst Texte über `ToolTexts Function(AppLocalizations)` (FW-48, THM-53), das ist im Kern
unmöglich. Außerdem bietet gen-l10n keine Abfrage per Schlüssel, der Server braucht aber Texte nach
`Accept-Language` (ADR-0010). Auswirkung: Definitionen, Suche, Fehlertexte und Server haben keinen
gültigen Textweg. **Fix:** Neuer ADR: Ein eigener Generator macht aus den ARB-Dateien einen reinen
Dart-Katalog (abstrakte Getter + `String? lookup(String key)` je Locale) im Kern; die App kapselt ihn
in einem `LocalizationsDelegate`. gen-l10n entfällt, oder es wird nur in der App genutzt und der Kern
hält ausschließlich statische Schlüssel-Konstanten.

**B2 · Kein Ausführungs- und Ausgabevertrag.** Beleg: TOOL-002 (Liste ohne `run`/`compute`/`output`);
ADR-0006 („Felder/Layout/Aktionen“, keine Ausgabe); `zielbild.md` §7 `execute(fields, mode)` wird
nirgends definiert; BUILD-009 verlangt ein typisiertes Ausgabeschema ohne Quelle. In der UI-Spec ist
die Ausgabe ein Widget (`FormBody.output: Widget Function(BuildContext, M)`, FW-51), das wird mit
Abw-13 ersatzlos gestrichen. Auswirkung: Der generische Renderer, REST, Contract-Tests (TEST-004) und
`resultSummary` (FW-137) sind nicht umsetzbar. **Fix:** ADR-0003/0006 ergänzen: `sealed ToolOutput`
(Text, Zahl, Liste, `TableData`, Koordinate, `PainterScene`, Bytes) und
`Result<ToolOutput> run(M model)` in der Definition; `codec` liefert denselben Typ.

### MAJOR

**M1 · T2 ist umgedeutet, nicht erfüllt.** Beleg: ADR-0003 Begründung („CI, falls später“),
`offene-fragen.md` A-03, Abw-04 Konsequenz. Ein Drift-Test schlägt nur fehl, wenn jemand lokal testet.
**Fix:** Maintainer-Frage nach AGENTS §9: Codeberg-CI (Woodpecker/Forgejo Actions) mit `gen --check`
plus optionaler Pre-Commit-Hook; bis dahin T2 auf „teilweise“ setzen.

**M2 · Die Mechanik des Generators ist unklar.** Beleg: ADR-0003 („`gen_tool_entries.dart`
**importiert die Definitionen** … scannt die Ordner“). Ein Dart-Skript kann neu gefundene Dateien nicht
dynamisch importieren (keine Mirrors). Nötig sind entweder `package:analyzer` oder zwei Stufen
(Bootstrap-Datei mit allen Imports erzeugen und per `dart run` Metadaten ausgeben). Die Laufzeit ist
offen, die Datei `primes.dart` (7,2 MB) wird mitkompiliert. **Fix:** Konvention festlegen (je
`definition.dart` eine Top-Level-Konstante `toolDefinition`), Mechanik in ADR-0003 schreiben, Laufzeit
per Spike S-4 messen.

**M3 · Das Hauptargument von ADR-0002 hält nicht.** Beleg: ADR-0002 Begründung („ein Architekturtest
kann … keinen transitiven Flutter-Import verhindern“). Die Regel „Eine Nicht-View-Datei importiert
weder Flutter noch eine View-Datei“ ist induktiv und damit transitiv geschlossen. Zusätzlich beweist
`dart compile exe` des Servers die Flutterfreiheit. Auswirkung: Die teure Kombination aus Deskriptor
und geteiltem Tool-Ordner ist nicht zwingend. **Fix:** Option „Tool-Ordner inkl. `view.dart` in einem
Paket, Flutterfreiheit über Erreichbarkeit geprüft“ als echte Alternative bewerten, bevor die
Maintainer freigeben. Sie erfüllt T1 wörtlich und P5 (Widget-Umzug).

**M4 · Daten-Deskriptor statt Widget ist teuer und schon beim Entwurf über der eigenen Schwelle.**
Beleg: Abw-13; UI `09a` §2 nennt 94 Ausnahmen schon bei Widget-`FormBody`; Symboltabellen sind dort
`CustomBody` (FW-106). Prüfschwelle in ADR-0002/0006: ~10 %. Auswirkung: Im Kern entsteht eine eigene
UI-Beschreibungssprache für über 1.000 Oberflächen; P5 („Umzug funktionierender Widgets“) wird zu
einer Neuformulierung. **Fix:** Deskriptor auf echte Formulare begrenzen (Felder + `ToolOutput`) und
Widget-Views als gleichrangigen Regelfall zulassen (siehe M3).

**M5 · Reaktivität im reinen Kern ist offen.** Beleg: UI FW-11 (`ToolField extends ValueNotifier`),
FW-22 (`ToolModel extends ChangeNotifier`); arc Abw-02 ersetzt nur `@immutable`. **Fix:** Ein eigenes
`Observable`/`Listenable`-Äquivalent im Kern festlegen, dazu einen Adapter `ValueListenable` in der
App (eine Datei).

**M6 · Die schwersten Oberflächen lassen sich nicht nachladen.** Beleg: NAV-015 (`deferred` **nur** in
`tool_entries.g.dart` im Kern), ARC-010 (Generate nur im Kern), UI-009 (Views in `gcw_app`). Karte,
Painter und Datei-Tools landen im Startbundle. **Fix:** Ein zweites Generat in der App zulassen
(`custom_views.g.dart`, `deferred`), ARC-010 und NAV-015 anpassen.

**M7 · Es gibt keinen Vertrag für das Laden von Assets.** Beleg: `grep AssetSource|rootBundle` in
`refactoring/arc/` ergibt 0 Treffer, nur „Asset-Service“ in ADR-0015. Der Kern hat weder `dart:io`
noch `rootBundle`. Der Server müsste Paketpfade auflösen; `Isolate.resolvePackageUri` greift im
AOT-Binary nicht (unverifiziert). **Fix:** `AssetSource` im Kern mit App-Adapter (`rootBundle`) und
Server-Adapter (`GCW_ASSET_ROOT`), BUILD-013 ergänzen.

**M8 · Zwei normative Spezifikationen ohne Zuordnung.** Beleg: arc `spec/README.md`: „`refactoring/ui/`
… Technik nur, soweit hier bestätigt“. Hunderte ST-/FW-/ERR-Regeln stehen damit in der Schwebe; einige
werden stillschweigend ersetzt (§4). Abw-10 behauptet „keine Abweichung in der Technik“, obwohl
STATE-006/008 Schlüssel und Umschlag ändern. **Fix:** Delta-Tabelle „UI-Regel → übernommen /
ersetzt durch ARC-ID / entfällt“ für FW, ST, ERR, THM, WEB.

**M9 · P1 ist technisch unvollständig.** Beleg: BUILD-003 (Name/Logo per `--dart-define`);
`android/app/build.gradle.kts` (feste `applicationId`, eine `signingConfig`); `ios/Runner/Info.plist`
(`CFBundleName` fest „GC Wizard“); `pubspec.yaml` `flutter_icons.image_path` zeigt heute auf das
Nightly-Logo. Launcher-Icon, -Name und ID sind native Ressourcen je Flavor (Android
`src/<flavor>/res`, `manifestPlaceholders`; iOS Build-Konfigurationen und Schemes × 3, AppIcon-Sets).
`CHANNEL` doppelt `appFlavor` (Fehlerquelle). Im Web gibt es keine Flavors; bei gleicher Origin teilen
sich die Varianten den Speicher (BUILD-005). **Fix:** BUILD-001–005 um native Ressourcen erweitern,
`appFlavor` als Quelle nutzen, im Web ein Schlüssel-Präfix je Kanal.

**M10 · Der 501-Anteil liegt über der eigenen Schwelle.** Beleg: ADR-0010 („überprüfen, wenn > ~20 %
nicht schemafähig“). Schätzung: 374 Symboltabellen (Bildausgabe), dazu 31 Painter, 21 Datei, 1 Karte,
3 Jobs, 22 Segmentanzeigen (UI `09a` §2, `09b` §2, teils überlappend). Das sind etwa 430–460 von 1.182,
also **35–40 %** (Schätzung, nicht je Tool geprüft). **Fix:** Für Symboltabellen eine Textausgabe
(Symbolschlüssel) vorsehen oder die Schwelle bewusst anheben; den Anteil in ADR-0010 festhalten.

**M11 · Teststrategie: Ablage und Laufzeit.** Beleg: TEST-002/013 (Smoke-Test je Tool unter
`gcw_app/test/…`) gegen CHK-028 („keine Änderung außerhalb des Tool-Ordners“); TEST-009 (2 Größen ×
2 Textskalen). Grob 1.182 × 4 Pumps sind eher 20–80 Minuten als „schnell“ (unverifiziert). **Fix:**
**ein** parametrisierter Smoke-Test über die Registry mit `examples` aus der Definition, die volle
Matrix nur in der CI.

**M12 · Freeze vor den Spikes.** Beleg: README „Offene Technik (Runde 6)“, `zielbild.md` §11 („ändern
die Architektur nicht“). B1, M2 und M7 zeigen, dass sie es doch tun. **Fix:** Spikes S-1 bis S-5 vor
Runde 5 (Handbuch) ziehen, sonst wird das Handbuch zweimal geschrieben.

### MINOR

- **m1** `Codec` kollidiert mit `dart:convert`. Umbenennen in `ToolCodec`.
- **m2** ERR-001 („Logik MUSS `Result`“) gegen ADR-0007 („reine Berechnung darf Wert liefern“).
  ERR-001 auf Tool-Grenzen einschränken.
- **m3** DEP-007 (Wrapper für alle) gegen ADR-0011 (`latlong2`, `image`, `archive` ohne Wrapper).
  Ausnahmeliste in die Spezifikation aufnehmen.
- **m4** DEP-013 pflegt die Paketliste in einem ADR, das nach der Freigabe unveränderlich ist. Liste
  nach `packages/DEPENDENCIES.md`.
- **m5** `sortMode` gehört zur Gruppe, nicht zur Definition (TOOL-002). `order` in 10er-Schritten.
- **m6** Beispiel `code: 'tool_div_zero'` (spec 06) verletzt L10N-002 (`tool<Id>…`).
- **m7** CHK-002 nennt `flutter test` für reine Logik, TEST-003 verlangt `dart test`.
- **m8** `anforderungen.md` §6: „Soll wird in Runde 3 gefüllt“ ist veraltet.
- **m9** `longId` nutzt `runtimeType.toString()` (`lib/utils/ui_dependent_utils/common_widget_utils.dart:6–8`).
  Im Web-Release ist das vermutlich minifiziert, daher ist die Alias-Migration (A-08, STATE-017) für
  Web-Favoriten unsicher (unverifiziert).
- **m10** Exakte Pins (DEP-003) plus eingecheckter Lockfile bedeuten doppelte Pflege. Pins nur für
  `material_ui` und Git-Abhängigkeiten.
- **m11** `zielbild.md` §4: Pfeil `definition.dart → gen_l10n`; die Quelle ist aber `l10n/en.arb`.
- **m12** Szenario 6 nennt weder die aktive Locale-Liste (CHK-017) noch `CFBundleLocalizations` in
  `Info.plist`.
- **m13** Daten als Dart-Quelltext (~15 MB, `bestand.md` §1) nicht ausdrücklich in Assets überführt
  (P4). ADR-0017 bleibt vage.
- **m14** Titel der Zahlenfolgen: 5 × 37 Schlüssel oder ein ICU-Template je Familie? Nicht
  entschieden.

## 4. Widersprüche

| Ort A | Ort B | Konflikt | Auflösung |
|---|---|---|---|
| ADR-0008, ARC-010 (gen-l10n im Kern) | ARC-002 (Kern flutterfrei) | Generat importiert Flutter | B1 |
| `ui-abgleich.md` Abw-04 („manuell = T2-Verstoß“) | ADR-0003 (manuell + Drift-Test) | Selbstwiderspruch zu T2 | M1 |
| arc STATE-006/008 (`v1/…`, `{"v","data"}`) | UI ST-14/17 (`gcw.v1.…`, `{"v","t","d"}`) | Schema und Umschlag verschieden, als „keine Abweichung“ deklariert (Abw-10) | eine Fassung wählen, Abw ergänzen |
| arc ERR-003 (`code` = i18n-Schlüssel), ADR-0010 (Text per `code`) | UI ERR-12/26 (`code` ≠ `messageKey`, kein Lookup per String) | Fehlertexte per String-Lookup | B1-Katalog mit `lookup`, ERR-26 ersetzen |
| arc TOOL-018/L10N-012 (`keywords` in Definition) | UI D20 (Suchbegriffe in ARB/Crowdin) | Übersetzbarkeit der Suchbegriffe | `keywords` = ARB-Schlüssel |
| arc L10N-010, CHK-017 (aktive Liste) | UI THM-56, D1 (Sprachen datengetrieben) | neue Sprache ändert eine zentrale Liste | aktive Liste aus Dateien ableiten |
| CHK-028 | TEST-002/013 | Tests außerhalb des Tool-Ordners | M11 |
| ERR-001 | ADR-0007 Konsequenzen | `Result` überall oder nur an Grenzen | m2 |
| DEP-007 | ADR-0011 Ist-Tabelle | Wrapper-Pflicht | m3 |
| ADR-0010 (`APP_ID` per `dart-define`) | BUILD-003 (ohne `APP_ID`) | Quelle der App-ID | Flavor/nativ, M9 |
| NAV-015 / ARC-010 | UI-009, P4 | CustomBody-Views nicht nachladbar | M6 |
| ADR-0002/0006 (Schwelle ~10 % CustomBody) | UI `09a` §2 (94) + FW-106 (Symboltabellen) | Schwelle schon im Entwurf gerissen | M4 |
| README „Konsistenzcheck: spec vs. ADRs konsistent“ | diese Tabelle | Check ist nicht belastbar | Check wiederholen |

## 5. Machbarkeit und Spikes

| Frage | kleinster Test | Abbruchkriterium | ADRs |
|---|---|---|---|
| S-1 Workspace App + Kern + Server | 3 Pakete, `flutter pub get`; danach `dart pub get` mit **eigenständigem** Dart-SDK; `dart compile exe` des Servers | Server lässt sich ohne Flutter-SDK nicht auflösen ⇒ Server außerhalb des Workspace oder Flutter-SDK im Server-Build dokumentieren | 0002, 0010 |
| S-2 `flutter:`-Assets im reinen Dart-Paket | Kern mit `flutter: assets: [lib/tools/x/assets/]`, App lädt `packages/gcw_core/…` (Android + Web) | Asset fehlt im Bundle ⇒ Rückfall: Assets in der App, T1 neu bewerten | 0002, 0003 |
| S-3 `deferred` aus dem Kern unter JS und Wasm | 20 Dummy-Tools mit je 50 KB, `flutter build web` und `--wasm`, Teildateien zählen | Wasm lädt alles eager ⇒ JS als Primärziel (A-06 kippt) | 0005 |
| S-4 Generator-Mechanik und Laufzeit | 1.200 generierte Dummy-Ordner (`definition.dart` mit Konstante), Zwei-Stufen- und Analyzer-Variante | > 30 s je Lauf oder nicht deterministisch ⇒ Konvention ohne Import (nur Pfade) | 0003 |
| S-5 Reiner Dart-Textkatalog | ARB mit Platzhalter und Plural → Dart-Klasse mit `lookup`; derselbe Katalog in App und Server | ICU-Plural nicht abbildbar ⇒ `intl`-MessageFormat einbinden (dart.dev) | 0008 |
| S-6 Schema und Ausgabe | ROT-13, Division, Zahlenfolge: `describe()` → JSON-Schema, `run` → `ToolOutput` → JSON, Roundtrip | ein Feldtyp ohne verlustfreie Abbildung ⇒ Typ ergänzen, bevor migriert wird | 0003, 0010 |
| S-7 Speicher im Web | 20 Tabs × 16 KiB + 1.000 Verlaufsschlüssel in `localStorage`, Startzeit von `SharedPreferencesWithCache` | Quota oder > 200 ms Start ⇒ Verlauf je Tool bündeln (UI `hist.<id>`) | 0004 |
| S-8 Flavors komplett | `--flavor gold` für APK + iOS-Simulator: Icon, Name, ID, `appFlavor`; `assetlinks.json` mit 3 IDs | Icon/Name nicht ohne Code wählbar ⇒ BUILD-Regeln anpassen | 0010, 0005 |
| S-9 Smoke-Laufzeit | parametrisierter `pumpTool` über 50 Dummy-Tools × 4 Konfigurationen | > 1 s je Tool und Konfiguration ⇒ nur 1 Konfiguration im Standardlauf | 0009 |

## 6. Überkonstruktion und Vereinfachung (priorisiert)

1. **Deskriptor-DSL begrenzen** (M3/M4): Widget-View im Tool-Ordner als Regelfall erlauben,
   Flutterfreiheit über Erreichbarkeit prüfen. Spart eine UI-Sprache im Kern und vereinfacht P5.
2. **Spezifikationen zusammenführen** (M8): Die arc-Spec als Delta zur UI-Spec, statt 224 eigener
   Regeln neben mehreren Hundert UI-Regeln. 58 eigene Testdateien als Prüfweg sind für ein
   Hobby-Team zu viele; sie sollten auf etwa 10 Sammeltests schrumpfen (`architecture_test`,
   `registry_test`, `l10n_test`, `storage_test`, `api_test` …).
3. **Ein Generator-Einstieg**: `tool/gen.dart [--check]` statt 6–10 Skripten (Einträge, Assets, l10n,
   Familien, Gruppen, Symboltabellen, Formate, Multitool, Suchindex, Datenschlüssel, OpenAPI,
   501-Liste) und **ein** Drift-Test.
4. **Tests generisch**: ein parametrisierter Smoke-Test und ein Contract-Test (Kern ↔ REST) über
   `examples`. Die dritte Contract-Ebene über den UI-Harnisch entfällt.
5. **Assets flach** für Symboltabellen (UI ARC-34): eine `pubspec`-Zeile statt ~374, kein
   Asset-Generator für den Großteil.
6. **Pins lockern** (m10): Lockfile reicht, exakte Pins nur für Ausnahmen.
7. **Drei Pakete behalten** (für P2 gerechtfertigt). Optional wäre der Server als `gcw_core/bin/`;
   das bringt kaum Ersparnis und ist deshalb niedrig priorisiert.
8. **Spezial-ADRs 0014/0015** sind schlank (Klasse B) und kein Problem.

## 7. Top-10-Empfehlungen

1. Neuer ADR für i18n im Kern: eigener ARB→Dart-Katalog mit `lookup`; gen-l10n im Kern streichen (B1).
2. `ToolOutput` + `run()` in den Tool-Vertrag aufnehmen; REST-Schema = `describe()` (UI FW-160) + Ausgabeschema (B2).
3. Spikes S-1 bis S-5 vor dem Handbuch durchführen; Freeze erst danach (M12).
4. T2, T6, P1, P4, P5 in `anforderungen.md` ehrlich auf „teilweise“ setzen (§2).
5. Maintainer-Frage CI (Codeberg) stellen, sonst bleibt die Generator-Absicherung Papier (M1).
6. Option „View im Tool-Ordner, Flutterfreiheit per Erreichbarkeit“ als ADR-Alternative bewerten (M3/M4).
7. Delta-Tabelle UI-Spec ↔ arc-Spec anlegen; Speicherschema und Fehler-`code` vereinheitlichen (M8, §4).
8. `AssetSource`-Vertrag und Server-Asset-Wurzel festlegen (M7).
9. P1 um native Flavor-Ressourcen, `appFlavor` und Web-Präfix ergänzen (M9).
10. Smoke-Tests generisch über die Registry, Testmatrix nach Stufen (M11).

## 8. Nicht verifizierbar (ungeprüft)

- **ungeprüft:** Flutter 3.50 / Dart 3.14 lokal (kein Flutter-Befehl erlaubt).
- **ungeprüft:** ob ein reines Dart-Paket mit `flutter:`-Abschnitt Assets ins App-Bundle bringt (S-2).
- **ungeprüft:** ob die Workspace-Auflösung ohne Flutter-SDK scheitert, sobald ein Paket `flutter: sdk` nutzt (S-1); aus der Pub-Logik plausibel.
- **ungeprüft:** Stand von `deferred` unter dart2wasm (S-3).
- **ungeprüft:** Minifizierung von `runtimeType.toString()` im Web-Release und Folgen für `longId` (m9).
- **ungeprüft:** `Isolate.resolvePackageUri` in AOT-Binaries (M7).
- **ungeprüft:** Laufzeiten von Generator und Smoke-Tests (S-4, S-9); Zahlen in M11 sind Schätzungen.
- **ungeprüft:** 501-Anteil (M10), nur aus Kategorien und UI-Zählungen geschätzt.
- **ungeprüft:** Publisher, Pflege und Lizenzen in ADR-0011 (pub.dev nicht abgefragt).
- **ungeprüft:** ob gen-l10n ohne Zusatzschritt je Schlüssel auf `en` zurückfällt (UI THM-60 sieht selbst einen Rückfall-Generator vor).

## 9. Stichproben

- **Vollständig gelesen:** `refactoring/arc/README.md`, `anforderungen.md`, `zielbild.md`,
  `offene-fragen.md`, `stand-der-technik.md`, `ui-abgleich.md` (Z. 1–234), `bestand.md`;
  `adr/ADR-0001` bis `0018`; `spec/README.md`, `01` bis `12`.
- **UI-Spezifikation:** `README.md` und `ai/ENTSCHEIDUNGEN.md` vollständig; `01-architektur.md` per
  `grep` (ARC-54–79); `03-framework.md` per `grep` (FW-7, 11, 22, 48–56, 64, 67, 89, 106, 124–164);
  `06-zustand.md` Z. 13–22, 72–101 und ST-96–120; `09b` §2 (Familientabelle); `09a` §2–3.
- **Code:** `lib/application/registry.dart` (Kopf, Z. ~12395–12455, Zeilenzahl);
  `lib/application/i18n/logic/app_localizations.dart` Z. 1–75;
  `lib/application/category_views/tabs.dart` (Strukturtreffer);
  `lib/application/tools/widget/gcw_tool.dart` (Strukturtreffer); `lib/application/webapi/api_mapper.dart`
  vollständig; `gcw_server/bin/gcw_server.dart` und `gcw_server/lib/controller.dart` vollständig;
  `lib/utils/ui_dependent_utils/common_widget_utils.dart` Z. 1–15; `pubspec.yaml` (Z. 1–132, Ende,
  390 Asset-Zeilen); `android/app/build.gradle.kts` (Treffer); `.gitignore` (Treffer Z. 84/85);
  `ios/Runner/Info.plist` (Treffer); Verzeichnis `lib/tools/symbol_tables/_common/assets` (3 Stichproben).
- **Messungen (PowerShell, lesend):** 806 `logic/`-Dateien, davon 35 mit direktem Import von
  Flutter/`material_ui`/`common_widgets`/`application/i18n` und 10 mit `ui_dependent_utils`/`rootBundle`/
  `services`/`foundation`. Der Kern ist für ~95 % der Logik ohne Umbau flutterfrei, transitiv nicht
  geprüft. Spec: 224 Regel-IDs, 58 verschiedene Testdateien als Prüfweg. Keine CI-Verzeichnisse im
  Repo-Root.
