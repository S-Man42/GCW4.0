# 42 · Katalog: Ausgabe

Die Ausgabe-Bausteine liegen in `lib/ui_kit/output/`. Sie zeigen Ergebnisse, Hinweise, Bilder, Dateien und Fehler. Jede Kopieraktion läuft über `ClipboardService.copy`, damit Text in der System- und der App-Zwischenablage landet. Fehler zeigt ein Tool nie mit `e.toString()`, sondern über `errorMessage(l10n, e)`, und nie doppelt: Feldfehler stehen am Feld, Rechenfehler in `GcwResultArea`, Fehler von Nebenaktionen als `showGcwErrorSnack`.

## GcwResult

![GcwResult kurz und lang](img/widgets/gcwresult-1.png "Oben ein kurzer Ergebnistext, unten ein langer Text, der nach maxCollapsedLines einklappt und „Alles anzeigen“ anbietet.")
![GcwResult Abschnitte](img/widgets/gcwresult-2.png "GcwResult.sections: mehrere Blöcke in einer Karte, je Block ein Kopierknopf, dazu das Menü.")
![GcwResult Alles anzeigen](img/widgets/gcwresult-3.png "„Alles anzeigen“ öffnet ein hohes Sheet mit dem vollständigen, markierbaren Text.")

**Zweck:** Der eine Ergebnisblock jedes Tools: Karte mit Titel, Inhalt, Kopierknopf und Aktionsmenü.

