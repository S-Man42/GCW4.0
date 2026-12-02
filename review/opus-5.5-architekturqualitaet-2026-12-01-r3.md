# Architekturqualität r3 (Claude Opus 5.5)

Hinweis: KI-unterstützter Review, nicht reviewt
Status: Entwurf · Datum: 2026-12-01 · Betrifft: alle

**Grundlage:** `review/opus-5.5-architekturqualitaet-2026-12-01-r2.md` sowie der aktuelle Stand von `spec/`, `adr/ADR-0033`, `anforderungen.md`, `zielbild.md`, `handbuch/README.md` und `prototype/packages/**`.

**Methode:** gezielte Lesungen, `Select-String`, ID-Zählung (`^\| <PRÄFIX>-<NNN> \|`); nur lesend.

**Zählstand:** Teil A 386 Regeln + UIX 74. Keine Dubletten, keine Lücken (ARC 29, TOOL 35, STATE 31, CHK 40, DELTA 31, EXT 36, UIX-THM 12 …).

## 1. Prüfpunkte V-9, V-10, `FamilyBody`

| Punkt | Status | Beleg | Rest |
|---|---|---|---|
| V-9 Bereiche | **teilweise** | `zielbild.md:309` EXT-001–036 ✓; `spec/README.md:31/32/46/52` ✓ | Die **neuen** Regeln sind nicht nachgezogen: `spec/README.md:30` ARC-001–028 (Ist 029), `:41` CHK-001–039 (Ist 040), `:42` DELTA-001–030 (Ist 031). `handbuch/README.md:15` ARC-001–028, `:18` CHK-001–039, `:33` COMP-001–020 (Ist 021) |
| V-10 STATE-021 | **geschlossen** (Kleinigkeit) | STATE-021 nennt Nutzungszähler, geteilte Daten, Zwischenablage und `SecretStore` | Der Rückverweis `ui:ST-233–236` verweist weiter auf den Lebenszyklus-Abschnitt statt auf die Löschregel |
| `FamilyBody` | **teilweise** | TOOL-028 (8 Varianten, 7 Daten), ADR-0033:16 ✓ | **Neue Inkonsistenz:** TOOL-005 und UI-008 nennen weiter nur sechs Varianten ohne `FamilyBody`. UI-022 verlangt Renderer für Map/Painter/Table/File/Editor, aber nicht für `FamilyBody` |

**Neue Widersprüche dieser Runde:**

| ID | Befund | Beleg | Schwere |
|---|---|---|---|
| N-1 | **Textskala widerspricht der UI-Spec ohne Delta.** UIX-THM-012 und U8 verlangen eine stufenlose Textskala 0,8–2,0. ui:02 THM-33 sieht **drei Stufen** vor (`small` 0,875 / `medium` 1,0 / `large` 1,25) und schließt einen Schieberegler ausdrücklich aus. Laut THM-34 wirkt die Stufe **multiplikativ** zur Systemskala, mit `clamp(0.8, 3.0)`. Ob die Nutzerskala mit der Systemskala multipliziert wird und welche Grenze dann gilt, sagt UIX-THM-012 nicht; UIX-THM-007/UI-016 testen 3,0 | UIX-THM-012; `anforderungen.md:36` (U8); `ui/doc/spec/02-theme-schrift-sprache.md:232–233` | Major (sichtbares Verhalten, Q-01 → DELTA nötig) |
| N-2 | **U8 ist keine #130-ID.** `anforderungen.md` führt U8 als Anforderung (Quelle: Maintainer 2026-12-01). Der Abdeckungsstand `\| U \| 7 \| …` ist nicht angepasst. Die Tabellenzeile ist an die Trennzeile angeklebt (`:36` beginnt mit `\|---\|…\|\| U8 \|`) und rendert so nicht | `anforderungen.md:36`, §7 | Minor (Kennzeichnung als Zusatz-ID wie P6, Zählung, Zeilenumbruch) |
| N-3 | **`tool_exports.g.dart` macht alle Tool-Interna zur öffentlichen Kern-API.** Die Datei re-exportiert jedes `model.dart`/`run.dart`. Sie steht **nicht** in TOOL-031 („keine andere Datei darf alle Tools importieren“). Kein Verbraucher nutzt die Exporte (0 Treffer für `…Model`/`…Runner` in `gcw_app` und `gcw_server`). Sie verhindert `deferred`-Trennung (NAV-015, TOOL-023) | `gcw_core/lib/tool_exports.g.dart`, `gcw_core.dart:16–17`; `tool/gen.dart:45–51` | Major (Kopplung, P4) |
| N-4 | Die Rail weicht von ui:05 APP-11 ab: Die Seitenleiste soll 248 dp breit sein; der Prototyp nutzt eine schmale `NavigationRail` ohne Breitenvorgabe (`tab_host.dart:154`, keine 248 im Code). Die Spalte „Offene Tools“ mit 352 dp stimmt (`tab_host.dart:329`, APP-53) | `tab_host.dart:152–180` | Minor (Demo) |

