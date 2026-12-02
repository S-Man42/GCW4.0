# Mit AI arbeiten

Die Spezifikation ist so geschrieben, dass eine AI danach programmieren kann. Gute Ergebnisse hängen davon ab, dass die AI die richtigen Dokumente bekommt, eine klar begrenzte Aufgabe hat und an prüfbaren Kennungen gemessen wird. Diese Seite zeigt, wie man das macht.

> **Achtung:** Der Prototyp ist auch für die AI führend: https://s-man42.de/gcwizard/ui/prototyp/gcw-paper-prototype.html. Gib ihr den Link oder die Datei `ui/prototyp/gcw-paper-prototype.html` mit, sobald es um Aussehen oder Verhalten geht.

## 1. Was die AI immer bekommt

| Datei | Warum |
|---|---|
| `ui/doc/spec/README.md` | Überblick, Kapitelkarte, Umsetzungsreihenfolge, Konventionen |
| `ui/doc/spec/ai/ENTSCHEIDUNGEN.md` | alle verbindlichen Entscheidungen auf einer Seite; gewinnt gegen jedes Kapitel |
| `ui/doc/spec/ai/ARBEITSREGELN.md` | was die AI darf und nicht darf (Sprache, Bausteine, Plattformregeln, Tests, Verbote) |
| `AGENTS.md` (Repository-Wurzel) | allgemeine Regeln für Agenten im Projekt |

Je nach Aufgabe kommt das **eine** betroffene Kapitel dazu, selten zwei. Ganze Ordner oder alle Kapitel auf einmal verschlechtern das Ergebnis, weil die AI dann Wichtiges übersieht.

| Aufgabe | Zusätzlich mitgeben |
|---|---|
| Baustein im `ui_kit` bauen | `04-ui-kit.md` (Abschnitt des Bausteins), `02-theme-schrift-sprache.md` |
| Bildschirm oder Seite bauen | `05-app-rahmen.md`, Prototyp |
| Framework-Teil (Feld, Modell, Host, Router) | `03-framework.md` |
| Speicher, Verlauf, Tabs, Migration | `06-zustand.md` |
| Fehlerbehandlung, Jobs | `07-fehler.md` |
| Web-Build, Links, Adapter | `08-web-und-plattform.md` |
| Tool migrieren | `09-tools.md`, bei Ausnahmen die Zeile aus `09a-ausnahmen.md`, Quellcode des Alt-Tools |
| Tests schreiben | `10-tests.md`, bei Ausnahmen `10a-test-rezepte.md` |

## 2. Wie eine gute Aufgabe aussieht

1. **Ein Ziel, klar begrenzt:** ein Baustein, ein Tool, eine Familie oder ein Abschnitt eines Kapitels.
2. **Abnahme über Kennungen:** "Erfüllt UI-120 bis UI-134; Tests T-UI-3 und UI-S1 bis UI-S5 grün."
3. **Prüfschritte nennen:** `dart format`, `flutter analyze`, `flutter test`, bei Bedarf `coverage_check.py`.
4. **Spike-Abhängigkeit klären:** Steht in der Anforderung `(Spike S<n>)`, sagen, ob der Spike erledigt ist. Sonst den Rückfall aus `ai/OFFEN.md` verlangen.
5. **Grenzen nennen:** welche Dateien geändert werden dürfen; keine Commits, keine Paketänderungen ohne Freigabe.

> **Tipp:** Bitte die AI zuerst um einen kurzen Plan (Dateien, Schnittstellen, Tests) und gib ihn frei. Bei mehr als drei Dateien spart das Nacharbeit.

### 2.1 Eine gute und eine schlechte Aufgabe

**Schlecht:**

```text
Bau das Caesar-Tool fertig und mach die Oberfläche schön. Wenn du dabei etwas
in den Bausteinen verbessern willst, tu das gern. Teste es auch irgendwie.
```

**Gut:**

```text
Aufgabe: Migriere das Tool "caesar" nach ui/doc/spec/09-tools.md (Standard-Tool).
Lies zuerst: README.md, ai/ENTSCHEIDUNGEN.md, ai/ARBEITSREGELN.md, 03-framework.md §2 bis §4,
09-tools.md §4 und §14. Altquelle (nur lesen): lib/tools/crypto_and_encodings/caesar/.
Felder: input (text), mode (choice: encrypt, decrypt), shift (integer 0..25, Standard 3).
Alte ID "Caesar_caesar" als Alias.
Abnahme: logic/caesar.dart ohne Flutter-Import, Unit-Test mit Vektoren ABC+3=DEF und
Hello, World!+3=Khoor, Zruog!; ToolDefinition mit FormBody; Texte nur in app_en.arb;
caesar_gui_test.dart mit toolGuiSuite (Änderung, beide Modi, min und max der Verschiebung,
leere Eingabe); dart run tool/gen_tool_entries.dart; flutter analyze ohne Befund; flutter test grün.
Erlaubt: lib/tools/cryptography/caesar/**, app_en.arb, test/tools/cryptography/caesar*, tool_entries.g.dart (erzeugt).
Verboten: core/, ui_kit/, app/, platform/, pubspec.yaml, Commits.
Vorgehen: erst Plan (Dateien, Felder, Testfälle), nach Freigabe umsetzen, am Ende Ausgabe von analyze und test berichten.
```

