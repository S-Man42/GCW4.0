# Konzepte: Aufbau, Lebenszyklus, Teilen

Diese Seite erklärt die Ideen, die in jedem Teil der App wiederkehren. Jedes Konzept hat dieselben Teile: **Warum** es das gibt, **Wie** es abläuft (mit Ablauf Schritt für Schritt und Code), **Sonderfälle**, **Worauf achten** und einen Verweis auf die Spezifikation. Die Fortsetzung steht auf der Seite [Rahmen und Betrieb](11-konzepte-rahmen.md): Fehler, Profile, Listen, Sprachen, Registry, Speicher.

Was auf dieser Seite behandelt wird:

| Nr. | Konzept | Kernfrage |
|---|---|---|
| [1](#1-eine-ui-fur-app-und-web) | Eine UI für App und Web | Wer entscheidet über Spalten, Navigation und Plattformfähigkeiten? |
| [2](#2-aufbau-eines-tools) | Aufbau eines Tools | Woraus besteht ein Tool, und was ist ein `ToolField`? |
| [3](#3-lebenszyklus-und-speichern) | Lebenszyklus und Speichern | Wann wird gespeichert, fortgesetzt, im Verlauf abgelegt? |
| [4](#4-tabs-nur-auf-wunsch) | Tabs nur auf Wunsch | Wann entsteht ein Tab, wann verschwindet er? |
| [5](#5-app-zwischenablage) | App-Zwischenablage | Wie wandern Texte zwischen Tools, auch im Web? |
| [6](#6-teilen-link-und-deeplinks) | Teilen-Link und Deeplinks | Wie öffnet ein Link ein Tool mit Eingaben? |
| [7](#7-lazy-loading) | Lazy-Loading | Wie bleibt der Web-Start klein? |

Code-Beispiele sind eingeklappt. Mit den Knöpfen über dem Text lassen sich alle gemeinsam öffnen. Code-Kommentare sind Englisch, wie im Projekt. Die Begriffe des Tool-Modells (`ToolField`, `ToolModel`, `ToolDefinition` und weitere) erklärt dieses Kapitel kurz. Die vollständige Beschreibung steht auf der Seite [Das Tool-Modell im Detail](12-tool-modell.md).

## 1. Eine UI für App und Web

**Warum.** Das Team pflegt eine Oberfläche, nicht drei. Zwei Views je Tool (eine für Handy, eine für Web) würden bei über tausend Werkzeugen auseinanderlaufen. Dazu kommt: Dieselben Fehler müssten zweimal behoben werden, und jede neue Funktion müsste zweimal getestet werden.

**Wie.** Drei Fragen, drei Zuständige:

| Frage | Wer entscheidet | Mittel |
|---|---|---|
| Wie viele Spalten, welche Navigation? | der **Rahmen** | [`WindowClass`](12-tool-modell.md#windowclass) aus der Fensterbreite |
| Was zeigt ein Tool? | das **Tool** | eine View mit `Gcw*`-Bausteinen |
| Was kann die Plattform? | die **Plattform** | [`Capability`](12-tool-modell.md#capability) und Adapter in `platform/` |

### 1.1 Fensterklassen

Die Breitenklasse (`WindowClass`) hat drei Werte:

| Klasse | Breite | Typisches Gerät | Navigation | Tool-Seite |
|---|---|---|---|---|
| `compact` | unter 600 dp | Handy hoch | untere Leiste (Start, Tools, Favoriten, Tabs) | eine Spalte |
| `medium` | 600 bis unter 1100 dp (die Grenze 1100 wird beim Projektstart gemessen) | Handy quer, Tablet | Seitenleiste links | zwei Spalten: Eingabe und Ausgabe nebeneinander |
| `expanded` | ab 1100 dp | Web im Browser, großes Tablet | Seitenleiste links, rechts zusätzlich die Karte "Offene Tools" | zwei Spalten, höchstens 1240 dp breit |

`dp` sind geräteunabhängige Pixel von Flutter. Die Klasse wird **nur** an einer Stelle ermittelt und von dort an alle weitergegeben. Ein Tool, das den Rahmen nicht nutzt (ein [`CustomBody`](12-tool-modell.md#custombody)), fragt sie mit `windowClassOf(context)` ab:

```dart
// A custom body adapts with ONE view. There is no second file for the web.
Widget buildBody(BuildContext context, BoardModel m) {
  final board = BoardView(model: m);
  final controls = BoardControls(model: m);

  return switch (windowClassOf(context)) {
    // phone portrait: board on top (at most 45 % of the height), controls below
    WindowClass.compact => Column(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.45),
            child: board,
          ),
          Expanded(child: SingleChildScrollView(child: controls)),
        ],
      ),
    // medium and expanded: side by side; GcwFieldRow wraps again if one child gets too narrow
    WindowClass.medium || WindowClass.expanded => GcwFieldRow(
        minChildWidth: 320,
        children: [board, SingleChildScrollView(child: controls)],
      ),
  };
}
```

Der `switch` ist **vollständig** (alle drei Werte kommen vor). Fügt jemand eine vierte Klasse hinzu, meldet der Compiler jede Stelle, die sie noch nicht behandelt.

### 1.2 Fähigkeiten: `requires` und `optional`

Nicht jede Plattform kann alles: Das Web hat keine Kamera und kein MIDI, ein Browser liest die Systemzwischenablage nur nach einer Geste. Ein Tool schreibt deshalb **nicht** `if (kIsWeb)`, sondern sagt in seiner Definition, was es braucht. Eine [`Capability`](12-tool-modell.md#capability) ist eine solche Fähigkeit (Kamera, Dateisystem, Standort, Tonausgabe, MIDI, Zwischenablage lesen, Teilen). Zwei Stufen:

| Stufe | Bedeutung | Wirkung ohne die Fähigkeit |
|---|---|---|
| `requires` | ohne die Fähigkeit hat das Tool keinen Sinn | Das Tool bleibt in der Liste. Beim Öffnen steht eine Erklärung statt des Inhalts. |
| `optional` | das Tool funktioniert, nur eine Aktion nicht | Das Tool ist voll nutzbar. Die betroffene Aktion ist deaktiviert und nennt den Grund. |

```dart
// Tool declares needs, the frame reacts. No platform checks inside the tool.
final hexViewerTool = ToolDefinition<HexViewerModel>(
  id: 'hexviewer',
  category: ToolCategory.imagesAndFiles,
  texts: (l) => ToolTexts(title: l.toolHexviewerTitle, description: l.toolHexviewerDescription),
  createModel: HexViewerModel.new,

  // Without a file system the tool cannot do anything useful:
  // the frame shows an explanation (GcwNotice) instead of the body.
  requires: {Capability.fileSystem},

  // Sharing is a bonus: the share action is disabled with a reason,
  // and on the web "Share" copies the link instead.
  optional: {Capability.share},

  body: FormBody<HexViewerModel>(/* ... */ output: (context, m) => HexDump(model: m)),
);
```

Wie der Rahmen die Auskunft bekommt, zeigt der folgende Ausschnitt. Er ist **vereinfacht** und gehört in den Rahmen, nicht in ein Tool:

```dart
// Simplified: how the frame decides before it builds the tool (app/ and ui_kit/ only)
Widget buildToolOrNotice(BuildContext context, ToolDefinition<ToolModel> def, Widget tool) {
  final caps = AppServicesScope.of(context).capabilities;   // PlatformCapabilities

  // requires: collect everything the platform cannot do
  final missing = [for (final c in def.requires) if (!caps.supports(c)) c];
  if (missing.isNotEmpty) {
    // the reason text comes from ARB (keys errorCapability<Name>) via the one central errorMessage(),
    // never from the tool
    return GcwNotice.info(errorMessage(context.l10n, CapabilityMissingException(capability: missing.first)));
  }
  return tool; // optional: the Gcw blocks check caps.supports(...) and disable themselves
}
```

Die Werte je Plattform: Android und iOS liefern alle sieben. Im Web fehlen `camera` und `midi`, `clipboardRead` hängt von der Browsergeste ab, `share` von der Web Share API. Die Tabelle steht in der Spezifikation (`08-web-und-plattform.md` §7).

### 1.3 Adapter: Zugriff auf die Plattform

Ein **Adapter** ist eine kleine Schnittstelle in `lib/platform/adapters/`, die eine Fähigkeit ausführt: Datei wählen, Ton spielen, Text kopieren, teilen, URL öffnen, Standort, Karte. Auf dem Handy und im Web stecken dahinter verschiedene Pakete. Das Tool sieht nur die Schnittstelle. Ein Test ersetzt sie durch einen Fake.

### `AppServicesScope`: Dienste und Adapter im Baum

`AppServicesScope` ist ein `InheritedWidget` ganz oben im Baum. Es trägt die Dienste der App (Registry, Fähigkeiten, Adapter, Uhr). Eine View erreicht die Adapter nur über `AppServicesScope.of(context).adapters`. Einen separaten `PlatformScope` gibt es nicht (D14).

```dart
// A view picks a file through the adapter. Never import file_picker in a tool.
Future<void> onPickImage(BuildContext context, ColorCorrectionModel m) async {
  final adapters = AppServicesScope.of(context).adapters;

  // null means: the user cancelled. That is not an error and shows nothing.
  final picked = await adapters.files.pick(extensions: const ['png', 'jpg']);
  if (picked == null) return;
  if (!context.mounted) return;            // the page may be gone after the await

  final accepted = m.image.load(ToolAsset(
    slot: 'image', name: picked.name, mime: picked.mime ?? 'image/png', bytes: picked.bytes,
  ));
  if (!accepted) {
    // too large for the slot (default 25 MiB): old value stays, user gets a hint
    showGcwSnack(context, context.l10n.commonFileTooLarge);
  }
}
```

**Ablauf: Was passiert, wenn ein Tool mit `requires: {Capability.fileSystem}` im Web geöffnet wird?**

1. Der Rahmen fragt `PlatformCapabilities.supports(Capability.fileSystem)`. Im Web ist die Antwort ja (die Browser-Dateiauswahl liefert Bytes ohne Pfad), das Tool öffnet normal.
2. Bei einer Fähigkeit mit "nein" (zum Beispiel `midi`) bleibt der Eintrag in der Liste, und beim Öffnen steht ein Hinweis mit dem Grund.
3. Bei `optional` öffnet das Tool normal. Der Knopf der betroffenen Aktion ist ausgegraut, ein Untertitel nennt den Grund ("Teilen ist in diesem Browser nicht verfügbar").

**Worauf achten.**

- `kIsWeb`, `defaultTargetPlatform` und `Platform.is*` stehen nur unter `lib/platform/`. Ein Architekturtest prüft das (A6).
- Es gibt keine zweite Web-View. Ein `CustomBody` passt sich mit **einer** View über `windowClassOf(context)` an.
- Kein Tool wird im Web ausgeblendet. Fehlt eine Fähigkeit, bleibt es in der Liste: `requires` zeigt eine Erklärung, `optional` deaktiviert nur die Aktion.
- Tool-Views setzen keine festen Breiten oder Höhen und kein `Row` mit `Expanded(flex: …)`. Das Layout gehört `ui_kit/` und [`ToolPage`](12-tool-modell.md#toolpage).
- Zugriff auf Adapter nur über `AppServicesScope.of(context).adapters`. Tests übergeben `PlatformAdapters.fake(...)`. Ohne Fake wirft jeder Adapteraufruf (`PlatformAdapters.unsupported()`), damit ein vergessener Fake laut scheitert.
- Eine Ausnahme-UI für das Web ist nur dort erlaubt, wo eine Fähigkeit fehlt.

> **Tipp:** Wer ein Layout-Problem im Tool lösen will, fragt zuerst: Gehört das in `ToolPage` oder in einen Baustein? Fast immer lautet die Antwort ja.

Spezifikation: `03-framework.md` §8 und §13, `01-architektur.md` §4, `08-web-und-plattform.md` §5 und §7. Weiter: [Fensterklassen im Detail](12-tool-modell.md#windowclass), [Fähigkeiten im Detail](12-tool-modell.md#capability), [Prototyp](https://s-man42.de/gcwizard/ui/prototyp/gcw-paper-prototype.html) (Handy- und Web-Ansicht).

## 2. Aufbau eines Tools

**Warum.** Jede Eingabe wird **einmal** deklariert. Aus dieser Deklaration entstehen Speicherformat, Verlauf, Teilen-Link, Tab-Kopie, Web-API-Beschreibung und die Tests. Handgepflegte Parameterlisten gibt es nicht. Ändert ein Entwickler ein Feld, ändern sich alle diese Stellen mit.

### 2.1 Die Begriffe im Überblick

Die folgende Tabelle erklärt jeden Begriff in einem Satz und führt zum Abschnitt, der ihn vollständig beschreibt.

| Begriff | Erklärung | Nachlesen |
|---|---|---|
| **Tool** | ein einzelnes Werkzeug (zum Beispiel "Caesar"): Logik, Modell, Definition, View | dieses Kapitel |
| `ToolField<T>` | ein einzelnes Eingabefeld im Modell: stabile ID, Typ, Standardwert, Grenzen. Es ist ein `ValueNotifier`, die View hört darauf. | [`ToolField`](12-tool-modell.md#toolfield) |
| `FieldKind` | Aufzählung der neun Feldarten (`text`, `integer`, `decimal`, `flag`, `choice`, `pick`, `dateTime`, `stringList`, `keyValues`) | [`FieldKind`](12-tool-modell.md#fieldkind) |
| `FieldMeta` | Zusatzangaben eines Feldes: Art, `min`, `max`, Auswahlschlüssel, `shareable`, `sensitive` | [`FieldMeta`](12-tool-modell.md#fieldmeta) |
| `ChoiceField` | Feld mit Enum-Wert (Auswahl aus festen Werten im Code) | [`ChoiceField`](12-tool-modell.md#choicefield) |
| `PickField` | Feld mit Schlüssel aus einer Datenliste (Alphabet, Farbe, Einheit) | [`PickField`](12-tool-modell.md#pickfield) |
| `ToolModel` | hält alle Felder eines Tools und berechnet daraus das Ergebnis. Ein `ChangeNotifier`. | [`ToolModel`](12-tool-modell.md#toolmodel) |
| `ToolAssetSlot` | Speicherplatz für Binärdaten (Bild, Datei, Audio) im Arbeitsspeicher | [`ToolAssetSlot`](12-tool-modell.md#toolassetslot) |
| `ToolTexts` | Titel, Beschreibung, Beispiel und Suchbegriffe eines Tools (aus ARB) | [`ToolTexts`](12-tool-modell.md#tooltexts) |
| `ToolDefinition` | beschreibt ein Tool vollständig: ID, Kategorie, Texte, Modell, Körper, Fähigkeiten | [`ToolDefinition`](12-tool-modell.md#tooldefinition) |
| `ToolPlacement` | wo ein Tool erreichbar ist: `catalog`, `appMenu`, `linkOnly` | [`ToolPlacement`](12-tool-modell.md#toolplacement) |
| `ToolEntry` | der leichte Teil einer Definition (ID, Titel, Kategorie, Aliase) ohne Tool-Code | [`ToolEntry`](12-tool-modell.md#toolentry) |
| `FormBody` | Standardkörper: Eingabe, Optionen, Ausgabe | [`FormBody`](12-tool-modell.md#formbody) |
| `CustomBody` | Ausnahmekörper: das Tool besitzt die ganze Fläche (Begründung Pflicht) | [`CustomBody`](12-tool-modell.md#custombody) |
| `ToolPage` | baut aus einem `FormBody` das Layout (eine Spalte oder zwei) | [`ToolPage`](12-tool-modell.md#toolpage) |
| `ToolScaffold` | Rahmen um jedes Tool: Titelzeile, Zurück, Menü, Teilen | [Rahmen und Tool-Seite](50-bildschirme.md#6-tool-seite) |

### 2.2 Dateien eines Tools

Ein Tool besteht aus vier Teilen in `lib/tools/<kategorie>/<tool>/`:

| Datei | Inhalt | Darf importieren |
|---|---|---|
| `logic/` | reine Dart-Funktionen, kein Flutter | `dart:*`, reine Dart-Pakete, `AppException`, `Result`, `JobSink` |
| `model.dart` | `ToolModel` mit `ToolField`s und berechnetem Ergebnis | `core/`, eigene `logic/`, `flutter/foundation.dart` |
| `definition.dart` | `ToolDefinition`: ID, Kategorie, Texte, Körper | `core/`, `ui_kit/`, eigenes Modell |
| `view.dart` | Widgets aus `ui_kit/` | `core/`, `ui_kit/`, eigene `logic/` |

Die Trennung hat einen Grund: Reine Logik lässt sich ohne Oberfläche testen (schnell, viele Fälle). Das Modell ist die einzige Quelle für Eingaben. Die View enthält nur noch Darstellung.

### 2.3 Feldarten

Das Modell kennt neun Feldarten, jede mit einer Fabrikmethode:

| Fabrik | Dart-Typ | Typisches Widget | Im Link und Speicher |
|---|---|---|---|
| `text` | `String` | `GcwTextInput` | der Text |
| `integer` / `decimal` | `int` / `double` | `GcwNumberInput` | Zahl als Text |
| `flag` | `bool` | `GcwSwitch` | `true` oder `false` |
| `choice` | Enum | `GcwChoice.enumField` | `name` des Enum-Werts, nie der Index |
| `pick` | Schlüssel aus Datenliste | `GcwChoice.pickField` | der Schlüssel |
| `dateTime` | `DateTime` | `GcwDateTimeInput` | ISO-8601 in UTC |
| `stringList` | `List<String>` | `GcwListEditor` | JSON-Liste |
| `keyValues` | `List<(String, String)>` | `GcwListEditor` | JSON-Liste von Paaren |

Der Unterschied zwischen `choice` und `pick`: Bei `choice` kennt der Code die Werte beim Schreiben (`CaesarMode.encrypt`, `CaesarMode.decrypt`), bei `pick` kommen sie aus einer Datenliste (Alphabete, Einheiten) und das Feld speichert nur den Schlüssel.

### 2.4 Der Körper

Der **Körper** legt fest, wie das Tool dargestellt wird:

- `FormBody` (Standard): drei Fächer. `input` (Eingabe), `options` (einklappbare Optionen), `output` (Ergebnis, Pflicht). Optional `resultSummary`: eine Zeile, die auf dem Handy über der Tastatur festgehalten wird, damit man beim Tippen das Ergebnis sieht.
- `CustomBody(builder, reason)`: das Tool besitzt die ganze Fläche (Karte, Spielfeld, Editor). `reason` ist Pflicht. Alle solchen Tools stehen einzeln in der Spezifikation (`09a-ausnahmen.md`) und auf der Seite [Ausnahme-Tools](61-ausnahmen-liste.md).

### 2.5 Ein vollständiges Beispiel: Caesar

Das folgende Beispiel zeigt alle Teile an einem Tool. Zuerst das Modell:

```dart
// model.dart: a complete minimal model. Three fields, result derived by a getter.
class CaesarModel extends ToolModel {
  CaesarModel() {
    // The factories register each field with the model and return it.
    // The first argument is the field id: it is part of the contract (links, storage, web API).
    input = text('input');
    mode = choice('mode', CaesarMode.values, CaesarMode.encrypt);
    shift = integer('shift', 3, min: 1, max: 25);   // values outside 1..25 fall back to 3
  }

  late final ToolField<String> input;
  late final ChoiceField<CaesarMode> mode;
  late final ToolField<int> shift;

  // Results are NOT fields. They are computed from the fields, so storage and link stay small
  // and a restored state always shows a fresh result.
  String get result =>
      rotate(input.value, mode.value == CaesarMode.encrypt ? shift.value : -shift.value);
}
```

Dann die Definition, die das Modell, die Texte und die Darstellung zusammenführt:

```dart
// definition.dart: one object describes the whole tool
final caesarTool = ToolDefinition<CaesarModel>(
  id: 'caesar',                                // stable forever; renaming needs an alias
  category: ToolCategory.cryptography,
  aliases: const ['Caesar_caesar'],            // old link id keeps working
  // Texts are a function of AppLocalizations, never a key string (see "Sprachen und Texte")
  texts: (l) => ToolTexts(
    title: l.toolCaesarTitle,
    description: l.toolCaesarDescription,
    example: l.toolCaesarExample,
    keywords: l.toolCaesarKeywords,
  ),
  createModel: CaesarModel.new,                // no arguments: the model never gets services
  body: FormBody<CaesarModel>(
    input: (context, m) => GcwStack(children: [
      GcwTextInput(field: m.input, label: context.l10n.commonInput),
      GcwChoice.enumField(
        field: m.mode,
        label: context.l10n.commonMode,
        labelOf: (v) => v == CaesarMode.encrypt ? context.l10n.commonEncrypt : context.l10n.commonDecrypt,
      ),
    ]),
    options: (context, m) => GcwSettings(
      summary: context.l10n.caesarShiftSummary(m.shift.value),
      children: [GcwNumberInput(field: m.shift, label: context.l10n.caesarShift)],
    ),
    output: (context, m) => GcwResult(text: m.result, monospace: true),
    resultSummary: (m) => m.result,            // pinned above the keyboard on phones
  ),
);
```

**Ablauf: Was passiert, wenn der Nutzer im Eingabefeld tippt?**

1. `GcwTextInput` schreibt den neuen Text in `m.input.value`.
2. `ToolField` ist ein `ValueNotifier`: Es benachrichtigt seine Hörer und das `ToolModel`.
3. Die Teile der View, die `m` hören, bauen neu und lesen `m.result`. Der Getter rechnet neu.
4. Der `ToolHost` bemerkt die Änderung und startet den Speicher-Timer (siehe [Lebenszyklus](#3-lebenszyklus-und-speichern)).

**Sonderfälle und Worauf achten.**

- **Alle Felder existieren in jedem Modus.** Die View blendet bedingte Felder aus (`if (m.mode.value == …)`). Ausgeblendete Felder behalten ihren Wert (FW-6).
- **Feld-IDs sind Vertrag.** Muster `^[a-z][a-z0-9_]*$`, nie mit `_` beginnend (`_tab` und `_resume` sind lokale Router-Parameter). Umbenennen nur mit Migration.
- Für Tools mit Web-API sind die Feld-IDs die alten Parameternamen (`input`, `key`, `mode`, `a`, `lang`, `content`), damit alte Links weiter funktionieren.
- `fromJson` wirft nie. Ein ungültiger Wert (`shift=abc`, außerhalb von `min`/`max`, unbekannter Enum-Name) ergibt den Standardwert, keine Fehlerseite.
- Das Modell kennt keinen `BuildContext` und bekommt keine Dienste (`createModel` ohne Parameter). Dienste holt die View über `*Scope`.
- Das Modell ruft `notifyListeners` nur bei Änderung durch Nutzer oder Aktion, nicht beim Start. Sonst hielte der Host jedes Öffnen für eine Änderung.
- Binärdaten (Bilder, Dateien, Audio) sind **kein** Feld, sondern ein `ToolAssetSlot` im Arbeitsspeicher (Standard 25 MiB je Slot, 128 MiB je Sitzung). Gespeichert wird nur ein Hinweis (Name, Typ, Größe).
- Sensible Felder (Schlüssel) tragen `sensitive: true`. Felder, die nicht in Links und Verlauf sollen, tragen `shareable: false`.
- Jedes Tool hat genau eine Kategorie. `ToolPlacement` steuert, ob es im Katalog erscheint (`catalog`), nur über das Menü (`appMenu`) oder nur über einen Link erreichbar ist (`linkOnly`, zum Beispiel der Zwischenablage-Editor).

Spezifikation: `03-framework.md` §2 bis §4. Schritt-für-Schritt-Anleitung mit drei Beispielen: [Tools bauen](60-tools-bauen.md).

## 3. Lebenszyklus und Speichern

**Warum.** Nutzer erwarten, dass ein Tool seinen Stand behält, ohne dass sie speichern müssen, und dass ein bloßes Öffnen nichts überschreibt. Beides zugleich verlangt klare Regeln, wann geschrieben wird.

**Wie.** Der [`ToolHost`](12-tool-modell.md#toolhost) ist die Laufzeitumgebung eines geöffneten Tools. Er erzeugt das Modell, stellt den Startzustand her, hört auf Änderungen, speichert und fängt Build-Fehler ab. Geladen wird er vom [`ToolLoader`](12-tool-modell.md#toolloader), siehe [Lazy-Loading](#7-lazy-loading).

### 3.1 Start

Der Startzustand folgt dieser Priorität:

| Start | Quelle des Stands | Tab? |
|---|---|---|
| Tippen auf ein Tool | leer (Standardwerte) | nein |
| "Fortsetzen" (`?_resume=1`) | letzter Stand des Tools (`last`) | nein |
| Link (`?feld=wert`) | Werte aus der Adresse | nein |
| Tab (`?_tab=<id>`) | Stand des Tabs | ja |

Reihenfolge im Host: `createModel`, `restore(Start)`, `applyExtra(extra)`, erst danach Listener anhängen. Wiederherstellen macht den Host nicht "geändert".

### 3.2 Speichern

Der Host merkt sich ein Flag "geändert" (`_dirty`). Es wird gesetzt, sobald sich das Modell **nach** dem Start ändert.

| Host | geändert? | Modell leer (`isPristine`)? | Aktion |
|---|---|---|---|
| ohne Tab | nein | egal | nichts |
| ohne Tab | ja | nein | `saveLast` |
| ohne Tab | ja | ja | `clearLast`, nur wenn mit "Fortsetzen" gestartet |
| mit Tab | egal | egal | `tabs.update`; zusätzlich `saveLast` bei Änderung; nie `clearLast` |

- Jede Änderung startet einen Entprell-Timer von 400 ms. Bei `paused`, `hidden`, `detached` wird sofort gespeichert und der Speicher geleert (`flush`), sonst ginge die letzte Änderung bei App-Ende verloren.
- Beim Verlassen eines Tools **ohne** Tab entsteht ein Verlaufseintrag (`leave`), wenn etwas geändert wurde. Ein Tab schreibt beim Verlassen nichts. Er schreibt einmal beim Schließen (`tabClosed`).

```dart
// Simplified view of the host save decision (see FW-144, FW-145).
// Called after the 400 ms debounce, on app pause and in dispose.
void saveNow() {
  if (tabId != null) {
    // A tab keeps its own copy of the state up to date, always.
    tabs.update(tabId!, tabState());
    // The "resume" slot is only written when the user really changed something.
    if (dirty && !model.isPristine) saveLast(id, model.snapshot());
    return;                                  // never clearLast with a tab
  }
  if (dirty && !model.isPristine) {
    saveLast(id, model.snapshot());          // sensitive fields are not part of snapshot()
  } else if (dirty && model.isPristine && resume) {
    // The user opened via "Fortsetzen" and then emptied everything:
    // the stored state is obsolete, so the "Fortsetzen" pill disappears.
    clearLast(id);
  }
}
```

### `ToolStateRepository`: der letzte Stand je Tool

`ToolStateRepository` hält je Tool höchstens einen Stand (`last`). Er treibt "Fortsetzen". `saveLast` ist entprellt. Ist der Stand größer als 16 KiB, wird `last` des Tools gelöscht statt veraltet gelassen. Das Repository benachrichtigt Hörer nur beim ersten Speichern eines Tools, damit die Pille "Fortsetzen · vor 2 Std." erscheint, nicht bei jeder Änderung. Es hält höchstens 60 Stände, der älteste fällt heraus. Tabs berühren `clearLast` nie.

### `HistoryRepository`: Verlauf früherer Stände

`HistoryRepository` speichert je Tool eine Liste früherer Eingabestände (neueste zuerst, Standard 8 je Tool, einstellbar 3 bis 20). Ein Eintrag ist der Snapshot der Felder plus eine Vorschau von höchstens 80 Zeichen, nie mit sensiblen Werten. Wann ein Eintrag entsteht, bestimmt der Anlass:

| Anlass (`HistoryReason`) | Auslöser | Bedingung |
|---|---|---|
| `leave` | Tool verlassen (Zurück, anderes Ziel) | Host ohne Tab, Modell nicht leer, seit dem Start geändert |
| `tabClosed` | Tab schließen, "Alle schließen" | Modell nicht leer. Der einzige Verlaufseintrag eines Tabs. |
| `explicit` | Knopf "Speichern" in der Aktionsleiste | immer |
| `beforeReset` | "Eingaben zurücksetzen" | vor dem Löschen |
| `beforeRestore` | Verlaufseintrag wählen | der aktuelle Stand wird zuerst gesichert |

Ein identischer Stand (gleicher JSON-Text mit sortierten Schlüsseln) erzeugt keinen zweiten Eintrag. Der vorhandene wandert nach vorn.

```dart
// What the host does in dispose() for a host WITHOUT a tab (simplified).
void onLeave() {
  if (tabId != null) return;                            // a tab commits only when it is closed
  if (!dirty || model.isPristine) return;               // opening alone writes nothing

  final settings = SettingsScope.of(context, listen: false);
  final entry = history.commit(
    definition.id,
    // sensitive fields only if the user switched "Vertrauliche Felder im Verlauf" on;
    // fields with shareable:false never go into the history
    model.snapshot(includeSensitive: settings.get(historyIncludeSensitive), shareableOnly: true),
    reason: HistoryReason.leave,
    preview: model.preview,                              // first non-empty, non-sensitive text, max 80 chars
    assets: [for (final a in model.assets) if (a.value != null) a.value!.hint],  // names, never bytes
  );
  // commit returns null if history is off, the state is empty or larger than 16 KiB: fine.
}
```

### 3.3 Drei Ablaufbeispiele

**Beispiel A: tippen und verlassen.**

1. Der Nutzer tippt in der Liste auf "Caesar". Route `/tool/caesar`: Host ohne Tab, Felder auf Standard. Nichts wird geschrieben.
2. Er tippt "Hello" ein. Nach 400 ms schreibt der Host `last` für `caesar` (`input = Hello`). Die Pille "Fortsetzen" erscheint beim nächsten Besuch der Liste.
3. Er drückt Zurück. `dispose` speichert noch einmal und committet einen Verlaufseintrag `leave` mit der Vorschau "Hello".

**Beispiel B: Fortsetzen.**

1. Der Nutzer tippt auf die Pille "Fortsetzen · vor 2 Std." Route `/tool/caesar?_resume=1`: Host ohne Tab, Stand aus `last`. Das Tool zeigt "Hello" und das Ergebnis.
2. Er ändert nichts und geht zurück. Es wird nichts geschrieben, kein Verlaufseintrag entsteht (FW-141).
3. Beim nächsten Mal öffnet er "Fortsetzen", löscht den Text und geht zurück. Das Modell ist leer, `_resume` war gesetzt: `clearLast`. Die Pille verschwindet.

**Beispiel C: App in den Hintergrund.**

1. Der Nutzer tippt "Hell" und wechselt sofort in eine andere App (nach 200 ms).
2. Die Lebenszyklus-Meldung `paused` bricht den Timer ab, der Host ruft `saveNow`, danach schreibt `StorageLifecycle` per `WriteScheduler.flush` alles auf den Datenträger.
3. Wird die App vom System beendet, steht "Hell" beim nächsten Start in `last`.

### Sonderfälle und Worauf achten

- Ein unverändertes Tool schreibt **weder** `last` noch Verlauf. Ein Link, "Fortsetzen" oder leeres Öffnen überschreibt nichts.
- Nicht gespeichert werden: Ergebnisse, Scrollposition, Aufklappzustand, Dateien (nur der Hinweis "Datei erneut wählen: Name (Größe)"), Kartenausschnitt.
- `sensitive`-Felder stehen nie in `last`, Link, Sicherung oder Tab-Datei. Im Verlauf nur, wenn der Schalter "Vertrauliche Felder im Verlauf" an ist (Standard aus). Sie leben im Arbeitsspeicher des Tabs und fehlen nach einem Neustart.
- `shareable: false` hält ein Feld aus Link und Verlauf heraus, nicht aus `last` und Tab-Kopie.
- Verlauf pro Tool und gesamt ist begrenzt (200 Einträge, 512 KiB). Bei vollem Speicher halbiert der Verlauf sich einmal selbst und zeigt danach "Speicher voll".
- Ist der Verlauf ausgeschaltet, entstehen keine Einträge. Beim Ausschalten fragt die App "Vorhandenen Verlauf löschen?".
- Ein Modell, in dem nur ein Asset geladen ist (zum Beispiel ein Bild), gilt als leer und erzeugt keinen Verlaufseintrag.
- Die Repositories erreicht der Host über [Scopes](11-konzepte-rahmen.md#13-speicherschicht-repositories-und-scopes) (`HistoryScope`, `ToolStateScope`), gesucht einmal in `initState` mit `listen: false`.

Spezifikation: `03-framework.md` §9, `06-zustand.md` §7 bis §9. Bildschirme: [Verlauf-Sheet](50-bildschirme.md#73-verlauf), [`GcwHistorySheet`](44-katalog-dialoge.md#gcwhistorysheet).

## 4. Tabs nur auf Wunsch

**Warum.** Frühere Versionen legten beim Öffnen automatisch Tabs an. Das war unübersichtlich. Jetzt öffnet Tippen ein Tool leer, und nur wer ausdrücklich mehrere Stände nebeneinander braucht, erzeugt Tabs (D16).

**Wie.** Ein **Tab** ist ein offenes Tool, das der Nutzer bewusst festgehalten hat. Er hat eine eigene ID, ein eigenes Modell und einen eigenen Stand. Verwaltet wird die Liste vom [`TabsController`](#tabscontroller-tabs-verwalten).

| Aktion | Adresse | Ergebnis |
|---|---|---|
| Tool antippen (Liste, Suche, Startseite, Favoriten) | `/tool/<id>` | leer, **kein** Tab |
| "Fortsetzen" | `/tool/<id>?_resume=1` | letzter Stand, kein Tab |
| "In neuem Tab öffnen" | `/tool/<id>?_tab=<tabId>` | neuer Tab (leer oder mit aktuellem Stand) |
| "Tab kopieren" | `/tool/<id>?_tab=<neue tabId>` | neuer Tab direkt hinter dem Original |
| Tab-Karte antippen | `/tool/<id>?_tab=<tabId>` | vorhandener Tab |
| Link | `/tool/<id>?<feld>=<wert>` | kein Tab |

### `TabsController`: Tabs verwalten

`TabsController` ist ein `ChangeNotifier` (siehe [Zustand teilen](30-flutter-grundlagen.md#2-zustand-teilen-changenotifier-valuenotifier-inheritednotifier)) und bildet die Tab-Liste ab. Er wird über `TabsScope` bereitgestellt. Nur die Aktionen unten legen Tabs an oder schließen sie. Der `ToolHost` ruft nur `update`, `attach` und `release` für den eigenen Tab auf.

**Alle Aktionen mit ihrer Folge:**

| Aktion | Auslöser | Aufruf | Folge |
|---|---|---|---|
| Öffnen leer | Tippen auf Zeile, Kachel, Karte; "Leer öffnen"; Suchtreffer | Route `/tool/<id>` | Standardwerte, kein Tab. Ein vorhandener Tab desselben Tools bleibt unverändert. |
| Fortsetzen | Pille, Kachel "Zuletzt benutzt" | Route `/tool/<id>?_resume=1` | letzter Stand, kein Tab. Ohne gespeicherten Stand gibt es den Eintrag nicht. |
| In neuem Tab öffnen | Optionen-Sheet, Mehr-Sheet | `tabs.open(id, ...)` | legt **immer** einen neuen Tab an. Aus der Liste leer, aus dem Tool mit dem aktuellen Stand. Zähler +1. |
| Tab kopieren | Mehr-Sheet, Knopf "Kopie" | `tabs.copy(tabId)` | neuer Tab direkt hinter dem Original mit demselben Stand. Hinweis "Tab kopiert", die aktuelle Seite bleibt. Zähler +1. |
| Wechseln | Karte, Seitenleiste, Spalte "Offene Tools" | `tabs.focus(tabId)` | macht den Tab aktuell. Der alte Host wird entladen. |
| Schließen | ✕ | `tabs.close(tabId)` | ohne Rückfrage. Ein nicht leerer Stand landet im Verlauf (`tabClosed`). Zähler −1. |
| Alle schließen | Knopf auf der Tabs-Seite | `tabs.closeAll()` | ohne Rückfrage, jeder nicht leere Stand landet im Verlauf, Hinweis "Alle Tools geschlossen". |
| Liste voll | Öffnen oder Kopieren bei 20 Tabs | `open`/`copy` liefern `null` | Hinweis "Maximal 20 Tabs. Schließe einen Tab." Nichts wird angelegt, geschlossen oder navigiert. |
| App-Start | Neustart | `loadTabs` | Liste wird wiederhergestellt, kein Tab ist angezeigt. Tabs werden nie automatisch geschlossen. |

```dart
// app/open_tool.dart (shortened): the only places where tabs are created or closed.
void openToolInNewTab(BuildContext context, String toolId, {ToolModel? from, bool replace = false}) {
  final tabs = TabsScope.of(context, listen: false);     // write access: no rebuild needed

  // open() ALWAYS creates a new tab and never focuses an existing one.
  // With a snapshot the new tab starts with the current inputs, without it starts empty.
  final tab = tabs.open(
    toolId,
    snapshot: from?.snapshot(),
    sensitive: from?.sensitiveSnapshot(),   // memory only, never persisted
  );

  if (tab == null) {
    // The list is full (maxTabs = 20). Nothing was created, so do NOT navigate.
    showGcwSnack(context, context.l10n.tabsLimitReached(StorageLimits.maxTabs));
    return;
  }

  final route = '/tool/$toolId?_tab=${tab.id}';
  replace ? context.pushReplacement(route) : context.push(route);   // from a tool: replace; from a list: push
}

void copyTab(BuildContext context, String tabId) {
  final tabs = TabsScope.of(context, listen: false);
  final copy = tabs.copy(tabId);             // inserted directly behind the original; flushes the source host first
  if (copy == null) {
    showGcwSnack(context, context.l10n.tabsLimitReached(StorageLimits.maxTabs));
    return;
  }
  showGcwSnack(context, context.l10n.tabsCopied);        // stay on the current page
}

void focusTab(BuildContext context, TabEntry t) {
  TabsScope.of(context, listen: false).focus(t.id);      // marks it current, sets touchedAt
  context.push('/tool/${t.toolId}?_tab=${t.id}');
}

void closeAllTabs(BuildContext context) {
  TabsScope.of(context, listen: false).closeAll();       // no confirmation; non-empty tabs go to the history
  showGcwSnack(context, context.l10n.tabsAllClosed);
}
```

**Ablauf: "In neuem Tab öffnen" aus dem Tool-Menü.**

1. Der Nutzer hat in "Caesar" den Text "Hello" eingegeben und wählt im Mehr-Sheet "In neuem Tab öffnen".
2. `tabs.open('caesar', snapshot: …)` legt Tab `tk3x…` mit dem aktuellen Stand an. Der Zähler in der Navigation springt auf 1.
3. Die Route `/tool/caesar?_tab=tk3x…` ersetzt die aktuelle Seite. Der Router erzeugt einen neuen `ToolHost` mit `tabId`.
4. Der Host findet den Tab, stellt dessen Stand wieder her und ruft `tabs.attach(tabId, flush)`. Der Tab ist jetzt der aktuelle.
5. Jede weitere Eingabe aktualisiert den Tab über `tabs.update` (entprellt). Beim Verlassen schreibt der Tab **nichts** in den Verlauf, aber `tabs.release` nimmt den Host heraus.
6. Später schließt der Nutzer den Tab mit ✕: `tabs.close` ruft vorher den Flush des Hosts, entfernt den Tab und committet genau einen Verlaufseintrag `tabClosed`.

**Worauf achten.**

- Der Host legt nie einen Tab an und schließt nie einen.
- Eine unbekannte `_tab` (anderes Fenster, anderes Gerät) wird still ignoriert. Das Tool startet ohne Tab.
- Ist die Liste voll (`maxTabs`, heute 20), liefern `open` und `copy` `null`. Die UI zeigt den Hinweis und verdrängt nie einen Tab.
- Mit `_tab` und `_resume` zugleich gilt `_tab`.
- `allowTabs: false` in der Definition entfernt die Tab-Einträge für dieses Tool. Die Einstellung "Tabs" bleibt davon getrennt: Tab-Funktionen erscheinen nur, wenn **beide** an sind.
- `_tab` und `_resume` kommen nie in einen geteilten Link. Ein Link mit `_tab` ist auf einem anderen Gerät wirkungslos.
- Zwei Browserfenster teilen die Tab-Liste. Es gilt "letzter Schreiber gewinnt", ohne Zusammenführen.
- Bei einem Tab-Wechsel wird der Host entladen. Ein laufender Job wird abgebrochen, die Eingaben bleiben, das Ergebnis wird neu berechnet.
- Sensible Werte eines Tabs liegen nur im Arbeitsspeicher. Nach einem Neustart zeigt die Karte "Vertrauliche Eingaben wurden nicht gespeichert".
- Ein Stand über 16 KiB bleibt im Arbeitsspeicher vollständig, die Datei enthält nur eine Markierung. Die Karte warnt "Zu groß, nach Neustart leer".

Spezifikation: `03-framework.md` §9.2 und §12.3, `06-zustand.md` §9, `05-app-rahmen.md` §7. Bildschirme: [Tabs-Seite](50-bildschirme.md#8-tabs).

## 5. App-Zwischenablage

**Warum.** Beim Lösen wandern Texte oft zwischen Tools. Das System kennt nur einen Eintrag. Die App-Zwischenablage hält mehrere Einträge, auch im Web, wo der Browser das Lesen der Systemzwischenablage einschränkt (D7).

**Wie.** Mehrere Bausteine arbeiten zusammen:

| Baustein | Aufgabe |
|---|---|
| [`ClipboardService`](#clipboardservice-eintrage-verwalten) (`core/clipboard/`, reines Dart) | verwaltet `ClipboardEntry(id, text, created)`, neueste zuerst |
| `ClipboardAdapter` (`platform/clipboard/`) | schreibt und liest die Systemzwischenablage |
| `ClipboardScope` | stellt den Dienst im Baum bereit |
| [`GcwClipboardSheet`](44-katalog-dialoge.md#gcwclipboardsheet) (`showGcwClipboardSheet`) | Sheet mit den Einträgen |
| [`GcwPasteButton`](45-katalog-aktionen.md#gcwpastebutton) | sichtbarer Knopf im Eingabefeld |
| Seite `clipboard_editor` | eigene Editor-Seite (`placement: linkOnly`) |

### `ClipboardService`: Einträge verwalten

`ClipboardService` hält die Liste der App-Einträge und kennt zwei Seiten: die **App-Einträge** (gespeichert im `KeyValueStore` unter `data.clipboard.items`) und die **Systemzwischenablage** (über den `ClipboardAdapter`).

```dart
// Interface of the service (core/clipboard/clipboard_service.dart, pure Dart, no Flutter import)
abstract interface class ClipboardService {
  List<ClipboardEntry> get entries;            // newest first, pruned by max_items / keep_days
  Stream<List<ClipboardEntry>> get changes;
  Future<void> copy(String text);              // system clipboard AND app entry
  Future<String?> pasteFromDevice();           // system text, also stored as app entry
  void remember(String text);                  // app entry only, moves a duplicate to the front
  void update(String id, String text);         // used by the editor page
  void remove(String id);
  void clear();
}
```

Wie die Bausteine im Alltag zusammenspielen:

```dart
// 1. COPY: GcwResult calls this when the user taps "Copy".
//    The text lands in the system clipboard AND in the app list.
Future<void> onCopy(BuildContext context, String text) async {
  final clipboard = ClipboardScope.of(context, listen: false);
  try {
    await clipboard.copy(text);                      // the text is cut to 20 KB at a character boundary
    if (context.mounted) showGcwSnack(context, context.l10n.commonCopied);
  } on AppException catch (e) {
    // e.g. the browser refused: report as a snack, never as a dialog
    if (context.mounted) showGcwErrorSnack(context, e);
  }
}

// 2. PASTE with the visible button: opens the sheet and writes the chosen text into the field.
Future<void> onPasteButton(BuildContext context, ToolField<String> field) async {
  final text = await showGcwClipboardSheet(context);  // null = closed without choice
  if (text != null) field.value = text;               // the sheet already moved the entry to the front
}

// 3. A menu entry for long press and right click is added by gcwTextContextMenuBuilder:
//    standard entries (Cut, Copy, Paste, Select all) and, behind "Paste", the entry "Zwischenablage…".
//    A tool never builds this menu itself. It only sets contextMenuBuilder: gcwTextContextMenuBuilder.
```

**Ablauf: Text von einem Tool in ein anderes übernehmen.**

1. In "Base64" tippt der Nutzer im Ergebnis auf "Kopieren". Der Text kommt in die Systemzwischenablage und als neuer erster Eintrag in die App-Zwischenablage.
2. Er öffnet "Caesar". Im Eingabefeld sind drei Wege möglich:
   - **System-Einfügen** (Tastatur, Strg+V, Menü "Einfügen"): fügt den Systemtext ein.
   - **Knopf im Feld** (Einfügen-Symbol, 48 dp): öffnet das Sheet. Zeile 1 ist "Aus der Geräte-Zwischenablage", darunter die App-Einträge. Tippen auf einen Eintrag fügt ihn ein und schiebt ihn nach vorn.
   - **Langdruck oder Rechtsklick**: Menü mit "Zwischenablage…" hinter "Einfügen". Es öffnet dasselbe Sheet.
3. Im Sheet gibt es "Bearbeiten…". Es öffnet die Seite `clipboard_editor` (Route `/tool/clipboard_editor`) mit dem Volltext zum Ändern. Die Seite erzeugt keinen Verlaufseintrag.
4. Einträge löscht man einzeln (Papierkorb) oder mit "Alle löschen" (mit Rückfrage).

**Sonderfälle: Web.**

| Situation | Verhalten |
|---|---|
| Browser erlaubt Lesen der Systemzwischenablage nicht (`clipboardRead` fehlt) | Der Knopf bietet ein Einfügefeld an ("Strg+V"). Die App-Einträge funktionieren trotzdem. |
| Rechtsklick im Textfeld | Der Start sperrt das Browsermenü (`BrowserContextMenu.disableContextMenu()`), damit das App-Menü erscheint. Der Knopf im Feld bleibt der Weg ohne rechte Maustaste. |
| Zugriff auf `read()` | nur nach einer Nutzergeste (Tippen, Klick) |
| Lesen scheitert im Sheet | Zeile 1 zeigt den Fehler, die App-Einträge bleiben nutzbar, Hinweis "Zum Einfügen aus dem Gerät Strg+V benutzen". |

**Worauf achten.**

- Ein Eintrag wird auf 20 KB gekürzt (an einer Zeichengrenze). Standard: höchstens 10 Einträge (einstellbar 1 bis 50), höchstens 7 Tage (1 bis 365). Beim Start und nach jedem Einfügen wird aufgeräumt.
- Speicherort ist der `KeyValueStore` (`data.clipboard.items`), **unverschlüsselt**. Der Hilfetext sagt das.
- Die Systemzwischenablage selbst wird nie gespeichert. Felder mit `sensitive` schreiben nie in die App-Zwischenablage.
- Der Eintrag "Zwischenablage…" steht hinter "Einfügen". Fehlt dieses (Plattform ohne System-Eintrag), wird er am Ende angehängt.
- Filtert ein Feld Zeichen heraus (`inputType`, `mask`), zeigt es einmal einen Hinweis und fügt nur den gültigen Teil ein.
- Alte Einträge der früheren Version `{text, created}` bekommen beim Import eine ID, neueste zuerst, auf 20 KB gekürzt.
- Die Zwischenablage-Sammlung ist die einzige, bei der der neue Eintrag nie abgelehnt wird: Bei Überschreiten der Größengrenze entfernt der Dienst die ältesten.

Spezifikation: `06-zustand.md` §10.3, `04-ui-kit.md` §6.6 und §1.12, `08-web-und-plattform.md` §5 und §8. Bildschirme: [Zwischenablage](50-bildschirme.md#10-zwischenablage).

## 6. Teilen-Link und Deeplinks

**Warum.** Ein Link soll ein Tool mit vorausgefüllten Eingaben öffnen, im Browser genauso wie in der App (D10). Nur https-Links funktionieren auch ohne installierte App, deshalb gibt es kein eigenes Schema wie `gcwizard://`.

**Wie.** Ein Format für alles:

```
https://gcwizard.net/tool/<id>?<feld-id>=<wert>&<feld-id>=<wert>
```

| Teil | Quelle |
|---|---|
| Adresse | `AppLinks.webBase` plus [`ToolLink`](12-tool-modell.md#toollink)`.encode(definition, model)` |
| Parameternamen | die Feld-IDs, keine Zuordnungstabelle |
| Werte | `field.toWire()`; nur Felder mit `shareable && !sensitive && !isDefault` |
| Öffnen | `ToolLink.apply(model, query)` ruft `fromWire` je Feld |

### 6.1 Beispiel-URLs

| Adresse | Wirkung |
|---|---|
| `https://gcwizard.net/tool/caesar` | Caesar öffnet leer, ohne Tab |
| `https://gcwizard.net/tool/caesar?input=Hello&shift=5` | Caesar mit Text "Hello" und Verschiebung 5. Das Ergebnis erscheint sofort. |
| `https://gcwizard.net/tool/caesar?input=Hello&shift=abc` | `shift` ist ungültig und fällt auf den Standardwert 3. Keine Fehlerseite. |
| `https://gcwizard.net/tool/caesar?mode=decrypt` | Feld `mode` (Enum) mit dem `name` des Werts |
| `https://gcwizard.net/tool/caesar?foo=1` | `foo` ist kein Feld: wird ignoriert |
| `https://gcwizard.net/caesar?input=Hi` | Altform ohne `/tool`. Der Router leitet auf `/tool/caesar?input=Hi` um. |
| `https://gcwizard.net/tool/Caesar_caesar` | alter Alias. Leitet auf die kanonische ID um. |
| `https://gcwizard.net/#/caesar?input=Hi` | alter Hash-Link. Ein Skript in `index.html` schreibt ihn vor dem Start um. |
| `https://gcwizard.net/tool/gibtsnicht` | unbekannte ID: 404-Seite mit Weg zur Startseite |
| `https://gcwizard.net/tool/pi_irrationalnumbers_decimalrange` | alter Alias, öffnet das Pi-Tool (A15) |

```dart
// Building and reading a link (core/tool/tool_link.dart)
// 1. Share: build the address from the current model.
final uri = ToolLink.encode(caesarTool, model);           // /tool/caesar?input=Hello&shift=5
final shareUrl = AppLinks.webBase.resolveUri(uri);         // https://gcwizard.net/tool/caesar?...

// 2. Open: fill a fresh model from the query of the opened address.
ToolLink.apply(model, {'input': 'Hello', 'shift': 'abc'});  // shift falls back to its default (3)

// 3. Machine-readable description of all fields (web API, tests); never throws.
final doc = ToolLink.describe(model);
// [{name: input, kind: text, default: ''}, {name: mode, kind: choice, default: encrypt, choices: [...]}, ...]

// 4. Share without inputs, offered when the full address is longer than 8,000 characters.
final plain = ToolLink.encode(caesarTool, model, withInputs: false);   // /tool/caesar
```

### 6.2 Was bei einem Klick auf den Link passiert

| Situation | Was passiert |
|---|---|
| Web, Link aufgerufen | Die Seite lädt, der Router öffnet `/tool/<id>`, das Tool-Modul wird nachgeladen, die Felder werden aus der Query gefüllt. Keine Willkommensseite. "Zurück" führt nach `/`. |
| Android, App installiert | Die App öffnet das Tool direkt mit den Eingaben (App Links). |
| iOS/iPadOS, App installiert | wie Android (Universal Links) |
| App läuft schon | Der Router ersetzt die Seiten. Die bisherige Ansicht speichert vorher ihren Stand. Der Link öffnet **keinen Tab**. Offene Tabs bleiben unverändert. |
| App nicht installiert | Der Browser öffnet die Web-Version. Das ist normal, kein Fehler. |
| Alter Hash-Link | öffnet **immer** die Web-Version (der Teil nach `#` erreicht App Links nicht), die dann umschreibt |

**Ablauf beim Teilen:**

1. Der Nutzer tippt in der Aktionsleiste auf "Teilen". Das Sheet zeigt den Link und den Schalter "Eingaben mitsenden" (letzte Wahl gespeichert).
2. `ToolLink.encode` baut die Adresse. Ausgelassen werden Felder mit `sensitive`, `shareable: false` und Standardwert sowie Assets, Ergebnisse und Verlauf.
3. Das System-Teilen-Blatt öffnet sich (Fähigkeit `share`). Wo es fehlt (Web ohne Web Share API), kopiert "Teilen" den Link.

**Worauf achten.**

- Tool-Aliase und alte Formen bleiben gültig: `/<id-oder-alias>` ohne `/tool`, alte `longId`, alte Hash-Links `/#/<id>?…`.
- **Job-Tools** (lange Rechnungen) starten bei einem Link **nicht** automatisch. Die Eingaben sind gefüllt, der Startknopf hat den Fokus. Ein Link löst keine minutenlange Rechnung auf fremden Geräten aus.
- `encode` kürzt nie. Über 8 000 Zeichen bietet das Teilen-Sheet zusätzlich "Link ohne Eingaben" an.
- Die Abwehr sensibler Felder liegt im **Erzeugen**. Beim Öffnen setzt `apply` auch einen Wert, der in der Query steht.
- Unbekannte Parameter ändern nichts. Eine unbekannte Tool-ID zeigt die 404-Seite mit Weg zur Startseite.
- Der Router leitet `/tool/<alias>` auf die kanonische ID und `/tool/<gruppen-id>` auf `/group/<id>` um (Query bleibt).
- Die App Links gelten nur für den Pfad `/tool/*`. Dafür liegen Dateien auf dem Server (Android `assetlinks.json`, iOS `apple-app-site-association`). Details: `08-web-und-plattform.md` §2.
- Die Prüfung auf echten Geräten und in In-App-Browsern (Messenger) ist offen und wird beim Projektstart gemacht (Spike S6).

Spezifikation: `03-framework.md` §11 und §12, `08-web-und-plattform.md` §1 bis §3. Weiter: [`ToolLink` im Detail](12-tool-modell.md#toollink), [Teilen-Sheet](50-bildschirme.md#72-teilen), [`GcwShareSheet`](44-katalog-dialoge.md#gcwsharesheet).

## 7. Lazy-Loading

**Warum.** Mit über tausend Werkzeugen wäre die Web-Startdatei sonst sehr groß. Liste, Suche, Favoriten und Links brauchen aber nur Titel und IDs, nicht den Tool-Code (D11).

**Wie.**

| Wird sofort geladen | Wird beim Öffnen nachgeladen |
|---|---|
| `core/`, `ui_kit/`, `app/` | Modell, View und `logic/` eines Tools |
| `ToolEntry` aller Tools | Familien-Bibliothek (alle Mitglieder gemeinsam) |
| Lokalisierung | Datensatz einer Symboltabelle |
| `SelectionGroup`s (nur Daten) | |

Ein [`ToolEntry`](12-tool-modell.md#toolentry) trägt den leichten Teil (ID, Kategorie, Texte, Aliase, Fähigkeiten) und eine Funktion `load`, die die volle [`ToolDefinition`](12-tool-modell.md#tooldefinition) liefert. Der Generator `tool/gen_tool_entries.dart` erzeugt die Einträge mit `deferred as`. Der [`ToolLoader`](12-tool-modell.md#toolloader) zeigt auf `/tool/:id` sofort den Rahmen mit Titel und Ladebalken und baut danach den `ToolHost`. Der Mechanismus dahinter, ein `deferred`-Import, ist auf der Seite [Flutter-Grundlagen](30-flutter-grundlagen.md#7-deferred-imports) erklärt.

```dart
// lib/tools/generated/tool_entries.g.dart (generated, excerpt). Never edit by hand.
// "deferred as" tells the compiler: put this library into its own part file (web).
import '../cryptography/caesar/definition.dart' deferred as t_caesar;

ToolEntry(
  id: 'caesar',
  category: ToolCategory.cryptography,
  aliases: const ['Caesar_caesar'],
  // The light part: texts are available without loading any tool code.
  texts: (l) => ToolTexts(title: l.toolCaesarTitle, description: l.toolCaesarDescription),
  // The heavy part: only runs when the user opens the tool.
  load: () async {
    await t_caesar.loadLibrary();          // web: downloads the part file; app and tests: returns at once
    return t_caesar.caesarTool;            // the full ToolDefinition
  },
),
```

Wie die Registry das Laden absichert:

```dart
// ToolRegistry.load (simplified): one Future per tool, failures are NOT remembered
final _loading = <String, Future<ToolDefinition<ToolModel>>>{};

Future<ToolDefinition<ToolModel>> load(String id) {
  final entry = byIdOrAlias(id)!;
  // Parallel callers (e.g. two tabs of the same tool) share the same Future.
  return _loading[entry.id] ??= entry.load().catchError((Object e, StackTrace s) {
    // A failed load must not stay in the cache, otherwise "Retry" would show the same error forever.
    _loading.remove(entry.id);
    log.e('tool load failed', scope: 'tool:${entry.id}');       // raw error only in the log
    throw AppIoException(IoKind.network, retryable: true);       // the user never sees the raw text
  });
}
```

**Ablauf: Nutzer öffnet im Web `/tool/caesar`.**

1. Der Router liest nur den `ToolEntry` ("caesar" existiert, Titel bekannt). Er baut den `ToolLoader` mit `key: ValueKey(uri)`.
2. Der Loader zeigt sofort den Rahmen mit Titel und `LinearProgressIndicator`. Im `initState` entsteht **einmal** das `Future` aus `registry.load('caesar')`.
3. Der Browser lädt die Teildatei. Dann liefert `load` die Definition.
4. Der Loader baut `ToolHost(definition, initial, resume, tabId, extra, frameBuilder: ToolScaffold(...))`. Der Host erzeugt das Modell und folgt dem [Lebenszyklus](#3-lebenszyklus-und-speichern).
5. Scheitert Schritt 3 (offline), bleibt der Rahmen stehen, und im Toolbereich erscheint [`GcwErrorView`](42-katalog-ausgabe.md#gcwerrorview) mit "Erneut versuchen". Der Knopf ersetzt das `Future` und lädt neu.

**Worauf achten.**

- Aus `core/`, `ui_kit/` und `app/` darf nur importiert werden: `tools/registry.dart`, `tools/generated/tool_entries.g.dart`, `tools/generated/selection_groups.g.dart`. Andere Importe von Tool-Code würden das Nachladen aushebeln.
- Tools importieren **einander nie**. Übergabe nur über Route und `extra`. Gemeinsamer Code liegt in `lib/tools/<kategorie>/_common/`.
- Verzögert wird nur im Web. In App und Tests liefert `load` sofort.
- `ToolRegistry.load` lädt eine Definition einmal. Parallele Aufrufer teilen ein `Future`. Ein **Fehlschlag wird nicht gemerkt**, sonst wirkte "Erneut versuchen" nicht.
- Ladefehler (offline, fehlende Teildatei) werden zu `AppIoException(network, retryable: true)`. Der Rahmen bleibt. Den Rohtext des Fehlers sieht der Nutzer nie.
- Das `Future` entsteht einmal im State. Drehen oder Theme-Wechsel startet das Laden nicht neu. Ein anderer Link (anderer `ValueKey`) lädt neu.
- Ein Test prüft je Eintrag, dass Texte, `allowTabs`, `subRoutePaths`, ID und `placement` des Eintrags gleich denen der geladenen Definition sind. Sonst zeigte die Liste andere Daten als das Tool.
- Server: Alle Teildateien von `build/web` müssen mit hochgeladen werden. Die Aufteilung (je Tool oder je Kategorie) wird beim Projektstart gemessen (Spike S8).

Spezifikation: `03-framework.md` §5 und §10, `01-architektur.md` §4.2, `08-web-und-plattform.md` §4. Weiter: [`ToolEntry`](12-tool-modell.md#toolentry), [`ToolLoader`](12-tool-modell.md#toolloader), [`ToolRegistry`](12-tool-modell.md#toolregistry).
