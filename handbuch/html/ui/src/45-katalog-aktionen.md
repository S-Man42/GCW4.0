# 45 · Katalog: Aktionen

Die Aktionsbausteine liegen in `lib/ui_kit/actions/`: der Knopf, der Symbolknopf, der Einfügen-Knopf und die Aktionsleiste des Tools. Allgemeine Regeln stehen auf Seite 40.

## GcwButton

![GcwButton Stile](img/widgets/gcwbutton-1.png "Die vier Stile sowie busy und deaktiviert.")
![GcwButton Inhaltsbreite](img/widgets/gcwbutton-2.png "Mit Inhaltsbreite (expand: false).")

**Zweck:** Der eine Knopf der App (Pille).

**Flutter-Basis:** `FilledButton` (primary), `FilledButton.tonal`, `OutlinedButton` und `TextButton`, je nach `style`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter hat vier Knopfarten ([`FilledButton`](https://api.flutter.dev/flutter/material/FilledButton-class.html), `FilledButton.tonal`, [`OutlinedButton`](https://api.flutter.dev/flutter/material/OutlinedButton-class.html), [`TextButton`](https://api.flutter.dev/flutter/material/TextButton-class.html)) mit je eigenen Parametern. `GcwButton` vereint sie über `style`. Nicht durchgereicht werden `style:` im Flutter-Sinn (`ButtonStyle`), `margin`, `textStyle`, Farben und ein Parameter `enabled`: Ein Knopf ist deaktiviert, wenn `onPressed` `null` ist.

**Funktionsweise und Konfiguration:**

| Parameter | Wirkung |
|---|---|
| `style` | `primary`, `tonal` (Standard), `outlined`, `text`. `primary` höchstens einmal je Ansicht. |
| `GcwButton.submit` | `primary` mit dem Text `commonSubmit` („Berechnen“). |
| `onPressed` | `null` deaktiviert den Knopf; einen Parameter `enabled` gibt es nicht. |
| `busy` | Fortschrittskreis, `onPressed` wird ignoriert. |
| `expand` | `null` = auto: volle Breite auf kompakt, sonst Inhaltsbreite. |
| `disabledReason` | Grund, wenn eine Fähigkeit fehlt: Tooltip, `Semantics.hint`, Snack beim Tippen. |
| `icon` | optionales Symbol vor dem Text. |

Parameter `margin` und `textStyle` gibt es nicht; Abstand gehört `GcwStack`.

**Farben und Formen:** Pillenform, mind. 48 dp hoch. primary: `accent` mit `on-accent`; tonal: `accent-soft` mit `accent-text`; outlined: `border-strong`; text: nur `accent-text`. Deaktiviert gedimmt.

**Worauf achten:** Langes Label bricht um, bei großer Schrift wächst der Knopf in der Höhe. `busy` wird als Wert angesagt.

**Falsch und richtig:** Ein deaktivierter Knopf braucht einen Grund, wenn eine Fähigkeit fehlt.

```dart
// WRONG: just disabled; the user does not know why
GcwButton(label: l10n.commonShare, onPressed: canShare ? m.share : null)

// RIGHT: disabledReason is the tooltip, the semantic hint and the snack on tap
GcwButton(label: l10n.commonShare, icon: Icons.share, onPressed: canShare ? m.share : null,
    disabledReason: canShare ? null : l10n.shareNotAvailable)
```

**Standardfall: Berechnen und Teilen**

```dart
GcwStack(children: [
  // primary at most once per view; submit has the text "Calculate"
  GcwButton.submit(onPressed: m.run, busy: m.isRunning),     // busy: spinner, taps ignored
  GcwButton(label: l10n.commonShare, icon: Icons.share, onPressed: m.share, disabledReason: m.shareReason),
])
```

**Sonderfall: Stile und Breite**

```dart
// expand: null (auto) = full width on phones, content width otherwise.
GcwButton(label: l10n.commonReset, style: GcwButtonStyle.text, onPressed: m.reset)
GcwButton(label: l10n.commonExport, style: GcwButtonStyle.outlined, onPressed: m.export)
// expand: false keeps the content width, e.g. next to a field
GcwButton(label: l10n.commonAdd, style: GcwButtonStyle.primary, expand: false, onPressed: m.add)
```

Siehe auch: [`GcwIconButton`](45-katalog-aktionen.md#gcwiconbutton) · [`GcwActionBar`](45-katalog-aktionen.md#gcwactionbar) · [`GcwNotice`](42-katalog-ausgabe.md#gcwnotice) · [`GcwMenuButton`](44-katalog-dialoge.md#gcwmenubutton) · [`Capability`](12-tool-modell.md#capability) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §7.1

## GcwIconButton

![GcwIconButton Stile](img/widgets/gcwiconbutton-1.png "Standard, filled, tonal; selected, deaktiviert und Tooltip.")
![GcwIconButton gewählt](img/widgets/gcwiconbutton-2.png "Mit gewähltem Favoritenstern.")

**Zweck:** Symbolknopf mit Pflicht-`tooltip`.

**Flutter-Basis:** `IconButton`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutters [`IconButton`](https://api.flutter.dev/flutter/material/IconButton-class.html) hat `tooltip` nur als optionalen Parameter. `GcwIconButton` macht ihn zur Pflicht, weil er zugleich das Semantik-Label ist. Es gibt genau eine Größe (48 dp Trefferfläche, Symbol 24 dp) und keinen Parameter für Farbe oder Größe.

**Funktionsweise und Konfiguration:** `icon`, `tooltip` (Pflicht, zugleich Semantik-Label), `onPressed` (`null` = deaktiviert), `style` (`standard`, `filled`, `tonal`), `selected` (Zustand, z. B. Favorit), `iconWidget` (für Sonderzeichen, die kein `IconData` sind), `disabledReason` (steht dann im Tooltip). Es gibt eine Größe: 48 dp Trefferfläche, Symbol 24 dp.

**Farben und Formen:** standard: `text`; filled: `accent`/`on-accent`; tonal: `accent-soft`/`accent-text`. `selected` zeigt eine zweite Form (gefülltes Symbol oder Hintergrund), nicht nur Farbe.

**Worauf achten:** Ohne `tooltip` kompiliert der Aufruf nicht. `selected` ist `Semantics(toggled)`.

**Falsch und richtig:** Ein Symbol ohne Beschriftung ist für Screenreader stumm.

```dart
// WRONG: IconButton without a tooltip (also: size and colour set by hand)
IconButton(icon: const Icon(Icons.star, size: 20, color: Colors.amber), onPressed: m.toggleFavorite);

// RIGHT: tooltip is required; selected shows the second form (filled), not just colour
GcwIconButton(icon: Icons.star, tooltip: l10n.commonFavorite, selected: m.isFavorite, onPressed: m.toggleFavorite);
```

```dart
// Toggle state: Semantics(toggled). iconWidget is for special glyphs that are no IconData.
GcwIconButton(
  icon: Icons.star,
  tooltip: l10n.commonFavorite,
  selected: m.isFavorite,
  style: GcwIconButtonStyle.tonal,
  onPressed: m.toggleFavorite,
)

// Disabled: the reason is part of the tooltip.
GcwIconButton(icon: Icons.share, tooltip: l10n.commonShare, onPressed: null, disabledReason: l10n.shareNotAvailable)
```

Siehe auch: [`GcwButton`](45-katalog-aktionen.md#gcwbutton) · [`GcwPasteButton`](45-katalog-aktionen.md#gcwpastebutton) · [`GcwMenuButton`](44-katalog-dialoge.md#gcwmenubutton) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §7.2

## GcwPasteButton

![GcwPasteButton Direkt](img/widgets/gcwpastebutton-1.png "Leere App-Ablage: Tippen fügt den Systemtext sofort ein.")
![GcwPasteButton Sheet](img/widgets/gcwpastebutton-2.png "App-Ablage mit Einträgen: Tippen öffnet das Sheet „Einfügen aus“.")

**Zweck:** Einfügen-Knopf in Textfeldern: System-Einfügen oder App-Zwischenablage.

**Flutter-Basis:** `GcwIconButton` und `showGcwClipboardSheet`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter-Textfelder haben ein Kontextmenü mit „Einfügen“ aus dem System. `GcwPasteButton` ergänzt die App-Zwischenablage: Bei leerer App-Ablage fügt Tippen den Systemtext sofort ein, sonst öffnet es das Sheet „Einfügen aus“. Textfelder bringen den Knopf selbst mit (`showPaste`); ein eigener Einsatz ist selten und nötig, wenn ein Feld kein Textfeld ist, z. B. beim Koordinatenfeld.

**Funktionsweise und Konfiguration:** `GcwPasteButton(onPasted, style)`. Symbol `Icons.content_paste`, Tooltip `commonPaste`, Schlüssel `gcw_paste`, 48 dp. Ist die App-Ablage leer, fügt Tippen den Systemtext sofort ein (`onPasted`). Enthält sie Einträge, öffnet Tippen das `GcwClipboardSheet`, dessen erste Zeile das System-Einfügen ist. Langdruck oder Rechtsklick öffnen das Sheet immer. Aus dem Gerät eingefügter Text landet zusätzlich in der App-Ablage, außer bei `sensitive`-Feldern.

**Farben und Formen:** wie `GcwIconButton`.

**Worauf achten:** Systemablage ohne Text: `showGcwSnack(commonClipboardNoText)`. Web ohne Leserecht: das Sheet erscheint mit Hinweis. Textfelder bringen den Knopf selbst mit; eigene Einsätze sind selten.

**Falsch und richtig:** Ein zweiter Einfügen-Knopf neben `GcwTextInput` ist doppelt.

```dart
// WRONG: the text field already has a paste button
Row(children: [Expanded(child: GcwTextInput(field: m.key, label: 'Key')), GcwPasteButton(onPasted: (t) => m.key.value = t)]);

// RIGHT: the field brings the button; set showPaste: false only where pasting makes no sense
GcwTextInput(field: m.key, label: l10n.commonKey);
```

```dart
// A field that is not a text field gets its own paste button, e.g. a custom row.
// onPasted receives the text from the device or from the app clipboard sheet.
GcwStack(children: [
  GcwText(m.startRaw.value, role: GcwTextRole.mono),
  GcwPasteButton(
    onPasted: (text) => m.startRaw.value = text.trim(),    // parse and validate in logic/
    style: GcwIconButtonStyle.tonal,
  ),
])
```

Siehe auch: [`GcwTextInput`](41-katalog-eingabe.md#gcwtextinput) · [`GcwClipboardSheet`](44-katalog-dialoge.md#gcwclipboardsheet) · [`GcwIconButton`](45-katalog-aktionen.md#gcwiconbutton) · [`GcwCoordinateInput`](41-katalog-eingabe.md#gcwcoordinateinput) · Konzept: [5. App-Zwischenablage](10-konzepte.md#5-app-zwischenablage) · Bildschirm: [10.1 Zwischenablage-Sheet](50-bildschirme.md#101-sheet), [10. Zwischenablage](50-bildschirme.md#10-zwischenablage)

Spezifikation: 04-ui-kit.md §7.3

## GcwActionBar

![GcwActionBar Handy](img/widgets/gcwactionbar-1.png "Handy: Leiste unter dem Tool-Inhalt, Tabs mit Zählerkasten.")
![GcwActionBar Web](img/widgets/gcwactionbar-2.png "Web: vier Knöpfe im Tool-Kopf, „Verlauf“ gedrückt, solange das Panel offen ist.")

**Zweck:** Aktionsleiste im Tool mit Teilen, Verlauf, Tabs (n) und Mehr. Der Stern (Favorit) gehört zum Tool-Kopf.

**Flutter-Basis:** `Row` aus vier gleich breiten Zielen (kompakt, unten) bzw. vier Knöpfen im Tool-Kopf (Web).

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter bietet [`BottomNavigationBar`](https://api.flutter.dev/flutter/material/BottomNavigationBar-class.html) für die App-Navigation. `GcwActionBar` ist keine App-Navigation, sondern die Leiste eines einzelnen Tools: Teilen, Verlauf, Tabs (n), Mehr. Auf dem Handy liegt sie unten im Tool, im Web im Tool-Kopf. Die Reihenfolge ist fest und kein Ziel kann entfallen. Der Rahmen (`ToolScaffold`) baut sie; Tool-Views erzeugen sie nicht.

**Funktionsweise und Konfiguration:** `GcwActionBar(tabCount, historyOpen, onShare, onHistory, onTabs, onMore, layout)`. `layout`: `auto` (kompakt unten, sonst Kopf), `bottom`, `header`. Die Reihenfolge ist fest und kein Ziel entfällt. Kompakt: Symbol über Text, mind. 48 dp hoch, „Tabs“ mit Zählerkasten (2-dp-Rahmen, Zahl fett); `tabCount == 0` zeigt „0“, weil ein Tool ohne Tab laufen kann. Ab mittel: Knöpfe mit Symbol und Text, „Tabs (n)“; „Verlauf“ ist ein Umschalter, `historyOpen` zeigt ihn gedrückt (tonal). „Teilen“ bleibt ohne `Capability.share` sichtbar; im Teilen-Sheet ist dann nur „Teilen …“ deaktiviert. Die App-Navigation erscheint nicht im Tool. Schlüssel: `action_share`, `action_history`, `action_tabs`, `action_more`.

**Farben und Formen:** Leiste `surface` mit Haarlinie oben; Hover und Fokus in `accent-text`; Web-Knöpfe outlined, „Verlauf“ aktiv tonal.

**Worauf achten:** Große Schrift/360 dp: Text bricht um, Ziele bleiben gleich breit; Zähler ≥ 100 wird nicht abgeschnitten. Labels: `commonShare`, `commonHistory`, `commonTabsCount(count)`, `commonMore`; `historyOpen` ist `Semantics(toggled)`.

**Falsch und richtig:** Navigation läuft über Routen, nie über den Navigator direkt.

```dart
// WRONG: leaves the tool through the Navigator; the router, tabs and back button lose track
onTabs: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TabsPage()))

// RIGHT: navigation goes through go_router paths
onTabs: () => context.go('/tabs')
```

```dart
// Built by the frame (ToolScaffold). tabCount 0 shows "0": a tool can run without a tab.
GcwActionBar(
  tabCount: tabs.count,
  historyOpen: panelOpen,                      // web: shows "History" pressed
  onShare: () => showShareSheet(context),      // GcwShareSheet
  onHistory: togglePanel,                      // GcwHistorySheet.panel (expanded) or sheet
  onTabs: () => context.go('/tabs'),
  onMore: () => showToolMenu(context),         // GcwToolMenu
  layout: GcwActionBarLayout.auto,             // auto: compact -> bottom, else header
)
```

Siehe auch: [`GcwToolMenu`](44-katalog-dialoge.md#gcwtoolmenu) · [`GcwShareSheet`](44-katalog-dialoge.md#gcwsharesheet) · [`GcwHistorySheet`](44-katalog-dialoge.md#gcwhistorysheet) · [`GcwSessionCard`](46-katalog-listen.md#gcwsessioncard) · Konzept: [4. Tabs nur auf Wunsch](10-konzepte.md#4-tabs-nur-auf-wunsch), [6. Teilen-Link und Deeplinks](10-konzepte.md#6-teilen-link-und-deeplinks) · Bildschirm: [6.1 Tool-Seite auf dem Handy](50-bildschirme.md#61-handy), [6.3 Tool-Seite im Web](50-bildschirme.md#63-web), [8.1 Tabs-Seite](50-bildschirme.md#81-tabs-seite)

Spezifikation: 04-ui-kit.md §7.4