## 2. Umsetzung der Top-5

| Top-5 | Status | Beleg | Rest |
|---|---|---|---|
| 1. `FamilyBody` dokumentieren | **teilweise** | TOOL-028, ADR-0033:16 | TOOL-005, UI-008 und UI-022 nachziehen |
| 2. Keine handgepflegten Sammel-Exporte | **formal ja, inhaltlich nein** | `gcw_core.dart` exportiert nur noch Kern + zwei generierte Dateien; `gen.dart` erzeugt `tool_exports.g.dart` | Ein generierter Sammel-Export ist weiterhin ein Sammel-Export (N-3). Richtig: **gar keine** Tool-Exporte, Zugriff nur über `tool_entries.g.dart`/Runner-Register (TOOL-025). Dazu fehlt die Regel in EXT-030/TOOL-031 |
| 3. ToolPage zerlegen | **teilweise** | `result_view.dart` (83 Zeilen) und `member_list.dart` (43) ausgelagert; `tool_page.dart` hat **554** Zeilen (nicht ~507) | Weiter in der Seite: Koordinatenfeld mit Untertypen und Teilfeldern (`:458–550`), Mehrfachauswahl (`:430`), Job-Abo (`:150–205`), Speichern beim Verlassen (`:248–262`). Es fehlt eine Spec-Regel „Renderer je `FieldKind` im `ui_kit`“ |
| 4. Composition Root, Uhr, IDs | **teilweise** | `services.dart`: `AppServices` mit `Clock`, `IdGenerator`, Stores; ToolPage nutzt `services.now()`/`newId()` (`:259–261`) | (a) Widgets greifen weiter direkt auf `SharedPreferences` zu: `main.dart:95/103` (`text.scale`), `tab_host.dart:61/136` (`coord.default`). Die Schlüssel folgen nicht STATE-008 (`v1/settings/…`). (b) `AppServices` hält **konkrete** `HistoryStore`/`UsageStore` ohne Schnittstelle; ein Test kann nur über `SharedPreferences.setMockInitialValues` ersetzen. (c) `history.dart:41` fällt bei Parsefehler still auf `DateTime.now()` zurück (ERR-004). (d) `Clock`/`IdGenerator` liegen in der App, nicht als Kern-Schnittstelle (A3) |
| 5. Checkliste/Lint zentrale Typen | **ja** | ARC-029 (kein `default`/`_` über `sealed`), CHK-040; Prototyp: kein `default`/`_` über `sealed`-Typen (einziges `_ =>` in `home_page.dart:56` über einen String) | Prüfweg von ARC-029 „Review, `architecture_test`“: Ein Text-Test erkennt nicht, ob der `switch` über einen `sealed`-Typ läuft. Realistisch sind Review + `dart analyze` (der Compiler meldet Unvollständigkeit nur ohne `default`) |

**Weiter offen aus r2:** Die Mitgliederliste der Zahlenfolgen ist doppelt gepflegt (`number_sequences/definition.dart:12–14` + `src/sequence_family.dart`). Beim Multitool ist die Doppelung behoben (`multi_tool/definition.dart:29` leitet die IDs ab).

## 3. Neue Noten

