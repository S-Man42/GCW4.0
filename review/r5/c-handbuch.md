# Review R5-C: Architektur-Handbuch (`refactoring/arc/handbuch/`)
Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Review-Bericht · Datum: 2026-12-02 · Betrifft: HB-01 bis HB-41, alle R-IDs

Gegenstand: 39 Kapitel in `handbuch/src/*.md` (zusammen 22 398 Zeilen), `nav.json`, `README.md`, `anforderungen-handbuch.md`,
Bilder in `handbuch/assets/img/proto/` und `handbuch/html/ui/img/`. Bezug: `spec/`, `zielbild.md`, `prototype/`, `ui/doc/handbuch/`.
Nur gelesen, nichts gebaut. Alle Zahlen stammen aus Zählbefehlen oder Skripten (Angabe jeweils im Befund).

## 0. Kurzfazit

**Note 2,7 (gut bis befriedigend).** Das Handbuch ist inhaltlich stark und diszipliniert: 1 117 Links auf die Arc-Spezifikation, davon nur 1 mit falscher Datei;
nur 2 Zeilen mit „MUSS“ ohne Spezifikationslink; 125 Mermaid-Diagramme, alle mit Bildunterschrift, keines über 15 Knoten; alle 39 Kapitel mit KI-Hinweis
und Status-Kopf; alle 173 Links ins eingebettete UI-Handbuch lösen auf. UI- und Architektur-Refactoring sind beide vollständig vertreten (Kapitel 05–09, 55–57 bzw. 10–16, 20–24, 30–90).

Die Abzüge:
1. **Bilder sind teils veraltet und widersprechen sich.** `proto-start-de` und `proto-start-expanded` zeigen eine ältere Startseite (kein Sortierschalter, keine A–Z-Leiste, Trend-Symbol), `proto-start-compact` zeigt die aktuelle (C-01).
2. **Doppelpflege des UI-Handbuchs.** Kapitel 56 (1 897 Zeilen, 128 Baustein-Bilder) schreibt den Objektkatalog des führenden UI-Handbuchs ab (C-02).
3. **Stale Metadaten:** `README.md` nennt „17 Motive“ (es sind 28), listet 6 Kapitel nicht; Zeilenzahlen von vier Prototyp-Dateien stimmen nicht mehr (C-03, C-05).
4. **Navigation:** flache Seitenleiste mit 39 Einträgen, keine Teile; Reihenfolge ≠ Lernpfad (C-04).
5. **Wiederholung:** dieselben Code-Ausschnitte (`tab_host.dart` 15×, `fields.dart` 10×, `tool.dart` 9×) und dieselben drei Bilder (Division 11×, ROT-13 8×, DMM 8×) quer durch das Handbuch (C-06, C-08).
6. **Lücken:** 14 Kapitel ohne ein einziges Bild; es fehlen Bilder zu Fehlerdialog, Server/OpenAPI, Deeplink, Tab-Übernahme (C-11); einzelne Spec-Themen ohne Erklärung (C-12).

## 1. Prüfumfang und Grenzen (ehrlich)

| Prüfung | Umfang | Methode |
|---|---|---|
| Spec-Links | **alle** 1 117 Links `[ID](…spec/…)` auf Arc-Spezifikation + 70 Links auf `ui/doc/spec/` | Skript: Datei existiert, ID steht in dieser Datei |
| Spec-IDs im Handbuch | alle 545 IDs aus `spec/*.md`, `spec/ui/*.md` | Skript: ID im Handbuch genannt ja/nein |
| Inhaltliche Passung der Links | 44 Zufallslinks (Seed 7) | Regeltext neben Kontext gelesen |
| Code-Ausschnitte gegen Code | 260 Dart-Blöcke mit Pfadkommentar; Zeilentreffer-Quote je Block, 21 Blöcke mit Quote < 0,7 einzeln geprüft (5 davon im Code nachgelesen) | Skript + `Select-String` |
| Backtick-Namen gegen Prototyp | 771 Namen, 338 nicht im Prototyp-Code; Stichprobe 6 (alle als „Zielbild“/„nicht vorhanden“ gekennzeichnet) | Skript |
| Diagramme | alle 125 (Typ, Knotenzahl, Caption); Klassennamen aller 12 `classDiagram` gegen Code | Skript |
| Bilder `proto` | **alle 28** Hellvarianten geöffnet, 2 Dunkelvarianten | `read_file` |
| Bilder `ui` (Zielbild) | **13 von 35** geöffnet (Liste in Abschnitt 3.2); die übrigen 22 nur auf Existenz geprüft | `read_file`, Skript |
| Bilder `widget` | **3 von 128** geöffnet; Existenz aller 128 (hell und dunkel) geprüft | `read_file`, Skript |

**Lücke des Reviews:** 22 `ui`-Bilder und 125 `widget`-Bilder habe ich nicht angesehen (Token-Budget). Sie stammen aus dem führenden UI-Handbuch (`refactoring/ui/doc/handbuch/`); die geöffneten passen zu ihren Unterschriften. Für diese Bilder trifft Tabelle 3.2/3.3 nur die Aussage „existiert, Unterschrift geprüft, Inhalt nicht gesehen“.

## 2. Abdeckung Spezifikation → Handbuch

„Genannt“ = ID kommt irgendwo im Handbuch vor (Text oder Link). Eine nicht genannte ID kann inhaltlich trotzdem erklärt sein (Spalte „Lücke“ nennt, was ich per Stichwortsuche geprüft habe).

