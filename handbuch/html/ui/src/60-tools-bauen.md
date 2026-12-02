# Tools bauen

Diese Seite führt Schritt für Schritt durch ein neues Tool, zeigt drei Beispiele (einfach, mittel, Ausnahme) und erklärt Familien, Symboltabellen und Ausnahme-Tools. Am Ende stehen die Migration eines Alt-Tools (vorher/nachher) und eine Checkliste. Die Beispiele sind Entwürfe im Sinn der Spezifikation: Sie zeigen die Form, die fertigen Pilot-Tools (`rotation_rot13`, `atbash`, `alphabetvalues`, `image_colorcorrections`) liegen im Projekt. Code-Kommentare sind englisch, wie im Projekt.

Zum Nachlesen:

- Was ein Tool ist und aus welchen Teilen es besteht: [Konzept: Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) und die Begriffe in [Das Tool-Modell](12-tool-modell.md).
- Welche Bausteine für Eingabe und Ausgabe zur Verfügung stehen: [Objektkatalog](40-objektkatalog.md), dort besonders [So bindest du einen Baustein an das Modell](40-objektkatalog.md#so-bindest-du-einen-baustein-an-das-modell).
- Wie ein Test aussieht: [Testen](70-testen.md).

Spezifikation: `01-architektur.md` §5, `03-framework.md`, `09-tools.md` §4 und §14, `09a-ausnahmen.md`.

## 1. Welche Art von Tool?

| Frage | Antwort | Weg |
|---|---|---|
| Eingaben und ein Ergebnis, normales Formular? | ja | **Standard-Tool** (`FormBody`), Abschnitt 2 |
| Dieselbe View mit anderen Parametern gibt es schon (zum Beispiel Zahlenfolgen)? | ja | **Familienmitglied**, Abschnitt 6 |
| Eine Geheimschrift als Bildtabelle? | ja | **Symboltabelle**, Abschnitt 7 |
| Nur eine Liste anderer Tools? | ja | **Auswahlgruppe** (Daten, kein Code) |
| Zeichnung, Datei, Karte, Spielfeld, Editor, Vollfläche? | ja | **Ausnahme-Tool**, Abschnitt 8 |
| Standardformular, aber mit Unterseiten oder Übergabe an ein anderes Tool? | ja | Standard-Tool mit `subRoutes` oder `ToolLink`, Abschnitt 8.3 |

Die Begriffe dahinter: [FormBody](12-tool-modell.md#formbody), [CustomBody](12-tool-modell.md#custombody), [ToolFamily](12-tool-modell.md#toolfamily), [SymbolTableDefinition](12-tool-modell.md#symboltabledefinition), [SelectionGroup](12-tool-modell.md#selectiongroup), [ToolLink](12-tool-modell.md#toollink).

## 2. Schritt für Schritt

| Schritt | Was | Ergebnis prüfen mit |
|---|---|---|
| 1 | **ID, Kategorie und Art festlegen.** ID `snake_case` (`^[a-z][a-z0-9_]*$`), nicht in der Liste der reservierten Pfade. Alte ID als Alias eintragen. Nur mit Begründung `CustomBody`. | Registry-Test (`ToolRegistry.assemble`) |
| 2 | **`logic/`** als reines Dart schreiben, mit Unit-Test. Keine Flutter-Importe, keine UI-Texte. | `flutter test test/tools/<kategorie>/<tool>/` |
| 3 | **`model.dart`:** Felder einmal deklarieren, Ergebnis als Getter. | doppelte Feld-IDs lösen ein `assert` aus |
| 4 | **`definition.dart`** und **`view.dart`:** Texte, Körper, nur `ui_kit/`-Bausteine. | GUI-Test |
| 5 | **Texte** `tool<Id>Title/Description/Example/Keywords` in `app_en.arb`. | ARB-Test |
| 6 | **Test** `<id>_gui_test.dart` mit `toolGuiSuite` und Testfällen. | `flutter test` |
| 7 | **Eintrag erzeugen:** `dart run tool/gen_tool_entries.dart`; dann `flutter analyze`, `flutter test`, `flutter run -d chrome`, Adresse `/tool/<id>?<feld>=<wert>` öffnen. | Adresse öffnet das Tool mit gefülltem Feld |

Ordner eines Tools:

```
// lib/tools/<kategorie>/<tool>/
lib/tools/cryptography/rotation_rot13/
  definition.dart        // ToolDefinition: id, category, texts, body
  model.dart             // ToolModel: fields + result getter
  view.dart              // widgets from ui_kit/ (optional if definition builds them inline)
  logic/rot13.dart       // pure Dart
test/tools/cryptography/rotation_rot13_gui_test.dart
test/tools/cryptography/rotation_rot13/logic/rot13_test.dart
```

> **Achtung:** Ein Tool-Auftrag berührt nur `tools/<kategorie>/<tool>/*`, `app_en.arb`, die erzeugte `tool_entries.g.dart` und `test/tools/<kategorie>/<tool>/*`. Änderungen an `core/`, `ui_kit/`, `app/` und `platform/` sind kein Tool-Auftrag (ARC-71). Fehlt ein Baustein, ist das ein eigener Auftrag.

Regeln für `view.dart`: nur `ui_kit/` und `core/`. Kein `TextField`, `DropdownButton`, `Switch`, `showDialog`, `SnackBar`, `Navigator.push`, kein `go_router`. Keine festen Breiten oder Höhen, kein `Row` mit `Expanded(flex:)`, kein `setState`, kein `TextEditingController`. Texte nur über `context.l10n`.

### 2.1 Durchgehendes Beispiel: Caesar-Chiffre

Die folgenden Dateien gehören zusammen und zeigen jeden Schritt der Tabelle. Das Tool hat drei Eingaben (Text, Modus, Verschiebung) und ein Ergebnis. Die ID ist `caesar`, die alte ID `Caesar_caesar` bleibt als Alias gültig, damit alte Links weiter funktionieren.

**Schritt 1: Ordnerbaum.** Alle Dateien liegen unter `lib/tools/cryptography/caesar/`, die Tests spiegeln den Pfad unter `test/`:

```
lib/tools/cryptography/caesar/
  logic/caesar.dart                 // step 2: pure Dart, no Flutter import
  model.dart                        // step 3: fields + result getter
  definition.dart                   // step 4: texts, body, id, category
lib/core/l10n/arb/app_en.arb        // step 5: only the English file is edited by hand
test/tools/cryptography/caesar/logic/caesar_test.dart    // step 2: test vectors live here
test/tools/cryptography/caesar_gui_test.dart             // step 6: wiring test, uses toolGuiSuite
lib/tools/generated/tool_entries.g.dart                  // step 7: generated, never edited by hand
```

**Schritt 2: `logic/caesar.dart`.** Reines Dart. Die Funktion kennt weder Felder noch Texte noch Flutter. Das ist der Grund, warum sie sich ohne Gerät testen lässt.

```dart
// lib/tools/cryptography/caesar/logic/caesar.dart
// Pure Dart: no Flutter import, no UI text, no ToolField (rule D9).

/// Shifts the 26 ASCII letters by [shift] places (0..25).
/// With [decrypt] the shift runs backwards. Every other character stays unchanged.
String caesar(String input, int shift, {bool decrypt = false}) {
  // Decrypting by n equals encrypting by 26 - n; the second modulo maps 26 back to 0.
  final offset = decrypt ? (26 - shift % 26) % 26 : shift % 26;
  final out = StringBuffer();
  for (final unit in input.codeUnits) {
    if (unit >= 0x41 && unit <= 0x5A) {
      // 'A'..'Z': rotate inside the upper case range
      out.writeCharCode((unit - 0x41 + offset) % 26 + 0x41);
    } else if (unit >= 0x61 && unit <= 0x7A) {
      // 'a'..'z': rotate inside the lower case range
      out.writeCharCode((unit - 0x61 + offset) % 26 + 0x61);
    } else {
      // digits, punctuation, umlauts, emoji: copied as they are
      out.writeCharCode(unit);
    }
  }
  return out.toString();
}
```

Der zugehörige Unit-Test enthält die Testvektoren. Sie stammen aus einer Referenz (hier von Hand gerechnet), nicht aus der Ausgabe der App:

```dart
// test/tools/cryptography/caesar/logic/caesar_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/cryptography/caesar/logic/caesar.dart';

void main() {
  // The test name starts with the catalogue id (T-TL-n), a script compares names and catalogue.
  test('T-TL caesar encrypts with shift three', () {
    expect(caesar('ABC', 3), 'DEF');
  });
  test('T-TL caesar keeps case, punctuation and spaces', () {
    expect(caesar('Hello, World!', 3), 'Khoor, Zruog!');
  });
  test('T-TL caesar decrypts what it encrypted', () {
    expect(caesar(caesar('Geocaching', 7), 7, decrypt: true), 'Geocaching');
  });
  test('T-TL caesar handles the borders of the shift range', () {
    expect(caesar('ABC', 0), 'ABC');      // minimum: identity
    expect(caesar('ABC', 25), 'ZAB');     // maximum: one step backwards
  });
}
```

**Schritt 3: `model.dart`.** Das Modell deklariert jede Eingabe **einmal** als Feld. Die Feld-IDs (`input`, `mode`, `shift`) sind stabil: Sie stehen in gespeicherten Ständen und in Teilen-Links. Das Ergebnis ist ein Getter und wird nie gespeichert (siehe [ToolModel](12-tool-modell.md#toolmodel) und [ToolField](12-tool-modell.md#toolfield)).

```dart
// lib/tools/cryptography/caesar/model.dart
import 'package:gc_wizard/core/error/app_exception.dart';
import 'package:gc_wizard/core/error/result.dart';
import 'package:gc_wizard/core/tool/tool_model.dart';
import 'package:gc_wizard/tools/cryptography/caesar/logic/caesar.dart';

/// The two equal modes of the tool. A choice field stores the enum [Enum.name], never the index.
enum CaesarMode { encrypt, decrypt }

class CaesarModel extends ToolModel {
  CaesarModel() {
    // All fields are created in the constructor, through the factories of ToolModel.
    // Ids are the old web API parameter names where the old tool had them.
    input = text('input');
    mode = choice<CaesarMode>('mode', CaesarMode.values, CaesarMode.encrypt);
    // min/max are enforced by the field: a link with shift=99 falls back to the default 3.
    shift = integer('shift', 3, min: 0, max: 25);
  }

  late final ToolField<String> input;
  late final ChoiceField<CaesarMode> mode;
  late final ToolField<int> shift;

  /// Derived value, recomputed on every read. Empty input is a silent "no result" (no error text).
  Result<String> get result => input.value.isEmpty
      ? const Err(InvalidInputException(fieldId: 'input', problem: InputProblem.empty))
      : Ok(caesar(input.value, shift.value, decrypt: mode.value == CaesarMode.decrypt));
}
```

**Schritt 4: `definition.dart`.** Die Definition setzt alles zusammen: ID, Kategorie, Texte, Modell und Körper. Der `FormBody` hat drei Fächer: `input`, `options`, `output` (siehe [ToolDefinition](12-tool-modell.md#tooldefinition) und [FormBody](12-tool-modell.md#formbody)). Der Rahmen ordnet sie nach Fensterklasse an, das Tool entscheidet nichts über Spalten.

```dart
// lib/tools/cryptography/caesar/definition.dart
import 'package:gc_wizard/core/l10n/l10n.dart';                     // context.l10n
import 'package:gc_wizard/core/l10n/generated/app_localizations.dart';
import 'package:gc_wizard/core/tool/tool_definition.dart';
import 'package:gc_wizard/ui_kit/ui_kit.dart';                      // barrel: all Gcw* building blocks
import 'package:gc_wizard/tools/cryptography/caesar/model.dart';

/// Maps the enum value to a localized label. The widget never shows the enum name.
String _modeLabel(AppLocalizations l, CaesarMode m) => switch (m) {
      CaesarMode.encrypt => l.toolCaesarModeEncrypt,
      CaesarMode.decrypt => l.toolCaesarModeDecrypt,
    };

// The variable name is what the generated tool_entries.g.dart refers to.
final caesarTool = ToolDefinition<CaesarModel>(
  id: 'caesar',                                   // stable, snake_case, unique
  category: ToolCategory.cryptography,
  aliases: const ['Caesar_caesar'],               // old long id: old links and favourites keep working
  // texts: one place for title, description, example, keywords (keys: tool<Id>…)
  texts: (l) => ToolTexts(
    title: l.toolCaesarTitle,
    description: l.toolCaesarDescription,
    example: l.toolCaesarExample,
    keywords: l.toolCaesarKeywords,
  ),
  createModel: CaesarModel.new,                   // a new model per opened tool (and per tab)
  body: FormBody<CaesarModel>(
    // Slot 1: the fields the user fills in. Bound with field:, no controller, no setState.
    input: (context, m) => GcwStack(children: [
      GcwChoice.enumField<CaesarMode>(
        field: m.mode,                            // the values come from the field, not from a second list
        label: context.l10n.toolCaesarMode,
        labelOf: (v) => _modeLabel(context.l10n, v),
      ),
      GcwTextInput(field: m.input, label: context.l10n.toolCaesarInput),
    ]),
    // Slot 2: optional, collapsible. On a phone it starts collapsed and shows the summary line.
    options: (context, m) => GcwSettings(
      summary: context.l10n.toolCaesarSummary(m.shift.value),
      children: [GcwNumberInput(field: m.shift, label: context.l10n.toolCaesarShift)],
    ),
    // Slot 3 (required): the result. GcwResultArea shows Ok as result, Err as error or nothing.
    output: (context, m) => GcwResultArea<String>(
      result: m.result,
      builder: (text) => GcwResult(text: text, monospace: true),
    ),
    // The line pinned above the keyboard on a phone while the user types.
    resultSummary: (m) => m.result.when(ok: (t) => t, err: (_) => null),
  ),
);
```

**Schritt 5: Texte.** Neue Schlüssel stehen nur in `app_en.arb`. Die Namen folgen der Regel `tool<Id>Title`, `…Description`, `…Example`, `…Keywords`, weitere Schlüssel beginnen mit `tool<Id>`. Die anderen Sprachen kommen über Crowdin.

```json
// lib/core/l10n/arb/app_en.arb (excerpt)
{
  "toolCaesarTitle": "Caesar cipher",
  "toolCaesarDescription": "Shifts every letter by a fixed number of places in the alphabet.",
  "toolCaesarExample": "ABC, shift 3 → DEF",
  "toolCaesarKeywords": "caesar shift rotation substitution",
  "toolCaesarMode": "Mode",
  "toolCaesarModeEncrypt": "Encrypt",
  "toolCaesarModeDecrypt": "Decrypt",
  "toolCaesarInput": "Text",
  "toolCaesarShift": "Shift",
  "toolCaesarSummary": "Shift {shift}",
  "@toolCaesarSummary": {
    "description": "Collapsed summary of the options card",
    "placeholders": { "shift": { "type": "int" } }
  }
}
```

**Schritt 6: GUI-Test.** Eine Datei, ein Aufruf `toolGuiSuite`, eine Liste von Fällen. Die Erwartungswerte kommen aus dem Logiktest oben. Warum das so aussieht, steht in [Testen](70-testen.md#4-testfalle-deklarieren).

```dart
// test/tools/cryptography/caesar_gui_test.dart
@Tags(['gui'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/cryptography/caesar/definition.dart';
import 'package:gc_wizard/tools/cryptography/caesar/model.dart';

import '../../harness/harness.dart';

void main() => toolGuiSuite(caesarTool, cases: const [
      // Every value of the choice field appears in at least one case.
      ToolTestCase('encrypts with shift three',
          inputs: {'input': 'ABC', 'mode': CaesarMode.encrypt, 'shift': 3},
          expect: [ExpectResultText('DEF')]),
      ToolTestCase('decrypts with shift three',
          inputs: {'input': 'DEF', 'mode': CaesarMode.decrypt, 'shift': 3},
          expect: [ExpectResultText('ABC')]),
      // Borders of the integer field: minimum and maximum.
      ToolTestCase('shift zero returns the input', inputs: {'input': 'ABC', 'shift': 0}, expect: [ExpectResultText('ABC')]),
      ToolTestCase('shift twenty-five wraps around', inputs: {'input': 'ABC', 'shift': 25}, expect: [ExpectResultText('ZAB')]),
      // Punctuation and case survive (default mode, default shift 3).
      ToolTestCase('keeps punctuation and case', inputs: {'input': 'Hello, World!'}, expect: [ExpectResultText('Khoor, Zruog!')]),
      // The only Err path of the logic is empty input: it is silent.
      ToolTestCase('empty input shows no result', expect: [ExpectNoResult()]),
      // The tool has a resultSummary: one case checks the pinned line.
      ToolTestCase('summary repeats the result', inputs: {'input': 'ABC'}, expect: [ExpectSummary('DEF')]),
    ]);
```

**Schritt 7: Eintrag erzeugen und prüfen.**

```bash
# from the repository root
dart run tool/gen_tool_entries.dart       # writes lib/tools/generated/tool_entries.g.dart
flutter analyze                           # no finding allowed
flutter test test/tools/cryptography/     # logic test + GUI suite
flutter run -d chrome --no-deprecated-js-interop
# then open: /tool/caesar?input=Hello&shift=5   (the fields come from the link)
```

> **Tipp:** Ein Link wie `/tool/caesar?input=Hello&shift=5` füllt die Felder `input` und `shift`. Ein falscher Wert (`shift=99`) fällt still auf den Standardwert zurück. Das ist die schnellste Prüfung, ob Feld-IDs und Grenzen stimmen.

## 3. Beispiel einfach: ROT-13

ROT-13 hat ein Textfeld und ein Ergebnis. Alle sieben Dateien sind unten gezeigt.

**Logik** (`logic/rot13.dart`): eine reine Funktion.

```dart
// lib/tools/cryptography/rotation_rot13/logic/rot13.dart
/// Rotates the 26 ASCII letters by 13 places. Digits, punctuation and other characters stay.
String rot13(String input) {
  final out = StringBuffer();
  for (final unit in input.codeUnits) {
    if (unit >= 0x41 && unit <= 0x5A) {
      out.writeCharCode((unit - 0x41 + 13) % 26 + 0x41);
    } else if (unit >= 0x61 && unit <= 0x7A) {
      out.writeCharCode((unit - 0x61 + 13) % 26 + 0x61);
    } else {
      out.writeCharCode(unit);
    }
  }
  return out.toString();
}
```

**Logiktest** (die Testvektoren stehen hier, nicht in der Oberfläche):

```dart
// test/tools/cryptography/rotation_rot13/logic/rot13_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/cryptography/rotation_rot13/logic/rot13.dart';

void main() {
  test('T-TL rot13 keeps digits and punctuation', () {
    expect(rot13('Hello, World 123!'), 'Uryyb, Jbeyq 123!');
  });
  test('T-TL rot13 applied twice returns the input', () {
    expect(rot13(rot13('Geocaching')), 'Geocaching');
  });
}
```

**Modell** (`model.dart`): ein Feld, ein berechnetes Ergebnis. Leere Eingabe ist ein neutraler Fehler.

```dart
// lib/tools/cryptography/rotation_rot13/model.dart
import 'package:gc_wizard/core/error/app_exception.dart';
import 'package:gc_wizard/core/error/result.dart';
import 'package:gc_wizard/core/tool/tool_model.dart';
import 'package:gc_wizard/tools/cryptography/rotation_rot13/logic/rot13.dart';

class Rot13Model extends ToolModel {
  Rot13Model() {
    input = text('input');          // id = old web API parameter name
  }
  late final ToolField<String> input;

  // The result is derived, never stored. Empty input is silent (no error shown).
  Result<String> get result => input.value.isEmpty
      ? const Err(InvalidInputException(fieldId: 'input', problem: InputProblem.empty))
      : Ok(rot13(input.value));
}
```

**Definition** (`definition.dart`): Texte, Körper, `resultSummary` für die angeheftete Zeile über der Tastatur.

```dart
// lib/tools/cryptography/rotation_rot13/definition.dart
import 'package:gc_wizard/core/tool/tool_definition.dart';
import 'package:gc_wizard/ui_kit/ui_kit.dart';
import 'package:gc_wizard/tools/cryptography/rotation_rot13/model.dart';

final rot13Tool = ToolDefinition<Rot13Model>(
  id: 'rotation_rot13',
  category: ToolCategory.cryptography,
  aliases: const ['rot13'],
  texts: (l) => ToolTexts(
    title: l.toolRotationRot13Title,
    description: l.toolRotationRot13Description,
    example: l.toolRotationRot13Example,
    keywords: l.toolRotationRot13Keywords,
  ),
  createModel: Rot13Model.new,
  body: FormBody<Rot13Model>(
    input: (context, m) => GcwTextInput(field: m.input, label: context.l10n.toolRotationRot13Input),
    output: (context, m) => GcwResultArea<String>(
      result: m.result,
      builder: (text) => GcwResult(text: text, monospace: true),
    ),
    resultSummary: (m) => m.result.when(ok: (t) => t, err: (_) => null),
  ),
);
```

**Texte** (nur `app_en.arb`, lowerCamelCase):

```json
// lib/core/l10n/arb/app_en.arb (excerpt)
{
  "toolRotationRot13Title": "ROT13",
  "toolRotationRot13Description": "Rotates every letter by 13 places. Applying it twice returns the original text.",
  "toolRotationRot13Example": "Hello → Uryyb",
  "toolRotationRot13Keywords": "rot13 rotation caesar substitution",
  "toolRotationRot13Input": "Text"
}
```

**GUI-Test** (eine Datei, eine Suite; siehe Seite [Testen](70-testen.md)):

```dart
// test/tools/cryptography/rotation_rot13_gui_test.dart
@Tags(['gui'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/cryptography/rotation_rot13/definition.dart';

import '../../harness/harness.dart';

void main() => toolGuiSuite(rot13Tool, cases: const [
      ToolTestCase('rotates letters and keeps digits and punctuation',
          inputs: {'input': 'Hello, World 123!'}, expect: [ExpectResultText('Uryyb, Jbeyq 123!')]),
      ToolTestCase('empty input shows no result', expect: [ExpectNoResult()]),
    ]);
```

**Eintrag erzeugen und prüfen:**

```bash
# from the repository root
dart run tool/gen_tool_entries.dart
flutter analyze
flutter test test/tools/cryptography/
flutter run -d chrome --no-deprecated-js-interop    # open /tool/rotation_rot13?input=abc
```

Der Generator schreibt einen `ToolEntry` mit `deferred as` in `lib/tools/generated/tool_entries.g.dart`. Diese Datei wird nie von Hand geändert. Was ein [ToolEntry](12-tool-modell.md#toolentry) ist und wie [ToolLoader](12-tool-modell.md#toolloader) das Modul beim Öffnen nachlädt, steht im Konzept [Lazy-Loading](10-konzepte.md#7-lazy-loading).

## 4. Beispiel mittel: Buchstabenwerte

Ein Tool mit Auswahlliste, Schalter, Optionen, Tabelle und angehefteter Ergebniszeile. Es ist an das Pilot-Tool `alphabetvalues` angelehnt. Die Eingabe "Hello" ergibt die Zeile `8 5 12 12 15 = 52`. Die Bausteine: [GcwChoice](41-katalog-eingabe.md#gcwchoice), [GcwSwitch](41-katalog-eingabe.md#gcwswitch), [GcwSettings](43-katalog-struktur.md#gcwsettings), [GcwTable](42-katalog-ausgabe.md#gcwtable), [GcwResultArea](42-katalog-ausgabe.md#gcwresultarea).

**Logik:** gibt ein `Result` mit Fehlertyp zurück. Zu lange Eingabe ist ein `LimitExceededException`, kein Absturz.

```dart
// logic/letter_values.dart (pure Dart, no Flutter)
import 'package:gc_wizard/core/error/app_exception.dart';
import 'package:gc_wizard/core/error/result.dart';

typedef LetterValue = ({String letter, int value});

const int kMaxInput = 10000;

/// [alphabet] is 'forward' (A=1) or 'reverse' (A=26). Unknown characters are skipped.
Result<List<LetterValue>> letterValues(String input, String alphabet) {
  if (input.length > kMaxInput) {
    return const Err(LimitExceededException(LimitKind.inputSize, max: kMaxInput));
  }
  final rows = <LetterValue>[];
  for (final rune in input.toUpperCase().runes) {
    if (rune < 0x41 || rune > 0x5A) continue;
    final index = rune - 0x40;                       // A=1 .. Z=26
    rows.add((letter: String.fromCharCode(rune), value: alphabet == 'reverse' ? 27 - index : index));
  }
  return Ok(rows);
}
```

**Modell:** `pick` für die Auswahlliste (der Schlüssel wird gespeichert, nie der Anzeigetext), `flag` für den Schalter. `legacyNames` bildet alte Linkwerte auf neue Schlüssel ab.

```dart
// model.dart
class LetterValuesModel extends ToolModel {
  LetterValuesModel() {
    input = text('input');
    alphabet = pick('alphabet', const ['forward', 'reverse'], 'forward',
        legacyNames: const {'normal': 'forward'});     // old link value -> new key
    showSum = flag('show_sum', initial: true);
  }
  late final ToolField<String> input;
  late final PickField alphabet;
  late final ToolField<bool> showSum;

  Result<List<LetterValue>> get result => letterValues(input.value, alphabet.value);

  int get sum => result.when(ok: (rows) => rows.fold(0, (s, r) => s + r.value), err: (_) => 0);
}
```

**Definition:** drei Fächer. Die Optionen stehen eingeklappt in `GcwSettings` mit einer Zusammenfassung. Die Tabelle hat keine festen Spaltenbreiten.

```dart
// definition.dart (excerpt)
body: FormBody<LetterValuesModel>(
  input: (context, m) => GcwStack(children: [
    GcwTextInput(field: m.input, label: context.l10n.toolAlphabetValuesInput),
    GcwChoice.pickField(
      field: m.alphabet,
      label: context.l10n.toolAlphabetValuesAlphabet,
      labelOf: (key) => alphabetLabel(context.l10n, key),   // key -> localized text
    ),
  ]),
  options: (context, m) => GcwSettings(
    summary: m.showSum.value ? context.l10n.toolAlphabetValuesSummaryWithSum : context.l10n.toolAlphabetValuesSummary,
    children: [GcwSwitch(field: m.showSum, label: context.l10n.toolAlphabetValuesShowSum)],
  ),
  output: (context, m) => GcwResultArea<List<LetterValue>>(
    result: m.result,
    builder: (rows) => GcwTable(
      columns: const [GcwColumn(header: 'A'), GcwColumn(header: '#', type: GcwColumnType.number)],
      rows: [for (final r in rows) [r.letter, r.value]],
      footerRows: m.showSum.value ? [['Σ', m.sum]] : const [],
    ),
  ),
  // pinned above the keyboard on phones while typing
  resultSummary: (m) => m.result.when(
    ok: (rows) => rows.isEmpty ? null : '${rows.map((r) => r.value).join(' ')} = ${m.sum}',
    err: (_) => null,
  ),
),
```

Die Hilfsfunktion `alphabetLabel` übersetzt den Schlüssel in einen Text. Sie liegt neben der Definition, nie im Modell:

```dart
// definition.dart (helper, same file)
/// Maps a stored pick key to the localized label. Unknown keys fall back to the key itself,
/// so an old stored value never crashes the view.
String alphabetLabel(AppLocalizations l, String key) => switch (key) {
      'forward' => l.toolAlphabetValuesAlphabetForward,   // "A = 1 … Z = 26"
      'reverse' => l.toolAlphabetValuesAlphabetReverse,   // "A = 26 … Z = 1"
      _ => key,
    };
```

Texte dazu (Ausschnitt):

```json
// lib/core/l10n/arb/app_en.arb (excerpt)
{
  "toolAlphabetValuesTitle": "Letter values",
  "toolAlphabetValuesInput": "Text",
  "toolAlphabetValuesAlphabet": "Alphabet",
  "toolAlphabetValuesAlphabetForward": "A = 1 … Z = 26",
  "toolAlphabetValuesAlphabetReverse": "A = 26 … Z = 1",
  "toolAlphabetValuesShowSum": "Show sum",
  "toolAlphabetValuesSummary": "Alphabet and sum",
  "toolAlphabetValuesSummaryWithSum": "Alphabet · with sum"
}
```

Der Test deckt jede Regel der Mindestanforderungen ab: beide Werte der Auswahl, Fehlerfall, neutraler Fall, Tabelle, Zusammenfassung:

```dart
// test/tools/science_and_technology/alphabetvalues_gui_test.dart (excerpt)
void main() => toolGuiSuite(alphabetValuesTool, cases: [
      ToolTestCase('lists the values of Hello and their sum',
          inputs: {'input': 'Hello'},
          expect: [
            ExpectTable([['H', '8'], ['E', '5'], ['L', '12'], ['L', '12'], ['O', '15']], footer: [['Σ', '52']]),
            ExpectSummary('8 5 12 12 15 = 52'),
          ]),
      ToolTestCase('reverse alphabet counts from the end',
          inputs: {'input': 'AZ', 'alphabet': 'reverse'},
          expect: [ExpectTable([['A', '26'], ['Z', '1']], footer: [['Σ', '27']])]),
      ToolTestCase('switching the sum off removes the footer',
          inputs: {'input': 'AB', 'show_sum': false},
          expect: [ExpectTable([['A', '1'], ['B', '2']])]),
      // input above the limit: the logic returns Err(LimitExceededException)
      ToolTestCase('too long input shows a limit error',
          inputs: {'input': 'A' * 10001},
          expect: [ExpectResultError(LimitExceededException(LimitKind.inputSize, max: 10000))]),
      ToolTestCase('empty input shows no result', expect: [ExpectNoResult()]),
    ]);
```

Was dieses Beispiel zeigt:

| Aspekt | Umsetzung |
|---|---|
| Auswahl aus Datenliste | `pick` + `GcwChoice.pickField` |
| Fehler als Wert | `Result` mit `LimitExceededException`, Anzeige durch `GcwResultArea` |
| Optionen | `GcwSettings` mit Zusammenfassung (auf `compact` eingeklappt) |
| Tabelle | `GcwTable` mit Fußzeile, nie sortiert oder gefiltert |
| Ergebniszeile über der Tastatur | `resultSummary` |
| Alte Links | `legacyNames` am `pick`-Feld |

Was beim Tippen passiert, wenn der Nutzer "Hello" eingibt:

| Schritt | Was geschieht |
|---|---|
| 1 | `GcwTextInput` schreibt den Text in `m.input.value`. Das Feld benachrichtigt das Modell. |
| 2 | Die View baut neu. `m.result` rechnet `letterValues('Hello', 'forward')` neu. |
| 3 | `GcwResultArea` zeigt eine `GcwTable` mit fünf Zeilen und der Summenzeile. |
| 4 | Auf dem Handy erscheint über der Tastatur die Zeile `8 5 12 12 15 = 52`, solange getippt wird. |
| 5 | Nach 400 ms Pause speichert der [ToolHost](12-tool-modell.md#toolhost) den Stand als "Fortsetzen"-Stand. |

> **Tipp:** Test-Fälle für dieses Tool: Mitte (`Hello`), neutrale Eingabe (leer), beide Werte der Auswahl, Überschreitung von `kMaxInput` (`ExpectResultError`) und ein Fall mit `ExpectSummary('8 5 12 12 15 = 52')`.

## 5. Beispiel Ausnahme: `CustomBody`

Ein [CustomBody](12-tool-modell.md#custombody) ist nötig, wenn das Standardschema nicht trägt, zum Beispiel bei der Farbkorrektur: Die Vorschau soll oben fixiert bleiben, die Regler scrollen darunter. Dieses Beispiel zeigt die Form (Pilot-Tool `image_colorcorrections`) in vier Teilen: Logik, Modell, Definition mit Ansicht und Test. Eingesetzte Bausteine: [GcwFileInput](41-katalog-eingabe.md#gcwfileinput), [GcwNumberInput](41-katalog-eingabe.md#gcwnumberinput), [GcwTask](42-katalog-ausgabe.md#gcwtask), [GcwImageView](42-katalog-ausgabe.md#gcwimageview), [GcwFieldRow](43-katalog-struktur.md#gcwfieldrow), [GcwButton](45-katalog-aktionen.md#gcwbutton).

**Logik:** Die Rechnung arbeitet auf einem RGBA-Puffer und ist reines Dart. Das Dekodieren und Kodieren von PNG übernimmt das reine Dart-Paket `image` in einer eigenen Datei, damit die Rechnung ohne Bilddatei testbar bleibt.

```dart
// lib/tools/images_and_files/image_colorcorrections/logic/color_correction.dart
import 'dart:typed_data';

/// Applies brightness and contrast to an RGBA buffer (4 bytes per pixel, alpha is kept).
/// [brightness] and [contrast] are in -1..1, 0 means "unchanged".
/// [isCancelled] is polled once per row so that a new slider position can stop the old run.
Uint8List correctRgba(
  Uint8List rgba, {
  required int width,
  required double brightness,
  required double contrast,
  bool Function()? isCancelled,
}) {
  final out = Uint8List.fromList(rgba);
  final factor = 1 + contrast;               // contrast scales the distance from mid grey
  final rowBytes = width * 4;
  for (var row = 0; row * rowBytes < out.length; row++) {
    if (isCancelled?.call() ?? false) break; // cooperative cancellation (also works on the web)
    final start = row * rowBytes;
    for (var i = start; i < start + rowBytes && i < out.length; i += 4) {
      for (var c = 0; c < 3; c++) {          // R, G, B; the alpha byte at i + 3 stays untouched
        final v = (out[i + c] - 128) * factor + 128 + brightness * 255;
        out[i + c] = v.clamp(0, 255).round();
      }
    }
  }
  return out;
}
```

```dart
// lib/tools/images_and_files/image_colorcorrections/logic/image_codec.dart
// Decoding and encoding with the pure Dart package `image` (rule D9: allowed in logic/).
import 'dart:typed_data';

typedef RgbaImage = ({Uint8List rgba, int width, int height});

/// Throws DataFormatException(DataKind.unknownFormat) for bytes that are no png or jpeg.
RgbaImage decodeToRgba(Uint8List bytes) => throw UnimplementedError('body uses package:image');

/// Encodes an RGBA buffer as PNG (signature 89 50 4E 47).
Uint8List encodePng(RgbaImage image) => throw UnimplementedError('body uses package:image');
```

> **Achtung:** Die beiden Funktionen in `image_codec.dart` sind hier nur als Signatur gezeigt. Der Rumpf ruft das Paket `image` auf. Die genauen Aufrufe hängen von der Version in `pubspec.yaml` ab.

**Modell:** Binärdaten sind kein Feld. Das Bild liegt in einem `ToolAssetSlot`, nur im Arbeitsspeicher. Die Regler sind `decimal`-Felder mit Grenzen. Siehe [ToolAssetSlot](12-tool-modell.md#toolassetslot).

```dart
// lib/tools/images_and_files/image_colorcorrections/model.dart
import 'package:gc_wizard/core/tool/tool_asset.dart';
import 'package:gc_wizard/core/tool/tool_model.dart';

class ColorCorrectionModel extends ToolModel {
  ColorCorrectionModel() {
    // The slot is registered with asset(): the model listens to it, so loading a file
    // notifies the model and rebuilds the view. Bytes are never saved (FW-38),
    // history and tabs keep only an AssetHint (name, type, size).
    image = asset(ToolAssetSlot('image', accept: const ['image/png', 'image/jpeg']));
    brightness = decimal('brightness', 0, min: -1, max: 1);
    contrast = decimal('contrast', 0, min: -1, max: 1);
  }
  late final ToolAssetSlot image;
  late final ToolField<double> brightness, contrast;
}
```

**Definition und Ansicht:** Der Grund (`reason`) ist Pflicht. Eine View passt sich über `windowClassOf(context)` an alle Fensterklassen an. Die Vorschau läuft als `GcwTask` mit Entprellung: Ein neuer Wert in `taskKey` bricht den alten Lauf ab und startet neu.

```dart
// lib/tools/images_and_files/image_colorcorrections/definition.dart
final colorCorrectionTool = ToolDefinition<ColorCorrectionModel>(
  id: 'image_colorcorrections',
  category: ToolCategory.imagesAndFiles,
  requires: {Capability.fileSystem},          // loads a file: without it the tool shows an explanation
  texts: (l) => ToolTexts(
    title: l.toolImageColorcorrectionsTitle,
    description: l.toolImageColorcorrectionsDescription,
  ),
  createModel: ColorCorrectionModel.new,
  body: CustomBody<ColorCorrectionModel>(
    // Mandatory and non-empty, otherwise ToolRegistry.assemble reports customWithoutReason.
    reason: 'preview stays pinned while sliders scroll; output is an image, not a text result',
    builder: (context, m) {
      // The model is a ChangeNotifier and listens to its asset slot: one builder is enough.
      return ListenableBuilder(
        listenable: m,
        builder: (context, _) {
          final loaded = m.image.value != null;
          final preview = loaded ? _Preview(model: m) : const SizedBox.shrink();
          final controls = _Controls(model: m);
          // One view for every window class: compact stacks, wide places side by side.
          return switch (windowClassOf(context)) {
            WindowClass.compact => Column(children: [
                ConstrainedBox(               // pinned preview, at most 40 % of the height
                  constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.4),
                  child: preview,
                ),
                Expanded(child: SingleChildScrollView(child: controls)),
              ]),
            _ => GcwFieldRow(                  // wide: preview and sliders side by side
                minChildWidth: 320,
                children: [preview, SingleChildScrollView(child: controls)],
              ),
          };
        },
      );
    },
  ),
);

class _Controls extends StatelessWidget {
  const _Controls({required this.model});
  final ColorCorrectionModel model;

  @override
  Widget build(BuildContext context) {
    return GcwStack(children: [
      // Binary input: the slot, not a field. Sources the platform cannot offer are hidden by the block.
      GcwFileInput(asset: model.image, label: context.l10n.toolImageColorcorrectionsFile, types: const ['png', 'jpg', 'jpeg']),
      // Sliders: a decimal field with min/max and style slider. They are always there,
      // so every field exists in every state; only the preview waits for the image.
      GcwNumberInput.decimal(
        field: model.brightness,
        label: context.l10n.toolImageColorcorrectionsBrightness,
        style: GcwNumberStyle.slider,
      ),
      GcwNumberInput.decimal(
        field: model.contrast,
        label: context.l10n.toolImageColorcorrectionsContrast,
        style: GcwNumberStyle.slider,
      ),
      GcwButton(
        label: context.l10n.toolImageColorcorrectionsReset,
        style: GcwButtonStyle.outlined,
        onPressed: () { model.brightness.reset(); model.contrast.reset(); },
      ),
    ]);
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.model});
  final ColorCorrectionModel model;

  @override
  Widget build(BuildContext context) {
    final asset = model.image.value!;
    return GcwTask<GcwImage>(
      // A new key cancels the running task and starts a new one. Records compare by value.
      taskKey: (asset.name, model.brightness.value, model.contrast.value),
      debounce: const Duration(milliseconds: 150),     // one computation per slider gesture
      run: (task) async {
        final source = decodeToRgba(asset.bytes);
        final corrected = correctRgba(
          source.rgba,
          width: source.width,
          brightness: model.brightness.value,
          contrast: model.contrast.value,
          isCancelled: () => task.isCancelled,
        );
        task.progress(1);
        return GcwImage(bytes: encodePng((rgba: corrected, width: source.width, height: source.height)), name: asset.name, extension: 'png');
      },
      builder: (context, image) => GcwImageView(images: [image]),
    );
  }
}
```

**Test:** Standard-Suite plus Rezept `X10`. Das Bild lässt sich nicht eintippen, deshalb setzt ein `ModelStep` den Slot; ein solcher Fall läuft nur über die Oberfläche (`kUiOnly`) und besteht nicht nur aus einem `ModelStep` (TST-74). Die Rezeptfunktion legt `test/harness/recipes/` fest, das Beispiel zeigt nur die Aufrufstelle.

```dart
// test/tools/images_and_files/image_colorcorrections_gui_test.dart
@Tags(['gui'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/images_and_files/image_colorcorrections/definition.dart';

import '../../harness/harness.dart';
import '../../harness/recipes/x10.dart';

void main() {
  toolGuiSuite(
    colorCorrectionTool,
    cases: [
      // The 8x8 fixture is loaded by a model step (a file cannot be typed), so the case
      // runs only through the UI (kUiOnly). The slider value is entered through the widget.
      ToolTestCase('brightness slider keeps the entered value',
          inputs: const {'brightness': 0.5},
          steps: [ModelStep((m) => m.image.load(fixtureAsset('gradient_8x8.png')))],
          variants: kUiOnly,
          expect: const [ExpectFieldValue('brightness', 0.5)]),
    ],
    // The overflow matrix needs an image, otherwise it would only test the empty state.
    matrixCheck: (tester, h) async => h.model.image.load(fixtureAsset('gradient_8x8.png')),
    // The slot is a notifier owned by the model: the dispose test must know it.
    disposables: (m) => [m.image],
  );
  // Recipe X10: preview height, debounce with FakeClock, reset (see 10a-test-rezepte.md).
  recipeX10(colorCorrectionTool);
}
```

Was bei jedem `CustomBody` gilt:

- `reason` ist nicht leer. Sonst meldet die Registry `customWithoutReason`.
- Der Rahmen liefert Titelzeile, Zurück, Menü, Teilen und Fehlergrenze. Das Tool besitzt den Rest der Fläche.
- **Eine** View für alle Fensterklassen (`windowClassOf(context)`), nicht zwei Dateien. Auch hier gelten keine festen Breiten oder Höhen für Inhalt. Wie die Fläche eines Ausnahme-Tools aufgeteilt wird, steht in dessen Zeile in `09a-ausnahmen.md`. Zur [WindowClass](12-tool-modell.md#windowclass) gehört das Layout der [ToolPage](12-tool-modell.md#toolpage), die nur der `FormBody` nutzt.
- Tool-eigene Menüeinträge stehen in `ToolDefinition.menuItems`, nicht in der View.
- Der Test besteht aus der Standard-Suite **und** dem Rezept der Ausnahme (hier `X10`).
- Binärdaten gehen nie in Felder. `ToolAssetSlot` hält sie im Arbeitsspeicher. Gespeichert wird nur Name, Typ und Größe.
- Fehlt eine Fähigkeit (hier `fileSystem`), zeigt der Rahmen eine Erklärung statt des Inhalts. Das Tool prüft das nie selbst: siehe [Capability](12-tool-modell.md#capability).

## 6. Familien

Eine Familie liefert viele Tools mit **einer** View und **einem** Modell. Ein neues Mitglied ist ein Datensatz, kein Code. Siehe [ToolFamily](12-tool-modell.md#toolfamily) und das Konzept [Registry, Familien, Gruppen, Symboltabellen](11-konzepte-rahmen.md#12-registry-familien-gruppen-symboltabellen).

| Schritt | Was |
|---|---|
| 1 | Zeile in `tools/family_members.csv`: ID, Familie, Kategorie, Elterngruppe, Aliase, `isBeta` |
| 2 | Parameterwerte des Mitglieds (zum Beispiel die Folge) in die Parameterquelle des Generators |
| 3 | Texte `tool<Id>Title/…` in `app_en.arb` |
| 4 | `dart run tool/gen_families.dart`, danach `gen_tool_entries` |
| 5 | Familien-Test: `familyGuiSuite` prüft alle Mitglieder (öffnen, Beispieleingabe, kein Überlauf) |

Die Daten für Schritt 1 sehen so aus (Spalten `family;new_id;old_long_id;class;parent_group;also_in_groups`):

```
numbersequence_nth;fibonacci_numbersequence_nth;NumberSequenceFibonacciNthNumber_numbersequence_nth;STANDARD;numbersequence_fibonacci_group;
```

Die Familie selbst besteht aus Parametern, Modell und **einem** Körper für alle Mitglieder. Das Beispiel ist verkleinert auf zwei Folgen:

```dart
// lib/tools/science_and_technology/numbersequence/family.dart (shortened to two members)

/// The data that differs per member. The view never looks at the member id, only at these params.
enum SequenceKind { fibonacci, lucas }

class SequenceParams {
  const SequenceParams({required this.kind, required this.maxIndex});
  final SequenceKind kind;
  final int maxIndex;               // upper limit of the index field, differs per sequence
}

class NthNumberModel extends ToolModel {
  // createModel of the family receives the params of the member: one model class, many members.
  NthNumberModel(this.params) {
    index = integer('index', 1, min: 1, max: params.maxIndex);
  }
  final SequenceParams params;
  late final ToolField<int> index;

  Result<BigInt> get result => runCatching(() => nthNumber(params.kind, index.value));
}

final nthNumberFamily = ToolFamily<NthNumberModel, SequenceParams>(
  id: 'numbersequence_nth',
  category: ToolCategory.scienceAndTechnology,
  members: [
    // One member = one data record: own id, own texts, own aliases. No code.
    FamilyMember<SequenceParams>(
      id: 'fibonacci_numbersequence_nth',
      params: const SequenceParams(kind: SequenceKind.fibonacci, maxIndex: 10000),
      texts: (l) => ToolTexts(title: l.toolFibonacciNumbersequenceNthTitle, description: l.toolFibonacciNumbersequenceNthDescription),
      aliases: const ['NumberSequenceFibonacciNthNumber_numbersequence_nth'],
    ),
    FamilyMember<SequenceParams>(
      id: 'lucas_numbersequence_nth',
      params: const SequenceParams(kind: SequenceKind.lucas, maxIndex: 10000),
      texts: (l) => ToolTexts(title: l.toolLucasNumbersequenceNthTitle, description: l.toolLucasNumbersequenceNthDescription),
      aliases: const ['NumberSequenceLucasNthNumber_numbersequence_nth'],
      isBeta: true,
    ),
  ],
  createModel: NthNumberModel.new,        // M Function(P params)
  // One body for all members; the params decide only what differs (limits, logic).
  body: (params) => FormBody<NthNumberModel>(
    input: (context, m) => GcwNumberInput(field: m.index, label: context.l10n.toolNumbersequenceNthIndex),
    output: (context, m) => GcwResultArea<BigInt>(
      result: m.result,
      builder: (n) => GcwResult(text: n.toString(), monospace: true),
    ),
  ),
);
```

Der Test gilt der ganzen Familie (eine Datei `test/tools/families/family_numbersequence_nth_gui_test.dart`). Er führt für den Stellvertreter die volle Suite aus und für jedes weitere Mitglied eine Kurzprüfung:

```dart
// test/tools/families/family_numbersequence_nth_gui_test.dart
@Tags(['gui'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/science_and_technology/numbersequence/family.dart';

import '../../harness/harness.dart';

void main() => familyGuiSuite(
      nthNumberFamily,
      // Called once per member: own input, own expected value from the number sequence reference.
      casesFor: (member) => switch (member.id) {
        'fibonacci_numbersequence_nth' => const [
            ToolTestCase('tenth Fibonacci number', inputs: {'index': 10}, expect: [ExpectResultText('55')]),
            ToolTestCase('first index is the smallest', inputs: {'index': 1}, expect: [ExpectResultText('1')]),
          ],
        'lucas_numbersequence_nth' => const [
            ToolTestCase('tenth Lucas number', inputs: {'index': 10}, expect: [ExpectResultText('123')]),
            ToolTestCase('first index is the smallest', inputs: {'index': 1}, expect: [ExpectResultText('1')]),
          ],
        _ => const [],
      },
    );
```

Zu beachten:

- Weicht ein Mitglied in der View ab (zum Beispiel ein Painter), bleibt es Mitglied und ist zugleich Ausnahme-Tool. Die Abweichung steht als `body`-Parameter.
- Die ID eines Mitglieds folgt dem Muster der Familie (`<präfix>_numbersequence_<art>`). Kollisionen alter IDs sind in `tools/id_collisions.csv` aufgelöst.
- Das HMAC-Schlüsselfeld der Familie `hashes` ist `sensitive: true`.
- Die Familie hat **eine** Testdatei `family_<familie>_gui_test.dart`. Mitglieder haben keine eigene Datei.
- Alle Mitglieder liegen in `families.g.dart` und werden nur verzögert über `tool_entries.g.dart` geladen. Mehrere Mitglieder teilen dieselbe verzögerte Bibliothek.

## 7. Symboltabellen

Alle Tabellen sind Daten und teilen eine View (`SymbolTableView`). Es gibt keine Definition je Tabelle von Hand. Der Vertrag zwischen Dateien, CSV, ARB und Generator ist der Kern dieses Abschnitts. Siehe [SymbolTableDefinition](12-tool-modell.md#symboltabledefinition).

| Schritt | Was |
|---|---|
| 1 | Ordner mit `<key>.zip` (Bilder), `logo.png`, optional `config.file` (Suchbegriffe, Zuordnungen, Sortierung) |
| 2 | Zeile in `tools/id_map.csv` mit `class = NEW`, ID `symboltables_<key>`, Gruppe `category_symbol_tables` |
| 3 | ARB-Schlüssel `symbolTable<Key>Title`, bei Bedarf `…Description` und `…Sym<Bild>` |
| 4 | `dart run tool/migrate_symbol_assets.dart`, dann `gen_symbol_tables`, dann `gen_tool_entries` |
| 5 | Suite `symbolTableSuite` deckt die Tabelle ab |

### 7.1 Datenvertrag einer neuen Tabelle

Am Beispiel einer neuen Tabelle mit dem Schlüssel `mytable` (Platzhalter) läuft die Datenkette so:

| Quelle | Inhalt | Wird zu |
|---|---|---|
| `assets/symbol_tables/mytable.zip` | ein Bild je Zeichen, Dateiname = Bildschlüssel | geladen mit `rootBundle.load('assets/symbol_tables/mytable.zip')` |
| `assets/symbol_tables/mytable.png` | Logo für Liste und Raster | `symbol_tables.csv`: Spalte `logo` |
| `config.file` (optional) | `case_sensitive`, `ignore`, `special_mappings`, `keep_case`, `translate`, Suchbegriffe | Felder von `SymbolTableDefinition` in `symbol_tables.g.dart` |
| Zeile in `tools/id_map.csv` | ID, Klasse `NEW`, Gruppe | `ToolEntry` in `tool_entries.g.dart` |
| ARB-Schlüssel in `app_en.arb` | Titel, Beschreibung, Texte der Symbole | `title`, `description`, `translate` der Definition |

Die Zeile in `tools/id_map.csv` (Kopfzeile: `old_long_id;old_id;class;widget_class;new_id;kind;family;body;category;parent_group;also_in_groups;placement;aliases;exception`) ist für eine neue Tabelle so gebaut. Das echte Beispiel ist `symboltables_birkenbihl`:

```
symboltables_birkenbihl;symboltables_birkenbihl;NEW;SymbolTable;symboltables_birkenbihl;symbolTable;;SymbolTableView;symbolTables;category_symbol_tables;;catalog;;
```

Die ARB-Schlüssel folgen der Regel `symbolTable<Key>…` (`Key` = `snake_case` in `UpperCamelCase`):

```json
// lib/core/l10n/arb/app_en.arb (excerpt) for the table 'mytable'
{
  "symbolTableMytableTitle": "My table",
  "symbolTableMytableDescription": "Only if there is a description text.",
  "symbolTableMytableSymRest": "Rest"
}
```

Der Generator `tool/gen_symbol_tables.dart` erzeugt daraus eine Definition in dieser Form (Entwurf, wird nie von Hand geschrieben):

```dart
// lib/tools/generated/symbol_tables.g.dart (generated, excerpt)
// Never edited by hand. The generator stops when an image of the translate list has no ARB key.
final mytableTable = SymbolTableDefinition(
  id: 'symboltables_mytable',             // from id_map.csv
  symbolKey: 'mytable',                   // file name of the assets
  title: (l) => l.symbolTableMytableTitle,
  description: (l) => l.symbolTableMytableDescription,   // null if the table has no description
  keywords: const ['symbol', 'mytable'],  // goes into the search texts, also in tool<Id>Keywords
  caseSensitive: false,
  // image key -> localized name of the symbol (only for images that have a text)
  translate: {'rest': (l) => l.symbolTableMytableSymRest},
);
```

Wichtig:

- Assets liegen flach in `assets/symbol_tables/`: `<key>.zip`, `<key>_encryption.zip`, `<key>.png`. Es gibt **einen** `pubspec`-Eintrag. Ein Manifest-Scan entfällt.
- Der Generator bricht ab, wenn ein Bild der `translate`-Liste keinen ARB-Schlüssel hat.
- `painter != standard` schaltet das Feld `special_encryption` ein. Es gibt fünf Sonder-Painter (`CustomPainter` in `tools/symbol_tables/painters/`).
- Sortierung: Zahlen zuerst, dann Text, übersetzte Schlüssel am Ende. Sonderfälle über `SymbolSort`.
- `zamoniannumbers` ist eine Symboltabelle mit Umrechnungs-Hooks (`afterDecode`, `beforeEncode`, `alwaysIgnoreUnknown`).
- Quellenangaben je Tabelle stehen in `SymbolTableDefinition.licenses` und erscheinen im Info-Blatt.

### 7.2 Die Tabelle mit Hooks

`zamoniannumbers` zeigt, wie die Hooks wirken. Die Funktionen `decodeZamonian` und `encodeZamonian` sind reines Dart in `logic/`:

```dart
// Definition of the one table with conversion hooks (from 09-tools.md, TL-54)
final zamonianNumbersTable = SymbolTableDefinition(
  id: 'zamoniannumbers',
  symbolKey: 'zamonian',                  // shares the images of symboltables_zamonian
  title: (l) => l.zamoniannumbersTitle,
  alwaysIgnoreUnknown: true,              // acts as ignore_unknown = true, the switch is hidden
  afterDecode: decodeZamonian,            // String Function(String): raw symbol text -> number text
  beforeEncode: encodeZamonian,           // String Function(String): number text -> symbol text
);
```

## 8. Ausnahme-Tools

Ein Ausnahme-Tool weicht vom Standardschema ab. Es gibt heute 94. Jedes steht einzeln in `09a-ausnahmen.md` mit Klasse, Grund, Lösung, Fähigkeiten, Webverhalten und Testrezept. Die [vollständige Liste](61-ausnahmen-liste.md) steht auf der folgenden Seite.

### 8.1 Gruppen und typische Lösung

| Gruppe | Anzahl | Typische Lösung | Rezept |
|---|---|---|---|
| Painter und Raster | 31 | `FormBody`; Zeichnung in `GcwPainterView` (Zoom `GcwZoomPanel`, PNG `GcwExportPanel`); Raster als `GcwPixelGrid`; Berührung über `GcwTouchCanvas`. Telegrafen und Segmentanzeigen teilen Familien. | `P1`, `P2` |
| Datei | 21 | `FormBody`; `GcwFileInput` im Eingabe-Slot, Ergebnis als Abschnitte in `GcwResult`, Export über `GcwExportPanel`, Bilder in `GcwImageView`, Ton in `GcwAudioPlayer`. `fileSystem` ist `requires`, wenn eine Datei geladen wird. Lange Läufe als `GcwTask`. | `F1`, `F2`, `A1`, `X9` bis `X11` |
| Karte | 1 | `CustomBody` mit `GcwMapView` im `Stack`, schwebende Knöpfe, Menü `GcwMenuButton`; Daten im Tool (`MapRequest`), Adapter zeichnet. | `M1` |
| Spiele-Solver | 5 | `FormBody`; `GcwBoardEditor` als Eingabe und Ausgabe; Lösen als `ToolJobController` mit Fortschritt und Abbruch. | `P2` |
| Jobs und Interpreter | 3 | Lösung als `ToolJobController`; Code-Editor `GcwCodeEditor`; Analyse als `GcwTask`. | `J1`, `X2`, `X3` |
| Unterseiten | 4 | `ToolSubRoute` für Detailseiten desselben Modells (`element/:key`); Kachelraster `GcwElementGrid`; Multi-Decoder mit 47 Adaptern aus einer Liste. | `R1`, `M2`, `X1` |
| App-Seiten | 9 | `CustomBody(reason: 'app page')`, `placement` `appMenu` oder `linkOnly`, `allowTabs: false`; Seitentest ohne `ToolHost`. | `X5` |
| Sonstige | 7 | Referenztabellen ohne Eingabe (`input == null`, `GcwTable`); Galerie mit Mehrfachauswahl; Symboltabelle mit Hooks; ein Familienmitglied (`autokey`). | `X4`, `X7`, `X8`, `S1` |
| Standard mit Unterseiten oder Übergabe | 13 | `FormBody` bleibt; `subRoutes` für Detailseiten; Übergabe an ein anderes Tool per `ToolLink` oder `ToolHost.extra`. | `R1` |

### 8.2 Vorgehen bei einem Ausnahme-Tool

1. Zeile des Tools in `09a-ausnahmen.md` lesen: Klasse, Grund, Lösung, Fähigkeiten, Web, Rezept.
2. Die **Altquelle** des Tools lesen und die Zeile prüfen. Bei Abweichung stoppen und nachfragen (ARBEITSREGELN §2).
3. Zuerst `ui_kit/`-Bausteine verwenden. Ein Fachwidget (`GcwBoardEditor`, `GcwPixelGrid`, `GcwElementGrid`, `GcwCoordinateInput` …) nur, wenn die Bausteine nicht reichen. **Kein Tool baut ein eigenes Zeichen-Raster.** Die Fachwidgets stehen auf der Seite [Fachwidgets](48-katalog-fachwidgets.md).
4. Fähigkeiten deklarieren: `requires` (Tool zeigt Hinweis statt Inhalt), `optional` (Aktion deaktiviert mit Erklärung). Kein Tool wird im Web ausgeblendet.
5. Lange Rechnung: `ToolJobController`, `checkpoint()` mindestens alle 1 024 Iterationen.
6. Standard-Suite plus Rezept der Zeile. Das Rezept ersetzt die Suite nie. Ausnahme: Seitentests (`X5`).

### 8.3 Unterseiten und Übergabe

| Fall | Mittel |
|---|---|
| Detailseite **desselben** Tools (anderes Layout, dasselbe Modell) | `ToolSubRoute(path: 'element/:key', builder: …)`, Pfad relativ zu `/tool/<id>/`; der Router kennt die Pfade aus `ToolEntry.subRoutePaths` |
| Werte an ein **anderes** Tool geben (Text, Farbe) | `ToolLink.encode(...)` → Feldwerte in der Adresse; das Zielfeld trägt den Wert |
| Objekte an ein anderes Tool geben (Kartenanfrage, Bild) | `ToolHost.extra` (nur im Speicher); das Zielmodell nimmt es in `applyExtra` an |
| Tool importiert ein anderes Tool | **verboten**; gemeinsamer Code in `_common/` |

```dart
// Hand a colour to the tool 'colors': values travel through the link, not through imports.
context.push(Routes.tool('colors', query: {'color': '#2F7F4F'}));
// handing over an object (memory only, gone after F5):
context.push(Routes.tool('coords_openmap'), extra: MapRequest(points: points));
```

Die Detailseite desselben Tools wird in der Definition deklariert. Ihr Builder bekommt das **gleiche** Modell, nur eine andere Ansicht:

```dart
// definition.dart of a tool with a detail page (signature: ToolSubRoute(path, builder))
subRoutes: [
  ToolSubRoute<ElementsModel>(
    path: 'element/:key',                    // relative to /tool/<id>/, opened as /tool/<id>/element/fe
    builder: (context, model, params) {
      // params['key'] is the path parameter; the model is the one of the calling page,
      // so the input of the main page is still there after "Back".
      return ElementDetailView(model: model, symbol: params['key']!);
    },
  ),
],
```

Und die Übernahme eines Objekts im Zielmodell:

```dart
// model.dart of the target tool: accepts the handover of another tool (memory only)
@override
void applyExtra(Object extra) {
  // Called once at start, after restore(). It does not mark the host as changed (FW-128).
  if (extra is MapRequest) {
    points.value = extra.points.map((p) => p.toString()).toList();
  }
}
```

> **Achtung:** Aus einer Tool-View ruft man `context.push` nicht selbst auf (ARC-62). Der Baustein (`GcwButton`, `GcwListItem` mit Übergabe, `GcwOpenInTarget`) löst die Navigation aus. Das Beispiel zeigt nur, was dahinter passiert.

## 9. Migration eines Alt-Tools: vorher und nachher

Ein Alt-Tool der Altapp ist ein `StatefulWidget`, das Zustand, Controller und Rechnung mischt. Bei der Migration wird daraus Logik, Modell, Definition und Test. Die Schritte stehen in `09-tools.md` §14, die Zuordnung jeder Altklasse in [Ablöse der Altklassen](49-katalog-abloese.md).

**Vorher** (Altapp, gekürzt; Namen und Parameter der Alt-Widgets sinngemäß):

```dart
// OLD: lib/tools/crypto_and_encodings/caesar/widget.dart (shortened, for illustration)
class _CaesarState extends State<Caesar> {
  late TextEditingController _inputController;          // 1) controller owned by the widget
  var _currentInput = '';                                // 2) every input is a state variable
  var _currentMode = GCWSwitchPosition.right;
  var _currentShift = 3;

  @override
  void initState() {
    super.initState();
    _inputController = TextEditingController(text: _currentInput);
  }

  @override
  void dispose() {
    _inputController.dispose();                          // 3) manual cleanup
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      GCWTextField(                                      // old building block
        controller: _inputController,
        onChanged: (text) => setState(() => _currentInput = text),
      ),
      GCWTwoOptionsSwitch(                               // two modes as a switch
        value: _currentMode,
        onChanged: (value) => setState(() => _currentMode = value),
      ),
      GCWIntegerSpinner(
        value: _currentShift, min: 0, max: 25,
        onChanged: (value) => setState(() => _currentShift = value),
      ),
      GCWDefaultOutput(child: _calculateOutput()),       // calculation inside the build
    ]);
  }

  String _calculateOutput() {
    if (_currentInput.isEmpty) return '';
    return rotate(_currentInput, _currentShift, decrypt: _currentMode == GCWSwitchPosition.left);
  }
}
```

**Nachher** (neue App): Die Rechnung steht in `logic/caesar.dart`, die Zustandsvariablen sind Felder in `model.dart`, die View besteht nur noch aus Bindungen. Der vollständige Code steht in Abschnitt 2.1, hier die Gegenüberstellung der View:

```dart
// NEW: definition.dart (excerpt) – same behaviour, no state class
body: FormBody<CaesarModel>(
  input: (context, m) => GcwStack(children: [
    // GCWTwoOptionsSwitch -> GcwChoice: two equal modes are a choice with an enum
    GcwChoice.enumField<CaesarMode>(
      field: m.mode, label: context.l10n.toolCaesarMode, labelOf: (v) => _modeLabel(context.l10n, v)),
    // GCWTextField -> GcwTextInput: bound with field:, no controller, no onChanged, no setState
    GcwTextInput(field: m.input, label: context.l10n.toolCaesarInput),
  ]),
  // GCWIntegerSpinner -> GcwNumberInput: min/max live in the field, not in the widget
  options: (context, m) => GcwSettings(
    summary: context.l10n.toolCaesarSummary(m.shift.value),
    children: [GcwNumberInput(field: m.shift, label: context.l10n.toolCaesarShift)],
  ),
  // GCWDefaultOutput -> GcwResult: the result is a getter of the model, errors come as Result
  output: (context, m) => GcwResultArea<String>(
    result: m.result,
    builder: (text) => GcwResult(text: text, monospace: true),
  ),
),
```

Zuordnung der Teile:

| Alt | Neu | Warum |
|---|---|---|
| `TextEditingController _inputController`, `initState`, `dispose` | entfällt | `GcwTextInput` verwaltet Controller und Fokus selbst |
| `var _currentInput`, `_currentMode`, `_currentShift` | `ToolField` in `CaesarModel` (`text`, `choice`, `integer`) | Felder werden gespeichert, geteilt (Link) und getestet |
| `setState(() => …)` in jedem `onChanged` | entfällt | das Feld benachrichtigt das Modell, die View baut neu |
| `GCWTextField` | [GcwTextInput](41-katalog-eingabe.md#gcwtextinput) | zusammengeführt |
| `GCWTwoOptionsSwitch` | [GcwChoice](41-katalog-eingabe.md#gcwchoice) (zwei gleichrangige Modi) | ersetzt |
| `GCWIntegerSpinner` | [GcwNumberInput](41-katalog-eingabe.md#gcwnumberinput) | zusammengeführt |
| `GCWDefaultOutput` | [GcwResult](42-katalog-ausgabe.md#gcwresult) | zusammengeführt |
| `_calculateOutput()` in der View | `logic/caesar.dart` + Getter `result` | Logik ohne Flutter, einzeln testbar |
| Leere Ausgabe `''` | `Err(InvalidInputException(… empty))` | leer ist "kein Ergebnis", kein leerer Text |

Reihenfolge einer Migration:

1. Zustandsvariablen auflisten und je ein Feld mit **stabiler ID** wählen. Bei Tools mit Web-API (`input`, `key`, `mode`) bleiben die alten Parameternamen.
2. Die Rechnung nach `logic/` verschieben, alle Flutter-Importe und UI-Texte entfernen, Fehler als `Result`/`AppException` zurückgeben. Den Logiktest zuerst schreiben, bevor die Ansicht entsteht.
3. Das Modell bauen. Der Getter `result` ruft die Logik auf.
4. Die View aus den Katalog-Bausteinen bauen. Kein Alt-Widget mit Präfix `GCW` darf bleiben, ein Architekturtest prüft das.
5. Texte nach `app_en.arb`, `aliases` aus `tools/id_map.csv` übernehmen, Quellenangaben als `licenses`.
6. GUI-Test, Generator, `flutter analyze`, `flutter test`.

> **Tipp:** Bei Unsicherheit über ein Alt-Widget die Zeile in [Ablöse der Altklassen](49-katalog-abloese.md) suchen. Dort steht Altname, Neuname und ob der Baustein zusammengeführt, ersetzt, aufgeteilt oder gestrichen wurde.

## 10. Checkliste für ein fertiges Tool

| # | Prüfung | Nachlesen |
|---|---|---|
| 1 | ID `snake_case`, eindeutig, nicht reserviert; alte IDs und `longId` als `aliases` | [ToolRegistry](12-tool-modell.md#toolregistry), [ToolDefinition](12-tool-modell.md#tooldefinition) |
| 2 | Jede Eingabe, die das Ergebnis ändert, ist genau ein `ToolField`; Feld-IDs stabil; bei Web-API-Tools die alten Parameternamen | [ToolField](12-tool-modell.md#toolfield), [ToolModel](12-tool-modell.md#toolmodel) |
| 3 | Alle Felder existieren in jedem Modus; bedingte Felder blendet die View aus | [Abschnitt 2.1](#21-durchgehendes-beispiel-caesar-chiffre) |
| 4 | Ergebnis ist ein Getter, kein Feld; `notifyListeners` nur bei Nutzeränderung | [Lebenszyklus](10-konzepte.md#3-lebenszyklus-und-speichern) |
| 5 | `logic/` ohne Flutter; Fehler als `Result`/`AppException`; keine UI-Texte; Unit-Test mit Testvektoren aus einer Referenz | [Fehlerbehandlung](11-konzepte-rahmen.md#8-fehlerbehandlung) |
| 6 | View nur mit `ui_kit/` und `core/`; keine festen Maße; kein `style:` ohne `// GCW-STYLE:` | [Design](20-design.md#4-regel-style-auto) |
| 7 | Keine festen Farben (Datenfarben mit `// GCW-DATA-COLOR`) | [Datenfarben](20-design.md#13-datenfarben) |
| 8 | Texte als `tool<Id>…` in `app_en.arb`; `Keywords` gefüllt | [Sprachen und Texte](11-konzepte-rahmen.md#11-sprachen-und-texte) |
| 9 | `sensitive` bei Schlüsselfeldern; `allowTabs`, `showHelp`, `isBeta` wie in der Altquelle | [Tabs nur auf Wunsch](10-konzepte.md#4-tabs-nur-auf-wunsch) |
| 10 | `requires`/`optional` für Fähigkeiten; keine Plattformprüfung im Tool | [Capability](12-tool-modell.md#capability) |
| 11 | Quellenangaben als `licenses` übernommen | `09-tools.md` §9 |
| 12 | `<id>_gui_test.dart` mit allen Mindestfällen (Änderung, Fehlerpfad, neutral, je Wert eines `choice`) | [Testen](70-testen.md#4-testfalle-deklarieren) |
| 13 | Überlauftest 360 dp × Schrift 1.25 × Faktor 3.0 grün | [Darstellungsmatrix](70-testen.md#6-die-darstellungsmatrix) |
| 14 | Generator gelaufen; `flutter analyze` ohne Meldung; `flutter test` grün | [Befehle](70-testen.md#2-befehle) |
| 15 | `/tool/<id>?<feld>=<wert>` öffnet das Tool im Browser mit gefülltem Feld | [Teilen-Link](10-konzepte.md#6-teilen-link-und-deeplinks), [ToolLink](12-tool-modell.md#toollink) |
