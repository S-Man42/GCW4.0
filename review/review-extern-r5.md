# Review R5 – Gesamtbewertung Architektur-Neubau (Zusammenfassung)
Hinweis: KI-unterstützter Entwurf, nicht reviewt

Status: Vorschlag   Datum: 2026-12-02
Betrifft: alle R-IDs (T1–T6, U1–U7, Q1–Q4, P1–P5, Z1–Z2), Spezifikation, Handbuch, Prototyp

Grundlage sind unabhängige Teilprüfungen. Jede lief in einem frischen Kontext, ohne die Sicht des Autors.
Details, Belege (Datei:Zeile) und umsetzbare Einzelvorschläge stehen in den Teilberichten:

| Teil | Datei | Note | Befunde (krit./hoch/mittel/niedrig) |
|---|---|---|---|
| A Anforderungen ↔ Spec | [r5/a-anforderungen.md](r5/a-anforderungen.md) | – | 1 / 6 / 16 / 8 |
| B Architekturqualität | [r5/b-architektur.md](r5/b-architektur.md) | 3 (Tendenz 2–) | 0 / 7 / 13 / 12 |
| C Handbuch | [r5/c-handbuch.md](r5/c-handbuch.md) | 2,7 | 0 / 3 / 9 / 13 |
| C2 Bilder `ui`/`widget` | [r5/c2-bilder.md](r5/c2-bilder.md) | – | 0 / 0 / 7 / 8 |
| D Prototyp | [r5/d-prototyp.md](r5/d-prototyp.md) | 2 | 0 / 3 / 9 / 6 |

**Grenzen (offen):**
- Der Abgleich der führenden UI-Quellen gegen die Arc-Spec (Teil A2) fehlt. Ungeprüft sind Issue #131, die Diskussion in #130 über die ersten ca. 4 KB hinaus, der HTML-Prototyp und das UI-Handbuch. Der Maintainer hat A2 abgebrochen.
- 74 Baustein-Bilder sind nur über ihre Unterschrift geprüft, alle `.dark`-Bilder nur auf Existenz.
- iOS ist nicht geprüft (kein `ios/`), ebenso ein Android-Gerät oder Emulator.

Stichproben des Zusammenfassers bestätigen B-02, D-02, D-03 und D-07 (siehe dort).

## 1. Antworten auf die Fragen

### 1.1 Entspricht die Spezifikation den Requirements?
**Überwiegend ja, mit Lücken an der UI-Grenze und bei der Prüfbarkeit.**