| Spec-Datei (ID-Bereich) | IDs genannt | Handbuch-Kapitel (Schwerpunkt) | Nicht genannt / Lücke | Bewertung |
|---|---|---|---|---|
| `01-architektur.md` ARC | 18/29 | 10, 16, 02, 90 | ARC-006, 009, 013, 014, **017–020** (Bootstrap-Reihenfolge, Safe-Mode: nur 4 Treffer „Safe-Mode“ in 3 Dateien), 021, 022, 024 | gut, Bootstrap dünn |
| `02-tool.md` TOOL | 39/44 | 12, 13, 15, 20–24 | TOOL-011 (CSV-Master), 017 (Lizenzen), 027 (subRoutes: 3 Treffer), **033 (tool-eigene Einstellungen, `settings.dart`: 0 Treffer)** | sehr gut |
| `03-zustand.md` STATE | 36/39 | 30, 31 | STATE-005, **021 („Alle Daten löschen“: 0 Treffer)**, 027 (Token-Klassen; `SecretStore` ist vorhanden) | sehr gut |
| `04-navigation.md` NAV | 16/19 | 35 | NAV-012 (`web/` versioniert), 014 (entfallen), 016 | sehr gut |
| `05-ui.md` UI | 28/28 (Zählskript prüfte UI-IDs separat: 153 Nennungen, 27 verschiedene) | 05, 55, 13 | UI-0xx: 1 ID ohne Nennung | sehr gut |
| `06-fehler.md` ERR | 18/21 | 40 | ERR-015, 017 (entfallen), 019 (entfallen) | sehr gut |
| `07-i18n.md` L10N | 23/26 | 50 | L10N-005 (Datenschlüssel generiert), 007, 018 (Katalog je Locale, `deferred`) | gut |
| `08-tests.md` TEST | 27/30 | 60 | TEST-016 (Architekturtests), 018, 022 (FakeJobRunner) | gut |
| `09-build-server.md` BUILD | 24/27 | 65, 70, 35 | BUILD-017, 024, 025 (`GET /tools` nur exponierte) | gut |
| `10-abhaengigkeiten.md` DEP | 18/18 | 75 | – | vollständig |
| `11-spezialkomponenten.md` COMP | 19/21 | 80 | COMP-002, 018 | gut, Kapitel 80 ist „Ausblick“ |
| `12-checklisten.md` CHK | 24/41 | 20, 88, 90 | 17 CHK-IDs nicht genannt (011, 012, 014, 017–019, 021, 022, 027, 029–033, 035–037) | mittel; Checklisten sind Spec-Teil, Handbuch kann verweisen |
| `13-ui-delta.md` DELTA | 35/35 | 57 | – (aber Tabellenkopf „DELTA-036“, C-14) | vollständig |
| `14-build-pipeline.md` CI | 20/24 | 90 | CI-008, 009, 013, 019 | gut |
| `15-jobs.md` JOB | 25/26 | 45 | JOB-025 | sehr gut |
| `16-ai.md` AI | 11/11 | 88 | – | vollständig |
| `17-erweiterungen.md` EXT | 38/41 | 58, 21–24 | EXT-002, 011, 017 | sehr gut |
| `18-architekturqualitaet.md` ARCH | 16/16 | 16 | – (ein Link mit falscher Datei, C-13) | vollständig |
| `ui/20-theme.md` UIX-THM | 10/12 | 09 | UIX-THM-007, 008 | gut |
| `ui/21-ui-kit.md` UIX-KIT | 9/15 | 55, 56 | KIT-004, 007, 008, 010, 012, 014 | mittel |
| `ui/22-rahmen.md` UIX-APP | 10/22 | 05–08 | 12 IDs nicht genannt (002, 003, 004, 006–008, 010, 015–018, 020) | mittel |
| `ui/23-bildschirme.md` UIX-SCR | 4/12 | 06–08 (Bereichsangabe „UIX-SCR-001–012“ 5× als Block) | 8 IDs nur als Bereich | schwach/mittel |
| `ui/24-tests.md` UIX-TST | **1/14** | 60 | `ToolTestCase`, Beispieleingabe-Smoke, Testmatrix 360×640: Kapitel 60 enthält weder `UIX-TST` noch `ToolTestCase` noch „Screenshot“ | **Lücke** (C-12) |

Anforderungs-IDs (`anforderungen.md`): jede der 23 IDs T1–P5 ist mindestens 4× verlinkt (T1 13, T2 7, T3 10, T4 19, T5 10, T6 7, U1 25, U2 15, U3 12, U4 7, U5 8, U6 9, U7 9, Q1 16, Q2 8, Q3 9, Q4 12, P1 5, P2 15, P3 6, P4 9, P5 4, Z1 3). **Z2 (Stand der Technik): 0 Verweise**, `stand-der-technik.md` wird nirgends verlinkt (C-12).

**Widersprüche / erfundene Regeln:** Stichprobe findet keine Aussage gegen die Spezifikation. Regel-Disziplin: 2 Zeilen mit Pflichtverb ohne Spec-Link, davon eine echte (`15-generator.md:469`, C-24). Prototyp-Abweichungen sind durchgehend als „Abweichung zum Zielbild“ markiert (z. B. `10-architektur.md`, `40-fehler.md:16`, `08-ui-tabs-menue.md:548`). Gut.

### 2.1 Stichprobe Link-Passung (44 Zufallslinks, Seed 7)
Geprüft, ob die verlinkte Regel zu dem Satz passt, an dem der Link hängt. Ergebnis: **44 von 44 plausibel**, Beispiele:
`35-navigation.md:483` BUILD-018 (Bundle-Report) · `07-ui-tool-seite.md:736` STATE-008 (Schlüsselschema) · `60-tests.md:428` ERR-006 (UI entscheidet über Darstellung) · `10-architektur.md:502` ARC-008 (Tool importiert kein Tool) · `45-jobs.md:339` JOB-006 (genau ein JobDone/JobFailed) · `65-server.md:270` BUILD-015 (OpenAPI aus demselben Schema) · `90-build-pipeline.md:198` TEST-015 (`dart format -l 120`) · `13-feldmodell.md:365` TOOL-041 (`acceptedKeys`) · `40-fehler.md:614` ERR-007 (`ErrorBoundary`) · `15-generator.md:364` TOOL-035 (Reihenfolge der Beiträge) · `75-abhaengigkeiten.md:46` DEP-005 (Git-Abhängigkeit gepinnt) · `56-objektkatalog.md:201` UI-027 (eigenes Kontextmenü). Einzige Auffälligkeit: `30-zustand.md:187` (C-13).
Einschränkung: Viele Links stehen am Satzende; bei Absätzen mit 3–5 Links hintereinander (z. B. `57-ui-und-architektur.md:58`) ist nicht erkennbar, welcher Link welche Aussage trägt.

## 3. Bilder

### 3.1 Prototyp-Bilder (`assets/img/proto/`, 28 Motive, je hell + `.dark`; alle 28 referenziert, keines fehlt, keines unreferenziert)

Nutzungsanzahl = Verwendungen in den Quellen (zusammen 128). „aktuell“ bezieht sich auf `prototype/packages/gcw_app/lib/src/home_page.dart` u. a.

