# 00 · Einstieg: Wie dieses Handbuch funktioniert
Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Entwurf (Neubau nach Review R4) · Datum: 2026-12-02 · Betrifft: alle
Verbindlich: [`spec/README.md`](../../spec/README.md) (Landkarte), [ADR-0035](../../adr/ADR-0035-handbuch-technik.md) (Handbuch-Technik), [Anforderungen an das Handbuch](../anforderungen-handbuch.md) (HB-01 bis HB-41)

Dieses Kapitel erklärt, wie die Dokumente zur Architektur von GC Wizard 4.0 zusammenhängen, in welcher
Reihenfolge du sie je nach Rolle liest und wie du den Prototyp startest, damit du jede Aussage des
Handbuchs am laufenden Programm nachvollziehen kannst. Danach weißt du, welches Dokument du für welche
Frage öffnest, und hast den Prototyp im Browser oder auf einem Android-Gerät laufen.

## 1. Worum es bei GC Wizard 4.0 geht

GC Wizard ist eine Sammlung von rund 800 Werkzeugen für Rätsel und Caches, geschrieben in Flutter (dem
UI-Toolkit von Google) und Dart (der Programmiersprache dahinter). Im heutigen Projekt ist jedes neue Werkzeug
mit Änderungen an vielen zentralen Stellen verbunden: Eine Registry-Datei mit über 5000 Zeilen kennt alle
Tools, Texte und Suchbegriffe liegen in eigenen Dateien. Die Maintainer wollen für Version 4.0 eine
Architektur, in der ein neues Tool **ein Ordner** ist, in der dieselbe Logik als App und als Server läuft und
in der die Oberfläche auf einem Handy und im Browser gleich funktioniert.

Dieses Handbuch beschreibt die Antwort darauf: Es erklärt die Architektur Schritt für Schritt und
verweist für jede verbindliche Aussage auf die Spezifikation. Die Architektur ist als **lauffähiger
Prototyp** umgesetzt, damit du sie nicht nur lesen, sondern ausprobieren kannst.

> Der Prototyp ist Anschauungsmaterial und **nicht** für das Repository bestimmt. Er liegt unter
> `refactoring/arc/prototype/` und gehört vor jedem Commit ausgeschlossen (z. B. über `.git/info/exclude`).

## 2. Die Dokumente und ihre Rollen

Es gibt mehrere Dokumente, weil sie verschiedene Fragen beantworten. Wer Aussagen mischt, bekommt
Widersprüche. Darum hat jedes Dokument eine klare Rolle und eine klare Rangfolge.

