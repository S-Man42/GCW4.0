# 44 · Katalog: Dialoge, Sheets, Meldungen

Dieser Teil des UI-Kits liegt in `lib/ui_kit/dialogs/`. Fünf der 61 Bausteine sind Funktionen (`showGcwSheet`, `showGcwConfirm`, `showGcwMessage`, `showGcwSnack`, `showGcwErrorSnack`), die übrigen Widgets. Nach jedem `await` gilt: Meldungen nur zeigen, wenn `context.mounted`.

## showGcwSheet

![showGcwSheet Handy](img/widgets/showgcwsheet-1.png "Kompakt: Bottom Sheet mit Griff, Titel, Inhalt und Aktionsleiste.")
![showGcwSheet Web](img/widgets/showgcwsheet-2.png "Breit: zentrierter Dialog mit Schließen-Knopf.")

**Zweck:** Eine API für Sheets und Dialoge: kompakt unten, breit als Dialog.

**Flutter-Basis:** `showModalBottomSheet` (kompakt) und `showDialog` mit `Dialog` (mittel/weit).

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter hat zwei Wege: [`showModalBottomSheet`](https://api.flutter.dev/flutter/material/showModalBottomSheet.html) für untere Sheets und [`showDialog`](https://api.flutter.dev/flutter/material/showDialog.html) für Dialoge, mit unterschiedlichen Parametern. `showGcwSheet` wählt je nach Fensterklasse selbst und baut Titel, Griff, Aktionsleiste und Tastaturabstand. Nicht durchgereicht werden `backgroundColor`, `shape` und `barrierColor`. Ein Sheet behält seine Form, wenn sich die Fensterklasse ändert, während es offen ist.

**Funktionsweise und Konfiguration:**

| Parameter | Wirkung |
|---|---|
| `title`, `builder(context, sheet)` | Titelzeile (`titleMedium`, Semantik-Überschrift) und scrollbarer Körper; `sheet.close([result])` schließt mit Rückgabewert. |
| `actions` | `GcwSheetAction(label, result, onPressed, primary, destructive, closes)`; feste Aktionsleiste unten, `primary` rechts, Abbrechen links, `destructive` in Fehlerfarbe. `closes: false` hält das Sheet offen. Ohne Aktionen keine Leiste. |
| `size` | `content` wächst bis 92 % (kompakt) bzw. 90 % (breit) der Höhe, dann scrollt der Inhalt. `tall` mind. 75 % bzw. 90 %. `full` ist `Dialog.fullscreen`. |
| `dismissible` | Schließen per Wischen, Zurück, Scrim (kompakt) bzw. Esc, Schließen-Knopf, Scrim (breit). |

Kompakt (< 600 dp) ist es ein Bottom Sheet, ab mittel ein Dialog mit `maxWidth = GcwMetrics.dialogMaxWidth` (36 rem). Ein geöffnetes Sheet behält seine Form, auch wenn sich die Fensterklasse ändert. Der Inhalt rückt über `viewInsets.bottom` über die Tastatur, die Aktionsleiste bleibt sichtbar.

**Farben und Formen:** Fläche `raised`, Rand `hairline`, Scrim `scrim`. Bottom Sheet oben Radius 24 dp mit Griff, Dialog Radius 20 dp.

**Worauf achten:** Der Fokus geht ins Sheet und nach dem Schließen an den Auslöser zurück; im Dialog ist er gefangen. Lange Titel brechen um. Bei großer Schrift bricht die Aktionsleiste um. Menüs und alle Tool-Sheets nutzen dasselbe Gerüst.

**Falsch und richtig:** Ein Sheet darf nicht mit `showModalBottomSheet` direkt geöffnet werden; Menüs und Tool-Sheets nutzen dasselbe Gerüst.

```dart
// WRONG: own sheet; no dialog on wide windows, no title semantics, no actions bar
showModalBottomSheet(context: context, builder: (_) => Column(children: [...]));

// RIGHT: one API; compact -> bottom sheet, medium/wide -> dialog
await showGcwSheet<void>(context: context, title: l10n.commonOptions, builder: (context, sheet) => content);
```

**Standardfall: Eingabe mit Bestätigen und Abbrechen**

```dart
// Model: a field that holds the text while the sheet is open. shareable: false keeps it out of links.
// late final ToolField<String> draftName = text('draft_name', shareable: false);

// Returns the confirmed text, or null if the user cancelled or dismissed.
final name = await showGcwSheet<String>(
  context: context,
  title: l10n.renameEntry,
  builder: (context, sheet) => GcwTextInput(
    field: m.draftName,
    label: l10n.name,
    singleLine: true,
    onSubmitted: sheet.close,        // Enter returns the text and closes
  ),
  actions: [
    GcwSheetAction(label: l10n.commonCancel),                                   // left; result null
    GcwSheetAction(label: l10n.commonConfirm, primary: true, result: m.draftName.value), // right
  ],
);
// After an await the context may be gone.
if (name != null && context.mounted) m.rename(name);
```

**Sonderfall: Sheet bleibt offen, Größe, nicht schließbar**

```dart
// closes: false keeps the sheet open (e.g. "Clear all" asks first, then clears).
// size: tall = at least 75 % of the height; dismissible: false blocks swipe/Esc/scrim.
await showGcwSheet<void>(
  context: context,
  title: l10n.clipboardTitle,
  size: GcwSheetSize.tall,
  dismissible: false,
  builder: (context, sheet) => entriesList,
  actions: [
    GcwSheetAction(
      label: l10n.commonDeleteAll,
      destructive: true,
      closes: false,
      onPressed: () async {
        if (await showGcwConfirm(context: context, title: l10n.commonDeleteAll, destructive: true)) {
          m.clear();
        }
      },
    ),
    GcwSheetAction(label: l10n.commonClose, primary: true),
  ],
);
```

Siehe auch: [`showGcwConfirm`](44-katalog-dialoge.md#showgcwconfirm) · [`GcwMenuButton`](44-katalog-dialoge.md#gcwmenubutton) · [`GcwClipboardSheet`](44-katalog-dialoge.md#gcwclipboardsheet) · [`GcwShareSheet`](44-katalog-dialoge.md#gcwsharesheet) · [`WindowClass`](12-tool-modell.md#windowclass) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [7. Sheets](50-bildschirme.md#7-sheets), [7.4 Mehr](50-bildschirme.md#74-mehr)

Spezifikation: 04-ui-kit.md §6.1

## showGcwConfirm

![showGcwConfirm destruktiv](img/widgets/showgcwconfirm-1.png "Destruktive Rückfrage: Bestätigen-Knopf in Fehlerfarbe.")
![showGcwConfirm normal](img/widgets/showgcwconfirm-2.png "Normale Ja/Nein-Frage.")

**Zweck:** Ja/Nein-Rückfrage, auch für Löschen. Nur für Entscheidungen, nie für reine Information.

**Flutter-Basis:** `AlertDialog`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter bietet dafür [`AlertDialog`](https://api.flutter.dev/flutter/material/AlertDialog-class.html) mit frei wählbaren Aktionen. `showGcwConfirm` gibt direkt ein `Future<bool>` zurück; es gibt keine Callbacks und keine freien Aktionen. Nicht durchgereicht werden Farben und Zusatzinhalt. Der Baustein ist nur für Entscheidungen da, nie für reine Information (dafür `showGcwMessage`).

**Funktionsweise und Konfiguration:** `Future<bool> showGcwConfirm({context, title, message, confirmLabel, destructive})`. Ergebnis `true` bei Bestätigung, sonst `false` (auch beim Schließen ohne Antwort); es gibt keinen Callback. `confirmLabel: null` = `commonConfirm`. `destructive: true` färbt den Bestätigen-Knopf in der Fehlerfarbe und setzt den Anfangsfokus auf „Abbrechen“.

**Farben und Formen:** Fläche `raised`, Radius 28 dp; destruktiver Knopf `error`.

**Worauf achten:** Langer Text scrollt. Bei großer Schrift stehen die Knöpfe untereinander. Titel und Nachricht werden als Dialog vorgelesen.

**Falsch und richtig:** `false` heißt „Nein“ oder „ohne Antwort geschlossen“; beides ist dasselbe, also nie als Fehler behandeln.

```dart
// WRONG: asking only to inform ("Saved!") with a confirm dialog
await showGcwConfirm(context: context, title: l10n.saved);

// RIGHT: information is a message; a confirm is for a decision
showGcwMessage(context, l10n.saved, kind: GcwMessageKind.success);
```

```dart
// destructive: true colours the confirm button with the error colour and puts
// the initial focus on "Cancel". The result is true only on confirmation.
final ok = await showGcwConfirm(
  context: context,
  title: l10n.clearHistoryTitle,
  message: l10n.clearHistoryText,
  confirmLabel: l10n.commonDelete,   // null would use "Confirm"
  destructive: true,
);
if (ok) m.clearHistory();            // no context use after the await here
```

Siehe auch: [`showGcwSheet`](44-katalog-dialoge.md#showgcwsheet) · [`showGcwMessage`](44-katalog-dialoge.md#showgcwmessage) · [`GcwButton`](45-katalog-aktionen.md#gcwbutton) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [7. Sheets](50-bildschirme.md#7-sheets)

Spezifikation: 04-ui-kit.md §6.2

## showGcwMessage

![showGcwMessage Aktion](img/widgets/showgcwmessage-1.png "Rückmeldung mit Aktion „Öffnen“.")
![showGcwMessage Fehler](img/widgets/showgcwmessage-2.png "kind: error, Farbe plus Text.")

**Zweck:** Kurze Rückmeldung (Kopiert, Fehler) als Snackbar.

**Flutter-Basis:** `SnackBar`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter zeigt Snackbars über [`ScaffoldMessenger`](https://api.flutter.dev/flutter/material/ScaffoldMessenger-class.html) und `SnackBar`. `showGcwMessage` hält höchstens eine Snackbar sichtbar (eine neue ersetzt die vorige), kürzt den Text auf 300 Zeichen und färbt nach `kind`. Nicht durchgereicht werden Farben, `behavior` und eigener Inhalt.

**Funktionsweise und Konfiguration:** `showGcwMessage(context, text, {kind, actionLabel, onAction, duration})`; `kind` ∈ `info`, `success`, `error`; `duration` Standard 4 s. Es ist höchstens eine Snackbar sichtbar, eine neue ersetzt die vorige. Der Text wird auf 300 Zeichen gekürzt. Eine Meldung mit Aktion bleibt bis zum Ablauf der Dauer bedienbar.

**Farben und Formen:** Fläche `text` (inverse), Schrift `canvas`, Radius 12 dp, mind. 48 dp hoch; `error`: Fläche `error` mit Symbol.

**Worauf achten:** Nicht mehr gemounteter `context`: keine Anzeige. Die Meldung ist `liveRegion` und wird angesagt; große Schrift lässt sie wachsen.

**Falsch und richtig:** Nach einem `await` ist der `context` unter Umständen nicht mehr gültig.

```dart
// WRONG: context used after await without a check
await m.save();
showGcwMessage(context, l10n.fileSaved(name));

// RIGHT
await m.save();
if (!context.mounted) return;
showGcwMessage(context, l10n.fileSaved(name), kind: GcwMessageKind.success);
```

```dart
// The message with an action stays operable until its duration (default 4 s) ends.
showGcwMessage(
  context,
  l10n.fileSaved(name),
  kind: GcwMessageKind.success,
  actionLabel: l10n.commonOpen,
  onAction: () => m.open(name),
  duration: const Duration(seconds: 6),
);
```

Siehe auch: [`showGcwSnack`](44-katalog-dialoge.md#showgcwsnack) · [`showGcwErrorSnack`](44-katalog-dialoge.md#showgcwerrorsnack) · [`GcwNotice`](42-katalog-ausgabe.md#gcwnotice) · Konzept: [8. Fehlerbehandlung](11-konzepte-rahmen.md#8-fehlerbehandlung) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §6.3

## showGcwSnack

![showGcwSnack](img/widgets/showgcwsnack-1.png "Info-Snackbar mit Aktion.")

**Zweck:** Kurzform von `showGcwMessage(kind: info)`.

**Flutter-Basis:** `showGcwMessage` (gleiche Datei `dialogs/gcw_message.dart`).

**Das Flutter-Widget und die Grenzen des Bausteins:** Wie bei `showGcwMessage` liegt darunter die `SnackBar` von Flutter. `showGcwSnack` ist nur die Kurzform für die Art `info` und hat deshalb keinen Parameter `kind`; für Erfolg und Fehler nimmst du `showGcwMessage` oder `showGcwErrorSnack`.

**Funktionsweise und Konfiguration:** `showGcwSnack(context, message, {actionLabel, onAction, duration})`.

**Farben und Formen:** wie `showGcwMessage`.

**Worauf achten:** Nach einem `await` `context.mounted` prüfen.

**Falsch und richtig:** Für Fehler nicht `showGcwSnack` nehmen: Er sieht aus wie eine Info.

```dart
// WRONG: an error as a neutral info
showGcwSnack(context, e.toString());

// RIGHT: the error variant, text via errorMessage()
showGcwErrorSnack(context, e);
```

```dart
// Short info message with an optional action.
showGcwSnack(
  context,
  l10n.commonCopied,
  actionLabel: l10n.commonUndo,
  onAction: m.undo,
);
```

Siehe auch: [`showGcwMessage`](44-katalog-dialoge.md#showgcwmessage) · [`showGcwErrorSnack`](44-katalog-dialoge.md#showgcwerrorsnack) · Konzept: [5. App-Zwischenablage](10-konzepte.md#5-app-zwischenablage) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §6.4

## showGcwErrorSnack

![showGcwErrorSnack](img/widgets/showgcwerrorsnack-1.png "Ausnahme als Meldung: Farbe, Text und Aktion „Details“.")

**Zweck:** Zeigt eine `AppException` als Snackbar, für Nebenaktionen (Kopieren, Teilen, Export).

**Flutter-Basis:** `showGcwMessage(kind: error)`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter kennt hier nur `SnackBar` mit frei wählbarem Text. `showGcwErrorSnack` nimmt eine `AppException` und baut Text und Aktion selbst über `errorMessage(l10n, error)`. Es gibt keinen Parameter für einen eigenen Text: Eine Ausnahme ohne Text zeigt `errorInternal`, `CancelledException` zeigt nichts.

**Funktionsweise und Konfiguration:** `showGcwErrorSnack(context, error, {onRetry})`. Text und Aktion entstehen über `errorMessage(l10n, error)`: `retry` zeigt „Erneut“ mit `onRetry`, `report` zeigt „Details“. Bei `CancelledException` erscheint nichts; eine Ausnahme ohne Text zeigt `errorInternal`.

**Farben und Formen:** Fläche `error`, Schrift weiß, Symbol zusätzlich zur Farbe.

**Worauf achten:** Nie `e.toString()` anzeigen. Feldfehler gehören als `errorText` ans Feld, Rechenfehler in `GcwResultArea`; die Snackbar ist nur für Nebenaktionen.

**Falsch und richtig:** Ein Fehler hat genau eine Anzeige: Feldfehler am Feld, Rechenfehler in `GcwResultArea`, Nebenaktion als Snackbar.

```dart
// WRONG: calculation error shown as snack AND in the result area
showGcwErrorSnack(context, m.result.errorOrNull!);

// RIGHT: only side actions (copy, share, export, save) use the snack
try { await m.export(); }
on AppException catch (e) { if (context.mounted) showGcwErrorSnack(context, e, onRetry: m.export); }
```

```dart
Future<void> exportNow(BuildContext context, CaesarModel m) async {
  try {
    await m.export();                 // throws AppIoException on failure
  } on AppException catch (e) {
    if (!context.mounted) return;     // never show anything for a gone context
    // userAction retry -> "Retry" runs onRetry; report -> "Details".
    showGcwErrorSnack(context, e, onRetry: () => exportNow(context, m));
  }
}
```

Siehe auch: [`showGcwMessage`](44-katalog-dialoge.md#showgcwmessage) · [`GcwErrorView`](42-katalog-ausgabe.md#gcwerrorview) · [`GcwResultArea`](42-katalog-ausgabe.md#gcwresultarea) · Konzept: [8. Fehlerbehandlung](11-konzepte-rahmen.md#8-fehlerbehandlung) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §6.4

## GcwMenuButton

![GcwMenuButton Handy](img/widgets/gcwmenubutton-1.png "Kompakt: Sheet mit Gruppenkarten.")
![GcwMenuButton Web](img/widgets/gcwmenubutton-2.png "Breit: Popup-Menü am Knopf.")

**Zweck:** Knopf, der ein Menü öffnet.

**Flutter-Basis:** `showGcwSheet` (kompakt) bzw. `MenuAnchor` (mittel/weit).

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter bietet [`MenuAnchor`](https://api.flutter.dev/flutter/material/MenuAnchor-class.html) und `PopupMenuButton`. `GcwMenuButton` nutzt auf kompakten Fenstern ein Sheet und ab mittel `MenuAnchor`; der Aufrufer sieht keinen Unterschied. Die Einträge sind statisch (`groups`), es gibt keinen Builder. Fehlt einem Eintrag der Grund, obwohl er deaktiviert ist, wird er nicht angezeigt.

**Funktionsweise und Konfiguration:** `groups` (`List<List<GcwMenuItem>>`, statisch, kein Builder), `tooltip` (Pflicht), `icon` (Standard `Icons.more_vert`), `title` (Sheet-Titel). `GcwMenuItem(label, icon, subtitle, onSelected, destructive, enabled, disabledReason)`. Kompakt: Sheet mit einer Karte je Gruppe (Zeilen 54 dp); mittel/weit: Popup; ab Schriftfaktor 2 ein Dialog. Eine Zeile mit `disabledReason` ist deaktiviert und zeigt den Grund als Untertitel; Einträge ohne Grund und leere Gruppen fehlen. Ohne Einträge wird der Knopf nicht gebaut.

**Farben und Formen:** Knopf 48 dp; Gruppenkarte `surface`, Radius 16 dp; `destructive` in `error`.

**Worauf achten:** Viele Einträge: das Sheet scrollt. Web: Pfeiltasten im Popup, Esc schließt.

**Falsch und richtig:** Ein deaktivierter Eintrag ohne Grund verschwindet.

```dart
// WRONG: disabled without a reason -> the entry is simply missing
GcwMenuItem(label: l10n.commonShare, enabled: false, onSelected: m.share)

// RIGHT: say why; the row is shown disabled with the reason as subtitle
GcwMenuItem(label: l10n.commonShare, enabled: false, disabledReason: l10n.shareNotAvailable)
```

```dart
// Groups are separated by a divider (web) or separate cards (sheet on phones).
GcwMenuButton(
  tooltip: l10n.commonMore,               // required: it is the semantic label
  title: l10n.commonMore,                 // sheet title on phones
  groups: [
    [
      GcwMenuItem(label: l10n.commonCopy, icon: Icons.copy, onSelected: m.copy),
      GcwMenuItem(label: l10n.commonShare, icon: Icons.share, onSelected: m.share,
          enabled: m.canShare, disabledReason: m.canShare ? null : l10n.shareMissing),
    ],
    [
      GcwMenuItem(label: l10n.commonHistoryClear, icon: Icons.delete, destructive: true, onSelected: m.clear),
    ],
  ],
)
```

Siehe auch: [`GcwToolMenu`](44-katalog-dialoge.md#gcwtoolmenu) · [`showGcwSheet`](44-katalog-dialoge.md#showgcwsheet) · [`GcwIconButton`](45-katalog-aktionen.md#gcwiconbutton) · [`GcwSection`](43-katalog-struktur.md#gcwsection) · [`Capability`](12-tool-modell.md#capability) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [7.4 Mehr](50-bildschirme.md#74-mehr)

Spezifikation: 04-ui-kit.md §6.5

## GcwClipboardSheet

![GcwClipboardSheet Einträge](img/widgets/gcwclipboardsheet-1.png "Geräteablage zuerst, dann App-Einträge mit Datum, Aufklappen und Löschen.")
![GcwClipboardSheet Web ohne Leserecht](img/widgets/gcwclipboardsheet-2.png "Web ohne Leserecht: Hinweis, App-Einträge bleiben nutzbar.")

**Zweck:** Sheet „Zwischenablage“ mit den App-Einträgen zum Einfügen.

**Flutter-Basis:** `showGcwSheet`, listenartige Zeilen, `GcwNotice`, `GcwButton`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter greift mit [`Clipboard`](https://api.flutter.dev/flutter/services/Clipboard-class.html) nur auf die Zwischenablage des Systems zu. Das Sheet zeigt zusätzlich die App-Zwischenablage (Liste früherer Kopien). Der Dienst `ClipboardService` hat keinen Flutter-Import; die Plattform steckt hinter dem `ClipboardAdapter`. Die View greift immer über den Dienst zu und nie über `Clipboard.setData`.

**Funktionsweise und Konfiguration:** Aufruf `showGcwClipboardSheet(context, {maxVisible = 20, allowDevice = true})`, Ergebnis `String?`. Der Dienst `ClipboardService` (`core/clipboard/`, ohne Flutter-Import) liefert `entries`, `copy`, `pasteFromDevice`, `remember`, `update`, `remove`, `clear`; der `ClipboardAdapter` (`platform/clipboard/`) kapselt das System. Die View holt den Dienst über `ClipboardScope.of(context)`, Tests nutzen `FakeClipboardService`.

- Kopf: Titel, „Bearbeiten…“ (schließt das Sheet, öffnet `/tool/clipboard_editor`), „Alle löschen“ (`destructive`, `closes: false`, vorher `showGcwConfirm`).
- Zeile 1: „Aus der Geräte-Zwischenablage“ (Schlüssel `gcw_clipboard_device`, 56 dp). Leere Systemablage: `showGcwSnack(commonClipboardNoText)`, Fehler: `GcwNotice.error` im Sheet.
- Einträge (56 dp, Schlüssel `gcw_clipboard_entry:<n>`): Datum und Uhrzeit, Vorschau bis 2 Zeilen, Knopf zum Aufklappen, Löschen-Knopf (je 48 dp). Antippen gibt den Text zurück und schiebt den Eintrag nach vorn, ohne die Systemablage zu ändern.
- Liste nach Zeit, höchstens `maxVisible`, dann „Mehr zeigen“ bis `max_items`. Leer: `GcwNotice.info(commonClipboardEmpty)`.
- Web ohne Leserecht (`AppIoException(IoKind.permission)`): App-Einträge plus Hinweis „Zum Einfügen aus dem Gerät Strg+V benutzen“.

Kompakt ist das Sheet `GcwSheetSize.tall`, mittel/weit ein Dialog.

**Farben und Formen:** wie `showGcwSheet`; Einträge als Gruppenkarte (`surface`, Radius 16 dp), Vorschau in Festbreitenschrift.

**Worauf achten:** `allowDevice: false` für Ausgaben, die nur kopieren. Felder mit `sensitive` und `obscureText` schreiben nie in die App-Ablage. Web-Tastatur: Pfeile bewegen, Enter fügt ein, Entf löscht. Einträge sind höchstens 20 KB groß.

**Falsch und richtig:** Direkter Zugriff auf `Clipboard` umgeht die App-Zwischenablage.

```dart
// WRONG: system clipboard only
await Clipboard.setData(ClipboardData(text: text));

// RIGHT: system AND app clipboard through the service (in tests: FakeClipboardService)
await ClipboardScope.of(context).copy(text);
```

```dart
// Result: the chosen text, or null if the sheet was closed without a choice.
// allowDevice: false removes the "From the device clipboard" row (outputs that only copy).
final text = await showGcwClipboardSheet(context, maxVisible: 20);
if (text != null) {
  field.value = text;                 // into the field; the sheet already moved the entry to the front
}

// Reading the service directly (e.g. to decide whether to show a paste hint):
final service = ClipboardScope.of(context);
final hasEntries = service.entries.isNotEmpty;
```

Siehe auch: [`GcwPasteButton`](45-katalog-aktionen.md#gcwpastebutton) · [`GcwTextInput`](41-katalog-eingabe.md#gcwtextinput) · [`showGcwSheet`](44-katalog-dialoge.md#showgcwsheet) · [`GcwNotice`](42-katalog-ausgabe.md#gcwnotice) · Konzept: [5. App-Zwischenablage](10-konzepte.md#5-app-zwischenablage), [13. Speicherschicht und Scopes](11-konzepte-rahmen.md#13-speicherschicht-repositories-und-scopes) · Bildschirm: [10. Zwischenablage](50-bildschirme.md#10-zwischenablage), [10.1 Zwischenablage-Sheet](50-bildschirme.md#101-sheet), [10.2 Zwischenablage-Editor](50-bildschirme.md#102-zwischenablage-editor)

Spezifikation: 04-ui-kit.md §6.6

## GcwToolMenu

![GcwToolMenu Handy](img/widgets/gcwtoolmenu-1.png "Sheet „Mehr“ mit vier Gruppenkarten.")
![GcwToolMenu Web](img/widgets/gcwtoolmenu-2.png "Breit: Popup; „Tab kopieren“ fehlt, weil das Tool in keinem Tab läuft.")

**Zweck:** Inhalt des „Mehr“-Menüs im Tool: Favorit, Tabs, Eingaben zurücksetzen, Hilfe, Lizenzen, tool-eigene Einträge.

**Flutter-Basis:** `GcwMenuButton`-Gruppen im `showGcwSheet`. Das Menü öffnet die `GcwActionBar`; gebaut wird es vom `ToolScaffold`, nicht von der Tool-View.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter kennt das Konzept nicht. `GcwToolMenu` ist der Inhalt des „Mehr“-Menüs und baut auf `GcwMenuButton`-Gruppen im `showGcwSheet` auf. Die View baut es nicht selbst: Es entsteht im Rahmen aus der [`ToolDefinition`](12-tool-modell.md#tooldefinition) und dem Modell. Ein Tool ergänzt nur eigene Einträge über `menuItems`.

**Funktionsweise und Konfiguration:** `GcwToolMenu(definition, model, tabId, tooltip)`. Gruppen in fester Reihenfolge, jede eine Karte:

1. Favorit („Zu Favoriten hinzufügen“ / „Aus Favoriten entfernen“).
2. „In neuem Tab öffnen“ (Untertitel „Leer“), „Tab kopieren“ (Untertitel „Mit Eingaben“), „Eingaben zurücksetzen“. Die Tab-Einträge nur bei `definition.allowTabs`; „Tab kopieren“ nur, wenn das Tool in einem Tab läuft (`tabId != null`). „Eingaben zurücksetzen“ fragt nicht nach: erst Verlaufseintrag, dann `model.reset()`, Sheet schließt, Hinweis „Eingaben zurückgesetzt“.
3. „Handbuch“ (nur bei `showHelp`; Link `https://blog.gcwizard.net/manual/<Sprache>/search/<normalisierter Titel>`, Sprache `en`, `de`, `nl`, sonst `en`) und „Lizenzen“ (nur bei nicht leeren `licenses`).
4. Tool-eigene Einträge aus `definition.menuItems` (`ToolMenuItem(label, icon, onSelected, enabled)`).

Nicht verfügbare Einträge fehlen, sie sind nicht deaktiviert; leere Gruppen fehlen. „Link kopieren“ und Teilen stehen im Teilen-Sheet, die BETA-Plakette im Tool-Kopf. Testschlüssel: `tool_menu_new_tab`, `tool_menu_copy_tab`.

**Farben und Formen:** wie `GcwMenuButton`.

**Worauf achten:** Fehler in `onSelected` zeigen `showGcwErrorSnack`. Tool-eigene Einträge gelten auch bei `CustomBody`. Die Normalisierung des Handbuchtitels liegt in reinem Dart (`core/tool/manual_link.dart`) und ist testbar.

**Falsch und richtig:** Ein tool-eigener Menüeintrag gehört in die Definition, nicht in die View.

```dart
// WRONG: extra button inside the view; missing for CustomBody tools and in the menu order
GcwButton(label: l10n.manageAlphabets, onPressed: openAlphabetEditor);

// RIGHT: declared in the definition; the frame shows it first in the tool menu
menuItems: [
  ToolMenuItem<CaesarModel>(label: (l) => l.manageAlphabets, icon: Icons.edit, onSelected: (context, m) async => openAlphabetEditor(context)),
],
```

```dart
// Group 4 of the tool menu comes from the definition. Errors thrown in onSelected
// must be AppException; the frame shows them with showGcwErrorSnack.
final caesar = ToolDefinition<CaesarModel>(
  id: 'caesar',
  category: ToolCategory.cryptography,
  texts: (l) => ToolTexts(title: l.toolCaesarTitle, description: l.toolCaesarDescription),
  createModel: CaesarModel.new,
  body: caesarBody,
  allowTabs: true,       // false removes "Open in new tab" and "Copy tab"
  showHelp: true,        // false removes "Manual"
  menuItems: [
    ToolMenuItem<CaesarModel>(
      label: (l) => l.manageAlphabets,
      icon: Icons.edit,
      enabled: (m) => m.alphabets.value.isNotEmpty,    // null would mean: always
      onSelected: (context, m) async => openAlphabetEditor(context),
    ),
  ],
);
```

Siehe auch: [`GcwMenuButton`](44-katalog-dialoge.md#gcwmenubutton) · [`GcwActionBar`](45-katalog-aktionen.md#gcwactionbar) · [`GcwToolInfoSheet`](44-katalog-dialoge.md#gcwtoolinfosheet) · [`GcwLicenseList`](46-katalog-listen.md#gcwlicenselist) · [`ToolDefinition`](12-tool-modell.md#tooldefinition) · [`ToolModel`](12-tool-modell.md#toolmodel) · Konzept: [4. Tabs nur auf Wunsch](10-konzepte.md#4-tabs-nur-auf-wunsch), [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [7.4 Mehr](50-bildschirme.md#74-mehr), [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §6.7

## GcwToolInfoSheet

![GcwToolInfoSheet Handy](img/widgets/gcwtoolinfosheet-1.png "Plakette, Beschreibung, Beispiel, Handbuch und Lizenzen.")
![GcwToolInfoSheet Web](img/widgets/gcwtoolinfosheet-2.png "Breit als Dialog; ohne `onLicenses` fehlt die Zeile „Lizenzen“.")

**Zweck:** Info zu einem Werkzeug. Geöffnet durch Tippen auf den Titel im Tool-Kopf und über „Info und Handbuch“ im Optionen-Sheet der Liste.

**Flutter-Basis:** `showGcwSheet`, Plakette, `GcwText`, `GcwCard` mit zwei Zeilen.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter hat kein Info-Sheet; `GcwToolInfoSheet` ist ein Inhalt für `showGcwSheet` mit Plakette, Beschreibung, Beispiel und zwei Zeilen („Handbuch öffnen“, „Lizenzen“). Zeilen ohne Callback fehlen. Die Texte kommen aus [`ToolTexts`](12-tool-modell.md#tooltexts) des Eintrags und nicht aus der View.

**Funktionsweise und Konfiguration:** `GcwToolInfoSheet(categoryLabel, description, example, onManual, onLicenses)` und `GcwToolInfoSheet.show(context, title:, content:)`. Reihenfolge: Plakette, Beschreibung (`text2`), Beispiel (Festbreite), Karte mit „Handbuch öffnen“ (Untertitel `commonOnline`) und „Lizenzen“. Leere Beschreibung: `commonNoDescription`. Zeilen ohne Callback entfallen. Das Beispiel wird unabhängig vom Profil gezeigt. Schlüssel: `tool_info_sheet`, `tool_info_manual`, `tool_info_licenses`.

**Farben und Formen:** Plakette `field` mit `hairline`-Rand, Beispielkasten `field`, Radius 10 dp.

**Worauf achten:** Kein Beispiel: der Block fehlt. Lange Beschreibung scrollt im Sheet. Die Plakette ist Teil der Überschrift.

**Falsch und richtig:** Titel und Beschreibung nicht an der Aufrufstelle formulieren; sie gehören zum Eintrag.

```dart
// WRONG: text written at the call site, not translated, not searchable
GcwToolInfoSheet(categoryLabel: 'Crypto', description: 'Shifts letters.');

// RIGHT: use the entry's texts (loaded without tool code)
final t = entry.texts(l10n);
GcwToolInfoSheet(categoryLabel: entry.category.label(l10n), description: t.description, example: t.example);
```

```dart
// onManual / onLicenses: a null callback hides its row.
// An empty description shows the standard "No description" text.
final t = entry.texts(l10n);
GcwToolInfoSheet.show(
  context,
  title: t.title,
  content: GcwToolInfoSheet(
    categoryLabel: entry.category.label(l10n),
    description: t.description,
    example: t.example.isEmpty ? null : t.example,    // no example: the block is missing
    onManual: entry.hasManual ? () => openManual(entry) : null,
    onLicenses: hasLicenses ? () => openLicenses(entry) : null,
  ),
);
```

Siehe auch: [`GcwToolList`](46-katalog-listen.md#gcwtoollist) · [`GcwToolMenu`](44-katalog-dialoge.md#gcwtoolmenu) · [`GcwLicenseList`](46-katalog-listen.md#gcwlicenselist) · [`showGcwSheet`](44-katalog-dialoge.md#showgcwsheet) · [`ToolEntry`](12-tool-modell.md#toolentry) · [`ToolTexts`](12-tool-modell.md#tooltexts) · Konzept: [10. Werkzeuglisten, Suche, Favoriten](11-konzepte-rahmen.md#10-werkzeuglisten-suche-favoriten), [11. Sprachen und Texte](11-konzepte-rahmen.md#11-sprachen-und-texte) · Bildschirm: [7.1 Info](50-bildschirme.md#71-info), [5.3 Optionen-Sheet](50-bildschirme.md#53-optionen-sheet-langes-drucken)

Spezifikation: 04-ui-kit.md §6.8

## GcwShareSheet

![GcwShareSheet Link](img/widgets/gcwsharesheet-1.png "Segment „Link“ mit Schalter „Eingaben mitsenden“.")
![GcwShareSheet QR-Code](img/widgets/gcwsharesheet-2.png "Segment „QR-Code“ auf heller Fläche, Eingaben aus.")

**Zweck:** Teilen eines Tool-Zustands als Link, QR-Code oder Text.

**Flutter-Basis:** `showGcwSheet`, `SegmentedButton`, `GcwSwitch`-Zeile, zwei `GcwButton`, QR-Painter in `_internal/gcw_qr_painter.dart`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter reicht Teilen nur über Pakete an das System weiter. `GcwShareSheet` baut die Oberfläche (Link, QR-Code, Text, zwei Knöpfe) und bekommt alles Nötige als Rückrufe: den Link aus [`ToolLink`](12-tool-modell.md#toollink), den Text, Kopieren und Teilen. Der Baustein kennt weder das Modell noch ein Paket. Felder mit `sensitive` oder `shareable: false` sind im Link nie enthalten; das regelt die Deklaration der Felder, nicht dieses Sheet.

**Funktionsweise und Konfiguration:** Parameter `linkOf({withInputs})`, `textOf()`, `onCopyLink`, `onShare`, `canShare`, `maxLinkLength` (8000), `initialFormat` (`qr`), `initialWithInputs` (`true`).

- Link: `https://gcwizard.net/tool/<id>?<feld>=<wert>…`, vollständig, auswählbar, in Festbreitenschrift, nie abgeschnitten. Ohne „Eingaben mitsenden“ steht kein `?…` im Link. Felder mit `sensitive` oder `shareable: false` fehlen immer.
- QR-Code: die Adresse als Code. Ist sie länger als `maxLinkLength` oder passt nicht, zeigt das Segment `commonLinkTooLongHint` und bietet den Link ohne Eingaben an.
- Text: `textOf()`, „<Eingabe> → <Ergebnis>“.
- Knöpfe: „Link kopieren“ (outlined, danach `commonLinkCopied`) und „Teilen …“ (primary). Ohne `Capability.share` ist „Teilen …“ deaktiviert und nennt den Grund; im Web nutzt es die Web-Share-API, wo vorhanden.

Schlüssel: `share_sheet`, `share_segment:<link|qr|text>`, `share_inputs_switch`, `share_copy`, `share_share`.

**Farben und Formen:** QR-Fläche immer weiß mit 10 dp Rand und Radius 16 dp (Datenfarbe, `// GCW-DATA-COLOR`), unabhängig vom Theme; Segmente und Knöpfe 48 dp.

**Worauf achten:** Keine Felder im Modell: der Schalter ist ausgeblendet. Große Schrift: Knöpfe untereinander, QR bleibt quadratisch. QR-Code mit `Semantics(image: true)` und der Adresse als Wert.

**Falsch und richtig:** Der Link darf nicht von Hand aus Feldwerten zusammengesetzt werden.

```dart
// WRONG: hand-built URL; forgets sensitive fields and encoding
linkOf: ({required withInputs}) => Uri.parse('https://gcwizard.net/tool/caesar?input=${m.input.value}')

// RIGHT: one function from the field declarations (ToolLink.encode inside)
linkOf: ({required withInputs}) => m.toLink(withInputs: withInputs)
```

```dart
// Compact: a sheet; wide: a dialog. The sheet is opened by the frame, not by the tool view.
GcwShareSheet(
  linkOf: ({required withInputs}) => m.toLink(withInputs: withInputs),  // from ToolLink.encode
  textOf: () => '${m.input.value} → ${m.output.value}',                 // "<input> -> <result>"
  onCopyLink: m.copyLink,                       // via ClipboardService
  onShare: m.shareText,                         // via ShareAdapter
  canShare: services.has(Capability.share),     // false: the share button is disabled with a reason
  maxLinkLength: 8000,                          // longer: the QR hint offers the link without inputs
  initialFormat: GcwShareFormat.qr,
  initialWithInputs: true,
)
```

Siehe auch: [`GcwActionBar`](45-katalog-aktionen.md#gcwactionbar) · [`GcwExportPanel`](42-katalog-ausgabe.md#gcwexportpanel) · [`GcwSwitch`](41-katalog-eingabe.md#gcwswitch) · [`GcwButton`](45-katalog-aktionen.md#gcwbutton) · [`ToolLink`](12-tool-modell.md#toollink) · [`Capability`](12-tool-modell.md#capability) · [`FieldMeta`](12-tool-modell.md#fieldmeta) · Konzept: [6. Teilen-Link und Deeplinks](10-konzepte.md#6-teilen-link-und-deeplinks) · Bildschirm: [7.2 Teilen](50-bildschirme.md#72-teilen), [7. Sheets](50-bildschirme.md#7-sheets)

Spezifikation: 04-ui-kit.md §6.9

## GcwHistorySheet

![GcwHistorySheet Handy](img/widgets/gcwhistorysheet-1.png "Sheet mit Einträgen und „Verlauf löschen“.")
![GcwHistorySheet Panel](img/widgets/gcwhistorysheet-2.png "Web (expanded): Seitenpanel rechts im Tool.")

**Zweck:** Verlauf eines Tools zum Zurückholen früherer Eingaben; auf dem Handy ein Sheet, im Web ein Seitenpanel.

**Flutter-Basis:** `showGcwSheet` bzw. fester Seitenbereich; Zeilen als Gruppenkarte.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter hat keine Verlaufsansicht. `GcwHistorySheet` ist ein Sheet (kompakt) bzw. ein Seitenpanel (ab `expanded`) mit einer Gruppenkarte. Ein Eintrag stellt beim Tippen die Eingaben wieder her; wie, bestimmt der Rückruf `onPick`, nicht der Baustein. Es gibt kein Bearbeiten und kein Löschen einzelner Einträge, nur „Verlauf löschen“.

**Funktionsweise und Konfiguration:** `GcwHistorySheet(entries, onClear)` und `GcwHistorySheet.panel(entries, onClear, panelTitle, onClosePanel)`. `GcwHistoryEntry(title, subtitle, onPick)`: `title` ist die erste Eingabezeile (Festbreite, fett, nach etwa 28 Zeichen Ellipse), `subtitle` Zeit plus Kurzangabe des Tools. Zeilen 54 dp mit Chevron. Antippen stellt die Eingaben wieder her, schließt das Sheet (das Panel bleibt offen) und zeigt `commonHistoryRestored`. „Verlauf löschen“ (outlined, Papierkorb) löscht ohne Rückfrage. Leer: `commonHistoryEmpty` ohne Löschknopf. Das Panel ist ab `WindowClass.expanded` ein Seitenbereich (352 dp); „Verlauf“ in der Aktionsleiste schaltet es um, der Fokus bleibt im Eingabefeld.

Schlüssel: `history_sheet`, `history_panel`, `history_entry:<n>`, `history_clear`.

**Farben und Formen:** Gruppenkarte `surface`, Radius 16 dp; Panel mit Rand `hairline`.

**Worauf achten:** Große Schrift: Zeilen wachsen, Untertitel werden nicht abgeschnitten. Panel mit `Semantics(container, label)`.

**Falsch und richtig:** Der Titel ist die erste Eingabezeile, nicht das Ergebnis.

```dart
// WRONG: result as title (can be huge, may contain data the user did not type)
GcwHistoryEntry(title: h.result, subtitle: '', onPick: () => m.restore(h))

// RIGHT: first input line as title; time and tool detail as subtitle
GcwHistoryEntry(title: h.firstLine, subtitle: h.subtitle(l10n), onPick: () => m.restore(h))
```

**Standardfall: Verlauf als Sheet**

```dart
GcwHistorySheet(
  entries: [
    for (final h in m.history)
      GcwHistoryEntry(
        title: h.firstLine,                 // monospace, ellipsis after ~28 characters
        subtitle: h.subtitle(l10n),         // time plus a short tool-specific note
        onPick: () => m.restore(h),         // restores the inputs; the sheet closes
      ),
  ],
  onClear: m.clearHistory,                  // no confirmation by design
)
```

**Sonderfall: Seitenpanel im Web (expanded)**

```dart
// From WindowClass.expanded the history is a fixed side panel (352 dp); the focus
// stays in the input field. "History" in the action bar toggles it.
GcwHistorySheet.panel(
  entries: entries,
  onClear: m.clearHistory,
  panelTitle: l10n.commonHistory,
  onClosePanel: () => setState(() => panelOpen = false),
)
```

Siehe auch: [`GcwActionBar`](45-katalog-aktionen.md#gcwactionbar) · [`showGcwSheet`](44-katalog-dialoge.md#showgcwsheet) · [`GcwListItem`](46-katalog-listen.md#gcwlistitem) · [`ToolModel`](12-tool-modell.md#toolmodel) · [`WindowClass`](12-tool-modell.md#windowclass) · Konzept: [3. Lebenszyklus und Speichern](10-konzepte.md#3-lebenszyklus-und-speichern), [4. Tabs nur auf Wunsch](10-konzepte.md#4-tabs-nur-auf-wunsch) · Bildschirm: [7.3 Verlauf](50-bildschirme.md#73-verlauf), [7. Sheets](50-bildschirme.md#7-sheets)

Spezifikation: 04-ui-kit.md §6.10