Warum die zweite Aufgabe funktioniert und die erste nicht:

| Kriterium | Schlecht | Gut |
|---|---|---|
| Ziel | "fertig und schön" ist nicht prüfbar | ein Tool, genau benannt, mit ID und Alias |
| Quellen | keine, die AI rät | feste Kapitel und die Altquelle |
| Umfang | "in den Bausteinen verbessern" erlaubt Änderungen in `ui_kit/` (ARC-71) | Ordner erlaubt und verboten ausdrücklich genannt |
| Abnahme | "irgendwie testen" | Testvektoren, Fälle, Befehle, erwartetes Ergebnis |
| Entscheidungen | die AI darf Regeln selbst auslegen | Entscheidungen und Arbeitsregeln sind Pflichtlektüre |
| Kontrolle | kein Plan, keine Berichtspflicht | Plan vor Umsetzung, Ausgabe der Prüfbefehle am Ende |

## 3. Vorlagen

```text
Aufgabe: Baue den Baustein GcwChoice nach ui/doc/spec/04-ui-kit.md (Abschnitt GcwChoice).
Lies zuerst: README.md, ai/ENTSCHEIDUNGEN.md, ai/ARBEITSREGELN.md, 02-theme-schrift-sprache.md §1–§3.
Referenz für Aussehen: Prototyp (Segmente .seg, Auswahlfeld .pick).
Abnahme: alle UI-Anforderungen des Abschnitts; Standardprüfung UI-S1 bis UI-S5 (360 dp, Schrift Groß, Faktor 3.0, Hell/Dunkel, Tippziel 48 dp); Widget-Tests nach 10-tests.md §10.
Erlaubt: lib/ui_kit/input/gcw_choice.dart, test/ui_kit/input/. Kein neues Paket.
Vorgehen: erst Plan, dann Umsetzung, dann flutter analyze und flutter test; Ergebnis mit Testausgabe berichten.
```

```text
Aufgabe: Migriere das Tool "atbash" nach ui/doc/spec/09-tools.md.
Lies zuerst: README.md, ai/ENTSCHEIDUNGEN.md, ai/ARBEITSREGELN.md, 03-framework.md, 09-tools.md (Standard-Schema, Migrationsschritte).
Alte Quelle: lib/tools/crypto_and_encodings/atbash/ (nur lesen).
Abnahme: Logik rein Dart mit Unit-Tests; ToolDefinition mit FormBody; Texte in app_en.arb; GUI-Test mit toolGuiSuite (≥1 Fall, Fehlerfall, Leerfall, 10-tests.md §5); Eintrag erzeugt durch tool/gen_tool_entries.dart; coverage_check.py grün.
```

```text
Aufgabe: Migriere das Ausnahme-Tool "<id>".
Lies zuerst: README.md, ai/ENTSCHEIDUNGEN.md, ai/ARBEITSREGELN.md, die Zeile "<id>" in 09a-ausnahmen.md, das Rezept in 10a-test-rezepte.md, die Bausteine aus 04-ui-kit.md, die die Zeile nennt.
Lies den Altcode vollständig, bevor du planst. Weicht er von der Zeile in 09a ab: stopp, melde die Abweichung, warte.
Abnahme: Lösung wie in 09a; Rezepttest; Web-Verhalten wie in 09a angegeben.
```

```text
Aufgabe: Schreibe die Konzepttests für Tabs (T-TAB-1 bis T-TAB-19) nach 10-tests.md §9.1.
Lies zuerst: README.md, ai/ENTSCHEIDUNGEN.md (D16), 06-zustand.md §9, 05-app-rahmen.md §7, 10-tests.md §4 und §9.1.
Tests suchen Elemente nur über Schlüssel (tab_card:<tabId>, tab_close:<tabId>, tabs_close_all …), nie über Text.
```