| Datei | Kapitel (Zeilen) | Bildunterschrift (Kurz) | Zu sehen | passt? | aktuell? | Maßnahme |
|---|---|---|---|---|---|---|
| proto-start-compact (6×) | 01:20, 05:51, 06:47, 09:557, 35:52, 55:823 | Startseite Handy, alphabetische Liste, vier Ziele | Start, Suchfeld, **Sort A–Z / Recent**, Buchstabentrenner B/C/D…, **A–Z-Leiste rechts**, Tabs-Zähler 0 | ja | **ja** (`ToolSort`, `GcwChoice`) | behalten; Text in 01:20 um Sortierschalter und Buchstabenleiste ergänzen |
| proto-start-expanded (4×) | 01:38, 05:117, 35:54, 55:824 | breites Fenster, Seitenleiste, Spalte „Offene Tools“ | Seitenleiste (Start/Tools/Favorites/Tabs 2, OPEN TOOLS ROT-13, Unit converter), Liste ohne Sortierschalter, Trend-Symbol am Titel, rechts schwebende Karte „Open tools“ auf halber Höhe | ja | **nein**: ohne Sortierschalter/Buchstabentrenner, Trend-Symbol existiert so nicht mehr | **neu aufnehmen** (C-01) |
| proto-start-de (3×) | 01:47, 06:47, 50:332 | Startseite mit deutschen Texten | wie expanded-Stand: „Werkzeuge suchen“, flache Liste, Trend-Symbol; Kategorien weiter englisch („crypto“, „math“) | Text ja | **nein** (älterer Stand); steht in 06:47 direkt neben dem neuen Compact-Bild | **neu aufnehmen** (C-01, C-20) |
| proto-nav-tools (5×) | 01:54, 05:51, 06:186, 30:730, 57:151 | Tools-Seite mit Gruppen | Gruppen CALCULATORS, COORDINATES, LETTER CODES (ROT-13, Letter values, Base64, **Multi tool**), NUMBERS, SCIENCE AND TECHNOLOGY | ja | ja | behalten; in 05, 30 entfernen (C-08) |
| proto-favorites (4×) | 01:63, 06:314, 30:730, 57:151 | Favoriten: ROT-13, Unit converter, Division | genau diese drei Karten, Tab „Favorites“ aktiv | ja | ja | behalten; 30:730 und 57:151 streichen |
| proto-tool-medium (7×) | 01:72, 05:119, 07:14/502, 09:315, 31:89, 55:823 | ROT-13 in 900 dp, Eingabe links, Ergebnis rechts | Seitenleiste, Encode, Text „Hello“, Run, rechts Ergebnis „Uryyb“ und Tabelle „All rotations“ (Zeile 0–12, unten abgeschnitten) | ja; in 09:315 Unterschrift „Prototyp hell und dunkel: Karten mit 16 dp Radius“ trägt das Bild nur mittelbar | ja | behalten; 09:315 besser `proto-divide-error` oder eigener Ausschnitt (C-08). Seitenleiste zeigt Tabs „0“ obwohl Tool offen (Aufnahmeartefakt) |
| proto-rot13-result (8×) | 01:80, 05:172, 07:14/237, 10:449, 12:509, 20:438, 55:399 | ROT-13 mit Ergebnis | Handy: Encode, „Hello Geocacher“, Run, Ergebnis „Uryyb Trbpnpure“ | ja; **55:399 sagt „Berechnen-Knopf“, Bild zeigt „Run“** (C-17) | ja | Anzahl auf 3 reduzieren (C-08) |
| proto-base64-decode (3×) | 01:80, 07:237, 12:509 | Base64 in Richtung Decode | Decode aktiv, „SGVsbG8gR2VvY2FjaGVy“ → „Hello Geocacher“ (Rechnung stimmt) | ja | ja | behalten |
| proto-divide-error (11×) | 01:89, 05:172, 07:420, 09:315, 12:565, 13:492, 20:605, 40:427, 55:399, 57:107, 60:430 | Fehler am Feld Denominator und im Ergebnis | Zähler 1, Nenner 0 rot, Text „Division by zero is not allowed.“ am Feld **und** rote Karte | ja | ja | auf 4 Kapitel reduzieren (40, 07, 13, 60) (C-08) |
| proto-divide-error-de (6×) | 01:89, 07:420, 20:605, 40:427, 50:332, 57:107 | derselbe Fehler auf Deutsch | „Zähler/Nenner“, „Division durch Null ist nicht erlaubt.“, Knopf „Berechnen“ | ja | ja | behalten in 50 und 40 |
| proto-family-members (3×) | 01:98, 21:29, 57:411 | Mitgliederliste der Zahlenfolgen | Natural numbers, Fibonacci, Prime numbers | ja | ja | 57:411 streichen |
| proto-family-result (4×) | 01:98, 07:477, 21:29, 35:180 | Fibonacci n=10 ergibt 55 | Query „n-th number“, Position 10, Ergebnis 55; Feld „Value to find“ (0) bleibt sichtbar | ja (F10 = 55) | ja | behalten in 21; 07:477, 35:180 streichen |
| proto-sequence-find (2×) | 01:105, 21:410 | Primzahlen: Find value 11 ergibt Position 4 | „Find value“ aktiv, Value 11, Ergebnis 4; Feld „Position (n)“ = 0 bleibt sichtbar | ja; Index ist 0-basiert (11 ist die 5. Primzahl), Bild erklärt das nicht (C-18) | ja | Hinweis zur Zählung in der Unterschrift |
| proto-sequence-error (6×) | 01:105, 07:421, 13:492, 21:410, 40:315, 57:411 | Position 1.5 → „Please enter a whole number“ | Feld rot mit Text und rote Ergebniskarte | ja; **01:105 schreibt „Position 1,5“**, alle anderen „1.5“ (C-16) | ja | auf 3 reduzieren |
| proto-coord-dmm (8×) | 01:113, 07:269, 08:521, 23:91, 30:756, 55:240, 56 (nein), 80:185, 13:230 | DMM, Teilfelder vorbefüllt, „Format stammt aus den Einstellungen“ | Format „Degrees + decimal minutes“, N 50° 01.234, E 008° 12.345, Ergebnis 50.020567, 8.205750 (Rechnung stimmt) | Bild ja; **Aussage „Standardformat aus Einstellungen“ widerspricht `proto-settings` (Default „Decimal“)** (C-09) | ja | Unterschrift korrigieren, auf 4 Kapitel reduzieren |
| proto-coord-gk (5×) | 01:113, 08:429/521, 23:91, 80:185 | Gauß-Krüger mit Untertyp | Format „Gauss-Krüger (demo)“, Subtype GK1, East/North **abgeschnitten** („3500000“ ohne Ende), Ergebnis = Eingabe | teilweise: 08:429 „Format und Untertyp werden gespeichert“ ist nicht sichtbar; Ergebnis identisch zur Eingabe (Demo) (C-10) | ja | neu aufnehmen mit lesbaren Feldern oder Unterschrift anpassen |
| proto-multitool (4×) | 01:123, 07:270, 23:385, 55:240 | Mehrfachauswahl der Decoder, eine Ergebniszeile je Decoder | Titel „Multi tool“, Text, ROT-13 ✓, Atbash ✓, Ergebnis `rot13: …`, `atbash: …` | ja | ja | behalten |
| proto-unit-converter (7×) | 01:130, 07:269/477, 13:230/666, 24:114, 55:220 | 100 °C = 212 °F | Quantity Temperature, Value 100, From °C, To °F, Ergebnis 212 | ja | ja | auf 3 reduzieren (13:666, 07:477 streichen) |
| proto-constants (2×) | 01:136, 24:521 | Konstante c = 299792458 m/s | „Speed of light“, Ergebnis `c = 299792458 m/s` | ja | ja | behalten |
| proto-alphabet-values (4×) | 01:136, 07:270, 24:613, 55:220 | Buchstabenwerte von GRÜSSE (de) | Alphabet German (A–Z, Ä, Ö, Ü, ß), Ergebnis „7 18 29 19 19 5 = 97“ (Rechnung stimmt) | ja | ja | behalten |
| proto-job-progress (4×) | 01:144, 12:628, 20:714, 45:218 | Fortschrittsbalken und Cancel | Zähler bis 80 000 000, „118000 / 80000000 · 0 %“, Balken fast leer, „No result yet.“ | ja; zeigt aber nur den Anfang. 12:628 „Tool enthält keinen Abbruchcode“ ist nicht sichtbar | ja | Aufnahme bei ca. 40 % ersetzen; auf 45 und 20 beschränken |
| proto-tabs-page (4×) | 01:156, 08:199, 30:363, 57:84 | Tabs-Seite mit zwei Tabs | **zwei identische Zeilen „ROT-13“** mit Schließen-Knopf | ja; aber Zustand beider Tabs nicht unterscheidbar (C-11) | ja | auf 2 Kapitel reduzieren |
| proto-tabs-compact (4×) | 01:165, 08:22, 30:363, 57:84 | geöffneter Tab auf dem Handy | ROT-13 Decode, „Uryyb“, „No result yet.“; Kopf „GC Wizard Prot…“ (abgeschnitten), Zurück, Stern, ✕, Verlauf, Menü | ja | ja | Kopfzeile zeigt App- statt Toolname, Text kommentiert das nicht (C-19) |
| proto-tabs-expanded (3×) | 01:173, 08:22, 35:52 | Seitenleiste mit Open tools, aktiver Tab markiert | Seitenleiste: Tabs 2, OPEN TOOLS: ROT-13, ROT-13 (zweiter orange); rechts „No result yet.“ | ja | ja | behalten |
| proto-history (4×) | 01:186, 07:534, 30:679, 57:153 | Verlauf mit einem Eintrag | „History“, ROT-13 · 01.12 23:37 · Uryyb Trbpnpure, Wiederherstellen-Symbol | ja | ja | auf 2 Kapitel reduzieren |
| proto-settings (5×) | 01:201, 08:429, 09:557, 50:334, 57:153 | Sprache, Theme, Koordinatenformat, Textgröße, Löschen | Language EN/DE, Theme „system“, Default coordinate format **Decimal**, Text size, **Demo token (secret) + Save token**, Clear history, Reset usage counters | ja; Unterschrift in 01:201 erwähnt das Token-Feld nicht; 09:557 „Theme-Umschalter“ ist eine Zeile „system“ | ja | Unterschriften anpassen |
| proto-flag-lookup (1×) | 22:19 | Flaggen-Nachschlagen, Tabelle aus Tool-Ordner | Ländercode DE, Ergebnis Flaggen-Emoji + „Germany (DE)“ | teilweise: Kapitel „Symboltabellen und Assets“ erklärt Ordner-Assets (T6); das Bild zeigt eine Textzeile, kein Asset-Bild | ja | durch Raster-Zielbild `symboltabellen-raster-handy` (schon in 22:28) ergänzen; Unterschrift: „Emoji, kein Bild-Asset“ |
| proto-contextmenu (1×) | 31:137 | Rechtsklick im Browser: Menü mit „Clipboard…“ | Breite Ansicht, Textfeld fokussiert, Menü Paste / Select all / Clipboard… | ja | ja | behalten |

