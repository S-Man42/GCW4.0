# 40 · Objektkatalog

Der Katalog beschreibt alle 61 Bausteine des UI-Kits (`lib/ui_kit/`) und die Fachwidgets. Wer eine Tool-View baut, nimmt nur diese Bausteine und baut keine eigenen Felder, Karten oder Dialoge. Die Kategorien stehen auf den Seiten 41 bis 47, die Fachwidgets auf Seite 48 und die Ablöse der Altklassen auf Seite 49. Das Verhalten ist in `04-ui-kit.md` festgelegt, der Prototyp ist maßgeblich für das Aussehen.

## Aufbau eines Eintrags

| Teil | Inhalt |
|---|---|
| Überschrift und Bilder | Name des Bausteins, 1 bis 3 Bilder aus dem Prototyp-Stil (hell und dunkel, Handy und Web). |
| Zweck | Wofür der Baustein da ist, in einem Satz. |
| Flutter-Basis | Welches Flutter- oder Material-Widget darunter liegt. |
| Funktionsweise und Konfiguration | Parameter und ihre Wirkung, automatische Entscheidungen. |
| Farben und Formen | Theme-Tokens, Radien, Mindestmaße. |
| Worauf achten | Sonderfälle, typische Fehler (falsch und richtig), Barrierefreiheit, Web. |
| Codebeispiel | Eingeklappt, Englisch kommentiert. Standardfall mit Modell und View, bei komplexen Bausteinen zusätzlich ein Sonderfall. |
| Siehe auch | Verwandte Bausteine, Konzeptseite und Bildschirmseite. |
| Spezifikation | Verweis auf den Abschnitt in `04-ui-kit.md`. |

## Gemeinsame Regeln

Diese Regeln gelten für jeden Baustein. Die Einträge nennen nur Abweichungen.

### Bindung an ToolField

