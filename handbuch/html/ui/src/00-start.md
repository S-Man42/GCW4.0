# GC Wizard: Handbuch zur Flutter-Neuentwicklung

Dieses Handbuch begleitet das Entwicklerteam beim Bau der neuen GC-Wizard-App. Es erklärt, **warum** etwas so gebaut ist, **wie** es funktioniert, **was** die Bausteine tun und **worauf** man achten muss. Vorkenntnisse über frühere Versionen sind nicht nötig. Die Texte sind Deutsch, die Codebeispiele samt Kommentaren Englisch, wie im Projekt.

<p><a class="big-link" href="https://s-man42.de/gcwizard/ui/prototyp/gcw-paper-prototype.html" target="_blank" rel="noopener">Prototyp öffnen (führend) ↗</a></p>

> **Achtung:** Der klickbare Prototyp ist **führend**. Bei jeder Frage zu Design, Farben, Formen, Bildschirmen und Verhalten gilt er. Dieses Handbuch und die Spezifikation beschreiben, wie man das Gezeigte baut. Sie ersetzen es nicht. Adresse: `https://s-man42.de/gcwizard/ui/prototyp/gcw-paper-prototype.html`

## 1. Was GC Wizard ist

GC Wizard ist ein Werkzeugkasten für Geocaching-Rätsel (Mystery-Caches). Man gibt einen Text, eine Zahl, ein Bild oder eine Koordinate ein und bekommt das Ergebnis sofort. Typische Aufgaben:

| Bereich | Beispiele |
|---|---|
| Verschlüsselungen und Codes | Caesar, ROT13, Vigenère, Morse, Braille, Basiskonvertierungen |
| Koordinaten | Formate umrechnen, Peilung, Entfernung, Karte, Variablenkoordinaten |
| Symboltabellen | Geheimschriften als Bildtabellen: Zeichen antippen oder Text umsetzen |
| Bilder und Dateien | Farbkorrektur, Hexdump, QR-Code, versteckte Daten |
| Wissenschaft und Technik, Spiele, Formelrechner | Periodensystem, Sudoku-Löser, Formeln mit Variablen |

Der Katalog umfasst heute 1057 Werkzeuge (Quelle: Spezifikation `09-tools.md`, TL-3). Die meisten sind einfach: eine bis drei Eingaben, ein Ergebnis. Genau darauf ist die Neuentwicklung ausgelegt.

## 2. Ziel der Neuentwicklung

