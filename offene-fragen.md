# Offene Fragen, Annahmen, Backlog

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Entwurf (Runde 4, Entscheidungen eingearbeitet) · Datum: 2026-12-01 · Betrifft: alle

Nummern sind stabil. `A-` = Annahme des Agenten (gilt, bis widersprochen), `Q-` = Frage an die
Maintainer (gebündelt, mit Empfehlung und Standardverhalten), `B-` = Backlog-Idee (nicht geplant).
Stand 2026-12-01: **22 Annahmen, 21 Fragen (20 entschieden, 1 zurückgezogen), 6 Backlog-Ideen.**

## 1. Annahmen

| Nr. | Annahme | Auswirkung bei Irrtum |
|---|---|---|
| A-01 | Die UI-Spezifikation (`refactoring/ui/doc/spec/`) beschreibt eine reine GUI-App; ihre Architekturkapitel sind Rang 3 und dürfen für P2/P1/T1 ergänzt oder ersetzt werden. | Mehr Abstimmung nötig; ADRs 0002/0003/0010 müssten revidiert werden. |
| A-02 | „Flutterfrei" heißt: kein `package:flutter/*`, kein `dart:ui`, lauffähig mit `dart run`; `package:meta` ist erlaubt. | Server könnte `foundation` nutzen; Paketgrenze wäre einfacher, aber P2-Beleg schwächer. |
| A-03 | **Entschieden (Q-06/Q-09):** Assets liegen im Tool-Ordner des Kerns (`packages/gcw_core/lib/tools/<kategorie>/<tool>/assets/`). Ein Generator schreibt einen markierten Block in `packages/gcw_core/pubspec.yaml`; ein Architekturtest prüft ihn mit `--check` (CI, Pflicht seit ADR-0023). | Übernimmt Flutter den Block nicht ohne `pub get`, muss der Generator `pub get` mit auslösen (geklärt in S-2). |
| A-04 | „Ein Tool = ein Ordner" erlaubt mehrere Dateien im Ordner (Definition, View, Logik, Texte, Assets) und **eine** optionale zentrale Generatorausgabe. | Wenn eine einzige Datei gefordert ist, wird das Modell größer und unübersichtlicher. |
| A-05 | Der Server ist eine **zweite Ausgabe** desselben Kerns, kein zweites Produkt; Auth, Rate-Limits und Hosting sind nicht Teil des Auftrags. | Sicherheits-/Betriebsanforderungen müssten ergänzt werden (nicht in #130). |
| A-06 | ~~Für die Web-Variante ist der Wasm-Build das Ziel, JS der Rückfall.~~ **Widerlegt durch S-3:** `deferred` splittet nur im JS-Build; JS ist Primärziel, Wasm optional. | Wenn Wasm doch Pflicht würde, entfiele Code-Splitting; dann bräuchte P4 eine neue Lösung. |
| A-07 | **17 aktive Locales** bleiben (23 Sprachdateien vorhanden); gestartet werden aktuelle Locale + Englisch, weitere auf Bedarf. | Wenn Sprachen entfallen, sinkt die Bundle-Größe; das wäre ein neuer ADR. |
| A-08 | IDs bleiben stabil (`longId` → `aliases`), damit Favoriten, Links und Altdaten migrierbar sind. | Bruch bei Links/Favoriten; Migrationsaufwand steigt. |
| A-09 | Das Prototyp (Runde 6) ist Wegwerfcode und nicht fürs Repository; es belegt nur die Architektur. | Zusätzlicher Pflegeaufwand, wenn es doch versioniert wird. |
| A-10 | `material_ui`/`cupertino_ui` bleiben, weil die UI-Spec sie festschreibt; im Ziel werden sie exakt gepinnt (Bestand: `any`). | Wechsel auf `flutter/material.dart` würde die UI-Spec brechen. |
| A-11 | **Entschieden (Q-01):** Optik/sichtbares Verhalten → Prototyp; Unterbau/Architektur → Spezifikation; Grenzfälle einzeln, D18-Ausnahmen gelten weiter. | Bei anderer Priorität ändern sich Detailvorgaben, nicht die Architektur. |
| A-12 | Runde 0 dokumentiert den Bestand; Code wird nicht geändert, auch keine „kleinen Aufräumarbeiten". | Kein Risiko, aber einige Befunde bleiben unbelegt (z. B. Build-Zeiten). |
| A-13 | **Entschieden (ADR-0025):** je Symboltabelle **ein** Ordner `symbol_tables/<key>/` (Config optional, ZIP(s), `logo.png`, Texte), Definition generiert. | Wenn Tabellen getrennt bleiben, entstehen zwei Orte je Tabelle; der Generator müsste beide prüfen. |
| A-14 | `material_ui` wird exakt auf die im Prototyp verifizierte Version gepinnt (Kandidaten 1.11.x oder 1.12.0; UI-Spec nennt 1.11.1). | Bei einem Sprung auf 1.12.0 können API-Änderungen die UI-Spec-Details berühren. |
| A-15 | Die 6 Sprachdateien ohne `SUPPORTED_LOCALES`-Eintrag werden nicht gebündelt; ob sie im Repo bleiben, entscheidet die Migration. | Zusätzliche Bundle-Größe oder Verlust nicht gepflegter Übersetzungen. |
| A-16 | `r_scan` und `unrar_file` bleiben hinter Wrappern, bis ein Ersatz gefunden ist; die Funktionen (QR aus Bild, RAR) bleiben erhalten. | Wenn die Funktionen entfallen, sinkt die Abhängigkeitslast; das wäre eine Produktentscheidung. |
| A-17 | Plural wird über explizite Schlüssel (`…_one`/`…_other`) und `TextCatalog.plural` gelöst, nicht über volles ICU. | Wenn Übersetzungen komplexe Pluralregeln brauchen, wird `intl`-MessageFormat nachgezogen (neuer ADR). |
| A-18 | **Entschieden (ADR-0030):** Der Server führt einen kuratierten Katalog; Symboltabellen, Karte, Painter und Dateien sind `omitted` (404, nicht 501). | Wenn ein UI-Tool doch eine sinnvolle JSON-Ausgabe bekommt, wird es `exposed` (neuer ADR). |
| A-19 | `longId` wird heute aus `runtimeType` gebildet (Review m9); im Web-Release kann der Name minifiziert sein. Die Migration ordnet Favoriten/Verlauf über Tool-ID und Aliase zu, nicht über `longId`. | Alte Web-Favoriten könnten ohne Mapping verloren gehen; ein Mapping-Test ist Pflicht. |
| A-20 | **1.182 Registry-Einträge = 1.056 Tools + 118 Selections + 8 App-Seiten.** Die Doku nutzt diese Zählung; „1.182 Tools“ ist überzeichnet. | Wenn Selections als Tools gezählt werden, ändern sich 501-Anteile und Migrationszahlen. |
| A-21 | **CI-Runner: Woodpecker** (Codeberg-Standard); im Prototyp bestätigen. Fallback: Forgejo Actions. | Wenn Woodpecker nicht verfügbar ist, ändert sich nur die YAML-Technik, nicht die Stages. |
| A-22 | **Job-Registry im Server ist RAM-basiert** (TTL 10 min, 2 gleichzeitige Jobs, kein Neustart-Überleben). | Wenn Jobs persistiert oder horizontal skaliert werden müssen, kommt ein Speicher/Queue-Adapter hinzu; die Tool-Logik ändert sich nicht. |
| A-23 | **Strenge Eingabeschlüssel gelten auch für Deeplinks** (ADR-0041, TOOL-041): Ein Link mit unbekanntem Parameter öffnet das Tool, der Lauf meldet `error_field_unknown`. | Wenn alte Links mit Zusatzparametern weiter funktionieren müssen, filtert der Router bekannte Altparameter vor dem Lauf. |
| A-24 | **Weitere Feldarten bei Bedarf** (ADR-0042, DELTA-032): Datum/Zeit, Farbe, Datei, Textliste und Schlüssel-Wert-Liste werden ergänzt, sobald das erste migrierte Tool sie braucht. | Wenn die Pilotmigration früher viele davon braucht: vor der Migration ergänzen. |

## 2. Fragen an die Maintainer

### Q-23 · Sprung der Buchstabenleiste bei 800 Tools – **entschieden (2026-12-02, Agent im Auftrag des Maintainers)**

Entscheidung: **Bordmittel „springen und nachführen“**, kein Paket (UI-028, Handbuch 12 §6.1).
`ScrollController.jumpTo` auf `RenderAbstractViewport.getOffsetToReveal(kopf, 0)`, einen Frame
warten, wiederholen, bis die Lage stillsteht (höchstens 8 Runden). Beleg: Prototyp-Test mit
800 Einträgen, gleich und ungleich hohe Zeilen, Sprünge zu Z, M, B grün (`ui_kit_test.dart`).

Befund der Recherche (Stand 2026-12-02):
- Flutter hat keinen Sprung „zu Index n“ (Wunsch seit 2017, flutter/flutter#12319). Die Köpfe
  sind immer gebaut (Sliver sind nicht faul), nur ihre **Lage** ist geschätzt. Ein einzelnes
  `ensureVisible` landete im Test daneben; erst das Nachführen trifft.
- `scrollable_positioned_list` 0.3.8: letztes Release 2023-05, „not an officially supported
  Google product“, laut `super_sliver_list`-Doku nicht mit anderen Slivern (angehefteten Köpfen)
  kombinierbar. **K.-o.** wegen UI-028.
- `super_sliver_list` 0.4.1 (MIT, Publisher matejknopp.com, eine Person): kann Sprung zu Index
  auch mit Slivern, letztes Release 2024-03. Erhöhtes Risiko nach 5.6; nur Rückfallebene, falls
  das Nachführen auf echten Geräten sichtbar ruckelt (dann hinter Wrapper in `GcwGroupedList`).
- Feste Zeilenhöhen (`SliverVariedExtentList`) wurden verworfen: Sie kollidieren mit großer
  Schrift und umbrechenden Titeln (Barrierefreiheit), das Nachführen braucht sie nicht.

Überprüfen, wenn: Flutter einen Index-Sprung mitbringt oder der Sprung auf Geräten auffällt.

### Q-01 · Vorrang Prototyp vs. Spezifikation – **entschieden (2026-11-30)**

Entscheidung: **fallweise nach Bereich.**
- **Optik und sichtbares Verhalten** (Farben, Formen, Abstände, Layout, Abläufe, Dialoge): Prototyp
  führt, damit das im Team am Prototyp Besprochene erhalten bleibt.
- **Unterbau und Architektur** (Zustand, Persistenz, IDs, Tool-Vertrag, Fehler, Server, Tests):
  Spezifikation führt.
- **Grenzfälle** (sichtbares Verhalten mit Architekturfolgen, z. B. Tabs, Deeplinks, Sortierung):
  im Einzelfall entscheiden; die in D18 genannten Ausnahmen (48-dp-Ziele, Linkformat D10, Tabs D16,
  Sortierung „Zuletzt") gelten weiter, bis die Maintainer sie ändern. Jeder Fall wird in
  [`ui-abgleich.md`](ui-abgleich.md) notiert.

Folge: Der Prototyp bestimmt die Darstellung, nie die Datenstruktur. Die Architektur darf sichtbares
Verhalten nur ändern, wenn eine R-Anforderung es erzwingt – dann mit Begründung im ADR.

### Q-02 · Server-Umfang – **entschieden (2026-11-30)**

Entscheidung: **Alle schemafähigen Tools** (FormBody/Felder) sind erreichbar; nicht schemafähige
Tools sind `omitted` und liefern **404** (kein 501). Kurze Tools laufen synchron mit Timeout, lange
über den Job-Endpunkt (ADR-0034).

**Hinweis (Runde 4.5/5.1):** Der 501-Teil ist durch **Q-17/ADR-0030** revidiert; Jobs sind durch
**ADR-0034** ergänzt. Die übrigen Regeln (Timeout, Fehlerabbildung) bleiben.

Folgen für ADR-0010:
- Jede Definition trägt `server: supported` oder `server: unsupported(reasonKey)`; der Generator baut
  daraus `GET /tools` (Liste mit Status) und je Tool ein Ein-/Ausgabeschema.
- Fehlerabbildung: `Result.Err` → 400/422 (Eingabe), Timeout/Job-Limit → 504/429, nicht exponiert → 404,
  unerwartet → 500 (ohne internen Stacktrace nach außen).
- Contract-Test: gleiche Eingabe → gleiches `Result` in UI-Test und REST-Test.

### Q-03 · App-IDs und Namen der Varianten – **entschieden (2026-11-30)**

Entscheidung: **drei IDs, parallel installierbar.**
- Normal: `de.sman42.gc_wizard` (Update-Pfad bleibt), Name „GC Wizard"
- Gold: `de.sman42.gc_wizard_gold` (wie im Store), Name „GC Wizard Gold"
- Nightly: `de.sman42.gc_wizard_nightly`, Name „GC Wizard Nightly"

Folgen: D3 gilt nur für Normal; P1 wird über Flavor/`dart-define` (ID, Name, Logo, Kanal) erfüllt.
Jede Variante hat eigene Einstellungen/Speicherbereiche (kein gemeinsamer Pref-Bestand).

### Q-04 · Wo liegen Tool-Texte? – **entschieden (2026-11-30)**

Entscheidung: **(a) ARB-Fragment im Tool-Ordner, plus zentrale Commons-Einheit** für Strings, die mehrere
Tools nutzen. Der Generator merged beides nach `app_en.arb` (Crowdin-Quelle).

Regeln für ADR-0003/0008:
- Tool-eigene Schlüssel liegen in `tools/<tool>/l10n/en.arb` und tragen ein Tool-Präfix.
- Übergreifende Schlüssel („Kopieren", „Ergebnis", Dialoge) liegen **nur** in `core/l10n/common_en.arb`.
- Ein Tool darf Common-Schlüssel referenzieren, aber nicht überschreiben.
- Kollision (gleicher Schlüssel, abweichender Text) bricht den Build; gleicher Text an zwei Orten ist
  ein Fehler (Single Point of Truth).
- Datenschlüssel (D21: Elemente, Farben, Wetter, UIC …) bleiben in einem generierten Bereich, der
  ebenfalls aus Tool-/Datenfragmenten entsteht.
- **Übersetzte Locales bleiben zentral** (Crowdin-Ausgabe `app_<locale>.arb`); nur die englische Quelle
  liegt im Tool-Ordner. Übersetzer ändern keine Tool-Ordner.

### Q-05 · Feldtransfer zwischen Tabs – **entschieden (2026-11-30)**

Entscheidung: **Werte werden kopiert, nicht synchronisiert.** Zwei Tabs desselben Tools bleiben
unabhängige Instanzen mit eigenen Eingaben. Der gemeinsame Punkt ist der **zentrale Verlauf**: Beide
Instanzen schreiben beim Verlassen des Tools (Tab-Wechsel) bzw. beim Schließen des Tabs hinein.
„Verschieben“ entfällt; U3 ist durch „übernehmen“ erfüllt („oder“).

Folgen für ADR-0004/0005:
- Aktion „Werte aus Tab … übernehmen“ kopiert nur Felder mit gleicher ID und kompatiblem Typ; danach
  keine Verbindung (kein Listener, kein Merge).
- Der Verlaufseintrag entsteht beim `leave`/`close`, nicht bei jeder Eingabe; sensible Felder bleiben
  außen vor (ST-107/A14).
- Test: zwei Tabs, unterschiedliche Eingaben, Kopie, Quelle ändern → Ziel unverändert; zwei
  Verlaufseinträge beim Verlassen.

### Q-06 · Assets und `pubspec` – **entschieden (2026-11-30)**

Entscheidung: **(2) Alles im Tool-Ordner, `pubspec`-Block generiert.** Assets liegen unter
`packages/gcw_core/lib/tools/<kategorie>/<tool>/assets/`; Symboltabellen behalten je Tabelle einen
Unterordner (`symbol_tables/<key>/` mit Config, ZIP(s), Logo, Texten). `tool/gen_assets.dart` scannt die Ordner und
schreibt einen markierten Block in `packages/gcw_core/pubspec.yaml`; ein Architekturtest prüft ihn mit
`--check` (CI, Pflicht seit ADR-0023). Kein manueller Asset-Eintrag mehr.

Geklärt (S-2, 2026-12-01): Der Block wird im Build übernommen; offen bleibt nur die echte Größe im Prototyp. Falls
nein, ruft der Generator `pub get` mit auf.

### Q-07 · Altlasten – **entschieden (2026-11-30)**

Entscheidung: **Als Referenz lesen, nicht migrieren.** `gcw_server` (5 Mapper) dient als Referenz für
Parameter-/Fehlerverhalten, wird aber nicht übernommen. `external_helpers`, `tmp`, `doc` und die
Skizzenrunden bleiben außen vor; `fastlane` bleibt Release-Werkzeug. Es wird nichts gelöscht.

### Q-08 · Mindestumfang Prototyp – **entschieden (2026-11-30)**

Entscheidung: **Drei Tools + Job-Tool + Symboltabellen-Ausschnitt + ein Koordinatenformat.** Also ROT-13
(Szenario 1), Zahlenfolge mit n-ter Zahl/Vorkommen (3), Division durch Null (8), `slow_counter` als
Job-Beispiel (ADR-0034), ein Symboltabellen-Datensatz (2) und ein Koordinatenformat (4). Tabs (7),
Fehler (8), i18n (6), REST (11), Job-Endpunkt, je ein UI-Test (12) und Deeplink-Parsing/Routing (9)
kommen ohnehin dazu. Kein Multitool-Eintrag (5).

### Q-09 · Paketstruktur – **entschieden (2026-11-30, nach Recherche)**

Entscheidung: **Drei Pakete in einem Pub-Workspace; der Kern ist flutterfrei.**

```
pubspec.yaml                    Workspace-Wurzel (nur workspace/resolution, keine App)
packages/gcw_core/              reines Dart: tools/<kat>/<tool>/{definition,model,logic,form,texts}.dart,
                                assets, l10n, core/* (Fehler, Storage-Schnittstellen, i18n-Katalog)
packages/gcw_app/               Flutter: app/, ui_kit/, platform/, tools/<…>/view.dart (nur CustomBody)
packages/gcw_server/            reines Dart: bin/server.dart; hängt nur von gcw_core ab
```

Begründung (Quellen, abgerufen 2026-11-30):
- Pub-Workspaces seit Dart 3.6 (Glob seit 3.11): ein Lockfile, ein `dart pub get`, gemeinsame Auflösung,
  weniger Analyzer-Speicher ([dart.dev/tools/pub/workspaces](https://dart.dev/tools/pub/workspaces)).
  Das Projekt nutzt Dart 3.14, die Voraussetzung ist erfüllt.
- Flutter-Assets aus Verzeichnissen sind nicht rekursiv; Assets aus abhängigen Paketen werden als
  `packages/<pkg>/…` geladen und in der `pubspec` des Pakets deklariert
  ([docs.flutter.dev/ui/assets/assets-and-images](https://docs.flutter.dev/ui/assets/assets-and-images)).
  Damit können die Tool-Assets im Tool-Ordner des Kerns bleiben.
- Nur eine echte Paketgrenze macht „flutterfrei" prüfbar; Ordnerdisziplin allein verhindert keinen
  transitiven Flutter-Import (P2).

Warum nicht vier Pakete: `ui_kit` wird nur von der App genutzt; eine eigene Versionierung bringt dem
Server nichts (Option B verworfen). Warum nicht ein Paket: P2 bliebe Papier (Option C verworfen).

Folgen:
- **Normale Tools (FormBody) liegen vollständig im Kern** – inklusive Texte und Assets. Nur
  **CustomBody-Ausnahmen** (Painter, Karte, Dateien) haben zusätzlich `view.dart` in der App unter
  dem gespiegelten Pfad. T1 gilt damit für den Regelfall; Ausnahmen sind ohnehin einzeln dokumentiert.
- `ToolDefinition.body` wird zum **Daten-Deskriptor**, nicht zum Widget-Builder; die App rendert ihn
  mit `ui_kit`. Das ist eine Abweichung von der UI-Spec (→ [`ui-abgleich.md`](ui-abgleich.md) Abw-13).
- Der `pubspec`-Block wird in `packages/gcw_core/pubspec.yaml` erzeugt; die App deklariert keine
  Tool-Assets.
- Verifiziert (S-1/S-2): Workspace und `flutter:`-Assets im reinen Dart-Paket tragen. Offen bleibt nur
  die Dart-SDK-Auflösung im Prototyp. Rückfall: Pfadabhängigkeiten ohne Workspace, Assets in der App.

### Q-10 · CI für Generator und Tests – **entschieden (2026-12-01)**

Entscheidung: **Ja, eine versionierte Pipeline auf Codeberg** (ADR-0023, CI-001–024). PRs prüfen
Generator-Drift, Format, Analyse und Tests; Main baut Web, Server und Android; Tags erzeugen die
Release-Artefakte. Der konkrete Runner (Woodpecker/Forgejo Actions) wird in Runde 6 bestätigt.

### Q-11 · M3/M4: Paket-/Body-Form – **entschieden (2026-12-01)**

Entscheidung: **Body-Varianten, drei Pakete** (ADR-0033). Der Tool-Ordner bleibt im Kern; `ToolBody`
umfasst `Form`, `Map`, `Painter`, `Table`, `File`, `Editor` als Daten und `CustomBody` für ≤ 15 echte
Sonderfälle. Die Alternative „View im Tool-Ordner“ wurde verworfen, weil sie P2 schwächt.

### Q-12 · Spikes vor dem Handbuch? – **entschieden (2026-12-01)**

Entscheidung: **alle Spikes vor dem Handbuch** (S-1 bis S-10 ausgeführt und bestanden). S-8 wurde mit
drei Android-Flavors belegt; die iOS-Seite bleibt manuell (ADR-0023).

### Q-13 · Wo lebt `run()`? – **entschieden (2026-12-01)**

Entscheidung: **Metadaten und Runner getrennt** (ADR-0028). `definition.dart` enthält nur Metadaten;
`run.dart` enthält `run`/`codec`; `tool_runners.g.dart` bindet `id → run`. Der Generator importiert
nur Definitionen.

### Q-14 · Job-Vertrag – **entschieden (2026-12-01)**

Entscheidung: **UI-Job-Modell übernehmen, aber als Stream** – `Stream<JobEvent>`, `GcwJobArea` (inline,
linear, Abbruch → idle, latest wins, 30 s), Abbruch per `cancel()` (ADR-0034); `JobSink`/`checkpoint`
entfallen, ERR-017/019 sind `ENTFALLEN`, ERR-018/UI-021 angepasst.

### Q-22 · Ordner `prototype` statt `mini` – **entschieden (2026-12-01)**

Der Maintainer hat die Umbenennung von `refactoring/arc/mini` nach `refactoring/arc/prototype` ausdrücklich
freigegeben. `AGENTS.md` §2.6 nennt weiterhin `mini/`; die Freigabe gilt als Ausnahme, die
Werkzeugerlaubnis (pub get, analyze, test, run, build) gilt für `prototype/`. `AGENTS.md` bleibt
unverändert (read-only).

### Q-21 · Reihenfolge Prototyp/Handbuch – **entschieden (2026-12-01)**

Entscheidung: **Runde 6 (Prototyp) vor Runde 5 (Handbuch).** Das Handbuch braucht belegte Beispiele und
Hell/Dunkel-Screenshots; die Spec bleibt bis zum Prototyp-Abschluss vorläufig eingefroren.

### Q-15 · P5-Migration – **entschieden (2026-12-01)**

Entscheidung: **Hybrid** – Standard-Views (FormBody) neu aus Deskriptoren, CustomBody-Widgets als
Flutter-Code umziehen, Logik/Tests wandern; vorher Shared-Code-Extraktion (ADR-0001, ARC-027, CHK-034).

### Q-16 · Subroute-Modell – **entschieden (2026-12-01)**

Entscheidung: **Subroute = View/Route am Elterntool** (ADR-0029, TOOL-027, NAV-019). Kein eigener
Registry-Eintrag, kein eigener Server-Endpunkt.

### Q-17 · Server-Katalog – **entschieden (2026-12-01)**

Entscheidung: **Nur sinnvolle Tools sind Teil der API.** `ToolDefinition.server` ist `exposed` oder
`omitted(reasonKey)`; Symboltabellen, Karte, Painter, Dateien und UI-only sind omitted und liefern
**404**, nicht 501. `GET /tools`/OpenAPI listen nur exponierte Tools (ADR-0030, BUILD-011/024/025).

### Q-18 · Sprachen – **zurückgezogen (Missverständnis)**

Die Antwort „eine Sprache reicht“ meinte den **Ladeumfang** (nicht alle 17 Sprachen im Start), nicht
das Produkt. Die daraus abgeleitete „nur Englisch“-Entscheidung ist aufgehoben; es gilt Q-19/ADR-0032.

### Q-19 · Mehrsprachigkeit – **entschieden (2026-12-01)**

Entscheidung: **Aktuelle Locale + Englisch beim Start, weitere Sprachen bei Bedarf (deferred).**
17 Locales und Crowdin bleiben. App und Web haben eine manuelle Sprachwahl in den Einstellungen;
Englisch ist Fallback. UI-Tests laufen auf Englisch, Logiktests ohne Locale (ADR-0032).

### Q-20 · Bytes im Server – **entschieden (2026-12-01)**

Entscheidung: **Bytes erlaubt, bis 1 MB base64, nur bei explizit `exposed` Tools.** Größere/streaming-
Dateien sind `omitted` (404, ADR-0030). BUILD-022, ADR-0020.

### Q-21 · Ort des Prototyps und Kommentarsprache – **entschieden (2026-12-02, Maintainer)**
Entscheidung: Kommentare im Prototyp bleiben **Deutsch** (Maintainer). Der Ordner bleibt `prototype/` (Standard ohne Gegenantwort).
Kontext: AGENTS.md 7.1 sieht `refactoring/arc/mini/` vor; der Prototyp liegt seit Runde 6 unter
`refactoring/arc/prototype/` (viele Verweise in Spezifikation und Handbuch). Seine Kommentare sind
Deutsch, weil er Lernmaterial für Einsteiger ist; die Spezifikation verlangt im Zielrepository Englisch.
Optionen: (a) beides so lassen und als Abweichung führen; (b) Ordner in `mini/` umbenennen (alle Verweise
anpassen); (c) Kommentare ins Englische übersetzen. Empfehlung: **(a)**. Standard ohne Antwort: (a).

## 3. Backlog-Ideen (nicht Teil des Auftrags)

| Nr. | Idee | Warum zurückgestellt |
|---|---|---|
| B-01 | Signierte Sicherungen / Verschlüsselung | nicht in #130; Datenschutzfrage |
| B-02 | Übersetzungs-CI mit fehlenden Schlüsseln als Fehler | sinnvoll, aber Crowdin-Prozessfrage |
| B-03 | Automatische Bundle-Größen-Schwellen im CI | erst nach P4-Messung |
| B-04 | Server-Auth/API-Keys | nicht Teil von P2 |
| B-05 | Gold/Nightly-Update-Kanäle | Betriebsthema, nicht Architektur |
| B-06 | Ersatz der vier Git-Forks durch Vendoring | Lizenz-/Pflegefrage, ADR-0011 |

## 4. Stand der Widersprüche

Alle Widersprüche aus [`ui-abgleich.md`](ui-abgleich.md) §6 sind entschieden: W1 → Q-01, W2 → Q-02, W3 → Q-06,
W4 → Q-03, W5 → Q-04. Es bleibt kein offener Widerspruch.

Formale Fragen sind geschlossen (Q-11/Q-20 entschieden, Q-18 zurückgezogen). Der CI-Runner ist als
Annahme A-21 (Woodpecker) festgehalten und wird im Prototyp bestätigt. Die redaktionelle
`MUSS NICHT`/`DARF NICHT`-Vereinheitlichung ist erledigt. Alle Spikes S-1…S-10 sind bestanden; offen
sind nur Plattformdetails (iOS-Flavors, Web-Jobs im Browser).