```text
Aufgabe: Baue die Seite "Tabs" nach ui/doc/spec/05-app-rahmen.md §7 (APP-148 bis APP-153).
Lies zuerst: README.md, ai/ENTSCHEIDUNGEN.md (D16), ai/ARBEITSREGELN.md, 05-app-rahmen.md §7 und §8.4,
06-zustand.md §9, 04-ui-kit.md Abschnitte GcwSessionCard, GcwTileGrid, GcwButton, GcwNotice.
Referenz für Aussehen: Prototyp, Bilder tabs-handy.png und tabs-leer-handy.png (ui/doc/handbuch/src/img/screens/).
Baue nur die Seite und ihre Anbindung an TabsController; keine neuen Bausteine, keine Änderung am Controller.
Abnahme: Karten über GcwSessionCard mit tabId (Schlüssel setzt der Baustein); Knopf mit Schlüssel tabs_close_all;
Leerzustand "Keine offenen Tools." mit Knopf "Zu den Tools"; Zähler = TabsController.count.
Tests: Seitentest test/app/pages/tabs_page_test.dart, Konzepttests T-TAB-8 und T-TAB-19 (nur Schlüssel, nie Text).
Prüfschritte: dart format, flutter analyze, flutter test test/app/pages/ und test/app/.
Erlaubt: lib/app/pages/tabs_page.dart, test/app/pages/tabs_page_test.dart. Kein neues Paket.
Vorgehen: erst Plan, dann Umsetzung; Abweichungen vom Prototyp melden, nicht selbst entscheiden.
```

```text
Aufgabe: Erweitere den Generator tool/gen_families.dart um die Prüfung "Parameterwert fehlt".
Lies zuerst: README.md, ai/ENTSCHEIDUNGEN.md, ai/ARBEITSREGELN.md, 09-tools.md §5 und §13,
09b-familien-und-gruppen.md §2, 03-framework.md §7.1 (FW-93 bis FW-98).
Verhalten: Hat eine Zeile in tools/family_members.csv keinen Parametersatz, bricht der Generator mit
Exit-Code 1 ab und nennt die new_id. Bereits gültige Zeilen erzeugen dieselbe Ausgabe wie vorher
(byte-identisch in lib/tools/generated/families.g.dart).
Abnahme: Lauf mit einer Beispiel-CSV ohne Parametersatz (erwartet Exit 1 und die ID in der Meldung)
und mit der echten CSV (erwartet unveränderte Ausgabe, git diff auf families.g.dart leer); dart analyze für tool/ ohne Befund.
Erlaubt: tool/gen_families.dart und Beispiel-CSV unter tool/fixtures/. Nicht: erzeugte *.g.dart von Hand ändern,
die echten CSV-Dateien ändern, andere Generatoren.
Vorgehen: erst Plan, dann Umsetzung; zeige die Befehlsausgabe beider Läufe.
```

```text
Aufgabe: Pflege die Spezifikation: Ergänze in 03-framework.md §9 die Regel zu <Thema>.
Lies zuerst: README.md, ai/ENTSCHEIDUNGEN.md, ai/ARBEITSREGELN.md §4, ai/KAPITELVORLAGE.md, 03-framework.md §9.
Format: Anforderung mit Kennung (nächste freie FW-Nummer), knapp, ohne Historie; Optionen und Sonderfälle ausdrücklich;
Abnahme am Ende des Kapitels ergänzen.
Folgearbeit: Ist eine Entscheidung betroffen, zuerst ai/ENTSCHEIDUNGEN.md ändern (neue Kennung), dann alle Kapitel.
Unsichere Annahmen gehören nach ai/OFFEN.md, im Kapitel steht nur der Verweis.
Prüfschritte: python ui\doc\spec\tools\spec_check.py und python ui\doc\spec\tools\coverage_check.py, beide Exit 0.
Erlaubt: ui/doc/spec/03-framework.md, ui/doc/spec/ai/*. Danach melden, welche Handbuch-Seiten nachzuziehen sind
(Seiten ändern erst nach Freigabe).
```

## 4. Ergebnisse prüfen

| Prüfung | Woran man es sieht |
|---|---|
| Regeln eingehalten | `flutter analyze` ohne Befund; Architekturtests grün (keine Plattformabfrage außerhalb `lib/platform/`, kein `style:` ohne `// GCW-STYLE`) |
| Verhalten | Tests der genannten Kennungen laufen; Überlaufprüfung bei 360 dp × Faktor 3.0 grün |
| Aussehen | Vergleich mit dem Prototyp in Hell und Dunkel |
| Bestand | `python ui\doc\spec\tools\coverage_check.py` meldet Exit 0 |
| Spezifikation | Erfindet die AI neue Namen oder Regeln, gehört das erst nach `ai/ENTSCHEIDUNGEN.md` oder ins Kapitel; sonst zurückweisen |

### 4.1 Checkliste zur Prüfung des AI-Ergebnisses

Diese Liste geht der Reviewer Punkt für Punkt durch, bevor er ein Ergebnis annimmt. Nicht bestandene Punkte gehen mit Nummer zurück an die AI.

