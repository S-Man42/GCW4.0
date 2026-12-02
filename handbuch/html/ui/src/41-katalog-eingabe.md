# 41 · Katalog: Eingabe

Die Eingabe-Bausteine liegen in `lib/ui_kit/input/`. Jeder bindet genau ein `ToolField` (oder einen `ToolAssetSlot`), zeigt sein Label oben und erfüllt die gemeinsamen Regeln von Seite 40: 48 dp Tippziel, Fehlertext mit Symbol, Zwischenablage-Menü bei Textfeldern, `style: auto`.

## GcwTextInput

![GcwTextInput mehrzeilig](img/widgets/gcwtextinput-1.png "Mehrzeiliges Feld mit Fokus (Einfügen und Löschen im Feld) und leeres Feld mit Platzhalter.")
![GcwTextInput Fehler](img/widgets/gcwtextinput-2.png "Fehlerzustand mit Symbol und Text unter dem Feld sowie ein schreibgeschütztes Feld.")
![GcwTextInput Kontextmenü](img/widgets/gcwtextinput-3.png "Kontextmenü mit dem Eintrag „Zwischenablage…“ hinter „Einfügen“.")

**Zweck:** Ein- oder mehrzeiliges Textfeld mit Einfügen, Löschen und Tastaturvorgabe je Eingabeart.

**Flutter-Basis:** `TextField` mit `InputDecoration`. Der Baustein hält einen eigenen `TextEditingController` und gleicht ihn über `FieldTextSync` mit dem `ToolField<String>` ab. Der Controller wird nur gesetzt, wenn der Text abweicht, damit der Cursor nicht springt.

