# Flutter-Grundlagen für dieses Projekt

Diese Seite erklärt, was Teammitglieder ohne Flutter- oder Material-3-Erfahrung brauchen, um den Code zu lesen. Sie nennt nur, was GC Wizard tatsächlich verwendet. Zu jedem Baustein steht ein kurzes Beispiel und **in welchem Gcw-Baustein** er steckt. Tool-Autoren benutzen fast nie die Flutter-Widgets direkt, sondern die `Gcw*`-Bausteine aus `lib/ui_kit/` (Katalog: [Objektkatalog](40-objektkatalog.md)). Zum Nachlesen führen Links auf die offizielle Dokumentation: [Flutter-Dokumentation](https://docs.flutter.dev/), [API-Referenz](https://api.flutter.dev/), [Dart-Sprachtour](https://dart.dev/language), [Material 3](https://m3.material.io/).

> **Achtung:** Material-Widgets kommen aus `package:material_ui/material_ui.dart`, nicht aus `package:flutter/material.dart`. Der Import `flutter/material.dart` und die Option `useMaterial3: false` sind verboten (ARC-3).

Die Seite hat zehn Abschnitte:

| Nr. | Thema | Wofür im Projekt |
|---|---|---|
| [1](#1-widgets-und-state) | Widgets, `BuildContext`, State | jede View |
| [2](#2-zustand-teilen-changenotifier-valuenotifier-inheritednotifier) | `ChangeNotifier`, `ValueNotifier`, `InheritedNotifier` | Felder, Modelle, Repositories, Scopes |
| [3](#3-material-3-material_ui-theme) | Material 3, Theme, `ColorScheme` | Farben und Formen ([Design](20-design.md)) |
| [4](#4-die-wichtigsten-material-widgets-und-wo-sie-im-projekt-stecken) | Material-Widgets und ihre Gcw-Bausteine | Eingabe, Listen, Sheets |
| [5](#5-routing-mit-go_router) | `GoRouter` | Links und Navigation |
| [6](#6-texte-gen-l10n-und-arb) | gen-l10n und ARB | Texte, Sprachen |
| [7](#7-deferred-imports) | `deferred as` | Lazy-Loading im Web |
| [8](#8-isolates-und-compute) | Isolates | lange Rechnungen |
| [9](#9-tests-testwidgets-und-widgettester) | `testWidgets` | Tests |
| [10](#10-weitere-begriffe-die-im-code-vorkommen) | `Key`, `sealed class`, Record und mehr | Code lesen |

## 1. Widgets und State

Alles in Flutter ist ein **Widget**: eine unveränderliche Beschreibung eines Stücks Oberfläche. Flutter baut daraus einen Baum und zeichnet ihn. Ändert sich etwas, baut Flutter die betroffenen Widgets neu auf. Das ist billig, solange `build` keine Nebenwirkungen hat. Offizielle Einführung: [Introduction to widgets](https://docs.flutter.dev/ui/widgets-intro).

| Art | Wann | Beispiel im Projekt |
|---|---|---|
| `StatelessWidget` | Anzeige hängt nur von den Parametern ab | `GcwText`, `GcwChoice` |
| `StatefulWidget` + `State` | das Widget hält Zustand, der sich ändert (Controller, Fokus, Timer) | `GcwTextInput` (Textcontroller), `ToolHost` |
| `build(BuildContext)` | beschreibt den Teilbaum; läuft oft, muss billig und frei von Nebenwirkungen sein | jede View |
| `setState` | zeichnet ein `StatefulWidget` neu | **nicht in Tool-Views**: Eingabezustand liegt im Modell |

### `StatelessWidget`: Anzeige ohne eigenen Zustand

Ein `StatelessWidget` ist eine reine Funktion seiner Parameter. Gleiche Eingabe, gleiche Anzeige. Es hat keinen eigenen Zustand, den es ändern könnte. Die meisten Teile einer Tool-View sind so gebaut. Nachlesen: [StatelessWidget](https://api.flutter.dev/flutter/widgets/StatelessWidget-class.html).

```dart
// A tool view is a plain build function over the model. No setState, no controllers.
class Rot13Input extends StatelessWidget {
  const Rot13Input({super.key, required this.model});    // const: Flutter can skip rebuilding it
  final Rot13Model model;

  @override
  Widget build(BuildContext context) {
    // The Gcw block binds the field itself. This widget owns nothing.
    return GcwTextInput(field: model.input, label: context.l10n.commonInput);
  }
}
```

Gcw-Bausteine dieser Art: [`GcwText`](42-katalog-ausgabe.md#gcwtext), [`GcwChoice`](41-katalog-eingabe.md#gcwchoice), [`GcwCard`](43-katalog-struktur.md#gcwcard).

### `StatefulWidget`: Anzeige mit eigenem Zustand

Ein `StatefulWidget` hat ein zweites Objekt, den `State`. Der `State` überlebt Neubauten und besitzt Dinge mit Lebensdauer: Textcontroller, Fokusknoten, Timer, ein `Future`. Er muss sie in `dispose` freigeben. Nachlesen: [StatefulWidget](https://api.flutter.dev/flutter/widgets/StatefulWidget-class.html) und der [Lebenszyklus des State](https://api.flutter.dev/flutter/widgets/State-class.html).

```dart
// A Gcw block that owns a TextEditingController (simplified from GcwTextInput)
class FieldTextInput extends StatefulWidget {
  const FieldTextInput({super.key, required this.field});
  final ToolField<String> field;
  @override
  State<FieldTextInput> createState() => _FieldTextInputState();
}

class _FieldTextInputState extends State<FieldTextInput> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.field.value);
    widget.field.addListener(_fieldChanged);                // model -> text field (e.g. after "reset")
  }

  void _fieldChanged() {
    // Only write when the text differs, otherwise the cursor jumps to the start.
    if (_controller.text != widget.field.value) _controller.text = widget.field.value;
  }

  @override
  void dispose() {
    widget.field.removeListener(_fieldChanged);              // always undo what initState did
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
        controller: _controller,
        onChanged: (text) => widget.field.value = text,      // text field -> model
      );
}
```

Gcw-Bausteine mit State: [`GcwTextInput`](41-katalog-eingabe.md#gcwtextinput) (Textcontroller), [`GcwTask`](42-katalog-ausgabe.md#gcwtask) (laufende Aufgabe).

### `BuildContext`: die Position im Baum

`BuildContext` ist die Position eines Widgets im Baum. Über ihn findet man Theme, Lokalisierung und Scopes (`Theme.of(context)`, `context.l10n`, `SettingsScope.of(context)`). Der Kontext gehört zu einem Widget, das nach einem `await` schon aus dem Baum entfernt sein kann. Darum gilt: erst `if (!context.mounted) return;`, dann benutzen. Der Lint `use_build_context_synchronously` ist aktiv.

```dart
Future<void> onCopyPressed(BuildContext context, String text) async {
  await ClipboardScope.of(context, listen: false).copy(text);   // the await can take a while
  if (!context.mounted) return;                                  // the page may have been closed meanwhile
  showGcwSnack(context, context.l10n.commonCopied);              // now it is safe to use the context
}
```

## 2. Zustand teilen: ChangeNotifier, ValueNotifier, InheritedNotifier

Flutter hat kein eingebautes "Datenbank-Objekt für die Oberfläche". Es gibt drei kleine Bausteine, aus denen dieses Projekt seinen Zustand baut. Das Paket `provider` ist gestrichen (D2).

| Begriff | Bedeutung | Im Projekt |
|---|---|---|
| `Listenable` | Objekt, das Hörer benachrichtigen kann | Oberbegriff |
| `ChangeNotifier` | hat `notifyListeners()` | `ToolModel`, alle Repositories, `TabsController` |
| `ValueNotifier<T>` | `ChangeNotifier` mit einem Wert `value` | `ToolField<T>`, `ToolAssetSlot` |
| `ListenableBuilder`, `ValueListenableBuilder` | bauen einen Teilbaum neu, wenn sich der Notifier ändert | Bausteine binden so ihr Feld |
| `InheritedWidget` | reicht Daten im Baum nach unten; Nachfahren holen sie per `of(context)` | `AppServicesScope` |
| `InheritedNotifier<T>` | `InheritedWidget`, das zusätzlich auf einen Notifier hört und Abhängige neu baut | `SettingsScope`, `HistoryScope`, `TabsScope` … |

### `ChangeNotifier`: Hörer benachrichtigen

Ein `ChangeNotifier` führt eine Liste von Hörern. Ändert sich sein Zustand, ruft er `notifyListeners()`, und jeder Hörer läuft. Im Projekt sind alle Modelle und Repositories solche Notifier. Nachlesen: [ChangeNotifier](https://api.flutter.dev/flutter/foundation/ChangeNotifier-class.html), [Zustandsverwaltung](https://docs.flutter.dev/data-and-backend/state-mgmt/simple).

```dart
// A tiny repository: state + notifyListeners. This is the shape of all repositories.
class FavoritesRepository extends ChangeNotifier {
  final _ids = <String>{};

  bool isFavorite(String toolId) => _ids.contains(toolId);

  void toggle(String toolId) {
    if (!_ids.remove(toolId)) _ids.add(toolId);
    notifyListeners();                      // everyone who listens rebuilds: the star, the list, the home block
  }
}
```

Im Projekt: [`ToolModel`](12-tool-modell.md#toolmodel) (benachrichtigt bei jeder Feldänderung), [`TabsController`](10-konzepte.md#tabscontroller-tabs-verwalten), `SettingsRepository` (siehe [Speicherschicht](11-konzepte-rahmen.md#13-speicherschicht-repositories-und-scopes)).

### `ValueNotifier`: ein Wert, der sich beobachten lässt

Ein `ValueNotifier<T>` ist ein `ChangeNotifier` mit genau einem Wert. Zuweisen an `value` benachrichtigt die Hörer, aber nur, wenn sich der Wert ändert. Ein [`ToolField<T>`](12-tool-modell.md#toolfield) ist ein `ValueNotifier<T>` mit zusätzlicher ID, Standardwert und Grenzen. Nachlesen: [ValueNotifier](https://api.flutter.dev/flutter/foundation/ValueNotifier-class.html), [ValueListenableBuilder](https://api.flutter.dev/flutter/widgets/ValueListenableBuilder-class.html).

```dart
// Pure view state that is NOT stored (page of a pager, filter text): a plain ValueNotifier
final page = ValueNotifier<int>(1);

// The builder rebuilds only this subtree when page.value changes.
ValueListenableBuilder<int>(
  valueListenable: page,
  builder: (context, value, _) => Text('Page $value'),
);

page.value = 2;        // listeners run
page.value = 2;        // same value: nothing happens

// A tool field works the same way, plus id, default and limits:
final shift = model.shift;                 // ToolField<int>
shift.value = 7;                           // the model notifies, the view rebuilds, the host saves
```

Bausteine mit `ValueNotifier`: [`GcwPager`](41-katalog-eingabe.md#gcwpager) (Seite), [`GcwSwitch`](41-katalog-eingabe.md#gcwswitch) und jedes andere Eingabe-Widget (über sein Feld).

### `InheritedNotifier`: Notifier im Baum bereitstellen

Ein `InheritedNotifier<T>` ist ein `InheritedWidget`, das einen Notifier trägt. Jedes Widget darunter findet ihn mit `XScope.of(context)`. Es baut neu, wenn der Notifier `notifyListeners` ruft, aber nur diese Widgets, nicht der ganze Baum. Das Muster im Projekt: Ein **Repository** ist ein `ChangeNotifier`. Ein **Scope** ist ein `InheritedNotifier`, der es bereitstellt. Für reine Schreibzugriffe gilt `of(context, listen: false)`, damit nichts unnötig neu gebaut wird. Nachlesen: [InheritedNotifier](https://api.flutter.dev/flutter/widgets/InheritedNotifier-class.html).

```dart
// core/storage: the scope pattern in short
class SettingsScope extends InheritedNotifier<SettingsRepository> {
  const SettingsScope({super.key, required SettingsRepository repository, required super.child})
      : super(notifier: repository);

  static SettingsRepository of(BuildContext context, {bool listen = true}) {
    // dependOn... registers a dependency: the caller rebuilds when the notifier fires.
    // getInherited... only looks up: use it in event handlers.
    final scope = listen
        ? context.dependOnInheritedWidgetOfExactType<SettingsScope>()
        : context.getInheritedWidgetOfExactType<SettingsScope>();
    assert(scope != null, 'SettingsScope missing above this widget');
    return scope!.notifier!;
  }
}

// In a view: read and listen
final level = SettingsScope.of(context).get(fontLevel);
// In a handler: write only
SettingsScope.of(context, listen: false).set(fontLevel, 'large');
```

**Ablauf: Was passiert, wenn ein Nutzer einen Favoriten setzt?**

1. Der Stern ruft `FavoritesScope.of(context, listen: false).toggle(id)`.
2. `toggle` ändert die Menge und ruft `notifyListeners()`.
3. Der `InheritedNotifier` gibt das weiter. Alle Widgets, die `FavoritesScope.of(context)` mit `listen: true` benutzt haben, bauen neu: der Stern, die Liste "Favoriten", der Startseitenblock.
4. Widgets ohne Abhängigkeit bleiben unberührt.

## 3. Material 3, `material_ui`, Theme

**Material 3** ist das Designsystem von Google. Das Projekt nutzt es über das Paket `material_ui` (Version exakt gepinnt, weil es wöchentlich erscheint). Das Aussehen steuert ein `ThemeData`. Das Design selbst (Farben, Formen, Schrift) beschreibt die Seite [Design](20-design.md), hier stehen die Flutter-Begriffe.

| Begriff | Was es ist | Im Projekt |
|---|---|---|
| `ColorScheme` | Satz benannter Farbrollen (`primary`, `onPrimary`, `surface`, `onSurface`, `outline`, `error` …) | entsteht aus `ColorScheme.fromSeed(seedColor: #FF9800)`, danach überschreibt `copyWith` jede Rolle mit dem Palettenwert |
| `ThemeData` | Farben, Schrift, Component-Themes | `buildTheme(Brightness)` in `core/theme/gcw_theme.dart`, immer hell **und** dunkel |
| `TextTheme` | Schriftstufen (`titleLarge`, `bodyMedium`, `labelMedium` …) | Rollen `title`, `headline`, `body`, `label`, `caption` |
| `ThemeExtension<T>` | eigene Theme-Daten neben den Standardwerten | `GcwTokens` (zum Beispiel `accentText`, `fieldFill`, `hairline`) |
| Component-Themes | Standard-Aussehen je Widget-Art (`inputDecorationTheme`, `segmentedButtonTheme`, `snackBarTheme`, `switchTheme` …) | setzen Farben, Radien und Linien aus der Palette |

### `ColorScheme`: Farbrollen von Material 3

Ein `ColorScheme` ist eine Tabelle von **Rollen**: `primary` (Hauptfarbe), `onPrimary` (Schrift darauf), `surface` (Flächen), `onSurface` (Schrift darauf), `outline` (Rahmen), `error` und weitere. Widgets fragen nach der Rolle, nicht nach einem Wert. Dadurch wechselt die ganze App zwischen hell und dunkel, ohne dass ein Widget davon weiß. Nachlesen: [ColorScheme](https://api.flutter.dev/flutter/material/ColorScheme-class.html), [Color system (Material 3)](https://m3.material.io/styles/color/roles).

```dart
// Reading roles in a widget. Never write a colour value here.
Widget buildHint(BuildContext context, String text) {
  final scheme = Theme.of(context).colorScheme;
  return DecoratedBox(
    decoration: BoxDecoration(
      color: scheme.surface,                              // card colour: white (light) / dark grey (dark)
      border: Border.all(color: scheme.outline),          // border of interactive elements
    ),
    child: Text(text, style: TextStyle(color: scheme.onSurface)),   // text on that surface
  );
}
```

Die Zuordnung Palette → Rolle steht in der Tabelle der Seite [Design, 1.1](20-design.md#11-palette-und-zuordnung). Eigene Rollen, die das `ColorScheme` nicht kennt, stehen in [`GcwTokens`](20-design.md#gcwtokens-eigene-farben-neben-dem-colorscheme).

### `ThemeData`: das ganze Theme

`ThemeData` bündelt `colorScheme`, `textTheme`, `extensions` und die Component-Themes. `buildTheme` erzeugt es. Die App-Hülle bekommt zwei Stück (`theme`, `darkTheme`) und wählt nach Einstellung. Der Code steht in [Design, 1.4](20-design.md#14-buildtheme-das-ganze-theme-an-einer-stelle). Nachlesen: [ThemeData](https://api.flutter.dev/flutter/material/ThemeData-class.html), [Themes in Flutter](https://docs.flutter.dev/cookbook/design/themes).

### `ThemeExtension`: eigene Theme-Daten

Eine `ThemeExtension<T>` hängt eigene Daten an das `ThemeData`. Sie braucht `copyWith` und `lerp` (für das weiche Umschalten hell/dunkel). Zugriff: `Theme.of(context).extension<GcwTokens>()!`. Nachlesen: [ThemeExtension](https://api.flutter.dev/flutter/material/ThemeExtension-class.html).

```dart
// Reading our own tokens next to the standard roles
final tokens = Theme.of(context).extension<GcwTokens>()!;
final border = BorderSide(color: tokens.hairline);                 // decorative 1 dp border
final linkStyle = TextStyle(color: tokens.accentText, decoration: TextDecoration.underline);
```

Zugriff: `Theme.of(context).colorScheme.primary`, `Theme.of(context).textTheme.bodyMedium`, `Theme.of(context).extension<GcwTokens>()!`. Farben und Maße werden nie fest eingetragen.

## 4. Die wichtigsten Material-Widgets und wo sie im Projekt stecken

Die Tabelle gibt den Überblick. Darunter steht zu jedem Widget ein kurzes Beispiel. Das Beispiel zeigt das Flutter-Widget **pur**. In einer Tool-View steht stattdessen der verlinkte Gcw-Baustein.

| Flutter-Widget | Gcw-Baustein |
|---|---|
| `TextField` | [`GcwTextInput`](41-katalog-eingabe.md#gcwtextinput) |
| `SegmentedButton` | [`GcwChoice`](41-katalog-eingabe.md#gcwchoice) bei `style: auto` |
| `DropdownMenu` | [`GcwChoice`](41-katalog-eingabe.md#gcwchoice) als Auswahlfeld |
| `Switch` | [`GcwSwitch`](41-katalog-eingabe.md#gcwswitch) |
| `Card` | [`GcwCard`](43-katalog-struktur.md#gcwcard) |
| `SearchBar` | [`GcwSearchField`](46-katalog-listen.md#gcwsearchfield) |
| `showModalBottomSheet`, `showDialog` | [`showGcwSheet`](44-katalog-dialoge.md#showgcwsheet), [`showGcwConfirm`](44-katalog-dialoge.md#showgcwconfirm), [`showGcwMessage`](44-katalog-dialoge.md#showgcwmessage) |
| `SnackBar` | [`showGcwSnack`](44-katalog-dialoge.md#showgcwsnack), [`showGcwErrorSnack`](44-katalog-dialoge.md#showgcwerrorsnack) |
| `NavigationBar` | Rahmen, siehe [Navigation](50-bildschirme.md#11-handy-untere-leiste) |
| `ListView`, Slivers | [`GcwToolList`](46-katalog-listen.md#gcwtoollist), [`GcwGroupedList`](46-katalog-listen.md#gcwgroupedlist), [`GcwTable`](42-katalog-ausgabe.md#gcwtable) |
| `ReorderableListView` | [`GcwReorderableList`](46-katalog-listen.md#gcwreorderablelist), [`GcwListEditor`](41-katalog-eingabe.md#gcwlisteditor) |
| `InteractiveViewer` | [`GcwZoomPanel`](47-katalog-medien.md#gcwzoompanel), [`GcwImageView`](42-katalog-ausgabe.md#gcwimageview), [`GcwElementGrid`](48-katalog-fachwidgets.md#gcwelementgrid) |
| `CustomPaint` + `CustomPainter` | [`GcwPainterView`](48-katalog-fachwidgets.md#gcwpainterview), [`GcwTouchCanvas`](47-katalog-medien.md#gcwtouchcanvas), [`GcwPixelGrid`](48-katalog-fachwidgets.md#gcwpixelgrid), [`GcwBoardEditor`](48-katalog-fachwidgets.md#gcwboardeditor) |

### `TextField`: Texteingabe

Ein `TextField` zeigt ein Eingabefeld. Er braucht einen `TextEditingController` (Text und Cursor), optional einen `FocusNode` und eine `InputDecoration` (Rahmen, Label, Fehlertext). Mehrzeilig über `minLines` und `maxLines`. Nachlesen: [TextField](https://api.flutter.dev/flutter/material/TextField-class.html).

```dart
// A plain TextField with error text. In a tool view use GcwTextInput instead.
TextField(
  controller: controller,                      // owns the text; created in initState, disposed in dispose
  minLines: 3, maxLines: 10,                   // grows, then scrolls
  autocorrect: false,                          // ciphers are not prose
  decoration: InputDecoration(
    labelText: 'Input',
    errorText: error,                          // shown below the field when not null
  ),
  onChanged: (text) => field.value = text,
);
```

Im Projekt: [`GcwTextInput`](41-katalog-eingabe.md#gcwtextinput) bindet ein `ToolField<String>`, zeigt Einfügen- und Löschknopf und den Fehlertext unter dem Feld. Nie `TextField` in einer Tool-View.

### `SegmentedButton`: wenige gleichwertige Optionen

Eine Leiste mit 2 bis 4 Optionen, eine ist gewählt. Sie bricht nie um. Nachlesen: [SegmentedButton](https://api.flutter.dev/flutter/material/SegmentedButton-class.html).

```dart
SegmentedButton<CaesarMode>(
  segments: const [
    ButtonSegment(value: CaesarMode.encrypt, label: Text('Encrypt')),
    ButtonSegment(value: CaesarMode.decrypt, label: Text('Decrypt')),
  ],
  selected: {mode},                            // a Set: could hold several with multiSelectionEnabled
  onSelectionChanged: (s) => field.value = s.first,
);
```

Im Projekt: [`GcwChoice`](41-katalog-eingabe.md#gcwchoice) wählt bei `style: auto` Segmente, wenn alle Labels passen (Regel "Label passt", siehe [Design 4](20-design.md#4-regel-style-auto)).

### `DropdownMenu`: Auswahlfeld mit Menü

Ein Feld, das beim Tippen ein Menü öffnet, auf Wunsch mit Suche. Nachlesen: [DropdownMenu](https://api.flutter.dev/flutter/material/DropdownMenu-class.html).

```dart
DropdownMenu<String>(
  initialSelection: alphabetKey,
  enableFilter: true,                          // type to filter: used from 13 options on
  dropdownMenuEntries: [
    for (final a in alphabets) DropdownMenuEntry(value: a.key, label: a.name),
  ],
  onSelected: (key) { if (key != null) field.value = key; },
);
```

Im Projekt: [`GcwChoice`](41-katalog-eingabe.md#gcwchoice) als Auswahlfeld (Sheet auf kompakt, Menü auf weit; ab 13 Optionen mit Suche) und [`GcwAlphabetChoice`](41-katalog-eingabe.md#gcwalphabetchoice).

### `Switch`: Schalter an und aus

Ein Schalter für zwei Zustände. Nachlesen: [Switch](https://api.flutter.dev/flutter/material/Switch-class.html), [SwitchListTile](https://api.flutter.dev/flutter/material/SwitchListTile-class.html).

```dart
SwitchListTile(
  title: const Text('Case sensitive'),         // the whole row is the tap target
  value: flag.value,
  onChanged: (v) => flag.value = v,
);
```

Im Projekt: [`GcwSwitch`](41-katalog-eingabe.md#gcwswitch), ganze Zeile mit Beschriftung, 48 dp hoch. Das vollständige Beispiel, wie ein Gcw-Baustein ein Feld bindet, steht weiter unten.

### `Card`: Fläche mit Rand

Eine `Card` ist eine Fläche mit Radius, Rand und (normalerweise) Schatten. Nachlesen: [Card](https://api.flutter.dev/flutter/material/Card-class.html).

```dart
Card(
  elevation: 0,                                // no shadows in this design
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),   // card radius
    side: BorderSide(color: tokens.hairline),  // decorative border
  ),
  child: Padding(padding: const EdgeInsets.all(16), child: Text(text)),
);
```

Im Projekt: [`GcwCard`](43-katalog-struktur.md#gcwcard), Karten der Listen und Ergebnisse (Radius 16, Rand `hairline`, kein Schatten).

### `SearchBar`: Suchfeld

Ein Suchfeld mit Lupe und Löschen. Nachlesen: [SearchBar](https://api.flutter.dev/flutter/material/SearchBar-class.html).

```dart
SearchBar(
  controller: controller,
  hintText: 'Search tools',
  leading: const Icon(Icons.search),
  onChanged: (q) => debouncer.run(() => setQuery(q)),     // the project waits 150 ms before it searches
);
```

Im Projekt: [`GcwSearchField`](46-katalog-listen.md#gcwsearchfield) (Suche und Filter in Listen).

### `showModalBottomSheet`: Sheet von unten

Blockierende Ebene über der Seite, die von unten hochfährt und ein Ergebnis zurückgibt. Nachlesen: [showModalBottomSheet](https://api.flutter.dev/flutter/material/showModalBottomSheet.html).

```dart
final choice = await showModalBottomSheet<String>(
  context: context,
  isScrollControlled: true,                    // allows a tall sheet
  builder: (context) => ListTile(
    title: const Text('Copy'),
    onTap: () => Navigator.pop(context, 'copy'),   // the value is the result of the await
  ),
);
if (!context.mounted) return;                  // the page may be gone after the await
```

Im Projekt: [`showGcwSheet`](44-katalog-dialoge.md#showgcwsheet) (Bottom Sheet auf `compact`, zentrierter Dialog darüber). Nie direkt aufrufen.

### `showDialog`: Dialog

Ein zentrierter Dialog für Entscheidungen. Nachlesen: [showDialog](https://api.flutter.dev/flutter/material/showDialog.html).

```dart
final ok = await showDialog<bool>(
  context: context,
  builder: (context) => AlertDialog(
    title: const Text('Delete history?'),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
      FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
    ],
  ),
);
```

Im Projekt: [`showGcwConfirm`](44-katalog-dialoge.md#showgcwconfirm) (Ja/Nein mit `destructive`) und [`showGcwMessage`](44-katalog-dialoge.md#showgcwmessage) (Hinweis). Ein Dialog dient nur Entscheidungen, nie bloßer Information.

### `SnackBar`: kurze Meldung

Eine Meldung unten, die von selbst verschwindet. Nachlesen: [SnackBar](https://api.flutter.dev/flutter/material/SnackBar-class.html).

```dart
ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()                      // one at a time
  ..showSnackBar(const SnackBar(content: Text('Copied'), duration: Duration(seconds: 4)));
```

Im Projekt: [`showGcwSnack`](44-katalog-dialoge.md#showgcwsnack) und [`showGcwErrorSnack`](44-katalog-dialoge.md#showgcwerrorsnack) (eine zur Zeit, Text bis 300 Zeichen).

### `NavigationBar`: untere Leiste

Eine Leiste mit Zielen am unteren Rand. Nachlesen: [NavigationBar](https://api.flutter.dev/flutter/material/NavigationBar-class.html).

```dart
NavigationBar(
  selectedIndex: index,
  onDestinationSelected: (i) => context.go(paths[i]),      // go_router changes the page
  destinations: const [
    NavigationDestination(icon: Icon(Icons.home), label: 'Start'),
    NavigationDestination(icon: Icon(Icons.build), label: 'Tools'),
  ],
);
```

Im Projekt: Der Rahmen zeigt sie auf `compact` mit Start, Tools, Favoriten und Tabs. Auf weiten Fenstern ersetzt die Seitenleiste sie ([Navigation im Prototyp-Abbild](50-bildschirme.md#1-navigation)).

### `ListView`: scrollende Listen und Slivers

`ListView.builder` baut nur die sichtbaren Zeilen. Slivers (`CustomScrollView`, `SliverList`, `SliverPersistentHeader`) erlauben angeheftete Köpfe und gemischte Inhalte. Nachlesen: [ListView](https://api.flutter.dev/flutter/widgets/ListView-class.html), [Slivers](https://docs.flutter.dev/ui/layout/scrolling/slivers).

```dart
// Lazy list: only visible rows are built, even for 1,000 entries
ListView.builder(
  itemCount: entries.length,
  itemBuilder: (context, i) => ListTile(title: Text(entries[i].title)),
);

// Pinned letter headers with slivers (the idea behind GcwGroupedList)
CustomScrollView(slivers: [
  for (final group in groups) ...[
    SliverPersistentHeader(pinned: true, delegate: LetterHeader(group.letter)),   // stays at the top while its rows scroll
    SliverList.builder(itemCount: group.rows.length, itemBuilder: (c, i) => RowTile(group.rows[i])),
  ],
]);
```

Im Projekt: [`ToolPage`](12-tool-modell.md#toolpage) (Spalten), [`GcwGroupedList`](46-katalog-listen.md#gcwgroupedlist) (Buchstabenköpfe angeheftet), [`GcwToolList`](46-katalog-listen.md#gcwtoollist), [`GcwTable`](42-katalog-ausgabe.md#gcwtable) (angeheftete Kopfzeile).

### `ReorderableListView`: Einträge verschieben

Eine Liste, deren Einträge man am Griff verschiebt. Nachlesen: [ReorderableListView](https://api.flutter.dev/flutter/material/ReorderableListView-class.html).

```dart
ReorderableListView(
  onReorder: (oldIndex, newIndex) {
    if (newIndex > oldIndex) newIndex -= 1;                 // Flutter reports the index BEFORE removal
    final item = items.removeAt(oldIndex);
    items.insert(newIndex, item);
    settings.setHomeBlocks(items);                          // same method as the arrow keys
  },
  children: [for (final b in items) ListTile(key: ValueKey(b.id), title: Text(b.id))],   // every child needs a key
);
```

Im Projekt: [`GcwReorderableList`](46-katalog-listen.md#gcwreorderablelist) ("Startseite anpassen") und [`GcwListEditor`](41-katalog-eingabe.md#gcwlisteditor). Alternative per Pfeiltasten am Griff.

### `InteractiveViewer`: zoomen und verschieben

Pinch-Zoom und Verschieben (Touch oder Maus) für beliebigen Inhalt. Nachlesen: [InteractiveViewer](https://api.flutter.dev/flutter/widgets/InteractiveViewer-class.html).

```dart
InteractiveViewer(
  minScale: 0.5,
  maxScale: 8,                                 // up to 8 times
  boundaryMargin: const EdgeInsets.all(48),
  child: Image.memory(png),                    // any widget
);
```

Im Projekt: [`GcwZoomPanel`](47-katalog-medien.md#gcwzoompanel), [`GcwImageView`](42-katalog-ausgabe.md#gcwimageview), [`GcwElementGrid`](48-katalog-fachwidgets.md#gcwelementgrid) (Periodensystem).

### `CustomPaint`: Zeichnen auf einer Fläche

`CustomPaint` stellt eine Fläche bereit, auf die ein `CustomPainter` mit `paint(canvas, size)` zeichnet. Berührungen kommen über `GestureDetector` oder einen Treffer-Test. Nachlesen: [CustomPaint](https://api.flutter.dev/flutter/widgets/CustomPaint-class.html), [CustomPainter](https://api.flutter.dev/flutter/rendering/CustomPainter-class.html).

```dart
class DotsPainter extends CustomPainter {
  DotsPainter(this.points, this.color);
  final List<Offset> points;
  final Color color;                           // handed in from the theme: the painter never reads colours itself

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (final p in points) {
      canvas.drawCircle(Offset(p.dx * size.width, p.dy * size.height), 4, paint);   // positions are 0..1
    }
  }

  @override
  bool shouldRepaint(DotsPainter old) => old.points != points || old.color != color;   // only repaint on change
}

CustomPaint(painter: DotsPainter(points, scheme.primary), size: const Size.square(200));
```

Im Projekt: [`GcwPainterView`](48-katalog-fachwidgets.md#gcwpainterview) (Ausgabe als Zeichnung), [`GcwTouchCanvas`](47-katalog-medien.md#gcwtouchcanvas), [`GcwPixelGrid`](48-katalog-fachwidgets.md#gcwpixelgrid), [`GcwBoardEditor`](48-katalog-fachwidgets.md#gcwboardeditor) und die Symboltabellen-Painter.

### So bindet ein Gcw-Baustein ein Feld

Das folgende Beispiel zeigt das Prinzip aller Eingabe-Bausteine:

```dart
// Simplified illustration (not the real source): a Gcw block binds a field,
// reacts to it and never keeps its own value.
class GcwSwitch extends StatelessWidget {
  const GcwSwitch({super.key, required this.field, required this.label});
  final ToolField<bool> field;
  final String label;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: field,                    // rebuilds when the field changes (e.g. after "reset")
      builder: (context, value, _) => SwitchListTile(
        title: Text(label),
        value: value,
        onChanged: (v) => field.value = v,       // writes back: the model notifies the host
      ),
    );
  }
}
```

> **Tipp:** Wer ein Flutter-Widget in einer Tool-View braucht, das nicht in dieser Tabelle steht, schaut zuerst im Objektkatalog (Seiten 40 bis 50) nach. Fehlt der Baustein, ist das ein Auftrag für `ui_kit/`, nicht für das Tool. Eine Übersicht aller Bausteine: [Übersicht aller Bausteine](40-objektkatalog.md#ubersicht-aller-61-bausteine).

## 5. Routing mit go_router

Das Paket [`go_router`](https://pub.dev/packages/go_router) beschreibt Navigation als Liste von **Routen** mit Pfaden und liest sie aus der Adresse. Das ist die Grundlage für Links im Web und in der App. Nachlesen: [Navigation und Routing](https://docs.flutter.dev/ui/navigation).

### `GoRouter`: Routen und Weiterleitungen

`GoRouter` hält die Routentabelle und die Weiterleitungen. Die App-Hülle bekommt ihn als `routerConfig`.

- `context.push('/tool/caesar')` legt eine Seite auf den Stapel. `context.go(...)` ersetzt den Stapel. `context.pushReplacement(...)` ersetzt die oberste Seite.
- `state.uri` enthält Pfad und Query (`?input=abc`). `state.extra` trägt ein Objekt im Speicher (nicht in der Adresse, nach F5 weg).
- Eine `redirect`-Funktion leitet um. Im Projekt: Alias auf kanonische ID, Gruppen-ID auf `/group/<id>`, nackte Adresse auf die Startseite.
- Der Router liegt im **Rahmen**. Tool-Views rufen `go_router` nie auf (ARC-62). Übergaben zwischen Tools laufen über `ToolLink` oder `extra`.

```dart
// app/router.dart (shortened): the tool route keys the loader by the full uri,
// so a different link or tab creates a fresh host
final router = GoRouter(
  initialLocation: '/',
  // Redirects are a pure function: easy to test without any widgets
  redirect: (context, state) => resolveRedirect(services, state.uri, state.matchedLocation),
  routes: [
    GoRoute(
      path: '/tool/:id',
      builder: (context, state) => ToolLoader(
        key: ValueKey(state.uri.toString()),                 // new uri = new loader = new host
        entry: registry.byIdOrAlias(state.pathParameters['id']!)!,
        load: registry.load,
        initial: queryWithoutLocalParams(state.uri),         // _tab and _resume removed
        tabId: state.uri.queryParameters['_tab'],
        extra: state.extra,                                  // in-memory handover, gone after F5
      ),
    ),
    GoRoute(path: '/group/:id', builder: (context, state) => GroupPage(id: state.pathParameters['id']!)),
  ],
);

// In the frame (not in a tool view):
context.push('/tool/caesar?input=Hello');          // opens on top, "back" returns
context.go('/favorites');                          // replaces the stack: a bottom-bar destination
```

Siehe auch: [Teilen-Link und Deeplinks](10-konzepte.md#6-teilen-link-und-deeplinks), [Tabs](10-konzepte.md#4-tabs-nur-auf-wunsch).

## 6. Texte: gen-l10n und ARB

Flutter erzeugt aus **ARB**-Dateien (JSON mit Texten) Dart-Code (`flutter gen-l10n`, ausgelöst durch `flutter pub get`, weil `generate: true` gesetzt ist). Aus dem Schlüssel `toolCaesarTitle` wird ein Getter `l.toolCaesarTitle`. Platzhalter werden Methoden-Parameter (`l.tabsLimitReached(20)`), Plural geht über ICU-Syntax. Die Quelle ist `app_en.arb`. Der erzeugte Ordner `lib/core/l10n/generated/` ist nicht eingecheckt. Nachlesen: [Internationalisierung in Flutter](https://docs.flutter.dev/ui/accessibility-and-internationalization/internationalization). Beispiele, Schlüsselregeln und Datenbeschriftungen auf Seite [Rahmen und Betrieb](11-konzepte-rahmen.md#11-sprachen-und-texte).

```yaml
# l10n.yaml: the generator configuration
arb-dir: lib/core/l10n/arb
template-arb-file: app_en.arb          # the source language; new keys only here
output-class: AppLocalizations
output-dir: lib/core/l10n/generated
use-deferred-loading: true             # web: each language is its own part file
```

```dart
// What the generator produces, in short: one typed getter or method per key
//   String get toolCaesarTitle;                  // "toolCaesarTitle": "Caesar cipher"
//   String tabsLimitReached(int max);            // "tabsLimitReached": "Maximum {max} tabs ..."
//   String commonEntriesCount(int count);        // plural message
final l = AppLocalizations.of(context);            // or the project shortcut: context.l10n
Text(l.tabsLimitReached(20));                      // a typo in the key is a compile error, not a blank screen
```

## 7. Deferred imports

Ein Import mit `deferred as` lädt eine Bibliothek erst bei `await lib.loadLibrary()`. Im Web macht der Build daraus eigene Teildateien. Das Projekt nutzt das, um jedes Tool beim Öffnen nachzuladen. Auf Android, iOS und in Tests liefert `loadLibrary` sofort. Nachlesen: [Lazily loading a library](https://dart.dev/language/libraries#lazily-loading-a-library). Siehe [Lazy-Loading](10-konzepte.md#7-lazy-loading).

```dart
import 'package:gc_wizard/tools/cryptography/caesar/definition.dart' deferred as t_caesar;

Future<ToolDefinition<ToolModel>> load() async {
  await t_caesar.loadLibrary();   // web: fetches the part file; app and tests: returns at once
  return t_caesar.caesarTool;     // using t_caesar BEFORE loadLibrary is a compile-time warning
}

// Errors: offline or a missing part file make loadLibrary throw. The registry turns that into
// AppIoException(network, retryable: true) and does NOT cache the failure.
```

Zwei Einschränkungen eines `deferred`-Imports: Man kann seine Typen nicht in Signaturen außerhalb verwenden (darum liefert `load` einen allgemeinen `ToolDefinition<ToolModel>`), und man muss `loadLibrary` abwarten, bevor man etwas daraus benutzt.

## 8. Isolates und `compute`

Dart führt Code in einem Thread je **Isolate** aus. Isolates teilen keinen Speicher und senden einander Nachrichten. Lange Rechnungen im Haupt-Isolate lassen die Oberfläche ruckeln. `compute(fn, arg)` und `Isolate.run` starten ein Hilfs-Isolate und geben das Ergebnis zurück. Sie bieten aber weder Fortschritt noch Abbruch. Das Projekt verwendet sie darum **nicht**, sondern `startJob` hinter dem `ToolJobController` (Isolate mit Port, hartes Beenden bei Abbruch oder Zeitlimit). Im Web gibt es keine Isolates. Dort läuft die Aufgabe in kurzen Scheiben auf der Event-Loop und ruft `await sink.checkpoint()`. Nachlesen: [Concurrency in Dart](https://dart.dev/language/concurrency). Siehe [Fehlerbehandlung und Jobs](11-konzepte-rahmen.md#8-fehlerbehandlung).

```dart
// What NOT to use here: compute() works, but offers no progress and no cancel.
final result = await compute(heavyWork, input);        // the user can only wait

// What the project uses: a job with progress and cancel. The task is a top-level function,
// so it can run in another isolate and captures no model, no BuildContext, no ChangeNotifier.
Future<String> heavyWork(String input, JobSink sink) async {
  final out = StringBuffer();
  for (var i = 0; i < input.length; i++) {
    if (i % 1024 == 0) {
      sink.progress(i / input.length);
      await sink.checkpoint();       // web: gives the event loop back; throws on cancel or timeout
    }
    out.write(transform(input[i]));
  }
  return out.toString();
}
final job = ToolJobController<String, String>(heavyWork);
job.run(inputText);                  // job.cancel() ends it: in the app the isolate is killed
```

> **Achtung:** Eine Aufgabe, die in ein Isolate geht, darf kein Modell, keinen `BuildContext` und keinen `ChangeNotifier` einfangen. Ein- und Ausgabe sind einfache, sendbare Daten. Darum ist `JobTask` eine Top-Level- oder `static`-Funktion.

## 9. Tests: `testWidgets` und `WidgetTester`

Flutter kennt drei Testarten: Tests für reine Logik, Tests für Widgets und Tests für die ganze App auf einem Gerät. Das Projekt nutzt die ersten beiden. Nachlesen: [Testing Flutter apps](https://docs.flutter.dev/testing/overview), [Widget-Tests](https://docs.flutter.dev/cookbook/testing/widget/introduction).

| Begriff | Bedeutung |
|---|---|
| `test(...)` | reiner Dart-Test ohne Oberfläche (Logik) |
| `testWidgets(name, (tester) async {...})` | Test mit gebauter Oberfläche in einer simulierten Umgebung |
| `WidgetTester` | steuert den Test: `pumpWidget` baut, `pump` zeichnet einen Frame, `enterText`, `tap`, `drag` bedienen |
| `find.text(...)`, `find.byKey(...)`, `find.byType(...)` | suchen Widgets im Baum |
| `expect(finder, findsOneWidget)` | prüft das Ergebnis |
| `pumpAndSettle` | wartet, bis nichts mehr animiert. Im Projekt **nicht** benutzt, weil Fortschrittsanzeigen es nie zur Ruhe kommen lassen. Statt dessen `settle(tester)` des Harnischs. |

```dart
// 1. Pure logic test: fast, no UI. Most cases belong here.
test('rot13 keeps digits', () {
  expect(rot13('Hello 123'), 'Uryyb 123');
});

// 2. The same Flutter API without the project harness (to show what the harness hides)
testWidgets('text field writes into the field', (tester) async {
  final field = Rot13Model().input;                           // any model field will do
  await tester.pumpWidget(
    MaterialApp(home: Scaffold(body: GcwTextInput(field: field, label: 'Input'))),   // minimal host
  );
  await tester.enterText(find.byType(TextField), 'Hello');   // types into the text field
  await tester.pump();                                        // one frame: the listeners run
  expect(field.value, 'Hello');                               // the model got the text
});

// 3. A widget test with the project harness
testWidgets('rot13 rotates letters', (tester) async {
  final h = await pumpTool(tester, rot13Tool);       // builds the tool with scopes, fakes and theme
  await enterText(h, 'input', 'Hello');              // helper per field kind, addressed by field id
  expect(readResultTexts(tester), contains('Uryyb'));
  await endTool(tester, h);                           // always the last line: disposes and checks for stray errors
});
```

Im Projekt bauen Tests Tools nicht von Hand zusammen (Beispiel 2), sondern rufen `pumpTool(tester, tool, ...)` aus dem Harnisch auf (Beispiel 3). Siehe Seite [Testen](70-testen.md).

## 10. Weitere Begriffe, die im Code vorkommen

| Begriff | Bedeutung |
|---|---|
| `Key`, `ValueKey` | Kennzeichen eines Widgets; Tests suchen damit (`field:<id>`), der Router erzwingt damit einen Neuaufbau |
| `Semantics` | Beschriftung für Screenreader. Jedes Tippziel hat ein Label |
| `MediaQuery` | Fenstergröße, Textskalierung, Tastatur (`viewInsets`) |
| `LayoutBuilder` | baut je nach verfügbarer Breite, zum Beispiel für die Regel "Label passt" |
| `sealed class` | Klasse mit festen Untertypen; ein `switch` muss alle Fälle behandeln (`AppException`, `Result`, `ToolBody`) |
| Record `(String, String)` | namenloses Wertepaar; Feldart `keyValues` |
| `late final` | Feld, das erst im Konstruktor gesetzt wird (Felder im Modell) |
| `@immutable`, `const` | unveränderliche Objekte; vermeiden unnötiges Neubauen |
| `Future`, `async`/`await`, `Stream` | asynchrone Abläufe |

Kurze Beispiele zu den Begriffen, die in diesem Projekt am häufigsten vorkommen:

```dart
// sealed class + exhaustive switch: the compiler lists every case you forgot
sealed class Shape {}
final class Circle extends Shape { Circle(this.r); final double r; }
final class Square extends Shape { Square(this.a); final double a; }
double area(Shape s) => switch (s) {
      Circle(:final r) => 3.14159 * r * r,
      Square(:final a) => a * a,
      // no default needed: adding "Triangle" would make this switch a compile error
    };

// Record: a nameless pair, compared by value
final List<(String, String)> pairs = [('a', '1'), ('b', '2')];
final (key, value) = pairs.first;                  // destructuring

// late final: assigned once, later than the declaration (the model constructor does this)
class Model {
  Model() { name = 'x'; }
  late final String name;
}

// Key: tests find a widget by key; the router forces a rebuild by changing a key
GcwTextInput(key: const ValueKey('field:input'), field: m.input, label: 'Input');

// Semantics: what a screen reader says for an icon button
Semantics(button: true, label: 'Copy result', child: Icon(Icons.copy));

// MediaQuery and LayoutBuilder: size of the window vs. size available to this widget
final width = MediaQuery.sizeOf(context).width;            // whole window
LayoutBuilder(builder: (context, constraints) => Text('${constraints.maxWidth} dp for this widget'));

// async/await and Future: nothing may use a BuildContext after an await without context.mounted
Future<void> load() async {
  final data = await fetch();                              // suspends here, the UI stays responsive
  if (!mounted) return;
  setState(() => text = data);
}
```