### 3.2 Zielbild-Bilder (`ui`, `html/ui/img/screens/`, 35 referenziert, alle vorhanden, alle mit `.dark`; unreferenziert: `liste-suche-handy`, `tool-neu-handy`)
Aus dem führenden UI-Handbuch; keine Prototyp-Aufnahmen. Alle Unterschriften beginnen mit „Zielbild“ oder nennen Handy/Web (gut, HB-20). Die Bilder zeigen das Werkzeug „Caesar Chiffre“, das im Prototyp **nicht** existiert (dort ROT-13); die Kapitel kennzeichnen sie als Zielbild.

| Datei | Kapitel | Geöffnet? | Zu sehen | passt? | Maßnahme |
|---|---|---|---|---|---|
| nav-handy-leiste | 05:49, 35:58, 55:825 | ja (780×127) | Leiste Start/Tools/Favoriten/Tabs (3) | ja | – |
| nav-web-seitenleiste | 05:49, 35:58, 55:825 | ja | Logo, vier Ziele, Zähler 3, OFFENE TOOLS (Caesar, Morse, Buchstabenwerte), Menü | ja | – |
| tool-caesar-handy | 05:170, 07:13/96/741, 09:181, 55:42, 57:152 (7×) | ja | Modus-Segment, Eingabe „Hallo Welt“, Einstellungen zugeklappt „Deutsch · 3“, Ergebnis „Kdoor Zhow“, Aktionsleiste Teilen/Verlauf/Tabs/Mehr | ja | auf 3 Kapitel reduzieren |
| tool-caesar-web | 05:170, 07:13/96/533, 55:42 (5×) | ja | Seitenleiste, vier Knöpfe im Kopf, Eingabe/Ergebnis nebeneinander, rechts Verlaufspanel | ja (07:533 „Verlauf als Seitenpanel“ ✓) | – |
| tool-caesar-einstellungen-handy | 07:741, 09:181 | ja | Einstellungen aufgeklappt: Alphabet Deutsch (A–Z), Verschiebung 3 (Stepper, „1 – 25“) | ja | – |
| willkommen-handy | 06:14, 57:150 | ja | Profilwahl Neu hier/Erfahren, „Nie wieder anzeigen“, „Los geht’s“ | ja; 57:150 sagt „im Prototyp nicht gebaut“ ✓ | – |
| start-neu-handy / -web | 06:35, 57:46 | ja | Suche, Tipp „Neu hier?“, Beliebte Einstiege, Kategorien (z. B. 20 Tools), Leiste | ja | – |
| start-erfahren-handy / -web | 06:39 | ja | Zuletzt benutzt mit „Fortsetzen“-Pille, Favoriten (4), Häufig; Web mit „Offene Tools“ rechts | ja | – |
| liste-haeufig-handy | 06:218 | ja | Chips Alle/Favoriten, Segment A–Z/**Häufig**/Zuletzt, „51 Einträge“, Karten mit Beispielzeile | ja | – |
| tabs-handy | 08:172, 30:374, 57:83 | ja | „3 offene Tools“, Kartenraster mit Eingabe/Ergebnis/„Kopie“, „Neuer Tab“, aktiver Tab mit Rahmen | ja; **zeigt die Übernahme zwischen Tabs (Szenario 7) besser als jeder Prototyp-Shot** | in 30-zustand an erste Stelle |
| sheet-teilen-link-handy | 07:646, 57:83 | ja | Sheet „Teilen“, Segment Link/QR-Code/Text, URL `https://gcwizard.net/tool/caesar?text=Hallo%20Welt`, „Eingaben mitsenden“ an | ja; gutes Deeplink-Bild (P3), in 35-navigation nicht verwendet | in 35 ergänzen |
| liste-alle-handy, liste-alle-web, liste-zuletzt-handy, liste-optionen-sheet-handy, liste-favoriten-chip-handy, favoriten-handy, start-anpassen-sheet-handy, suche-leer-handy, suche-treffer-handy, suche-treffer-stichwort-handy, tools-wurzel-handy, symboltabellen-raster-handy, sheet-info-handy, sheet-mehr-handy, sheet-teilen-qr-handy, sheet-verlauf-handy, zwischenablage-sheet-handy, zwischenablage-editor-handy, menue-neu-handy, menue-erfahren-handy, einstellungen-sheet-handy, tabs-leer-handy | 06, 07, 08, 09, 22, 30, 50, 57 | **nein** | Unterschrift gelesen, Datei vorhanden (hell und dunkel) | Unterschrift plausibel | – |

### 3.3 Baustein-Bilder (`widget`, `html/ui/img/widgets/`, 128 referenziert, alle vorhanden, alle mit `.dark`, keines unreferenziert; alle in Kapitel 56)
Geöffnet: `gcwerrorview-1`, `gcwchipbar-1`, `gcwtask-1`.

| Datei | Kapitel (Zeilen) | Zu sehen | passt? | Maßnahme |
|---|---|---|---|---|
| gcwerrorview-1 (3×) | 56:755, 56:777, 56:807 | Zustände Ok / Neutral / Fehler („Eingabe ungültig“, „Erneut versuchen“) / Läuft | 755 ja; **777 und 807 verwenden dasselbe Bild für zwei andere Aussagen** („Standard-Ausgabeblock“, „unten im Bild der Zustand Läuft“) | 777/807 mit Verweis auf 755 ersetzen |
| gcwchipbar-1 | 56:1415 | Chips „Alle“, „★ Favoriten“, Hinweis 36 dp / 48 dp | ja | – |
| gcwtask-1 | 56:711 | „Primfaktoren werden berechnet …“, Balken 42 %, Abbrechen | ja | – |
| 125 weitere (gcwtextinput-1…showgcwsheet-2 usw., siehe Kapitel 56) | 56 | nicht geöffnet | Unterschrift geprüft; `gcwcoordinateinput-1` und `-output-1` kommen je 2× vor (56:486/733 und 56:1812) | – |

