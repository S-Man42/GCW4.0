# Spezifikation – Landkarte

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Entwurf (Runde 4.1) · Datum: 2026-12-01 · Betrifft: alle

Normative Spezifikation für Menschen und AI-Agenten. Sie beschreibt **was gilt**, nicht warum; das
Warum steht in `refactoring/arc/adr/` und im Handbuch (Runde 5). Bei Widerspruch gilt diese
Spezifikation für den Unterbau, `refactoring/ui/` für alles Sichtbare (Q-01).

## Konventionen

- **MUSS / DARF NICHT / SOLL / SOLL NICHT / KANN** wie RFC 2119. Verbote stehen als `DARF NICHT`;
  `darf nicht`, `unzulässig` und `dürfen nur` gelten als gleichbedeutend und werden bei Änderungen
  ersetzt. Nur diese Verben für Pflichten.
- Jede Regel hat eine **stabile ID** (`ARC-001` …), den Bezug (R-ID/ADR) und einen **Prüfweg**.
- `D<n>`/`A<n>` verweisen auf `refactoring/ui/doc/spec/ai/ENTSCHEIDUNGEN.md`; `A-<n>` (mit Bindestrich)
  auf `refactoring/arc/offene-fragen.md`.
- IDs werden nie umnummeriert oder gelöscht; entfallene Regeln heißen `ENTFALLEN (siehe …)`.
- **Zielpfade** (`packages/…`, `tool/…`, `web/…`) gelten für das künftige Repository; **Dokumentpfade**
  (`refactoring/arc/…`) gelten heute.
- Code und Bezeichner Englisch; Dokumente Deutsch. Kommentare im Zielrepository Englisch; im Prototyp Deutsch, weil er Lernmaterial für das deutschsprachige Team ist (Entscheidung R4, [`prototype/README.md`](../prototype/README.md)).
- Keine Erklärprosa. Beispiele sind höchstens ~10 Zeilen und nur zur Abgrenzung konform/nicht konform.
- **Prüfweg lesen:** Ein Dateiname mit `_test.dart` ist ein Test, den der Prototyp **heute** enthält
  (`prototype/packages/*/test/`), wenn er dort existiert; sonst ist er ein Zieltest, der mit der
  Umsetzung entsteht. `Compiler`, `Generator`, `Lint …` und `flutter analyze` prüfen automatisch;
  `Review` heißt Checkliste in [`12-checklisten.md`](12-checklisten.md). „(Zielbild)“ kennzeichnet Regeln ohne Beleg im Prototyp.

## Landkarte

### Teil A · Architektur

| Thema | Datei | ID-Bereich | Wann lesen |
|---|---|---|---|
| Architektur, Pakete, Importe, Bootstrap | [`01-architektur.md`](01-architektur.md) | ARC-001–031 | immer zuerst |
| Tool-Definition, Registry, Assets, Familien | [`02-tool.md`](02-tool.md) | TOOL-001–044 | neues Tool, Generator |
| Identität, Zustand, Persistenz, Tabs | [`03-zustand.md`](03-zustand.md) | STATE-001–039 | Speicher, Tabs, Migration |
| Navigation, Links, Web | [`04-navigation.md`](04-navigation.md) | NAV-001–019 | Router, Deeplink, Tabs |
| UI-Rahmen, Deskriptor, `ui_kit`, Theme | [`05-ui.md`](05-ui.md) | UI-001–028 | jede View |
| Fehler | [`06-fehler.md`](06-fehler.md) | ERR-001–021 | Logik und UI |
| i18n und Suche | [`07-i18n.md`](07-i18n.md) | L10N-001–026 | Texte, Schlüssel, Suche |
| Tests | [`08-tests.md`](08-tests.md) | TEST-001–030 | jeder Test |
| Build, Varianten, Server | [`09-build-server.md`](09-build-server.md) | BUILD-001–027 | Release, REST |
| Abhängigkeiten | [`10-abhaengigkeiten.md`](10-abhaengigkeiten.md) | DEP-001–018 | neue Lib, Wrapper |
| Spezialkomponenten | [`11-spezialkomponenten.md`](11-spezialkomponenten.md) | COMP-001–021 | Coord, Map, Tabelle, Painter, Formel, Folgen, Multitool |
| Checklisten | [`12-checklisten.md`](12-checklisten.md) | CHK-001–041 | vor jedem PR |
| Delta zur UI-Spezifikation | [`13-ui-delta.md`](13-ui-delta.md) | DELTA-001–037 | bei Konflikt mit `refactoring/ui/` |
| Build-Pipeline | [`14-build-pipeline.md`](14-build-pipeline.md) | CI-001–024 | PR, Release, Mini |
| Lang laufende Tools (Jobs) | [`15-jobs.md`](15-jobs.md) | JOB-001–026 | Job-Tool, Server-Job, UI |
| Arbeitsregeln für AI-Agents | [`16-ai.md`](16-ai.md) | AI-001–011 | Agenten, Code-Review |
| Erweiterungspunkte (Plugin-Konzept) | [`17-erweiterungen.md`](17-erweiterungen.md) | EXT-001–041 | Format/Folge/Decoder hinzufügen |
| Architekturqualität (Clean Architecture, SOLID) | [`18-architekturqualitaet.md`](18-architekturqualitaet.md) | ARCH-001–016 | Architektur-Review, neue Schicht |

