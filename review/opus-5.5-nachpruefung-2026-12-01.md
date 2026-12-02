# Nachprüfung der Review-Befunde und UI-Vollständigkeit (Claude Opus 5.5)

Hinweis: KI-unterstützter Review, nicht reviewt
Status: Entwurf · Datum: 2026-12-01 · Betrifft: alle

**Grundlage:** `review/opus-5.5-voll-2026-12-01-r2.md` (im Folgenden „r2“). Geprüft wurden nur die seither geänderten Dateien (Zeitstempel 03:22–03:34) und gezielte Stellen in `refactoring/ui/doc/`.

**Methode:** Je Befund die betroffene Regel bzw. Zeile neu gelesen. Querchecks per `Select-String`, unter anderem auf:
- `MUSS NICHT|MÜSSEN NICHT`, `Wasm`, `CHANNEL`, `\b501\b`, `RunContext\.cancel`, `JobSink|CancellationToken|checkpoint`, `cancelled`, `Ring`, `GcwJob\b`;
- Mojibake (UTF-8-Lesen, Regex `\u00C3[\u0080-\u00BF]|\u00E2\u20AC`).

Die IDs wurden per `^\| <PRÄFIX>-<NNN> \|` neu gezählt: **441 Regeln** (Teil A 371, Teil B 70), keine Lücken, keine Duplikate.

## 1. Kurzurteil

1. Von 28 Einzelbefunden aus r2 sind **12 geschlossen, 14 teilweise, 1 offen, 1 zurückgezogen**. Damit sind alle drei Blocker inhaltlich gelöst: `run`/`runJob` sind einheitlich, die alten Job-Regeln entfallen, und das Job-UI folgt jetzt der UI-Spezifikation.
2. Die Reste sind überwiegend redaktionell: ein sequenzbezogener Diagrammrest in `handbuch/src/45-jobs.md`, das veraltete `prototype/README.md`, CHK-010 und Szenario 10.
3. Eine echte Restkollision bleibt: **CI-009** schreibt weiter „Wasm + JS-Rückfall“ vor und widerspricht damit BUILD-016.
4. Die Überarbeitung hat **neue Befunde** erzeugt. Am wichtigsten: ADR-0035 führt eine neue Toolchain ein (Mermaid-CLI), die nach AGENTS §9 eine Maintainer-Freigabe braucht, und die Liste der generierten Dateien in TOOL-031 ist unvollständig, obwohl die Regel „genau diese Rollen“ verlangt.
5. **UI-Konzepte:** **87 von 112** sind als Regel vorhanden. 20 gelten nur über die Sammelklausel bzw. den Detailkatalog, 8 davon sollten eine eigene Regel bekommen. **5 Lücken** bleiben (2 fehlen, 3 widersprüchlich). DELTA-024 übernimmt sieben UI-Kapitel pauschal mit einer Zeile; das ist teilweise nur umetikettiert.

## 2. Teil 1 – Nachprüfung aller Befunde

### 2.1 Blocker, Major, Minor