| Konzept | Bewertung | Hauptbefund |
|---|---|---|
| Tool-Modell, ein Ordner pro Tool (T1), keine Registry (T2) | teilweise | Generator, `pubspec`-Block und `--check` widersprechen sich, lokal bleibt ein manueller Schritt (A-01, B-10). Der Kern importiert generierte Listen (B-02). |
| Reihenfolgen explizit (T3) | teilweise | Formate, Einheiten, Konstanten und Alphabete haben kein `order`, `coordinateFormats.first` ist der Default (B-05, A-11). |
| Plugin im Kleinen (T4): Multitool, Zahlenfolge, Koordinatenformat | teilweise | Der „Einzeiler“ ist Zwei- bis Dreifachpflege derselben IDs (B-08). |
| Encode/Decode als Eigenschaft (T5) | teilweise | `CodecTool` kann weder asynchron noch lang laufen und schließt sich mit Jobs aus (B-06, A-10). |
| Assets, Symboltabellen (T6) | fehlt weitgehend | 376 Symboltabellen sind nicht als sichtbare Tools geregelt (Suche, Favoriten, Deeplink) und im Prototyp nicht belegt (A-02, B-22). |
| Kategorien, Tool-Metadaten (Beschreibung, Beispiel) | fehlt | Kategorie ist ein freier String und zugleich Ordnername (A-03). `ToolDefinition` hat keine Beschreibung und kein Beispiel (A-05). |
| UI-Rahmen, eine UI für alle Größen (U1, U6) | weitgehend | UI-Kit-Bausteine weichen von UI-023 ab (B-25), die Einstellungen sind anders gegliedert als in der UI-Spec (A-09). |
| IDs, Zustand, Persistenz (U2, U4) | weitgehend | Persistenzschlüssel sind verstreut, es gibt keinen Katalog (B-18). Zum `KeyValueStore`-Port fehlt eine Regel (A-29). |
| Tabs (U3), Verlauf, Favoriten, Zuletzt/Häufig | teilweise | Widerspruch zur UI-Spec: sensible Felder im Verlauf, `restore_tabs`, Startziel (A-04). „Fortsetzen“ und Suchverlauf haben keine Regel (A-17). „Häufig“ fehlt ohne DELTA-Eintrag (A-21). |
| i18n, Suche, Crowdin (U5) | teilweise | Spec und ADR-0008/0019 widersprechen sich beim Schlüsselschema und bei `gen-l10n` (A-07, A-13). Für die Synonyme fehlt eine Quelle (A-23). |
| Spezialkomponenten (U7) | nur Spec | Karte, Formelrechner und Painter sind nicht belegt (D §5). |
| Fehlerkonzept (Q1) | Spec gut, Beleg schwach | Das Opt-in zum Bericht ist im Prototyp nur eine Attrappe (D-03). `onError` schluckt still (D-04). `ErrorCenter` fehlt (B-19). |
| UI- und Logiktests (Q2, Q3) | widersprüchlich | 96 von 113 Prüfweg-Tests existieren nicht (A-06, B-01). Die Migration der Bestandstests hat kein Regelwerk (A-22). |
| Abhängigkeiten (Q4) | teilweise | Regeln lückenhaft gegenüber AGENTS §5.6 (A-15). `flutter_secure_storage` ist aktiv, laut README aber entfernt (D-02, B-28). |
| Varianten (P1), Server (P2) | gut | Drei APKs gebaut, Server-Endpunkte geprüft. Die Standardwerte des Servers sind widersprüchlich (A-14). |
| Deeplinks (P3), Web (P4) | teilweise | Deeplinks sind nur als Parser belegt, live im Browser ungeprüft (D-09). Lazy Loading ohne messbaren Nutzen. Wasm-Hinweis (D-17). |
| Migration (P5) | nur Plan | Kein Regelwerk für Bestandstests (A-22). |
| Zwischenablage, Kontextmenü | gut | STATE-039/UI-027 und Prototyp. Der Editor fehlt (D §5). |
| Formalia der Spec | mittel | Doppelte Regel-IDs (A-18), zerstörter Text in `spec/README.md` (A-19), Zähler und Status in `anforderungen.md` (A-20), doppelte `Q-21` (A-27). |

**Szenarien (AGENTS §8):** 1, 7, 8, 11, 12 und 13 laufen sauber. Abweichungen gibt es bei 2 (Symboltabellen), 3 und 5 (Mehrfachpflege), 4 (Reihenfolge), 6 (zweite Locale-Quelle in `Info.plist`, A-12) und 14 (Wrapper-Prüfweg, A-15). Details: a §3.

### 1.2 Ist es gute Architektur (Clean Architecture, SOLID)?
**Tragfähig, Note 3 mit Tendenz 2–.**
- **Stark:**
  - flutterfreier Kern, `sealed` für Tool-Art, Feldart, Ausgabe und Job-Ereignis
  - Ports (`KeyValueStore`, `AssetSource`, `SecretStore`), eine Composition Root je Auslieferung
  - Server ohne Tool-spezifischen Code, Generator ohne Fremdabhängigkeit, `architecture_test.dart` als Wächter
- **Verstöße:**
  - Der Kern hängt von seinen Plugins ab (B-02/B-03).
  - Die Tool-Arten sind nicht orthogonal (B-06).
  - Schnittstellen sind zu breit: `KeyValueStore` mit 6 Methoden, `AppServices` mit 11 Feldern (B-11).
  - `_TabHostState` (~330 Zeilen) und `_ToolPageState` (~244 Zeilen) sind God-Widgets (B-12).
  - Globaler UI-Zustand liegt außerhalb der Widgets (B-13).
  - `ToolDefinition.codec`/`longRunning` doppeln die Tool-Art (D-12).
- **Größtes Missverhältnis:** 472 Regeln und 43 ADRs stehen 11 Tools und ~20 Testdateien gegenüber (B-01, B-31). Das Zielbild in §3–§5 ist durch ADR-0042 veraltet (B-04).
- **Komplexität sparen (priorisiert, b §8):**
  1. Zielbild korrigieren und Nachträge kürzen.
  2. Unprüfbare Regeln auf SOLL setzen oder als ENTFALLEN markieren (470 → ~350).
  3. Die Pflichtdatei `model.dart` streichen, `createEntry()` wird eine Konstante (−1 Datei je Tool).
  4. Eine ID-Quelle für Multitool und Zahlenfolge.
  5. Kataloge als Parameter statt `*.g.dart`-Import im Kern.
  6. Codec und Calc zu einer Basis mit `FutureOr` und `ctx` zusammenführen.
  7. `mode`/`format`/`subtype` als automatische Felder.
  8. Prüfen, ob eine feste `pubspec`-Zeile den Asset-Generator ersetzt (unverifiziert).
  9. ADR-Wegweiser mit höchstens 6 Pflicht-ADRs.
  10. `flutter_secure_storage` entfernen.