### Teil B · UI/UX

| Thema | Datei | ID-Bereich | Wann lesen |
|---|---|---|---|
| Theme, Farbe, Schrift, Maße | [`ui/20-theme.md`](ui/20-theme.md) | UIX-THM-001–012 | jede View |
| UI-Kit | [`ui/21-ui-kit.md`](ui/21-ui-kit.md) | UIX-KIT-001–015 | jede View |
| App-Rahmen | [`ui/22-rahmen.md`](ui/22-rahmen.md) | UIX-APP-001–022 | Rahmen, Navigation, Tabs |
| Bildschirme/Dialoge | [`ui/23-bildschirme.md`](ui/23-bildschirme.md) | UIX-SCR-001–012 | App-Seiten |
| UI-Tests/Screenshots | [`ui/24-tests.md`](ui/24-tests.md) | UIX-TST-001–014 | Tests, Handbuch |

**ID-Namensraum:** Verweise auf die UI-Quelle tragen das Präfix `ui:` (z. B. `ui:ERR-82`), damit sie
nicht mit Arc-IDs wie `ERR-082` verwechselt werden.

**Vorrang:** Teil A ist bei technischen Konflikten führend; Teil B bei sichtbarem Verhalten, soweit
[`13-ui-delta.md`](13-ui-delta.md) nichts anderes sagt. Die UI-Quelle (`refactoring/ui/doc/spec/`) bleibt Detailkatalog
für Bausteine/Screens; sie wird nicht dupliziert (Single Point of Truth).

## Konsistenzcheck (Runde 5.0)

| Prüfung | Ergebnis |
|---|---|
| Regel-IDs | 466 Teil-A-Regeln + 75 UIX-Regeln (Zählung: `^\| <PRÄFIX>-<NNN> \|` über `spec/*.md` bzw. `spec/ui/*.md`); keine Duplikate, keine Lücken |
| Vorrang A/B | technische Konflikte → A; sichtbares Verhalten → B/UI, außer `13-ui-delta` |
| i18n | ADR-0032: aktuelle Locale + Englisch, Rest deferred; keine „nur Englisch“-Regel mehr |
| Server | ADR-0030: kuratierter Katalog, omitted = 404; Bytes ≤ 1 MB nur exposed |
| Tool-Modell | ADR-0033: ein Ordner, Body-Varianten, CustomBody ≤ 15; Metadaten/Runner getrennt |
| Jobs | ADR-0034: runJob als Stream<JobEvent>, Abbruch per cancel(), Server-Jobs 202/GET/DELETE |
| Unterseiten | ADR-0029: View/Route am Elterntool, kein eigener Server-Endpunkt |
| UI-Quelle | 1.600 UI-Regeln bleiben Referenz; keine Kopie, keine zweite Wahrheit |
| Offen | nur iOS-Varianten (manuell); Architektur, Jobs und Spec sind geschlossen |

Migration ist **nicht** Teil dieser Fassung; sie folgt in Runde 7 (optional) und ergänzt dann
`15-migration.md`, ohne bestehende IDs zu ändern.

## Lesereihenfolge

| Rolle | Reihenfolge |
|---|---|
| Neues Tool | [02 · Tool-Definition, Registry, Assets, Familien](02-tool.md) → [05 · UI-Rahmen, Deskriptor, ui_kit, Theme](05-ui.md) → [06 · Fehler](06-fehler.md) → [07 · i18n und Suche](07-i18n.md) → [08 · Tests](08-tests.md) → [12 · Checklisten](12-checklisten.md) |
| Speicher/Tabs | [03 · Identität, Zustand, Persistenz, Tabs](03-zustand.md) → [04 · Navigation, Tabs, Deeplinks, Web](04-navigation.md) → [08 · Tests](08-tests.md) |
| Server | [01 · Architektur, Pakete, Importe, Bootstrap](01-architektur.md) → [02 · Tool-Definition, Registry, Assets, Familien](02-tool.md) → [06 · Fehler](06-fehler.md) → [09 · Build-Varianten, Web und Server](09-build-server.md) |
| Review | [12 · Checklisten](12-checklisten.md) → betroffenes Thema → [01 · Architektur, Pakete, Importe, Bootstrap](01-architektur.md) |