| Ziel | Bedeutung für den Code | Nachlesen |
|---|---|---|
| Eine UI für Android, iOS und Web | Eine View je Tool. Nur der Rahmen entscheidet über Spalten und Navigation (Fensterbreite). | [Eine UI für App und Web](10-konzepte.md#1-eine-ui-fur-app-und-web) |
| Ein Tool beschreibt sich einmal | Felder stehen im Modell. Speichern, Verlauf, Teilen-Link, Tab-Kopie und Web-API entstehen daraus. | [Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) |
| Material 3 | Über `package:material_ui`. Farben und Formen kommen aus dem Prototyp. | [Design](20-design.md), [Flutter-Grundlagen](30-flutter-grundlagen.md#3-material-3-material_ui-theme) |
| Wenig Handarbeit bei 1000+ Werkzeugen | Familien, Auswahlgruppen und Symboltabellen sind Daten. Generatoren erzeugen Einträge, Listen und Texte. | [Registry, Familien, Gruppen](11-konzepte-rahmen.md#12-registry-familien-gruppen-symboltabellen) |
| Verlässlich | Erwartete Fehler sind typisiert (`Result`, `AppException`). Jede Eingabe, jedes Tool und jeder Baustein hat Tests, auch bei kleinem Fenster und großer Schrift. | [Fehlerbehandlung](11-konzepte-rahmen.md#8-fehlerbehandlung), [Testen](70-testen.md) |
| Web zuerst schlank | Beim Start laden nur Kern, Rahmen und Tool-Einträge. Jedes Tool lädt beim Öffnen nach. | [Lazy-Loading](10-konzepte.md#7-lazy-loading) |
| Bestandsnutzer bleiben | Gleiche Anwendungs-ID (Update). Alte Einstellungen, Favoriten und Verlauf werden umgewandelt. | [Speicherschicht und Migration](11-konzepte-rahmen.md#13-speicherschicht-repositories-und-scopes) |

Technische Eckdaten: Flutter 3.50, Dart 3.14, Ziele Android, iOS und Web (Wasm mit JS-Rückfall). Texte liegen in ARB-Dateien (Quelle Englisch, Übersetzung über Crowdin, siehe [Sprachen und Texte](11-konzepte-rahmen.md#11-sprachen-und-texte)). Schriften: Noto Sans (Oberfläche) und Courier Prime (Ergebnisse).

## 3. Prototyp, Spezifikation, Handbuch

Drei Dokumente ergänzen sich:

| Dokument | Aufgabe | Wann lesen |
|---|---|---|
| **Prototyp** (online, klickbar) | zeigt, wie alles aussieht und sich verhält | vor jeder Arbeit an Oberfläche |
| **Spezifikation** (Markdown, Ordner `spec`) | verbindliche Anforderungen mit Kennungen, Schnittstellen, Sonderfälle, Abnahme | beim Programmieren und beim Abnehmen |
| **Handbuch** (diese Seiten) | Konzepte, Bildschirme und Bausteine mit Bildern, Farben, Flutter-Grundlagen, Anleitungen | beim Einarbeiten und als Begleiter |

### Kennungen

Jede Anforderung der Spezifikation trägt eine Kennung `<Kürzel>-<Nummer>`, zum Beispiel `FW-112`. Tests tragen `T-<Kürzel>-<Nummer>`. So lässt sich eine Aussage eindeutig zitieren, einem Auftrag zuordnen und per Test belegen. In Commits, Reviews und Aufträgen an eine AI nennt man die Kennung statt einer Umschreibung.

| Kürzel | Kapitel der Spezifikation | Inhalt | Handbuchseite dazu |
|---|---|---|---|
| ARC | `01-architektur.md` | Plattform, Pakete, Ordner, Importregeln, Start, Befehle | [Referenz](90-referenz.md) |
| THM | `02-theme-schrift-sprache.md` | Farben, Formen, Schrift, Sprachen | [Design](20-design.md), [Sprachen und Texte](11-konzepte-rahmen.md#11-sprachen-und-texte) |
| FW | `03-framework.md` | Vertrag für Tools (Felder, Modell, Definition, Host, Link, Router) | [Das Tool-Modell im Detail](12-tool-modell.md) |
| UI | `04-ui-kit.md`, `04a-ui-kit-abloese.md` | alle `Gcw*`-Bausteine | [Objektkatalog](40-objektkatalog.md) |
| APP | `05-app-rahmen.md` | Navigation, Startseite, Suche, Listen, Tool-Seite, Tabs, Menüs | [Bildschirme](50-bildschirme.md) |
| ST | `06-zustand.md` | Speicher, Verlauf, Tabs, Zwischenablage, Migration, Sichern | [Lebenszyklus und Speichern](10-konzepte.md#3-lebenszyklus-und-speichern), [Speicherschicht](11-konzepte-rahmen.md#13-speicherschicht-repositories-und-scopes) |
| ERR | `07-fehler.md` | Fehlertypen, Anzeige, Jobs | [Fehlerbehandlung](11-konzepte-rahmen.md#8-fehlerbehandlung) |
| WEB | `08-web-und-plattform.md` | Teilen-Link, App Links, Web-Build, Adapter | [Teilen-Link](10-konzepte.md#6-teilen-link-und-deeplinks), [Eine UI für App und Web](10-konzepte.md#1-eine-ui-fur-app-und-web) |
| TL | `09-tools.md`, `09a-ausnahmen.md`, `09b-familien-und-gruppen.md` | Tool-Bestand, Familien, Gruppen, Ausnahmen | [Tools bauen](60-tools-bauen.md), [Ausnahme-Tools](61-ausnahmen-liste.md) |
| TST | `10-tests.md`, `10a-test-rezepte.md` | Testarten, Harnisch, Schema, Rezepte | [Testen](70-testen.md) |

Kürzere Verweise im Text lauten `(D18)` für eine Entscheidung (`ai/ENTSCHEIDUNGEN.md`) und `(Spike S5)` für eine Annahme, die beim Projektstart geprüft wird.

## 4. Wie das Handbuch aufgebaut ist

Das Handbuch geht vom Überblick zum Detail. Wer neu ist, liest von oben nach unten. Wer etwas Bestimmtes sucht, springt über die Seitenleiste oder über die Links unten.

| Seite | Inhalt | Wann lesen |
|---|---|---|
| [Start](00-start.md) (diese Seite) | Überblick, Lesepfade, Glossar | zuerst |
| [Konzepte: Aufbau, Lebenszyklus, Teilen](10-konzepte.md) | eine UI für App und Web, Aufbau eines Tools, Lebenszyklus und Speichern, Tabs, Zwischenablage, Teilen-Link, Lazy-Loading | vor der ersten Zeile Code |
| [Konzepte: Rahmen und Betrieb](11-konzepte-rahmen.md) | Fehlerbehandlung, Profile und Startseite, Listen und Suche, Sprachen, Registry, Speicherschicht | vor der ersten Zeile Code |
| [Das Tool-Modell im Detail](12-tool-modell.md) | Nachschlagewerk: je Bezeichner (`ToolField`, `ToolHost`, `Capability` …) eine Erklärung mit Code | beim Programmieren eines Tools |
| [Design](20-design.md) | Farben hell und dunkel, `GcwTokens`, Formen, Schrift, Regel `style: auto` | bei jeder Arbeit an Oberfläche |
| [Flutter-Grundlagen](30-flutter-grundlagen.md) | die verwendeten Flutter-Bausteine mit Beispiel und Verweis auf den Gcw-Baustein | falls Flutter oder Material 3 neu ist |
| [Objektkatalog](40-objektkatalog.md) | gemeinsame Regeln aller Bausteine und Übersicht | vor dem Katalog |
| [Eingabe](41-katalog-eingabe.md), [Ausgabe](42-katalog-ausgabe.md), [Struktur](43-katalog-struktur.md), [Dialoge](44-katalog-dialoge.md), [Aktionen](45-katalog-aktionen.md), [Listen](46-katalog-listen.md), [Medien](47-katalog-medien.md), [Fachwidgets](48-katalog-fachwidgets.md) | jeder `Gcw*`-Baustein mit Bild, Konfiguration, Beispiel | beim Bauen einer View |
| [Ablöse der Altklassen](49-katalog-abloese.md) | welcher neue Baustein welche Altklasse ersetzt | beim Portieren |
| [Bildschirme](50-bildschirme.md) | jeder Bildschirm und jedes Sheet mit Bild | beim Bauen des Rahmens und beim Abnehmen |
| [Tools bauen](60-tools-bauen.md) | Anleitung Schritt für Schritt mit drei Beispielen | beim ersten Tool |
| [Ausnahme-Tools](61-ausnahmen-liste.md) | vollständige Liste der Tools, die nicht dem Standard folgen | beim Port eines Sondertools |
| [Testen](70-testen.md) | Testarten, Harnisch, Rezepte | bei jedem Tool |
| [Mit AI arbeiten](80-mit-ai-arbeiten.md) | Vorlagen für Aufträge und Prüfung der Ergebnisse | beim Einsatz einer AI |
| [Kurzreferenz](90-referenz.md) | Spezifikationskapitel, Zahlen, Ordner, Befehle, Regeln | zum Nachschlagen |

Jede Konzeptseite folgt demselben Aufbau: **Warum** (der Grund), **Wie** (Ablauf Schritt für Schritt, Code), **Sonderfälle**, **Worauf achten**, Verweis auf die Spezifikation. Codebeispiele sind eingeklappt. Die Knöpfe über dem Text öffnen oder schließen alle. Inline-Code mit einem Bezeichner (zum Beispiel `ToolHost`) ist beim ersten Auftreten je Abschnitt ein Link auf die Stelle, die ihn erklärt.

## 5. Lesepfade

### Für Entwickler

1. Prototyp durchklicken: Handy-Ansicht und Web-Ansicht, hell und dunkel.
2. Seite [Konzepte](10-konzepte.md) und [Rahmen und Betrieb](11-konzepte-rahmen.md) lesen.
3. [Das Tool-Modell im Detail](12-tool-modell.md) überfliegen und beim ersten Tool nebenher aufhalten.
4. [Design](20-design.md) überfliegen, [Flutter-Grundlagen](30-flutter-grundlagen.md) lesen, falls Material 3 neu ist.
5. Den [Objektkatalog](40-objektkatalog.md) durchblättern und die [Bildschirme](50-bildschirme.md) ansehen.
6. Ein erstes Tool nach [Tools bauen](60-tools-bauen.md) umsetzen (ROT-13) und nach [Testen](70-testen.md) absichern.
7. Beim Arbeiten das passende Kapitel der Spezifikation neben sich legen und mit Kennungen abnehmen ([Kurzreferenz](90-referenz.md)).

### Für die Anleitung einer AI

1. Der AI immer mitgeben: `README.md` der Spezifikation, `ai/ENTSCHEIDUNGEN.md`, `ai/ARBEITSREGELN.md` und das betroffene Kapitel.
2. Aufgabe nach den Vorlagen auf Seite [Mit AI arbeiten](80-mit-ai-arbeiten.md) formulieren, mit Kennungen als Abnahmekriterium.
3. Ergebnis über Tests und Kennungen prüfen, nicht über Gefühl. Maßstab für Aussehen und Verhalten bleibt der [Prototyp](https://s-man42.de/gcwizard/ui/prototyp/gcw-paper-prototype.html).

### Für Reviewer und Abnahme

1. Die Kennung der Anforderung in der [Spezifikation](#3-prototyp-spezifikation-handbuch) nachschlagen (Tabelle der Kürzel).
2. Den zugehörigen Bildschirm in den [Bildschirmen](50-bildschirme.md) und den Baustein im [Objektkatalog](40-objektkatalog.md) mit dem Prototyp vergleichen.
3. Die Tests nach [Testen](70-testen.md) prüfen: Darstellungsmatrix (klein, groß, hell, dunkel), Fehlerfälle, Konzepttests.

## 6. Glossar

Jeder Begriff verweist auf die Stelle, die ihn erklärt. Begriffe des Tool-Modells stehen ausführlich auf [Das Tool-Modell im Detail](12-tool-modell.md).

### Tool und Modell

| Begriff | Bedeutung |
|---|---|
| **Tool** (Werkzeug) | ein einzelnes Hilfsmittel, zum Beispiel "Caesar". Besteht aus Definition, Modell, View und reiner Logik. [Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) |
| [**`ToolField<T>`**](12-tool-modell.md#toolfield) | ein Eingabefeld im Modell (ID, Typ, Standardwert, Grenzen). Ein `ValueNotifier`. |
| [**`FieldKind`**](12-tool-modell.md#fieldkind), [**`FieldMeta`**](12-tool-modell.md#fieldmeta) | die neun Feldarten und die Zusatzangaben eines Feldes (`min`, `max`, `shareable`, `sensitive`) |
| [**`ChoiceField`**](12-tool-modell.md#choicefield), [**`PickField`**](12-tool-modell.md#pickfield) | Auswahlfelder: Enum-Wert im Code oder Schlüssel aus einer Datenliste |
| [**`ToolModel`**](12-tool-modell.md#toolmodel) | hält alle Felder eines Tools und berechnet daraus das Ergebnis. |
| [**`ToolAssetSlot`**](12-tool-modell.md#toolassetslot) | Speicherplatz für Bild, Datei oder Audio im Arbeitsspeicher. Binärdaten sind kein Feld. |
| [**`ToolTexts`**](12-tool-modell.md#tooltexts) | Titel, Beschreibung, Beispiel, Suchbegriffe eines Tools |
| [**`ToolDefinition`**](12-tool-modell.md#tooldefinition) | beschreibt ein Tool: ID, Kategorie, Texte, Modell, Körper, Fähigkeiten, Aliase. |
| [**`ToolPlacement`**](12-tool-modell.md#toolplacement) | Auffindbarkeit: `catalog`, `appMenu`, `linkOnly` |
| [**`ToolEntry`**](12-tool-modell.md#toolentry) | der leichte Teil einer Definition (ID, Titel, Kategorie). Liste und Suche brauchen nur ihn, nicht den Tool-Code. |
| [**`FormBody`**](12-tool-modell.md#formbody) | Standardkörper eines Tools: Eingabe, Optionen, Ausgabe. |
| [**`CustomBody`**](12-tool-modell.md#custombody) | Ausnahmekörper: das Tool besitzt die ganze Fläche. Braucht eine Begründung (`reason`). |
| [**`ToolPage`**](12-tool-modell.md#toolpage) | baut aus einem `FormBody` das Layout (eine Spalte oder zwei, je nach Breite). |
| **`ToolScaffold`** | Rahmen um jedes Tool: Titelzeile, Zurück, Menü, Teilen. [Tool-Seite](50-bildschirme.md#6-tool-seite) |
| **Ausnahme-Tool** | Tool, das nicht dem Standardschema folgt (Zeichnung, Datei, Karte, Spiel). Jedes ist einzeln beschrieben. [Ausnahme-Tools](61-ausnahmen-liste.md) |

### Laufzeit, Plattform, Navigation

| Begriff | Bedeutung |
|---|---|
| [**`ToolHost`**](12-tool-modell.md#toolhost) | Laufzeitumgebung eines geöffneten Tools: Modell erzeugen, Stand wiederherstellen, speichern, Fehler abfangen. [Lebenszyklus](10-konzepte.md#3-lebenszyklus-und-speichern) |
| [**`ToolLoader`**](12-tool-modell.md#toolloader) | lädt das Tool-Modul nach (Web) und startet danach den Host. |
| [**`ToolLink`**](12-tool-modell.md#toollink) | wandelt Felder in einen Link und zurück. [Teilen-Link](10-konzepte.md#6-teilen-link-und-deeplinks) |
| [**`ToolRegistry`**](12-tool-modell.md#toolregistry) | das unveränderliche Verzeichnis aller Einträge. Löst IDs und Aliase auf, sucht, lädt. |
| [**`WindowClass`**](12-tool-modell.md#windowclass) | Breitenklasse: `compact` (unter 600 dp), `medium` (unter 1100 dp), `expanded`. |
| [**`Capability`**](12-tool-modell.md#capability) | Fähigkeit der Plattform (Kamera, Dateisystem, Standort, Ton, MIDI, Zwischenablage lesen, Teilen). Stufen `requires` und `optional`. |
| **Adapter** | Schicht in `platform/`, die eine Fähigkeit ausführt (Datei wählen, Ton spielen, Karte). Tests ersetzen sie durch Fakes. [Adapter](10-konzepte.md#13-adapter-zugriff-auf-die-plattform) |
| [**`AppServicesScope`**](10-konzepte.md#appservicesscope-dienste-und-adapter-im-baum) | stellt Dienste und Adapter im Widget-Baum bereit |
| [**`ToolFamily`**](12-tool-modell.md#toolfamily) | **Familie**: viele Tools mit einer View und einer Parametertabelle (zum Beispiel 37 Zahlenfolgen). |
| [**`SelectionGroup`**](12-tool-modell.md#selectiongroup) | **Auswahlgruppe**: Listenseite, die Tools bündelt. Reine Daten. |
| [**`SymbolTableDefinition`**](12-tool-modell.md#symboltabledefinition) | **Symboltabelle**: Geheimschrift als Bildtabelle. Alle Tabellen teilen eine View. [Registry und Symboltabellen](11-konzepte-rahmen.md#12-registry-familien-gruppen-symboltabellen) |
| **Lazy-Loading** | Tool-Code wird erst beim Öffnen nachgeladen (`deferred as`, nur Web). [Lazy-Loading](10-konzepte.md#7-lazy-loading) |
| **Teilen-Link** | `https://gcwizard.net/tool/<id>?<feld>=<wert>`. Öffnet im Web das Tool, auf Geräten mit App die App. [Beispiel-URLs](10-konzepte.md#61-beispiel-urls) |

### Zustand, Speicher, Fehler

| Begriff | Bedeutung |
|---|---|
| **Scope** | `InheritedNotifier`, der ein Repository oder einen Dienst im Widget-Baum bereitstellt, zum Beispiel `SettingsScope`. [Scopes](11-konzepte-rahmen.md#scopes-repositories-im-widget-baum) |
| **Repository** | Klasse, die einen Datenbereich speichert (Einstellungen, Verlauf, Favoriten, letzter Stand). [Speicherschicht](11-konzepte-rahmen.md#13-speicherschicht-repositories-und-scopes) |
| [**`KeyValueStore`**](11-konzepte-rahmen.md#keyvaluestore-der-speicher) | die kleinste Speicherschnittstelle: Schlüssel und Text |
| [**`SettingsRepository`**](11-konzepte-rahmen.md#settingsrepository-einstellungen-und-profil) | Einstellungen, Profil und Startseitenblöcke |
| [**`ToolStateRepository`**](10-konzepte.md#toolstaterepository-der-letzte-stand-je-tool), [**`HistoryRepository`**](10-konzepte.md#historyrepository-verlauf-fruherer-stande) | letzter Stand je Tool ("Fortsetzen") und Verlauf früherer Stände |
| [**`TabsController`**](10-konzepte.md#tabscontroller-tabs-verwalten) | verwaltet die Tab-Liste: öffnen, kopieren, wechseln, schließen |
| [**`ClipboardService`**](10-konzepte.md#clipboardservice-eintrage-verwalten) | verwaltet die App-Zwischenablage (mehrere Einträge, auch im Web) |
| [**`Result<T>`**](11-konzepte-rahmen.md#result-fehler-als-wert) | Rückgabe der Logik: `Ok(value)` oder `Err(AppException)`. |
| [**`AppException`**](11-konzepte-rahmen.md#appexception-erwartete-fehler-als-typ) | gemeinsame Oberklasse aller erwarteten Fehler, mit Code, Textschlüssel und Anzeigeart. |
| [**`ErrorBoundary`**](11-konzepte-rahmen.md#errorboundary-build-fehler-im-teilbaum-auffangen), [**`ErrorCenter`**](11-konzepte-rahmen.md#errorcenter-der-zentrale-fehlersammler) | fängt Build-Fehler im Teilbaum ab bzw. sammelt alle Fehler an einer Stelle |
| [**`ToolJobController`**](11-konzepte-rahmen.md#tooljobcontroller-lange-rechnungen), [**`JobSink`**](11-konzepte-rahmen.md#jobsink-fortschritt-und-haltepunkte) | **Job**: lange Rechnung mit Fortschritt und Abbruch; Kanal der Aufgabe zurück zum Aufrufer |
| **Safe-Mode** | Start mit Standardwerten, wenn der Speicher nicht lesbar ist. [Speicherschicht](11-konzepte-rahmen.md#13-speicherschicht-repositories-und-scopes) |
| **Profil** | "Neu hier" oder "Erfahren". Bestimmt Startseite und Detailgrad der Listen. [Profile und Startseite](11-konzepte-rahmen.md#9-profile-neu-hier-und-erfahren-und-die-startseite) |
| **Fortsetzen** | öffnet ein Tool mit dem zuletzt gespeicherten Stand, ohne Tab. [Lebenszyklus](10-konzepte.md#3-lebenszyklus-und-speichern) |
| **Tab** | offenes Tool, das der Nutzer bewusst festgehalten hat. Entsteht nur auf Wunsch. [Tabs](10-konzepte.md#4-tabs-nur-auf-wunsch) |
| **Verlauf** | gespeicherte frühere Eingabestände je Tool. [Verlauf](10-konzepte.md#historyrepository-verlauf-fruherer-stande) |

### Oberfläche, Texte, Test

| Begriff | Bedeutung |
|---|---|
| **`Gcw*`-Baustein** | Widget des eigenen UI-Kits (`lib/ui_kit/`), das Tool-Views statt der Flutter-Widgets benutzen. [Objektkatalog](40-objektkatalog.md) |
| **Token** | benannter Farb- oder Maßwert des Designs (zum Beispiel `accent-text`). [Palette](20-design.md#11-palette-und-zuordnung), [`GcwTokens`](20-design.md#gcwtokens-eigene-farben-neben-dem-colorscheme) |
| **`style: auto`** | der Baustein wählt seine Darstellung selbst. [Regel `style: auto`](20-design.md#4-regel-style-auto) |
| **Sheet** | Ebene über der Seite: unten (Handy) oder als Dialog (weit). [`showGcwSheet`](44-katalog-dialoge.md#showgcwsheet) |
| **ARB** | Textdatei der Übersetzungen. Quelle ist `app_en.arb`. [Sprachen und Texte](11-konzepte-rahmen.md#11-sprachen-und-texte), [gen-l10n](30-flutter-grundlagen.md#6-texte-gen-l10n-und-arb) |
| **Harnisch** | gemeinsame Testhilfen (`pumpTool`, Eingabehelfer, Fehlersammler). [Der Harnisch](70-testen.md#3-der-harnisch) |
| **Spike** | kurze Prüfung einer technischen Annahme beim Projektstart. Verweis `(Spike S<n>)`. [Kennungen](#kennungen) |
| **Flutter-Begriffe** | `StatelessWidget`, `StatefulWidget`, `BuildContext`, `ChangeNotifier`, `ValueNotifier`, `InheritedNotifier`, `ColorScheme`, `GoRouter` und die Material-Widgets: [Flutter-Grundlagen](30-flutter-grundlagen.md) |