- **Nicht sparen, sondern ergänzen:** `ErrorCenter` (B-19), Schlüsselkatalog (B-18), explizites `order` (B-05), Symboltabellen-Beleg (B-22).

### 1.3 Spiegelt das Handbuch die Spezifikation?
**Ja, Note 2,7.**
- **Stärken:**
  - 1 117 Links auf die Spezifikation, nur einer zeigt auf die falsche Datei (C-13).
  - Kein Widerspruch zur Spezifikation gefunden.
  - 125 Mermaid-Diagramme, alle mit Unterschrift und höchstens 15 Knoten.
- **Mängel:**
  - Kapitel 56 kopiert das UI-Handbuch, damit gibt es zwei Pflegeorte (C-02, ca. 1 900 → 400 Zeilen).
  - `handbuch/README.md` ist veraltet (C-03), Zeilenangaben zu Prototyp-Dateien stimmen nicht mehr (C-05).
  - Die Navigation ist flach mit 39 Einträgen, und die Reihenfolge weicht vom Lernpfad ab (C-04).
  - Code-Ausschnitte wiederholen sich: `tab_host.dart` 15×, die Zwischenablage steht in 3 Kapiteln (C-06, C-07).
  - Ausschnitte in `02-prototyp.md` weichen vom Code ab (D-11).
  - Diese Spec-Themen sind nicht ausreichend erklärt: UI-Tests (UIX-TST), Bootstrap (ARC-017–020), TOOL-033, STATE-021. Z2 (`stand-der-technik.md`) ist nirgends verlinkt (C-12).
- **Bilder:**
  - Die Startseiten-Bilder `proto-start-de` und `proto-start-expanded` sind veraltet und stehen neben dem neuen Stand (C-01).
  - Dieselben Bilder kommen immer wieder: Division 11×, ROT-13 8×, DMM 8× (C-08).
  - Bilder fehlen zu Fehlerdialog, Server/OpenAPI, Deeplink, Varianten und Tab-Übernahme (C-11).
  - Fehler in Baustein-Bildern: `gcwchoice-3` hat den Titel „Zeitzone“, zeigt aber Alphabete. `gcwnotice-1` zeigt Text ohne Leerraum, zwei Bilder sind angeschnitten (C2-01…07).
  - `tool-neu-handy` und `liste-suche-handy` sind fertig, aber nirgends referenziert (C2-09).

### 1.4 Prototyp
**Läuft, Note 2.**
- **Prüfstand:**
  - Web: Analyse ohne Befund, Build ok. Tests: Kern 83, Server 22, App 72 grün. Generator-Check ok.
  - Android: drei Debug-APKs gebaut (normal, gold, nightly).
  - Server: `/health`, `/openapi.json`, ROT-13 (200), Division durch 0 (422), unbekanntes Tool (404), Job (202) geprüft.
  - Nicht geprüft: iOS, Gerät, Emulator.
- **Architektur und UI:** gut abgebildet. Alle 27 Farbwerte aus `theme.dart` stehen auch in `refactoring/ui/`. Die Kommentare sind gut und für Einsteiger geeignet.
- **Mängel:**
  - README und HOWTO sind veraltet: Testzahlen, `secret_store`, „keine Unterdrückung“ (D-01, D-02, D-06).
  - Der Fehlerbericht wird nur vorgetäuscht (D-03).
  - `v1/tabs/active` und `v1/tabs/preview` werden geschrieben, aber nie gelesen (D-05).
  - Im Prototyp-Wurzelordner liegt die leere Datei `coordinate_formats.dart` (D-07).
  - IDs aus `microsecondsSinceEpoch` können im Web kollidieren (D-08).
  - Tabs haben zwei Schließwege mit unterschiedlichem Verhalten (D-13).
  - Jobs laufen nicht in einem Isolate (B-20, D-16).
