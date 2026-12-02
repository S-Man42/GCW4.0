# Anforderungen an das Begleithandbuch
Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Vorschlag · Datum: 2026-12-02 · Betrifft: alle (AGENTS.md 7.3, 7.4)

Festgehalten nach der Rückmeldung des Maintainers zu Review R4. Jede Anforderung hat eine ID, damit
Reviews darauf verweisen können. Die **Spezifikation** bleibt knapp, präzise und vollständig; das
**Handbuch** darf und soll ausführlich sein.

## 1. Zielgruppe und Ton

| ID | Anforderung |
|---|---|
| HB-01 | Zielgruppe sind auch **Programmiereinsteiger**. Jedes Kapitel erklärt in ganzen, zusammenhängenden Sätzen, *was* ein Konzept ist, *warum* es so gebaut ist und *was genau zu tun ist*. Stichpunktlisten ergänzen den Text, ersetzen ihn nicht. |
| HB-02 | So ausführlich wie nötig, ohne Füllsätze: Jeder Absatz beantwortet eine Frage, die ein Einsteiger hätte. Wiederholungen nur als Verweis. |
| HB-03 | Fachbegriffe (Dart, Flutter, Architektur) werden beim ersten Auftreten erklärt oder auf Glossar/Referenz verlinkt. |
| HB-05 | Es gibt **keine Längenbegrenzung** für Kapitel oder Abschnitte. Eine Erklärung ist so lang, wie das Konzept es verlangt. Ein ausführlicher Text, der ein Konzept verständlich erklärt, hat Vorrang vor einer knappen Stichwortsammlung. Unnötiger Text bleibt verboten (HB-02); komplexe Konzepte dürfen und sollen entsprechend lang erklärt werden. |
| HB-04 | Das Handbuch enthält **keine neuen Regeln**. Pflichten verweisen auf Spezifikations-IDs (`TOOL-024` …) mit Link; bei Widerspruch gilt die Spezifikation. |

## 2. Inhalt und Abdeckung

| ID | Anforderung |
|---|---|
| HB-10 | Eine **zentrale Konzepttabelle** (Kapitel 03) listet alle Konzepte (Architektur und UI/UX) mit Kurzbeschreibung, Handbuchkapitel, Spezifikations-IDs, UI-Spezifikation/UI-Handbuch, Prototyp-Datei und Anforderungs-IDs – jeweils verlinkt. |
| HB-11 | Das Handbuch deckt die **UI/UX-Spezifikation** (`refactoring/ui/doc/spec/`) und das **UI-Handbuch** ab: Willkommen/Profile, Startseite, Suche, Werkzeuglisten, Favoriten, Tool-Seite mit Aktionsleiste, Verlauf, Zwischenablage, Teilen/QR, Sichern/Laden, Tabs, Menü, Einstellungen, Capabilities, Design-Tokens, Typografie, Fensterklassen, Objektkatalog/Bausteine, Fehler-UI, UI-Tests. Für jedes Thema: was die Nutzerin sieht, wie es architektonisch umgesetzt wird, was der Prototyp zeigt, wo die UI-Quelle steht. |
| HB-12 | Jedes Architekturkonzept hat: Erklärung, mindestens ein **Diagramm**, ein **Codebeispiel** aus dem Prototyp (mit Dateipfad) und eine Anleitung „so setzt du es um“. |
| HB-13 | Die HowTos (neues Tool, Familie/Zahlenfolge, Symboltabelle, Koordinatenformat, Multitool, Einheit, Konstante, Alphabet, Fehler melden, UI-Test) sind Schritt-für-Schritt-Anleitungen mit vollständigem Code und der Liste der angefassten Dateien. |
| HB-14 | Die **Dart-/Flutter-Referenz** erklärt jedes verwendete Schlüsselwort und Konzept mit Zweck („wozu ist das gut?“) in 2–4 Sätzen und vergleicht Alternativen (z. B. Konstruktor vs. benannter vs. `const` vs. `factory` vs. Builder; `final` vs. `const`; `sealed` vs. `abstract` vs. `interface`; `ChangeNotifier` vs. `ValueNotifier` vs. `InheritedWidget`). |
| HB-15 | Anforderungs-IDs (T1 … P5) werden auf [`anforderungen.md`](../anforderungen.md) verlinkt. |

## 3. Bilder und Diagramme

| ID | Anforderung |
|---|---|
| HB-20 | Screenshots stammen aus dem laufenden Prototyp, je **hell und dunkel**, und passen inhaltlich zum Text (das Bild zeigt genau das Erklärte). Bilder sind anklickbar (Lightbox). |
| HB-21 | Diagramme sind **Mermaid**, eine Aussage pro Diagramm, höchstens ca. 15 Knoten; breite Abläufe als `flowchart TB`. In der Lightbox füllen sie den Bildschirm (nicht winzig). |
| HB-22 | Viele Diagramme sind erwünscht: Schichten, Klassen, Sequenzen (Tool öffnen, Wert prüfen, Fehler, Deeplink, Tab-Wechsel, REST), Zustände (Tab-Lebenszyklus), Abläufe (Generator). |

## 4. Code

| ID | Anforderung |
|---|---|
| HB-30 | Code steht in Blöcken mit Sprachangabe (`dart`, `powershell`, `json`, `yaml`) und **Syntax-Highlighting**. |
| HB-31 | Codebeispiele sind aus dem Prototyp kopiert oder an ihm geprüft (gleiche Namen wie im Code); jedes nennt seine Datei. |
| HB-32 | Wo sinnvoll: „richtig / falsch“-Paare, die typische Einsteigerfehler zeigen. |

## 5. Technik und Prüfung

| ID | Anforderung |
|---|---|
| HB-40 | Quellen in `handbuch/src/*.md`, Reihenfolge in `nav.json`, Bau mit `python handbuch/tool/build.py`, Prüfung mit `python handbuch/tool/check.py` (Fences, Links, Struktur). |
| HB-41 | Offline lesbar, relative Links; das UI-Handbuch ist unter `html/ui/` eingebettet und wird verlinkt statt kopiert. |
