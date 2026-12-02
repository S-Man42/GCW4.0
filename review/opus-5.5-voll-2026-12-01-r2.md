# Zweitprüfung Gesamtentwurf, Runde 2 (Claude Opus 5.5)

Hinweis: KI-unterstützter Review, nicht reviewt
Status: Entwurf · Datum: 2026-12-01 · Betrifft: alle (T1–T6, U1–U7, Q1–Q4, P1–P6, Z1–Z2)

## 1. Kopf

| Punkt | Inhalt |
|---|---|
| Geprüfte Quellen | `AGENTS.md` §4–§8; `refactoring/arc/` vollständig (README, bestand, anforderungen, ui-abgleich, offene-fragen, stand-der-technik, zielbild, 34 ADRs, 22 Spec-Dateien, `handbuch/README.md` + 2 Kapitel, `prototype/README.md`, 13 Spike-READMEs, 2 Reviews); `refactoring/ui/doc/spec/` (Gliederung aller 13 Kapitel + `ai/*`, gezielt `07-fehler.md` §11/§15, `09-tools.md` §7), `refactoring/ui/doc/handbuch/` (Struktur, Diagrammtechnik); `lib/` stichprobenartig |
| Methode | Volltext der Job-, Tool-, Fehler-, Navigations-, Build-, Test- und UI-Teil-B-Kapitel; Querverweise per `Select-String` (Muster `JobSink\|CancellationToken\|RunContext.cancel\|Wasm\|501\|longRunning\|MUSS NICHT\|…`); ID-Zählung per Regex über `spec/*.md` und `spec/ui/*.md`; Bestandsstichprobe (`registry.dart` 12.314 Zeilen / 584 Imports, `gcw_async_executer.dart` 224 Zeilen – beide bestätigt) |
| Umfang | 34 ADRs, **395 Regel-IDs** (Teil A 328, Teil B 67), 14 Szenarien, 25 Anforderungs-IDs (24 aus AGENTS + P6) |
| Nicht geprüft | Prototyp-HTML visuell; Inhalte der 61 Baustein-Mockups; Rechenwege in `bestand.md` außer den zwei Stichproben |

## 2. Urteil in 5 Zeilen

1. Die Architektur trägt: Paketgrenze, Generator, Body-Varianten, Server-Katalog und das Job-Stream-Modell sind schlüssig, und die zentralen Spikes belegen sie.
2. **Handbuchreif ist der Stand noch nicht.** Der Tool-Ausführungsvertrag liegt in drei unvereinbaren Fassungen vor (B1), mehrere MUSS-Regeln zum alten Job-Modell gelten noch (B2), und das Job-UI weicht ohne Delta von der führenden UI-Spezifikation ab (B3).
3. Dazu kommen Nachlaufschäden der Runden 4.4–5.1: Reste von Wasm-Primär und 501, vertauschte Normverben (`MUSS NICHT` als Verbot), kaputte Kodierung in vier Spec-Tabellen, ein veraltetes Zielbild und veraltete Szenarien.
4. Das Job-Kapitel `handbuch/src/45-jobs.md` taugt als **Vorbild für die Form** (Diagramme, Beispiele, Testebenen, häufige Fehler), enthält aber falsche Beispiele. Der Kapitelplan deckt etwa 40 % der Konzepte ab.
5. Der Aufwand ist redaktionell, nicht architektonisch: Mit den Punkten aus §11 lassen sich B1–B3 und die Majors in 1–2 Sitzungen schließen, ohne einen neuen Klasse-C-ADR. Ausnahme: B3 braucht eine Maintainer-Entscheidung.

## 3. Befunde

### Blocker

| ID | Befund | Beleg | Auswirkung | Empfohlene Korrektur |
|---|---|---|---|---|
| B1 | **Ausführungsvertrag dreifach widersprüchlich.** (a) `Result<ToolOutput> run(M model)`: synchron, **ohne** `RunContext`. (b) `FutureOr<Result<ToolOutput>> run(M model, RunContext ctx)`. (c) `run` als Member von `ToolDefinition` | (a) ADR-0034:14, JOB-001, TOOL-024 (`spec/02-tool.md:42`), `handbuch/src/45-jobs.md:29`, S-10:38. (b) ADR-0024:13 mit Nachtrag :107 („`run`/`FutureOr` … bleiben gültig“), ADR-0028:13, Beispiel `spec/02-tool.md:70`. (c) ADR-0020:19 | Mit Fassung (a) kann ein kurzes Tool keine Assets laden (`AssetSource` ist nur `Future`, ADR-0024:48). Damit ist Review-2-B1/Review-1-M7 **wieder offen**. Ungeklärt bleibt auch, ob ein `runJob`-Tool ohne `longRunning` auf dem Server synchron läuft | Eine Fassung festlegen, Vorschlag: `FutureOr<Result<ToolOutput>> run(M, RunContext)` + `Stream<JobEvent> runJob(M, RunContext)`. Als Nachtrag in ADR-0034; JOB-001, TOOL-024, ADR-0020-Nachtrag, Handbuch 45 und S-10-Text anpassen. Eine Regel ergänzen: „`runJob` ohne `longRunning` → Server konsumiert den Stream bis `JobDone` innerhalb `GCW_TIMEOUT_MS`“ |
| B2 | **MUSS-Regeln des abgelösten Job-Modells gelten weiter** | ERR-019 („`RunContext` MUSS `assets`, `sink`, `cancel`, `timeout` tragen“) vs. TOOL-026/JOB-007. ERR-017 (`CancelledException` → 504) vs. JOB-008/ERR-018. NAV-011 („über `RunContext.cancel` abbrechen“) vs. JOB-008/JOB-015. `offene-fragen.md:199` behauptet „ERR-018/019 … angepasst“ | Agents und Entwickler finden zu jeder Job-Frage zwei gegensätzliche Pflichten. Das Handbuch kann keine eindeutige Regel zitieren | ERR-019 und ERR-017 als `ENTFALLEN (siehe JOB-007/008)` markieren oder neu fassen (Zeitlimit siehe M3). NAV-011 auf „kündigt das Abonnement (JOB-015)“ umstellen. `offene-fragen.md:199` korrigieren |
| B3 | **Sichtbares Job-Verhalten weicht ohne Delta von der UI-Spezifikation ab** (Rang 1, Q-01) | UI `07-fehler.md` ERR-87 (inline `GcwJobArea`, kein modaler Dialog), ERR-88 (`LinearProgressIndicator`), ERR-83 (Abbruch → `JobIdle`), ERR-82 (Eingabeänderung startet neu, nur der neueste Lauf wirkt, Zeitlimit 30 s, `retry`). Arc: JOB-013 „determinierter Ring“, Zustand `cancelled` mit Hinweis (`45-jobs.md:158`), JOB-014 lässt einen Dialog zu, kein „neuester Lauf wirkt“, kein Zeitlimit. DELTA-019 nennt nur `JobSink` | Verstößt gegen die Konfliktregel (AGENTS §3) und gegen DELTA-016. Ohne „latest wins“ zeigt die UI veraltete Ergebnisse, wenn sich die Eingabe während des Laufs ändert | Maintainer-Frage (§12, F1). Bis zur Antwort das UI-Verhalten übernehmen: inline, linear, Abbruch → idle, Neustart bei Eingabeänderung, latest wins. JOB-013/014 und `45-jobs.md` §8 anpassen. Jede bewusste Abweichung als DELTA-024 ff. eintragen |