### 3.4 Mermaid-Diagramme
125 Blöcke (78 Flowchart, 30 Sequenz, 12 Klassen, 5 Zustand). Alle mit `%% caption:`. Keine Quelle mit mehr als 15 Knoten/Klassen/Teilnehmern (Maximum Klassendiagramm 9, 2 Diagramme mit 13–15 Knoten). Größte Blöcke ≤ 30 Zeilen. Klassennamen gegen Code: 6 von allen Klassennamen in `classDiagram` nicht im Prototyp. Davon 5 in `80-spezial.md:231–243` (`MapScene`, `MapSurface`, `FlutterMapSurface`, `FakeMapSurface`, `GcwMap`; Kapitel ist als Ausblick/Zielbild gekennzeichnet, ok) und **`FieldRenderer` in `05-ui-ueberblick.md:221`** (kein Klassenname im Code, C-15).
Die Diagramme zeigen alle in HB-22 genannten Themen (Schichten, Klassen, Sequenzen, Zustände, Generator). Visuell nicht geprüft (kein Rendering möglich).

## 4. Aufbau, Lernpfad, Format

- **Lernpfad:** `00-einstieg.md` §4 bietet fünf Lesepfade (Einsteiger, Tool-Autor, UI-Entwickler, Maintainer, AI-Agent) mit konkreter Kapitelreihenfolge. Gut. Er widerspricht aber der Seitenleiste: Pfad 4.3 verlangt 05→09, dann 55, 57, 30, 35; die Seitenleiste führt 55–57 erst nach Kapitel 50 (C-04).
- **Vorwärtsverweise:** Kapitel 01/02 verweisen auf spätere Kapitel („Kapitel 15“, „50“); das ist durch Lesepfade abgedeckt. Kein defekter Link (alle relativen Links und alle 173 Links nach `html/ui/…` lösen auf).
- **Glossar:** `95-glossar.md` mit 107 Begriffen, A–Z-Sprungmarken, Spalte „Kapitel“. Gut. Dart/Flutter in 96 (1 624 Zeilen) erfüllt HB-14.
- **Konzepttabelle 03:** vorhanden (HB-10), verlinkt UI-Handbuch, Spec, Prototyp, R-IDs.
- **Z2/Stand der Technik:** nicht verlinkt (C-12).
- **UI- und Architektur-Refactoring:** beide vorhanden. UI: 05–09, 55–57, UI-Handbuch eingebettet (`html/ui/`, 173 Verweise). Architektur: 10–16, 20–24, 30–90.
- **Kopf:** alle 39 Quellen haben Zeile 2 „Hinweis: KI-unterstützter Entwurf, nicht reviewt“ und Zeile 3 `Status … · Datum … · Betrifft: …` (Skript, keine Ausnahme). Alle tragen dasselbe Datum 2026-12-02, auch Kapitel, die später geändert wurden; das Datum sagt nichts über Aktualität.
- **Vorbild-Format (`ui/doc/handbuch/`):** gleiche Technik (Seitenleiste `nav.sidebar`, Theme-Schalter, Lightbox, Kopierknöpfe, Prev/Next). Abweichungen: Seitenleiste ohne Gruppierung; keine Seitensuche (im Vorbild-HTML 1 Treffer auf „search“, im Handbuch 0; **unverifiziert, ob es dort eine Suche gibt**); weniger Inhaltsverzeichnis-Treffer (1 gegenüber 5 in der Stichprobe 20-neues-tool vs. Vorbild-Seite).

## 5. Befunde

Schwere: kritisch (keiner), hoch, mittel, niedrig.

### C-01 · hoch · Veraltete und widersprüchliche Startseiten-Bilder
Fundstelle: `assets/img/proto/proto-start-de(.dark).png`, `proto-start-expanded(.dark).png`; `01-rundgang.md:20,38,47`, `06-ui-start-listen.md:47`, `50-i18n.md:332`, `05-ui-ueberblick.md:117`, `35-navigation.md:54`, `55-ui.md:824`.
Befund: `proto-start-compact` zeigt Sortierschalter „A–Z / Recent“, Buchstabentrenner und eine A–Z-Leiste (entspricht `home_page.dart`: `enum ToolSort`, `GcwChoice<ToolSort>`). `proto-start-de` und `proto-start-expanded` zeigen eine flache Liste ohne Sortierschalter und mit einem Trend-Symbol neben „Start“; beide stammen von einem älteren Prototyp-Stand. In `06-ui-start-listen.md:47` stehen beide Stände in **einer** Abbildung nebeneinander, Text in `06:45` beschreibt „A–Z (mit Buchstabentrennern) oder Zuletzt“, was nur das linke Bild zeigt. `01-rundgang.md:20` erwähnt Sortierschalter und Buchstabenleiste nicht.
Vorschlag: `proto-start-de` und `proto-start-expanded` neu aufnehmen (Hell/Dunkel, gleicher Stand wie compact); Unterschrift 01:20 um „Sortierschalter A–Z/Recent und Buchstabenleiste“ ergänzen; vor jedem Release Bilder per Build-Schritt neu erzeugen und Datum der Aufnahme im Bild-README festhalten.

### C-02 · hoch · Kapitel 56 dupliziert das UI-Handbuch
Fundstelle: `56-objektkatalog.md` (1 897 Zeilen, 128 Baustein-Bilder, Kopf Zeile 4: „Nachschlageteil zum Objektkatalog des UI-Handbuchs“).
Befund: Je Baustein stehen Zweck, Flutter-Basis, Parametertabelle, Farben/Formen (z. B. `GcwTextInput`: minLines 3, maxLines 10, Radius 12 dp, Höhe 56 dp) und Bilder, also das, was `ui/doc/handbuch/41-katalog-eingabe.html … 49-katalog-abloese.html` bereits führend beschreibt. Das Kapitel gibt selbst zu, dass das UI-Handbuch für Aussehen und Verhalten führt. Damit gibt es zwei Pflegeorte für Maße und Parameter; jede Änderung am UI-Handbuch macht Kapitel 56 falsch (Verstoß gegen „Single Point of Truth“ und AGENTS §3, Rang 1). Es ist zugleich das längste Kapitel (8,5 % aller Zeilen).
Vorschlag: auf je Baustein höchstens 6 Zeilen kürzen: Link auf die UI-Handbuch-Seite, Abbildung auf Feldart/Body (`TextFieldKind` → `GcwTextInput`, Ort `ui_kit/input/`), Spec-IDs. Parametertabellen, Farben, Formen und die 125 nicht-architekturbezogenen Bilder entfernen (Bilder bleiben im UI-Handbuch). Erwartung: ca. 1 897 → 400 Zeilen. Alternativ das Kapitel durch eine einzige Tabelle „Baustein → Feldart/Body → Ordner → UI-Handbuch-Seite“ ersetzen.