Jedes Eingabe-Widget bekommt genau ein `field:` (ein [`ToolField<T>`](12-tool-modell.md#toolfield), siehe auch [`FormBody`](12-tool-modell.md#formbody)). Es liest `field.value` und schreibt `field.value = x`; es hält keinen eigenen Wert. Parameter wie `value:` und `onChanged:` gibt es nicht. Grenzen (`min`, `max`) und Auswahllisten kommen aus `field.meta` oder dem Feldtyp, nicht aus einem zweiten Parameter. Reiner Ansichtszustand ohne Speicherung (Seite eines `GcwPager`, Filter, Suchtext) läuft über `ValueNotifier<T>`. Textfelder halten einen eigenen `TextEditingController` und gleichen ihn über `FieldTextSync` in beide Richtungen ab; der Controller wird nur gesetzt, wenn der Text abweicht, damit der Cursor nicht springt. Binäre Daten sind kein `ToolField`, sondern ein [`ToolAssetSlot`](12-tool-modell.md#toolassetslot).

```dart
// A field-bound input: no value/onChanged parameters
GcwTextInput(field: m.input, label: l10n.commonInput)
```

### Label oben, volle Breite, 48 dp

Jedes Eingabe-Widget hat ein Pflicht-`label`, das über dem Feld steht; ein Feld ohne Label gibt es nicht. Das Feld nimmt die volle Breite. Die einzige Ausnahme ist `GcwSwitch` (Label links, Schalter rechts). Nebeneinander stellt nur `GcwFieldRow`. Feste Breiten und Höhen für Inhalt sind nicht erlaubt, nur `minHeight` und `minWidth` von 48 dp. Jedes antippbare Element hat mindestens 48 × 48 dp Trefferfläche; sichtbar kleinere Elemente (Chips, Pillen, Sterne) erhalten sie durch eine unsichtbare Fläche. Abstände sind 4, 8, 16 oder 24 dp, Schatten gibt es nicht. Jedes Widget besteht bei 360 dp Breite und Schriftfaktor 3.0 ohne Überlauf.

### Standardparameter

| Parameter | Bedeutung |
|---|---|
| `field` | Pflicht, das `ToolField<T>`. |
| `label` | Pflicht, lokalisierter Text über dem Feld. |
| `helper` | Hilfetext unter dem Feld; bei einem Fehler ersetzt ihn der Fehlertext. |
| `enabled` | Standard `true`; `false` dimmt und sperrt das Widget, der Grund steht in `helper` oder `disabledReason`. |
| `errorText` | Von außen gesetzter Feldfehler, typisch `m.result.fieldError(context, m.input.id)`. |
| `key` | Ohne eigenen Schlüssel setzt der Konstruktor `ValueKey('field:<id>')`. |

Es gibt keine Parameter `title`, `notitle`, `flexValues`, `hintColor`, `fontSize`, `alternativeColor`, `filled` und `suppress*`. Farben und Stile kommen aus dem Theme, Unterdrücken wird durch positive Konfiguration ersetzt (ein Set der erlaubten Aktionen statt Liste der verbotenen).

### Steuerelement nach Konfiguration: style auto

Ein Widget mit mehreren Darstellungen hat einen Enum `…Style` mit `auto` als Standard. `auto` misst, ob die Darstellung passt, statt feste Wörterzahlen anzunehmen: Ein Segment passt, wenn `Labelbreite + 24 dp ≤ (verfügbare Breite − 6 dp) / n` (gemessen mit `TextPainter`, aktuellem Textskalierer und `maxLines: 1` in einem `LayoutBuilder`). So bleibt die Entscheidung bei jeder Schriftstufe, Sprache und Fensterbreite richtig. Segmente umbrechen nie; passt ein Label nicht, wechselt `auto` zum Auswahlfeld.

| Widget | Entscheidung bei `auto` |
|---|---|
| `GcwChoice` | 2 bis 4 Optionen, alle Labels passen: Segmente. Sonst Auswahlfeld (ab 13 Optionen mit Suche). |
| `GcwNumberInput` | Ganzzahl mit `min` und `max`, Spanne ≤ 100: Stepper. Sonst Zahlenfeld. Schieber nur ausdrücklich. |
| `GcwTable` | Filterfeld ab 20 Zeilen; waagerecht scrollen, wenn die Spalten nicht passen. |
| `GcwSettings` | kompakt eingeklappt, mittel und weit ausgeklappt. |
| `GcwButton` | volle Breite auf kompakt, sonst Inhaltsbreite. |
| `showGcwSheet` | kompakt Bottom Sheet, mittel und weit Dialog. |

> **Achtung:** Jedes `style:` ungleich `auto` in einer Tool-View braucht in der Vorzeile den Kommentar `// GCW-STYLE: <Grund>`. Ein Architekturtest findet jeden Treffer ohne ihn.

### Fehleranzeige

Eingabefehler (ungültige Zahl, Bereich, Format) erscheinen als `errorText` unter dem Feld, mit Symbol zusätzlich zur Farbe, und erst, wenn das Feld nicht leer ist (oder bei `required` nach dem Verlassen). Erwartete Rechenfehler sind `Result<T>` oder `AppException` aus `logic/` und gehen nie an den `ErrorBoundary`. Die View zeigt sie über `GcwResultArea`, bei Feldbezug als `errorText` am Feld und bei Nebenaktionen als `showGcwErrorSnack`. Der Text entsteht immer über `errorMessage(l10n, e)`. Leere Eingabe ist kein Fehler. Zwei Anzeigen für denselben Fehler gibt es nicht. Nach jedem `await` wird eine Meldung nur gezeigt, wenn `context.mounted` gilt.

### Web-Verhalten

Es gibt eine Implementierung für alle Plattformen; `kIsWeb`, `Platform.is*`, `dart:io` und `dart:html` kommen im `ui_kit` nicht vor, Unterschiede laufen über Adapter und `Capability`. Im Web zeigt jedes fokussierbare Element einen 2-dp-Fokusrahmen, die Tab-Reihenfolge folgt der Optik, Leertaste und Enter aktivieren, Pfeiltasten bewegen Auswahlen, Enter sendet einzeilige Felder, Zeilen und Kacheln zeigen bei Hover einen Rahmen. Rechtsklick öffnet das Feldmenü oder das Optionen-Sheet. Fehlt eine Fähigkeit (Kamera, Teilen, Audio), bleibt eine Aktion sichtbar und deaktiviert mit `disabledReason`; eine nicht verfügbare Quelle (Kamera in `GcwFileInput`) wird nicht angezeigt.

### Barrierefreiheit

Das sichtbare Label ist das Semantik-Label des Feldes und wird nicht doppelt gelesen. Rollen sind gesetzt: Schalter `toggled`, Segmente und Auswahlkarten `selected`, Aufklappbares `expanded`, Überschriften `header`. Ein Zustand ist nie nur durch Farbe erkennbar: Auswahl = Farbe plus Fettschrift, Rahmen oder Häkchen; Fehler = Farbe plus Text und Symbol; Link = Farbe plus Unterstrich. Jeder `GcwIconButton` hat einen `tooltip`. Jede Ziehfunktion hat eine Tastatur- und Semantik-Alternative. Animationen entfallen bei `reduceMotion`. Meldungen mit Zustandswechsel sind `liveRegion`.

### Eigentexte

Ein Baustein enthält keinen festen Text. Texte des Tools kommen als `String` vom Aufrufer, Eigentexte des `ui_kit` („Kopieren“, „Abbrechen“, „Alle“) aus `context.l10n.common*`. Die Schlüssel stehen nur in `app_en.arb`. Ein Test findet jedes Textliteral in `lib/ui_kit/**`, das nicht aus `l10n` kommt. Ebenso gibt es keine festen Farben (`Color(0x…)`, `Colors.*`) außer für Daten mit `// GCW-DATA-COLOR`, und keine feste Schriftgröße.

## So bindest du einen Baustein an das Modell

Dieser Abschnitt zeigt an einem durchgehenden Beispiel, wie Modell und View zusammenspielen. Das Beispiel ist ein verkleinertes Caesar-Tool. Es nutzt `GcwTextInput`, `GcwChoice.enumField`, `GcwNumberInput`, `GcwSwitch`, `GcwSettings`, `GcwResultArea` und `GcwResult`. Die Begriffe des Modells (Feld, Feldart, Modell, Körper) erklärt [Seite 12](12-tool-modell.md); die Struktur eines Tools beschreibt [Konzept 2](10-konzepte.md#2-aufbau-eines-tools).

### Schritt 1: Das Modell deklariert die Felder

Jedes Eingabefeld wird genau einmal im Modell deklariert: Kennung, Typ, Standardwert und Grenzen. Die Fabrikmethoden (`text`, `choice`, `integer`, `flag`) liefern je ein [`ToolField`](12-tool-modell.md#toolfield); für Auswahlen liefert `choice` ein [`ChoiceField`](12-tool-modell.md#choicefield). Die Art des Feldes ist sein [`FieldKind`](12-tool-modell.md#fieldkind), Grenzen und Flags stehen in [`FieldMeta`](12-tool-modell.md#fieldmeta).

```dart
// tools/cryptography/caesar/model.dart (design sketch, shortened)
enum CaesarMode { encrypt, decrypt }

class CaesarModel extends ToolModel {
  CaesarModel() {
    // Every field is declared exactly once. The id is stable: it is used in
    // storage, history, share links and the web API (never rename it casually).
    input = text('input');
    mode = choice('mode', CaesarMode.values, CaesarMode.encrypt);
    // min/max are stored in shift.meta; the widgets read them from there.
    shift = integer('shift', 3, min: 1, max: 25);
    caseSensitive = flag('case_sensitive');
  }

  late final ToolField<String> input;
  late final ChoiceField<CaesarMode> mode;
  late final ToolField<int> shift;
  late final ToolField<bool> caseSensitive;

  // The result is NOT a field. It is computed from the fields on demand.
  // caesarShift() lives in logic/ (pure Dart, no Flutter import) and throws
  // InvalidInputException for bad input; runCatching turns that into Err.
  Result<String> get result => runCatching(() => caesarShift(
        input.value,
        mode.value == CaesarMode.encrypt ? shift.value : -shift.value,
        caseSensitive: caseSensitive.value,
      ));
}
```

### Schritt 2: Die View bindet Bausteine an die Felder

Die View ist der Inhalt des [`FormBody`](12-tool-modell.md#formbody). Sie hat drei Slots: `input`, `options` und `output`. Jeder Baustein bekommt das Feld-Objekt selbst (`field: m.input`), keine Kennung als Text und keinen Wert.

```dart
// tools/cryptography/caesar/view.dart (design sketch, shortened)
final caesarBody = FormBody<CaesarModel>(
  // Slot 1: the inputs. Every widget gets the field object, not a value.
  input: (context, m) {
    final l10n = context.l10n;
    return GcwStack(children: [
      // Two peers with short labels: auto picks segments. If the translation is
      // too long for the width, auto switches to a picker by itself.
      GcwChoice.enumField(
        field: m.mode,
        label: l10n.commonMode,
        labelOf: (v) => v == CaesarMode.encrypt ? l10n.commonEncrypt : l10n.commonDecrypt,
      ),
      GcwTextInput(
        field: m.input,
        label: l10n.commonInput,
        // The error text comes from the result; it only appears for errors
        // that name this field (fieldId == 'input') and when the field is not empty.
        errorText: m.result.fieldError(context, m.input.id),
      ),
    ]);
  },

  // Slot 2: options, collapsed on phones. The summary names only values
  // that differ from the default.
  options: (context, m) {
    final l10n = context.l10n;
    return GcwSettings(
      summary: GcwSettings.summaryOf([
        m.shift.isDefault ? null : l10n.shiftN(m.shift.value),
        m.caseSensitive.value ? l10n.caseSensitive : null,
      ], defaultText: l10n.commonDefaults),
      onReset: () {
        m.shift.reset();
        m.caseSensitive.reset();
      },
      children: [
        // min 1 / max 25 from shift.meta: span <= 100, so auto shows a stepper.
        GcwNumberInput(field: m.shift, label: l10n.shift, overflow: GcwNumberOverflow.wrap),
        GcwSwitch(field: m.caseSensitive, label: l10n.caseSensitive),
      ],
    );
  },

  // Slot 3: the output. GcwResultArea decides what to show from the Result.
  output: (context, m) => GcwResultArea<String>(
        result: m.result,
        placeholder: GcwText(context.l10n.enterText, role: GcwTextRole.hint),
        builder: (text) => GcwResult(text: text, monospace: true),
      ),

  // One line that stays above the keyboard on phones while the user types.
  resultSummary: (m) => m.result.when(ok: (v) => v, err: (_) => null),
);
```

### Schritt 3: Was beim Tippen passiert

1. Der Nutzer tippt im `GcwTextInput`. Das Widget schreibt den Text über `FieldTextSync` in `m.input.value`. Der Controller des Widgets wird nur gesetzt, wenn sein Text vom Feld abweicht, deshalb springt der Cursor nicht.
2. `m.input` ist ein `ValueNotifier` und benachrichtigt das Modell. Das Modell ruft `notifyListeners`, der Rahmen hört auf das Modell und baut die Slots neu.
3. `m.result` wird beim Bauen neu berechnet. `GcwResultArea` bekommt ein `Result<String>` und zeigt das Ergebnis, den Platzhalter (leere Eingabe) oder eine Fehlerkarte.
4. Rahmen speichern, was der Nutzer eingegeben hat: Zuletzt-Stand, Verlauf, Tab und Teilen-Link entstehen aus den Feld-Deklarationen, nicht aus Code in der View (siehe [Konzept 3](10-konzepte.md#3-lebenszyklus-und-speichern) und [Konzept 6](10-konzepte.md#6-teilen-link-und-deeplinks)).

Die View hält keinen eigenen Zustand für Eingaben. Alles, was in Verlauf, Tab oder Link auftauchen soll, ist ein Feld im Modell.

### Schritt 4: Wie Fehler ans Feld kommen

`caesarShift` wirft bei einem unzulässigen Zeichen eine `InvalidInputException` mit `fieldId: 'input'`. Das Modell macht daraus über `runCatching` ein `Err`. Danach gilt:

| Fall | Wo der Fehler erscheint |
|---|---|
| `Err(InvalidInputException(fieldId: 'input', …))` | `m.result.fieldError(context, m.input.id)` liefert den Text, das `GcwTextInput` zeigt ihn unter dem Feld. `GcwResultArea` zeigt dazu nichts. |
| `Err(InvalidInputException(problem: empty))` | Kein Fehler: `fieldError` liefert `null`, `GcwResultArea` zeigt den `placeholder`. |
| `Err` anderer Art (z. B. `LimitExceededException`) | `GcwResultArea` zeigt eine kompakte `GcwErrorView` mit Text aus `errorMessage(l10n, e)`. |
| Fehler einer Nebenaktion (Datei speichern) | `showGcwErrorSnack(context, e)`, nach jedem `await` nur bei `context.mounted`. |

Ein Fehler hat genau eine Anzeige. Die Regeln im Ganzen stehen in [Konzept 8](11-konzepte-rahmen.md#8-fehlerbehandlung).

```dart
// Side action with its own error path: the snack, never the result area.
Future<void> onSave(BuildContext context, CaesarModel m) async {
  try {
    await m.saveResult(); // may throw AppIoException
  } on AppException catch (e) {
    // After an await the context may be gone: check before showing anything.
    if (context.mounted) showGcwErrorSnack(context, e, onRetry: () => onSave(context, m));
  }
}
```

### `style: auto` an einem Beispiel

Mehrere Bausteine haben mehrere Darstellungen und wählen sie selbst. Die Entscheidung hängt von der Konfiguration und von der gemessenen Breite ab, nicht von einer festen Wörterzahl.

```dart
// Default: do not pass `style`. Both choices below decide for themselves.

// 2 options, short labels: segments on a 360 dp phone.
// With a long translation ("Verschlüsseln durch Verschiebung") the label no
// longer fits (labelWidth + 24 dp > (width - 6 dp) / n): auto shows a picker.
GcwChoice.enumField(field: m.mode, label: l10n.commonMode, labelOf: modeLabel);

// Integer with min 1 / max 25 (span 24 <= 100): a stepper "- 3 +".
// Without min/max, or with span > 100, it is a number field.
GcwNumberInput(field: m.shift, label: l10n.shift);

// Explicit style: only with a reason in the line above. An architecture test
// finds every `style:` other than auto without this comment.
// GCW-STYLE: the value is a gauge, the user drags instead of typing digits
GcwNumberInput(field: m.threshold, label: l10n.threshold, style: GcwNumberStyle.slider);
```

> **Achtung:** Ein `style:` ungleich `auto` ohne die Vorzeile `// GCW-STYLE: <Grund>` lässt den Architekturtest fehlschlagen. Der Kommentar steht in der Zeile direkt über dem Parameter oder dem Konstruktor.

Falsch und richtig beim Binden:

```dart
// WRONG: a second source of truth; the value is lost on reload and not in links
var shift = 3;
GcwNumberInput(value: shift, onChanged: (v) => setState(() => shift = v), label: 'Shift');

// RIGHT: the model owns the value, the widget is bound to the field
GcwNumberInput(field: m.shift, label: l10n.shift);
```

Zum Nachlesen: [`ValueNotifier`](https://api.flutter.dev/flutter/foundation/ValueNotifier-class.html) und [`ChangeNotifier`](https://api.flutter.dev/flutter/foundation/ChangeNotifier-class.html) in der Flutter-Dokumentation; im Handbuch [Flutter-Grundlagen, Abschnitt 2](30-flutter-grundlagen.md#2-zustand-teilen-changenotifier-valuenotifier-inheritednotifier) und [Tools bauen](60-tools-bauen.md).

## Übersicht aller 61 Bausteine

Der Name führt zur Katalogseite. `showGcw…` sind Funktionen, alle anderen Widgets (eine Hilfsklasse: `GcwTouchCanvas`).

| Baustein | Kategorie | Ordner |
|---|---|---|
| [`GcwTextInput`](41-katalog-eingabe.md#gcwtextinput) | Eingabe | `input/` |
| [`GcwCodeEditor`](41-katalog-eingabe.md#gcwcodeeditor) | Eingabe | `input/` |
| [`GcwListEditor`](41-katalog-eingabe.md#gcwlisteditor) | Eingabe | `input/` |
| [`GcwNumberInput`](41-katalog-eingabe.md#gcwnumberinput) | Eingabe | `input/` |
| [`GcwPager`](41-katalog-eingabe.md#gcwpager) | Eingabe | `input/` |
| [`GcwChoice`](41-katalog-eingabe.md#gcwchoice) | Eingabe | `input/` |
| [`GcwAlphabetChoice`](41-katalog-eingabe.md#gcwalphabetchoice) | Eingabe | `input/` |
| [`GcwSwitch`](41-katalog-eingabe.md#gcwswitch) | Eingabe | `input/` |
| [`GcwDateTimeInput`](41-katalog-eingabe.md#gcwdatetimeinput) | Eingabe | `input/` |
| [`GcwColorInput`](41-katalog-eingabe.md#gcwcolorinput) | Eingabe | `input/` |
| [`GcwFileInput`](41-katalog-eingabe.md#gcwfileinput) | Eingabe | `input/` |
| [`GcwUnitInput`](41-katalog-eingabe.md#gcwunitinput) | Eingabe | `input/` |
| [`GcwCoordinateInput`](41-katalog-eingabe.md#gcwcoordinateinput) | Eingabe | `input/` |
| [`GcwChoiceCard`](41-katalog-eingabe.md#gcwchoicecard) | Eingabe | `input/` |
| [`GcwResult`](42-katalog-ausgabe.md#gcwresult) | Ausgabe | `output/` |
| [`GcwTable`](42-katalog-ausgabe.md#gcwtable) | Ausgabe | `output/` |
| [`GcwText`](42-katalog-ausgabe.md#gcwtext) | Ausgabe | `output/` |
| [`GcwNotice`](42-katalog-ausgabe.md#gcwnotice) | Ausgabe | `output/` |
| [`GcwImageView`](42-katalog-ausgabe.md#gcwimageview) | Ausgabe | `output/` |
| [`GcwFileList`](42-katalog-ausgabe.md#gcwfilelist) | Ausgabe | `output/` |
| [`GcwAudioPlayer`](42-katalog-ausgabe.md#gcwaudioplayer) | Ausgabe | `output/` |
| [`GcwExportPanel`](42-katalog-ausgabe.md#gcwexportpanel) | Ausgabe | `output/` |
| [`GcwTask`](42-katalog-ausgabe.md#gcwtask) | Ausgabe | `output/` |
| [`GcwCoordinateOutput`](42-katalog-ausgabe.md#gcwcoordinateoutput) | Ausgabe | `output/` |
| [`GcwErrorView`](42-katalog-ausgabe.md#gcwerrorview) | Ausgabe | `output/` |
| [`GcwResultArea`](42-katalog-ausgabe.md#gcwresultarea) | Ausgabe | `output/` |
| [`GcwJobArea`](42-katalog-ausgabe.md#gcwjobarea) | Ausgabe | `output/` |
| [`GcwSection`](43-katalog-struktur.md#gcwsection) | Struktur | `layout/` |
| [`GcwSettings`](43-katalog-struktur.md#gcwsettings) | Struktur | `layout/` |
| [`GcwCard`](43-katalog-struktur.md#gcwcard) | Struktur | `layout/` |
| [`GcwStack`](43-katalog-struktur.md#gcwstack) | Struktur | `layout/` |
| [`GcwFieldRow`](43-katalog-struktur.md#gcwfieldrow) | Struktur | `layout/` |
| [`showGcwSheet`](44-katalog-dialoge.md#showgcwsheet) | Dialoge | `dialogs/` |
| [`showGcwConfirm`](44-katalog-dialoge.md#showgcwconfirm) | Dialoge | `dialogs/` |
| [`showGcwMessage`](44-katalog-dialoge.md#showgcwmessage) | Dialoge | `dialogs/` |
| [`GcwMenuButton`](44-katalog-dialoge.md#gcwmenubutton) | Dialoge | `dialogs/` |
| [`showGcwSnack`](44-katalog-dialoge.md#showgcwsnack) | Dialoge | `dialogs/` |
| [`showGcwErrorSnack`](44-katalog-dialoge.md#showgcwerrorsnack) | Dialoge | `dialogs/` |
| [`GcwClipboardSheet`](44-katalog-dialoge.md#gcwclipboardsheet) | Dialoge | `dialogs/` |
| [`GcwToolMenu`](44-katalog-dialoge.md#gcwtoolmenu) | Dialoge | `dialogs/` |
| [`GcwToolInfoSheet`](44-katalog-dialoge.md#gcwtoolinfosheet) | Dialoge | `dialogs/` |
| [`GcwShareSheet`](44-katalog-dialoge.md#gcwsharesheet) | Dialoge | `dialogs/` |
| [`GcwHistorySheet`](44-katalog-dialoge.md#gcwhistorysheet) | Dialoge | `dialogs/` |
| [`GcwButton`](45-katalog-aktionen.md#gcwbutton) | Aktionen | `actions/` |
| [`GcwIconButton`](45-katalog-aktionen.md#gcwiconbutton) | Aktionen | `actions/` |
| [`GcwPasteButton`](45-katalog-aktionen.md#gcwpastebutton) | Aktionen | `actions/` |
| [`GcwActionBar`](45-katalog-aktionen.md#gcwactionbar) | Aktionen | `actions/` |
| [`GcwListItem`](46-katalog-listen.md#gcwlistitem) | Listen | `lists/` |
| [`GcwGroupedList`](46-katalog-listen.md#gcwgroupedlist) | Listen | `lists/` |
| [`GcwReorderableList`](46-katalog-listen.md#gcwreorderablelist) | Listen | `lists/` |
| [`GcwSearchField`](46-katalog-listen.md#gcwsearchfield) | Listen | `lists/` |
| [`GcwChipBar`](46-katalog-listen.md#gcwchipbar) | Listen | `lists/` |
| [`GcwSessionCard`](46-katalog-listen.md#gcwsessioncard) | Listen | `lists/` |
| [`GcwLicenseList`](46-katalog-listen.md#gcwlicenselist) | Listen | `lists/` |
| [`GcwToolList`](46-katalog-listen.md#gcwtoollist) | Listen | `lists/` |
| [`GcwTile`](46-katalog-listen.md#gcwtile) | Listen | `lists/` |
| [`GcwTileGrid`](46-katalog-listen.md#gcwtilegrid) | Listen | `lists/` |
| [`GcwIntentRow`](46-katalog-listen.md#gcwintentrow) | Listen | `lists/` |
| [`GcwCardRail`](46-katalog-listen.md#gcwcardrail) | Listen | `lists/` |
| [`GcwZoomPanel`](47-katalog-medien.md#gcwzoompanel) | Medien | `media/` |
| [`GcwTouchCanvas`](47-katalog-medien.md#gcwtouchcanvas) | Medien | `media/` |

Nicht mitgezählt sind die Hilfstypen der Einträge (`GcwColumn`, `GcwCell`, `GcwMenuItem`, `GcwSheetAction`, `GcwImage` u. a.), die Funktion `showGcwClipboardSheet`, die Dienste (`ClipboardService`) und die internen Helfer in `_internal/`. Die Fachwidgets stehen auf [Seite 48](48-katalog-fachwidgets.md), die Altklassen auf [Seite 49](49-katalog-abloese.md).