### Major

| ID | Befund | Beleg | Auswirkung | Empfohlene Korrektur |
|---|---|---|---|---|
| M1 | Web-Job-Pfad **unverifiziert** und mit Laufzeitrisiko: `pause()` = `Future.delayed(Duration.zero)` je N Schritte | JOB-010; S-10 „Grenze: Kein Web-Lauf gemessen“ (`spikes/s10-jobs/README.md:41`); UI ERR-85 sieht Zeitscheiben von ~8 ms vor | Browser drosseln verschachtelte `setTimeout(0)` auf ≥ 4 ms (Browserverhalten, hier nicht gemessen). Bei 80 Mio. Schritten und 1 Pause je 1.000 Schritte wären das ~80.000 × 4 ms ≈ 5 min reine Wartezeit | Den Web-Adapter von `pause()` zeitbasiert machen: nur nach ≥ 8 ms Rechenzeit wirklich yielden. Die Stoppuhr steckt im Adapter, nicht in der Logik, daher kein Konflikt mit JOB-007. Mini-Spike S-10b im Browser |
| M2 | Isolate-Lebenszyklus unvollständig: Sendbarkeit des Modells, Asset-Zugriff im Isolate, unbehandelte Ausnahmen | `45-jobs.md:113` („über Port gespiegelt“); 0 Treffer für `BackgroundIsolate` in `refactoring/arc/`; UI ERR-80 (sendbare Ein-/Ausgaben), ERR-84 (`errorsAreFatal`, `onError`, `onExit`, `InternalException`) ohne Arc-Gegenstück | Ein `ToolModel` mit `GcwObservable`-Listenern ist nicht zuverlässig sendbar. `rootBundle` braucht im Hintergrund-Isolate `BackgroundIsolateBinaryMessenger` (**unverifiziert** für 3.50). Ein Absturz im Isolate führt in keinen definierten Zustand | Regeln ergänzen: `runJob` bekommt ein unveränderliches Snapshot-Modell. Assets lädt der Host vor oder initialisiert den Messenger. Isolate-Fehler oder `onExit` ohne Abschluss → `JobFailed(InternalException)` + `ErrorCenter` (`handled: true`) |
| M3 | Server-Job-Vertrag lückenhaft | JOB-016…019; BUILD-013 (keine Job-Variablen); ADR-0010:29/61-62 („keine Jobs“, ohne Nachtrag); ADR-0030:29 („lange exponierte Tools → 504“) | Offen sind: die Antwort beim 3. gleichzeitigen Job (429? 503? Warteschlange?), die Bedeutung der TTL (Aufbewahrung oder Laufzeit?), eine maximale Laufzeit (Jobs laufen sonst unbegrenzt), `GET` nach Ablauf (404/410), das Format von `failed` (problem+json?) und `JobPartial` im `GET` | JOB-021 ff.: Limit → `429` + `Retry-After`, keine Warteschlange. `GCW_JOB_MAX`, `GCW_JOB_TTL_MS`, `GCW_JOB_TIMEOUT_MS`. Ablauf → 404. `failed` → `{"state":"failed","problem":{…}}`. Partials: nur das letzte. Nachträge in ADR-0010/0030 |
| M4 | **Vertauschte Normverben:** `MUSS NICHT` wird als Verbot benutzt (RFC 2119: „nicht verpflichtend“) | ERR-013 (Stacktraces), UI-010, **NAV-006 (sensible Felder im Link)**, L10N-021; `offene-fragen.md:251` meldet die Vereinheitlichung als erledigt | Wörtlich gelesen sind Stacktraces in Antworten und sensible Felder in Links **erlaubt**. Prüfwege testen das Gegenteil des Regeltexts | Durch `DARF NICHT` / `DÜRFEN NICHT` ersetzen (redaktionell, IDs bleiben). Ein Lint-Test in `spec/` auf `MUSS NICHT\|MÜSSEN NICHT` |
| M5 | Web-Zielplattform widersprüchlich (Wasm-Primär-Reste nach S-3) | NAV-014 („Wasm mit JS-Rückfall“), ADR-0023:13/50, `zielbild.md:136`, A-06, `stand-der-technik.md:44`, ADR-0013:52 vs. BUILD-016, ADR-0005:22, S-3 | Die CI nach ADR-0023 würde das falsche Primärziel bauen. NAV-014 und BUILD-016 sind beide MUSS | NAV-014 `ENTFALLEN (siehe BUILD-016)`. Nachträge in ADR-0023 und Zielbild §6 korrigieren. A-06 als „widerlegt durch S-3“ kennzeichnen |
| M6 | Kanalquelle doppelt | BUILD-003 („`--dart-define` liefert `CHANNEL` und `BASE_URL`“) vs. BUILD-021 („zweites `CHANNEL` … unzulässig“); `spec/09-build-server.md:56` verwendet `--dart-define=CHANNEL=gold` | Zwei Wahrheiten für P1. Das Beispiel verletzt BUILD-021 | BUILD-003 auf `BASE_URL` beschränken, Befehl korrigieren |
| M7 | 501-Reste nach ADR-0030 | ERR-012 (501), ADR-0010:28/52/58, ADR-0020:63, ADR-0023:16 („501-Liste“); `anforderungen.md:173` („Symboltabellen liefern Schlüsselliste/Text … ~10,5 %“) vs. ADR-0030/COMP-020 (omitted) | Unklar, ob 501 noch existiert. Die Rückverfolgung dokumentiert eine verworfene Lösung als Maßnahme | ERR-012 ohne 501 (oder 501 nur für `CapabilityMissing`, falls gewollt). `anforderungen.md` §11 auf ADR-0030 umschreiben. Nachträge in 0020/0023 |
| M8 | Zuordnung der generierten Dateien widersprüchlich | NAV-015 („`deferred`-Importe ausschließlich in `tool_entries.g.dart`“) vs. TOOL-025/ADR-0028:17 (`tool_runners.g.dart`, App deferred); `zielbild.md` §4 nennt weder `tool_runners.g.dart`, `server_catalog.g.dart` noch `custom_views.g.dart`; ADR-0003:54 „CI (falls später)“ | Ein Agent kann den Generator nicht eindeutig bauen. Bei T2 ist nicht dokumentiert, welche generierte Datei alle Tools importiert und warum das zulässig ist | Eine Tabelle „generierte Dateien → Inhalt → importiert → deferred ja/nein → Prüfweg“ in spec/02 §2 (neue Regel TOOL-031), dazu Zielbild §4. NAV-015 auf `tool_runners.g.dart` korrigieren |
| M9 | Zielbild und Szenarien veraltet bzw. im Widerspruch zum Tool-Modell | `zielbild.md:4,6` (ADR-0001–0027), :150 `execute(fields, mode)` (laut ADR-0020:31 undefiniert), :196 „exakte Pins“ (vs. ADR-0027), §10 Freeze nur bis 0028, §11 „S-6b/S-4b neu“. Szenario 1 (:225) ohne `run.dart` (TOOL-001 Pflicht). Szenario 3 (:227) eigener Ordner je Zahlenfolge vs. TOOL-001 („Familienmitglied … kein eigener Ordner“). Szenario 4 (:228) fasst `gcw_app/lib/ui_kit/coordinate/…` an und verletzt damit den Sollwert ohne Kennzeichnung. Szenario 8 listet Rahmendateien als „angefasst“ | Das Zielbild ist laut AGENTS §6.2 das Freeze-Dokument. Ein Handbuch, das darauf verweist (§7.3), erbt die Fehler | §2–§11 gezielt nachziehen. In §9 Spalten „neu/geändert“ vs. „beteiligt (unverändert)“ trennen. Szenario 4: Format-UI über `FormBody`-Feldtyp oder als deklarierte Ausnahme |
| M10 | Handbuch-Kapitelplan deckt die Konzepte nicht ab; Diagrammverfahren nicht entschieden | `handbuch/README.md:12-22` (9 Kapitel, 2 vorhanden). Das UI-Vorbild hat **keine** Mermaid- oder SVG-Diagramme (0 Treffer in `refactoring/ui/doc/handbuch/*.html`). AGENTS §7.4 verlangt dann einen Klasse-B-Mini-ADR. Pflichtanleitungen aus AGENTS §7.3 („Neue Zahlenfolge“, Glossar, häufige Fehler) fehlen im Plan | Ohne Entscheidung ist Offline-Rendering (Mermaid-JS gebündelt oder vorgerendertes SVG) offen. Etwa 60 % der Konzepte stünden nur in der Spec (§6) | Kapitelplan nach §6 erweitern. Mini-ADR „Diagramme im HTML-Handbuch“ (Empfehlung: Mermaid-Quelle in `src/*.md`, beim HTML-Bau zu SVG rendern, keine Laufzeit-JS) |
| M11 | Teil B (`spec/ui/`) bindet nur die UI-Kapitel 02/04/05/06(teilw.)/07/10. Kapitel 03, 06, 07, 08, 09, 09a, 09b, 10a und `ai/*` haben weder Integrationsregeln noch Delta-Zeilen. Die Sammelklausel `13-ui-delta.md:7-8` („technische Aussagen nur, soweit sie … nicht widersprechen“) setzt Widersprüche stillschweigend außer Kraft | Konkrete nicht gelistete Konflikte bzw. Lücken: UI ERR-117–122 (Ladefehler `loadLibrary`, Retry; 0 Treffer in `refactoring/arc/`), TL-68 (Übergabe an ein anderes Tool über `ToolLink`/`ToolHost.extra`), FW-11 (`ToolField extends ValueNotifier`) vs. ARC-026 (`GcwObservable`), Zuordnung der 81 Ausnahmen aus 09a auf Body-Typen, `ai/ARBEITSREGELN.md` (kein Arc-Gegenstück) | Verstößt gegen DELTA-016. Lazy Loading (P4) hat keine Fehlerbehandlung. Agents fehlen Arbeitsregeln für den Neubau | Je fehlendes Kapitel eine Delta-Zeile oder 2–5 UIX-Regeln. Sammelklausel auf „sichtbares Verhalten“ beschränken. Neue Datei `spec/16-ai.md` oder `spec/ui/25-ai.md` (Arbeitsregeln, kanonische Namen) |
| M12 | Kodierungs- und Tabellenschäden in der normativen Spec | `spec/02-tool.md:42-43` (Mojibake `enthÃ¤lt`, abgeschnittene Doppelzeile „un.dart. \| …“), :45 TOOL-026; `spec/08-tests.md:42` TEST-019 (`MÃœSSEN`); `spec/13-ui-delta.md:35` DELTA-019; `spec/12-checklisten.md:78` CHK-035; `spec/README.md:68` literales `` `n `` (zwei Zeilen verschmolzen); DELTA-018–023 stehen mit 5 Spalten in einer 4-Spalten-Tabelle (`13-ui-delta.md:34-39`) \| Maschinelles Lesen (Agents, ID-Checks) ist unzuverlässig, Tabellen rendern falsch \| UTF-8 reparieren, Zeile 43 löschen, DELTA-018–023 in die obere Tabelle verschieben. Spec-Lint auf `Ã|â€` und Spaltenzahl |
| M13 | Fehler im Job-Handbuch und in seinen Testaussagen | `45-jobs.md:214`: `SlowCounterTool()` als Widget, obwohl das Tool `FormBody` (Daten) ist (`prototype/README.md:30`). :214 `pumpWithRunner` vs. TEST-005 (`pumpTool`, eigene Setups unzulässig). :217-218 deutsche Texte vs. TEST-020 (UI-Tests englisch). :234 „alle 1.000 Schritte (JOB-005)“ vs. JOB-005 („höchstens einmal je 100“). `JobFailed(code, message)` (ERR-018, S-10) vs. `JobFailed(ToolError)` (ADR-0034:28; `ToolError` ist nirgends definiert, ERR-001 kennt `AppException`). Goldens: ADR-0009:77 „fünf Zustände“ vs. TEST-023/UIX-TST-014 „nur running“. `ToolRunner` ist in spec/02:67 der Runner je Tool, in `45-jobs.md:46` der Host-Dienst, in ADR-0009:67 heißt er `JobRunner` | Das Vorbildkapitel lehrt nicht-konforme Muster. Agents übernehmen Beispiele wörtlich | Beispiel auf `pumpTool(tester, 'slow_counter', jobRunner: runner)` und englische Texte umstellen. Einen Typ `AppException` festlegen. Namen klären: `ToolRunner` (je Tool) vs. `JobRunner` (Host), Glossar. Golden-Umfang vereinheitlichen |

### Minor

| ID | Befund | Beleg | Korrektur |
|---|---|---|---|
| m1 | README widersprüchlich | `README.md:27` („S-1…S-9; alle außer S-8“) vs. :48/:72; :107 „Offene Abhängigkeit nur S-8“; Konsistenztabelle :79-108 auf Stand 4.1 (z. B. :97 ADR-0024 `FutureOr/RunContext`); :20 „21 Annahmen“ vs. `offene-fragen.md:8` „22“ | aktualisieren |
| m2 | `anforderungen.md` veraltet bzw. unvollständig | :7 „ADR-0001–0027 eingefroren“; :162-163 und :183 „M3/M4 (Q-11) offen“ vs. :96 „Q-11 entschieden“. Bereiche: Q1 ohne ERR-017–019; JOB-001–011/020 keiner ID zugeordnet; P2 ohne BUILD-022; P4 enthält BUILD-020 (gehört zu P1); T4 „irrationale Zahlen“ ohne Regel (nur ADR-0003:70). P6 ist keine AGENTS-ID | nachziehen; P6 als „Zusatz-ID (Q-10)“ kennzeichnen |
| m3 | Falsche Regelzählung | `spec/README.md:64` „349 Teil-A-Regeln“; gezählt: 328 (+ 67 UIX = 395) | korrigieren |
| m4 | Doppelte Wahrheiten zwischen Teil A und B bzw. innerhalb von A | UI-003 = UIX-APP-003, UI-006 = UIX-KIT-001, UI-011 = UIX-THM-002, UI-012 = UIX-THM-004, UI-014 = UIX-THM-008, UI-015 = UIX-KIT-005, UI-017 = TEST-012, UIX-APP-014 = UIX-APP-018, TOOL-007 = BUILD-024, TOOL-020 = COMP-016; UIX-APP-017 zitiert „ARC-77-88“ statt ERR-77–88 | in B auf A verweisen („siehe UI-011“) statt neu zu formulieren |
| m5 | `offene-fragen.md` veraltet | A-06 (Wasm-Ziel), A-03/Q-06 („Spike Runde 6“, „CI falls später“), Q-02 („keine Jobs“), Q-03 („Flavor/`dart-define` … Kanal“), Q-09 („noch zu verifizieren“), :251-252 (Spikes offen) | Nachtragszeilen ergänzen |
| m6 | Mini-Umfang widersprüchlich | ADR-0024:102 („Prototyp zeigt keinen Job“), Q-08 ohne Job-Demo vs. ADR-0034:106 und `prototype/README.md:14`; ADR-0028:57 „Q-11 bleibt offen“ | Q-08 ergänzen, ADR-Annahmen nachziehen |
| m7 | Fehler im Handbuchkapitel 90 | `90-build-pipeline.md:59-60`: Ein zweites `cd packages/gcw_app` im selben Woodpecker-Schritt läuft relativ zu `packages/gcw_core` ins Leere. :56 `dart format … lib test` an der Wurzel. Kopfzeile „Hinweis: KI-unterstützter Entwurf“ fehlt (AGENTS §11). Spec-Verweise ohne relativen Link (§7.3). Das Image `cirruslabs/flutter:3.50.0` ist **unverifiziert**. Der Tag `isolate` (TEST-025) taucht in keiner CI-Regel auf | korrigieren; CI-Regel für Nachtlauf-Tags |
| m8 | Zählung der Bestands-Jobs uneinheitlich | ADR-0034:53 „23 Job-Funktionen“; `Select-String 'Async\(GCWAsyncExecuterParameters'` über `lib/` = 29 Treffer (Aufrufer möglicherweise mitgezählt, **unverifiziert**); ADR-0024:66 „233 Registry-Einträge“ | Zählbefehl im ADR angeben |
| m9 | Schwach prüfbare Job-Regeln | JOB-005 („Arbeitsschritt“ undefiniert; Ober- und Untergrenze in einem MUSS), JOB-009 („keine CPU-Zeit“ ist im Web nicht messbar), JOB-014 (nur Review) | JOB-005 als SOLL mit Richtwert; JOB-009 als „keine Ereignisse nach `cancel`, Isolate beendet“ |
| m10 | Ort der Ausnahmenliste für TOOL-029 undefiniert | ADR-0033:24 („`09a`/Spec“) | Liste aus `body: CustomBody` generieren (`exceptions.g.dart`); Test zählt ≤ 15 |
| m11 | Mini verspricht einen Web-Chunking-Beleg ohne Web-Test | `prototype/README.md:38` vs. Pipeline ohne Browserlauf | Abnahme um einen manuellen Web-Check des Job-Tools ergänzen |
| m12 | `flexValues` als Standardparameter vs. Layoutverbot | UIX-KIT-004 vs. UI-010 | klären (Token oder entfernen) |

## 4. Vollständigkeitsmatrix #130

| ID | Status (Prüfer) | Status `anforderungen.md` | Beleg / Lücke |
|---|---|---|---|
| T1 | teilweise | teilweise | TOOL-001/028/029, ADR-0026/0033; Szenario 4 fasst `gcw_app` an (M9); Familienmitglied ohne Ordner ist bewusst so (in Ordnung) |
| T2 | teilweise | teilweise | Generator + Drift + CI (ADR-0021/0023); `tool_entries.g.dart` importiert alle Definitionen, als generierte Datei vertretbar, aber nicht als solche begründet (M8); ADR-0003:54 veraltet |
| T3 | adressiert | adressiert | TOOL-012 |
| T4 | teilweise | teilweise | Familien COMP-015/019, Multitool COMP-016/ADR-0018; irrationale Zahlen ohne Regel (m2); Koordinatenformat braucht App-Datei (M9) |
| T5 | adressiert | adressiert | TOOL-006, UI-004 |
| T6 | teilweise | teilweise | TOOL-014/015/019; Verzeichnis-Assets in Flutter nicht rekursiv → generierter Block (Q-09-Quelle); ehrlich bewertet |
| U1 | teilweise | teilweise | UI-001–022, ADR-0033; Renderer für Map/Painter/File/Editor ohne Spike (§7) |
| U2 | adressiert | adressiert | TOOL-004, STATE-001–005 |
| U3 | teilweise | teilweise | STATE-012–016, NAV-008–010; NAV-011 widersprüchlich (B2); dass ein Tab-Wechsel den Job beendet, ist eine UX-Frage (F3) |
| U4 | adressiert | adressiert | STATE-006–011, S-7 |
| U5 | teilweise | teilweise | L10N-001–021, ADR-0019/0032; Normverb L10N-021 (M4) |
| U6 | adressiert | adressiert | UI-011–014, UIX-THM; Dubletten (m4) |
| U7 | adressiert (Papier) | adressiert | ADR-0012–0018, COMP-001–020; kein Spike für Karte, Painter, Formel; Tabelle/Painter über Body-Varianten noch unbelegt |
| Q1 | teilweise | teilweise | ERR-001–019; Fehler im Isolate (M2), Ladefehler (M11), Berichtskanal offen |
| Q2 | teilweise | teilweise | TEST-001–025, UIX-TST; Harnisch und Job-Tests schlüssig, Beispiele fehlerhaft (M13) |
| Q3 | adressiert | adressiert | TEST-003/018, ARC-021–023 |
| Q4 | teilweise | teilweise | DEP-001–017, ADR-0011/0027 |
| P1 | teilweise | teilweise | BUILD-001–005/020/021, S-8; CHANNEL doppelt (M6); iOS manuell |
| P2 | teilweise | teilweise | BUILD-006–025, JOB-016–019, S-1b; Vertrag (B1), Job-Lücken (M3), 501-Reste (M7); Workspace mit reinem Dart-SDK **unverifiziert** (§7) |
| P3 | teilweise | teilweise | NAV-003–007/017–019; Hosting-Abhängigkeit |
| P4 | teilweise | teilweise | BUILD-016–018, NAV-015/016, S-3; Ladefehler fehlt (M11), Web-Jobs unbelegt (M1), NAV-014 (M5) |
| P5 | teilweise | teilweise | ADR-0001, Q-15, ARC-027, CHK-034; kein Migrationsplan (Runde 7 optional), Zuordnung 09a → Body fehlt |
| Z1 | adressiert | adressiert | ADR-0001 |
| Z2 | adressiert | adressiert | `stand-der-technik.md`; :44 Wasm veraltet (M5) |
| P6 (Zusatz) | teilweise | teilweise | CI-001–024, ADR-0023; keine AGENTS-ID (m2) |

Ergebnis: Die Status in `anforderungen.md` sind **nicht zu optimistisch**. U7 ist knapp „adressiert“ und sollte bis zu den Prototyp-Belegen den Zusatz „unverifiziert“ tragen.

## 5. Vollständigkeitsmatrix #131 (`refactoring/ui/doc/`)

| UI-Kapitel | Arc-Ort | Lücke / Delta |
|---|---|---|
| hb 00-start | `handbuch/src/00-einstieg.md` (geplant) | – |
| hb 10/11 Konzepte, Rahmen | `zielbild.md`, `spec/ui/22`, ADR-0005/0006 | kein Handbuchkapitel „Rahmen“ geplant |
| hb 12 Tool-Modell / spec-03 Framework | ADR-0003/0020/0026/0028/0033, `spec/02`, `spec/05` | FW-11 (`ValueNotifier`) vs. ARC-026 ohne Delta; `ToolLoader`, `ToolLink`, `ToolHost.extra` (FW §10/§11) ohne Arc-Regel (M11) |
| hb 20 Design / spec-02 | `spec/ui/20`, `spec/07` | kein Handbuchkapitel |
| hb 30 Flutter-Grundlagen | – | Einsteigerkapitel fehlt (Verweis auf das UI-Handbuch genügt, muss aber geplant werden) |
| hb 40–49 Objektkatalog / spec-04, 04a | `spec/ui/21` (UIX-KIT-013 verweist) | Zuordnung der generischen Body-Renderer (`GcwMap`, `GcwPainter`, `GcwTable`, Datei, Editor) zu Katalogeinträgen fehlt (z. B. `gcwtouchcanvas`, `gcwpixelgrid`, `gcwcodeeditor`); 47 Medien und 48 Fachwidgets nur indirekt (UIX-TST-007, ADR-0012) |
| hb 44 Dialoge | UIX-SCR-009, ERR-006 | Job-Dialog vs. inline (B3) |
| hb 46 Listen | UIX-APP-010 | – |
| hb 49 Ablöse / 04a | – | Migrationsabbildung alt → neu erst in Runde 7 |
| hb 50 Bildschirme | `spec/ui/23` | – |
| hb 60 Tools bauen | Handbuch 20 (geplant), `spec/12` | – |
| hb 61 / spec-09a Ausnahmen | ADR-0033, TOOL-029, DELTA-022 | 81 Ausnahmen (31 Painter, 21 Datei, 1 Karte, 5 Spiele, 3 Jobs/Interpreter, 4 Unterseiten, 9 App-Seiten, 7 Sonstige) ohne Zuordnung zu Body-Typ/CustomBody; ≤ 15 **unbelegt** |
| hb 70 / spec-10, 10a Tests | `spec/08`, `spec/ui/24` | Rezepte 10a (Karte, Formel, Multidecoder, Script, Wherigo) ohne Arc-Bezug |
| hb 80 / spec-ai-* | – | **fehlt**: Arbeitsregeln, kanonische Namen und Kapitelvorlage für den Neubau (M11) |
| hb 90 Referenz | – | kein Glossar/keine Referenz geplant |
| spec-01 Architektur | `spec/01` + DELTA-006/007/010 | in Ordnung (Arc ersetzt das Kapitel) |
| spec-05 App-Rahmen | `spec/ui/22` | – |
| spec-06 Zustand | `spec/03`, DELTA-001/008 | Abschnitte §10 (Zwischenablage, tool-eigene Daten) und §15 (Lebenszyklus/Löschen) nur über die Sammelklausel |
| spec-07 Fehler | `spec/06`, DELTA-002/012/019 | §11 Jobs (B3), §12 `ToolErrorState`, §15 Ladefehler (M11) |
| spec-08 Web/Plattform | `spec/04`, `spec/09` | §8 Kontextmenü-Sperre/Zwischenablage im Web ohne Arc-Bezug; WEB-Wasm-Aussagen (M5) |
| spec-09 Tools | `spec/02`, ADR-0025/0029 | TL-68 Übergabe an ein anderes Tool (M11) |
| spec-09b Familien/Gruppen | ADR-0017, TOOL-012/013 | – |

## 6. Handbuch-Abdeckung

**Erklärt das geplante Handbuch alle Konzepte ausführlich? – Nein.**

| Soll-Kapitel (Vorschlag) | Ist | Bedarf |
|---|---|---|
| 00 Einstieg | geplant | – |
| 10 Architektur, Pakete, Abhängigkeitsregel | geplant | Flowchart (Quelle: `zielbild.md` §2) |
| 12 Tool-Modell (Definition/Model/Run/Body-Varianten/Subroutes/Familien/Symboltabellen/Ausnahmen) | **fehlt** | Klassendiagramm `ToolDefinition`–`ToolEntry`–`ToolBody`; Tabelle der Body-Typen |
| 15 Generator und Registry (generierte Dateien, Drift, deferred) | **fehlt** | Flowchart; Tabelle aus M8 |
| 20 Neues Tool (Schritt für Schritt) | geplant | Checkliste CHK |
| 21 Neue Zahlenfolge / Familie, 22 Neue Symboltabelle, 23 Koordinatenformat und Multitool | **fehlt** (AGENTS §7.3 verlangt „Neue Zahlenfolge“) | je ein Rezept |
| 30 Zustand/Tabs/Persistenz | geplant | Zustandsdiagramm Tab-Lebenszyklus, Sequenz „Eingabe speichern“ |
| 35 Navigation, Deeplinks, Web, Lazy Loading, Ladefehler | **fehlt** | Sequenz „Deeplink auflösen“ |
| 40 Fehler | geplant | Sequenz „Fehler propagieren“ |
| 45 Jobs | **vorhanden** | Korrekturen M13/B1/B3 |
| 50 i18n/Suche/Crowdin | geplant | Flowchart ARB-Merge |
| 55 UI-Rahmen, ui_kit, Theme (Brücke zum UI-Handbuch) | **fehlt** | Verweisstruktur auf `refactoring/ui/doc/handbuch/` |
| 60 Tests | geplant | Tabelle der Testebenen |
| 65 Server/REST | **fehlt** | Sequenz „REST-Aufruf“, Fehlerabbildung |
| 70 Varianten | **fehlt** | – |
| 75 Abhängigkeiten/Wrapper | **fehlt** | Szenario 14 als Rezept |
| 80 Spezialkomponenten (Coord, Map, Tabelle, Painter, Formel) | **fehlt** | je ein kleines Diagramm |
| 85 Migration (P5) | **fehlt** (kann auf Runde 7 verweisen) | – |
| 88 Mit AI arbeiten | **fehlt** | Pendant zu UI-hb 80 |
| 90 Build-Pipeline | **vorhanden** | Korrekturen m7 |
| 95 Glossar, Referenz, häufige Fehler | **fehlt** (AGENTS §7.3) | – |

**Kapitel 45 als Vorbild:** Die Form taugt: Warum → Konzept → Ereignisse → Kontext → Abbruch mit Sequenzdiagramm → Plattformtabelle → Server mit Zustandsdiagramm → UI → Beispiel → Testebenen mit Laufzeit → häufige Fehler → Weiterlesen, mit relativen Links. Der Inhalt taugt noch nicht: B1, B3, M13, und es fehlen Zeitlimit, „latest wins“, Isolate-Fehler sowie das Server-Limitverhalten. Kapitel 90 ist dünner (keine Links, kein Hinweis, YAML-Fehler).

**Verlinkung:** In Kapitel 45 stimmen die Pfade (`../../spec/…` von `handbuch/src/`). Für die HTML-Ausgabe muss die Tiefe geprüft werden, sobald feststeht, ob das HTML in `handbuch/` oder `handbuch/src/` liegt (**offen**).

## 7. Machbarkeitsprüfung

| Entscheidung | Risiko | Beleg | Gegenmaßnahme |
|---|---|---|---|
| Generator ohne Analyzer (Bootstrap) | gering | S-4b: 1.056 Definitionen in 1,6 s, allerdings mit synthetischen Metadaten-Konstanten statt echter `ToolField`/`describe()` | im Prototyp echte Definitionen; Bootstrap-Importe auf `definition.dart` beschränkt (TOOL-023) |
| `deferred` nur in JS | mittel | S-3 mit 10 Modulen à 292 B; 1.056 Module mit echtem Code, paketübergreifendes `deferred` aus `gcw_core` und `loadLibrary`-Retry sind **unverifiziert** | Granularitätsschalter (BUILD-017) früh im Prototyp messen; Ladefehlerpfad nach UI ERR-117–121 übernehmen |
| Isolate-Adapter | mittel | S-10 (VM, Dart-Objekte); Sendbarkeit des Modells und Assets im Isolate **unverifiziert** | M2 |
| Web ohne Isolate | **hoch** | **unverifiziert** (S-10 Grenze) | M1: Zeitscheiben im Adapter, Browser-Spike |
| `KeyValueStore`/localStorage | gering | S-7: 335 KiB von ~4,7 MB; drei Kanäle teilen eine Origin nur bei gleichem Host | Präfix (BUILD-020) genügt |
| `go_router` | gering | flutter.dev-Paket (ADR-0005); `_tab` als Query-Parameter, Tab-Semantik **unverifiziert** | Mini-Szenario 7 |
| ARB-Katalog ohne `gen-l10n` | gering | S-5 | Crowdin-Konfiguration auf das gemergte `app_en.arb` |
| 61 ui_kit-Bausteine + 5 generische Body-Renderer | mittel | ohne Spike; Umfang aus UI-Spec | Renderer für Painter und Map zuerst im Prototyp; CustomBody-Zählung über 09a (m10) |
| 1.056 Tools / Smoke | gering | S-9: 122 ms/Tool ≈ 2,2 min je Konfiguration, volle Matrix ≈ 9 min | wie TEST-009 |
| 372 Symboltabellen | gering | S-2; Block mit ~380 Zeilen generiert | – |
| Server ohne Flutter | mittel | S-1b kompilierte ein abhängigkeitsfreies Einzelpaket. S-1 lief mit dem Dart aus dem Flutter-SDK. Ob ein Workspace, der ein Flutter-Paket (`gcw_app`) enthält, mit dem **reinen** Dart-Image (ADR-0023, `90-build-pipeline.md:63`) aufgelöst werden kann, ist **unverifiziert** (wahrscheinlich nein) | Server-Stage: Auflösung im Flutter-Image, `dart compile exe` dort; oder `gcw_server` mit Pfadabhängigkeit außerhalb des Workspace. Im Mini festlegen |
| Job-Registry im RAM | gering | S-10; A-22 | M3 |
| Build-Pipeline (Woodpecker) | mittel | A-21 unbestätigt; iOS manuell | Mini |

## 8. Async/Job-Prüfung (ADR-0034, JOB, TEST-021–025, UIX-TST-013/014, Handbuch 45)

| Aspekt | Abgedeckt | Lücke |
|---|---|---|
| Fortschritt | JOB-004/005, `done/total`, unbestimmt | JOB-005 vs. Handbuch (100/1.000); „Arbeitsschritt“ undefiniert (m9) |
| Abbruch | JOB-008/009, struktureller `cancel` | NAV-011/ERR-017/019 widersprechen (B2) |
| Teilergebnisse | `JobPartial` (JOB-003) | Semantik offen: ersetzen oder anhängen? UI-Darstellung? Server-`GET`? |
| Fehler | ERR-018, JOB-006 | Typ (`ToolError` vs. `AppException`, M13); Isolate-Absturz (M2) |
| Zeitlimit | TEST-019 prüft „Zeitlimit“ | **keine Regel**: `RunContext` ohne Timeout, kein Runner-Timeout, UI-Spec 30 s (B3/M3) |
| Neuer Lauf bei Eingabeänderung, latest wins | – | fehlt (UI ERR-82/87) |
| Web-Chunking | JOB-010 | unbelegt, Performance (M1) |
| Isolate-Lebenszyklus | JOB-011, `Isolate.kill`, Host setzt `cancelled` | Sendbarkeit, Assets, `onExit` (M2); App im Hintergrund (Android) nicht betrachtet |
| Server-Zustandsmaschine | JOB-017/018, Diagramm in 45 §7 | kein `queued`, Limit, Laufzeit, Ablauf, Fehlerformat (M3) |
| TTL/Limits | JOB-019 | Konfiguration fehlt in BUILD-013 (M3) |
| UI-Zustände | JOB-013, UIX-APP-017 | Abweichung von der UI-Spec (B3) |
| FakeJobRunner | TEST-022, UIX-TST-013, ADR-0009 Nachtrag | Einbindung in `pumpTool` nicht spezifiziert (TEST-005); Handbuchbeispiel nicht konform (M13) |
| Keine echten Isolates im Widget-Test | TEST-022 | – |
| Geskripteter Server-Stream | TEST-024 | – |
| Ein `isolate`-Integrationstest | TEST-025 | Nachtlauf-Tag in keiner CI-Regel (m7) |
| Ungetestete Zusagen | – | JOB-009 „keine CPU-Zeit“ (Web), JOB-014 (nur Review), Web-Chunking im Prototyp ohne Test (m11) |

## 9. Spec-Prüfung

| Prüfpunkt | Ergebnis |
|---|---|
| ID-Bereiche | Alle 19 Präfixe lückenlos und ohne Duplikate (Regex-Zählung). Gesamt 395; README nennt 349 + 67 (m3). TOOL-022 korrekt als ENTFALLEN geführt |
| Normative Sprache | 4 Inversionen `MUSS NICHT` = Verbot (M4). Gemischt „darf nicht“/„unzulässig“/„DARF NICHT“ (laut README gleichbedeutend, zulässig) |
| Prüfweg | Jede Regel hat einen Prüfweg. Viele Prüfwege sind nur Dateinamen künftiger Tests (`*_test.dart`). Für die Spec in Ordnung, aber reine „Review“-Prüfwege (z. B. JOB-014, BUILD-004, UI-012, DELTA-015–017) sollten als SOLL geführt werden (README :98 verlangt das selbst) |
| Widersprüche | B1, B2, M5, M6, M7, M8 |
| Dubletten | m4 |
| Kodierung/Tabellen | M12 |
| UI-Detailkatalog | Prinzip korrekt (Teil B dupliziert die ~1.600 UI-Regeln nicht). Die Sammelklausel in DELTA ist aber zu weit (M11), und mehrere UIX-Regeln formulieren Teil-A-Regeln neu (m4) |

## 10. Review-Historie

| Früherer Befund | Status | Bewertung |
|---|---|---|
| R1-B1 gen-l10n im Kern | geschlossen | ADR-0019/0032, S-5 |
| R1-B2 kein Ausgabevertrag | geschlossen, Signatur aber wieder offen | `ToolOutput` steht; `run`-Signatur siehe B1 |
| R1-M1 T2 umgedeutet | weitgehend | ADR-0023 CI; ADR-0003:54 noch „falls später“ |
| R1-M2 Generator-Mechanik | geschlossen | S-4/S-4b |
| R1-M4 Deskriptor teuer | geschlossen (Papier) | ADR-0033; ≤ 15 unbelegt |
| R1-M5 Reaktivität | geschlossen | ARC-026; Delta zu FW-11 fehlt |
| R1-M6 CustomBody nachladbar | geschlossen | NAV-016 |
| R1-M7 Asset-Vertrag | **wieder offen** | durch B1 (synchrones `run` ohne ctx) |
| R1-M8 zwei Spezifikationen | teilweise | Teil B; Sammelklausel (M11) |
| R1-M9 P1 nur dart-define | **umetikettiert** | ADR-0022 korrekt, BUILD-003 und Beispielbefehl alt (M6) |
| R1-M10 / R2-M1 501-Anteil | geschlossen, Reste | ADR-0030; Reste M7 |
| R1-M12 / R2-M5 Freeze vor Spikes | geschlossen | Spikes bestanden; Zielbild §10/§11 nicht nachgezogen (M9) |
| R2-B1 sync `run`, kein Job-Modell | **teilweise regressiert** | Job-Modell steht (ADR-0034). Der Kurzvertrag ist erneut synchron ohne ctx (B1), alte Regeln bleiben aktiv (B2), das UI-Job-Modell ist nur teilweise übernommen (B3) |
| R2-M2 Tool = Ordner | geschlossen | TOOL-001; Szenario 3 widerspricht (M9) |
| R2-M3 Cross-Tool-Importe | geschlossen (Regel) | ARC-027, CHK-034 |
| R2-M4 Unterseiten | geschlossen | NAV-002/019, TOOL-027 |
| R2-M5 Generator mit echten Daten | geschlossen | S-4b (synthetisch, aber echte Größe) |
| R2-M6 Katalog lädt alle Sprachen | geschlossen | L10N-018/019 |
| R2-M7 keine CI | geschlossen (Papier) | ADR-0023, Mini-Pflicht |
| R2-M8 Abhängigkeiten nicht reproduzierbar | geschlossen | ADR-0027 |
| R2-M9 `config.file` Pflicht | geschlossen | TOOL-019 optional |
| „Vereinheitlichung `MUSS NICHT`/`DARF NICHT` erledigt“ (`offene-fragen.md:251`) | **nicht erledigt** | M4 |

## 11. Empfehlung: Reihenfolge vor dem Handbuchbau

1. **B1:** Eine `run`/`runJob`-Signatur festlegen. Nachtrag in ADR-0034, dann JOB-001, TOOL-024, Beispiel in spec/02, ADR-0020/0024/0028, Handbuch 45 und S-10-Text.
2. **B2:** ERR-017/019 und NAV-011 auf ENTFALLEN setzen oder neu fassen; `offene-fragen.md:199` berichtigen.
3. **B3:** Maintainer-Frage F1 stellen; bis dahin das UI-Spec-Verhalten (inline, linear, latest wins, Neustart, Zeitlimit) in JOB-Regeln und DELTA eintragen.
4. **M1/M2/M3:** Job-Lücken mit 6–8 neuen JOB-Regeln schließen (Zeitscheiben im Web, Snapshot-Eingabe, Assets im Isolate, Isolate-Fehler, Server-Limit/Laufzeit/Ablauf/Fehlerformat, Env-Variablen, `JobPartial`-Semantik).
5. **M4/M12:** Redaktioneller Sweep: Normverben, UTF-8, Tabellen und Zählung. Dazu einen kleinen Spec-Lint (Regex) als künftige CI-Regel.
6. **M5/M6/M7/M8:** Reste von Wasm, CHANNEL und 501 beseitigen; Tabelle der generierten Dateien in spec/02.
7. **M9 + m1/m2/m5/m6:** Zielbild (§2–§11, Szenarien 1/3/4/8), README, `anforderungen.md` und `offene-fragen.md` auf Stand 5.1 bringen.
8. **M11:** Teil B vervollständigen (Delta-Zeilen für UI-spec 03/06/07/08/09/09a/10a, Ladefehler, Übergaben, FW-11) und Arbeitsregeln für AI-Agents anlegen.
9. **M10:** Kapitelplan nach §6 festschreiben und Mini-ADR für Diagramme verfassen.
10. **M13/m7:** Kapitel 45 und 90 korrigieren; danach Kapitel 45 als Vorlage für die übrigen Kapitel verwenden.

## 12. Offene Punkte für die nächste Schleife

| Nr. | Frage | Warum ich sie nicht abschließend beantworten kann | Standard, falls keine Antwort |
|---|---|---|---|
| F1 | Job-UI: inline mit linearem Balken und Abbruch → idle (UI-Spec ERR-87/88/83) oder Ring mit sichtbarem Zustand `cancelled` (ADR-0034)? | Sichtbares Verhalten, Rang 1 (Q-01); Maintainer-Entscheidung | UI-Spec |
| F2 | Zeitlimit für Jobs: App 30 s (UI-Spec ERR-82) je Tool überschreibbar? Server-Laufzeitgrenze? | Produktverhalten | App 30 s, Server `GCW_JOB_TIMEOUT_MS` = 10 min |
| F3 | Soll ein Tab-Wechsel den Job beenden (UI ST-117, JOB-015) oder im Hintergrund weiterlaufen lassen? | UX-Abwägung; beide Quellen sagen „beenden“, die Bedienbarkeit bei Minuten-Jobs ist aber fraglich | beenden (wie spezifiziert) |
| F4 | Server: drittes gleichzeitiges Job-`POST` → `429` (ohne Warteschlange) oder Warteschlange? | Betriebsentscheidung | 429 + `Retry-After` |
| F5 | Kurze Tools mit Asset-Bedarf: dürfen sie `FutureOr` sein (Empfehlung), oder müssen sie `runJob` nutzen? | hängt an B1, vom Autor zu entscheiden | `FutureOr` + ctx |
| F6 | Lässt sich der Workspace (mit `gcw_app`) mit einem reinen Dart-SDK auflösen? | **unverifiziert**; nur im Prototyp/CI prüfbar | Server-Stage im Flutter-Image |
| F7 | `deferred` mit ~1.000 echten Modulen aus `gcw_core`: Build-Zeit, Teildateien, `loadLibrary`-Retry nach Netzfehler | **unverifiziert** (S-3 nur 10 Mini-Module; UI ERR-119 nennt Retry „ungeprüft“) | im Prototyp mit Kategorie-Granularität messen |
| F8 | Web-Jobs: Reichen Zeitscheiben auf dem Haupt-Thread, oder werden Web Worker gebraucht? | **unverifiziert** (kein Browser-Lauf) | Zeitscheiben, Spike S-10b |
| F9 | `rootBundle` im Hintergrund-Isolate unter Flutter 3.50 | **unverifiziert**; Online-Doku nicht geprüft | Host lädt Bytes vor |
| F10 | Passen die 31 Painter- und 21 Datei-Ausnahmen aus 09a in `PainterBody`/`FileBody`, auch interaktive Eingaben (Touch-Canvas, Pixelraster)? | nur durch Zuordnung je Tool klärbar | Zuordnungstabelle vor Migration; Grenze 15 prüfen |
| F11 | Diagramme im HTML-Handbuch: Mermaid zur Build-Zeit als SVG oder gebündeltes Mermaid-JS? | AGENTS §7.4 verlangt einen Mini-ADR; Wartungs- und Werkzeugfrage | SVG beim HTML-Bau, Quelle Mermaid |
| F12 | Wird das UI-Handbuch in das Arc-Handbuch eingebettet (README:74) oder nur verlinkt (DELTA-023)? | Redaktionsentscheidung | verlinken |
| F13 | Soll P6 offiziell als Anforderungs-ID gelten? | AGENTS §4 kennt nur P1–P5 | als Zusatz-ID führen |
| F14 | Woodpecker-Image `cirruslabs/flutter:3.50.0` verfügbar? Maintainer nennt 3.50.1, lokal ist 3.50.0 installiert | nicht online geprüft | im Prototyp festlegen |