| Dokument | Frage, die es beantwortet | Ton und Umfang | Liegt in |
|---|---|---|---|
| **Spezifikation** | Was **gilt**? Regeln mit IDs wie `TOOL-043`, mit MUSS / DARF NICHT / SOLL und einem Prüfweg | knapp, ohne Erklärung | [`spec/`](../../spec/README.md) |
| **Handbuch** (dieses Dokument) | **Warum** ist es so, und **wie** setze ich es um? Erklärung, Diagramme, Beispiele, Anleitungen | ausführlich, für Einsteiger | `handbuch/src/` (Quelle), `handbuch/html/` (gebaut) |
| **ADR** (Architecture Decision Record) | Warum wurde **diese** Option gewählt und welche wurden verworfen? | eine bis zwei Seiten je Entscheidung | [`adr/`](../../adr/README.md) |
| **Zielbild** | Wie sieht die fertige Architektur als Ganzes aus? | Überblick mit Diagrammen | [`zielbild.md`](../../zielbild.md) |
| **Anforderungen** | Welche Forderung der Maintainer (T1 … P6) wird wo erfüllt? | Tabelle zur Rückverfolgung | [`anforderungen.md`](../../anforderungen.md) |
| **UI-Spezifikation** | Was sieht und bedient die Nutzerin? Screens, Bausteine, Navigation | detaillierter Katalog | [`ui/doc/spec/`](../../../ui/doc/spec/README.md) |
| **UI-Handbuch** | Dasselbe, erklärt für Einsteiger | ausführlich | [`ui/00-start.html`](ui/00-start.html) (eingebettet) |
| **Papier-Prototyp (HTML)** | Wie fühlt sich die Oberfläche an? | klickbar, nur Ansicht | [`ui/prototyp/`](https://s-man42.de/gcwizard/ui/prototyp/gcw-paper-prototype.html) |
| **Lauffähiger Prototyp (Flutter)** | Wie sieht die **Architektur** als Code aus? | echter Code und Tests | [`prototype/`](../../prototype/README.md), Repository: [GitHub S-Man42/GCW4.0](https://github.com/S-Man42/GCW4.0) |

### 2.1 Wer hat das letzte Wort?

Zwei Regeln lösen fast alle Widersprüche:

1. **Für alles, was Nutzer sehen und bedienen, gilt die UI-Quelle** (`refactoring/ui/doc/`). Die
   Architektur passt sich der Oberfläche an, nicht umgekehrt.
2. **Für die technische Umsetzung gilt die Spezifikation.** Das Handbuch enthält **keine neuen Regeln**
   ([HB-04](../anforderungen-handbuch.md)). Widerspricht es der Spezifikation, hat die Spezifikation recht, und der
   Widerspruch ist ein Fehler im Handbuch, den du melden darfst.

Wo der Prototyp bewusst vom Zielbild abweicht, steht das im jeweiligen Fachkapitel unter „Wo Spezifikation
und Prototyp auseinanderlaufen“ und in [`prototype/README.md`](../../prototype/README.md).

### 2.2 Wie Regel-IDs aussehen

Eine Regel der Spezifikation hat eine **stabile ID**, zum Beispiel [`TOOL-043`](../../spec/02-tool.md). Im Handbuch
siehst du sie als Link in Klammern. Die Buchstaben nennen den Themenbereich (`TOOL`, `STATE`, `NAV`, `UI`,
`ERR`, `L10N`, `TEST`, `BUILD`, `DEP`, `COMP`, `EXT`, `JOB`, `CI`, `AI`, `ARCH`, `DELTA`; für Teil B `UIX-…`),
die Zahl ist fortlaufend. IDs werden nie umnummeriert. Eine entfallene Regel bleibt als
`ENTFALLEN (siehe …)` stehen, damit alte Verweise gültig bleiben. Die Landkarte mit allen Bereichen steht in
[`spec/README.md`](../../spec/README.md).

Die Anforderungen der Maintainer haben kurze IDs: **T** für Tool-Modell, **U** für UI und Zustand, **Q** für
Qualität, **P** für Plattform, **Z** für die übergreifenden Fragen. Du findest sie in
[`anforderungen.md`](../../anforderungen.md).

## 3. Wie das Handbuch aufgebaut ist

Die Kapitel haben Nummern. Die Nummern sind Gruppen, keine Seitenzahlen. Es ist normal, dass Nummern fehlen:
Sie bleiben frei, damit später Kapitel eingeschoben werden können, ohne Links zu ändern.

| Nummern | Inhalt | Kapitel |
|---|---|---|
| 00–03 | Einstieg, Rundgang, Prototyp von innen, Konzepttabelle | [00](00-einstieg.md), [02](02-rundgang.md), [03](03-prototyp.md), [01](01-konzepte.md) |
| 05–09 | Oberfläche und Bedienung (UI/UX) | [10](10-ui-ueberblick.md), [12](12-ui-start-listen.md), [13](13-ui-tool-seite.md), [15](15-ui-tabs-menue.md), [11](11-ui-design.md) |
| 10–16 | Architektur: Pakete, Tool-Modell, Felder, Generator, Qualität | [30](30-architektur.md), [31](31-tool-modell.md), [32](32-feldmodell.md), [33](33-generator.md), [70](70-architektur-qualitaet.md) |
| 20–24 | HowTos: neues Tool, Familien, Symboltabellen, Koordinaten, Einheiten | [50](50-neues-tool.md), [51](51-familien.md), [52](52-symboltabellen.md), [53](53-coord-multitool.md), [54](54-daten-erweiterungen.md) |
| 30–35 | Zustand, Navigation, Deeplinks | [40](40-zustand.md), [41](41-navigation.md) |
| 40–45 | Fehler und Jobs | [42](42-fehler.md), [43](43-jobs.md) |
| 50–58 | Texte, UI-Technik, Erweiterungspunkte | [44](44-i18n.md), [21](21-ui.md), [20](20-ui-und-architektur.md), [34](34-erweiterungen.md) |
| 60–90 | Tests, Server, Varianten, Abhängigkeiten, Spezialkomponenten, Migration, Agents, Pipeline | [60](60-tests.md), [61](61-server.md), [62](62-varianten.md), [64](64-abhaengigkeiten.md), [23](23-spezial.md), [71](71-migration.md), [72](72-ai.md), [63](63-build-pipeline.md) |
| 95–96 | Nachschlagen: Glossar, Dart- und Flutter-Referenz | [90](90-glossar.md), [91](91-dart-flutter-referenz.md) |

Jedes Fachkapitel hat denselben Aufbau: ein Kopf mit den verbindlichen Regeln, ein Absatz „Worum es geht
und was du danach kannst“, dann nummerierte Abschnitte mit Erklärung, Diagramm, Codebeispiel aus dem
Prototyp (mit Dateipfad) und einer Anleitung „So setzt du es um“. Am Ende stehen häufige Fehler und eine
Tabelle „Wo steht was“.

Drei Hilfen beim Lesen:

- **Konzepttabelle** ([Kapitel 01](01-konzepte.md)): Eine Zeile je Konzept mit Links auf Kapitel, Spezifikation, UI-Quelle,
  Prototyp-Datei und Anforderung. Sie ist der schnellste Weg von einem Stichwort zu allen Fundstellen.
- **Glossar** ([Kapitel 90](90-glossar.md)): Begriffe des Projekts, zum Beispiel „Codec“, „Familie“, „Port“.
- **Dart- und Flutter-Referenz** ([Kapitel 91](91-dart-flutter-referenz.md)): Jedes Schlüsselwort und jedes Konzept der
  Sprache, das im Prototyp vorkommt (`sealed`, `final`, `factory`, `switch`-Ausdruck, `Stream`, `ChangeNotifier` …),
  mit Zweck und Alternativen.

Bilder und Diagramme sind anklickbar und öffnen sich groß. Screenshots gibt es in einer hellen und einer
dunklen Fassung; welche du siehst, richtet sich nach dem Farbschema deines Browsers.

## 4. Lesepfade nach Rolle

Du musst das Handbuch nicht von vorn bis hinten lesen. Wähle den Pfad, der zu deiner Aufgabe passt.

### 4.1 Einsteiger (wenig Flutter-Erfahrung)

Du willst verstehen, was gebaut wird, bevor du Code liest.

1. Dieses Kapitel, dann [02 Rundgang](02-rundgang.md): Du siehst jeden Bildschirm des Prototyps und erfährst, welches Konzept dahintersteckt.
2. [30 Architektur](30-architektur.md): drei Pakete, eine Regel („Abhängigkeiten zeigen nach innen“).
3. [31 Tool-Modell](31-tool-modell.md) und [32 Feldmodell](32-feldmodell.md): Was ist ein Tool, wie werden Eingaben beschrieben?
4. [50 Neues Tool](50-neues-tool.md): Du baust ein Tool und startest es.
5. Bei jedem unbekannten Wort: [Glossar](90-glossar.md) und [Dart- und Flutter-Referenz](91-dart-flutter-referenz.md).

### 4.2 Tool-Autor (du schreibst Tools)

Du willst ein bestehendes Tool übertragen oder ein neues schreiben.

1. [50 Neues Tool](50-neues-tool.md) komplett. Die Checkliste in Abschnitt 16 ist dein Abschluss.
2. Je nach Art des Tools: [51 Familien](51-familien.md), [52 Symboltabellen](52-symboltabellen.md), [53 Koordinaten und Multitool](53-coord-multitool.md), [54 Einheiten, Konstanten, Alphabete](54-daten-erweiterungen.md), [43 Jobs](43-jobs.md).
3. [42 Fehler](42-fehler.md) und [44 Texte](44-i18n.md), weil jedes Tool Fehler meldet und Texte hat.
4. [60 Tests](60-tests.md) für Logik- und UI-Test.
5. Für den Umzug alter Tools: [71 Migration](71-migration.md).

### 4.3 UI-Entwickler (du baust Rahmen und Bausteine)

1. [10 UI/UX im Überblick](10-ui-ueberblick.md), danach [12](12-ui-start-listen.md), [13](13-ui-tool-seite.md), [15](15-ui-tabs-menue.md) und [11](11-ui-design.md).
2. [21 UI-Technik](21-ui.md) und [20 UI-Handbuch und Architektur](20-ui-und-architektur.md): Wo gilt die UI-Quelle, wo die Architektur?
3. [40 Zustand](40-zustand.md) und [41 Navigation](41-navigation.md).
4. Quellen: [UI-Spezifikation](../../../ui/doc/spec/README.md) und [UI-Handbuch](ui/00-start.html).

### 4.4 Maintainer (du prüfst und entscheidest)

1. [Zielbild](../../zielbild.md) und [`anforderungen.md`](../../anforderungen.md): Ist jede Forderung abgedeckt?
2. [01 Konzepttabelle](01-konzepte.md), dann [70 Architekturanalyse](70-architektur-qualitaet.md): Wo ist die Architektur streng, wo bewusst gelockert?
3. [64 Abhängigkeiten](64-abhaengigkeiten.md), [71 Migration](71-migration.md) und die [offenen Fragen](../../offene-fragen.md): Was kostet das Team langfristig?
4. Die [ADRs](../../adr/README.md) bei Zweifel am „Warum“.

### 4.5 AI-Agent

Ein Agent lädt nur, was er für die Aufgabe braucht, und hält sich an die Regeln.

1. [72 Arbeiten mit AI-Agents](72-ai.md) und die Spezifikation [`spec/16-ai.md`](../../spec/16-ai.md) (AI-001 bis AI-011).
2. Die Landkarte [`spec/README.md`](../../spec/README.md): sie sagt, welche Datei zu welcher Aufgabe gehört. Spezifikationsdateien sind klein und thematisch geschnitten.
3. Für ein neues Tool: [`spec/12-checklisten.md`](../../spec/12-checklisten.md) (Checkliste „Neues Tool“) und [`spec/02-tool.md`](../../spec/02-tool.md).
4. Das Handbuch liest der Agent nur zur Erklärung. Pflichten kommen aus der Spezifikation.

## 5. Den Prototyp starten

Der Prototyp ist ein Dart-**Workspace** mit drei Paketen (`gcw_core`, `gcw_app`, `gcw_server`). Ein Workspace
löst die Abhängigkeiten aller Pakete gemeinsam auf. Alle Befehle laufen in PowerShell unter Windows; unter
Linux und macOS nutzt du `sh tool/setup.sh` statt `./tool/setup.ps1`. Eine ausführliche Anleitung mit
Fehlerbildern steht in [`prototype/HOWTO.md`](../../prototype/HOWTO.md).

**Voraussetzung:** Flutter 3.50 oder neuer mit der zugehörigen Dart-Version (die Anleitung wurde mit
Flutter 3.50.0 und Dart 3.14.0 geprüft). Du prüfst deine Version mit `flutter --version`.

### 5.1 Einmal einrichten

```powershell
cd refactoring/arc/prototype
./tool/setup.ps1
```

Das Skript führt `flutter pub get` aus und startet danach den Generator
([`gen.dart`](../../prototype/packages/gcw_core/tool/gen.dart)). Der Generator schreibt die Dateien `*.g.dart`, die nicht
eingecheckt sind. **Nach jedem frischen Checkout** musst du das Skript einmal ausführen, sonst fehlen
`tool_summaries.g.dart`, `texts.g.dart` und andere Dateien, und nichts lässt sich übersetzen. Das Kapitel [33](33-generator.md)
erklärt den Generator, das Kapitel [63](63-build-pipeline.md) das Skript.

### 5.2 App im Browser (Web)

```powershell
cd refactoring/arc/prototype/packages/gcw_app
flutter run -d chrome
```

Der Browser öffnet die App. Mit `r` im Terminal lädst du Änderungen nach (Hot Reload), mit `q` beendest du den Lauf.
Unter 600 dp Fensterbreite siehst du die Handy-Ansicht mit unterer Leiste, breiter die Seitenleiste.
Du ziehst das Fenster schmaler und breiter und erlebst damit [Kapitel 10](10-ui-ueberblick.md).

### 5.3 App auf Android

```powershell
cd refactoring/arc/prototype/packages/gcw_app
flutter run --flavor normal -d emulator-5554
```

Der Flavor ist **Pflicht**, weil die App drei Build-Varianten kennt ([Kapitel 62](62-varianten.md)). Die Geräte-ID
`emulator-5554` ersetzt du durch die Ausgabe von `flutter devices`. In Android Studio öffnest du den Ordner
`packages/gcw_app` (nicht `packages` und nicht `prototype`). iOS ist im Prototyp **nicht geprüft**.

### 5.4 Server

```powershell
cd refactoring/arc/prototype
dart run packages/gcw_server/bin/server.dart
```

Der Server lauscht auf Port 8080 (`PORT` ändert das) und beantwortet REST-Aufrufe mit JSON. Beenden mit Strg+C.
Beispielaufrufe (mit PowerShell) stehen in [Kapitel 61](61-server.md).

### 5.5 Tests und Analyse

```powershell
cd refactoring/arc/prototype
dart test packages/gcw_core
dart test packages/gcw_server
flutter test packages/gcw_app
flutter analyze
```

Der Kern läuft mit reinem `dart test`, weil er kein Flutter braucht. Nur die App-Tests brauchen `flutter test`.
Alle Befehle der Pipeline stehen in [Kapitel 63](63-build-pipeline.md).

> Läuft etwas nicht, prüfe zuerst, ob `./tool/setup.ps1` gelaufen ist. Fehlende `*.g.dart`-Dateien sind
> die häufigste Ursache.

## 6. Das Handbuch selbst bauen und prüfen

Die Quellen dieses Handbuchs sind Markdown-Dateien in `refactoring/arc/handbuch/src/`. Die Reihenfolge steht in
`handbuch/nav.json`. Ein Python-Skript baut daraus die HTML-Seiten in `handbuch/html/`; ein zweites prüft
Codeblöcke, Links und Struktur ([HB-40](../anforderungen-handbuch.md)).

```powershell
python handbuch/tool/build.py
python handbuch/tool/check.py
```

Die gebauten Seiten sind **offline lesbar** (relative Links, [HB-41](../anforderungen-handbuch.md)). Du öffnest
`handbuch/html/index.html` im Browser. Das UI-Handbuch ist unter `html/ui/` eingebettet und wird verlinkt statt kopiert.
Im Quelltext gibt es besondere Schreibweisen für Bilder und Diagramme; sie stehen im Autoren-Brief (`refactoring/arc/handbuch/autoren-brief.md`, nur im Quelltext).

## 7. Nächste Schritte

- Du willst die Oberfläche sehen: [02 Rundgang](02-rundgang.md).
- Du willst wissen, was wo im Code liegt: [03 Der Prototyp von innen](03-prototyp.md).
- Du suchst ein Konzept: [01 Alle Konzepte auf einen Blick](01-konzepte.md).
- Du willst loslegen und ein Tool bauen: [50 Neues Tool](50-neues-tool.md).