## Verhältnis zu anderen Quellen

| Quelle | Rolle |
|---|---|
| `refactoring/arc/adr/` | Begründungen und Optionen; diese Spezifikation setzt sie um |
| `refactoring/arc/zielbild.md` | Überblick und Szenarien; keine Regeln |
| `refactoring/ui/` | führend für Aussehen/Verhalten (Q-01); Technik nur, soweit hier bestätigt |
| `refactoring/arc/bestand.md` | Ist-Befund; keine Gültigkeit für 4.0 |

## Änderungsprotokoll

| Datum | Anlass | Änderung | ADR |
|---|---|---|---|
| 2026-12-01 | Review R3 (`review/review-extern-r3.md`) | neu: TOOL-041 (strenge Schlüssel, keine Koerzierung), TOOL-042 (UnknownToolException), STATE-033 (Tab per ID), EXT-037 (`members_data.dart` + Konsistenztest), BUILD-026 (vollständiges OpenAPI), DEP-018 (`material_ui`), CHK-041 (Handbuch-Fences); präzisiert: UIX-KIT-015 (`switch` statt Registry-Map), CHK-007/012/024 (kein Drift-Test mehr, ADR-0040), L10N-002 (Schlüsselschema an TOOL-016 angeglichen) | ADR-0041 |
| 2026-12-02 | Review R4 ([`review/review-extern-r4.md`](../review/review-extern-r4.md)) | Feldmodell und Tool-Arten: TOOL-001/002/004/006/012/013/016/020/023/024/030/039/040/041 präzisiert, TOOL-025 ENTFALLEN, neu TOOL-043/044; UI-023/024 präzisiert, neu UI-025/026; neu EXT-038–041 (Einheiten, Konstanten, Alphabete, Daten-Import); STATE-026 präzisiert, neu STATE-034/035; BUILD-008/024 präzisiert, neu BUILD-027; neu ERR-020/021; L10N-006/017 präzisiert; TEST-005–007 auf Harness; ARC-026 ENTFALLEN; DELTA-025 präzisiert, neu DELTA-032/033 | ADR-0042 |
| 2026-12-02 | Maintainer: Zwischenablage, Kontextmenü, UI-Kit-Bausteine | neu STATE-039 (App-Zwischenablage), UI-027 (eigenes Kontextmenü inkl. Rechtsklick im Web); Prototyp: `GcwTextInput`, `GcwChoice`, `GcwResult`/`GcwTable` (Sortieren), `TableOutput`/`SectionsOutput` | ADR-0042 |
| 2026-12-02 | Maintainer: Buchstabentrenner, Sortierung der Werkzeuglisten | neu UI-028 (`GcwGroupedList` mit `PinnedHeaderSliver`, Buchstabenleiste als Eigenbau mit „springen und nachführen“, Q-23 entschieden); STATE-023 präzisiert (`lastUsed` für „Zuletzt“); UI-023 an die `auto`-Regel von `GcwChoice` angeglichen (ui:41 statt „≤ 3 Optionen“); Prototyp: Startseite A–Z/Zuletzt, „Häufig“ bewusst weggelassen | – |
| 2026-12-02 | Review R5 (`review/review-extern-r5.md`), Maintainer-Entscheide | TOOL-009/010, ARC-010, CHK-007/028 vereinheitlicht (nur der Asset-Block der `pubspec.yaml` ist eingecheckt, `--check` prüft ihn in der CI); neu ARC-030/031 (`src/` importiert keine `*.g.dart`, `Catalogs` per `RunContext`; `toolEntries` nur über `all_tools.dart`); TOOL-037/019 (Symboltabellen sind sichtbare Tools); TOOL-002/016 (optionale Beschreibung, Beispiel, Tipp, `placement`); STATE-004/025, NAV-006, CHK-021 ENTFALLEN (keine vertraulichen Felder), STATE-003/012/021, ERR-010 angepasst; STATE-036 mit `restore_tabs` und „Beim Start“; neu DELTA-036/037 | ADR-0040 |
| 2026-12-02 | Maintainer: sichere Tokens als Anforderung | STATE-026: Keystore-Adapter MUSS vorhanden sein (statt „erst mit dem ersten Tool“); Zeile in [`anforderungen.md`](../anforderungen.md) §13 | ADR-0037 |

## Pflege

- Neue Regel: nächste freie Nummer im Thema, Bezug und Prüfweg angeben.
- Regel ändern: nur mit ADR (Architektur-Freeze), sonst redaktionell präzisieren.
- Jede Regel MUSS prüfbar sein; sonst streichen oder als SOLL mit Review-Prüfweg führen.