### C-03 · hoch · `README.md` des Handbuchs ist veraltet
Fundstelle: `handbuch/README.md` Abschnitt „Kapitel“ und „Bilder“.
Befund: (a) „Flutter-Prototyp (17 Motive, hell/dunkel)“, tatsächlich 28 Motive (`assets/img/proto`, 56 Dateien). (b) Aufnahmegrößen „412 × 860 bzw. 1280 × 800 CSS-Pixel“: `proto-tool-medium` und `proto-contextmenu` sind 2000 × 1400 px (1000 × 700). (c) Kapiteltabelle nennt keine Kapitel 06, 07, 08, 09, 56, 57; Zeile „UI/UX“ listet nur 05 und 55. (d) Die Tabelle gruppiert 55 unter „UI/UX“, die Seitenleiste führt es unter den Querschnittskapiteln (C-04). (e) Bildquellen: `ui`/`widget`-Bilder (35 + 128) fehlen in der Tabelle der Kurzschriften (`!shots`, `widget`).
Vorschlag: Tabelle aus `nav.json` erzeugen (build.py) statt von Hand pflegen; Motivzahl und Größen aus dem Bildordner ableiten.

### C-04 · mittel · Navigation: flach, Lücken in der Nummerierung, Reihenfolge ≠ Lernpfad
Fundstelle: `nav.json`, generierte Seitenleiste (`html/*.html`, `<nav class="sidebar">`).
Befund: 39 Einträge in einer Liste ohne Teile (README verspricht Teile „Einstieg, UI/UX, Architektur, HowTos, Querschnitt, Referenz“). Reihenfolge: …09, 10, 12, 13, 15, 16, 20–24, **58**, 30, 31, 35, 40, 45, 50, **55, 56, 57**, 60 … Kapitel 58 (Erweiterungspunkte) steht hinter 24, die UI-Technik 55–57 erst hinter 50. Nummern haben Lücken (04, 11, 14, 17–19, 25–29 …), die Nummer sagt nicht, wo das Kapitel steht. Texte verweisen mit „Kapitel 90“ usw., das Neueinsteiger in einer Liste ohne Nummern in der Seitenleiste nicht finden (Seitenleiste zeigt Titel ohne Nummer).
Vorschlag: in `nav.json` ein Feld `part` ergänzen und die Seitenleiste in Teile gliedern; Nummer im Seitenleisten-Titel anzeigen („55 · UI-Technik“); 55–57 hinter 09 einsortieren (Teil „UI/UX“). Dateinamen **nicht** umbenennen (Links bleiben stabil).

### C-05 · mittel · Zeilenzahlen und Positionen von Prototyp-Dateien veraltet
Belege (`(Get-Content …).Count`, 2026-12-02):

| Handbuch-Angabe | Fundstelle | Ist |
|---|---|---|
| `gen.dart` 320 Zeilen | `02-prototyp.md:92`, `15-generator.md:40` | 352 |
| `tool_page.dart` 346 Zeilen | `16-architektur-qualitaet.md:88` | 359 |
| `tab_host.dart` 529 Zeilen | `16-architektur-qualitaet.md:138, 414, 427` | 558 |
| `_TabHostState` „Zeilen 52 bis 363“, „rund 310 Zeilen“ | `16-architektur-qualitaet.md:139` | Klasse beginnt in Zeile 55 |
| `fields.dart` 304 Zeilen | `13-feldmodell.md:48` | 313 |
| `theme.dart` 244, `tool.dart` 205 | `09-ui-design.md:187`, `12-tool-modell.md:17` | stimmt |

Das README des Handbuchs sagt „Zahlen stammen aus einem echten Lauf“. Das gilt hier nicht mehr.
Vorschlag: Zeilenzahlen aus dem Text streichen („rund 560 Zeilen“) oder `check.py` um eine Prüfung „Zahl in `(NNN Zeilen)` ± 5 % gegen Datei“ erweitern.

### C-06 · mittel · Wiederholte Code-Ausschnitte
Belege (Skript über 539 Blöcke ≥ 5 Zeilen, normalisiert verglichen):
- Wortgleiche Blöcke in zwei bis drei Kapiteln: `key_value_store.dart` (11 Zeilen) in `10-architektur.md:211`, `30-zustand.md:170`, `75-abhaengigkeiten.md:147`; `tabs_controller.dart` in `08-ui-tabs-menue.md:265/341` und `30-zustand.md:286/463`; `tab_host.dart` in `30-zustand.md:427` und `35-navigation.md:70`; `tool_form.dart` in `07-ui-tool-seite.md:345` und `30-zustand.md:778`; `divide/run.dart` in `07-ui-tool-seite.md:373` und `40-fehler.md:187`; `slow_counter/definition.dart` in `12-tool-modell.md:577` und `45-jobs.md:157`; `texts.g.dart` (19 Zeilen) in `15-generator.md:279` und `50-i18n.md:189`; JSON-Fehlerbody in `40-fehler.md:203/680`, `50-i18n.md:48`, `65-server.md:330`.
- Dieselbe Datei in vielen Kapiteln (260 Dart-Blöcke mit Pfad): `tab_host.dart` 15 Blöcke in 5 Kapiteln, `fields.dart` 10 in 2, `tool.dart` 9 in 4, `tabs_controller.dart` 9 in 2, `main.dart` 9 in 5, `tool_page.dart` 8 in 4, `tool_form.dart` 8 in 5.
Vorschlag: pro Datei ein **Kapitel besitzt** den Ausschnitt (`tab_host.dart` → 08/30, `fields.dart` → 13, `tool.dart` → 12, `key_value_store.dart` → 30); die übrigen Kapitel zeigen höchstens 2 Zeilen und verlinken (`siehe Kapitel 30, Abschnitt …`). Spart geschätzt 400–600 Zeilen.

### C-07 · mittel · Zwischenablage in drei Kapiteln
Fundstelle: `31-zwischenablage.md` (198 Zeilen, 42 Treffer „Zwischenablage/Clipboard“), `07-ui-tool-seite.md` §9 ab Zeile 609 (19 Treffer), `56-objektkatalog.md:1096` `GcwClipboardSheet`/`GcwPasteButton` (14 Treffer), `57-ui-und-architektur.md` (7).
Befund: Der Bedienablauf (Sheet, Editor, Obergrenzen) steht in 07 §9 und in 31; die Bausteine in 56. Kapitel 31 besitzt die Architektur (`ClipboardService`, Adapter).
Vorschlag: 07 §9 auf Bedienung (Bilder `zwischenablage-*`) beschränken, 31 auf Architektur, 56 nur Verweis (siehe C-02).

### C-08 · mittel · Immer dieselben Bilder
Belege (Zählung über alle Quellen): `proto-divide-error` 11×, `proto-rot13-result` 8×, `proto-coord-dmm` 8×, `proto-tool-medium` 7×, `proto-unit-converter` 7×, `tool-caesar-handy` 7×, `proto-divide-error-de` 6×, `proto-sequence-error` 6×, `proto-start-compact` 6×. Ein Bild trägt in Kapitel 13, 12, 55, 57 dieselbe Aussage („Fehler am Feld“). 57-ui-und-architektur zeigt 12 Bilder, die zuvor in 01, 06, 07, 08, 30 stehen (Übersicht ist gewollt, kostet aber Ladezeit und Lesezeit).
Vorschlag: Regel „ein Bild je Aussage, höchstens zweimal“: `proto-divide-error` nur in 01, 07, 40, 60; `proto-rot13-result` nur in 01, 07, 20; `proto-coord-dmm` nur in 01, 23, 80. In 05, 09, 10, 12, 13, 55, 57 durch Diagramm oder Link ersetzen. Neue Bilder statt Wiederholung für fehlende Aussagen (C-11).