| # | Frage | So prüfst du es | Nachlesen |
|---|---|---|---|
| 1 | Hat die AI nur erlaubte Dateien geändert? | `git status` und `git diff --stat`; nichts in `core/`, `ui_kit/`, `app/`, `platform/`, `pubspec.yaml` bei einem Tool-Auftrag | [Tools bauen](60-tools-bauen.md#2-schritt-fur-schritt) |
| 2 | Laufen Format, Analyse und Tests? | `dart format --output=none --set-exit-if-changed lib test -l 120`, `flutter analyze`, `flutter test` selbst ausführen, nicht nur den Bericht lesen | [Befehle](70-testen.md#2-befehle) |
| 3 | Stehen Tests für die genannten Kennungen da? | Testnamen beginnen mit der Kennung (`T-TAB-8 …`); Mindestfälle der Suite vorhanden | [Testfälle deklarieren](70-testen.md#4-testfalle-deklarieren) |
| 4 | Stammen die Erwartungswerte aus einer Referenz? | Werte im Test mit dem Logiktest und der Referenz vergleichen, nicht mit der App-Ausgabe | [Falsch und richtig](70-testen.md#101-falsch-und-richtig) |
| 5 | Hat die Logik keinen Flutter-Import und keine UI-Texte? | `grep -r "package:flutter" lib/tools/<kategorie>/<tool>/logic/` liefert nichts | [Tools bauen](60-tools-bauen.md#21-durchgehendes-beispiel-caesar-chiffre) |
| 6 | Nutzt die View nur Bausteine aus dem Katalog? | keine `TextField`, `DropdownButton`, `showDialog`, `SnackBar`, `Navigator.push`; keine festen Maße; kein `style:` ohne `// GCW-STYLE:` | [Objektkatalog](40-objektkatalog.md) |
| 7 | Sind Feld-IDs stabil und Aliase gesetzt? | Feld-IDs gegen die Altquelle und `tools/id_map.csv` halten; `aliases` enthalten die alte ID | [ToolField](12-tool-modell.md#toolfield), [ToolDefinition](12-tool-modell.md#tooldefinition) |
| 8 | Sind Texte nur in `app_en.arb` neu? | `git diff` zeigt keine Änderung an `app_de.arb` & Co.; Schlüssel heißen `tool<Id>…` | [Sprachen und Texte](11-konzepte-rahmen.md#11-sprachen-und-texte) |
| 9 | Ist die erzeugte Datei unverändert von Hand? | `tool_entries.g.dart` und andere `*.g.dart` nur durch den Generator geändert (Generator erneut laufen lassen, Diff leer) | [Tools bauen](60-tools-bauen.md#2-schritt-fur-schritt) |
| 10 | Sieht es aus wie der Prototyp? | Bild neben den Prototyp legen, Hell und Dunkel, 360 dp und breit | [Bildschirme](50-bildschirme.md) |
| 11 | Hat die AI Regeln oder Namen erfunden? | Neue Begriffe, Parameter, Entscheidungen gegen `ENTSCHEIDUNGEN.md` und das Kapitel prüfen; sonst zurückweisen | [Das Tool-Modell](12-tool-modell.md) |
| 12 | Hat die AI bei Ausnahmen die Altquelle gelesen? | Bericht nennt die gelesene Quelle und Abweichungen von der Zeile in `09a-ausnahmen.md` | [Ausnahme-Tools](60-tools-bauen.md#8-ausnahme-tools) |
| 13 | Ist das Ergebnis klein genug? | Diff lässt sich in einer Sitzung lesen; Umbauten außerhalb der Aufgabe sind zurückgenommen | [Eine gute Aufgabe](#21-eine-gute-und-eine-schlechte-aufgabe) |
| 14 | Wurde das Handbuch nachgezogen, wenn sich Konzepte oder Bausteine ändern? | Seiten und Bilder neu gebaut, `build_handbook.py` meldet 0 kaputte Links | [Spezifikation pflegen](#5-spezifikation-pflegen-lassen) |

> **Achtung:** Die AI darf Entscheidungen aus `ai/ENTSCHEIDUNGEN.md` nicht eigenmächtig ändern. Schlägt sie eine Änderung vor, entscheidet der Maintainer; danach werden Entscheidungsliste, Kapitel und dieses Handbuch angepasst.

## 5. Spezifikation pflegen lassen

Die AI kann auch die Spezifikation fortschreiben. Dann gilt `ai/KAPITELVORLAGE.md`: Anforderungen mit Kennung, knapp, ohne Historie, Optionen und Sonderfälle ausdrücklich, Abnahme am Ende. Nach jeder Änderung laufen `spec_check.py` und `coverage_check.py`. Ändern sich Konzepte, Bausteine, Farben oder Formen, wird auch das Handbuch nachgezogen (Bilder: `render_widget_images.py`, `render_screen_images.py`; Seiten: `build_handbook.py`).