**Flutter-Basis:** `GcwCard`, `SelectableText` bzw. `SelectionArea`, `GcwMenuButton`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter zeigt Text mit [`Text`](https://api.flutter.dev/flutter/widgets/Text-class.html) oder markierbar mit [`SelectableText`](https://api.flutter.dev/flutter/material/SelectableText-class.html); Karte, Kopierknopf und Menü baust du selbst. `GcwResult` liefert diese Karte fertig. Nicht durchgereicht werden `style`, Farben und eigene Kopierknöpfe je Zeile: Es gibt genau einen Kopierknopf in der Kopfzeile, der Text läuft über `ClipboardService.copy` und nicht über `Clipboard.setData`.

**Funktionsweise und Konfiguration:**

| Parameter | Wirkung |
|---|---|
| `text` / `child` | Genau eines von beiden. Ein leerer Text baut keine Karte. |
| `title` | `null` zeigt „Ergebnis“ (`commonResult`), `''` unterdrückt den Titel. |
| `copyText` | Text für den Kopierknopf, Standard `text`. `''` schaltet das Kopieren ab. |
| `copyVariants` | Weitere Kopierformen („Kopieren als …“) im Menü. |
| `actions` | Zusätzliche Menüeinträge. „Teilen“ ist im Menü immer enthalten und ohne `Capability.share` deaktiviert mit Grund. |
| `maxCollapsedLines` | Standard 12, `0` = nie einklappen. Längerer Text klappt ein, „Alles anzeigen“ öffnet ein Sheet (`GcwSheetSize.tall`). |
| `monospace`, `meta`, `emptyHint`, `error` | Festbreitenschrift, Zeile unter dem Inhalt (z. B. Anzahl), Hinweis bei leerem Text, `GcwNotice(kind: error)` statt Inhalt. |
| `GcwResult.sections` | Je Abschnitt Label, Inhalt und eigener Kopierknopf. |

Der Kopierknopf (48 dp, Schlüssel `gcw_copy`) steht immer in der Kopfzeile. Ein Kopieren zeigt danach eine Snackbar mit Vorschau; scheitert es im Web wegen fehlender Rechte, erscheint `showGcwErrorSnack` und der Text bleibt markierbar. Eine `GcwTable` oder ein `GcwImageView` innerhalb des Ergebnisses zeichnet keine eigene Karte.

**Farben und Formen:** Fläche `surface`, Rand `hairline`, Radius 16 dp, Titel in `text2`.

**Worauf achten:**
- Es gibt kein Kopiersymbol je Textzeile, nur den Kopierknopf und das Menü.
- Für Fehler `GcwResultArea` nehmen, nicht `error:` direkt.
- Schrift groß: Der Titel bricht um, der Kopierknopf bleibt sichtbar.
- Web: Strg+C kopiert die Auswahl auch in die App-Zwischenablage.

**Falsch und richtig:** Ein selbst gebauter Kopierknopf umgeht die App-Zwischenablage.

```dart
// WRONG: copies to the system clipboard only; the app clipboard never sees it
IconButton(icon: const Icon(Icons.copy), onPressed: () => Clipboard.setData(ClipboardData(text: m.output)));

// RIGHT: GcwResult has the copy button; the text goes through ClipboardService.copy
GcwResult(text: m.output);
```

**Standardfall: ein Ergebnistext**

```dart
// Model: the result is computed from the fields, it is not a field
String get output => rotate(input.value, shift.value);

// View: one card with title, copy button and menu.
// title: null shows "Result", '' hides the title. An empty text builds no card.
GcwResult(
  title: l10n.commonResult,
  text: m.output,
  monospace: true,                          // fixed-width font for ciphertext
  meta: l10n.commonEntriesCount(m.count),   // line below the content
  copyVariants: [GcwCopyVariant(label: l10n.copyAsLines, text: m.lines)],  // "copy as ..." in the menu
)
```

**Sonderfall: mehrere Abschnitte und eigene Aktion**

```dart
// Several blocks in one card, each with its own copy button
GcwResult.sections(
  title: l10n.commonResult,
  sections: [
    GcwResultSection(label: l10n.plainText, text: m.plain),
    GcwResultSection(label: l10n.numbers, text: m.numbers.join(' '), copyText: m.numbers.join(',')),
    // child instead of text: e.g. a table inside the result, drawn without its own card
    GcwResultSection(label: l10n.frequencies, child: GcwTable(columns: cols, rows: m.rows)),
  ],
  actions: [GcwResultAction(icon: Icons.open_in_new, label: l10n.openInTool, onPressed: m.openInOtherTool)],
)

// Text that is too long: after maxCollapsedLines (default 12) it collapses and
// "Show all" opens a tall sheet. 0 never collapses.
GcwResult(text: m.hugeOutput, maxCollapsedLines: 0)
```

Siehe auch: [`GcwResultArea`](42-katalog-ausgabe.md#gcwresultarea) · [`GcwTable`](42-katalog-ausgabe.md#gcwtable) · [`GcwNotice`](42-katalog-ausgabe.md#gcwnotice) · [`GcwExportPanel`](42-katalog-ausgabe.md#gcwexportpanel) · [`GcwMenuButton`](44-katalog-dialoge.md#gcwmenubutton) · [`FormBody`](12-tool-modell.md#formbody) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools), [5. App-Zwischenablage](10-konzepte.md#5-app-zwischenablage), [8. Fehlerbehandlung](11-konzepte-rahmen.md#8-fehlerbehandlung) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite), [10.1 Zwischenablage-Sheet](50-bildschirme.md#101-sheet)

Spezifikation: 04-ui-kit.md §4.1

## GcwTable

![GcwTable sortiert](img/widgets/gcwtable-1.png "Nach „Wert“ absteigend sortiert; die Summenzeile bleibt unten, der Zähler zeigt „5 Einträge“.")
![GcwTable gefiltert](img/widgets/gcwtable-2.png "26 Zeilen, Filter „2“ aktiv: Zähler „9 von 26 Einträgen“, im Menü je Kopierspalte ein Eintrag.")
![GcwTable waagerecht](img/widgets/gcwtable-3.png "5 Spalten bei 360 dp und großer Schrift: Die Tabelle scrollt waagerecht, die Kopfzeile scrollt mit.")

**Zweck:** Tabellen und Wertelisten mit Kopfzeile, Sortierung, Filter, Zähler und Kopierspalten.

**Flutter-Basis:** `Table` in `GcwCard`, `GcwSearchField`, `GcwMenuButton`. Kein `DataTable`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter bietet [`Table`](https://api.flutter.dev/flutter/widgets/Table-class.html) (feste Spalten) und [`DataTable`](https://api.flutter.dev/flutter/material/DataTable-class.html) (Sortierpfeile, aber starr und mit festen Maßen). `GcwTable` baut auf `Table` auf, nicht auf `DataTable`, damit die Tabelle bei 360 dp und großer Schrift waagerecht scrollen kann. Sortierung, Filter, Zähler und Kopieren der Spalten bringt der Baustein selbst mit; durchgereicht werden weder Farben noch feste Spaltenbreiten, nur die Spaltenart (`fit` oder `flexible`).

**Funktionsweise und Konfiguration:**

| Teil | Wirkung |
|---|---|
| `GcwColumn(header, type, width, alignEnd, monospace, copy, sortable)` | Beschreibt eine Spalte. Ohne jeden `header` gibt es keine Kopfzeile und kein Sortieren. |
| `rows` | Zellen sind `String`, `num`, `Widget`, `GcwCell` oder `null`. `GcwCell(display, sortValue, copyText)` trennt Anzeige, Sortierwert und Kopiertext. |
| `type: auto` | Alle Zellen `num` ergeben Zahl (rechtsbündig, nach App-Sprache formatiert). Texte werden nie als Zahl geraten. |
| `footerRows` | Summenzeilen. Sie werden nie sortiert oder gefiltert und zählen nicht mit. |
| `filter` | `auto`: Filterfeld ab 20 Zeilen. `always`/`never` nur mit `// GCW-STYLE`-Kommentar. |
| `showCount`, `maxRows`, `copyAll`, `initialSort`, `onRowTap` | Zähler, Zeilenlimit (200, danach „Mehr anzeigen“), Tabelle kopieren, Startsortierung, Tippen auf Zeile (Index der Originalreihenfolge). |
| `GcwTable.keyValue` | Schlüssel/Wert-Paare mit optionaler Fußzeile. |

Sortieren ist möglich, wenn eine Kopfzeile und mindestens zwei Nicht-Widget-Spalten da sind. Tippen auf die Kopfzelle wechselt aufsteigend, absteigend, Ursprungsreihenfolge; ein Pfeil zeigt die Richtung. Text sortiert ohne Groß-/Kleinschreibung und Akzente, Zahlen numerisch, leere Zellen stehen zuletzt. Sortieren und Filtern wirken auf alle Zeilen. Der Zähler lautet „N Einträge“, bei Filter oder `maxRows` „M von N Einträgen“. Jede Spalte mit `copy: true` erscheint im Menü als „Spalte „…“ kopieren“. Passen die Mindestbreiten nicht (ab 3 Spalten, große Schrift, 360 dp), scrollt die Tabelle waagerecht.

**Farben und Formen:** Kopfzeile fett mit 2-dp-Linie, Spalten durch 1-dp-Haarlinie getrennt, ungerade Zeilen leicht getönt, 12 dp Spaltenabstand. Kein Merkmal beruht nur auf Farbe.

**Worauf achten:**
- Keine Treffer: Hinweis „Keine Treffer“, die Kopfzeile bleibt.
- Widget-Zellen zählen weder beim Filtern noch beim Sortieren, wenn sie keinen `sortValue` haben.
- `onRowTap` liefert immer den Index in `rows`, auch nach Sortierung und Filter.
- Der Zähler ist `liveRegion`, die Kopfzeile `Semantics(header)`.

**Falsch und richtig:** Texte als Zahl zu raten führt zu falscher Sortierung. Der Baustein erkennt Zahlen nur an `num`-Zellen.

```dart
// WRONG: numbers as strings sort as text ("10" before "9") and align left
rows: [for (final e in m.values) [e.letter, '${e.value}']]

// RIGHT: pass a num; the column is then right-aligned, formatted by app language and sorted numerically
rows: [for (final e in m.values) [e.letter, e.value]]
```

**Standardfall: Buchstabenwerte mit Summenzeile**

```dart
// Table of letter values with a sum row. The sum row is never sorted or filtered.
GcwTable(
  columns: [
    GcwColumn(header: l10n.commonLetter, copy: true),   // "Copy column" in the menu
    GcwColumn(header: l10n.commonValue),                // all cells num -> a number column
  ],
  rows: [for (final e in m.values) [e.letter, e.value]],
  footerRows: [[l10n.commonSum, m.sum]],
  initialSort: (1, false),          // by column 1, descending
  // filter: auto (default) shows a filter field from 20 rows; no parameter needed
)
```

**Sonderfall: eigene Sortierwerte, Widget-Zelle, Zeilen antippen, Schlüssel/Wert**

```dart
// GcwCell separates what is shown from what is sorted and copied.
final rows = [
  for (final h in m.hits)
    [
      GcwCell('${h.percent} %', sortValue: h.percent, copyText: '${h.percent}'),  // sort by number
      h.word,
      // A widget cell is neither filtered nor sorted unless it brings a sortValue.
      GcwCell(Icon(h.ok ? Icons.check : Icons.close), sortValue: h.ok ? 1 : 0, copyText: '${h.ok}'),
    ],
];

GcwTable(
  columns: [
    GcwColumn(header: l10n.share, alignEnd: true),
    GcwColumn(header: l10n.word, monospace: true, width: GcwColumnWidth.flexible),
    GcwColumn(header: l10n.valid, type: GcwColumnType.widget, sortable: false),
  ],
  rows: rows,
  // The index refers to `rows` in the ORIGINAL order, even after sorting and filtering.
  onRowTap: (index) => m.select(m.hits[index]),
  maxRows: 100,                      // more rows: "Show more"
)

// Simple key/value pairs with an optional footer:
GcwTable.keyValue(entries: [(l10n.length, '${m.length}'), (l10n.words, '${m.words}')])
```

Siehe auch: [`GcwResult`](42-katalog-ausgabe.md#gcwresult) · [`GcwSearchField`](46-katalog-listen.md#gcwsearchfield) · [`GcwMenuButton`](44-katalog-dialoge.md#gcwmenubutton) · [`GcwCard`](43-katalog-struktur.md#gcwcard) · [`FormBody`](12-tool-modell.md#formbody) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §4.2

## GcwText

![GcwText Rollen](img/widgets/gcwtext-1.png "Die sieben Rollen: body, description, hint, mono, bold, link, error.")
![GcwText Link](img/widgets/gcwtext-2.png "Link mit Unterstrich zusätzlich zur Farbe.")

**Zweck:** Text in festen Rollen statt eigener Stile.

**Flutter-Basis:** `Text` mit `TextTheme`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter-[`Text`](https://api.flutter.dev/flutter/widgets/Text-class.html) nimmt jeden `TextStyle` mit Farbe, Größe und Gewicht. `GcwText` kennt stattdessen sieben Rollen (`GcwTextRole`) und holt den Stil aus dem `TextTheme`. Es gibt keine Parameter `style`, `color` oder `fontSize`. Wer eine Rolle vermisst, ergänzt sie im Kit und nicht an der Aufrufstelle.

**Funktionsweise und Konfiguration:** `GcwText(text, {role, align, onTap, selectable})`. Rollen: `body` (bodyMedium), `description` und `hint` (bodySmall, Farbe `text2`), `mono` (Courier Prime), `bold`, `link` (Akzentfarbe mit Unterstrich), `error`. `onTap` wirkt nur bei `link` und öffnet die Adresse über den URL-Adapter. `selectable: true` macht den Text markierbar. `GcwText.script` zeigt Tief- und Hochstellung.

**Farben und Formen:** Nur Theme-Stile; keine Farb- oder Größenparameter.

**Worauf achten:** `align` ist ein `TextAlign`. Leerer Text ergibt `SizedBox.shrink`. Ein Fehlersymbol gibt es nur in `GcwNotice`, nicht in der Rolle `error`.

**Falsch und richtig:** Farben und Größen an der Aufrufstelle brechen das Theme und den Dunkelmodus.

```dart
// WRONG: fixed colour and size (fails the architecture test, breaks dark mode)
Text(l10n.hint, style: const TextStyle(color: Color(0xFF888888), fontSize: 12));

// RIGHT: pick a role; colour and size come from the theme
GcwText(l10n.hint, role: GcwTextRole.hint);
```

**Standardfall: Rollen**

```dart
// Body text is the default role. Roles map to TextTheme styles and theme colours.
GcwStack(children: [
  GcwText(l10n.introText),                              // body
  GcwText(l10n.fieldHint, role: GcwTextRole.hint),      // small, secondary colour
  GcwText(m.formula, role: GcwTextRole.mono, selectable: true),  // fixed width, markable
])
```

**Sonderfall: Link und Tief-/Hochstellung**

```dart
// A link: accent colour AND underline (not colour alone). onTap opens via the URL adapter.
GcwText(l10n.manualLink, role: GcwTextRole.link, onTap: () => m.openManual())

// Sub- and superscript runs, e.g. for chemical formulas
// The markup form for the runs is still open in the specification (04a).
GcwText.script(m.formulaMarkup)
```

Siehe auch: [`GcwNotice`](42-katalog-ausgabe.md#gcwnotice) · [`GcwResult`](42-katalog-ausgabe.md#gcwresult) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools), [11. Sprachen und Texte](11-konzepte-rahmen.md#11-sprachen-und-texte) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §4.3

## GcwNotice

![GcwNotice Arten](img/widgets/gcwnotice-1.png "Die fünf Arten info, warning, error, success und tip mit Farbe und Symbol.")
![GcwNotice mit Aktion](img/widgets/gcwnotice-2.png "Tipp mit Titel und Fehlerhinweis mit Aktion „Erneut versuchen“.")

**Zweck:** Hinweis-, Warn-, Fehler-, Erfolgs- und Tippbox. Der Tipp (`tip`) ist die Variante des Prototyps mit Glühbirne; einen eigenen `GcwTip` gibt es nicht.

**Flutter-Basis:** `GcwCard`, Symbol und Text.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter kennt [`MaterialBanner`](https://api.flutter.dev/flutter/material/MaterialBanner-class.html) und `SnackBar`, aber keine Hinweisbox im Inhalt. `GcwNotice` ist eine eigene Karte mit Symbol je Art. Farbe, Symbol und Rolle (`liveRegion` bei `error`) sind fest an `kind` gebunden; es gibt keinen Parameter für eine eigene Farbe oder ein eigenes Symbol.

**Funktionsweise und Konfiguration:** `GcwNotice(text, {kind, title, actions})`. `kind` ∈ `info`, `warning`, `error`, `success`, `tip`. `title` steht als fette erste Zeile, `actions` sind `GcwButton`s unter dem Text.

**Farben und Formen:** Jede Art hat Farbe und Symbol. `error` nimmt `error`, `success` den Token `success`. `tip`: Hintergrund `accent-soft`, 1-dp-Rahmen `accent-text`.

**Worauf achten:** `error` ist `liveRegion`. Bei großer Schrift bleibt das Symbol oben links, der Text bricht um, Aktionen rutschen in die nächste Zeile. Die Art wird mitgelesen („Fehler: …“).

**Falsch und richtig:** Ein Rechenfehler gehört nicht in eine eigene Fehlerbox, sondern in `GcwResultArea`.

```dart
// WRONG: error box built by hand, shown in addition to the field error
if (m.error != null) GcwNotice(kind: GcwNoticeKind.error, text: m.error.toString());

// RIGHT: GcwResultArea turns Err into the right display; text comes from errorMessage()
GcwResultArea<String>(result: m.result, builder: (v) => GcwResult(text: v));
```

**Standardfall: Tipp mit Titel**

```dart
// Five kinds: info, warning, error, success, tip. The kind is read out ("Warning: ...").
GcwNotice(
  kind: GcwNoticeKind.tip,
  title: l10n.tipTitle,
  text: l10n.tipPasteSeveral,
)
```

**Sonderfall: Hinweis mit Aktion**

```dart
// Actions are GcwButtons below the text; on large fonts they move to the next line.
GcwNotice(
  kind: GcwNoticeKind.warning,
  text: l10n.audioMissing,
  actions: [
    GcwButton(label: l10n.commonRetry, style: GcwButtonStyle.outlined, onPressed: m.reload),
  ],
)
```

Siehe auch: [`GcwErrorView`](42-katalog-ausgabe.md#gcwerrorview) · [`GcwResultArea`](42-katalog-ausgabe.md#gcwresultarea) · [`GcwButton`](45-katalog-aktionen.md#gcwbutton) · [`GcwText`](42-katalog-ausgabe.md#gcwtext) · Konzept: [8. Fehlerbehandlung](11-konzepte-rahmen.md#8-fehlerbehandlung) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §4.4

## GcwImageView

![GcwImageView Einzelbild](img/widgets/gcwimageview-1.png "Bild mit Werkzeugleiste: Speichern, Teilen, Vollbild, In Tool öffnen.")
![GcwImageView Vollbild](img/widgets/gcwimageview-2.png "Vollbild mit Zoomanzeige und Schließen.")

**Zweck:** Ein oder mehrere Bilder mit Werkzeugleiste.

**Flutter-Basis:** `Image.memory`, im Vollbild `InteractiveViewer` über `showGcwSheet(size: full)`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter zeigt Bildbytes mit [`Image.memory`](https://api.flutter.dev/flutter/widgets/Image/Image.memory.html) und erlaubt Zoomen mit [`InteractiveViewer`](https://api.flutter.dev/flutter/widgets/InteractiveViewer-class.html). `GcwImageView` ergänzt Werkzeugleiste, Galerie, Vollbild und „In Tool öffnen“. Das Bild selbst kommt nie aus einem [`ToolField`](12-tool-modell.md#toolfield): Die Bytes liegen in einem [`ToolAssetSlot`](12-tool-modell.md#toolassetslot) oder sind ein berechnetes Ergebnis. Nicht durchgereicht werden `fit`, Filter und Rahmenfarben.

**Funktionsweise und Konfiguration:** `images` (`List<GcwImage(bytes, name, extension)>`): ein Bild gibt die Einzelansicht, mehrere eine waagerechte Galerie; Antippen öffnet das Vollbild. `actions` ist ein positives Set aus `save`, `share`, `fullscreen`. `openIn` (`GcwOpenInTarget(toolId, label)`) bietet „In Tool öffnen“, eine leere Liste zeigt nichts. `maxHeightFraction` (0,4) begrenzt die Vorschauhöhe. `loadFull` liefert das Bild in voller Auflösung für Speichern und Vollbild.

**Farben und Formen:** Rahmen `hairline`, Radius 12 dp; Vollbild-Hintergrund aus `scrim`/`surface`.

**Worauf achten:** Kaputte Bilddaten ergeben `GcwNotice.error`. „Teilen“ ohne `Capability.share` ist deaktiviert mit Grund. Das Semantik-Label des Bildes kommt vom Aufrufer, Rückfall ist der Dateiname. Web: Speichern lädt über den Browser herunter, das Mausrad zoomt.

**Falsch und richtig:** `Image.memory` ohne Fehlerpfad und ohne Beschreibung für Screenreader ist keine Ausgabe.

```dart
// WRONG: crashes on corrupt bytes, no semantics, no save/share
Image.memory(m.png);

// RIGHT: corrupt data becomes a GcwNotice.error; save/share/fullscreen come with it
GcwImageView(images: [GcwImage(bytes: m.png, name: 'stage2', extension: 'png')]);
```

**Standardfall: ein berechnetes Bild**

```dart
// One image: single view with a toolbar (save, share, fullscreen).
GcwImageView(
  images: [GcwImage(bytes: m.png, name: 'stage2', extension: 'png')],
  // "Open in tool": the tool id must exist in the registry.
  openIn: [GcwOpenInTarget(toolId: 'imagecolorcorrections', label: l10n.toolColorCorrections)],
)
```

**Sonderfall: Galerie, nur Vollbild, volle Auflösung nachladen**

```dart
// Several images become a horizontal gallery. A positive Set of allowed actions
// (instead of a list of forbidden ones): here only fullscreen.
GcwImageView(
  images: [for (final f in m.frames) GcwImage(bytes: f.thumbnail, name: f.name)],
  actions: const {GcwImageAction.fullscreen},
  maxHeightFraction: 0.3,                       // preview height limit (share of the screen)
  // Saving and fullscreen use the full-resolution image, loaded only on demand:
  loadFull: () async => GcwImage(bytes: await m.renderFull(), name: 'full', extension: 'png'),
)
```

Siehe auch: [`GcwFileList`](42-katalog-ausgabe.md#gcwfilelist) · [`GcwZoomPanel`](47-katalog-medien.md#gcwzoompanel) · [`GcwFileInput`](41-katalog-eingabe.md#gcwfileinput) · [`GcwTask`](42-katalog-ausgabe.md#gcwtask) · [`GcwNotice`](42-katalog-ausgabe.md#gcwnotice) · [`ToolAssetSlot`](12-tool-modell.md#toolassetslot) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §4.5

## GcwFileList

![GcwFileList](img/widgets/gcwfilelist-1.png "Dateien aus einem Archiv: Bild als Vorschau, Audio mit Player, übrige als Zeile; Hinweis auf verborgene Daten.")

**Zweck:** Dateiliste als Ausgabe, z. B. aus einem Archiv.

**Flutter-Basis:** `GcwCard`, `GcwListItem`, `GcwImageView`, `GcwAudioPlayer`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter hat kein Widget für Dateilisten. `GcwFileList` setzt vorhandene Bausteine zusammen: Bilder als [`GcwImageView`](42-katalog-ausgabe.md#gcwimageview), Audio als [`GcwAudioPlayer`](42-katalog-ausgabe.md#gcwaudioplayer), alles andere als Zeile. Die Dateien sind [`ToolAsset`s](12-tool-modell.md#toolassetslot) mit Name (nie Pfad), MIME-Typ und Bytes; der Baustein öffnet nie selbst ein Dateisystem.

**Funktionsweise und Konfiguration:** `files` (`List<ToolAsset>`), `actions` (Set aus `save`, `open`, `share`), `showHiddenDataHint` (Standard `true`). Bilder erscheinen als `GcwImageView`, Audio als `GcwAudioPlayer`, alles andere als Zeile mit Name, Größe und Aktionen.

**Farben und Formen:** Wie `GcwCard` und `GcwListItem`.

**Worauf achten:** Leere Liste: `GcwNotice.info` mit „Keine Einträge“. Lange Dateinamen brechen um.

**Falsch und richtig:** Die erlaubten Aktionen sind ein positives Set, kein Ausblenden einzelner Knöpfe.

```dart
// WRONG: hiding single buttons with flags like hideShare / noSave (these parameters do not exist)
GcwFileList(files: m.extracted, hideShare: true);

// RIGHT: say what is allowed
GcwFileList(files: m.extracted, actions: const {GcwFileAction.save});
```

```dart
// Model: extracted files are results (list of assets), not fields
List<ToolAsset> get extracted => m.archive.entries
    .map((e) => ToolAsset(slot: 'archive', name: e.name, mime: e.mime, bytes: e.bytes))
    .toList();

// View: images show a preview, audio gets a player, everything else is a row
// with name, size and the allowed actions. An empty list shows GcwNotice.info.
GcwFileList(
  files: m.extracted,
  actions: const {GcwFileAction.save, GcwFileAction.share},
  showHiddenDataHint: true,     // notice about hidden data in the archive
)
```

Siehe auch: [`GcwImageView`](42-katalog-ausgabe.md#gcwimageview) · [`GcwAudioPlayer`](42-katalog-ausgabe.md#gcwaudioplayer) · [`GcwFileInput`](41-katalog-eingabe.md#gcwfileinput) · [`GcwListItem`](46-katalog-listen.md#gcwlistitem) · [`ToolAssetSlot`](12-tool-modell.md#toolassetslot) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §4.6

## GcwAudioPlayer

![GcwAudioPlayer](img/widgets/gcwaudioplayer-1.png "Abspielen/Pause und Positionsschieber mit Zeitangabe.")
![GcwAudioPlayer ohne Audioausgabe](img/widgets/gcwaudioplayer-2.png "Ohne Capability.audioOutput erscheint ein Hinweis statt der Bedienelemente.")

**Zweck:** Audio abspielen.

**Flutter-Basis:** `IconButton` und `Slider`; Zugriff über `platform/audio`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter bringt keinen Audioplayer mit; Pakete hängen am Betriebssystem. `GcwAudioPlayer` baut Abspielen/Pause und Positionsschieber auf [`IconButton`](https://api.flutter.dev/flutter/material/IconButton-class.html) und [`Slider`](https://api.flutter.dev/flutter/material/Slider-class.html) und spricht das Audiosystem nur über `platform/audio` an. Ohne [`Capability.audioOutput`](12-tool-modell.md#capability) zeigt er einen Hinweis statt der Bedienelemente. Lautstärke, Tempo und Wiedergabelisten gibt es nicht.

**Funktionsweise und Konfiguration:** `GcwAudioPlayer(file: ToolAsset, title)`. Abspielen/Pause und Positionsschieber. Fehlt `Capability.audioOutput`, zeigt das Widget ein `GcwNotice` mit dem Grund.

**Worauf achten:** Kein `kIsWeb`-Zweig im Widget; Unterschiede liegen im Adapter. Ende erreicht: zurück auf Position 0. Nicht abspielbar: `showGcwErrorSnack`. Play/Pause hat einen Tooltip, die Position ist `Semantics(slider)`.

**Falsch und richtig:** Eine Plattformprüfung im Widget ist verboten; die Fähigkeit entscheidet.

```dart
// WRONG: platform check in the view (forbidden in ui_kit and in tool views)
if (!kIsWeb) GcwAudioPlayer(file: m.sound);

// RIGHT: always build the player; without Capability.audioOutput it shows a notice with the reason
GcwAudioPlayer(file: m.sound, title: l10n.finalAudio);
```

```dart
// Model: the audio is a result or a loaded asset; the player needs a ToolAsset
ToolAsset get sound => ToolAsset(slot: 'sound', name: 'morse.wav', mime: 'audio/wav', bytes: renderMorse(text.value));

// View: play/pause and a position slider. At the end it returns to position 0.
// If the file cannot be played, showGcwErrorSnack tells the user why.
GcwAudioPlayer(file: m.sound, title: l10n.finalAudio)
```

Siehe auch: [`GcwFileList`](42-katalog-ausgabe.md#gcwfilelist) · [`GcwNotice`](42-katalog-ausgabe.md#gcwnotice) · [`GcwIconButton`](45-katalog-aktionen.md#gcwiconbutton) · [`Capability`](12-tool-modell.md#capability) · [`ToolAssetSlot`](12-tool-modell.md#toolassetslot) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §4.7

## GcwExportPanel

![GcwExportPanel QR](img/widgets/gcwexportpanel-1.png "QR-Modus mit Speichern und Teilen.")
![GcwExportPanel Text](img/widgets/gcwexportpanel-2.png "Text-Modus im Sheet „Exportieren“.")

**Zweck:** Text als Text oder QR-Code speichern, kopieren, teilen.

**Flutter-Basis:** `GcwChoice` (Text/QR), `CustomPainter` für den QR-Code (Paket `qr`), `GcwButton`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter erzeugt keine QR-Codes; der Baustein zeichnet sie mit einem `CustomPainter` auf Basis des Pakets `qr` und wählt Text oder QR über ein [`GcwChoice`](41-katalog-eingabe.md#gcwchoice). Speichern läuft über `FileAdapter.save`, nicht über `dart:io`. Nicht durchgereicht werden QR-Farben, Größe und Fehlerkorrektur-Stufe.

**Funktionsweise und Konfiguration:** `GcwExportPanel(text, {modes, initial, filenamePrefix})`. Die Moduswahl erscheint nur bei mehr als einem Modus. `text` speichert `.txt`, `qr` ein Bild, über `FileAdapter.save`. „Teilen“ ist ohne `Capability.share` deaktiviert mit Grund. Der Modus ist Ansichtszustand und wird nicht gespeichert.

**Farben und Formen:** Die QR-Fläche ist Datenfarbe (`// GCW-DATA-COLOR`).

**Worauf achten:** Passt der Text nicht in einen QR-Code, zeigt das Panel `GcwNotice.warning`. Sehr langer Text: nur Modus `text`. Leerer Text: „Kein Ergebnis“. Der QR-Code hat ein Semantik-Label.

**Falsch und richtig:** Der Dateiname ist nur ein Präfix, kein Pfad.

```dart
// WRONG: a path (never allowed; names are file names only)
GcwExportPanel(text: m.output, filenamePrefix: '/storage/emulated/0/caesar');

// RIGHT: just a prefix
GcwExportPanel(text: m.output, filenamePrefix: 'caesar');
```

```dart
// Model: the text to export is derived from the result
String get exportText => result.when(ok: (v) => v, err: (_) => '');

// View: with more than one mode a text/QR choice appears. "Share" is disabled with a
// reason when Capability.share is missing. An empty text shows "No result".
GcwExportPanel(
  text: m.exportText,
  modes: const {GcwExportMode.text, GcwExportMode.qr},
  initial: GcwExportMode.qr,
  filenamePrefix: 'caesar',        // file name: caesar.txt or caesar.png
)

// Very long text does not fit into a QR code: allow text only.
GcwExportPanel(text: m.longText, modes: const {GcwExportMode.text})
```

Siehe auch: [`GcwResult`](42-katalog-ausgabe.md#gcwresult) · [`GcwShareSheet`](44-katalog-dialoge.md#gcwsharesheet) · [`GcwButton`](45-katalog-aktionen.md#gcwbutton) · [`Capability`](12-tool-modell.md#capability) · Konzept: [6. Teilen-Link und Deeplinks](10-konzepte.md#6-teilen-link-und-deeplinks) · Bildschirm: [7.2 Teilen](50-bildschirme.md#72-teilen)

Spezifikation: 04-ui-kit.md §4.8

## GcwTask

![GcwTask Fortschritt](img/widgets/gcwtask-1.png "Fortschrittsbalken mit Prozentzahl und „Abbrechen“.")
![GcwTask Fehler](img/widgets/gcwtask-2.png "Fehler in run: kompakte GcwErrorView mit „Erneut versuchen“.")

**Zweck:** View-gebundene, rechenintensive Aufgabe mit Fortschritt und Abbruch, z. B. Vorschau oder Regler.

**Flutter-Basis:** `FutureBuilder`-ähnlicher Zustand, `LinearProgressIndicator`, Ausführung über `platform/compute`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter bietet [`FutureBuilder`](https://api.flutter.dev/flutter/widgets/FutureBuilder-class.html) für einmalige Futures, aber ohne Abbruch, Fortschritt oder Neustart bei geänderter Eingabe. `GcwTask` ergänzt das: Ein neuer `taskKey` bricht den laufenden Lauf ab und startet neu, `run` bekommt einen `GcwTaskContext` für Abbruch und Fortschritt. Die Rechnung läuft über `platform/compute` (Isolate bzw. im Web kooperativ), nie im UI-Thread. Zustand im Modell gehört nicht hierher, sondern in `ToolJobController` und [`GcwJobArea`](42-katalog-ausgabe.md#gcwjobarea).

**Funktionsweise und Konfiguration:** `GcwTask<T>(taskKey, run, builder, {overlay, cancelable, debounce})`. Ein neuer `taskKey` bricht den laufenden Lauf ab und startet neu; `debounce` verzögert den Start (z. B. 150 ms bei Reglern). `run` bekommt einen `GcwTaskContext` mit `isCancelled` und `progress(0..1)`. Mit `progress` ist der Balken bestimmt, sonst unbestimmt. `overlay: true` legt den Fortschritt modal über die View.

**Worauf achten:**
- Ein `AppException` aus `run` zeigt eine kompakte `GcwErrorView`; Bugs gehen an den `ErrorCenter`.
- Abbruch verwirft das Ergebnis ohne Fehler; Dispose bricht den Lauf ab.
- Läufe mit Zustand im Modell gehören in `ToolJobController` und `GcwJobArea`, nicht hierher.
- Im Web laufen Läufe kooperativ; `run` muss `isCancelled` prüfen.

**Falsch und richtig:** Ohne `taskKey` läuft die Rechnung bei jedem Neubau neu; ohne Prüfung von `isCancelled` läuft sie weiter, obwohl niemand mehr zuschaut.

```dart
// WRONG: key never changes -> the old result stays; or run ignores cancellation
GcwTask<Uint8List>(taskKey: 'preview', run: (task) async => heavy(), builder: show);

// RIGHT: the key encodes everything the result depends on; run checks isCancelled
GcwTask<Uint8List>(
  taskKey: (m.size.value, m.seed.value),
  run: (task) async {
    for (var row = 0; row < rows; row++) {
      if (task.isCancelled) return Uint8List(0);   // stop early; the result is dropped anyway
      // ...render one row...
      task.progress(row / rows);
    }
    return bytes;
  },
  builder: (context, data) => GcwImageView(images: [GcwImage(bytes: data)]),
);
```

**Standardfall: Vorschau, die auf einen Regler reagiert**

```dart
// The slider changes m.size; every new value is a new taskKey. debounce waits
// 150 ms before starting, so dragging does not start a run per pixel.
GcwTask<Uint8List>(
  taskKey: m.size.value,
  debounce: const Duration(milliseconds: 150),
  run: (task) => renderImage(m.size.value, task),
  builder: (context, bytes) => GcwImageView(images: [GcwImage(bytes: bytes)]),
)
```

**Sonderfall: Fortschritt, Overlay und Abbruch**

```dart
// With progress() the bar is determinate; without it, indeterminate.
// overlay: true covers the view modally; cancelable shows "Cancel".
GcwTask<List<Hit>>(
  taskKey: m.query.value,
  overlay: true,
  cancelable: true,
  run: (task) async {
    final hits = <Hit>[];
    for (var i = 0; i < words.length; i++) {
      if (task.isCancelled) return hits;       // cancelling drops the result without an error
      if (matches(words[i], m.query.value)) hits.add(Hit(words[i]));
      if (i % 1000 == 0) task.progress(i / words.length);
    }
    return hits;
  },
  builder: (context, hits) => GcwTable(columns: cols, rows: rowsOf(hits)),
)
// An AppException thrown in run shows a compact GcwErrorView with "Try again".
```

Siehe auch: [`GcwJobArea`](42-katalog-ausgabe.md#gcwjobarea) · [`GcwErrorView`](42-katalog-ausgabe.md#gcwerrorview) · [`GcwResultArea`](42-katalog-ausgabe.md#gcwresultarea) · [`GcwImageView`](42-katalog-ausgabe.md#gcwimageview) · Konzept: [8. Fehlerbehandlung](11-konzepte-rahmen.md#8-fehlerbehandlung) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §4.9

## GcwCoordinateOutput

![GcwCoordinateOutput](img/widgets/gcwcoordinateoutput-1.png "Ein Block je Koordinatenformat mit eigenem Kopierknopf, darunter „In Karte öffnen“.")

**Zweck:** Koordinate in den eingestellten Formaten ausgeben (Hülle; die Formate stehen in `09-tools.md §12.2`).

**Flutter-Basis:** `GcwResult.sections`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter kennt keine Koordinatenausgabe. `GcwCoordinateOutput` baut auf [`GcwResult.sections`](42-katalog-ausgabe.md#gcwresult) auf: ein Block je Format mit eigenem Kopierknopf. Die Hülle kennt keine Formatliste; sie kommt aus `coordinateFormats()` in `logic/`. Welche Formate erscheinen, entscheidet die Einstellung des Nutzers, wenn `formats` nicht gesetzt ist.

**Funktionsweise und Konfiguration:** `GcwCoordinateOutput(coordinate, {title, formats, showMapAction})`. `formats: null` nimmt die Einstellung des Nutzers. `showMapAction` zeigt „In Karte öffnen“; ohne Fähigkeit oder Route ist die Aktion deaktiviert mit Grund. Das Widget enthält keine Formatliste, sie kommt aus `coordinateFormats()` in `logic/`.

**Worauf achten:** `coordinate == null`: nichts anzeigen. Ein nicht darstellbares Format zeigt in seinem Abschnitt „Kein Ergebnis“.

**Falsch und richtig:** `formats` nur setzen, wenn das Tool wirklich eine feste Auswahl braucht; sonst überstimmt es die Nutzereinstellung.

```dart
// WRONG: hard-coded format list, the user's setting is ignored
GcwCoordinateOutput(coordinate: m.point, formats: const {'dd', 'dms', 'utm'});

// RIGHT: null = the formats the user chose in the settings
GcwCoordinateOutput(coordinate: m.point, title: l10n.commonResult);
```

```dart
// Model: the destination point as a result (null while the input is incomplete)
GcwCoordinate? get destination => result.when(ok: (v) => v, err: (_) => null);

// View: nothing is shown for null. showMapAction adds "Open in map"
// (disabled with a reason if the capability or route is missing).
GcwCoordinateOutput(
  coordinate: m.destination,
  title: l10n.commonResult,
  showMapAction: true,
)
```

Siehe auch: [`GcwCoordinateInput`](41-katalog-eingabe.md#gcwcoordinateinput) · [`GcwResult`](42-katalog-ausgabe.md#gcwresult) · [Fachwidgets: Koordinaten-Hüllen](48-katalog-fachwidgets.md#koordinaten-hullen) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools), [13. Speicherschicht und Scopes](11-konzepte-rahmen.md#13-speicherschicht-repositories-und-scopes) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §4.10

## GcwErrorView

![GcwErrorView kompakt](img/widgets/gcwerrorview-1.png "Kompakt im Ergebnisbereich, mit den Zuständen Ok, Neutral, Fehler und Läuft.")
![GcwErrorView Vollfläche](img/widgets/gcwerrorview-2.png "compact: false füllt den Bereich, z. B. wenn ein Tool nicht starten kann.")

**Zweck:** Zeigt eine `AppException` verständlich mit passenden Aktionen.

**Flutter-Basis:** `GcwCard`/`GcwNotice`, `GcwButton`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter zeigt Fehler im Debug mit dem roten `ErrorWidget`, das für Nutzer nie gedacht ist. `GcwErrorView` zeigt eine `AppException` verständlich und mit passenden Aktionen; Text und Aktionen folgen aus der Art der Ausnahme. Es gibt keinen Parameter für eigene Texte: Der Text entsteht immer über `errorMessage(l10n, e)`.

**Funktionsweise und Konfiguration:** `GcwErrorView(error, {scope, onRetry, onReset, compact})`. Die Meldung kommt aus `errorMessage(l10n, e)`. Je nach `userAction` erscheinen „Erneut versuchen“ (nur mit `onRetry`, Schlüssel `gcw_error_retry`), „Eingaben zurücksetzen“ (nur mit `onReset`) und bei `report` „Fehlerdetails kopieren“ und „Fehler melden“. „Technische Details“ sind einklappbar. `compact: true` ist die Karte im Ergebnisbereich, `false` füllt die Fläche.

**Farben und Formen:** Fehlersymbol zusätzlich zur Farbe, Rolle `error`.

**Worauf achten:** Die Karte ist `liveRegion`; Knöpfe sind mindestens 48 dp hoch und brechen bei großer Schrift um. Im Release enthalten die Details nur die Diagnose nach `07-fehler.md §10`. Fehlt eine Pflicht-Fähigkeit, zeigt der Rahmen die Vollflächenform.

**Falsch und richtig:** `e.toString()` oder `e.message` darf nie angezeigt werden.

```dart
// WRONG: raw exception text (not localised, may leak input)
Text(e.toString());

// RIGHT: GcwErrorView formats via errorMessage(l10n, e) and offers retry/reset where it fits
GcwErrorView(error: e, onRetry: m.recalculate, compact: true);
```

**Standardfall: Fehler im Ergebnisbereich**

```dart
// compact: true is a card inside the result area. Buttons appear by the exception's
// userAction: "Try again" only with onRetry, "Reset inputs" only with onReset.
GcwErrorView(
  error: e,
  scope: 'tool:caesar',       // for diagnostics
  onRetry: m.recalculate,
  compact: true,
)
```

**Sonderfall: ein Tool kann nicht starten (Vollfläche)**

```dart
// compact: false fills the whole area, e.g. when a loaded definition throws.
GcwErrorView(
  error: loadError,
  scope: 'tool:$id',
  onRetry: reload,
  onReset: model.reset,
  compact: false,
)
```

Siehe auch: [`GcwResultArea`](42-katalog-ausgabe.md#gcwresultarea) · [`GcwJobArea`](42-katalog-ausgabe.md#gcwjobarea) · [`GcwNotice`](42-katalog-ausgabe.md#gcwnotice) · [`showGcwErrorSnack`](44-katalog-dialoge.md#showgcwerrorsnack) · Konzept: [8. Fehlerbehandlung](11-konzepte-rahmen.md#8-fehlerbehandlung) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §4.11

## GcwResultArea

![GcwResultArea](img/widgets/gcwerrorview-1.png "Der Standard-Ausgabeblock: Ok zeigt das Ergebnis, empty den Platzhalter, ein Rechenfehler die kompakte Fehlerkarte.")

**Zweck:** Der Standard-Ausgabeblock jeder synchronen Berechnung. Er entscheidet anhand von `Result<T>`, was erscheint.

**Flutter-Basis:** `GcwErrorView`, `GcwNotice`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter hat dafür kein Gegenstück; üblich wäre ein `switch` über das Ergebnis in jeder View. `GcwResultArea` nimmt dir diese Fallunterscheidung ab und sorgt dafür, dass jeder Fehler genau einmal angezeigt wird. Es nimmt ein `Result<T>` aus dem Modell und einen `builder` für den Erfolg; ein eigener Fehler-Builder wird bewusst nicht durchgereicht.

**Funktionsweise und Konfiguration:** `GcwResultArea<T>(result, builder, {placeholder})`.

| `result` | Anzeige |
|---|---|
| `Ok` | `builder(value)` |
| `Err(InvalidInputException)` mit `fieldId` | nichts, der Fehler steht am Feld |
| `Err` mit `problem == empty` | `placeholder` |
| anderer `Err` | kompakte `GcwErrorView` |
| `CancelledException` | nichts |

Den Feldtext liefert `m.result.fieldError(context, m.input.id)`; stille Probleme (`empty`) ergeben `null`.

**Worauf achten:** Ein Feldfehler erscheint nur am Feld, nie zusätzlich hier. Leere Eingabe ist kein Fehler.

**Falsch und richtig:** Ein Feldfehler darf nicht zusätzlich als Fehlerkarte erscheinen.

```dart
// WRONG: field error shown under the field AND as a second card
GcwTextInput(field: m.input, label: l10n.commonInput, errorText: m.error?.toString());
if (m.error != null) GcwNotice(kind: GcwNoticeKind.error, text: m.error.toString());

// RIGHT: the text field shows field errors; GcwResultArea shows nothing for them
GcwTextInput(field: m.input, label: l10n.commonInput, errorText: m.result.fieldError(context, m.input.id));
GcwResultArea<String>(result: m.result, builder: (v) => GcwResult(text: v));
```

**Standardfall: synchrone Berechnung**

```dart
// Model: result computed from the fields; runCatching turns AppException into Err
Result<String> get result => runCatching(() => caesarShift(input.value, shift.value));

// View: Ok -> builder; Err(empty) -> placeholder; Err(field error) -> nothing here;
// other Err -> compact GcwErrorView; CancelledException -> nothing.
GcwResultArea<String>(
  result: m.result,
  placeholder: GcwText(l10n.enterText, role: GcwTextRole.hint),
  builder: (value) => GcwResult(text: value),
)
```

**Sonderfall: Ergebnis mit Tabelle und Feldfehler am Eingabefeld**

```dart
// The input shows the error that names its field; empty input gives null.
GcwTextInput(
  field: m.input,
  label: l10n.commonInput,
  errorText: m.result.fieldError(context, m.input.id),
)

// The builder may return any widget; for a table inside a result use GcwResult(child:).
GcwResultArea<List<Row>>(
  result: m.rows,
  builder: (rows) => GcwResult(
    title: l10n.commonResult,
    child: GcwTable(columns: cols, rows: [for (final r in rows) r.cells]),
  ),
)
```

Siehe auch: [`GcwResult`](42-katalog-ausgabe.md#gcwresult) · [`GcwErrorView`](42-katalog-ausgabe.md#gcwerrorview) · [`GcwJobArea`](42-katalog-ausgabe.md#gcwjobarea) · [`GcwTextInput`](41-katalog-eingabe.md#gcwtextinput) · [`showGcwErrorSnack`](44-katalog-dialoge.md#showgcwerrorsnack) · [`FormBody`](12-tool-modell.md#formbody) · Konzept: [8. Fehlerbehandlung](11-konzepte-rahmen.md#8-fehlerbehandlung), [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §4.11

## GcwJobArea

![GcwJobArea](img/widgets/gcwerrorview-1.png "Unten im Bild der Zustand „Läuft“: Fortschrittsbalken und „Abbrechen“.")

**Zweck:** Ausgabeblock für Läufe mit Zustand im Modell (`ToolJobController`), etwa lange Suchen.

**Flutter-Basis:** `LinearProgressIndicator`, `GcwErrorView`, `GcwButton`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter kennt [`FutureBuilder`](https://api.flutter.dev/flutter/widgets/FutureBuilder-class.html) für einen Lauf in der View; der Zustand dort geht mit dem Widget verloren. `GcwJobArea` zeigt dagegen den Zustand eines `ToolJobController` im Modell: Er überlebt einen Neubau der View, bricht veraltete Läufe ab (nur der neueste wirkt) und läuft über `platform/compute`. Der Baustein reicht keinen eigenen Fortschrittsbalken durch; Balken, Zähler und „Abbrechen“ sind fest.

**Funktionsweise und Konfiguration:** `GcwJobArea<O>(controller, builder, {placeholder})`: `Idle` zeigt `placeholder`, `Running` Balken, Zähler und „Abbrechen“, `Failed` eine kompakte `GcwErrorView(onRetry: controller.retry)`, `Done` ruft `builder`.

**Worauf achten:** Für Läufe, die nur zur View gehören, `GcwTask` nehmen. „Abbrechen“ hat einen Tooltip.

**Falsch und richtig:** Der Controller gehört dem Modell und muss mit ihm freigegeben werden.

```dart
// WRONG: controller created in build(); a new one with every rebuild, never disposed
final job = ToolJobController<String, List<Hit>>(runSearch);

// RIGHT: owned by the model, disposed in the model's dispose (running jobs are cancelled)
late final search = ToolJobController<String, List<Hit>>(runSearch);
@override
void dispose() {
  search.dispose();
  super.dispose();
}
```

**Standardfall: lange Suche**

```dart
// Model: the job controller holds Idle / Running / Failed / Done
late final search = ToolJobController<String, List<Hit>>(runSearch);   // task function from logic/

// View: start on a button; the area shows the state
GcwStack(children: [
  GcwButton.submit(onPressed: () => m.search.run(m.query.value)),
  GcwJobArea<List<Hit>>(
    controller: m.search,                      // Idle shows the placeholder
    placeholder: GcwText(l10n.startSearch, role: GcwTextRole.hint),
    builder: (hits) => GcwTable(columns: cols, rows: rowsOf(hits)),   // Done
  ),
])
```

**Sonderfall: Abbrechen und Wiederholen**

```dart
// Running shows a bar, a counter and "Cancel"; Failed shows a compact GcwErrorView
// with onRetry already wired to controller.retry. You can also drive the controller yourself:
GcwIconButton(icon: Icons.stop, tooltip: l10n.commonCancel, onPressed: m.search.cancel)
GcwIconButton(icon: Icons.refresh, tooltip: l10n.commonRetry, onPressed: m.search.retry)  // repeats the last input
```

Siehe auch: [`GcwTask`](42-katalog-ausgabe.md#gcwtask) · [`GcwResultArea`](42-katalog-ausgabe.md#gcwresultarea) · [`GcwErrorView`](42-katalog-ausgabe.md#gcwerrorview) · [`GcwButton`](45-katalog-aktionen.md#gcwbutton) · [`ToolModel`](12-tool-modell.md#toolmodel) · Konzept: [8. Fehlerbehandlung](11-konzepte-rahmen.md#8-fehlerbehandlung) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §4.11