| Kriterium | r2 | r3 | Begründung |
|---|---|---|---|
| Clean Architecture | 4 | **4** | Composition Root eingeführt (+). Direkter `SharedPreferences`-Zugriff in Widgets bleibt; `tool_exports.g.dart` weitet die Kern-API (−) |
| SRP | 3 | **3** | Zwei Bausteine ausgelagert (+). Die Seite hat noch 554 Zeilen und 6 Verantwortungen |
| OCP | 4 | **4** | Handgepflegte Exporte entfallen (+), aber durch einen generierten Sammel-Export ersetzt (±) |
| LSP | 4 | **4** | unverändert; ARC-029 sichert die Vollständigkeit |
| ISP | 4 | **4** | `ToolDefinition` unverändert breit (A2 offen) |
| DIP | 3 | **3,5** | `Clock`/`IdGenerator`/`AppServices` (+); konkrete Store-Typen, direkte Prefs in Widgets (−) |
| Kopplung/Kohäsion | 3 | **3** | Doppelung beim Multitool behoben (+); Sammel-Export aller Tool-Interna (N-3), doppelte Folgenliste (−) |
| Testbarkeit | 4 | **4** | Uhr und IDs injizierbar (+), 12 App-Tests inkl. Rail und Live-Settings (+); Stores ohne Interface (−) |
| Stabilität | 3 | **3** | ARC-029/CHK-040 (+); N-1 (Textskala gegen UI-Spec) und neue Inkonsistenzen in TOOL-005/UI-008/022 (−) |
| Änderungsimpact | – | **wie r2** | einzige Änderung: „neues Tool“ ohne Handexport (+), dafür implizit in `tool_exports.g.dart` (Bundle/Deferred-Risiko) |

**Gesamt-Reifegrad:** (4 + 3 + 4 + 4 + 4 + 3,5 + 3 + 4 + 3) / 9 ≈ **3,6** (r2: 3,6).

**Urteil:** Weiterhin tragfähig für 800+ Tools mit Auflagen. Es gibt sichtbare Verbesserungen bei DIP, Testbarkeit und den Regeln für zentrale Typen. Die Zerlegung der Tool-Seite und der Export-Fix sind nur halb umgesetzt. Neu ist ein sichtbares Verhalten (Textskala), das der UI-Spec ohne Delta widerspricht.

## 4. Verbleibende Top-Verbesserungen (max. 5)

1. **`tool_exports.g.dart` streichen** und Tool-Interna nicht exportieren. TOOL-031 ergänzen: „Kein Re-Export von `model.dart`/`run.dart`; Zugriff nur über die Register“. Der Architekturtest in EXT-030 prüft `export 'tools/` in `gcw_core.dart`.
2. **Textskala entscheiden** (N-1): entweder die UI-Spec übernehmen (drei Stufen, Faktor × Systemskala, Clamp 0,8–3,0), oder DELTA-032 mit Begründung und Formel (`clamp(system × user, 0.8, 3.0)`) eintragen. Danach UIX-THM-012 und U8 angleichen und U8 als Zusatz-ID kennzeichnen (Zählung §7, Zeilenumbruch).
3. **Body-Liste konsistent machen:** TOOL-005, UI-008 und UI-022 um `FamilyBody` ergänzen (UI-022: generischer Familien-Renderer), V-9-Reste (ARC/CHK/DELTA/COMP-Bereiche) und den STATE-021-Rückverweis korrigieren.
4. **Stores hinter Schnittstellen:** `HistoryRepository`, `UsageRepository` und `SettingsRepository` als Kern-Interfaces; der Prototyp implementiert sie über einen `KeyValueStore`-Adapter. Den direkten `SharedPreferences`-Zugriff in `main.dart`/`tab_host.dart` entfernen; Schlüssel nach STATE-008 (`v1/settings/text_scale`, `v1/settings/coordinate_defaults/format`).
5. **ToolPage auf Komposition reduzieren:** `CoordinateField` (Untertypen + Teilfelder), `MultiSelectField` und einen `JobController` (Abo, Abbruch, latest wins) auslagern. Neue Regel UI-023: „Renderer je `FieldKind`/Body liegen im `ui_kit`; die Tool-Seite enthält keine feldartspezifische Logik“. Die doppelte Folgen-Mitgliederliste aus der Definition ableiten.

## 5. Offene Punkte

| Nr. | Frage | Stand |
|---|---|---|
| A1 | `FamilyBody` | Doku in TOOL-028/ADR-0033 erledigt; TOOL-005, UI-008 und UI-022 offen |
| A2 | `ToolDefinition`-Metadaten gruppieren (ISP) | offen |
| A3 | `Clock`/`IdGenerator` als Kern-Schnittstelle | teilweise (App-lokal) |
| A4 | Server-Jobs im eigenen Isolate | offen |
| A5 | Prüfung von `flutter_secure_storage` nach 5.6 | offen (unverifiziert) |
| A6 | **neu:** Textskala Stufen vs. stufenlos, Verhältnis zur Systemskala (N-1) | offen, Maintainer-Entscheidung (sichtbares Verhalten) |
| A7 | **neu:** öffentliche Kern-API ohne Tool-Interna (N-3) | offen |
| F6–F10, E4 | wie zuvor | offen |