**Das Flutter-Widget und die Grenzen des Bausteins:** Das Flutter-[`TextField`](https://api.flutter.dev/flutter/material/TextField-class.html) kennt viele Parameter: einen eigenen [`TextEditingController`](https://api.flutter.dev/flutter/widgets/TextEditingController-class.html), `onChanged`, `style`, eine `InputDecoration` mit Farben und Rahmen, `inputFormatters`, `obscureText` und mehr. `GcwTextInput` ist an ein [`ToolField`](12-tool-modell.md#toolfield) gebunden und reicht nur durch, was in der Tabelle steht. Es gibt kein `controller`, kein `value` und kein `onChanged` (der Wert lebt im Feld), keine `decoration` und keine Farben oder Schriftgrößen (alles kommt aus dem Theme). Autokorrektur und Wortvorschläge sind fest ausgeschaltet, weil Rätseltexte keine Wörter sind.

**Funktionsweise und Konfiguration:**

| Parameter | Wirkung |
|---|---|
| `inputType` | Zehn Werte (`text`, `integerList`, `digits`, `digitsAndSpace`, `digitsAndComma`, `binarySpace`, `binaryDot`, `hexSpace`, `bearing`, `minutesSeconds`). Setzt `TextInputFormatter` und `keyboardType` gemeinsam und entfernt verbotene Zeichen. |
| `mask` | `#` Ziffer, `A` Buchstabe, `*` beliebiges Zeichen, alles andere ist Literal. |
| `singleLine` | `true`: einzeilig, Enter löst `onSubmitted` aus. Standard: mehrzeilig, wächst von `minLines` (3) bis `maxLines` (10), danach scrollt das Feld. |
| `monospace` | Festbreitenschrift der Ergebnisse. |
| `validator` / `errorText` | `validator` liefert Fehlertext oder `null`; ein von außen gesetzter `errorText` hat Vorrang. |
| `showPaste`, `showClear`, `readOnly`, `required`, `maxLength` | Suffix-Aktionen, Schreibschutz (kopierbar ohne Cursor), Pflichtfeld, Längenlimit. |

Das Feld setzt immer `autocorrect: false` und `enableSuggestions: false`. Der Einfügen-Knopf steht auf allen Fensterklassen im Feld, auch ohne Fokus; der Löschen-Knopf nur, solange Text vorhanden ist. Langdruck und Rechtsklick öffnen das Kontextmenü mit Ausschneiden, Kopieren, Einfügen, „Zwischenablage…“ und Alles auswählen.

**Farben und Formen:** Füllung `field`, Rahmen `border-strong` 1 dp, fokussiert 2 dp `accent-text`, Fehler 2 dp `error`. Radius 12 dp, Mindesthöhe 56 dp, Suffix-Knöpfe 48 × 48 dp. [[swatch #26282F]] `field` dunkel, [[swatch #FFFFFF]] `field` hell.

**Worauf achten:**

- Leer ist kein Fehler: der Hilfetext bleibt. Fehler erscheinen erst, wenn das Feld nicht leer ist (oder bei `required` nach dem Verlassen).
- Mit `mask` oder `inputType` entfernte Zeichen beim Einfügen aus der App-Zwischenablage: Der Filter läuft, danach zeigt `showGcwSnack` einmal einen Hinweis.
- Nur `contextMenuBuilder: gcwTextContextMenuBuilder` setzen, keine eigenen `selectionControls`, sonst wirkt das Menü nicht.
- Felder mit `sensitive` schreiben nie in die App-Zwischenablage.
- Web: Enter sendet nur bei `singleLine`. Schrift groß: Label bricht um, die Knöpfe bleiben 48 dp.

**Falsch und richtig:** Ein eigener Controller mit `onChanged` erzeugt eine zweite Wahrheit neben dem Feld; der Text fehlt dann in Verlauf, Tab und Link.

```dart
// WRONG: own controller and callback, the model never sees the text
final controller = TextEditingController();
TextField(controller: controller, onChanged: (v) => setState(() => text = v));

// RIGHT: bind the field; the widget keeps controller and field in sync itself
GcwTextInput(field: m.cipherText, label: l10n.caesarCipherText);
```

**Standardfall: Eingabefeld mit Fehlertext vom Ergebnis**

```dart
// Model: declare the field once (id, default). It becomes part of history, tabs and links.
class CaesarModel extends ToolModel {
  CaesarModel() {
    cipherText = text('cipher_text');
  }
  late final ToolField<String> cipherText;

  // The result carries field errors: Err(InvalidInputException(fieldId: 'cipher_text', ...))
  Result<String> get result => runCatching(() => caesarShift(cipherText.value, 3));
}

// View: bind the field object. label is required and stays above the field.
GcwTextInput(
  field: m.cipherText,
  label: l10n.caesarCipherText,
  helper: l10n.caesarCipherTextHint,      // replaced by the error text while there is an error
  inputType: GcwTextInputType.text,       // keyboard and character filter in one setting
  // Shows the message only when the error names this field and the field is not empty.
  errorText: m.result.fieldError(context, m.cipherText.id),
)
```

**Sonderfall: Maske, Einzeile, sensibles Feld und eigener Validator**

```dart
// Model: a key that must never reach links, history or storage -> sensitive: true
late final ToolField<String> code = text('code');
late final ToolField<String> key = text('key', sensitive: true);

// View: single-line field with a mask. '#' digit, 'A' letter, '*' any character,
// everything else is a literal that the user does not type.
GcwTextInput(
  field: m.code,
  label: l10n.cacheCode,
  mask: 'AA-####',             // e.g. "GC-1234"
  singleLine: true,            // Enter triggers onSubmitted instead of a line break
  monospace: true,
  required: true,              // empty is an error only after the field was left
  maxLength: 7,
  onSubmitted: (_) => m.run(),
)

// A validator returns the error text or null. An errorText from outside wins.
GcwTextInput(
  field: m.key,
  label: l10n.commonKey,
  showPaste: false,            // sensitive fields never write to the app clipboard
  validator: (v) => v.length >= 8 ? null : l10n.keyTooShort,
)
```

Siehe auch: [`GcwCodeEditor`](41-katalog-eingabe.md#gcwcodeeditor) · [`GcwNumberInput`](41-katalog-eingabe.md#gcwnumberinput) · [`GcwPasteButton`](45-katalog-aktionen.md#gcwpastebutton) · [`GcwSearchField`](46-katalog-listen.md#gcwsearchfield) · [`ToolField`](12-tool-modell.md#toolfield) · [`FieldMeta`](12-tool-modell.md#fieldmeta) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools), [5. App-Zwischenablage](10-konzepte.md#5-app-zwischenablage), [8. Fehlerbehandlung](11-konzepte-rahmen.md#8-fehlerbehandlung) · Bildschirm: [6.1 Tool-Seite auf dem Handy](50-bildschirme.md#61-handy), [10.1 Zwischenablage-Sheet](50-bildschirme.md#101-sheet)

Spezifikation: 04-ui-kit.md §3.1

## GcwCodeEditor

![GcwCodeEditor LUA](img/widgets/gcwcodeeditor-1.png "Handy: LUA mit Zeilennummern und Umbruch.")
![GcwCodeEditor BASIC](img/widgets/gcwcodeeditor-2.png "Web: BASIC, schreibgeschützt, ohne Umbruch.")

**Zweck:** Code-Eingabe mit Zeilennummern und Farbhervorhebung für LUA und BASIC.

**Flutter-Basis:** `TextField` mit einem `TextEditingController`, der `buildTextSpan` überschreibt und einen kleinen eigenen Tokenizer verwendet. Fremdpakete für Hervorhebung entfallen.

**Das Flutter-Widget und die Grenzen des Bausteins:** Ein Flutter-[`TextField`](https://api.flutter.dev/flutter/material/TextField-class.html) hat keine Zeilennummern und keine Farbhervorhebung. Der Baustein ergänzt beides, indem sein `TextEditingController` die Methode [`buildTextSpan`](https://api.flutter.dev/flutter/widgets/TextEditingController/buildTextSpan.html) überschreibt. Er reicht keinen Controller, keine Farben und keine Schriftart durch; die Sprache wählst du über `language`, die Farben kommen aus `ColorScheme`-Rollen.

**Funktionsweise und Konfiguration:** `language` (`plain`, `lua`, `basic`), `lineNumbers` (Standard `true`), `wrap`, `readOnly`. Bei `wrap: false` scrollt der Editor waagerecht, bei `wrap: true` bricht er um; auf kompakt gilt `wrap: true`. Die Zeilennummern wachsen mit der Zeilenzahl.

**Farben und Formen:** Festbreitenschrift (Courier Prime). Schlüsselwörter, Zahlen, Text und Kommentare färbt der Editor nur über `ColorScheme`-Rollen (hier: Schlüsselwort `accent-text` fett, Kommentar `text3` kursiv). Nummernspalte durch Haarlinie abgetrennt.

**Worauf achten:**

- Leer: eine Zeile mit Nummer 1. Lang: vertikales Scrollen im Feld.
- Zeilennummern sind `ExcludeSemantics`.
- Einrücken per Tab ist nicht Teil des Bausteins.
- Zwischenablage-Regeln wie bei `GcwTextInput`.

**Falsch und richtig:** Für Code gehört die Zwischenablage-Logik und der Tokenizer zum Baustein. Ein eigenes `TextField` mit Festbreitenschrift hat weder Nummern noch Hervorhebung.

```dart
// WRONG: plain TextField with a hand-picked font and colours
TextField(style: TextStyle(fontFamily: 'monospace', color: Colors.green), maxLines: null);

// RIGHT: the editor brings numbers, tokenizer and theme colours
GcwCodeEditor(field: m.script, label: l10n.scriptLabel, language: GcwCodeLanguage.lua);
```

**Standardfall: LUA-Skript bearbeiten**

```dart
// Model: the script is a plain text field
late final ToolField<String> script = text('script', initial: 'print("hello")');

// View: line numbers on (default), horizontal scrolling instead of wrapping
GcwCodeEditor(
  field: m.script,
  label: l10n.scriptLabel,
  language: GcwCodeLanguage.lua,   // lua | basic | plain
  wrap: false,                     // false: scroll sideways, true: wrap long lines
)
```

**Sonderfall: schreibgeschützte Anzeige eines Programms**

```dart
// Show generated BASIC code read-only: same widget, no cursor, no editing.
// The field is bound as usual; readOnly only blocks input.
GcwCodeEditor(
  field: m.generatedProgram,
  label: l10n.generatedProgram,
  language: GcwCodeLanguage.basic,
  lineNumbers: false,              // numbers off, e.g. for a short snippet
  readOnly: true,
  wrap: true,                      // phones use wrap: true anyway
)
```

Siehe auch: [`GcwTextInput`](41-katalog-eingabe.md#gcwtextinput) · [`GcwResult`](42-katalog-ausgabe.md#gcwresult) · [`ToolField`](12-tool-modell.md#toolfield) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §3.2

## GcwListEditor

![GcwListEditor strings](img/widgets/gcwlisteditor-1.png "strings: Zeile „Hinzufügen“ oben, je Eintrag Bearbeiten und Löschen.")
![GcwListEditor keyValue kompakt](img/widgets/gcwlisteditor-2.png "keyValue auf kompakt: Schlüssel und Wert untereinander.")
![GcwListEditor keyValue breit](img/widgets/gcwlisteditor-3.png "keyValue ab mittel: Schlüssel und Wert nebeneinander.")

**Zweck:** Bearbeitbare Liste mit Zeile „Hinzufügen“ für Texte oder Schlüssel/Wert-Paare.

**Flutter-Basis:** `ListView` (`shrinkWrap` im Tool), `GcwTextInput` und `GcwIconButton`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter bietet für Listen den [`ListView`](https://api.flutter.dev/flutter/widgets/ListView-class.html) und für Bearbeitung nur einzelne Felder; eine Liste mit „Hinzufügen“, Bearbeiten und Löschen baust du dort selbst. `GcwListEditor` ist an ein Listenfeld ([`stringList` oder `keyValues`](12-tool-modell.md#fieldkind)) gebunden und fasst Zeile, Eingabe und Knöpfe zusammen. Nicht durchgereicht werden Scroll-Verhalten (die Liste wächst in der Seite), Wischen zum Löschen als einziger Weg und eigene Zeilenfarben.

**Funktionsweise und Konfiguration:** Eine Hülle `GcwListEditor<T>` und zwei Fabriken: `GcwListEditor.strings` (Feldart `stringList`) und `GcwListEditor.keyValue` (Feldart `keyValues`, Paare als Record `(String, String)`). Die Zeile zum Hinzufügen steht über der Liste. Jede Zeile hat Bearbeiten und Löschen als `GcwIconButton`; Wischen ist nie der einzige Weg. `validateKey` und `validateValue` gelten beim Hinzufügen und Bearbeiten gleich. `editable: false` zeigt nur an. Sonderfälle bilden `editorBuilder` und `rowBuilder`.

**Farben und Formen:** Liste als Karte (`surface`, Radius 16 dp, `hairline`), Zeilen mind. 48 dp, Hinzufügen-Knopf `accent` gefüllt.

**Worauf achten:**

- Leere Liste: `GcwNotice` mit Hinweis.
- Doppelte Schlüssel entscheidet `validateKey`.
- Die Liste wächst in der Seite, es gibt keinen inneren Scroll.
- Kompakt stehen Schlüssel und Wert untereinander, ab mittel nebeneinander (`GcwFieldRow`).
- Löschen und Bearbeiten brauchen Tooltip und Zeilenbezug im Label.

**Falsch und richtig:** Schlüssel/Wert-Paare gehören in `keyValues`, nicht in einen Text mit Trennzeichen, den du selbst zerlegst.

```dart
// WRONG: one text field "a=1, b=2" parsed by hand in the view
GcwTextInput(field: m.pairsText, label: 'Pairs');

// RIGHT: a keyValues field and the matching factory
late final ToolField<List<(String, String)>> pairs = keyValues('pairs');
GcwListEditor.keyValue(items: m.pairs, label: l10n.letterValues);
```

**Standardfall: Liste von Texten**

```dart
// Model: a list of strings. Stored as JSON, shared via link, compared by content.
late final ToolField<List<String>> words = stringList('words');

// View: factory for plain strings. The "add" row sits above the list,
// every row has edit and delete buttons (swiping is never the only way).
GcwListEditor.strings(
  items: m.words,
  label: l10n.wordList,
  hint: l10n.wordHint,
  errorText: m.result.fieldError(context, m.words.id),
)
```

**Sonderfall: Schlüssel/Wert mit Prüfung**

```dart
// Model: key/value pairs are a Dart record (String, String)
late final ToolField<List<(String, String)>> letterValues = keyValues('letter_values');

// View: validateKey/validateValue apply when adding AND when editing.
GcwListEditor.keyValue(
  items: m.letterValues,
  label: l10n.letterValues,
  keyHint: l10n.letter,
  valueHint: l10n.value,
  // Duplicates are decided here, not by the widget.
  validateKey: (k) => k.runes.length == 1 && !m.letterValues.value.any((p) => p.$1 == k),
  validateValue: (v) => int.tryParse(v) != null,
)
```

Siehe auch: [`GcwTextInput`](41-katalog-eingabe.md#gcwtextinput) · [`GcwReorderableList`](46-katalog-listen.md#gcwreorderablelist) · [`GcwNotice`](42-katalog-ausgabe.md#gcwnotice) · [`ToolField`](12-tool-modell.md#toolfield) · [`FieldKind`](12-tool-modell.md#fieldkind) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools), [3. Lebenszyklus und Speichern](10-konzepte.md#3-lebenszyklus-und-speichern) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §3.3

## GcwNumberInput

![GcwNumberInput Stepper](img/widgets/gcwnumberinput-1.png "Stepper: normal, am Grenzwert und mit padZeros.")
![GcwNumberInput Feld](img/widgets/gcwnumberinput-2.png "Zahlenfeld mit Bereichsfehler, Einheit im Feld und Formatfehler.")
![GcwNumberInput Schieber](img/widgets/gcwnumberinput-3.png "Schieber mit Wertanzeige und Zurücksetzen-Knopf.")

**Zweck:** Eine Zahl, ganz oder dezimal, als Stepper, Zahlenfeld oder Schieber.

**Flutter-Basis:** `TextField`, `IconButton` und `Slider`. Der Stepper ist ein eigenes Gebilde „− Wert +“, dessen Mitte ein tippbares Zahlenfeld ist.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter hat kein fertiges Zahlenfeld: Du kombinierst [`TextField`](https://api.flutter.dev/flutter/material/TextField-class.html) mit `keyboardType` und Formatierern, [`Slider`](https://api.flutter.dev/flutter/material/Slider-class.html) für Schieber und eigene Knöpfe für „+“ und „−“. `GcwNumberInput` ist ein `ToolField<int>` oder `ToolField<double>` und baut daraus Stepper, Zahlenfeld oder Schieber. Es gibt keine Parameter `min`, `max`, `value` und `onChanged`; die Grenzen kommen aus [`FieldMeta`](12-tool-modell.md#fieldmeta) des Feldes.

**Funktionsweise und Konfiguration:**

| Parameter | Wirkung |
|---|---|
| `style` | `auto` (Standard), `stepper`, `field`, `slider`. |
| `auto`-Regel | Ganzzahlig, `min` und `max` gesetzt und `max − min ≤ 100`: Stepper. Alles andere (offen, groß, dezimal): Zahlenfeld mit numerischer Tastatur. Schieber nur explizit. |
| `overflow` | `clamp` (Standard, Knöpfe sperren an der Grenze) oder `wrap` (springt von `max` auf `min`). |
| `padZeros` | Füllt links mit Nullen, nur Anzeige. |
| `fractionDigits`, `suffix` | Nur `.decimal`: Nachkommastellen; Einheit im Feld (z. B. `°`). |

`min` und `max` stammen ausschließlich aus `field.meta`. Ein Wert außerhalb zeigt `commonErrorOutOfRange`; das Feld bleibt beim Tippen unverändert und wird beim Verlassen geklemmt. Halten von − oder + wiederholt nach 400 ms im Takt von 80 ms. Das Dezimaltrennzeichen folgt der Sprache, das Feld speichert immer Punkt-Notation.

**Farben und Formen:** Stepper-Knöpfe 52 × 48 dp, volle Breite, Radius 12 dp, Symbole `accent-text`; gesperrter Knopf gedimmt. Schieber: Spur `hairline`, gefüllter Teil und Daumen `accent`.

**Worauf achten:**

- `GcwFieldRow`: zwei Zahlenfelder nebeneinander ab 2 × 160 dp.
- Leer: Feld bleibt leer, der Wert ist der letzte gültige.
- Schrift groß: Knöpfe nie schmaler als 48 dp.
- Web: Pfeil ↑/↓ ändert den Wert im Zahlenfeld.
- Semantik: `increasedValue`, `decreasedValue`, `onIncrease`, `onDecrease`.

**Falsch und richtig:** Grenzen im Widget doppelt zu setzen ist nicht möglich; sie gehören in das Modell, damit auch der Link sie prüft.

```dart
// WRONG: limits in the view (not accepted: there is no min/max parameter)
GcwNumberInput(field: m.shift, label: l10n.shift, min: 1, max: 25);

// RIGHT: limits in the model; widgets, links and storage all use them
late final ToolField<int> shift = integer('shift', 3, min: 1, max: 25);
GcwNumberInput(field: m.shift, label: l10n.shift);
```

**Standardfall: ganze Zahl mit kleiner Spanne (Stepper)**

```dart
// Model: min/max live in shift.meta (FieldMeta)
late final ToolField<int> shift = integer('shift', 3, min: 1, max: 25);

// View: span 24 <= 100 and an integer -> auto shows the stepper "- 3 +".
// The centre is a tappable number field; holding - or + repeats after 400 ms.
GcwNumberInput(
  field: m.shift,
  label: l10n.shift,
  helper: l10n.shiftHint,
  overflow: GcwNumberOverflow.wrap,   // 25 -> 1 instead of stopping at the limit
)
```

**Sonderfall: Dezimalzahl mit Einheit im Feld**

```dart
// Model: a decimal field, limits again in the model
late final ToolField<double> angle = decimal('angle', 0, min: -180, max: 180);

// View: the .decimal constructor. Decimals always use the number field
// (numeric keyboard); the separator follows the app language, the field stores a dot.
GcwNumberInput.decimal(
  field: m.angle,
  label: l10n.angle,
  fractionDigits: 4,       // decimal places shown
  suffix: '°',             // unit inside the field
)

// A slider only on request, always with a reason in the line above.
// GCW-STYLE: continuous gauge, exact digits do not matter
GcwNumberInput(field: m.opacity, label: l10n.opacity, style: GcwNumberStyle.slider)
```

Siehe auch: [`GcwFieldRow`](43-katalog-struktur.md#gcwfieldrow) · [`GcwUnitInput`](41-katalog-eingabe.md#gcwunitinput) · [`GcwSettings`](43-katalog-struktur.md#gcwsettings) · [`GcwDateTimeInput`](41-katalog-eingabe.md#gcwdatetimeinput) · [`ToolField`](12-tool-modell.md#toolfield) · [`FieldMeta`](12-tool-modell.md#fieldmeta) · [`FieldKind`](12-tool-modell.md#fieldkind) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §3.4

## GcwPager

![GcwPager Pille](img/widgets/gcwpager-1.png "Pille ‹ 3 / 12 › und gesperrter Pfeil auf der ersten Seite.")
![GcwPager Sprung](img/widgets/gcwpager-2.png "Tippen auf die Mitte öffnet ein Sheet mit Zahleneingabe.")

**Zweck:** Blättern in Seiten 1 bis n (Spiele, Bildfolgen).

**Flutter-Basis:** `IconButton` und `Text`; die Zahleneingabe öffnet `showGcwSheet`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter kennt [`PageView`](https://api.flutter.dev/flutter/widgets/PageView-class.html) für wischbare Seiten, aber keine Pille mit Seitenzahl. `GcwPager` zeigt nur die Bedienung („‹ 3 / 12 ›“) und kein Seiteninhalt-Widget; den Inhalt zeigt die View selbst anhand von `page.value`. Der Seitenzähler ist ein `ValueNotifier<int>` und kein [`ToolField`](12-tool-modell.md#toolfield), weil er reiner Ansichtszustand ist und nie gespeichert wird.

**Funktionsweise und Konfiguration:** `page` ist ein `ValueNotifier<int>` (1-basiert, reiner Ansichtszustand), dazu `pageCount`, `step` (Sprungweite der Pfeile), `wrap` (am Ende zur ersten Seite), `label`. `page` wird in 1 bis `pageCount` geklemmt; bei `pageCount == 1` sind beide Pfeile deaktiviert.

**Farben und Formen:** Pille 48 dp hoch (Optik der Segmente: `field`, `border-strong`, Radius voll), Pfeile je 48 × 48 dp.

**Worauf achten:**

- `pageCount == 0`: nichts anzeigen.
- Schrift groß: Pille wächst, Pfeile behalten 48 dp.
- Web: Pfeiltasten links/rechts blättern bei Fokus.
- Semantik der Mitte: `value: '3 von 12'`.

**Falsch und richtig:** Die Seite in ein `ToolField` zu legen speichert und teilt sie ungewollt mit; sie ist Ansichtszustand.

```dart
// WRONG: a model field for the visible page ends up in history and links
late final ToolField<int> page = integer('page', 1);

// RIGHT: view state in a ValueNotifier, created once (not in build!)
late final page = ValueNotifier<int>(1);   // in a State, disposed in dispose()
```

```dart
// View state: 1-based page, owned by the State object and disposed with it
class _BoardViewState extends State<BoardView> {
  final page = ValueNotifier<int>(1);

  @override
  void dispose() {
    page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.model;
    return GcwStack(children: [
      GcwPager(
        page: page,
        pageCount: m.boards.length,   // 0 builds nothing, 1 disables both arrows
        step: 1,                      // jump width of the arrows
        wrap: false,                  // true: after the last page comes the first
        label: l10n.board,
      ),
      // Rebuild only the part that depends on the page.
      ValueListenableBuilder<int>(
        valueListenable: page,
        builder: (context, p, _) => BoardCard(board: m.boards[p - 1]),
      ),
    ]);
  }
}
```

Siehe auch: [`GcwNumberInput`](41-katalog-eingabe.md#gcwnumberinput) · [`GcwChipBar`](46-katalog-listen.md#gcwchipbar) · [`GcwTask`](42-katalog-ausgabe.md#gcwtask) · [`ToolField`](12-tool-modell.md#toolfield) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §3.5

## GcwChoice

![GcwChoice Segmente](img/widgets/gcwchoice-1.png "Segmente für 2 bis 4 kurze Optionen und die Variante toggle.")
![GcwChoice Auswahlfeld](img/widgets/gcwchoice-2.png "Auswahlfeld mit Sheet-Liste (kompakt).")
![GcwChoice Suche](img/widgets/gcwchoice-3.png "Ab 13 Optionen: Suchfeld oben im Sheet.")

**Zweck:** Auswahl aus 2 bis n Optionen; die Konfiguration bestimmt die Darstellung.

**Flutter-Basis:** `SegmentedButton<T>` (bis 4 Optionen, `showSelectedIcon: false`), `DropdownMenu<T>` (mittel/weit), eine Sheet-Liste über `showGcwSheet` (kompakt) und `Switch` (Variante `toggle`).

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter bietet [`SegmentedButton`](https://api.flutter.dev/flutter/material/SegmentedButton-class.html), [`DropdownMenu`](https://api.flutter.dev/flutter/material/DropdownMenu-class.html) und [`Switch`](https://api.flutter.dev/flutter/material/Switch-class.html) als getrennte Widgets mit eigenen Parametern wie `selected`, `onSelectionChanged` und Farben. `GcwChoice` vereint sie hinter einem Parameter `field` und wählt die Darstellung aus Anzahl der Optionen und gemessener Breite. Nicht durchgereicht werden `selected`/`onChanged` (der Wert steht im [`ChoiceField`](12-tool-modell.md#choicefield) bzw. [`PickField`](12-tool-modell.md#pickfield)), Farben und das Auswahlhäkchen (`showSelectedIcon: false`); die Optionsliste kommt aus dem Feld, nie ein zweites Mal von der Aufrufstelle.

**Funktionsweise und Konfiguration:** `style`: `auto`, `segmented`, `picker`, `toggle`. Die `auto`-Regel mit n Optionen:

| Fall | Darstellung |
|---|---|
| 2 ≤ n ≤ 4 und alle Labels passen | Segmente |
| n ≤ 4, aber ein Label passt nicht, oder 5 ≤ n ≤ 12 | Auswahlfeld (kompakt Sheet mit Liste, mittel/weit Menü am Feld, höchstens 8 Einträge sichtbar) |
| n > 12 oder `searchable: true` | Auswahlfeld mit Suche (Sheet-Suchfeld bzw. `DropdownMenu(enableFilter: true)`) |
| `style: toggle` (nur explizit, n == 2) | An/Aus-Zeile, die zweite Option ist „an“ |

„Label passt“ misst ein `TextPainter` mit aktuellem Textskalierer: `labelWidth + 24 dp ≤ (verfügbare Breite − 6 dp) / n`, in einem `LayoutBuilder`. Segmente umbrechen nie. Konstruktoren: `GcwChoice.enumField` (Werte aus `ChoiceField.values`), `GcwChoice.pickField` (aus `PickField.keys`), `GcwChoice.letter` (Index und Wert). `enabledOf`, `subtitleOf`, `iconOf` wirken je Option; `errorText` nur für Rückmeldungen, die nicht aus dem Enum folgen.

**Farben und Formen:** Gewähltes Segment `accent` mit `on-accent` und Fettschrift; Spur `field`. Auswahlfeld wie ein Textfeld (Radius 12 dp, 48 dp) mit Pfeil; gewählte Sheet-Zeile mit Häkchen.

**Worauf achten:**

- Zwei gleichrangige Modi sind ein `GcwChoice` mit Enum, ein zuschaltbares Merkmal ein `bool` mit `GcwSwitch`.
- Lange Übersetzungen oder große Schrift wechseln automatisch vom Segment zum Auswahlfeld; deshalb nie `style` ohne Grund setzen (`// GCW-STYLE: <Grund>`).
- Leere Werteliste: Assert. Enums werden per `name` gespeichert.
- Web: Pfeile im Segment, Enter öffnet das Menü, der Fokus kehrt zurück.

**Falsch und richtig:** Die Optionsliste an der Aufrufstelle zu wiederholen führt zu zwei Wahrheiten; nimm den Konstruktor, der die Werte aus dem Feld liest.

```dart
// WRONG: values listed again in the view, style forced without a reason
GcwChoice<CaesarMode>(field: m.mode, values: const [CaesarMode.encrypt], label: 'Mode',
    labelOf: (v) => v.name, style: GcwChoiceStyle.segmented);

// RIGHT: enumField reads the values from the ChoiceField; style stays auto
GcwChoice.enumField(field: m.mode, label: l10n.commonMode, labelOf: (v) => modeLabel(l10n, v));
```

**Standardfall: Enum mit zwei Werten**

```dart
// Model: ChoiceField<E> knows its values; enums are stored by name, never by index
enum CaesarMode { encrypt, decrypt }
late final ChoiceField<CaesarMode> mode = choice('mode', CaesarMode.values, CaesarMode.encrypt);

// View: 2 options with short labels -> segments. If a label does not fit the
// width (long translation, large font), auto switches to a picker by itself.
GcwChoice.enumField(
  field: m.mode,
  label: l10n.commonMode,
  labelOf: (v) => v == CaesarMode.encrypt ? l10n.commonEncrypt : l10n.commonDecrypt,
)
```

**Sonderfall: viele Optionen, Untertitel, gesperrte Einträge, Schlüsselliste**

```dart
// Model: a pick field holds stable keys, never display texts
late final PickField cipher = pick('cipher', ['caesar', 'rot13', 'atbash', 'vigenere'], 'caesar',
    legacyNames: const {'Caesar_caesar': 'caesar'});   // old value -> new key

// View: PickField needs the keys' labels. More than 12 options (or searchable: true)
// give a picker with a search box; up to 12 a plain picker (a sheet on phones).
GcwChoice.pickField(
  field: m.cipher,
  label: l10n.commonCipher,
  labelOf: (key) => l10n.cipherName(key),
  subtitleOf: (key) => l10n.cipherHint(key),   // second line per option
  searchable: true,
)

// Per-option rules only for enum fields:
GcwChoice.enumField(
  field: m.engine,
  label: l10n.engine,
  labelOf: engineLabel,
  enabledOf: (e) => e != Engine.gpu || m.gpuAvailable,   // disabled option stays visible
  iconOf: (e) => engineIcon(e),
)

// A 0/1 value that is really an "on" switch: toggle style, explicit and justified.
// GCW-STYLE: the second option means "on"; shown as a switch row
GcwChoice.enumField(field: m.state, label: l10n.state, labelOf: stateLabel, style: GcwChoiceStyle.toggle)
```

Siehe auch: [`GcwSwitch`](41-katalog-eingabe.md#gcwswitch) · [`GcwAlphabetChoice`](41-katalog-eingabe.md#gcwalphabetchoice) · [`GcwChoiceCard`](41-katalog-eingabe.md#gcwchoicecard) · [`GcwChipBar`](46-katalog-listen.md#gcwchipbar) · [`ChoiceField`](12-tool-modell.md#choicefield) · [`PickField`](12-tool-modell.md#pickfield) · [`FieldMeta`](12-tool-modell.md#fieldmeta) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §3.6

## GcwAlphabetChoice

![GcwAlphabetChoice eigenes Alphabet](img/widgets/gcwalphabetchoice-1.png "Eigenes Alphabet gewählt: Textfeld mit Festbreitenschrift darunter.")
![GcwAlphabetChoice Liste](img/widgets/gcwalphabetchoice-2.png "Sheet mit Standardalphabeten und „Eigenes Alphabet“.")

**Zweck:** Auswahl eines Alphabets (Standard, Sprache oder eigenes Alphabet).

**Flutter-Basis:** `GcwChoice<String>` als Auswahlfeld plus `GcwTextInput`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Es gibt in Flutter kein Alphabet-Widget. `GcwAlphabetChoice` baut auf einem [`GcwChoice`](41-katalog-eingabe.md#gcwchoice) (Auswahlfeld) und einem `GcwTextInput` für das eigene Alphabet auf. Es hat darum keine eigene Liste von Alphabeten: Der Aufrufer übergibt die Optionen und der Baustein ist an zwei [`ToolField<String>`](12-tool-modell.md#toolfield) gebunden, den Alphabetschlüssel und den Text des eigenen Alphabets.

**Funktionsweise und Konfiguration:** `alphabetKey` (`ToolField<String>`), `alphabets` (Liste `GcwAlphabetOption(key, label, subtitle)`), optional `customAlphabet` und `customKey` (Standard `'custom'`). Ist `alphabetKey == customKey` und `customAlphabet` gesetzt, erscheint ein einzeiliges `GcwTextInput(monospace: true)`. Ab 13 Alphabeten kommt die Suche dazu. Die Anzeigenamen stammen aus den Datenbeschriftungen der ARB-Dateien.

**Farben und Formen:** wie `GcwChoice` (Auswahlfeld) und `GcwTextInput`.

**Worauf achten:** Ein leeres eigenes Alphabet zeigt den Fehler über `errorText` des Textfeldes. Sonst gilt alles von `GcwChoice`.

**Falsch und richtig:** Anzeigenamen gehören nicht in das Feld; es speichert nur den Schlüssel.

```dart
// WRONG: the display name is stored, it changes with the language
alphabet = text('alphabet', initial: 'Deutsch');

// RIGHT: store a stable key; the label is looked up for display only
alphabet = text('alphabet', initial: 'de');
```

```dart
// Model: key of the chosen alphabet plus the text of a custom alphabet
late final ToolField<String> alphabet = text('alphabet', initial: 'de');
late final ToolField<String> customAlphabet = text('custom_alphabet');

// View: options come from the caller. With alphabetKey == customKey ('custom')
// and customAlphabet set, a monospace text field appears below the choice.
GcwAlphabetChoice(
  alphabetKey: m.alphabet,
  customAlphabet: m.customAlphabet,
  customKey: 'custom',
  alphabets: [
    for (final a in kAlphabets)
      GcwAlphabetOption(key: a.key, label: l10n.alphabetName(a.key), subtitle: a.preview), // "A=1 … Z=26"
  ],
  label: l10n.commonAlphabet,
  helper: l10n.alphabetHint,
)
```

Siehe auch: [`GcwChoice`](41-katalog-eingabe.md#gcwchoice) · [`GcwTextInput`](41-katalog-eingabe.md#gcwtextinput) · [`ToolField`](12-tool-modell.md#toolfield) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools), [11. Sprachen und Texte](11-konzepte-rahmen.md#11-sprachen-und-texte) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §3.7

## GcwSwitch

![GcwSwitch Zeilen](img/widgets/gcwswitch-1.png "An/Aus-Zeilen: ganze Zeile antippbar, Hilfetext unter dem Label.")
![GcwSwitch Checkbox](img/widgets/gcwswitch-2.png "Checkbox in einer Mehrfachauswahl und eine deaktivierte Zeile mit Grund.")

**Zweck:** An/Aus-Zeile für einen `bool`.

**Flutter-Basis:** `Switch` in einer Zeile, optional `Checkbox`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Das Flutter-[`Switch`](https://api.flutter.dev/flutter/material/Switch-class.html) ist nur der Schalter selbst; Label, Zeile und Tippfläche baust du drumherum. `GcwSwitch` liefert die ganze Zeile (mindestens 48 dp) und ist an ein `ToolField<bool>` gebunden, daher gibt es kein `value` und kein `onChanged`. Farben von Spur und Daumen sind nicht einstellbar, sie kommen aus dem Theme.

**Funktionsweise und Konfiguration:** `style`: `auto` (immer `switchRow`: Label links, Schalter rechts), `checkbox` (nur explizit und nur in Listen mit Mehrfachauswahl). Die ganze Zeile (mind. 48 dp) ist antippbar. `ToolField<bool>` kennt kein `null`; einen Dreiwert-Zustand bildet ein `GcwChoice` mit drei Werten.

**Farben und Formen:** Spur `field` mit 2 dp `border-strong`, an: `accent` mit Daumen `on-accent`. Der Daumen sitzt rechts, damit der Zustand nicht nur an der Farbe hängt.

**Worauf achten:** Langes Label bricht um, der Schalter bleibt rechts. Deaktiviert (`enabled: false`) braucht einen Grund im `helper`. Web: Leertaste und Enter schalten. Semantik: `Semantics(toggled)`.

**Falsch und richtig:** Ein Schalter mit drei Zuständen ist kein `bool`.

```dart
// WRONG: bool? as a three-state switch (a ToolField<bool> has no null)
late final ToolField<bool?> direction = flag('direction');

// RIGHT: three values are a choice
enum Direction { auto, forward, backward }
late final ChoiceField<Direction> direction = choice('direction', Direction.values, Direction.auto);
GcwChoice.enumField(field: m.direction, label: l10n.direction, labelOf: directionLabel);
```

```dart
// Model: a flag defaults to false unless told otherwise
late final ToolField<bool> caseSensitive = flag('case_sensitive');
late final ToolField<bool> keepSpaces = flag('keep_spaces', initial: true);

// View: label left, switch right; the whole row is the tap target
GcwSwitch(field: m.caseSensitive, label: l10n.caseSensitive, helper: l10n.caseSensitiveHint)

// Disabled: the reason is shown as helper text, not hidden
GcwSwitch(
  field: m.keepSpaces,
  label: l10n.keepSpaces,
  enabled: m.mode.value == Mode.text,
  helper: m.mode.value == Mode.text ? null : l10n.onlyInTextMode,
)

// Checkbox style only inside a list with multiple selection, with a reason:
// GCW-STYLE: one of several checkboxes in a multi-selection list
GcwSwitch(field: m.useDigits, label: l10n.digits, style: GcwSwitchStyle.checkbox)
```

Siehe auch: [`GcwChoice`](41-katalog-eingabe.md#gcwchoice) · [`GcwSettings`](43-katalog-struktur.md#gcwsettings) · [`GcwChoiceCard`](41-katalog-eingabe.md#gcwchoicecard) · [`ToolField`](12-tool-modell.md#toolfield) · [`FieldKind`](12-tool-modell.md#fieldkind) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §3.8

## GcwChoiceCard

![GcwChoiceCard hell](img/widgets/gcwchoicecard-1.png "Erste Karte gewählt: Rahmen, Tönung, Häkchen, fetter Titel.")
![GcwChoiceCard zweite Wahl](img/widgets/gcwchoicecard-2.png "Zweite Karte gewählt.")

**Zweck:** Große Auswahlkarte für eine Einzelwahl mit Erklärtext (Willkommensseite „Neu hier“ / „Erfahren“).

**Flutter-Basis:** kartenartige Fläche mit `InkWell`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter hat dafür keine fertige Karte; üblich sind [`RadioListTile`](https://api.flutter.dev/flutter/material/RadioListTile-class.html) oder eine selbst gebaute [`Card`](https://api.flutter.dev/flutter/material/Card-class.html) mit [`InkWell`](https://api.flutter.dev/flutter/material/InkWell-class.html). `GcwChoiceCard` ist eine solche Karte, gebunden an ein gemeinsames [`ToolField`](12-tool-modell.md#toolfield): Die Karte weiß selbst, ob sie gewählt ist (`field.value == value`). Nicht durchgereicht werden eigene Farben, Schatten und ein `groupValue`/`onChanged` wie beim Radio.

**Funktionsweise und Konfiguration:** Eine Karte je Wert; alle Karten einer Gruppe teilen dasselbe `field`. Gewählt ist die Karte mit `field.value == value`, Antippen setzt `field.value = value`. Parameter: `value`, `title`, `description`, `enabled`. Standard-`key`: `ValueKey('field:<field.id>:<value>')`.

**Farben und Formen:** Gewählt: 2 dp Rahmen `accent-text`, Hintergrund `accent-soft`, Häkchen rechts in der Titelzeile, fetter Titel. Nicht gewählt: 2 dp `border-strong`, Fläche `surface`. Radius 18 dp, Mindesthöhe 48 dp.

**Worauf achten:** Die Karte wächst mit der Schrift, die Beschreibung bricht um. Web: Pfeiltasten wechseln innerhalb der Gruppe. Semantik: `inMutuallyExclusiveGroup`, `checked`, Label „Titel. Beschreibung“.

**Falsch und richtig:** Jede Karte braucht dasselbe Feld, nicht ein eigenes `bool` je Karte.

```dart
// WRONG: a bool per card, two cards can be selected at once
GcwChoiceCard(field: m.isNewcomer, value: true, title: 'Neu hier', description: '...');

// RIGHT: one field for the group, one value per card
GcwChoiceCard<Profile>(field: m.profile, value: Profile.newcomer, title: l10n.profileNewcomer, description: l10n.profileNewcomerText);
```

```dart
// Model: the choice of the group is a single enum field
enum Profile { newcomer, expert }
late final ChoiceField<Profile> profile = choice('profile', Profile.values, Profile.newcomer);

// View: all cards share m.profile. Tapping a card sets field.value = value;
// the selected card shows frame, tint, check mark and bold title (not colour alone).
GcwStack(children: [
  GcwChoiceCard<Profile>(
    field: m.profile,
    value: Profile.newcomer,
    title: l10n.profileNewcomer,
    description: l10n.profileNewcomerText,   // wraps with the font size
  ),
  GcwChoiceCard<Profile>(
    field: m.profile,
    value: Profile.expert,
    title: l10n.profileExpert,
    description: l10n.profileExpertText,
  ),
])
```

Siehe auch: [`GcwChoice`](41-katalog-eingabe.md#gcwchoice) · [`GcwCard`](43-katalog-struktur.md#gcwcard) · [`GcwIntentRow`](46-katalog-listen.md#gcwintentrow) · [`ChoiceField`](12-tool-modell.md#choicefield) · Konzept: [9. Profile und Startseite](11-konzepte-rahmen.md#9-profile-neu-hier-und-erfahren-und-die-startseite) · Bildschirm: [2. Willkommen](50-bildschirme.md#2-willkommen)

Spezifikation: 04-ui-kit.md §3.9

## GcwDateTimeInput

![GcwDateTimeInput Datum und Zeit](img/widgets/gcwdatetimeinput-1.png "Datum und Uhrzeit als Zahlenfelder, Kalenderknopf im gregorianischen Bereich.")
![GcwDateTimeInput Fehler](img/widgets/gcwdatetimeinput-2.png "Ungültiges Datum, Jahr 1 ohne Kalenderknopf, Zeitzone und Dauer.")

**Zweck:** Datum, Uhrzeit und Dauer in einem Widget.

**Flutter-Basis:** `GcwNumberInput` für die Felder, `showDatePicker` für den Kalenderknopf.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter bietet [`showDatePicker`](https://api.flutter.dev/flutter/material/showDatePicker.html) und `showTimePicker` an, beide begrenzt auf den üblichen Kalenderbereich. Rätseldaten liegen oft davor oder in anderen Kalendern; deshalb besteht `GcwDateTimeInput` aus Zahlenfeldern ([`GcwNumberInput`](41-katalog-eingabe.md#gcwnumberinput)), und der Kalenderknopf (`showDatePicker`) erscheint nur im gregorianischen Bereich von 1900 bis 2100. Der Wert steht in einem [`ToolField<DateTime>`](12-tool-modell.md#toolfield) als ISO-8601 in UTC; Dauer und Zeitzone haben eigene Felder.

**Funktionsweise und Konfiguration:** `parts` (Menge aus `date`, `time`, `seconds`, `milliseconds`, `timeZone`, `duration`), `calendar` (`gregorian`, `julian`, `islamic`, `hebrew`, `persian`, `coptic`, `ethiopic`), `minDays`, `maxDays`. `field` speichert `DateTime` als ISO-8601 UTC; `durationField` (Sekunden) und `zoneField` (Zonen-ID) gehören zu `duration` bzw. `timeZone`. Es gibt immer Zahlenfelder für Jahr, Monat, Tag, Stunde, Minute, Sekunde (Stepper, wo die Spanne ≤ 100 ist), weil Rätseldaten außerhalb des Bereichs des Standard-Pickers liegen. Der Kalenderknopf erscheint nur bei `gregorian` und einem Datum zwischen 1900 und 2100. Die Zeitzone ist ein `GcwChoice` (ab 13 Einträgen mit Suche).

**Farben und Formen:** Felder wie `GcwNumberInput`; Kalenderknopf `GcwIconButton` tonal (`accent-soft`).

**Worauf achten:**

- Ungültiges Datum (31. Februar): `errorText` am Tag.
- Tag, Monat, Jahr stehen in einer `GcwFieldRow` und brechen bei Platzmangel um.
- Jahr 1 und Kalenderumrechnung bleiben bedienbar.
- Die Felder bilden eine Semantik-Gruppe mit dem Label.

**Falsch und richtig:** Die Zeitzone nicht in `DateTime` verstecken: Das Feld speichert UTC, die Zone ist ein eigenes Feld.

```dart
// WRONG: a local DateTime with the zone dropped
late final ToolField<DateTime> moment = dateTime('moment', DateTime.now());   // not a stable default

// RIGHT: fixed default in UTC and a separate zone field
late final ToolField<DateTime> moment = dateTime('moment', DateTime.utc(2000, 1, 1));
late final ToolField<String> zone = text('zone', initial: 'UTC');
```

**Standardfall: Datum und Uhrzeit**

```dart
// Model: ISO-8601 UTC, with a fixed default (a "now" default would change on every start)
late final ToolField<DateTime> date = dateTime('date', DateTime.utc(2000, 1, 1));

// View: day, month, year, hour, minute as number fields (steppers where the span is <= 100).
// An invalid date (31 February) gets an errorText at the day field.
GcwDateTimeInput(
  field: m.date,
  label: l10n.date,
  parts: const {GcwDatePart.date, GcwDatePart.time},
)
```

**Sonderfall: Zeitzone, Dauer und anderer Kalender**

```dart
// Model: duration in seconds and the zone id are separate fields
late final ToolField<DateTime> start = dateTime('start', DateTime.utc(2000, 1, 1));
late final ToolField<int> lasting = integer('lasting', 3600, min: 0);
late final ToolField<String> zone = text('zone', initial: 'UTC');

// View: durationField belongs to GcwDatePart.duration, zoneField to GcwDatePart.timeZone
GcwDateTimeInput(
  field: m.start,
  label: l10n.start,
  parts: const {GcwDatePart.date, GcwDatePart.time, GcwDatePart.seconds, GcwDatePart.timeZone, GcwDatePart.duration},
  durationField: m.lasting,
  zoneField: m.zone,
  calendar: GcwCalendar.julian,   // the calendar button is hidden for non-gregorian
  minDays: 0,
)
```

Siehe auch: [`GcwNumberInput`](41-katalog-eingabe.md#gcwnumberinput) · [`GcwChoice`](41-katalog-eingabe.md#gcwchoice) · [`GcwFieldRow`](43-katalog-struktur.md#gcwfieldrow) · [`ToolField`](12-tool-modell.md#toolfield) · [`FieldKind`](12-tool-modell.md#fieldkind) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools), [11. Sprachen und Texte](11-konzepte-rahmen.md#11-sprachen-und-texte) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §3.10

## GcwColorInput

![GcwColorInput kompakt](img/widgets/gcwcolorinput-1.png "Kompakt: Vorschau, Farbraum HSV, drei Schieber mit Zurücksetzen.")
![GcwColorInput breit](img/widgets/gcwcolorinput-2.png "Ab mittel: Vorschau links, Farbraum HEX.")

**Zweck:** Farbe wählen oder eingeben.

**Flutter-Basis:** `GcwNumberInput` (Schieber), `GcwTextInput` (Hex) und eine Vorschaufläche; kein eingebetteter Farbwähler.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter enthält keinen Farbwähler, und der Baustein bringt keinen mit. Er setzt die Eingabe aus [`GcwNumberInput`](41-katalog-eingabe.md#gcwnumberinput) (Schieber), [`GcwTextInput`](41-katalog-eingabe.md#gcwtextinput) (Hex) und einer Vorschaufläche zusammen. Der Wert ist ein `ToolField<int>` im ARGB-Format, nicht Flutters `Color`; die Umrechnung der Farbräume liegt in `logic/`, damit sie ohne Flutter testbar bleibt.

**Funktionsweise und Konfiguration:** `field` ist ein `ToolField<int>` (ARGB). `spaces` (Menge aus `rgb`, `hsv`, `hsl`, `cmyk`, `hex`; Standard hex, rgb, hsv), `allowAlpha`. Aufbau: Vorschau, `GcwChoice<GcwColorSpace>` (bei drei Räumen Segmente) und die Felder des Farbraums. Die Umrechnung der Farbräume liegt in `logic/`.

**Farben und Formen:** Vorschau 48 dp hoch, Radius 12 dp, Rahmen `hairline`. Die Vorschau ist eine Datenfarbe und braucht die Vorzeile `// GCW-DATA-COLOR`.

**Worauf achten:** Ungültiger Hex-Wert: `errorText`, Wert bleibt der letzte gültige. Die Vorschau trägt ein Semantik-Label mit dem Hex-Wert. Kompakt untereinander, ab mittel Vorschau links.

**Falsch und richtig:** Das Feld speichert eine Zahl, kein `Color`-Objekt.

```dart
// WRONG: Flutter's Color in the model (core/logic must not import Flutter)
late final ToolField<Color> color = ...;

// RIGHT: ARGB as int; convert to Color only where it is drawn
late final ToolField<int> color = integer('color', 0xFF336699);
final swatch = Color(m.color.value);   // inside a painter or a GCW-DATA-COLOR line
```

```dart
// Model: ARGB in one int field (0xAARRGGBB)
late final ToolField<int> color = integer('color', 0xFF336699);

// View: the colour spaces to offer. With three spaces the choice is shown as segments.
GcwColorInput(
  field: m.color,
  label: l10n.color,
  spaces: const {GcwColorSpace.hex, GcwColorSpace.rgb, GcwColorSpace.hsv},
  allowAlpha: false,
)

// The preview is a data colour: the line above is mandatory (architecture test).
// GCW-DATA-COLOR: preview of the colour the user entered
Container(width: 48, height: 48, color: Color(m.color.value))
```

Siehe auch: [`GcwNumberInput`](41-katalog-eingabe.md#gcwnumberinput) · [`GcwTextInput`](41-katalog-eingabe.md#gcwtextinput) · [`GcwChoice`](41-katalog-eingabe.md#gcwchoice) · [`ToolField`](12-tool-modell.md#toolfield) · [`FieldKind`](12-tool-modell.md#fieldkind) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §3.11

## GcwFileInput

![GcwFileInput Zustände](img/widgets/gcwfileinput-1.png "Vor dem Laden (ein Knopf) und nach dem Laden (Name, Größe, Vorschau, Entfernen).")
![GcwFileInput Quellen](img/widgets/gcwfileinput-2.png "Mehrere Quellen: Auswahl im Sheet.")

**Zweck:** Datei laden aus Datei, URL, Galerie oder Kamera.

**Flutter-Basis:** `FilledButton.tonal`; das Sheet zur Quellenwahl öffnet `showGcwSheet`. Der Zugriff läuft über `platform/files`, nicht über das Widget.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter hat keinen Dateiwähler im Framework; Pakete öffnen den Dialog des Systems. `GcwFileInput` ruft nichts davon selbst auf, sondern nutzt `platform/files`, damit Handy und Web denselben Baustein verwenden. Der Zustand liegt in einem [`ToolAssetSlot`](12-tool-modell.md#toolassetslot) und nicht in einem [`ToolField`](12-tool-modell.md#toolfield): Dateiinhalte kommen nie in Speicher, Verlauf oder Link. Quellen, die das Gerät nicht hat (Kamera im Web), erkennt der Baustein über die [`Capability`](12-tool-modell.md#capability) und blendet sie aus.

**Funktionsweise und Konfiguration:** `asset` ist ein `ToolAssetSlot` (binäre Daten sind kein `ToolField`). `types` (Endungen ohne Punkt), `sources` (`file`, `url`, `gallery`, `camera`), `multiple`, `showPreview`. Bei einer Quelle öffnet der Knopf direkt, bei mehreren ein Sheet (Schlüssel `gcw_file_source:<name>`). Quellen ohne passende `Capability` werden ausgeblendet. Nach dem Laden: Dateiname, Größe, bei Bildern Vorschau (`GcwImageView`) und „Entfernen“.

**Farben und Formen:** Knopf tonal (`accent-soft`/`accent-text`), volle Breite; Ergebniskarte `surface`, Radius 16 dp.

**Worauf achten:** Scheitert das Laden, zeigt `showGcwErrorSnack` den Fehler und der alte Wert bleibt. Keine Quelle verfügbar: `GcwNotice` mit Grund. Große Datei: `LimitExceeded` über `errorText`. Web: Dateiwahl über den Browser-Dialog.

**Falsch und richtig:** Dateiinhalt gehört in einen `ToolAssetSlot`, nicht in ein Textfeld mit Base64.

```dart
// WRONG: bytes as Base64 text in a field -> huge links, history and storage
late final ToolField<String> imageBase64 = text('image');

// RIGHT: an asset slot lives only in memory; registered once in the model
late final ToolAssetSlot image = asset(ToolAssetSlot('image', maxBytes: 10 * 1024 * 1024, accept: ['png', 'jpg']));
```

**Standardfall: ein Bild laden**

```dart
// Model: asset() registers the slot; the model disposes it with itself
late final ToolAssetSlot image = asset(ToolAssetSlot('image', accept: const ['png', 'jpg']));

// View: one source -> the button opens directly; several -> a sheet to choose
GcwFileInput(
  asset: m.image,
  label: l10n.image,
  types: const ['png', 'jpg'],   // extensions without a dot
  helper: 'png, jpg',
)

// Read the loaded bytes where you need them (null until a file is loaded).
final bytes = m.image.value?.bytes;
```

**Sonderfall: nur Datei und URL, mehrere Dateien, Fehlerpfad**

```dart
// Only the sources that make sense; "camera" is not offered at all.
// Sources without a matching Capability are hidden even if listed here.
GcwFileInput(
  asset: m.archive,
  label: l10n.archive,
  types: const ['zip'],
  sources: const {GcwFileSource.file, GcwFileSource.url},
  multiple: false,
  showPreview: false,
  // load() returns false for a too large file and keeps the old value;
  // the model reports that as a LimitExceededException in its result.
  errorText: m.result.fieldError(context, m.archive.id),
)
```

Siehe auch: [`GcwImageView`](42-katalog-ausgabe.md#gcwimageview) · [`GcwFileList`](42-katalog-ausgabe.md#gcwfilelist) · [`GcwNotice`](42-katalog-ausgabe.md#gcwnotice) · [`ToolAssetSlot`](12-tool-modell.md#toolassetslot) · [`Capability`](12-tool-modell.md#capability) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools), [3. Lebenszyklus und Speichern](10-konzepte.md#3-lebenszyklus-und-speichern) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §3.12

## GcwUnitInput

![GcwUnitInput Feld](img/widgets/gcwunitinput-1.png "Zahl mit Einheit als Suffix-Knopf, darunter die Variante mit Präfixwahl.")
![GcwUnitInput Einheiten](img/widgets/gcwunitinput-2.png "Einheitenwahl im Sheet.")
![GcwUnitInput große Schrift](img/widgets/gcwunitinput-3.png "Bei großer Schrift steht die Einheit unter dem Feld.")

**Zweck:** Zahl mit Einheit (Länge, Fläche …), optional mit Präfix.

**Flutter-Basis:** `GcwNumberInput.decimal` und `GcwChoice<String>`; die Einheiten kommen aus `UnitCategory<T>` der Logik.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter kennt keine Einheiten. `GcwUnitInput` kombiniert ein Dezimalfeld ([`GcwNumberInput.decimal`](41-katalog-eingabe.md#gcwnumberinput)) mit einer Auswahl ([`GcwChoice`](41-katalog-eingabe.md#gcwchoice)) und liest die Einheiten aus einer `UnitCategory<T>` der Logik. Gebunden an einen Zahlenwert (`ToolField<double>`) und an den Einheitenschlüssel (`ToolField<String>`, siehe [`ToolField`](12-tool-modell.md#toolfield)); Umrechnung macht die Logik, nicht der Baustein.

**Funktionsweise und Konfiguration:** `value` (`ToolField<double>`, Grenzen aus `value.meta`), `unit` (Einheitenschlüssel, Standardwert = Anfangseinheit), `category`, optional `prefix`, `units` (Teilmenge), `onlySymbols`. `GcwUnitInput.unitOnly` zeigt nur die Einheitenwahl. Die Einheit ist ein Suffix-Knopf im Feld; passt die Beschriftung nicht neben den Wert (Messregel wie bei `GcwChoice`), steht sie unter dem Feld.

**Farben und Formen:** Suffix-Knopf `accent-text`, 48 dp hoch, durch Haarlinie vom Wert getrennt.

**Worauf achten:** Wechsel der Einheit lässt den Wert unverändert. Unbekannter Einheitenschlüssel (aus einem Link): Standardeinheit. Semantik: `button`, Label „Einheit, Meter“.

**Falsch und richtig:** Der Wert wird nicht beim Wechsel der Einheit umgerechnet; die Rechnung steht in `logic/`.

```dart
// WRONG: converting inside the widget callback (there is none) or the view
onUnitChanged: (u) => value = value * factor(u);

// RIGHT: store value and unit as they are, convert when computing the result
Result<double> get meters => runCatching(() => lengthCategory.convert(distance.value, from: distanceUnit.value, to: 'm'));
```

```dart
// Model: the number and the unit key are two fields; limits come from value.meta
late final ToolField<double> distance = decimal('distance', 1, min: 0);
late final ToolField<String> distanceUnit = text('distance_unit', initial: 'm');

// View: the unit is a suffix button inside the field. If the label does not fit
// next to the value (same measuring rule as GcwChoice), it moves below the field.
GcwUnitInput<LengthUnit>(
  value: m.distance,
  unit: m.distanceUnit,
  category: lengthCategory,      // from logic/: the available units and conversions
  label: l10n.distance,
  onlySymbols: false,
)

// Only the unit selection, without a number:
GcwUnitInput<LengthUnit>.unitOnly(unit: m.targetUnit, category: lengthCategory, label: l10n.targetUnit)
```

Siehe auch: [`GcwNumberInput`](41-katalog-eingabe.md#gcwnumberinput) · [`GcwChoice`](41-katalog-eingabe.md#gcwchoice) · [`ToolField`](12-tool-modell.md#toolfield) · [`FieldMeta`](12-tool-modell.md#fieldmeta) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §3.13

## GcwCoordinateInput

![GcwCoordinateInput Eingabe](img/widgets/gcwcoordinateinput-1.png "Formatwahl und formatabhängige Felder.")
![GcwCoordinateInput Fehler](img/widgets/gcwcoordinateinput-2.png "Ungültige Länge: Fehlertext am Feld.")

**Zweck:** Koordinateneingabe in einem wählbaren Format. Der Baustein ist die Hülle; Formate und Teilfelder je Format stehen in `09-tools.md`.

**Flutter-Basis:** `GcwChoice` (Format), `GcwNumberInput` und `GcwTextInput` (Felder), `GcwPasteButton`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter kennt keine Koordinaten. `GcwCoordinateInput` ist eine Hülle um [`GcwChoice`](41-katalog-eingabe.md#gcwchoice) (Format), [`GcwNumberInput`](41-katalog-eingabe.md#gcwnumberinput) und [`GcwTextInput`](41-katalog-eingabe.md#gcwtextinput) (Teilfelder). Gebunden ist sie an zwei [`ToolField<String>`](12-tool-modell.md#toolfield): den Formatschlüssel und den kanonischen Text der Koordinate. Die Formatliste und das Parsen liegen in `logic/`; der Baustein kennt kein Format selbst.

**Funktionsweise und Konfiguration:** `format` (`ToolField<String>`, stabiler Formatschlüssel), `value` (kanonischer Text, Parsen in `logic/`), `allowedFormats`, `showFormatChoice`, `showPaste`, `errorText`. Die Formatwahl ist immer ein Auswahlfeld (mehr als 12 Formate). Winkel sind `GcwNumberInput.decimal(suffix: '°')`, Richtungen `GcwTextInput(inputType: bearing)`. Der Einfügen-Knopf erkennt das Format des Textes und setzt `format` und `value`. Der Baustein enthält keine Formatliste.

**Farben und Formen:** Festbreitenschrift in den Feldern; sonst wie Textfeld und Auswahlfeld.

**Worauf achten:** Unerkanntes Format beim Einfügen: Hinweis über `showGcwSnack`, die Werte bleiben. Schrift groß: Teilfelder untereinander. Formatwahl und Felder bilden eine Semantik-Gruppe.

**Falsch und richtig:** Teilfelder (Grad, Minuten, Sekunden) gehören nicht einzeln ins Modell.

```dart
// WRONG: one model field per part of one format
late final ToolField<double> lat = decimal('lat', 0);
late final ToolField<double> lon = decimal('lon', 0);   // lost when the format changes

// RIGHT: format key + canonical text; parsing happens in logic/
late final ToolField<String> startFormat = text('start_format', initial: 'coords_dec');
late final ToolField<String> start = text('start');
```

**Standardfall: eine Koordinate eingeben**

```dart
// Model: format key (stable, never a title) and canonical text
late final ToolField<String> startFormat = text('start_format', initial: 'coords_dec');
late final ToolField<String> start = text('start');

// Parsing and errors happen in logic/ and arrive as Result
Result<GcwCoordinate> get parsed => runCatching(() => parseCoordinate(start.value, startFormat.value));

// View: the sub-fields change with the chosen format
GcwCoordinateInput(
  format: m.startFormat,
  value: m.start,
  label: l10n.startPoint,
  errorText: m.parsed.fieldError(context, m.start.id),
)
```

**Sonderfall: erlaubte Formate einschränken, ohne Formatwahl**

```dart
// Only two formats are allowed and the user cannot change the format:
// the paste button still detects the format of pasted text, within allowedFormats.
GcwCoordinateInput(
  format: m.targetFormat,
  value: m.target,
  label: l10n.targetPoint,
  allowedFormats: const {'coords_dec', 'coords_dms'},   // stable format keys (persistenceKey) from logic/
  showFormatChoice: false,
  showPaste: true,
)
```

Siehe auch: [`GcwCoordinateOutput`](42-katalog-ausgabe.md#gcwcoordinateoutput) · [`GcwChoice`](41-katalog-eingabe.md#gcwchoice) · [`GcwNumberInput`](41-katalog-eingabe.md#gcwnumberinput) · [`GcwPasteButton`](45-katalog-aktionen.md#gcwpastebutton) · [`ToolField`](12-tool-modell.md#toolfield) · [Fachwidgets: Koordinaten-Hüllen](48-katalog-fachwidgets.md#koordinaten-hullen) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools), [5. App-Zwischenablage](10-konzepte.md#5-app-zwischenablage) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §3.14