- **Als Anschauungsobjekt** taugt der Prototyp für Kern, Tool-Arten, Feldmodell, Tabs, Verlauf, Fehler, Server, Varianten, i18n, Zwischenablage, Tabellen und Listen.
- **Es fehlen** (d §5): Symboltabellen-Ordner, Profile/Willkommen, echte Deeplinks, Karte, Formelrechner, Painter, Isolates, Zwischenablage-Editor, Semantics- und Golden-Tests.

## 2. Maßnahmenplan (dedupliziert, priorisiert)

Je Maßnahme: Teilbefunde (Detail im Teilbericht), betroffene Orte. Reihenfolge = Empfehlung.

**Paket 1 – Wahrheit herstellen (klein, sofort):**
1. Prototyp-Doku korrigieren: README und HOWTO mit aktuellen Zahlen oder nur mit Befehlen. Die Unterdrückung ehrlich nennen (D-01, D-06).
2. `flutter_secure_storage` samt Adapter und Demo-Token entfernen, den Port behalten. Danach den Wasm-Hinweis prüfen (D-02, B-28, D-17).
3. Leere Datei `prototype/coordinate_formats.dart` löschen (D-07, B-30).
4. Tote Schlüssel `v1/tabs/active` und `v1/tabs/preview` löschen. Die Schließlogik der Tabs zusammenführen (D-05, D-13).
5. `onError` loggt den Fehler. Die Tab-ID bekommt einen Zähler oder Zufallsteil (D-04, D-08).
6. Formalia der Spec bereinigen: zerstörter Text in `spec/README.md`, doppelte IDs, `anforderungen.md`, doppelte `Q-21` (A-18, A-19, A-20, A-24, A-27).
7. Handbuch: README, Zeilenangaben und Ausschnitte aus `02-prototyp.md` aktualisieren. Den Link `30-zustand.md:187` korrigieren (C-03, C-05, D-11, C-13).
8. Bilder:
   - `proto-start-de` und `proto-start-expanded` neu aufnehmen (C-01).
   - `tool-neu-handy` in Kapitel 07 und `liste-suche-handy` in Kapitel 06 einbinden (C2-09).
   - Unterschriften C2-01, C2-02, C2-08, C-09 und C-17 korrigieren.

**Paket 2 – Architektur schärfen (mittel, vor dem Freeze-Bestätigen):**
9. Abhängigkeit im Kern umkehren: Kataloge als Parameter, `tool_entries.g.dart` nicht aus `gcw_core.dart` exportieren (B-02, B-03).
10. Generator-Widerspruch entscheiden, mit Rückfrage an die Maintainer nach AGENTS §9: Generator im Build oder generierte Dateien einchecken, mit `--check` in der CI (A-01, B-10).
11. Explizites `order` für alle Erweiterungspunkte, keine Defaults über `.first` (B-05, A-11, B-29).
12. Eine ID-Quelle für Multitool und Zahlenfolge (B-08). `codec`/`longRunning` aus der Tool-Art ableiten (D-12).
13. Tool-Arten orthogonal machen: Codec mit `FutureOr` und `RunContext` (B-06, A-10).
14. Zielbild §3–§5 an ADR-0042 angleichen, ADR-Wegweiser anlegen (B-04, B-31, A-28).
15. Prüfwege abgleichen: Regeln ohne existierenden Test auf vorhandene Tests umbenennen (`imports_test` → `architecture_test`), auf SOLL setzen oder als „Review“ kennzeichnen (A-06, B-01, B-27).

**Paket 3 – Lücken zur UI und zu Requirements schließen:**
16. Symboltabellen als sichtbare Tools regeln (Suche, Favoriten, Deeplink, Ablage der ZIPs). Ein Mini-Beleg im Prototyp (A-02, B-22).
17. Kategorien modellieren (IDs, Seiten, Reihenfolge), `ToolDefinition` um Beschreibung, Beispiel und Platzierung erweitern (A-03, A-05, B-24).
18. Widersprüche zur UI-Spec auflösen oder als DELTA begründen: Verlauf mit sensiblen Feldern, `restore_tabs`, Startziel, Gliederung der Einstellungen, „Häufig“ (A-04, A-09, A-21). Zusätzlich Regeln für „Fortsetzen“ und den Suchverlauf (A-17, A-23).
19. i18n vereinheitlichen: Schlüsselschema, Crowdin-Upload und `gen-l10n` zwischen Spec und ADR-0008/0019 abgleichen. `Info.plist` als zweite Locale-Quelle regeln (A-07, A-12, A-13).
20. Q1-Beleg: `ReportSink` mit `NoopReportSink` im Kern, Aufruf nur nach Tipp, mit Test. `ErrorCenter` einführen (D-03, B-19).
21. Abhängigkeitsregeln nach §5.6 vervollständigen, Server-Defaults vereinheitlichen, Regeln für die Migration der Bestandstests (A-14, A-15, A-22).
22. Den UI-Abgleich (Teil A2) nachholen: #131, HTML-Prototyp, UI-Handbuch gegen die Arc-Spec, dazu die Design-Tokens.

