# 46 · Katalog: Listen und Navigation

Die Listenbausteine liegen in `lib/ui_kit/lists/`. Sie bauen die Werkzeugliste, die Startseite und die Tab-Übersicht. `GcwToolList` setzt die meisten anderen Bausteine dieser Seite zusammen: `GcwGroupedList`, `GcwListItem`, `GcwSearchField` und `GcwChipBar`. Sortierung, Filter und Suchtext sind Ansichtszustand (`ValueNotifier`) und werden nicht gespeichert.

## GcwListItem

![GcwListItem Neu hier](img/widgets/gcwlistitem-1.png "Profil „Neu hier“: zwei Zeilen Beschreibung, Beispiel, Stern und Fortsetzen-Pille; darunter ein Suchtreffer mit „gefunden über“.")
![GcwListItem Erfahren](img/widgets/gcwlistitem-2.png "Profil „Erfahren“: eine Zeile, kein Beispiel; die erste Zeile ist ausgewählt.")

**Zweck:** Listenzeile für ein Tool oder einen Eintrag mit Titel, Untertitel, Beispiel, Stern und Fortsetzen-Pille.

**Flutter-Basis:** Eigene Zeile (`InkWell` in einer `GcwCard`-Gruppe), der Stern ist ein `GcwIconButton`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter bietet [`ListTile`](https://api.flutter.dev/flutter/material/ListTile-class.html) mit `title`, `subtitle`, `leading` und `trailing`. `GcwListItem` ist eine eigene Zeile, weil sie mehr kann: Beispielzeile, „gefunden über“, hervorgehobener Suchtreffer, Stern und Fortsetzen-Pille als eigene Tippziele. Nicht durchgereicht werden Farben, `dense` und `shape`; Stern und Pille lösen nie das `onTap` der Zeile aus.

**Funktionsweise und Konfiguration:**

| Parameter | Wirkung |
|---|---|
| `title`, `subtitle`, `subtitleMaxLines` | Titel fett; Untertitel höchstens `subtitleMaxLines` Zeilen (2 bei „Neu hier“, 1 bei „Erfahren“, setzt der Aufrufer). Leerer Untertitel entfällt samt Zeile. |
| `example` | Einzeilige Festbreitenzeile, nur im Profil „Neu hier“. |
| `foundVia`, `highlight` | „gefunden über „Begriff““ und fett hervorgehobener Teilstring des Titels bei Suchtreffern. |
| `isFavorite`, `onFavoriteChanged` | Stern, `null` = kein Stern. |
| `resumeWhen`, `onResume` | Pille „Fortsetzen · wann“, nur mit `onResume`. |
| `onTap`, `onLongPress`, `onSecondaryTap`, `onHover`, `selected` | Ereignisse und Auswahl. |

Stern und Pille haben je 48 dp Trefferfläche und lösen nie `onTap` der Zeile aus. Langdruck und Rechtsklick melden nur das Ereignis; das Optionen-Sheet baut `GcwToolList`.

**Farben und Formen:** Hover und Fokus zeigen einen Rahmen in `accent-text`, `selected` zusätzlich 2 dp.

**Worauf achten:** Langer Titel bricht um. Bei großer Schrift rutschen Pille und Stern in eine zweite Zeile. Pille und Stern sind eigene Semantik-Knoten, nicht in der Zeile verschachtelt.

**Falsch und richtig:** Ein Stern in `trailing` eines `ListTile` löst auch das Tippen der Zeile aus und ist kein eigener Semantik-Knoten.

```dart
// WRONG: star as trailing widget of a ListTile, tap goes to both
ListTile(title: Text(e.name), trailing: IconButton(icon: const Icon(Icons.star), onPressed: () => fav(e)), onTap: () => open(e));

// RIGHT: star and pill are separate 48 dp targets that never trigger onTap
GcwListItem(title: e.name, isFavorite: isFav, onFavoriteChanged: (v) => setFav(e, v), onTap: () => open(e));
```

**Standardfall: Zeile mit Stern**

```dart
GcwListItem(
  title: e.name,
  subtitle: e.description,
  subtitleMaxLines: 2,                       // 2 for "Newcomer", 1 for "Expert"; the caller sets it
  example: e.example,                        // only shown for the "Newcomer" profile
  isFavorite: fav,                           // null = no star
  onFavoriteChanged: (v) => m.setFavorite(e, v),
  onTap: () => open(e),
)
```

**Sonderfall: Suchtreffer mit Fortsetzen-Pille und Optionen**

```dart
// A search hit: highlight and "found via"; a resume pill only with onResume.
GcwListItem(
  title: e.name,
  highlight: query,                          // bold substring of the title
  foundVia: foundVia,                        // 'found via "caesar"'
  resumeWhen: l10n.commonYesterday,          // text of the pill "Resume · yesterday"
  onResume: () => resume(e),
  onTap: () => open(e),
  onLongPress: () => showOptions(e),         // only reports the event; GcwToolList builds the sheet
  onSecondaryTap: () => showOptions(e),      // right click on the web
  selected: e.id == selectedId,
)
```

Siehe auch: [`GcwToolList`](46-katalog-listen.md#gcwtoollist) · [`GcwGroupedList`](46-katalog-listen.md#gcwgroupedlist) · [`GcwIconButton`](45-katalog-aktionen.md#gcwiconbutton) · [`GcwCard`](43-katalog-struktur.md#gcwcard) · [`ToolEntry`](12-tool-modell.md#toolentry) · Konzept: [10. Werkzeuglisten, Suche, Favoriten](11-konzepte-rahmen.md#10-werkzeuglisten-suche-favoriten) · Bildschirm: [5.1 Tools-Wurzel](50-bildschirme.md#51-tools-wurzel), [4. Suche](50-bildschirme.md#4-suche), [5.5 Favoriten](50-bildschirme.md#55-favoriten)

Spezifikation: 04-ui-kit.md §8.1

## GcwGroupedList

![GcwGroupedList Gruppen](img/widgets/gcwgroupedlist-1.png "14 Einträge (mindestens 13): eine Karte je Anfangsbuchstabe mit Kopfzeile in Akzentfarbe.")
![GcwGroupedList Buchstabenleiste](img/widgets/gcwgroupedlist-2.png "Ab 40 Einträgen zusätzlich eine Buchstabenleiste am Rand (Ausschnitt).")
![GcwGroupedList Web](img/widgets/gcwgroupedlist-3.png "Web: Gruppenkarten in bis zu drei Spalten.")

**Zweck:** Liste in Gruppen mit angehefteten Kopfzeilen und Buchstabenleiste.

**Flutter-Basis:** `CustomScrollView` mit `SliverMainAxisGroup` und angehefteten Kopfzeilen.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter liefert dafür [`CustomScrollView`](https://api.flutter.dev/flutter/widgets/CustomScrollView-class.html) mit Slivern; angeheftete Kopfzeilen sind aufwendig zu bauen. `GcwGroupedList` kapselt das. Die Liste filtert und sortiert nicht, sie bekommt fertige Einträge (`items`) und eine Funktion `groupOf`. Nicht durchgereicht werden eigene Sliver und Scroll-Physik.

**Funktionsweise und Konfiguration:** `GcwGroupedList<T>(items, groupOf, itemBuilder, {groupLabelOf, groupMinItems = 13, scrubberMinItems = 40, header, controller})`. `items` ist bereits gefiltert und sortiert; Filter und Sortierung gehören nicht in das Widget. Ab `groupMinItems` entsteht je Gruppe eine Karte, darunter nur eine Karte für alle. Die Gruppe liefert `groupOf`: bei lateinischer Schrift der erste Buchstabe ohne Akzent, bei Koreanisch der Anfangskonsonant der Silbe, sonst `#`. Ab `scrubberMinItems` erscheint rechts die Buchstabenleiste, die Gruppen bleiben zusätzlich über Überschriften-Navigation erreichbar.

**Worauf achten:** Leere Liste zeigt nichts. Lässt sich die Kopfzeile nicht anheften, laufen die Kopfzeilen mit. Gruppenköpfe sind `Semantics(header)`.

**Falsch und richtig:** Filter und Sortierung gehören nicht in die Liste.

```dart
// WRONG: passing everything and expecting the list to filter
GcwGroupedList<ToolEntry>(items: allEntries, groupOf: (e) => groupKey(e.name), itemBuilder: build);

// RIGHT: filter and sort first; the list only groups what it gets
final sorted = [...allEntries.where(matches)]..sort(byName);
GcwGroupedList<ToolEntry>(items: sorted, groupOf: (e) => groupKey(e.name), itemBuilder: build);
```

```dart
// Under groupMinItems (13) there is one card for all; from 13 one card per group.
// From scrubberMinItems (40) a letter bar appears on the right.
GcwGroupedList<ToolEntry>(
  items: sorted,                                         // already filtered and sorted
  groupOf: (e) => groupKey(e.texts(l10n).title),         // letter without accent, '#' otherwise
  groupLabelOf: (g) => g,                                // text of the group heading
  itemBuilder: (context, e) => GcwListItem(title: e.texts(l10n).title, onTap: () => open(e)),
  header: GcwSearchField(query: query, hint: l10n.commonToolListSearch),
)
```

Siehe auch: [`GcwToolList`](46-katalog-listen.md#gcwtoollist) · [`GcwListItem`](46-katalog-listen.md#gcwlistitem) · [`GcwSearchField`](46-katalog-listen.md#gcwsearchfield) · [`ToolEntry`](12-tool-modell.md#toolentry) · Konzept: [10. Werkzeuglisten, Suche, Favoriten](11-konzepte-rahmen.md#10-werkzeuglisten-suche-favoriten) · Bildschirm: [5.1 Tools-Wurzel](50-bildschirme.md#51-tools-wurzel), [5.4 Alle Tools im Web](50-bildschirme.md#54-alle-tools-im-web)

Spezifikation: 04-ui-kit.md §8.2

## GcwReorderableList

![GcwReorderableList](img/widgets/gcwreorderablelist-1.png "Karte je Block mit Griff, Titel und Auswahl Aus / Liste / Kacheln; die mittlere Karte wird gerade gezogen.")
![GcwReorderableList Pfeile](img/widgets/gcwreorderablelist-2.png "Alternative zum Ziehen: nach oben und nach unten.")

**Zweck:** Sortierbare Liste. Einziger Einsatz ist „Startseite anpassen“ im Profil „Erfahren“. Die Favoriten haben keine eigene Reihenfolge.

**Flutter-Basis:** `ReorderableListView` mit eigenen Griffen (`buildDefaultDragHandles: false`).

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter bietet [`ReorderableListView`](https://api.flutter.dev/flutter/material/ReorderableListView-class.html), dessen Standard-Ziehgriffe nur mit Touch gut funktionieren. `GcwReorderableList` setzt `buildDefaultDragHandles: false` und baut eigene Griffe mit 48 dp, Tastatur (↑/↓) und Screenreader-Aktionen. Nicht durchgereicht werden `proxyDecorator` und eigene Griffe.

**Funktionsweise und Konfiguration:** `GcwReorderableList<T>(items, keyOf, itemBuilder, onReorder, labelOf)`. Je Zeile ein eigener Griff mit 48 dp (`commonDragHandle`). Eine Zeile ist eine Karte mit Griff, Titel und `GcwChoice`. `onReorder(oldIndex, newIndex)` folgt der Material-Semantik; die Korrektur um −1 beim Nachrücken macht das Widget.

**Worauf achten:**
- Der Griff ist fokussierbar: ↑/↓ verschiebt um eine Position und sagt „Block X, Position 2 von 5“ an. Screenreader erhalten „Nach oben“ und „Nach unten“.
- Die Liste liegt mit `shrinkWrap: true` in einem `ListView` der Seite und scrollt nicht selbst.
- Bei einem Eintrag ist der Griff deaktiviert.

**Falsch und richtig:** Der Korrekturwert von `newIndex` ist schon eingerechnet.

```dart
// WRONG: subtracting 1 again (the widget already does it)
onReorder: (oldIndex, newIndex) => m.move(oldIndex, newIndex > oldIndex ? newIndex - 1 : newIndex)

// RIGHT: onReorder gets the final target index
onReorder: m.reorder   // void reorder(int oldIndex, int newIndex)
```

```dart
// Only use: "Customise home page". Every row is a card with a handle, a title and a choice.
GcwReorderableList<HomeBlock>(
  items: m.blocks,
  keyOf: (b) => ValueKey(b.id),                // stable key per item
  labelOf: (b) => b.title,                     // for "Block X, position 2 of 5" announcements
  onReorder: m.reorder,
  itemBuilder: (context, b) => BlockRow(block: b),
)
// Placed in a ListView of the page (shrinkWrap): the list does not scroll itself.
```

Siehe auch: [`GcwChoice`](41-katalog-eingabe.md#gcwchoice) · [`GcwCard`](43-katalog-struktur.md#gcwcard) · [`GcwListItem`](46-katalog-listen.md#gcwlistitem) · Konzept: [9. Profile und Startseite](11-konzepte-rahmen.md#9-profile-neu-hier-und-erfahren-und-die-startseite) · Bildschirm: [3.3 Startseite anpassen](50-bildschirme.md#33-startseite-anpassen)

Spezifikation: 04-ui-kit.md §8.3

## GcwSearchField

![GcwSearchField](img/widgets/gcwsearchfield-1.png "Leer mit Hinweistext und fokussiert mit Text und Löschen-Knopf.")
![GcwSearchField Treffer](img/widgets/gcwsearchfield-2.png "Suchtext steuert die Liste, Treffer sind hervorgehoben, darüber der Zähler.")

**Zweck:** Suchfeld mit Löschen-Knopf. Auf der Startseite ist es zugleich der Knopf zur Suchseite.

**Flutter-Basis:** `SearchBar` ohne `SearchAnchor`-Overlay.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutters [`SearchBar`](https://api.flutter.dev/flutter/material/SearchBar-class.html) kann zusammen mit `SearchAnchor` ein Vorschlags-Overlay öffnen. `GcwSearchField` nutzt nur die Leiste: Der Suchtext ist ein `ValueNotifier<String>`, kein [`ToolField`](12-tool-modell.md#toolfield), weil er reiner Ansichtszustand ist. Die Eingabe wird um 150 ms entprellt. Es gibt kein Overlay und keine Farbparameter.

**Funktionsweise und Konfiguration:** `GcwSearchField(query, hint, {autofocus, onSubmitted, readOnly, onTap})`. `query` ist ein `ValueNotifier<String>`. Die Eingabe wird um 150 ms entprellt; die Normalisierung (Groß-/Kleinschreibung, Akzente, Hangul) liegt in `core/`. Esc leert das Feld, ↓ springt in die Trefferliste (Web). `readOnly: true` zeigt keine Tastatur, das ganze Feld ist ein Tippziel und ruft `onTap`.

**Farben und Formen:** Pillenform, Füllung `field`, fokussiert 2 dp `accent-text`. Auf breiten Fenstern zentriert in der Titelzeile, kompakt unter der Kopfzeile.

**Worauf achten:** Das Feld folgt den Zwischenablageregeln der Textfelder. Das Label ist der Hinweistext; Löschen hat einen Tooltip.

**Falsch und richtig:** Der Suchtext gehört nicht in ein Modellfeld; er würde in Verlauf und Link landen.

```dart
// WRONG: search text as a model field
late final ToolField<String> filter = text('filter');

// RIGHT: view state, owned by the page and disposed with it
final query = ValueNotifier<String>('');
GcwSearchField(query: query, hint: l10n.commonToolListSearch);
```

**Standardfall: Liste filtern**

```dart
// The list listens to the notifier; the field only writes to it.
final query = ValueNotifier<String>('');

GcwSearchField(query: query, hint: l10n.commonToolListSearch)

ValueListenableBuilder<String>(
  valueListenable: query,
  builder: (context, q, _) => GcwToolList(entries: filterBy(q), /* ... */),
)
```

**Sonderfall: Feld als Knopf zur Suchseite**

```dart
// readOnly: no keyboard, the whole field is one tap target that calls onTap.
// Used on the home page; the real search runs on the search page.
GcwSearchField(
  query: unusedQuery,             // a ValueNotifier<String> the page owns; unused when readOnly
  hint: l10n.commonToolListSearch,
  readOnly: true,
  onTap: () => context.go('/search'),
)
```

Siehe auch: [`GcwToolList`](46-katalog-listen.md#gcwtoollist) · [`GcwTextInput`](41-katalog-eingabe.md#gcwtextinput) · [`GcwChipBar`](46-katalog-listen.md#gcwchipbar) · Konzept: [10. Werkzeuglisten, Suche, Favoriten](11-konzepte-rahmen.md#10-werkzeuglisten-suche-favoriten) · Bildschirm: [4. Suche](50-bildschirme.md#4-suche), [3. Startseite](50-bildschirme.md#3-startseite)

Spezifikation: 04-ui-kit.md §8.4

## GcwChipBar

![GcwChipBar](img/widgets/gcwchipbar-1.png "Filter Alle | ★ Favoriten; der Chip ist 36 dp hoch, die Trefferfläche 48 dp.")
![GcwChipBar mehrere](img/widgets/gcwchipbar-2.png "Mehrere Reiter; die Auswahl ist zusätzlich fett, nicht nur farbig.")

**Zweck:** Chipleiste für einen Ansichtsfilter.

**Flutter-Basis:** `ChoiceChip` im `Wrap`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter bietet [`ChoiceChip`](https://api.flutter.dev/flutter/material/ChoiceChip-class.html) in einem `Wrap`. `GcwChipBar` fasst das zu einer Leiste zusammen, deren Auswahl ein `ValueNotifier<T>` ist (Ansichtszustand, nicht gespeichert). Für Eingaben, die ein Tool speichern soll, ist `GcwChoice` zuständig, nicht diese Leiste.

**Funktionsweise und Konfiguration:** `GcwChipBar<T>(selected, values, labelOf, {iconOf})`. `selected` ist ein `ValueNotifier<T>`; genau ein Chip ist gewählt. Die Leiste bricht um und scrollt nicht.

**Worauf achten:** Bei nur einem Wert wird die Leiste nicht gebaut. Die Auswahl zeigt Häkchen oder Fettschrift zusätzlich zur Farbe. Semantik: `selected` und `inMutuallyExclusiveGroup`.

**Falsch und richtig:** Eine Leiste für eine Tool-Eingabe ist ein Fehlgriff; die Eingabe wäre nicht gespeichert.

```dart
// WRONG: a chip bar for a tool setting; it is lost on reload and not in links
GcwChipBar<Mode>(selected: ValueNotifier(Mode.fast), values: Mode.values, labelOf: modeLabel);

// RIGHT: tool inputs are GcwChoice bound to a ChoiceField
GcwChoice.enumField(field: m.mode, label: l10n.commonMode, labelOf: modeLabel);
```

```dart
// selected is a ValueNotifier<T>; exactly one chip is selected.
// With only one value the bar is not built. The bar wraps, it does not scroll.
final filter = ValueNotifier<GcwToolListFilter>(GcwToolListFilter.all);

GcwChipBar<GcwToolListFilter>(
  selected: filter,
  values: GcwToolListFilter.values,
  labelOf: (f) => f == GcwToolListFilter.all ? l10n.commonAll : l10n.commonFavorites,
  iconOf: (f) => f == GcwToolListFilter.favorites ? Icons.star : null,
)
```

Siehe auch: [`GcwToolList`](46-katalog-listen.md#gcwtoollist) · [`GcwChoice`](41-katalog-eingabe.md#gcwchoice) · [`GcwSearchField`](46-katalog-listen.md#gcwsearchfield) · Konzept: [10. Werkzeuglisten, Suche, Favoriten](11-konzepte-rahmen.md#10-werkzeuglisten-suche-favoriten) · Bildschirm: [5.1 Tools-Wurzel](50-bildschirme.md#51-tools-wurzel), [5.5 Favoriten](50-bildschirme.md#55-favoriten)

Spezifikation: 04-ui-kit.md §8.5

## GcwSessionCard

![GcwSessionCard Raster](img/widgets/gcwsessioncard-1.png "Tab-Karten mit Titel und ✕, Eingabe, Ergebnisvorschau und „Kopie“; dazu die Karte „Neuer Tab“.")
![GcwSessionCard aktuell](img/widgets/gcwsessioncard-2.png "Der aktuelle Tab hat einen 2-dp-Akzentrahmen.")

**Zweck:** Tab-Karte mit Titel, Vorschau der Eingabe und des Ergebnisses.

**Flutter-Basis:** `GcwCard`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter hat keine Tab-Karte; `GcwSessionCard` baut auf `GcwCard` auf. Der Tab-Inhalt kommt als zwei Zeilen Vorschau, nicht als Widget: Zeile 1 die Eingabe, Zeile 2 das Ergebnis. Die Testschlüssel `tab_card:<tabId>`, `tab_close:<tabId>` und `tab_copy:<tabId>` setzt die Karte selbst; du übergibst nur die `tabId`.

**Funktionsweise und Konfiguration:** `GcwSessionCard(tabId, title, previewLines, onTap, onClose, {onCopy, current})`. Zeile 1 der Vorschau ist die Eingabe („Leer“, wenn leer), Zeile 2 die Ergebnisvorschau in Festbreite, etwa 40 Zeichen; ohne Ergebnis steht „–“. „Kopie“ erscheint nur mit `onCopy`. Ein Tab verschwindet nur durch Schließen. Die Testschlüssel `tab_card:<tabId>`, `tab_close:<tabId>`, `tab_copy:<tabId>` setzt die Karte selbst.

**Farben und Formen:** Das Raster hat kompakt 2 Spalten, ab mittel so viele, wie bei 240 dp Mindestbreite passen. Die Karte „Neuer Tab“ hat ein Plus-Symbol und Haarlinienrahmen.

**Worauf achten:** Schließen löst `onClose`, nie `onTap`. Bei großer Schrift fällt das Raster auf eine Spalte. Tests suchen über die Schlüssel, nie über Text.

**Falsch und richtig:** Tests suchen die Karte über den Schlüssel, nicht über Text.

```dart
// WRONG: finds the card by its (translated, changing) text
expect(find.text('caesar'), findsOneWidget);

// RIGHT: stable key set by the card
expect(find.byKey(const ValueKey('tab_card:t1')), findsOneWidget);
```

```dart
// previewLines: line 1 = input ("Empty" if empty), line 2 = result preview (monospace, ~40 characters)
GcwSessionCard(
  tabId: t.id,
  title: t.title,
  previewLines: [t.input, t.resultPreview],
  current: t.id == m.currentId,               // 2 dp accent border
  onTap: () => m.focus(t),
  onClose: () => m.close(t),                  // never triggers onTap
  onCopy: m.canCopy(t) ? () => m.copyTab(t) : null,   // "Copy" only when set
)
```

Siehe auch: [`GcwCard`](43-katalog-struktur.md#gcwcard) · [`GcwActionBar`](45-katalog-aktionen.md#gcwactionbar) · [`GcwTile`](46-katalog-listen.md#gcwtile) · [`ToolModel`](12-tool-modell.md#toolmodel) · Konzept: [4. Tabs nur auf Wunsch](10-konzepte.md#4-tabs-nur-auf-wunsch) · Bildschirm: [8.1 Tabs-Seite](50-bildschirme.md#81-tabs-seite)

Spezifikation: 04-ui-kit.md §8.6

## GcwLicenseList

![GcwLicenseList](img/widgets/gcwlicenselist-1.png "Eine Karte je Quelle mit Typ-Symbol, Titel, Autor und Link.")
![GcwLicenseList Schriftart](img/widgets/gcwlicenselist-2.png "Schriftart-Quelle mit aufklappbarer Genehmigung.")

**Zweck:** Quellen und Lizenzen eines Tools („Namensnennung“).

**Flutter-Basis:** `GcwCard` je Eintrag, `GcwText(role: link)`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter hat mit `showLicensePage` eine Seite für Paketlizenzen; sie passt nicht zu den Quellen eines Rätseltools (Artikel, Bücher, Schriften). `GcwLicenseList` zeigt die Quellen einer [`ToolDefinition`](12-tool-modell.md#tooldefinition) als Karten. Das Widget kennt die elf Typen nicht, sondern liest nur `ToolLicense.fields()` (Label, Wert, optionale URL). Die Daten sind Eigennamen und URLs im Code, keine ARB-Texte.

**Funktionsweise und Konfiguration:** `GcwLicenseList(licenses, {onOpenUrl})`. Es gibt elf Quellentypen. Das Widget liest die Daten nur über `ToolLicense.fields()` (Liste aus Label, Wert, optionaler URL) und kennt die Untertypen nicht. Felder, die ein Typ nicht hat, fehlen. Die URL ist antippbar mit Unterstrich, Genehmigung und Lizenztext sind aufklappbar. Reihenfolge wie deklariert.

**Worauf achten:** Eine leere Liste wird nicht gebaut. Lange URLs brechen um. Die URL ist `Semantics(link: true)`.

**Typischer Fehler:** Quellen nicht als Freitext in die Beschreibung schreiben; sie gehören in `licenses` der Definition, damit sie strukturiert und mit Link erscheinen.

```dart
// The list is built from the definition's licenses (11 source types, see 09-tools.md).
await showGcwSheet<void>(
  context: context,
  title: l10n.commonLicenses,
  size: GcwSheetSize.tall,
  builder: (context, sheet) => GcwLicenseList(
    licenses: definition.licenses,         // empty list: the widget is not built
    onOpenUrl: null,                       // null = default URL adapter
  ),
);
```

Siehe auch: [`GcwToolInfoSheet`](44-katalog-dialoge.md#gcwtoolinfosheet) · [`GcwToolMenu`](44-katalog-dialoge.md#gcwtoolmenu) · [`GcwText`](42-katalog-ausgabe.md#gcwtext) · [`GcwCard`](43-katalog-struktur.md#gcwcard) · [`ToolDefinition`](12-tool-modell.md#tooldefinition) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [7.1 Info](50-bildschirme.md#71-info), [7.4 Mehr](50-bildschirme.md#74-mehr)

Spezifikation: 04-ui-kit.md §8.7

## GcwToolList

![GcwToolList A–Z](img/widgets/gcwtoollist-1.png "A–Z: Suche, Chips, Sortierung, Zähler und Gruppenkarten je Buchstabe.")
![GcwToolList Zuletzt](img/widgets/gcwtoollist-4.png "Sortierung „Zuletzt“: eine Karte, zuletzt Benutzte zuerst mit Fortsetzen-Pillen, nie Benutzte am Ende in A–Z.")
![GcwToolList Web](img/widgets/gcwtoollist-2.png "Web: A–Z-Leiste oben und Detailpanel für den überfahrenen Eintrag.")
![GcwToolList Optionen](img/widgets/gcwtoollist-3.png "Optionen-Sheet (Langdruck, Rechtsklick) mit zwei Gruppenkarten.")

**Zweck:** Die eine Werkzeugliste. Dieselbe Komponente zeigt „Alle Tools (A–Z)“, eine Kategorie, Auswahlgruppen, Symboltabellen, Favoriten und Suchtreffer; nur die übergebenen Einträge unterscheiden sich.

**Flutter-Basis:** `GcwGroupedList`, `GcwListItem`, `GcwSearchField`, `GcwChipBar`, `SegmentedButton`, `showGcwSheet`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter hat nur [`ListView`](https://api.flutter.dev/flutter/widgets/ListView-class.html). `GcwToolList` setzt `GcwGroupedList`, `GcwListItem`, `GcwSearchField` und `GcwChipBar` zu der einen Werkzeugliste zusammen. Sie bekommt [`ToolEntry`s](12-tool-modell.md#toolentry), nicht [`ToolDefinition`s](12-tool-modell.md#tooldefinition): Titel, Beschreibung und Beispiel stammen aus `entry.texts(l)`, und die Liste lädt nie Tool-Code (siehe [Lazy-Loading](10-konzepte.md#7-lazy-loading)). Nicht durchgereicht werden eigene Zeilen und Sortierungen; neue Ansichten sind andere `entries`, nicht andere Komponenten.

**Funktionsweise und Konfiguration:**

| Teil | Wirkung |
|---|---|
| `entries`, `status`, `profile` | Einträge (Bereich schon angewandt, nicht sortiert), Stand je Tool (Favorit, Fortsetzen, Nutzungszähler, letzte Nutzung), Profil „Neu hier“ oder „Erfahren“. |
| `onOpen`, `onResume`, `onOpenInNewTab`, `onFavorite`, `onInfo` | Rückrufe. `onInfo: null` blendet „Info und Handbuch“ aus. |
| `sort`, `filter`, `query` | Notifier für Sortierung, Filter (Alle / ★ Favoriten) und Suchtext. |
| `showFilterChips`, `fixedOrder`, `detailPanel` | Chips aus (Favoritenliste), feste Relevanzreihenfolge (Suchseite), Web-Detailpanel. |
| `searchMinItems` 13, `groupMinItems` 13, `scrubberMinItems` 40 | Schwellen. |
| `glyphOf` | Setzt ein Zeichen je Eintrag; dann gibt es den Umschalter Liste/Raster (Symboltabellen). |

Regeln der Anzeige:
- **Schwellen:** Suchfeld, Chips und Sortierung erscheinen erst ab 13 Einträgen der ungefilterten Liste, darunter nur A–Z. Gruppenkarten gibt es nur bei A–Z und ab 13 Einträgen. Die Buchstabenleiste am Rand erscheint auf dem Handy ab 40 Einträgen; im Web steht die A–Z-Leiste oben, Buchstaben ohne Einträge sind gedimmt.
- **Sortierung:** „A–Z“ nach Anzeigename (sprachbewusst), „Häufig“ nach Nutzungszähler absteigend, bei Gleichstand A–Z, „Zuletzt“ nach letzter Nutzung absteigend, nie Benutzte am Ende in A–Z.
- **Zähler:** „N Einträge“, bei Filter oder Suche „M von N Einträgen“.
- **Zeile:** Beschreibung 2 Zeilen bei „Neu hier“, 1 bei „Erfahren“; Beispiel nur bei „Neu hier“; „gefunden über …“ bei Suchtreffern.
- **Tippen:** Zeile öffnet ein leeres Tool ohne Tab, die Pille setzt fort (`?_resume=1`), der Stern schaltet den Favoriten und zeigt eine Meldung.
- **Optionen-Sheet:** Gruppe 1 „Fortsetzen“ (nur mit Stand), „Leer öffnen“, „In neuem Tab öffnen“; Gruppe 2 Favorit, „Info und Handbuch“. Nach „Favorit“ bleibt das Sheet offen, alle anderen Einträge schließen es.
- **Detailpanel:** 22 em breit, nur bei `WindowClass.expanded`, nicht bei Raster oder weniger als 13 Einträgen; ohne Maus folgt es dem Tastaturfokus.

**Worauf achten:**
- Titel, Beschreibung und Beispiel kommen aus `entry.texts(l)`; die Liste lädt keinen Tool-Code.
- Es gibt kein Umsortieren per Ziehen, auch nicht bei Favoriten.
- Sehr lange Listen (über 1 000 Einträge) bauen nur sichtbare Zeilen.
- Testschlüssel wie `tool_row:<id>`, `resume_pill:<id>`, `tool_list_sort:<recent>` sind in der Spezifikation festgelegt.
- Eine leere Liste zeigt `emptyText` in einer gestrichelten Karte.

**Falsch und richtig:** Die Liste nicht selbst filtern und sortieren: Bereich und Suchtext gehören den Notifiern.

```dart
// WRONG: sorting the entries yourself and rebuilding GcwToolList for each tap
GcwToolList(entries: entries..sort(byUsage), /* ... */);

// RIGHT: pass the scope-reduced entries; sort/filter/query are notifiers owned by the page
GcwToolList(entries: m.entriesInScope, sort: m.sort, filter: m.filter, query: m.query, /* ... */);
```

**Standardfall: alle Tools**

```dart
// entries: scope already applied (e.g. one category), NOT sorted.
// status: favourites, resume state, usage counters, last use per tool id.
GcwToolList(
  entries: m.entriesInScope,
  status: GcwToolListStatus(
    isFavorite: m.isFavorite,
    resume: (id) => m.hasState(id) ? GcwResume(when: m.whenOf(id), preview: m.previewOf(id)) : null,
    usageCount: m.usageOf,
    lastUsedAt: m.lastUsedOf,
  ),
  profile: m.profile,                       // newcomer | expert
  onOpen: m.open,                           // empty tool, no tab
  onResume: m.resume,                       // ?_resume=1
  onOpenInNewTab: m.openInNewTab,
  onFavorite: m.setFavorite,
  onInfo: m.showInfo,                       // null hides "Info and manual"
)
```

**Sonderfall: Favoriten und Symboltabellen**

```dart
// Favourites: no filter chips (the list is the filter); the user's own order is not
// offered, there is no reordering by dragging.
GcwToolList(
  entries: m.favoriteEntries,
  status: status, profile: profile,
  onOpen: m.open, onResume: m.resume, onOpenInNewTab: m.openInNewTab, onFavorite: m.setFavorite,
  showFilterChips: false,
  emptyText: l10n.commonFavoritesEmpty,      // shown in a dashed card when empty
)

// Search results: fixed relevance order, "found via ..." per hit, query highlighted.
GcwToolList(
  entries: m.hits, status: status, profile: profile,
  onOpen: m.open, onResume: m.resume, onOpenInNewTab: m.openInNewTab, onFavorite: m.setFavorite,
  fixedOrder: true,
  query: m.query,
  foundViaOf: m.foundVia,
  highlight: m.query.value,
)

// Symbol tables: glyphOf adds the list/grid switch.
GcwToolList(entries: m.symbolEntries, /* ... */ glyphOf: (e) => m.glyph(e), detailPanel: false)
```

Siehe auch: [`GcwListItem`](46-katalog-listen.md#gcwlistitem) · [`GcwGroupedList`](46-katalog-listen.md#gcwgroupedlist) · [`GcwSearchField`](46-katalog-listen.md#gcwsearchfield) · [`GcwChipBar`](46-katalog-listen.md#gcwchipbar) · [`GcwTile`](46-katalog-listen.md#gcwtile) · [`ToolEntry`](12-tool-modell.md#toolentry) · [`ToolRegistry`](12-tool-modell.md#toolregistry) · Konzept: [10. Werkzeuglisten, Suche, Favoriten](11-konzepte-rahmen.md#10-werkzeuglisten-suche-favoriten), [9. Profile und Startseite](11-konzepte-rahmen.md#9-profile-neu-hier-und-erfahren-und-die-startseite), [12. Registry, Familien, Gruppen](11-konzepte-rahmen.md#12-registry-familien-gruppen-symboltabellen) · Bildschirm: [5. Werkzeuglisten](50-bildschirme.md#5-werkzeuglisten), [5.1 Tools-Wurzel](50-bildschirme.md#51-tools-wurzel), [5.4 Alle Tools im Web](50-bildschirme.md#54-alle-tools-im-web), [5.3 Optionen-Sheet](50-bildschirme.md#53-optionen-sheet-langes-drucken), [5.5 Favoriten](50-bildschirme.md#55-favoriten), [5.6 Symboltabellen](50-bildschirme.md#56-symboltabellen), [4. Suche](50-bildschirme.md#4-suche)

Spezifikation: 04-ui-kit.md §8.8

## GcwTile

![GcwTile](img/widgets/gcwtile-1.png "Kachel mit Symbol in Akzentfarbe, umbrechendem Titel und optionalem Untertitel.")
![GcwTile Zähler](img/widgets/gcwtile-2.png "Untertitel als Nutzungszähler oder „Fortsetzen“.")

**Zweck:** Kachel für Kategorien, Absichten und die Kachelansicht der Startseite.

**Flutter-Basis:** `Card` mit `InkWell`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter bietet [`Card`](https://api.flutter.dev/flutter/material/Card-class.html) und [`InkWell`](https://api.flutter.dev/flutter/material/InkWell-class.html). `GcwTile` ist eine Kachel mit Symbol, umbrechendem Titel und optionalem Untertitel, deren Breite das Raster bestimmt (`GcwTileGrid`), nie die Kachel selbst. Nicht durchgereicht werden Farben, Höhen und Ellipsen: Titel wird nie abgeschnitten.

**Funktionsweise und Konfiguration:** `GcwTile(icon, title, {subtitle, onTap, onLongPress, onSecondaryTap})`. Mindesthöhe 86 dp, wächst mit der Schrift; Titel und Untertitel brechen um (keine Ellipse). Die ganze Kachel ist Tippziel, Hover und Fokus zeigen einen Rahmen in `accent-text`. Die Breite bestimmt das Raster, nie die Kachel. Den Schlüssel `tile:<id>` setzt der Aufrufer.

**Worauf achten:** Semantik-Label „Titel, Untertitel“.

**Falsch und richtig:** Der Schlüssel der Kachel setzt der Aufrufer.

```dart
// WRONG: tests cannot find the tile without a key
GcwTile(icon: c.icon, title: c.name, onTap: () => open(c))

// RIGHT: key with the id, e.g. tile:cryptography
GcwTile(key: ValueKey('tile:${c.id}'), icon: c.icon, title: c.name, onTap: () => open(c))
```

```dart
GcwTile(
  key: ValueKey('tile:${c.id}'),
  icon: Icons.lock,
  title: c.name,                                    // wraps, no ellipsis
  subtitle: l10n.commonToolsCount(c.count),         // e.g. "12 tools"
  onTap: () => open(c),
  onLongPress: () => showOptions(c),
  onSecondaryTap: () => showOptions(c),
)
```

Siehe auch: [`GcwTileGrid`](46-katalog-listen.md#gcwtilegrid) · [`GcwIntentRow`](46-katalog-listen.md#gcwintentrow) · [`GcwCard`](43-katalog-struktur.md#gcwcard) · [`GcwToolList`](46-katalog-listen.md#gcwtoollist) · Konzept: [10. Werkzeuglisten, Suche, Favoriten](11-konzepte-rahmen.md#10-werkzeuglisten-suche-favoriten) · Bildschirm: [5.1 Tools-Wurzel](50-bildschirme.md#51-tools-wurzel), [3. Startseite](50-bildschirme.md#3-startseite)

Spezifikation: 04-ui-kit.md §8.9

## GcwTileGrid

![GcwTileGrid kompakt](img/widgets/gcwtilegrid-1.png "Unter 600 dp: compactColumns = 2.")
![GcwTileGrid breit](img/widgets/gcwtilegrid-2.png "Ab 600 dp: so viele Spalten, wie bei minTileWidth passen.")

**Zweck:** Raster für `GcwTile` und `GcwIntentRow`.

**Flutter-Basis:** `LayoutBuilder` und `Wrap`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter bietet [`GridView`](https://api.flutter.dev/flutter/widgets/GridView-class.html) mit festem Seitenverhältnis (`childAspectRatio`), das bei großer Schrift Text abschneidet. `GcwTileGrid` ist ein `Wrap` in einem `LayoutBuilder` und kennt kein festes Seitenverhältnis: Die Zeilenhöhe wächst mit dem Inhalt.

**Funktionsweise und Konfiguration:** `GcwTileGrid(children, {compactColumns = 2, minTileWidth = 176, maxColumns})`. Unter 600 dp gelten `compactColumns` Spalten, ab 600 dp so viele, wie bei `minTileWidth` passen, höchstens `maxColumns`. Die Zeilenhöhe wächst mit dem Inhalt, es gibt kein festes Seitenverhältnis.

**Worauf achten:** Eine ungerade Kachelzahl lässt die letzte Zeile linksbündig. Bei großer Schrift genügt eine Spalte, wenn `minTileWidth` mal Skalierung nicht passt.

**Falsch und richtig:** Ein `GridView` mit festem Seitenverhältnis schneidet Text bei großer Schrift ab.

```dart
// WRONG: fixed aspect ratio
GridView.count(crossAxisCount: 2, childAspectRatio: 1.4, children: tiles);

// RIGHT: columns by width; the height follows the content
GcwTileGrid(children: tiles);
```

```dart
// Below 600 dp: compactColumns (2) columns. From 600 dp: as many columns as fit
// minTileWidth (176 dp, scaled with the text size), at most maxColumns.
GcwTileGrid(
  compactColumns: 2,
  minTileWidth: 176,
  maxColumns: 4,
  children: [for (final c in categories) GcwTile(icon: c.icon, title: c.name)],
)
```

Siehe auch: [`GcwTile`](46-katalog-listen.md#gcwtile) · [`GcwIntentRow`](46-katalog-listen.md#gcwintentrow) · [`GcwFieldRow`](43-katalog-struktur.md#gcwfieldrow) · [`WindowClass`](12-tool-modell.md#windowclass) · Konzept: [10. Werkzeuglisten, Suche, Favoriten](11-konzepte-rahmen.md#10-werkzeuglisten-suche-favoriten) · Bildschirm: [5.1 Tools-Wurzel](50-bildschirme.md#51-tools-wurzel), [3. Startseite](50-bildschirme.md#3-startseite)

Spezifikation: 04-ui-kit.md §8.9

## GcwIntentRow

![GcwIntentRow](img/widgets/gcwintentrow-1.png "„Was möchtest du lösen?“ mit hervorgehobener letzter Zeile.")
![GcwIntentRow breit](img/widgets/gcwintentrow-2.png "Breit: zwei Spalten.")

**Zweck:** Absichtszeile mit Symbolfläche, Titel, Untertitel und Chevron.

**Flutter-Basis:** `Card` mit `InkWell`. Das Raster ist `GcwTileGrid(compactColumns: 1, minTileWidth: 320, maxColumns: 2)`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter-[`ListTile`](https://api.flutter.dev/flutter/material/ListTile-class.html) hat weder Symbolfläche noch hervorgehobenen Rahmen. `GcwIntentRow` ist eine Zeile mit Symbolfläche, Titel, Untertitel und Chevron, die auf der Startseite „Was möchtest du lösen?“ zeigt. Nicht durchgereicht werden Farben; die Hervorhebung läuft nur über `emphasized`.

**Funktionsweise und Konfiguration:** `GcwIntentRow(icon, title, subtitle, onTap, {emphasized})`. Mindesthöhe 48 dp, Symbolfläche in `accent-soft`. `emphasized` heißt 2-dp-Akzentrahmen und fette Schrift. Im Kachelmodus ersetzt der Aufrufer die Zeilen durch `GcwTile`.

**Worauf achten:** Langer Untertitel bricht um. Der Chevron ist für Screenreader ausgeblendet.

**Falsch und richtig:** Hervorhebung nur einmal, nicht für jede Zeile.

```dart
// WRONG: all rows emphasized, nothing stands out
for (final i in intents) GcwIntentRow(icon: i.icon, title: i.title, subtitle: i.hint, onTap: i.open, emphasized: true)

// RIGHT: at most the one recommended row
GcwIntentRow(icon: Icons.lock, title: l10n.intentDecode, subtitle: l10n.intentDecodeHint, onTap: open, emphasized: true)
```

```dart
// Two columns on wide windows via the grid; one column on phones.
GcwTileGrid(
  compactColumns: 1,
  minTileWidth: 320,
  maxColumns: 2,
  children: [
    GcwIntentRow(icon: Icons.lock, title: l10n.intentDecode, subtitle: l10n.intentDecodeHint,
        onTap: () => go('/category/codes')),
    GcwIntentRow(icon: Icons.place, title: l10n.intentCoords, subtitle: l10n.intentCoordsHint,
        onTap: () => go('/category/coordinates'), emphasized: true),   // 2 dp accent frame, bold title
  ],
)
```

Siehe auch: [`GcwTile`](46-katalog-listen.md#gcwtile) · [`GcwTileGrid`](46-katalog-listen.md#gcwtilegrid) · [`GcwCardRail`](46-katalog-listen.md#gcwcardrail) · [`GcwCard`](43-katalog-struktur.md#gcwcard) · Konzept: [9. Profile und Startseite](11-konzepte-rahmen.md#9-profile-neu-hier-und-erfahren-und-die-startseite) · Bildschirm: [3.1 Profil „Neu hier“](50-bildschirme.md#31-profil-neu-hier), [3.2 Profil „Erfahren“](50-bildschirme.md#32-profil-erfahren)

Spezifikation: 04-ui-kit.md §8.10

## GcwCardRail

![GcwCardRail Handy](img/widgets/gcwcardrail-1.png "Handy: eine Zeile, seitlich wischbar, läuft bis zum Rand.")
![GcwCardRail Web](img/widgets/gcwcardrail-2.png "Breit: umbrechend, kein Scrollen.")

**Zweck:** Waagerechte Reihe kleiner Karten, z. B. „Beliebte Einstiege“ der Startseite „Neu hier“.

**Flutter-Basis:** Waagerechte `ListView` bzw. `Wrap`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter bietet eine waagerechte [`ListView`](https://api.flutter.dev/flutter/widgets/ListView-class.html), die auf breiten Fenstern ohne Scrollleiste schlecht bedienbar ist. `GcwCardRail` wischt auf dem Handy und bricht im Web um. Die Kartenbreite wächst mit der Schrift. Nicht durchgereicht werden Kartenhöhen und Farben.

**Funktionsweise und Konfiguration:** `GcwCardRail(cards, {cardWidth = 168})` mit `GcwRailCard(title, snippet, onTap, {onLongPress, onSecondaryTap})`. `title` fett, `snippet` einzeilig in Festbreite mit Ellipse. Auf dem Handy wischbar ohne Scrollbalken, die erste Karte beginnt am Seitenrand. Im Web umbricht die Reihe. Die Breite wächst mit der Schrift (in em). Maus (Ziehen) und Pfeiltasten funktionieren auch. `onTap` öffnet ein leeres Tool ohne Tab.

**Worauf achten:** Karten sind mindestens 48 dp hoch. Bei großer Schrift wachsen sie in die Höhe. Die Reihe braucht ein Label vom Aufrufer.

**Falsch und richtig:** Die Reihe braucht ein Label; sonst weiß ein Screenreader nicht, was sie enthält.

```dart
// WRONG: a rail with no heading around it
GcwCardRail(cards: cards)

// RIGHT: a section heading gives the rail its name
GcwStack(children: [GcwSection(title: l10n.popularStarts), GcwCardRail(cards: cards)])
```

```dart
// onTap opens an EMPTY tool, without a tab. snippet: one line, monospace, ellipsis.
GcwCardRail(
  cardWidth: 168,
  cards: [
    for (final e in popular)
      GcwRailCard(
        title: e.texts(l10n).title,
        snippet: e.texts(l10n).example,
        onTap: () => m.open(e),
        onLongPress: () => m.showOptions(e),
      ),
  ],
)
```

Siehe auch: [`GcwIntentRow`](46-katalog-listen.md#gcwintentrow) · [`GcwTile`](46-katalog-listen.md#gcwtile) · [`GcwListItem`](46-katalog-listen.md#gcwlistitem) · [`GcwSection`](43-katalog-struktur.md#gcwsection) · [`ToolEntry`](12-tool-modell.md#toolentry) · Konzept: [9. Profile und Startseite](11-konzepte-rahmen.md#9-profile-neu-hier-und-erfahren-und-die-startseite) · Bildschirm: [3.1 Profil „Neu hier“](50-bildschirme.md#31-profil-neu-hier)

Spezifikation: 04-ui-kit.md §8.11