### C-09 · mittel · Unterschrift „Standardformat aus den Einstellungen“ widerspricht dem Einstellungsbild
Fundstelle: `01-rundgang.md:113`, `07-ui-tool-seite.md:269`, `08-ui-tabs-menue.md:521`, `80-spezial.md:185`, `30-zustand.md:756` (alle zu `proto-coord-dmm`); Bild `proto-settings` zeigt „Default coordinate format: **Decimal**“.
Befund: Das DMM-Bild kann nur zustande kommen, wenn der Nutzer DMM im Tool gewählt hat oder die Einstellung DMM war; die Unterschrift behauptet „Standardformat“. Leser sehen zwei Bilder, die sich widersprechen.
Vorschlag: `proto-settings` mit „DMM“ aufnehmen oder Unterschrift ändern: „Format DMM (im Tool gewählt); ohne Wahl gilt das Standardformat aus den Einstellungen“.

### C-10 · mittel · Gauß-Krüger-Bild unleserlich und ohne Aussage zum Speichern
Fundstelle: `assets/img/proto/proto-coord-gk.png`; `08-ui-tabs-menue.md:429`, `01-rundgang.md:113`, `23-coord-multitool.md:91`, `80-spezial.md:185`.
Befund: Die Felder East/North zeigen „3500000“ und „5500000“ abgeschnitten (Feldbreite); das Ergebnis `3500000.000000, 5500000.000000` ist gleich der Eingabe (Demo), der Leser kann Umrechnung nicht erkennen. 08:429 behauptet „Format und Untertyp werden gespeichert“, das Bild zeigt nur den Zustand, nicht das Speichern.
Vorschlag: mit sinnvollen Werten (GK3 mit 8 Ziffern) und auf breiterem Feld neu aufnehmen; Unterschrift in 08:429 ändern oder durch Tab-Neustart-Bildfolge (C-11) ersetzen.

### C-11 · mittel · Fehlende Bilder
14 Kapitel ohne `!shot` (nur Diagramme): 00, 02, 03, 15, 16, 58, 65, 70, 75, 85, 88, 90, 95, 96. Davon brauchen Bilder:
1. **`40-fehler.md` (Szenario 8):** Prototyp-Bild des globalen Fehlerdialogs („Unerwarteter Fehler“, Details, optionaler Bericht) fehlt; es gibt nur Feldfehler-Bilder. Neu: `proto-error-dialog` (Handy) nach absichtlich ausgelöstem Widget-Fehler (z. B. Debug-Knopf) mit Dialog und Knopf „Bericht senden (optional)“.
2. **`65-server.md`:** Anfrage/Antwort als Bild oder Terminal-Ausschnitt: `POST /tools/rot13` mit JSON-Body, Antwort 200, Fehlerfall 422 mit `error_divide_by_zero`; zusätzlich Swagger-/OpenAPI-Ansicht. Neu: `server-rot13-curl.png` (Terminal, dunkel/hell) und `server-openapi.png`.
3. **`35-navigation.md` (Szenario 9):** Deeplink fehlt als Bild. Das Zielbild `sheet-teilen-link-handy` (URL `…/tool/caesar?text=Hallo%20Welt`) liegt vor und ist unbenutzt in 35; ergänzen, plus Prototyp-Aufnahme „Browser-Adresszeile mit `#/tool/…`, Tool vorausgefüllt“.
4. **Szenario 7 (`30-zustand.md`):** `proto-tabs-page` zeigt zwei identische Zeilen „ROT-13“. Neu: zwei Tabs mit unterschiedlichem Inhalt („Hello“ / „World“) nebeneinander (expanded) und Zielbild `tabs-handy` (zeigt „Kopie“) als führendes Bild.
5. **`15-generator.md`, `90-build-pipeline.md`:** Terminal-Ausschnitt des Generators (`generiert: 11 Tools, … Texte in 2 Sprachen …`, Text steht schon in 15:102) und der Pipeline-Stufen als Bild nur falls gewünscht; Text genügt.
6. **`70-varianten.md`:** App-Name/Logo je Variante (Normal, Gold, Nightly) als Dreier-Bild des Launchers oder der Seitenleistenkopf mit Variantenname. Ohne Bild bleibt P1 abstrakt.
7. **Zustands-/Sequenzbilder:** Bei den 12 Zustandskapiteln stützen Diagramme; keine Lücke.

### C-12 · mittel · Spec-Themen ohne (ausreichende) Erklärung
Belege aus Abschnitt 2:
- **UI-Tests (UIX-TST-001–014):** 13 von 14 IDs nirgends genannt; `60-tests.md` enthält weder „UIX-TST“ noch „ToolTestCase“ noch „Screenshot“. Anforderung Q2 und Szenario 12 (UI-Test für ein Tool) sind in 20/60 nur über Widget-Test-Beispiele gedeckt. Vorschlag: Abschnitt „Testmatrix und Beispieldaten“ in 60 (ca. 40 Zeilen, ohne Wiederholung).
- **Bootstrap-Reihenfolge und Safe-Mode (ARC-017–020):** nur kurze Erwähnung; ein Sequenzdiagramm „App-Start“ in 10 oder 02 fehlt (HB-22 fordert Start-/Ablaufdiagramme).
- **Tool-eigene Einstellungen (TOOL-033), „Alle Daten löschen“ (STATE-021), Token-Klassen (STATE-027):** 0 Treffer für `settings.dart` bzw. „Alle Daten löschen“.
- **UIX-APP (12 von 22 IDs), UIX-SCR (8 von 12), UIX-KIT (6 von 15), CHK (17 von 41):** nicht einzeln genannt. Vorschlag: In den Kapitelköpfen („Verbindlich: …“) die IDs als Bereichsliste ergänzen, wo der Inhalt tatsächlich erklärt wird; sonst Lücke im Text schließen.
- **Z2 „Stand der Technik“:** `stand-der-technik.md` wird nicht verlinkt, Z2 hat 0 Verweise. Vorschlag: in `03-konzepte.md` und `00-einstieg.md` je eine Zeile.

### C-13 · niedrig · Link auf falsche Spec-Datei
Fundstelle: `30-zustand.md:187`: `[ARCH-005](../../spec/01-architektur.md)`; ARCH-005 steht in `spec/18-architekturqualitaet.md`.
Vorschlag: Ziel auf `18-architekturqualitaet.md` ändern. `check.py` um die Prüfung „ID steht in verlinkter Datei“ erweitern (Skript siehe Abschnitt 1, 1 117 Links in unter 10 s).

### C-14 · niedrig · Tabellenkopf „DELTA-036“
Fundstelle: `57-ui-und-architektur.md:430`: Kopfzelle `| DELTA-036 | Thema | UI-Regel … |` (erste Spalte).
Befund: Die Spezifikation endet bei DELTA-035; `DELTA-036` existiert nicht. Vermutlich Kopfzelle „ID“ falsch überschrieben.
Vorschlag: Kopfzelle zu „Delta-ID“ ändern.