| Befund | Status jetzt | Beleg (aktueller Stand) | Rest |
|---|---|---|---|
| B1 `run`-Vertrag dreifach | **geschlossen** | JOB-001 (`spec/15-jobs.md:10`), TOOL-024 (`spec/02-tool.md:54`), ADR-0034:14/20, ADR-0020:26, ADR-0028:13, `45-jobs.md:29/35`, Beispiel `spec/02-tool.md:81`; JOB-016 regelt `runJob` ohne `longRunning` auf dem Server | `spikes/s10-jobs/README.md:38` nennt noch `Result<ToolOutput> run(model)`. Als historischer Spikebefund vertretbar, ein Hinweis „überholt durch JOB-001“ wäre sauberer |
| B2 alte Job-MUSS-Regeln aktiv | **geschlossen** | ERR-017 und ERR-019 `ENTFALLEN` (`spec/06-fehler.md:44/46`), NAV-011 verweist auf JOB-015 (`spec/04-navigation.md:24`), `offene-fragen.md:199` korrigiert | Der ENTFALLEN-Text von ERR-017 trägt **neuen** Regelinhalt („`JobFailed(TimeoutException)`“). Das ist ein neuer Widerspruch, siehe N4 |
| B3 Job-UI gegen UI-Spec ERR-82/83/87/88 | **teilweise** | inline + kein Dialog: JOB-012. Linear, Abbruch → idle: JOB-013. Neustart bei Eingabeänderung, latest wins: JOB-014. 30 s: JOB-021. Außerdem UI-020, UIX-APP-017, DELTA-019, `45-jobs.md` §8 | Veraltete Reste: `45-jobs.md:106` (Sequenzdiagramm endet mit „Zustand cancelled“), :76 (Kommentar „Makrotask-Yield“ statt zeitbasiert), :94 („keine CPU mehr … JOB-009“, JOB-009 sagt das nicht mehr). ADR-0009:74 („Ring“). `prototype/README.md:14/32/33/35` (`GcwJob`, „Ring“). „Sofern das Tool kein anderes Limit deklariert“ (JOB-021) hat kein Feld in TOOL-002/TOOL-030 (N5) |
| M1 Web-Pause | **teilweise** | JOB-010 zeitbasiert, 8 ms | JOB-010 verweist auf **„S-10b“**, diesen Spike gibt es weder als Ordner noch in `spikes/README.md` (0 Treffer). Die Web-Laufzeit bleibt **unverifiziert** |
| M2 Isolate-Regeln | **geschlossen** | JOB-022 (Snapshot, Assets durch den Host), JOB-023 (Isolate-Fehler/`onExit` → `JobFailed(InternalException)` + `ErrorCenter`), `45-jobs.md:122-129` | `BackgroundIsolateBinaryMessenger` unter 3.50 weiter **unverifiziert** (offen als F9) |
| M3 Server-Job-Vertrag | **geschlossen** | JOB-024 (429 + `Retry-After`, kein Queue, `GCW_JOB_TIMEOUT_MS`), JOB-025 (404, `failed` mit problem+json), JOB-026/BUILD-013 (Env-Variablen), JOB-017 (letztes `JobPartial`), ERR-012 (404/409/429), Nachtrag ADR-0010:84-86, ADR-0030:74 | ADR-0030:29 sagt im Entscheidungstext weiter „lange exponierte Tools → 504“; der Nachtrag :74 korrigiert das. Vertretbar |
| M4 Normverben | **geschlossen** | 0 Treffer für `MUSS NICHT\|MÜSSEN NICHT` in `spec/`. ERR-013, UI-010, NAV-006, L10N-021 nutzen jetzt `DÜRFEN NICHT` | – |
| M5 Wasm-Reste | **teilweise** | NAV-014 ENTFALLEN, ADR-0023:13/50, `zielbild.md:140`, A-06 (widerlegt), `stand-der-technik.md:44` korrigiert | **CI-009** (`spec/14-build-pipeline.md:22`): „Der Web-Build MUSS Wasm und JS-Rückfall erzeugen“ widerspricht BUILD-016. Die UI-Quelle ARC-2 (Wasm primär) hat **keine** DELTA-Zeile. Der ENTFALLEN-Text von NAV-014 trägt die lebende Anforderung „Basis-Pfad konfigurierbar“ (N9). ADR-0013:48 nennt Web-Wasm noch als Risiko (unkritisch) |
| M6 CHANNEL doppelt | **teilweise** | BUILD-003 nur noch `BASE_URL`; Befehl `spec/09-build-server.md` §4 ohne `--dart-define=CHANNEL` | `zielbild.md` Szenario 10: „Flavor + `dart-define`, Name/Logo/ID“ ist veraltet. ADR-0010:11-12 im Haupttext (Nachtrag 4.1 vorhanden, vertretbar) |
| M7 501-Reste | **geschlossen** | ERR-012 ohne 501; ADR-0020:70 (base64/omitted); `anforderungen.md:157/173`; Q-02 (`offene-fragen.md:57/60`) | – |
| M8 generierte Dateien | **teilweise, neuer Widerspruch** | TOOL-031 + Tabelle (`spec/02-tool.md:28-39`), NAV-015 → `tool_runners.g.dart`, Zielbild §4 erweitert | Die Tabelle nennt 6 Dateien, Zielbild und ADRs nennen weitere: `families.g.dart`, `selection_groups.g.dart`, `multi_tool_members.g.dart`, `symbol_tables.g.dart`, Format-Registry (`zielbild.md` §9) und `exceptions.g.dart` (ADR-0033:24). TOOL-031 verlangt „genau die folgende Rolle“, macht diese Dateien damit formal unzulässig (N3) |
| M9 Zielbild/Szenarien | **teilweise** | Kopf auf 0001–0034, §7 `run(model, ctx)`, Szenario 1 mit `run.dart`, Szenario 3 als Familienmitglied „kein eigener Ordner“, Szenario 4 ohne App-View, §10 Freeze bis 0032/0034, §11 aktualisiert | Szenario 10 (siehe M6). Szenario 8 trennt weiter nicht „neu/geändert“ von „beteiligt“. **CHK-010** (`spec/12-checklisten.md:23`) verlangt weiter `number_sequences/<name>/definition.dart` und widerspricht damit TOOL-001 und Szenario 3. Die Freeze-Liste nennt ADR-0035 nicht, `anforderungen.md:7` erklärt „ADR-0001–0035 eingefroren“ |
| M10 Handbuchplan/Diagramme | **geschlossen, neuer Befund** | 22 Kapitel (`handbuch/README.md:12-36`), ADR-0035 (Diagramme, Einbettung, Hell/Dunkel) | ADR-0035 Option 2 braucht `mmdc` (Node.js + Headless-Browser) oder einen „Dart-Renderer“ (**unverifiziert**, ob es ihn gibt) und ein Link-Umschreibe-Skript für das eingebettete UI-Handbuch. Das ist eine neue Toolchain → Eskalation nach AGENTS §9 (N1). `handbuch/README.md:18` nennt CHK-001–038, es gibt nur 37 |
| M11 Teil B unvollständig | **teilweise, teils umetikettiert** | Neu: DELTA-024–027, UIX-APP-019/020/021, `spec/16-ai.md` (AI-001–010), Sammelklausel präzisiert (`13-ui-delta.md:7-9`, DELTA-017) | DELTA-024 übernimmt UI-Kapitel 03/06/07/08/09/09a/10a **pauschal** mit einer Zeile. Darunter verborgene Konflikte: ARC-2 Wasm, `LimitExceededException(time)` (UI ERR-82) vs. `TimeoutException`, Fachwidget-Namen `GcwMapView`/`GcwPainterView` vs. `GcwMap`/`GcwPainter`. Weiter keine Arc-Regel für `ToolErrorState` (UI 07 §12), Speicher-Lebenszyklus ST-233–236, Web-Kontextmenü WEB-81–83 und die Zuordnung der 81 Ausnahmen aus 09a. DELTA-027 verspricht eine „Kapitelvorlage“ in `spec/16-ai.md`, die dort fehlt (N6) |
| M12 Kodierung/Tabellen | **geschlossen** | 0 Mojibake-Treffer; die Zeile „un.dart.“ ist entfernt; `` `n `` in `spec/README.md` beseitigt; DELTA-018–023 stehen in der ersten Tabelle | – |
| M13 Kapitel 45 | **teilweise** | `pumpTool(tester, 'slow_counter', jobRunner: runner)`, englische Texte (`45-jobs.md:226-235`), `JobFailed(AppException)` (ADR-0034:30, ERR-018), Golden-Umfang einheitlich (ADR-0009:77, TEST-023, UIX-TST-014), `ToolRunner per Tool` / `JobRunner Host` (`45-jobs.md:48-50`), JOB-005 und Handbuch gleich (≈ 1.000, nie < 100) | `45-jobs.md:76/94/106` (siehe B3). TEST-005 kennt die Signatur `pumpTool(tester, toolId, start:)` ohne `jobRunner:` und muss angeglichen werden |
| m1 README | **teilweise** | `README.md:27` („alle bestanden“) korrigiert, ADR-Liste bis 0035 | Kopf `README.md:4` steht auf „Runde 5.1“, die übrigen Dateien auf 5.2. Die Konsistenztabelle trägt den Titel „Runde 1–4.1“ |
| m2 anforderungen | **teilweise** | P6 als Zusatz-ID gekennzeichnet; COMP-021 (irrationale Zahlen) unter T4; JOB-016–026 unter P2; JOB-023 unter Q1 | Q2 führt nur JOB-012–015 (JOB-021 fehlt), U3 nur JOB-015 (JOB-014/021 fehlen). „ADR-0001–0035 eingefroren“ (:7) widerspricht dem Status „Vorschlag“ von ADR-0035 und der Freeze-Liste im Zielbild |
| m3 Regelzählung | **zurückgezogen** | Meine r2-Zählung hatte L10N nicht erfasst (Regex `[A-Z]+` passt nicht auf `L10N`). 349 war damals richtig. Aktuell stimmen 371 + 70 = 441 mit `spec/README.md` überein | – |
| m4 Dubletten Teil A/B | **teilweise** | `spec/ui/README.md` regelt jetzt, dass bei Wiederholung die UI-Regel maßgeblich ist | Dubletten bestehen weiter (z. B. UIX-APP-014 = UIX-APP-018). UIX-APP-017 zitiert weiter „ARC-77-88“ (gemeint: UI ERR-77–88). „UI-Regel“ ist doppeldeutig: Arc-`UI-001` oder UI-Quelle `UI-1` (N7) |
| m5 offene-fragen | **teilweise** | A-06 widerlegt; Q-02, Q-06, Q-09 aktualisiert; Q-21 neu | `offene-fragen.md:258`: „Offen sind nur die Technik-Spikes S-3/S-4b/…/S-1b in Runde 6“ ist veraltet |
| m6 Mini-Umfang | **teilweise** | ADR-0024:102 und Q-08 nennen `slow_counter` | `prototype/README.md:14/32/33/35` veraltet (`GcwJob`, „Ring“) |
| m7 Kapitel 90 | **teilweise** | Kopfzeile „Hinweis: …“, relative Links, kein `cd`, `--exclude-tags …isolate`, Image als unverifiziert markiert (`90-build-pipeline.md:3-9/47-63`) | Die Begründung „`cd` wirkt nur bis zum Zeilenende“ ist vermutlich falsch: Woodpecker führt die Befehle eines Schritts als ein Skript aus (**unverifiziert**). Ob `dart test packages/gcw_core` und `flutter test packages/gcw_app` vom Workspace-Stamm aus laufen, ist **unverifiziert**. Der Nachtlauf mit Tag `isolate` hat weiter **keine** CI-Regel in `spec/14` |
| m8 Job-Zählung | **geschlossen** | ADR-0034:55-56 (23 Definitionen, breitere Suche 29) | – |
| m9 Job-Regeln prüfbar | **geschlossen** | JOB-005 als SOLL mit Definition „Arbeitsschritt“; JOB-009 ohne CPU-Zusage | – |
| m10 Ort der Ausnahmenliste | **geschlossen** | ADR-0033:23-24 (`exceptions.g.dart` aus `body: CustomBody`) | Fehlt in TOOL-031 (N3) |
| m11 Mini-Web-Beleg | **offen** | `prototype/README.md:38` behauptet weiter „Web-Chunking … ausführbar belegt“ ohne Browser-Test | Abnahme um einen manuellen Web-Lauf ergänzen oder den Satz streichen |
| m12 `flexValues` | **geschlossen** | UIX-KIT-004 ohne `flexValues`, Layout über `GcwLayout`-Tokens | – |

### 2.2 Punkte aus r2 §8 (Jobs), §9 (Spec) und §10 (Historie)

| Punkt | Status | Beleg | Rest |
|---|---|---|---|
| Teilergebnisse | teilweise | Server: JOB-017 (letztes Partial) | Wie `GcwJobArea` ein `JobPartial` zeigt, ist undefiniert |
| Zeitlimit | teilweise | JOB-021 (App 30 s), JOB-024/026 (Server) | Kein Feld für ein Tool-Limit (N5); Fehlertyp widersprüchlich (N4) |
| Neustart / latest wins | geschlossen | JOB-014 | – |
| Fehlertyp `JobFailed` | geschlossen | ADR-0034:30, ERR-018 | Ausnahme Zeitlimit (N4) |
| Isolate-Lebenszyklus | geschlossen | JOB-022/023 | App im Hintergrund (`AppLifecycleState`) für laufende Jobs ungeregelt (0 Treffer) |
| Server-Zustandsmaschine/Limits | geschlossen | JOB-018/024/025/026 | – |
| FakeJobRunner im Harnisch | teilweise | `45-jobs.md:229` | TEST-005-Signatur angleichen |
| Integrationstest `isolate` | teilweise | TEST-025, `90-build-pipeline.md:58-63` | Keine CI-Regel für den Nachtlauf |
| Reine Review-Prüfwege als SOLL (r2 §9) | offen | z. B. BUILD-004, UI-012, DELTA-015–017, JOB-014 (teilweise) | Unverändert. `spec/README.md` „Pflege“ verlangt das selbst |
| R1-M7 Asset-Vertrag (r2 §10 „wieder offen“) | geschlossen | `run(M, RunContext)` mit `assets` | – |
| R1-M9 P1 umetikettiert | teilweise | BUILD-003/021 bereinigt | Zielbild Szenario 10 |
| R2-B1 regressiert | geschlossen | siehe B1 | – |
| „Vereinheitlichung `MUSS NICHT`/`DARF NICHT` erledigt“ (`offene-fragen.md:252`) | **jetzt zutreffend** | 0 Treffer | – |

## 3. Teil 2 – UI-Konzepte gegen die arc-Spezifikation

**Quellen:** `refactoring/ui/doc/spec/*.md` (13 Kapitel + `ai/*`), `refactoring/ui/doc/handbuch/src/*.md` (19 Kapitel, Gliederung) und der Prototyp `gcw-paper-prototype.html` (gezielte Begriffssuche).

**Status:**
- **V** = als Arc-Regel oder ADR vorhanden.
- **D** = nur über Delta, Sammelklausel (DELTA-017/024) oder den UI-Detailkatalog abgedeckt.
- **F** = fehlt.
- **W** = widersprüchlich.

### 3.1 Rahmen und Plattform (UI 05 §1, 08; Hb 10 §1/§7)

| # | Konzept | Arc-Ort | Status | Empfehlung |
|---|---|---|---|---|
| 1 | Fensterklassen compact/medium/expanded | UI-002, UIX-APP-001, DELTA-013 | V | – |
| 2 | Eine UI für App und Web, Bottom-Nav/Sidebar | UIX-APP-002/003, UI-003 | V | – |
| 3 | Spalte „Offene Tools“ (expanded) | UIX-APP-008 | V | – |
| 4 | Zurück/Routen, Tab-Zustand bleibt | UIX-APP-004, NAV-002 | V | – |
| 5 | Web: Fokus, Hover, Tastatur | UIX-KIT-007 | V | – |
| 6 | Web: Kontextmenü-Sperre, Eintrag „Zwischenablage…“ (WEB-81–83) | – (nur DELTA-017) | D | UIX-KIT-014 ergänzen; der Adapter liegt in `platform/**/*_web.dart` (ARC-013) |
| 7 | Web-Build-Ziel | BUILD-016 (JS) vs. UI ARC-2 (Wasm) und CI-009 | **W** | DELTA-028 „Web-Ziel JS (S-3)“; CI-009 korrigieren |
| 8 | Basis-Pfad/Unterpfad (`--base-href`) | nur im ENTFALLEN-Text NAV-014 | **F** | in BUILD-019 überführen |
| 9 | Plattformadapter, Fähigkeitsstufen | ARC-012–015, UIX-KIT-012 | V | – |
| 10 | Lazy Loading, Platzhalter, Ladefehler mit Retry | NAV-015/016, UIX-APP-012/019/020 | V | – |
| 11 | Teilen-Link, Deeplinks, App/Universal Links | NAV-003–007/017/018, UIX-APP-015 | V | – |
| 12 | Unterseiten | NAV-019, TOOL-027, DELTA-018 | V | – |
| 13 | 404 mit Suche | UIX-SCR-007, NAV-005 | V | – |

### 3.2 Start, Profile, Suche, Listen, App-Seiten (UI 05 §2–5, §8; Hb 11 §9–10, Hb 50)

| # | Konzept | Arc-Ort | Status | Empfehlung |
|---|---|---|---|---|
| 14 | Erststart/Willkommen mit Profilwahl, Datenschutz-Hinweis | UIX-APP-005, UIX-SCR-001 | V | – |
| 15 | Startseite „Neu hier“ / „Erfahren“ (Blöcke Aus/Liste/Kacheln) | UIX-APP-006/007 | V | – |
| 16 | Profilwechsel | UIX-SCR-010 | V | – |
| 17 | Suche (Build-Index, Synonyme, diakritikfrei) | UIX-APP-009, L10N-013–015 | V | – |
| 18 | Werkzeuglisten (`GcwToolList`) | UIX-APP-010 | V | – |
| 19 | Favoriten | UIX-APP-010, STATE-008 | V | – |
| 20 | „Zuletzt benutzt“ (Anzeige, Länge, Sortierausnahme D18) | STATE-008 (nur Schlüssel) | D | genügt (sichtbares Verhalten) |
| 21 | Kategorien/Gruppen-Seiten | TOOL-012, NAV-002 `/group` | V | – |
| 22 | Kontextaktionen am Listeneintrag (Long-Press/Rechtsklick, Prototyp) | – | D | genügt |
| 23 | Über, Neuigkeiten, Spenden-Dialoge | UIX-SCR-004/011, ARC-020 | V | – |

### 3.3 Tool-Seite (UI 05 §6; Hb 50 §6–7)

| # | Konzept | Arc-Ort | Status | Empfehlung |
|---|---|---|---|---|
| 24 | Kopf, Aktionsleiste, Verlauf, Teilen/Info/Mehr, Tipp-Karte | UIX-APP-011 | V | – |
| 25 | Ergebnisleiste/Kopieren erreichbar | UI-005 | V | – |
| 26 | Modus-Umschalter Encode/Decode im Rahmen | UI-004, TOOL-006 | V | – |
| 27 | Menüs/Sheets (Reihenfolge, 48 dp) | UIX-APP-016 | V | – |
| 28 | QR-Code im Teilen-Sheet (Prototyp) | – | D | genügt |
| 29 | Tool-Info und Lizenz je Tool | TOOL-017, UIX-SCR-005 | V | – |
| 30 | Fehler-UI (Feldhinweis, `GcwNotice`, Dialog, `GcwErrorView`, `ErrorBoundary`) | ERR-006–010, UIX-SCR-009, UIX-KIT-008 | V | – |
| 31 | `ToolErrorState` (UI 07 §12) | – | D | Delta-Zeile oder Verweis in ERR-006 |
| 32 | Job-UI inline, linear, idle, latest wins, 30 s | JOB-012–015/021, UI-020/021, UIX-APP-017/018, DELTA-019 | V | Rest N5 |
| 33 | Werte an anderes Tool übergeben | UIX-APP-021, DELTA-026 | V | Wie Objekte (z. B. Kartenpunkte) übergeben werden, ist offen (N11) |

### 3.4 Tabs (UI 06 §9, 05 §7; Hb 10 §4)

| # | Konzept | Arc-Ort | Status | Empfehlung |
|---|---|---|---|---|
| 34 | Tabs nur auf Wunsch, öffnen/kopieren | STATE-013, UIX-APP-013 | V | – |
| 35 | Tab-Inhalt (Snapshot, Vorschau, `touchedAt`) | STATE-012 | V | – |
| 36 | Limit 20 × 16 KiB, volle Liste lehnt ab | STATE-009/016 | V | – |
| 37 | Feldkopie zwischen Tabs | NAV-009, STATE-014 | V | – |
| 38 | `_tab`/`_resume`, „Fortsetzen“ | NAV-007/008/010 | V | – |
| 39 | Tab-Wechsel bricht Job ab | JOB-015, NAV-011, UIX-APP-014/018 | V | Dublette 014/018 zusammenführen |
| 40 | Schließen und Verlaufseintrag | STATE-015, UIX-APP-013 | V | – |

### 3.5 Zustand, Verlauf, Einstellungen (UI 06; Hb 11 §13)

| # | Konzept | Arc-Ort | Status | Empfehlung |
|---|---|---|---|---|
| 41 | Record-Format, Schlüsselschema | STATE-006/008, DELTA-001 | V | – |
| 42 | Größengrenzen, Pruning | STATE-009/010 | V | – |
| 43 | Speicherfehler, Safe-Mode | ARC-019, STATE-011/019 | V | – |
| 44 | Repositories und Scopes | STATE-005, ARC-016 | V | – |
| 45 | Verlauf: Einträge, Vorschau, Begrenzung | STATE-003/010/015 | V | – |
| 46 | Verlauf bzw. alle Daten löschen (UI 06 §15) | – | D | STATE-021 ergänzen (Prüfweg `privacy_test`) |
| 47 | Speicher-Lebenszyklus: Flush bei `paused`/`hidden`/`detached` (ST-233–236) | – | D | STATE-022 ergänzen. Betrifft den Arc-eigenen `ToolHost`; die implizite Übernahme reicht nicht |
| 48 | Einstellungen (Gliederung, Persistenz) | UIX-SCR-002/003, STATE-008 | V | – |
| 49 | Migration der Altdaten | STATE-017/018, A-19 | V | – |
| 50 | Sichern/Laden | STATE-020 | V | – |
| 51 | Sensible Felder | STATE-004, NAV-006 | V | – |
| 52 | App-Zwischenablage, Editor-Seite | UIX-KIT-010, UIX-SCR-006, NAV-002 `/clipboard` | V | – |
| 53 | App-Meta/Sitzung (UI 06 §11) | – | D | genügt |

### 3.6 Theme und Sprache (UI 02; Hb 20)

| # | Konzept | Arc-Ort | Status | Empfehlung |
|---|---|---|---|---|
| 54 | Hell/Dunkel, Systemvorgabe | UIX-THM-001 | V | – |
| 55 | Farben, Tokens, Datenfarben | UI-011, UIX-THM-002 | V | – |
| 56 | Maße, Tippziele | UI-012/015, UIX-THM-004 | V | – |
| 57 | Typografie, Schriften (Noto/Courier Prime) | UI-013, UIX-THM-005/006 | V | – |
| 58 | Kontrast WCAG AA | UIX-THM-003 | V | – |
| 59 | `style: auto` | UI-014, UIX-KIT-009 | V | – |
| 60 | Textskala 3.0, 360 dp | UI-016, UIX-THM-007 | V | – |
| 61 | Sprachwahl, Nachladen, Fallback | L10N-008/019/020, UIX-SCR-003 | V | – |
| 62 | Einstellung „Profil und Schrift“ (Schriftgröße, Prototyp) | – | D | genügt |

### 3.7 UI-Kit und Objektkatalog (UI 04, 04a; Hb 40–49)

| # | Konzept | Arc-Ort | Status | Empfehlung |
|---|---|---|---|---|
| 63 | Gemeinsame Bausteinregeln (Barrel, Feldbindung, Zustände, Tests) | UIX-KIT-001–012 | V | – |
| 64 | 61 Bausteine einzeln (Eingabe/Ausgabe/Struktur/Aktionen) | UIX-KIT-013 (Detailkatalog) | D | bewusst so, kein Handlungsbedarf |
| 65 | Dialoge, Sheets, Snacks (`showGcw*`) | UI-007, UIX-APP-016, UIX-SCR-009 | V | – |
| 66 | Listenbausteine (Grouped, Reorderable, ChipBar, SessionCard …) | UIX-APP-010 + Katalog | D | genügt |
| 67 | Medien (`GcwZoomPanel`, `GcwTouchCanvas`, Bild, Audio) | UIX-TST-007 (nur Fakes) | D | Zuordnung zu `PainterBody`/`FileBody` im Handbuch 55 erklären |
| 68 | Fachwidgets (`GcwPainterView`, `GcwPixelGrid`, `GcwBoardEditor`, `GcwKeyPad`, `GcwElementGrid`, `FormulaText`, `GcwMapView`, Koordinaten-Hüllen) | ADR-0013/0015/0033: `GcwMap`, `GcwPainter` | **W** | Namen angleichen oder Delta-Zeile; AI-002 (kanonische Namen) ergänzen |
| 69 | Ablöse alter Widgets (101 Klassen, H1–H83) | UIX-KIT-013, Hb 85 (geplant) | D | Runde 7 |
| 70 | Barrierefreiheit | UI-015, UIX-KIT-005, UIX-THM-003 | V | – |

### 3.8 Tool-Modell und Framework (UI 03; Hb 12)

| # | Konzept | Arc-Ort | Status | Empfehlung |
|---|---|---|---|---|
| 71 | `ToolField`, Feldarten, Metadaten | TOOL-004, TEST-006 | V | – |
| 72 | `ToolModel`, Snapshot | STATE-003 | V | – |
| 73 | `ToolDefinition` und Body | TOOL-002/028, DELTA-005/022 | V | Beispiel/Metadatenliste angleichen (N13) |
| 74 | `ToolEntry`, Loader, Lazy | TOOL-031, NAV-015 | V | Liste vervollständigen (N3) |
| 75 | Registry | TOOL-008–010 | V | – |
| 76 | Reaktivität | ARC-026, DELTA-025 | V | – |
| 77 | `ToolHost` | STATE-005, Zielbild §3 | V | – |
| 78 | Capability | ARC-015 | V | – |
| 79 | Adaptives Layout | UI-002/010, UIX-KIT-004 | V | – |

### 3.9 Tools, Familien, Ausnahmen, Spezial-UI (UI 09, 09a, 09b; Hb 60/61)

| # | Konzept | Arc-Ort | Status | Empfehlung |
|---|---|---|---|---|
| 80 | Kategorien, IDs, Aliase | TOOL-003, NAV-005 | V | – |
| 81 | Familien (25) | TOOL-013, COMP-015/019/021, TEST-010 | V | CHK-010 korrigieren |
| 82 | Auswahlgruppen (118) | TOOL-012 | V | – |
| 83 | Symboltabellen-Daten (Ordner, UI-only) | TOOL-019, COMP-020, TEST-011 | V | – |
| 84 | Symboltabellen-UI (Liste/Raster, Body-Zuordnung) | – | D | Body-Typ benennen (`SymbolTableBody` oder `PainterBody`) |
| 85 | Lizenzen und Quellen | TOOL-017, UIX-SCR-005 | V | – |
| 86 | Multi-Decoder | TOOL-020, COMP-016/017 | V | – |
| 87 | Datenbeschriftungen D21, Suchtexte D20 | L10N-005/012 | V | – |
| 88 | Ausnahmenliste: CustomBody ≤ 15 vs. 81 Einträge in 09a | TOOL-029, ADR-0033, DELTA-022 | D | Zuordnungstabelle 09a → Body-Typ fehlt (F10) |
| 89 | Karte | COMP-006–009 | V | – |
| 90 | Painter (inkl. Trefferzonen) | COMP-012, ADR-0015 | V | – |
| 91 | Tabelle | COMP-010/011 | V | – |
| 92 | Formelrechner | COMP-013/014 | V | – |
| 93 | Koordinaten (Eingabe, Auto-Erkennung) | COMP-001–005 | V | – |
| 94 | Migrationsschritte je Tool (UI 09 §14) | – | D | Runde 7 |

### 3.10 Fehler (UI 07; Hb 11 §8)

| # | Konzept | Arc-Ort | Status | Empfehlung |
|---|---|---|---|---|
| 95 | `AppException`-Taxonomie, `Result` | ERR-001–005 | V | – |
| 96 | Globale Hooks, `ErrorCenter`, `AppLog` | ERR-009/011, ARC-017 | V | – |
| 97 | Bericht/Diagnose ohne Nutzerdaten | ERR-010/016 | V | – |
| 98 | Fehlertyp beim Zeitlimit | ERR-017 (ENTFALLEN-Text): `TimeoutException` vs. UI ERR-82 `LimitExceededException(time)` vs. ADR-0034 `JobFailed(AppException)` | **W** | `AppException.limit(time)` festlegen (N4) |

### 3.11 Tests (UI 10, 10a; Hb 70)

| # | Konzept | Arc-Ort | Status | Empfehlung |
|---|---|---|---|---|
| 99 | Harnisch (`pumpTool`, `pumpApp`, `ToolHandle`) | TEST-005, UIX-TST-001 | V | Parameter `jobRunner:` aufnehmen |
| 100 | Darstellungsmatrix | TEST-009, UIX-TST-003 | V | – |
| 101 | Goldens | TEST-012, UIX-TST-004/014 | V | – |
| 102 | Testschema `ToolTestCase` | UIX-TST-008 | V | – |
| 103 | Konzepttests (Tabs, Zwischenablage, Deeplinks) | UIX-TST-010 | V | – |
| 104 | Adapter-Fakes | UIX-TST-007 | V | – |
| 105 | Testrezepte 10a (Karte, Formel, Multidecoder, Script, Wherigo) | DELTA-024 („bleiben im UI-Handbuch“) | D | genügt |
| 106 | Screenshots hell/dunkel | UIX-TST-011, ADR-0035 | V | – |

### 3.12 AI-Arbeitsweise und Doku (UI `ai/*`; Hb 80/90/00)

| # | Konzept | Arc-Ort | Status | Empfehlung |
|---|---|---|---|---|
| 107 | Arbeitsregeln für Agents | `spec/16-ai.md` AI-001–010, DELTA-027 | V | – |
| 108 | Kanonische Namen (UI `ENTSCHEIDUNGEN.md` §4) | AI-002 (6 Namen) | D | Liste vervollständigen, inklusive Widget-Namen (#68) |
| 109 | Kapitelvorlage | DELTA-027 verspricht sie, `spec/16-ai.md` enthält sie nicht | **F** | ergänzen oder DELTA-027 korrigieren |
| 110 | Daten und Skripte (Audit-Skripte, CSV) | – | D | Runde 7 (Migration) |
| 111 | Glossar, Referenz, Begriffsindex | Hb `95-glossar.md` (geplant) | D | genügt (Handbuch) |
| 112 | Entscheidungsregister D1–D24 / A1–A14 | `spec/README.md` (Konvention), DELTA-Tabelle | V | – |

### 3.13 Zählung

**87 von 112 Konzepten sind als Regel vorhanden (V)**. 20 Konzepte gelten nur über Delta, Sammelklausel oder Detailkatalog (D). Davon brauchen 8 eine eigene Regel oder Delta-Zeile: #6, #31, #46, #47, #67, #84, #88, #108. **5 Lücken:** 2 fehlen (#8, #109), 3 sind widersprüchlich (#7, #68, #98).

## 4. Neue Befunde aus der Überarbeitung

| ID | Severity | Befund | Beleg | Empfehlung |
|---|---|---|---|---|
| N1 | **Major** | ADR-0035 führt eine neue Toolchain ein: Mermaid → SVG mit `mmdc` (Node.js + Headless-Chromium) oder einem „Dart-Renderer“ (Existenz **unverifiziert**), dazu ein Skript, das das UI-Handbuch kopiert und Links umschreibt. AGENTS §9 verlangt dafür eine Rückfrage. Außerdem: ADR-0035 hat Status „Vorschlag“, `anforderungen.md:7` nennt es „eingefroren“ | ADR-0035:9-15/35/46 | Maintainer fragen (F11b). Alternativen: SVG einmalig im CI-Container erzeugen und einchecken, oder Mermaid-JS lokal gebündelt (Option 1) |
| N2 | **Major** | CI-009 widerspricht BUILD-016; die UI-Quelle ARC-2 (Wasm primär) hat keine DELTA-Zeile | `spec/14-build-pipeline.md:22`; UI `01-architektur.md:12` | CI-009 auf JS primär umstellen; DELTA-028 |
| N3 | **Major** | TOOL-031 („genau die folgende Rolle“) listet 6 generierte Dateien. Zielbild und ADRs nennen mindestens 6 weitere (`families.g.dart`, `selection_groups.g.dart`, `multi_tool_members.g.dart`, `symbol_tables.g.dart`, Format-Registry, `exceptions.g.dart`), dazu Suchindex und OpenAPI (Kapitel 90) | `spec/02-tool.md:28-39`; `zielbild.md` §4/§9; ADR-0033:24; `90-build-pipeline.md` §1 | Tabelle vervollständigen; der Generator ist das Kernstück von T1/T2 |
| N4 | Minor | Der ENTFALLEN-Text von ERR-017 enthält neuen Regelinhalt mit `TimeoutException` (`dart:async`, keine `AppException`). Widerspricht ADR-0034:30/ERR-018 und UI ERR-82 (`LimitExceededException(time)`) | `spec/06-fehler.md:44` | Regel in JOB-021 verschieben; Typ `AppException.limit(kind: time)` |
| N5 | Minor | Laut JOB-021 kann ein Tool „ein anderes Limit deklarieren“. Dafür gibt es kein Feld (TOOL-002/030). Ohne Feld bricht die App minutenlange Tools (Hash-Breaker) nach 30 s ab | `spec/15-jobs.md:30`, `spec/02-tool.md:10/60` | `timeLimit` (Duration?) in TOOL-030 aufnehmen |
| N6 | Minor | DELTA-027 verspricht in `spec/16-ai.md` eine Kapitelvorlage; sie fehlt. AI-002 nennt nur 6 kanonische Namen | `spec/13-ui-delta.md:38`, `spec/16-ai.md` | Vorlage ergänzen oder Delta-Text korrigieren |
| N7 | Minor | ID-Namensräume kollidieren: Arc `UI-001…`, `ERR-001…`, `ARC-001…` vs. UI-Quelle `UI-1…416`, `ERR-1…123`, `ARC-1…131`. Unterschied nur durch führende Nullen. „UI-Regel maßgeblich“ (`spec/ui/README.md`) ist doppeldeutig | `spec/13-ui-delta.md` (z. B. „ERR-12/26“), UIX-APP-017 („ARC-77-88“) | Verweise auf die UI-Quelle mit Präfix schreiben, z. B. `ui:ERR-82`; Konvention in `spec/README.md` |
| N8 | Minor | DELTA-024 übernimmt 7 UI-Kapitel pauschal; Konflikte bleiben verborgen (siehe #7, #68, #98) | `spec/13-ui-delta.md:35` | Konflikte als eigene Zeilen; DELTA-024 nur für widerspruchsfreie Reste |
| N9 | Minor | Der ENTFALLEN-Text von NAV-014 trägt die lebende Anforderung „Basis-Pfad konfigurierbar“ | `spec/04-navigation.md:33` | nach BUILD-019 verschieben |
| N10 | Hinweis | Q-21 legt fest: Mini (Runde 6) vor Handbuch (Runde 5). Das weicht von AGENTS §6.2 ab, ist aber eine Maintainer-Entscheidung | `offene-fragen.md:202-204` | „Handbuchreif“ heißt damit: bereit für Mini und danach Handbuch |
| N11 | Minor | `ToolHandoff(toolId, fields)` ersetzt `ToolHost.extra` (UI TL-68, z. B. `MapRequest`). Wie nicht-primitive Werte (Kartenpunkte) übergeben werden, ist offen. UIX-APP-021 hat kein Normverb („werden … übergeben“) | `spec/ui/22-rahmen.md:27` | Feldtypen für Listen/Koordinaten zulassen; Satz als MUSS formulieren |
| N12 | Minor | Kapitel 90: Die Begründung zu `cd` ist vermutlich falsch. `dart test <pfad>` / `flutter test <pfad>` vom Workspace-Stamm aus ist **unverifiziert** | `90-build-pipeline.md:58-63` | im Prototyp prüfen; bis dahin als „unverifiziert“ kennzeichnen |
| N13 | Minor | Das Beispiel in spec/02 nutzt eine Klasse `Rot13Definition extends ToolDefinition` mit `get body`. TOOL-002 verlangt die Top-Level-Konstante `toolDefinition`, und deren Metadatenliste nennt weder `body` noch `longRunning` (TOOL-030 verlangt `longRunning`). `45-jobs.md:196` nutzt die Konstante | `spec/02-tool.md:10/66-76` | eine Form festlegen; Metadatenliste ergänzen |

## 5. Offene Punkte für die nächste Schleife (aktualisiert)

| Nr. | Frage | Stand |
|---|---|---|
| F1 | Job-UI wie UI-Spezifikation? | **erledigt** (JOB-012–014) |
| F2 | Zeitlimits: App 30 s, Server `GCW_JOB_TIMEOUT_MS` 10 min | Werte gesetzt; **offen**: Maintainer-Bestätigung und Feld für das Tool-Limit (N5) |
| F3 | Tab-Wechsel beendet einen Job (auch Minuten-Jobs)? | **offen** (UX-Frage; spezifiziert ist „beenden“) |
| F4 | 429 ohne Warteschlange | in JOB-024 gesetzt; Bestätigung offen |
| F5 | Kurze Tools async mit Assets | **erledigt** (JOB-001) |
| F6 | Workspace mit reinem Dart-SDK auflösbar? | **offen**, unverifiziert (Kapitel 90 nutzt weiter ein `dart:3.14`-Image) |
| F7 | `deferred` mit ~1.000 echten Modulen, `loadLibrary`-Retry | **offen**, unverifiziert |
| F8 | Web-Zeitscheiben wirksam? | **offen**: „S-10b“ ist referenziert, existiert aber nicht |
| F9 | `rootBundle` im Hintergrund-Isolate (3.50) | **offen**, unverifiziert (JOB-022 erlaubt beide Wege) |
| F10 | Zuordnung der 81 Ausnahmen aus 09a zu Body-Typen, Grenze ≤ 15 | **offen** |
| F11 | Diagrammtechnik | entschieden (ADR-0035) |
| F11b | **neu:** Darf das Handbuch eine Node/Chromium-Toolchain (`mmdc`) und ein Einbettungsskript voraussetzen? | **offen**, Eskalation nach AGENTS §9 |
| F12 | UI-Handbuch einbetten oder verlinken? | entschieden: einbetten (ADR-0035) |
| F13 | P6 als Zusatz-ID | erledigt |
| F14 | CI-Image `cirruslabs/flutter:3.50.0` verfügbar? (Maintainer nennt 3.50.1) | **offen** |
| F15 | **neu:** `ToolHandoff` für Objekte (Kartenpunkte, Listen)? | **offen** (N11) |
| F16 | **neu:** Präfix für IDs der UI-Quelle (`ui:ERR-82`)? | **offen** (N7), Empfehlung: ja |
| F17 | **neu:** Laufende Jobs, wenn die App in den Hintergrund geht (Android/iOS)? | **offen** (0 Treffer zu `AppLifecycle` in `spec/`) |

## 6. Empfehlung

**Handbuchreif: noch nicht, aber nah.** Die Architektur ist widerspruchsfrei genug für das Prototyp; Q-21 zieht den Prototyp ohnehin vor das Handbuch. Vor dem Handbuchbau bleiben diese 5 Punkte:

1. **Web-Ziel bereinigen** (N2, N9, #7, #8): CI-009 auf JS primär umstellen, DELTA-028 für UI ARC-2 anlegen, den Basis-Pfad in BUILD-019 übernehmen.
2. **TOOL-031 vervollständigen** (N3, N13): alle generierten Dateien inklusive `exceptions.g.dart`; die Form der Definition (Konstante vs. Klasse) und die Metadatenliste (`body`, `longRunning`, `timeLimit`) vereinheitlichen.
3. **Job-Reste schließen** (B3-Rest, M13-Rest, N4, N5, m6, m11): `45-jobs.md:76/94/106`, ADR-0009:74, `prototype/README.md`, TEST-005-Signatur, Fehlertyp beim Zeitlimit, Feld für das Tool-Limit.
4. **Delta schärfen** (N6, N7, N8, #6, #31, #46, #47, #68, #84, #88): Konflikte aus DELTA-024 als Einzelzeilen; Regeln für Web-Kontextmenü, Speicher-Flush und Daten löschen; Widget-Namen angleichen; Kapitelvorlage; ID-Präfix für die UI-Quelle.
5. **Toolchain von ADR-0035 freigeben lassen** (N1, F11b). Dazu redaktionell CHK-010, Zielbild-Szenario 10, die README-Kopfzeile, `offene-fragen.md:258` und die Bereiche in `anforderungen.md` (Q2, U3).