**Paket 4 – Handbuch straffen:**
23. Kapitel 56 auf eine Zuordnungstabelle mit Links ins UI-Handbuch kürzen (C-02, C2-10).
24. Navigation in Teile gliedern und am Lernpfad ausrichten (C-04).
25. Doppelte Ausschnitte und Zwischenablage-Texte auf eine Quelle mit Verweisen reduzieren. Die Bilder abwechslungsreicher machen (C-06, C-07, C-08).
26. Fehlende Erklärungen ergänzen: UI-Tests, Bootstrap, Isolates bei Jobs, `stand-der-technik.md` verlinken (C-12, D-16).
27. Fehlende Bilder ergänzen: Fehlerdialog, Server/OpenAPI-Antwort, Deeplink im Browser, Varianten-Icons, Tab-Übernahme (C-11).

## 3. Gesamturteil
Der Entwurf ist im Kern richtig: Er erfüllt die meisten Requirements aus #130, ist für ein kleines Team tragfähig und durch einen
lauffähigen Prototyp für Web, Android und Server belegt. Die Schwächen liegen auf drei Ebenen:
- **Glaubwürdigkeit:** Doku und Code widersprechen sich an mehreren Stellen, und viele Prüfwege existieren nicht.
- **Struktur:** Kern ↔ Plugin-Abhängigkeit, implizite Reihenfolgen, Mehrfachpflege der IDs, nicht orthogonale Tool-Arten.
- **UI-Grenze:** Symboltabellen, Kategorien, Tool-Metadaten und Verlaufsregeln sind nicht geregelt.

Pakete 1 und 2 sollten vor einem Architektur-Freeze erledigt sein, Paket 3 vor Beginn der Migration.

## 4. Umsetzungsstand (2026-12-02, nach Maintainer-Entscheid)
| Maßnahme | Stand |
|---|---|
| A-01/B-10 Generator-Regeln | vereinheitlicht: TOOL-009/010, ARC-010, CHK-007/028, ADR-0021/0040 (nur Asset-Block eingecheckt, `--check` in der CI). Feste `pubspec`-Zeile geprüft: kein Ersatz (Flutter-Verzeichniseinträge sind nicht rekursiv). |
| B-02/B-03 Kern hängt an Plugins | behoben: `Catalogs` per `RunContext`, `lib/catalogs.dart`, `all_tools.dart`; ARC-030/031 mit Architekturtests |
| A-02 Symboltabellen | TOOL-037/019: sichtbare Tools nach UI-Spec (Handbuch 22) |
| A-03 Kategorien | offen (Maintainer entscheidet später) |
| A-05 Tool-Metadaten | TOOL-002/016: `descriptionKey`, `exampleKey`, `tipKey`, `placement` optional |
| A-04 vertrauliche Felder | entfallen (STATE-004/025, NAV-006, CHK-021 ENTFALLEN, DELTA-036; `FieldSpec.sensitive` entfernt) |
| A-04 Start/Tabs | STATE-036 mit `restore_tabs` und „Beim Start“ (DELTA-037); im Prototyp nicht umgesetzt |
| A-09 Einstellungen | unverändert (entspricht der UI-Spec) |
| D-01/D-02/D-06/D-07 Prototyp-Doku | README/HOWTO korrigiert, Leerdatei gelöscht |
| D-03 Fehlerbericht | `ReportSink`/`NoopReportSink` im Kern, Opt-in-Knopf mit Test |
| C-01/C-03/C-11/C2-09 Bilder, README | Startseiten neu, vier neue Bilder (Tab-Kopie, Deeplink, Fehlerdialog, OpenAPI), zwei UI-Bilder eingebunden, README aktualisiert. Bild „Varianten“ fehlt (kein Gerät). |
| C-02 Kapitel 56 | auf Übersicht plus fünf Prototyp-Bausteine gekürzt (1 897 → 386 Zeilen) |
Prüfung: Kern 86, Server 22, App 72 Tests grün; Analyse ohne Befund; Generator-Check ok; Web-Build ok; Handbuch-Check ok.
