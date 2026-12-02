# Testen

Jedes Tool, jeder Baustein und jedes übergreifende Verhalten hat Tests. Fast alle Tests laufen ohne Gerät: mit Fake-Speicher, Fake-Adaptern, fester Uhr und einem gemeinsamen **Harnisch** (`test/harness/`). Diese Seite erklärt die Testarten, den Harnisch, das Deklarieren von Testfällen, die Matrix, die Konzepttests und typische Fehler.

Zum Nachlesen: Wie ein Tool aufgebaut ist, steht in [Tools bauen](60-tools-bauen.md), die Begriffe [ToolHost](12-tool-modell.md#toolhost), [ToolLoader](12-tool-modell.md#toolloader) und [ToolLink](12-tool-modell.md#toollink), die der Harnisch startet, in [Das Tool-Modell](12-tool-modell.md). Die Konzepte hinter den Konzepttests sind [Lebenszyklus und Speichern](10-konzepte.md#3-lebenszyklus-und-speichern), [Tabs nur auf Wunsch](10-konzepte.md#4-tabs-nur-auf-wunsch) und [Teilen-Link und Deeplinks](10-konzepte.md#6-teilen-link-und-deeplinks). Flutter-Begriffe wie `testWidgets` und `WidgetTester` erklärt [Flutter-Grundlagen](30-flutter-grundlagen.md#9-tests-testwidgets-und-widgettester).

Spezifikation: `10-tests.md`, `10a-test-rezepte.md`. Kennungen `TST-n` (Anforderung) und `T-<Kürzel>-n` (Testkatalog).

## 1. Testarten

| Ebene | Ordner | Läuft | Prüft |
|---|---|---|---|
| L0 Statik | – | CI | `flutter analyze`, `dart format`, Prüfskripte |
| L1 Logik | `test/tools/<kategorie>/<tool>/logic/` | VM, Chrome | Algorithmen mit Testvektoren, `Result`- und `AppException`-Pfade |
| L2 Modell und Dienste | `test/core/` | VM, Chrome | `ToolModel`, `ToolField`, `ToolLink`, Repositories, Jobs |
| L3 Baustein | `test/ui_kit/` | VM | je `Gcw*`-Widget, Standardprüfung `UI-S1` bis `UI-S5` |
| App-Rahmen | `test/app/` | VM | Router, Loader, Start, Seitentests `test/app/pages/<id>_page_test.dart` |
| L4 Tool-Oberfläche | `test/tools/<kategorie>/` | VM, Chrome (Stichprobe) | Suiten (`toolGuiSuite` …) |
| L5 Registry | `test/registry/` | VM | IDs, Aliase, Gruppen, Zahlen aus den CSV-Dateien |
| Adapter | `test/adapters/` | VM, Chrome | Fakes, Drift-Test |
| Architektur | `test/architecture/` | nur VM | Importregeln, Verbote, Pakete |
| Web | `test/web/` | Chrome | `@Tags(['web'])` |
| L6 Golden | `test/golden/` | nur CI-Plattform | Kernbausteine, wenige Seiten (höchstens 40 Dateien) |
| L7 Integration | `integration_test/` | Gerät, Chrome | Start bis Ergebnis, Neustart-Rundlauf, Deep Link, Safe-Mode |
| Harnisch | `test/harness/`, `test/harness_selftest/` | VM | der Harnisch selbst |

**Grundsätze:**

- Ein **Oberflächentest prüft Verdrahtung**, keinen Algorithmus. Testvektoren stehen in der Logik (L1).
- Kein Test nutzt echte Plugins, Netz, Dateidialog, Kamera, Audio, Karte, Isolate oder die Wanduhr.
- Jede Testdatei endet auf `_test.dart`. Zustand hängt nie von einer anderen Datei ab.
- Jeder Test trägt die Kennung des Testkatalogs am Anfang seines Namens (`T-ST-01 RecordIo: …`). Ein Skript gleicht Katalog und Namen ab.
- Zeichnungen aus einem Datenmodell prüft man über das Datenmodell, Bildausgaben über dekodierte Pixel. Ein Golden ersetzt das nie.
- Skripte und Vorlagen liegen in `tool/`, nie in `test/`.

## 2. Befehle

| Zweck | Befehl |
|---|---|
| alles (VM) | `flutter test` |
| Pull-Request-Stufe | `dart format --output=none --set-exit-if-changed lib test -l 120`, `flutter analyze`, dann `flutter test --exclude-tags golden,slow` |
| eine Datei | `flutter test test/tools/<kategorie>/<id>_gui_test.dart` |
| ein Fall | `flutter test <datei> --plain-name "<name> [ui]"` |
| eine Kategorie | `flutter test test/tools/<kategorie>/` |
| nur Barrierefreiheit | `flutter test --tags gui-a11y` |
| nur Registry | `flutter test test/registry` |
| Web | `flutter test --platform chrome --tags web --exclude-tags golden` |
| Matrixstufe | `flutter test --dart-define=GCW_MATRIX=sample` (`sample` Standard, `layout`, `full`) |
| echte Schriften | `flutter test --dart-define=GCW_TEST_FONTS=real` (Standard `ahem`) |
| Abdeckung | `flutter test --coverage` (Nachtstufe) |

> **Achtung:** In PowerShell stehen die Werte von `--dart-define` ohne Leerzeichen und ohne Anführungszeichen. Testläufe mit `--release` sind unzulässig, weil Überlauf nur im Debug-Modus gemeldet wird. Goldens werden nur im CI-Job `update-goldens` neu erzeugt, nie lokal.

Stufen der CI: **PR** (Format, Analyse, Prüfskripte, Tests ohne Goldens, Matrixstufe `sample`, Ziel unter 10 Minuten). Ändert ein PR `ui_kit/`, `core/`, `app/` oder den Harnisch, laufen alle Tool-Suiten mit Matrixstufe `layout`. **Nacht:** Matrixstufe `full`, echte Schriften, Goldens, Web, Integration, Abdeckung, Bundle-Bericht.

## 3. Der Harnisch

`pumpTool` startet die **echte App** (`GcwApp`, Router, `ToolLoader`, `ToolScaffold`, `ToolHost`, Fehlergrenze, `GcwTextScale`), nicht einen Nachbau. Das Tool ist ein eager `ToolEntry`.

```dart
// One call opens a tool. [start] set = like a shared link (D12).
final h = await pumpTool(tester, rot13Tool);                              // fresh, no tab
final h2 = await pumpTool(tester, rot13Tool, start: {'input': 'abc'});    // as if opened by a link
final h3 = await pumpTool(tester, rot13Tool, via: StartVia.resume, start: {'input': 'abc'});  // "Fortsetzen"
final h4 = await pumpTool(tester, rot13Tool, via: StartVia.tab);          // only this creates a tab (D16)
```

| Teil | Aufgabe |
|---|---|
| `pumpTool` | öffnet ein Tool. `StartVia.fresh`, `link` (Standard bei gesetztem `start`), `resume`, `tab`. |
| `pumpToolWithModel` | wie `ToolHost`, aber mit vorbereitetem Modell (gibt es genau einmal heraus). |
| `pumpApp` | ganze App über Router und `ToolLoader`; `controlledEntry(...)` simuliert langsames oder fehlschlagendes Laden. |
| `ToolHandle` | `model`, `field(id)`, `errors`, `services`, `l10n`, `snapshot()`, `location`, `go(...)` |
| `settle(tester)` | pumpt eine begrenzte Zahl Schritte mit fester Fake-Zeit. `pumpAndSettle` wird **nicht** benutzt. |
| `flushWrites` | wartet 450 ms Entprellung und `WriteScheduler.flush`. |
| `endTool` | **letzte Zeile jedes Tests**: prüft Sammler und `takeException()`, entlädt den Baum (speichert), leert den Schreiber, gibt Modelle frei. |

Jeder Test bekommt eine eigene Umgebung: Sprache, Helligkeit, Schriftstufe, Textskala, Gerätezelle, Fähigkeiten, neuer `MemoryKeyValueStore`, neue `FakeClock`, neuer `ErrorCenter`, neue Fakes. Ein "Neustart der App" ist ein zweiter Pump mit derselben Umgebung: nur der Speicher überlebt.

**Eingabehelfer** je Feldart arbeiten über das Widget mit dem Schlüssel `field:<id>`, nie über das Modell:

| Feldart | Helfer |
|---|---|
| `text` | `enterText(h, 'input', 'abc')` |
| `integer`, `decimal` | `enterNumber(h, 'shift', 5)` |
| `flag` | `setFlag(h, 'show_sum', true)` |
| `choice` | `chooseOption(h, 'mode', CaesarMode.decrypt)` |
| `pick` | `pickEntry(h, 'alphabet', 'reverse')` |
| `dateTime` | `enterDateTime(h, 'date', DateTime.utc(2024, 5, 1))` |
| `stringList` | `editList(h, 'items', ['a', 'b'])` |
| `keyValues` | `editKeyValues(h, 'map', [('a', 'b')])` |
| Koordinate | `enterCoordinate(h, 'point', (lat: 48.1, lon: 11.6))` |
| beliebig | `enterField(h, id, value)` wählt nach `FieldKind` |

Jeder Helfer prüft danach, dass das Feld den Wert angenommen hat. Lehnt es ihn ab (`fromJson` fällt auf den Standard), scheitert der Helfer, außer der Fall erwartet es (`expectRejected: true`). Ein unbekannte Feld-ID scheitert mit der Liste der bekannten IDs, ein fehlender `field:<id>`-Schlüssel mit einem Hinweis auf UI-23.

**Fehlersammler.** Der Harnisch fängt `FlutterError`s ab (Überlauf, Build-Fehler). Ein erwarteter Fehler wird **nur** mit `h.errors.take<T>()` abgeholt. Ein nicht abgeholter Eintrag lässt `endTool` scheitern.

```dart
// A direct widget test next to the suite (for special cases only)
testWidgets('FW-A12 pinned summary shows values while typing', (tester) async {
  final h = await pumpTool(tester, alphabetValuesTool, cell: DeviceCell.compactKeyboard);
  await enterText(h, 'input', 'Hello');
  expect(find.descendant(of: find.byType(PinnedResultBar), matching: find.text('8 5 12 12 15 = 52')),
      findsOneWidget);
  await endTool(tester, h);
});
```

**Fakes** liegen in `test/adapters/`: `FakeFileAdapter` (`queuePick`, `queueFixture`, `saved`, `failWith`), `FakeAudioAdapter`, `FakeClipboardAdapter` (`lastText`, `toRead`), `FakeShareAdapter`, `FakeUrlAdapter`, `FakeLocationAdapter`, `FakeMapAdapter`, `ManualJobRunner` (Ergebnis, Fortschritt, Abbruch auf Kommando). Erreicht ein Test einen Adapter ohne Fake, scheitert er laut mit `UnsupportedError('adapter not faked')`. Reines Dart (`image`, `archive`, `latlong2`) wird echt benutzt. Nur manuell prüfbar: Kamerascan, echte Dateidialoge, echte Karte, Screenreader auf Geräten.

### 3.1 Ein Harnisch-Test Zeile für Zeile

Die Suite deckt die meisten Fälle ab. Für Besonderheiten schreibt man einen eigenen `testWidgets` mit dem Harnisch. Das folgende Beispiel öffnet das Caesar-Tool aus [Tools bauen](60-tools-bauen.md#21-durchgehendes-beispiel-caesar-chiffre) wie über einen geteilten Link und gibt dann Werte über die Oberfläche ein.

```dart
// test/tools/cryptography/caesar_gui_test.dart (extra test next to the suite)
testWidgets('link start fills the fields, typing changes the result', (tester) async {
  // 1) Open the REAL app: router, ToolLoader, ToolScaffold, ToolHost, error boundary.
  //    `start` set and `via` omitted = the tool opens like a shared link /tool/caesar?input=ABC&shift=3.
  //    No tab is created (only StartVia.tab does that).
  final h = await pumpTool(tester, caesarTool, start: {'input': 'ABC', 'shift': 3});

  // 2) The model holds the link values. `h.field(id)` throws with the list of known ids on a typo.
  expect(h.field('input').value, 'ABC');
  expect(h.field('shift').value, 3);

  // 3) Input helpers work through the widget with the key field:<id>, never through the model.
  //    After each call the helper checks that the field really accepted the value.
  await enterText(h, 'input', 'Hello');                   // FieldKind.text
  await enterNumber(h, 'shift', 5);                       // FieldKind.integer (opens the collapsed settings card itself)
  await chooseOption(h, 'mode', CaesarMode.decrypt);      // FieldKind.choice: segment or picker, whichever the cell shows

  // 4) Read the result only from the slot tool_output, never from the whole tree.
  expect(readResultTexts(tester), contains('Czggj'));     // 'Hello' shifted back by 5, computed by hand

  // 5) Wait for the 400 ms debounce and the write scheduler, then look at what was saved.
  await flushWrites(tester, h);
  expect(h.snapshot()['input'], 'Hello');                 // snapshot() = {field id: JSON value}

  // 6) ALWAYS the last line: checks collectors, frees all models, flushes writes.
  await endTool(tester, h);
});
```

Die Startarten im Vergleich:

| Aufruf | Adresse im Test | Zustand beim Start | Tab |
|---|---|---|---|
| `pumpTool(tester, tool)` | `/tool/<id>` | Standardwerte | keiner |
| `pumpTool(tester, tool, start: {...})` | `/tool/<id>?<feld>=<wert>` | Werte aus `start` (wie Link) | keiner |
| `pumpTool(tester, tool, via: StartVia.resume, start: {...})` | `/tool/<id>?_resume=1` | gespeicherter Stand `last` (vorher mit `start` geschrieben) | keiner |
| `pumpTool(tester, tool, via: StartVia.tab)` | `/tool/<id>?_tab=<tabId>` | Stand des neuen Tabs | **einer** |

### 3.2 Eingabehelfer je Feldart in einem Test

Ein Tool mit vielen Feldarten zeigt, welcher Helfer zu welchem Feld gehört. Das Beispiel ist ein erfundenes Tool `demo` mit je einem Feld pro Art. Die Signaturen sind die des Harnischs:

```dart
// A made-up tool with one field of every kind; ids are the keys of the widgets (field:<id>)
testWidgets('every field kind can be entered through its widget', (tester) async {
  final h = await pumpTool(tester, demoTool);

  await enterText(h, 'title', 'Geocache');                                  // text
  await enterNumber(h, 'count', 7);                                         // integer
  await enterNumber(h, 'ratio', 0.25);                                      // decimal; in a 'de' cell the helper types "0,25"
  await setFlag(h, 'with_sum', true);                                       // flag
  await chooseOption(h, 'mode', DemoMode.strict);                           // choice (an enum value, not a string)
  await pickEntry(h, 'alphabet', 'reverse');                                // pick: the stored KEY, not the label
  await enterDateTime(h, 'date', DateTime.utc(2024, 5, 1));                 // dateTime: calendar between 1900 and 2100
  await editList(h, 'items', ['a', 'b', 'c']);                              // stringList: adds, edits, deletes until equal
  await editKeyValues(h, 'map', [('a', 'b'), ('c', 'd')]);                  // keyValues: records (key, value)
  await enterCoordinate(h, 'point', (lat: 48.1, lon: 11.6));                // GcwCoordinateInput

  // The generic helper picks the right one by FieldKind; useful in loops over a table.
  await enterField(h, 'title', 'Other');

  // A value the field rejects (fromJson would fall back to the default) must be announced.
  // Without expectRejected: true the helper fails, so a typo never tests the default silently.
  await enterNumber(h, 'count', 99999, expectRejected: true);

  // Two helpers for the screen, not for values:
  await openKeyboard(h, 'title', height: 270);                              // focus + raise the view insets
  await revealField(h, 'items');                                            // scroll into view, expand collapsed settings

  await endTool(tester, h);
});
```

> **Achtung:** Scheitert ein Helfer mit dem Hinweis auf `UI-23`, trägt das Widget den Schlüssel `field:<id>` nicht. Das ist ein Fehler des Bausteins (Auftrag für `ui_kit/`). Man sucht nie einen Ersatz über den übersetzten Text.

### 3.3 Erwartungen und der Fehlersammler

Erwartungen in einer Suite sind Daten. Jede prüft einen Teil der Oberfläche:

```dart
// All expectation kinds in one case list (each case would normally be its own test)
final cases = <ToolTestCase<LetterValuesModel>>[
  // plain text of the result (language independent: a calculated value)
  ToolTestCase('result text', inputs: {'input': 'AB'}, expect: [ExpectResultText('...')]),
  // table data: rows and footer, texts normalised, widgets as <widget>
  ToolTestCase('table', inputs: {'input': 'AB'},
      expect: [ExpectTable([['A', '1'], ['B', '2']], footer: [['Σ', '3']])]),
  // pinned line above the keyboard
  ToolTestCase('summary', inputs: {'input': 'AB'}, expect: [ExpectSummary('1 2 = 3')]),
  // nothing in tool_output: neither GcwResult nor GcwErrorView
  ToolTestCase('neutral', expect: [ExpectNoResult()]),
  // error under the field (not in the result area); the text is built with errorMessage(l, error)
  ToolTestCase('field error', inputs: {'input': '#'},
      expect: [ExpectFieldError('input', InvalidInputException(fieldId: 'input', problem: InputProblem.unsupportedCharacter))]),
  // error card in the result area
  ToolTestCase('limit', inputs: {'input': 'A' * 10001},
      expect: [ExpectResultError(LimitExceededException(LimitKind.inputSize, max: 10000))]),
  // the field value after the input (JSON form)
  ToolTestCase('field value', inputs: {'alphabet': 'reverse'}, expect: [ExpectFieldValue('alphabet', 'reverse')]),
];
```

Ein erwarteter Fehler des Rahmens (zum Beispiel ein Build-Fehler einer Test-Definition) wird **nur** mit `h.errors.take<T>()` abgeholt:

```dart
// A tool whose view throws is shown as an error card; the exception is reported once.
testWidgets('T-ERR a broken view shows the error card and reports one problem', (tester) async {
  final h = await pumpTool(tester, brokenTool);               // brokenTool: test definition, its builder throws StateError

  // take<T>() removes and returns the first collected problem whose exception is a T.
  // Do NOT call tester.takeException(): only the harness does that, and only to assert null.
  final problem = h.errors.take<StateError>();
  expect(problem, isNotNull);
  expect(problem!.kind, FrameProblemKind.build);              // overflow | build | other

  expect(find.byType(GcwErrorView), findsOneWidget);          // the boundary replaced the tool by the error card

  // endTool fails if any problem is left over; it was taken above, so it passes.
  await endTool(tester, h);
});
```

| `FrameProblemKind` | Wann |
|---|---|
| `overflow` | die Meldung enthält `overflowed by` (zu breit oder zu hoch) |
| `build` | Fehler aus der `widgets library` beim Bauen |
| `other` | alles übrige |

### 3.4 Die Matrix im Test

`toolGuiSuite` baut die Matrix selbst. Ein Tool greift nur ein, wenn die Ausgangslage nicht reicht: Hat das Tool ohne Eingabe nichts Sichtbares (etwa die Farbkorrektur ohne Bild), prüft die Matrix sonst nur den leeren Zustand. Dafür gibt es `matrixInput` und `matrixCheck`:

```dart
void main() => toolGuiSuite(
      alphabetValuesTool,
      cases: cases,
      // Input for the matrix run. Default: the inputs of the first case.
      // A long text makes the table wide and finds overflow in the worst cell.
      matrixInput: {'input': 'The quick brown fox jumps over the lazy dog'},
      // Runs in every cell before the overflow check, e.g. to load a file first.
      matrixCheck: (tester, h) async {
        await enterText(h, 'input', 'Hello');
      },
    );
```

Die Matrix zählt für jede Zelle dasselbe: kein Überlauf, kein `ErrorWidget`, keine `GcwErrorView`. Läuft ein Test lokal in der PR-Stufe und scheitert nachts, liegt es meist an der Stufe `full` (andere Helligkeit, andere Sprache). Dann den Lauf nachstellen:

```bash
# the same stage as the night run, but only one file
flutter test test/tools/cryptography/caesar_gui_test.dart --dart-define=GCW_MATRIX=full
# real fonts (Noto Sans, Courier Prime) instead of Ahem
flutter test test/tools/cryptography/caesar_gui_test.dart --dart-define=GCW_TEST_FONTS=real
```

## 4. Testfälle deklarieren

Ein Tool-Test ist **Daten**: eine Datei, ein Aufruf `toolGuiSuite`, eine Liste `ToolTestCase`.

```dart
// test/tools/<kategorie>/<id>_gui_test.dart
@Tags(['gui'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/cryptography/caesar/definition.dart';

import '../../harness/harness.dart';

void main() => toolGuiSuite(caesarTool, cases: [
      ToolTestCase('encrypts with shift three',
          inputs: {'input': 'ABC', 'mode': CaesarMode.encrypt, 'shift': 3},
          expect: [ExpectResultText('DEF')]),
      ToolTestCase('decrypts with shift three',
          inputs: {'input': 'DEF', 'mode': CaesarMode.decrypt, 'shift': 3},
          expect: [ExpectResultText('ABC')]),
      ToolTestCase('empty input shows no result', expect: [ExpectNoResult()]),
      ToolTestCase('shift above the maximum is clamped by the field',
          inputs: {'input': 'ABC', 'shift': 40},
          variants: kUiOnly,                                 // fromJson would silently use the default
          expect: [ExpectFieldValue('shift', 25)]),
    ]);
```

| Teil von `ToolTestCase` | Bedeutung |
|---|---|
| `name` | englischer Satz im Präsens, ohne "should", je Tool eindeutig |
| `inputs` | Feld-ID → Dart-Wert (String, Zahl, Bool, Enum, DateTime, Liste, Map), eingegeben in der Reihenfolge der Map |
| `pre` | Stand, der vor dem ersten Frame wiederhergestellt wird |
| `steps` | nur für Dinge, die Eingaben nicht leisten: `TapText`, `TapKey`, `Settle`, `ModelStep` |
| `expect` | Erwartungen, in dieser Reihenfolge geprüft |
| `capabilities` | Fähigkeiten, die der Test annimmt (null = alle) |
| `variants` | `ui`, `restore`, `link`; Standard alle drei |
| `skipOn` | `TestPlatform.web`, zum Beispiel bei Dateifällen |

Erwartungen: `ExpectResultText`, `ExpectResultContains`, `ExpectResultMatches`, `ExpectTable(rows, footer:)`, `ExpectSummary`, `ExpectNoResult`, `ExpectFieldError`, `ExpectResultError`, `ExpectFieldValue`, `ExpectTextPresent`, `ExpectTextAbsent`, `ExpectSemantics`, `ExpectFinder`.

**Die drei Varianten.** `ui` tippt alle Eingaben über die Widgets. `restore` und `link` kodieren sie in den Startzustand (Fortsetzen bzw. Link). Alle drei prüfen dieselben Erwartungen und müssen dieselbe Ausgabe liefern. Ein Fall mit einem Wert, den das Feld ablehnt, hat `kUiOnly`.

**Mindestanforderungen je Tool** (TST-80 bis TST-89):

| Regel | Inhalt |
|---|---|
| Änderung | mindestens ein Fall ändert ein Feld (sonst gäbe es keinen Verlauf) |
| Fehlerpfad | je `Err`-Pfad der Logik ein Fall mit `ExpectFieldError` oder `ExpectResultError`, nach Typ, `fieldId`, `problem` oder `limit` |
| neutral | wenn die Ausgabe neutral sein kann (leere Eingabe): ein Fall `ExpectNoResult` |
| Auswahl | jeder Wert eines `choice`-Feldes kommt in mindestens einem Fall vor |
| Grenzen | `integer` mit Grenzen: Mitte, `min`, `max`, beide Überschreitungen |
| Sensibel | Tool mit `sensitive`-Feld: ein Fall mit Wert darin |
| Summary | Tool mit `resultSummary`: ein Fall `ExpectSummary` |
| Tabelle | Tool mit Tabellenausgabe: `ExpectTable` |
| Erwartungswerte | aus Testvektoren der Logik oder einer Referenz, **nie** aus der Ausgabe der App |
| Texte | sprachunabhängige als `String`, übersetzte als `Lx` (`(l) => l.something`), nie als Literal |
| Web-API-Tool | ein Fall mit den alten Parameternamen (`input`, `key`, `mode`) |

Was `toolGuiSuite` je Tool erzeugt:

| Test | Prüft |
|---|---|
| `contract` | Modellvertrag (IDs, Standardwerte, Rundlauf JSON und Wire, `describe` ist JSON-fähig) |
| `<fall> [ui]` | Eingaben über Widgets, Schritte, Erwartungen; danach kein Frame-Fehler und keine `InternalException` |
| `<fall> [restore+link]` | gleicher Zustand und gleiche Ausgabe über Start und Link |
| `matrix` | Zellen der Matrixstufe, kein Überlauf, kein `ErrorWidget` |
| `a11y` | Tippziele, Beschriftung, Tooltips, Feldlabels, hell und dunkel |
| `keyboard` | `PinnedResultBar` über der Tastatur, fokussiertes Feld sichtbar |
| `history round trip` | Verlassen schreibt `last` und genau einen Verlaufseintrag; Fortsetzen stellt wieder her; ohne Änderung nichts |
| `link round trip (model)` | `encode` → `apply` liefert gleiche teilbare Felder, sensible fehlen |
| `capability` | bei `requires` ohne Fähigkeit: Erklärung statt Inhalt |
| `dispose` | Host gibt Modell und Felder frei |

> **Tipp:** Die Datei eines Tools enthält nur den Suite-Aufruf und höchstens ein paar zusätzliche `testWidgets` für Besonderheiten. Eigene Matrix-, Überlauf-, Tastatur- oder Verlaufstests schreibt man nicht, die Suite deckt sie ab.

Eine Testdatei wird so hergeleitet: ein Fall je `FieldKind`, den die Oberfläche anbietet; ein Fall mit geändertem Feld; ein Fall je `Err`-Pfad; ein neutraler Fall; je Wert eines `choice`-Feldes mindestens ein Fall.

### 4.1 Vorlage einer vollständigen Testdatei

Die Vorlage liegt in `tool/templates/tool_gui_test.dart.tmpl` (nie in `test/`). Das Beispiel unten ist die ausgefüllte Datei für das Caesar-Tool und zeigt jede Mindestanforderung der Tabelle oben an einer Stelle. Platzhalter der Vorlage: `<kategorie>`, `<id>`, `<tool_dir>`.

```dart
// test/tools/cryptography/caesar_gui_test.dart
// Rules: one file per tool, named <id>_gui_test.dart; the tool id is the file name, not the folder name.
@Tags(['gui'])                                   // lets CI select GUI tests: --tags gui
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/cryptography/caesar/definition.dart';
import 'package:gc_wizard/tools/cryptography/caesar/model.dart';

import '../../harness/harness.dart';              // the only harness import a tool test needs

// `main` has exactly one expression body: sharding scripts rely on this shape.
void main() => toolGuiSuite(caesarTool, cases: const [
      // --- change: at least one case changes a field, otherwise there is no history entry ---
      // --- every value of the choice field appears in at least one case ---
      ToolTestCase('encrypts with shift three',
          inputs: {'input': 'ABC', 'mode': CaesarMode.encrypt, 'shift': 3},
          expect: [ExpectResultText('DEF')]),            // expected value from a test vector, not from the app

      ToolTestCase('decrypts with shift three',
          inputs: {'input': 'DEF', 'mode': CaesarMode.decrypt, 'shift': 3},
          expect: [ExpectResultText('ABC')]),

      // --- borders of the integer field: min and max (above/below: the field refuses the value) ---
      ToolTestCase('shift zero returns the input',
          inputs: {'input': 'ABC', 'shift': 0}, expect: [ExpectResultText('ABC')]),
      ToolTestCase('shift twenty-five steps back by one',
          inputs: {'input': 'ABC', 'shift': 25}, expect: [ExpectResultText('ZAB')]),

      // --- neutral: empty input is allowed to show nothing ---
      ToolTestCase('empty input shows no result', expect: [ExpectNoResult()]),

      // --- the tool has a resultSummary: one case checks the pinned line ---
      ToolTestCase('summary repeats the result',
          inputs: {'input': 'ABC'}, expect: [ExpectSummary('DEF')]),

      // --- start from a saved state: `pre` is restored before the first frame ---
      ToolTestCase('restores a saved state',
          pre: {'input': 'ABC', 'shift': 5},              // a snapshot: {field id: JSON value}
          expect: [ExpectResultText('FGH')]),

      // --- text that depends on the language is an Lx, never a literal ---
      // ToolTestCase('shows the localized title', expect: [ExpectTextPresent(...)])  // only with an Lx

      // --- tools that need a platform capability declare it ---
      // ToolTestCase('...', capabilities: {Capability.fileSystem}, skipOn: {TestPlatform.web}, ...)
    ]);
```

Die Reihenfolge zum Herleiten einer Datei: Zuerst ein Fall je Feldart, dann ein Fall mit geändertem Feld, dann je `Err`-Pfad der Logik ein Fall, dann der neutrale Fall, dann je Wert eines `choice`-Feldes ein Fall. Danach `flutter test <datei>`: Die Suite erzeugt aus diesen Fällen die Tests `contract`, `<fall> [ui]`, `<fall> [restore+link]`, `matrix`, `a11y`, `keyboard`, `history round trip`, `link round trip (model)` und `dispose`.

> **Tipp:** Schlägt `<fall> [restore+link]` fehl, aber `[ui]` läuft, stimmt meist die Feld-ID nicht mit der Adresse überein oder das Feld lehnt den Wert aus `fromJson` ab. Einen solchen Fall markiert man mit `variants: kUiOnly`, wenn die Ablehnung gewollt ist.

## 5. Zuordnung Tool-Art → Suite

| Art | Suite | Datei |
|---|---|---|
| Standard-Tool (`kind=form`, keine Familie) | `toolGuiSuite` | `test/tools/<kategorie>/<id>_gui_test.dart` |
| Ausnahme mit `CustomBody` | `toolGuiSuite` plus Rezept | wie oben |
| Familie | `familyGuiSuite` | `test/tools/families/family_<familie>_gui_test.dart` (eine je Familie) |
| Symboltabellen | `symbolTableSuite` | eine Sammeldatei |
| Auswahlgruppen | `selectionSuite` | eine Sammeldatei |
| App-Seite | Seitentest, Rezept `X5` | `test/app/pages/<id>_page_test.dart` |

Jede Zeile des Katalogs wird von **genau einer** Suite erfasst. Ein Abdeckungswächter scheitert, wenn eine Zeile ohne Test bleibt oder doppelt erfasst ist. `<kategorie>` ist `snake_case(ToolCategory.name)`, also zum Beispiel `science_and_technology`. Der Dateiname ist die Tool-ID, nicht der Ordnername.

### 5.1 Test einer Familie

Eine Familie hat **eine** Testdatei `test/tools/families/family_<familie>_gui_test.dart`. `familyGuiSuite(family, casesFor: (member) => [...])` führt für den Stellvertreter (Standard: das erste Mitglied) die volle `toolGuiSuite` aus. Für jedes weitere Mitglied läuft eine Kurzprüfung: Vertrag (`expectModelContract`), zwei Fälle `ui`, ein Fall `restore+link`, die Stichprobenmatrix und `dispose`. Zusätzlich pumpt die Suite je Sprache der Matrix das Mitglied mit dem längsten Titel in der Worst-Case-Zelle. Aufbau der Familie: [Tools bauen, Abschnitt 6](60-tools-bauen.md#6-familien).

```dart
// test/tools/families/family_numbersequence_nth_gui_test.dart
@Tags(['gui'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/science_and_technology/numbersequence/family.dart';

import '../../harness/harness.dart';

void main() => familyGuiSuite(
      nthNumberFamily,
      // Called for every member. Each member brings its OWN input and its OWN expected value,
      // taken from the reference of the sequence (not from the app).
      casesFor: (member) => switch (member.id) {
        'fibonacci_numbersequence_nth' => const [
            ToolTestCase('tenth Fibonacci number is 55', inputs: {'index': 10}, expect: [ExpectResultText('55')]),
            ToolTestCase('smallest index', inputs: {'index': 1}, expect: [ExpectResultText('1')]),
          ],
        'lucas_numbersequence_nth' => const [
            ToolTestCase('tenth Lucas number is 123', inputs: {'index': 10}, expect: [ExpectResultText('123')]),
            ToolTestCase('smallest index', inputs: {'index': 1}, expect: [ExpectResultText('1')]),
          ],
        _ => const [],                                    // every other member: only the generated checks
      },
    );
```

Ist ein Mitglied zugleich Ausnahme (zum Beispiel ein Painter der Familie `segmentdisplay_output`), läuft es in `familyGuiSuite` **und** im Rezept (Abschnitt 9).

## 6. Die Darstellungsmatrix

Jede View muss in vielen Fenstern, Schriftgrößen, Helligkeiten und Sprachen ohne Überlauf aufgebaut werden.

| Dimension | Werte |
|---|---|
| Fenster (dp) | 360×640, 412×915 (`compact`), 800×360, 1024×768 (`medium`), 1920×1200 (`expanded`) |
| Helligkeit | hell, dunkel |
| Textzelle (Stufe × Systemskala) | klein × 1.0, mittel × 1.0, groß × 1.0, klein × 3.0, mittel × 3.0 |
| Sprache | `en`, `de`, `ko` und die Sprache mit den längsten Beschriftungen |
| Tastatur | 0 dp, 270 dp (`compact`), 180 dp (quer) |

| Stufe | Zellen je View | Wann |
|---|---|---|
| `sample` | Worst-Case-Zelle plus eine Zelle je Fenstergröße; Rest rotiert deterministisch nach dem Tool-Namen | jeder PR |
| `layout` | Fenster × Textzelle × Sprache, nur hell | PR mit Änderung am Rahmen oder an Bausteinen |
| `full` | Fenster × Textzelle × Helligkeit × Sprache | nachts |

Die **Worst-Case-Zelle** `MatrixCell.worst` ist 360×640 dp, Schrift mittel × 3.0 (wirksame Skala 3.0), dunkel, Sprache mit den längsten Beschriftungen. Ein Tool besteht, wenn in jeder Zelle kein Überlauf, kein `ErrorWidget`, kein `GcwErrorView` auftritt und bei Skala ab 2.5 kein sichtbarer Text außerhalb des Fensters endet.

Die Sprache mit den längsten Beschriftungen wird **gemessen** (`computeLongestLocale()`), nicht gesetzt. Standard-Testschrift ist Ahem (schnell, streng bei Breite). Echte Schriften (Noto Sans, Courier Prime) laufen nachts und bei Kontrasttests.

## 7. Registry-, Architektur- und Bausteintests

| Test | Datei | Prüft |
|---|---|---|
| Registry-Suite | `test/app/registry_test.dart` | Aufbau, `ToolEntry` = `ToolDefinition`, Unterrouten-Pfade, `problems` leer |
| ID-Test | `registry_ids_test` | jede alte `longId` und `id` löst auf die neue ID auf; Zahlen aus der CSV |
| Modelle | `test/registry/models_test.dart` | Modellvertrag für alle Tools |
| Importregeln | `test/architecture/imports_test.dart` | `logic/` ohne Flutter, `core/` ohne `tools/`, keine Tool-zu-Tool-Importe, `dart:io` nur in `*_io.dart`, `kIsWeb` nur in `platform/` |
| Verbote | dasselbe | `// GCW-STYLE`, `// GCW-DATA-COLOR`, kein `TextField`, `showDialog`, `SnackBar`, `Navigator.push` in Tool-Views |
| Pakete | `pubspec_test.dart` | keine `^`, nur Pakete der Liste, Git-Pins ohne Platzhalter |
| Lazy-Loading | `lazy_imports_test.dart` | nur erlaubte Importe aus `tools/`; `deferred as` nur in `tool_entries.g.dart` |
| Baustein | `test/ui_kit/<name>_test.dart` | Standardprüfung `UI-S1` bis `UI-S5` (Tippziel, Beschriftung, Überlauf, Hell/Dunkel …) |

## 8. Konzepttests

Ein Konzepttest prüft ein Verhalten, das mehrere Kapitel betrifft. Er läuft mit `pumpApp` oder dem Fixture-Tool `tab_fixture` (Felder `text`, `secret` mit `sensitive`, `note` mit `shareable: false`, `n`, ein zählender `ToolJobController`).

| Konzept | Kennungen | Was belegt wird |
|---|---|---|
| Tabs (D16) | `T-TAB-1` bis `T-TAB-19` | Tippen legt keinen Tab an; Fortsetzen ohne Tab; "In neuem Tab" und "Tab kopieren" legen an; sensible Werte nur im RAM; Neustart; Grenze ohne Verdrängen; kein doppelter Verlaufseintrag; Lifecycle-Flush; nie `clearLast` im Tab |
| Zwischenablage (D7) | `T-CLP-1` bis `T-CLP-7` | Kopieren legt Eintrag an; Einfügen-Knopf; Kontextmenü-Reihenfolge; Sheet; Grenzen und Migration; Web; Editor-Seite |
| Deep Link und Teilen (D10) | `T-LNK-1` bis `T-LNK-7` | Link lädt mit Rahmen und Fortschritt; Job startet nicht von selbst; `resolveRedirect`; Länge; kein `_tab` im Link; alte Parameternamen; Geräte (manuell) |
| Lazy-Loading (D11) | `T-LZY-1` bis `T-LZY-6` | jeder Eintrag lädt; ein Future, Fehlschlag nicht gemerkt; Ladefehler mit "Erneut versuchen"; Messung |
| Startseite (D19) | `T-HOME-1` bis `T-HOME-3` | beide Profile; Profilwechsel mit Rückfrage nur bei Anpassung |
| Werkzeugliste (D17) | `T-LST-1`, `T-LST-2` | Favoriten sind die normale Liste; Schwellen 13 und 40 |
| Fehler | `T-ERR-01` bis `T-ERR-18` | Anzeigearten, Boundary, Jobs, Speicherprobleme; `brokenTool` im Harnisch |

Beispiel eines Konzepttests (verkürzt, nach `T-TAB-1`):

```dart
// T-TAB-1: tapping a tool never creates a tab
testWidgets('T-TAB-1 tapping a list row opens the tool without a tab', (tester) async {
  final app = await pumpApp(tester, location: '/tools/all');
  await tester.tap(find.byKey(const ValueKey('tool_row:rotation_rot13')));
  await settle(tester);
  expect(app.location, '/tool/rotation_rot13');          // no _tab, no _resume
  expect(app.services.tabs.count, 0);
});
```

Ein zweiter Konzepttest zeigt, wie vertrauliche Werte behandelt werden (nach `T-TAB-4`). Er nutzt das Fixture-Tool `tab_fixture` mit den Feldern `text` und `secret` (`sensitive`):

```dart
// T-TAB-4: sensitive values survive a tab switch in memory only, never in the store
testWidgets('T-TAB-4 secret field is restored per tab but never stored', (tester) async {
  final app = await pumpApp(tester, location: '/tool/tab_fixture');

  // Open the same tool in two tabs with different secrets.
  final a = app.services.tabs.open('tab_fixture', snapshot: {'text': 'a'}, sensitive: {'secret': 'one'});
  final b = app.services.tabs.open('tab_fixture', snapshot: {'text': 'b'}, sensitive: {'secret': 'two'});
  expect(a, isNotNull);                                   // open() returns null only when the tab limit is reached
  expect(b, isNotNull);
  expect(app.services.tabs.count, 2);

  // Switch A -> B -> A through the real UI, by key, never by text.
  await app.go('/tool/tab_fixture?_tab=${a!.id}');
  await settle(tester);
  await app.go('/tool/tab_fixture?_tab=${b!.id}');
  await settle(tester);
  await app.go('/tool/tab_fixture?_tab=${a.id}');
  await settle(tester);

  // The tab keeps the secret in RAM: A shows 'one' again.
  expect(app.services.tabs.byId(a.id)!.sensitive['secret'], 'one');

  // The raw storage contains neither value (compare 06-zustand.md ST-107).
  // Sketch: `store.data` is the content of the MemoryKeyValueStore of the test environment (T-TAB-4).
  final raw = app.env.store.data.values.join();
  expect(raw.contains('one'), isFalse);
  expect(raw.contains('two'), isFalse);
});
```

> **Achtung:** Ein Konzepttest sucht Elemente über Schlüssel (`tool_row:<id>`, `tab_card:<tabId>`, `tabs_close_all`), nie über Texte. Fehlt ein Schlüssel, ist das ein Fehler des Bausteins, den man als eigenen Auftrag meldet.

## 9. Rezepte für Ausnahme-Tools

Ein Rezept `recipe<Code>(...)` (Datei `test/harness/recipes/<code>.dart`) **ergänzt** die Suite des Tools. Welches Tool welches Rezept trägt, steht in `09a-ausnahmen.md` und in `tools/exception_test_recipes.csv`. Aufgerufen wird es aus der Testdatei des Tools nach `toolGuiSuite`.

| Rezept | Prüft | Tools heute |
|---|---|---|
| `P1` | Zeichnung aus Daten (Painter): Zeichenbefehle über das Datenmodell | 26 |
| `P2` | Spielbrett oder Raster mit Berührung und Löser | 10 |
| `F1`, `F2` | Datei lesen oder schreiben, ohne oder mit Job | 13, 3 |
| `A1` | Tonausgabe | 2 |
| `J1`, `X2`, `X3` | Löser als Job, Interpreter, Wherigo | je 1 |
| `M1`, `M2` | Karte, Multi-Decoder | je 1 |
| `X1` | Formelrechner (drei Ebenen) | 1 |
| `X4` | Referenztabelle ohne Eingabe (`cases` darf leer sein) | 4 |
| `X5` | App-Seite ohne `ToolHost` (Seitentest) | 9 |
| `X7` bis `X11` | Symboltabelle mit Hooks, Galerie, Symbolersetzer, Farbkorrektur, WASD | je 1 |
| `R1` | Unterrouten und Übergabe an ein anderes Tool | 15 |
| `S1` | Familienmitglied mit Abweichung | 1 |

**Beispiel `P1` (Zeichnung aus Daten).** Ein Painter-Tool prüft man über das Datenmodell der Zeichnung, nicht über Pixel. Das Beispiel ist eine Skizze für ein Segmentanzeige-Tool; Aufruf und Name der Rezeptfunktion folgen `recipe<Code>(...)` (TST-143), die Parameter legt `test/harness/recipes/p1.dart` fest.

```dart
// test/tools/games/segmentdisplay_7segments_gui_test.dart (sketch)
void main() {
  // 1) The standard suite always runs first and is never replaced by a recipe.
  toolGuiSuite(sevenSegmentTool, cases: const [
    ToolTestCase('digit eight lights all seven segments',
        inputs: {'input': '8'}, expect: [ExpectResultText('8')]),
    ToolTestCase('empty input shows no result', expect: [ExpectNoResult()]),
  ]);

  // 2) The recipe adds what the schema cannot see.
  group('recipe P1', () {
    // The drawing comes from `logic/` as data (segment ids), so the test compares data:
    test('T-TL P1 drawing data for three inputs', () {
      expect(segmentsFor(''), isEmpty);                              // empty
      expect(segmentsFor('8'), {'a', 'b', 'c', 'd', 'e', 'f', 'g'});   // normal case
      expect(segmentsFor('1'), {'b', 'c'});                          // border case
    });

    testWidgets('T-TL P1 painter view builds at 360 dp and scale 3.0 without overflow', (tester) async {
      final h = await pumpTool(tester, sevenSegmentTool, start: {'input': '8'}, cell: DeviceCell.compactKeyboard);
      // The painter only has to build without error: the pixels are not compared.
      expect(find.byType(GcwPainterView), findsOneWidget);
      expect(h.errors.hasOverflow, isFalse);
      await endTool(tester, h);
    });

    testWidgets('T-TL P1 png export starts with the PNG signature', (tester) async {
      final h = await pumpTool(tester, sevenSegmentTool, start: {'input': '8'});
      await tester.tap(find.byKey(const ValueKey('export_png')));          // sketch key
      await settle(tester);
      // FakeFileAdapter.saved holds (name, bytes) of every save call.
      final saved = fakeFiles(h).saved.single;                              // sketch: access path to the fake
      expect(saved.bytes.take(4), [0x89, 0x50, 0x4E, 0x47]);                // 89 50 4E 47 = PNG
      await endTool(tester, h);
    });
  });
}
```

**Beispiel `F1` (Datei ohne Job).** Datei-Tools bekommen ihre Datei aus einer Fixture, nie vom Dateidialog. Der Fake `FakeFileAdapter` hält die Antworten bereit:

```dart
// test/tools/images_and_files/<id>_gui_test.dart (sketch of recipe F1 for a made-up file tool)
testWidgets('T-TL F1 picks a fixture and shows the decoded output', (tester) async {
  final h = await pumpTool(tester, fileInfoTool);
  final files = fakeFiles(h);                                  // sketch: the FakeFileAdapter of this test environment

  // Queue the answer of the next file dialog. The bytes come from test/fixtures/ (max 64x64 px for images).
  files.queueFixture('sample.png', mime: 'image/png');
  await tester.tap(find.byKey(const ValueKey('gcw_file_input_pick')));   // sketch key of the pick button
  await settle(tester);
  expect(files.pickCalls, 1);
  expect(readResultTexts(tester), contains('64 × 64'));

  // A failing dialog shows a snack bar, not an exception in the frame.
  files.failWith(const AppIoException(IoKind.permission));
  await tester.tap(find.byKey(const ValueKey('gcw_file_input_pick')));
  await settle(tester);
  expect(h.errors.problems, isEmpty);

  await endTool(tester, h);
});
```

> **Achtung:** Die Schlüssel `export_png` und `gcw_file_input_pick` sowie `fakeFiles(h)` sind Skizzen. Maßgeblich sind die Schlüssel des jeweiligen Bausteins im [Katalog](40-objektkatalog.md) und die Fakes in `test/adapters/`. Die Fähigkeiten und Prüfpunkte je Rezept stehen in `10a-test-rezepte.md` §3.

Welche Prüfart bei Zeichnungen gilt:

| Fall | Mittel |
|---|---|
| Zeichnung entsteht aus einem Datenmodell (Segmente, Striche, Punkte) | Datenmodell prüfen; der Painter baut nur ohne Fehler (`P1`) |
| Painter setzt Pixel selbst | `paints`-Matcher oder `PictureRecorder` mit Pixelproben |
| Berührung auf Zelle | `tester.tapAt` und Modellwert prüfen (`P2`) |
| Bildausgabe aus Bytes | Bytes mit `image` dekodieren, Größe und Pixel prüfen |
| Designreferenz | Golden, nur für Tools mit `golden: yes` (heute `braille`, `segmentdisplay_7segments`, `telegraph_chappe`, `mayanumbers`, `sudokusolver`, `punchtape`) |
| Karte, Audio | Daten und Fake-Adapter, kein Golden |

Der Webanteil: `run` läuft unverändert in Chrome, `partial` läuft mit eingebetteten Fixtures (sonst `skipOn: {TestPlatform.web}`), `skip-partial` läuft im Web nur auf Datenebene.

## 10. Typische Fehler

| Fehler | Folge | Richtig |
|---|---|---|
| `pumpAndSettle` verwendet | hängt bei Fortschrittsanzeigen oder Cursor | `settle(tester)` |
| `endTool` fehlt | Modelle nicht freigegeben, Fehler unentdeckt | `await endTool(tester, h);` als letzte Zeile |
| `tester.takeException()` im Test | Harnisch meldet einen Fehler | `h.errors.take<T>()` |
| Erwartungswert aus der App-Ausgabe kopiert | Test beweist nichts | Wert aus Testvektor der Logik oder Referenz |
| Übersetzten Text als Literal erwartet | Test scheitert in anderer Sprache | `Lx`: `(l) => l.something` |
| Feld nicht über `field:<id>` ansprechbar | Helfer scheitert mit Hinweis auf UI-23 | Schlüssel im Baustein ergänzen (Auftrag für `ui_kit/`), nicht per Text suchen |
| Wert eingegeben, den das Feld ablehnt, ohne `kUiOnly` | `restore` und `link` laufen mit Standardwert | `variants: kUiOnly` |
| Fall nur aus `ModelStep` | beweist die Bindung nicht, unzulässig | Eingaben über `inputs` |
| `DateTime.now()`, `Random()` ohne Seed, `Directory.systemTemp` | nicht reproduzierbar | `FakeClock`, `Random(42)`, Fakes |
| Datei im Test von der Platte gelesen, ohne `@TestOn('vm')` | scheitert im Web-Lauf | `@TestOn('vm')` oder eingebettete Fixture |
| Tool ohne geänderte Eingabe getestet | `isPristine`: kein Verlauf, kein `last` | mindestens ein Fall ändert ein Feld |
| Tool-Datei mit eigenem Matrix- oder Überlauftest | doppelt, bricht Konventionen | nur Suite-Aufruf |
| Mehr als ein öffentliches Widget oder Test in einer Datei ohne Kennung | Katalogabgleich schlägt fehl | Kennung am Anfang des Testnamens |
| Golden lokal neu erzeugt | falsche Plattform | nur CI-Job `update-goldens` |
| `main()` einer Tool-Testdatei mit weiterem Rumpf | Sammeldateien für Sharding brechen | `void main() => toolGuiSuite(...)` |

### 10.1 Falsch und richtig

**Warten.** `pumpAndSettle` hängt bei Fortschrittsanzeigen und blinkendem Cursor.

```dart
// WRONG: never returns while a progress indicator or the text cursor animates
await tester.pumpAndSettle();

// RIGHT: a bounded number of steps with fixed fake time
await settle(tester);                           // 3 steps of 100 ms
await settle(tester, steps: 6);                 // longer, still bounded
```

**Erwarteter Fehler.** Nur der Harnisch ruft `takeException()` auf.

```dart
// WRONG: the harness cannot tell expected from unexpected errors any more
final e = tester.takeException();
expect(e, isA<StateError>());

// RIGHT: collected by the harness, removed on purpose
final problem = h.errors.take<StateError>();
expect(problem, isNotNull);
```

**Erwartungswert.** Er stammt aus einer Referenz, nie aus der Ausgabe der App und nie aus der Funktion, die getestet wird.

```dart
// WRONG: the expectation is computed by the code under test, so a bug in caesar() is invisible
ToolTestCase('encrypts', inputs: {'input': 'Hello'}, expect: [ExpectResultText(caesar('Hello', 3))])

// RIGHT: a test vector computed by hand or taken from a reference (the same vector is in the logic test)
//        H(7)+3=K(10), e(4)+3=h(7), l(11)+3=o(14), l -> o, o(14)+3=r(17)
ToolTestCase('encrypts', inputs: {'input': 'Hello'}, expect: [ExpectResultText('Khoor')])
```

**Übersetzter Text.** Ein Literal bricht in jeder anderen Sprache.

```dart
// WRONG: the test only passes in English
ExpectResultContains('Result')
ExpectTextPresent('Encrypt')

// RIGHT: Lx = String Function(AppLocalizations l); the harness resolves it in the language of the cell
ExpectTextPresent((l) => l.toolCaesarModeEncrypt)      // the exact parameter shape follows ToolExpect in the harness
// language independent values (a computed result) stay a plain String
ExpectResultText('DEF')
```

**Feld über Text suchen.** Texte ändern sich, Schlüssel nicht.

```dart
// WRONG: breaks with the language and with every wording change
await tester.tap(find.text('Close all'));

// RIGHT: the building block sets the key, the test uses it
await tester.tap(find.byKey(const ValueKey('tabs_close_all')));
```

**Eigener Überlauftest.** Die Suite hat ihn schon.

```dart
// WRONG: a second matrix in the tool file, slow and out of convention
testWidgets('no overflow at scale 3.0', (tester) async {
  tester.view.physicalSize = const Size(360, 640);
  await tester.pumpWidget(...);
  expect(tester.takeException(), isNull);
});

// RIGHT: only the suite call; special input for the matrix goes into matrixInput / matrixCheck
void main() => toolGuiSuite(caesarTool, cases: const [...], matrixInput: {'input': 'A long text ...'});
```

**Nicht reproduzierbar.** Zeit, Zufall und Dateien kommen von Fakes.

```dart
// WRONG: wall clock, unseeded random, real temp directory
final now = DateTime.now();
final dice = Random().nextInt(6);
final dir = Directory.systemTemp.createTempSync();

// RIGHT: fake clock of the environment, seeded random, fixtures and fake adapters
final now = h.env.clock.now();                // sketch: FakeClock starts at 1 700 000 000 000 ms
final dice = Random(42).nextInt(6);
final bytes = fixtureBytes('sample.png');      // test/fixtures/sample.png
```

**Ablehnung eines Werts.** Ein Fall, den das Feld ablehnt, läuft nur über die Oberfläche.

```dart
// WRONG: restore and link fall back to the default silently, so [restore+link] fails
ToolTestCase('shift above maximum', inputs: {'input': 'ABC', 'shift': 40}, expect: [ExpectFieldValue('shift', 25)])

// RIGHT: only the UI variant, because fromJson would use the default for a value outside min/max
ToolTestCase('shift above maximum', inputs: {'input': 'ABC', 'shift': 40}, variants: kUiOnly,
    expect: [ExpectFieldValue('shift', 25)])
```

**Ende des Tests.** Ohne `endTool` bleiben Fehler und Modelle unentdeckt.

```dart
// WRONG: the test ends with an expect, models are never disposed, late errors are missed
expect(readResultTexts(tester), contains('DEF'));

// RIGHT: endTool is the last line of every harness test
expect(readResultTexts(tester), contains('DEF'));
await endTool(tester, h);
```

> **Achtung:** Ein Auftrag "Test für ein Tool schreiben" ändert nur `test/tools/<kategorie>/<id>_gui_test.dart`, `test/fixtures/<id>/` und die Zeile des Tools in `known_missing_gui_tests.txt`. Nie `test/harness/**`, `core/`, `ui_kit/`, `app/`, `pubspec.yaml` oder Goldens.