### C-15 · niedrig · Diagrammname ohne Code-Entsprechung
Fundstelle: `05-ui-ueberblick.md:221` (`class FieldRenderer` mit `+buildField(ctx) Widget`).
Befund: Im Prototyp gibt es die Datei `field_renderer.dart` mit der Funktion `buildField`, keine Klasse `FieldRenderer`. AGENTS 7.4: Namen im Diagramm = Namen im Code.
Vorschlag: Knoten in `buildField (field_renderer.dart)` umbenennen.

### C-16 · niedrig · „1,5“ statt „1.5“
Fundstelle: `01-rundgang.md:105` („Position 1,5 ergibt den Fehler am Feld“). Alle anderen Kapitel und das Bild zeigen „1.5“.
Vorschlag: „1.5“ verwenden.

### C-17 · niedrig · Unterschrift nennt „Berechnen-Knopf“, Bild zeigt „Run“
Fundstelle: `55-ui.md:399` (Bild `proto-rot13-result`, englische Aufnahme: „Run“; das deutsche Bild zeigt „Berechnen“).
Vorschlag: „Run-Knopf“ schreiben (wie 05:172).

### C-18 · niedrig · Zahlenfolgen-Bilder: Zählung und sichtbare Eingabefelder
Fundstelle: `21-familien.md:410`, `01-rundgang.md:105` (`proto-sequence-find`), `proto-family-result`.
Befund: Das Bild zeigt für „11“ das Ergebnis „4“; wer die 5. Primzahl erwartet, hält es für einen Fehler (Zählung ab 0). In beiden Modi sind beide Felder („Position (n)“ und „Value to find“) sichtbar, das jeweils nicht benötigte trägt den Wert 0. Ob das gewollt ist, sagt der Text nicht (Text in 21 nicht vollständig gelesen, **unverifiziert**).
Vorschlag: Unterschrift „Position 4 (Zählung ab 0)“ und Satz zum Verhalten des nicht benutzten Feldes.

### C-19 · niedrig · Kopfzeile „GC Wizard Prot…“ in allen Tool-Aufnahmen
Fundstelle: alle Handy-Aufnahmen von Tool-Seiten (`proto-rot13-result` u. a.).
Befund: Der Kopf zeigt den abgeschnittenen App-Titel statt des Toolnamens. Das Handbuch beschreibt den Kopf in 01:20 und 08:22 ohne diesen Hinweis; Zielbild zeigt den Toolnamen.
Vorschlag: Hinweis „im Prototyp steht der App-Titel, das Zielbild zeigt den Toolnamen“ in 01 oder 08 ergänzen oder Prototyp-Kopf korrigieren und neu aufnehmen.

### C-20 · niedrig · Sprachmischung in Bildern
Fundstelle: `proto-start-de`, `proto-nav-tools`.
Befund: Deutsche Aufnahme zeigt Kategorien „crypto“, „math“, „science“ weiter englisch; Werkzeugname „Multitool“ (de) vs. „Multi tool“ (en). Unterschrift 01:47 „Dieselbe Startseite mit deutschen Texten“ suggeriert Vollständigkeit.
Vorschlag: Unterschrift „Texte deutsch; Kategorienamen sind noch Schlüssel“ oder Prototyp-Texte ergänzen.

### C-21 · niedrig · Dasselbe Baustein-Bild für verschiedene Aussagen
Fundstelle: `56-objektkatalog.md:755, 777, 807` (`gcwerrorview-1`) und `56:486, 1812` (`gcwcoordinateinput-1`).
Vorschlag: Zweitverwendung durch Textverweis ersetzen (siehe C-02).

### C-22 · niedrig · Formale Abweichung vom Vorbild (nicht verifiziert)
Fundstelle: `html/*.html` im Vergleich zu `ui/doc/handbuch/*.html`.
Befund: Das Vorbild enthält in der Stichprobe eine Suche und mehr Inhaltsverzeichnis-Elemente. Ob beides im Vorbild tatsächlich funktioniert, wurde nicht geprüft (kein Browser).
Vorschlag: im Browser vergleichen; falls vorhanden, Suche und Seiten-TOC aus Vorbild-`handbuch.js` übernehmen.

### C-23 · niedrig · Gleiches Datum in allen Köpfen
Fundstelle: Zeile 3 aller 39 Quellen: `Datum: 2026-12-02`.
Befund: Datum hilft nicht, veraltete Kapitel zu erkennen (siehe C-05, C-01).
Vorschlag: Datum nur bei inhaltlicher Änderung anheben oder aus dem letzten Git-Datum erzeugen.

### C-24 · niedrig · Neue Pflicht ohne Spec-Quelle
Fundstelle: `15-generator.md:469`: „Eine neue Datei im Generator **MUSS** dort eine Zeile bekommen.“
Befund: HB-04 verbietet neue Regeln; keine passende ID gefunden (Suche in `spec/*.md` nach dem Satz ohne Treffer).
Vorschlag: Satz als Hinweis formulieren („Trage …“) oder Regel in `spec/02-tool.md` (TOOL-031) ergänzen und verlinken.

### C-25 · niedrig · Länge und Gliederung einzelner Kapitel
Fundstelle: größte Kapitel: `56` 1 897, `96` 1 624, `55` 983, `20` 970, `30` 871, `40` 830, `13` 826 Zeilen; Gesamtumfang 22 398 Zeilen.
Befund: HB-05 erlaubt Länge; jedoch sind `55-ui.md` und `56-objektkatalog.md` überlappend (Renderer-Switch, Bausteine) und `57-ui-und-architektur.md` (470 Zeilen) wiederholt 12 Bilder und die Zuordnung aus 05/55 als „Wer regelt was“. Nach C-02/C-06/C-08 wären ca. 2 500–3 000 Zeilen einzusparen, ohne Inhalt zu verlieren.
Vorschlag: 57 auf die Tabelle „Zuständigkeit UI-Quelle ↔ Architektur“ + Verweise (ca. 150 Zeilen) reduzieren; 55 als Besitzer des Renderer-`switch` festlegen, 05/13 verweisen nur.

## 6. Zählung

| Schwere | Anzahl | IDs |
|---|---|---|
| kritisch | 0 | – |
| hoch | 3 | C-01, C-02, C-03 |
| mittel | 9 | C-04, C-05, C-06, C-07, C-08, C-09, C-10, C-11, C-12 |
| niedrig | 13 | C-13 bis C-25 |
| **gesamt** | **25** | |

## 7. Positiv (Belege)
- Spec-Verlinkung: 1 116 von 1 117 Links korrekt (Datei und ID).
- Keine Aussage gefunden, die der Spezifikation widerspricht; Prototyp-Abweichungen sind markiert.
- Code-Ausschnitte: Stichprobe (5 nachgelesen, u. a. `coords_types.dart`, `history.dart`, `gcw_result.dart`) zeigt gekürzte, aber sachlich richtige Ausschnitte; Abweichung nur bei `history.dart` (vereinfachte Doppelte-ID-Behandlung `previous.where(id != entry.id)` fehlt im Ausschnitt `07-ui-tool-seite.md:582`, gekennzeichnet als „Ausschnitt“).
- 125 Diagramme mit Unterschrift, alle ≤ 15 Knoten, Sequenz-, Klassen-, Zustandsdiagramme vorhanden.
- Lesepfade nach Rolle, Glossar mit 107 Einträgen, zentrale Konzepttabelle, HowTos mit Dateiliste.
