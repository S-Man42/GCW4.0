# 43 · Katalog: Struktur

Die Strukturbausteine liegen in `lib/ui_kit/layout/`. Sie gliedern eine Tool-View: Abschnitte, einklappbare Optionen, Karten, senkrechte Abstände und gleich breite Nebeneinanderstellung. Allgemeine Regeln stehen auf Seite 40.

## GcwSection

![GcwSection hell](img/widgets/gcwsection-1.png "Überschrift mit Linie, Aktion rechts und reine Trennlinie.")
![GcwSection mit Menü](img/widgets/gcwsection-2.png "Abschnitt mit Menü rechts und Kindern.")

**Zweck:** Abschnittsüberschrift mit Linie, optional mit Aktion rechts; auch als reine Trennlinie.

**Flutter-Basis:** `Text` (`titleSmall`) und `Divider`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter hat kein Abschnittswidget; üblich sind ein [`Text`](https://api.flutter.dev/flutter/widgets/Text-class.html) mit Stil und ein [`Divider`](https://api.flutter.dev/flutter/material/Divider-class.html). `GcwSection` fasst beides zusammen und legt Abstand, Linie und Zeilenhöhe fest. Nicht durchgereicht werden Abstandsparameter, Farben und Schriftgrößen; ein Abschnitt kann seinen Abstand nicht unterdrücken.

**Funktionsweise und Konfiguration:** `title`, `trailing` (höchstens ein `GcwIconButton` oder `GcwMenuButton`, rechts in der Überschriftenzeile), `children` (optional, werden als `GcwStack` gruppiert). `GcwSection.divider()` zeigt nur die Linie. Der Abstand oben und unten ist fest (`GcwMetrics.gap`); es gibt keinen Parameter, der ihn unterdrückt.

**Farben und Formen:** Überschrift fett, Linie `hairline` 1 dp, Zeilenhöhe mind. 48 dp.

**Worauf achten:** Die Überschrift ist `Semantics(header: true)` und bricht um; `trailing` bleibt rechts oben. Ein leerer Titel verhält sich wie `divider`.

**Falsch und richtig:** Überschriften werden nicht mit `Text` und Stil gebaut; der Screenreader erkennt sie sonst nicht.

```dart
// WRONG: bold text with a hand-set size; no header semantics, spacing differs per tool
Text(l10n.commonResult, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18));

// RIGHT: a section with Semantics(header: true) and the standard spacing
GcwSection(title: l10n.commonResult);
```

**Standardfall: Abschnitt mit Aktion**

```dart
// A heading with a line; trailing is at most ONE GcwIconButton or GcwMenuButton.
// Children are grouped with GcwStack automatically.
GcwSection(
  title: l10n.commonResult,
  trailing: GcwIconButton(icon: Icons.copy, tooltip: l10n.commonCopy, onPressed: m.copy),
  children: [GcwText(m.output, role: GcwTextRole.mono)],
)
```

**Sonderfall: nur Trennlinie**

```dart
// Only the line, e.g. between two groups of fields. An empty title behaves the same.
GcwStack(children: [
  GcwTextInput(field: m.a, label: l10n.first),
  const GcwSection.divider(),
  GcwTextInput(field: m.b, label: l10n.second),
])
```

Siehe auch: [`GcwSettings`](43-katalog-struktur.md#gcwsettings) · [`GcwStack`](43-katalog-struktur.md#gcwstack) · [`GcwCard`](43-katalog-struktur.md#gcwcard) · [`GcwMenuButton`](44-katalog-dialoge.md#gcwmenubutton) · [`FormBody`](12-tool-modell.md#formbody) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §5.1

## GcwSettings

![GcwSettings eingeklappt und ausgeklappt](img/widgets/gcwsettings-1.png "Eingeklappt mit Kurzfassung, ausgeklappt mit Feldern und „Zurücksetzen“.")
![GcwSettings im Tool](img/widgets/gcwsettings-2.png "Im Slot `options` eines Tools: standardmäßig eingeklappt (kompakt).")

**Zweck:** Einklappbare Optionsgruppe mit Kurzfassung für den Slot `options` eines Tools.

**Flutter-Basis:** eigene Karte, kein `ExpansionTile`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter bietet [`ExpansionTile`](https://api.flutter.dev/flutter/material/ExpansionTile-class.html) zum Auf- und Zuklappen. `GcwSettings` verwendet ihn bewusst nicht, weil die Kurzfassung der Werte neben dem Titel stehen soll und der Anfangszustand von der Fensterklasse abhängt: eingeklappt auf dem Handy, ausgeklappt ab mittel ([`WindowClass`](12-tool-modell.md#windowclass)). Der Zustand ist reiner Ansichtszustand (`restorationId`) und nicht Teil des Modells.

**Funktionsweise und Konfiguration:**

| Parameter | Wirkung |
|---|---|
| `summary` | Eine Zeile, z. B. „Verschiebung 3 · Groß/klein beachtet“. `GcwSettings.summaryOf(parts, defaultText:)` verbindet nur nicht leere Teile mit „ · “. Die Kurzfassung nennt nur Werte, die vom Standard abweichen. |
| `title` | `null` = `commonOptions`. |
| `initiallyExpanded` | `null` = auto: kompakt eingeklappt, ab mittel ausgeklappt. |
| `onReset` | Gesetzt: Text-Knopf „Zurücksetzen“ am Ende. |
| `restorationId` | Der Zustand ist reiner Ansichtszustand und wird nicht im Modell gespeichert. |

Eingeklappt: Zeile von mind. 52 dp mit Titel (fett), rechts Kurzfassung (eine Zeile, Ellipse) und Pfeil; die ganze Zeile ist antippbar. Ausgeklappt: Haarlinie, Kinder in einem `GcwStack`, am Ende „Zurücksetzen“.

**Farben und Formen:** Karte `surface`, Radius 16 dp, Rand `hairline`; Kurzfassung `text2`.

**Worauf achten:** Ab Schriftfaktor 1.5 oder Breite unter 340 dp steht die Kurzfassung unter dem Titel und wird nicht abgeschnitten. Leere Kinder: Baustein wird nicht gebaut. Semantik: `button`, `expanded`; der Wechsel wird angesagt.

**Falsch und richtig:** Die Kurzfassung nennt nur Werte, die vom Standard abweichen; sie ist keine Aufzählung aller Felder.

```dart
// WRONG: lists everything, even defaults -> a long, useless line
summary: 'Shift ${m.shift.value} · Case ${m.caseSensitive.value} · Spaces ${m.keepSpaces.value}'

// RIGHT: only deviations; summaryOf joins non-null parts with " · "
summary: GcwSettings.summaryOf([
  m.shift.isDefault ? null : l10n.shiftN(m.shift.value),
  m.caseSensitive.isDefault ? null : l10n.caseSensitive,
], defaultText: l10n.commonDefaults)
```

```dart
// Used as the `options` slot of a FormBody. Collapsed on phones, expanded from "medium" on.
options: (context, m) {
  final l10n = context.l10n;
  return GcwSettings(
    // One line shown next to the title while collapsed ("Shift 5 · Case sensitive").
    summary: GcwSettings.summaryOf([
      m.shift.isDefault ? null : l10n.shiftN(m.shift.value),
      m.caseSensitive.isDefault ? null : l10n.caseSensitive,
    ], defaultText: l10n.commonDefaults),
    onReset: m.resetOptions,              // shows the "Reset" button at the end
    children: [
      GcwNumberInput(field: m.shift, label: l10n.shift),
      GcwSwitch(field: m.caseSensitive, label: l10n.caseSensitive),
    ],
  );
},
```

Siehe auch: [`GcwSection`](43-katalog-struktur.md#gcwsection) · [`GcwSwitch`](41-katalog-eingabe.md#gcwswitch) · [`GcwNumberInput`](41-katalog-eingabe.md#gcwnumberinput) · [`GcwChoice`](41-katalog-eingabe.md#gcwchoice) · [`FormBody`](12-tool-modell.md#formbody) · [`WindowClass`](12-tool-modell.md#windowclass) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6.1 Tool-Seite auf dem Handy](50-bildschirme.md#61-handy), [6.3 Tool-Seite im Web](50-bildschirme.md#63-web)

Spezifikation: 04-ui-kit.md §5.2

## GcwCard

![GcwCard Varianten](img/widgets/gcwcard-1.png "Normale, gewählte und antippbare Karte.")

**Zweck:** Karte als Inhaltsfläche und Auswahlfläche.

**Flutter-Basis:** `Card` ohne Schatten mit Haarlinienrahmen.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter-[`Card`](https://api.flutter.dev/flutter/material/Card-class.html) hat Schatten (`elevation`), Farbe und Form als Parameter. `GcwCard` ist eine Karte ohne Schatten mit Haarlinienrahmen und fester Rundung. Nicht durchgereicht werden `elevation`, `color`, `shape` und `margin`. Mit `onTap` wird die ganze Karte zu einem Tippziel (48 dp, Hover, Fokusrahmen); ohne `onTap` ist sie reine Dekoration.

**Funktionsweise und Konfiguration:** `child`, `padding` (`null` = Standard aus der Formenvorgabe), `selected`, `onTap`, `semanticsLabel`. Mit `onTap` ist die ganze Karte antippbar, mind. 48 dp hoch, mit Hover (Akzentrahmen) und Fokusrahmen.

**Farben und Formen:** `surface`, Radius 16 dp, Rand `hairline`. `selected`: 2 dp Rahmen `accent-text` und Füllung `accent-soft`, nie nur durch Farbe.

**Worauf achten:** `GcwCard(onTap)` ist `Semantics(button, label: semanticsLabel)`; ohne `onTap` bleibt die Karte rein dekorativ. Keine Schatten.

**Falsch und richtig:** `GestureDetector` um eine Karte gibt keine Tastaturbedienung und keine Semantik.

```dart
// WRONG: no focus, no keyboard, no hover, no button semantics
GestureDetector(onTap: m.pick, child: Card(child: content));

// RIGHT: GcwCard(onTap) is Semantics(button) with focus ring and hover frame
GcwCard(onTap: m.pick, semanticsLabel: l10n.pickThis, child: content);
```

```dart
// selected: 2 dp accent border + tinted fill (never colour alone: the border is visible too).
// onTap makes the whole card a tap target of at least 48 dp.
GcwCard(
  selected: m.mode.value == Mode.fast,
  onTap: () => m.mode.value = Mode.fast,
  semanticsLabel: l10n.modeFast,
  child: GcwText(l10n.modeFast),
)

// A decorative card: no onTap, no button semantics.
GcwCard(child: GcwText(l10n.explanation, role: GcwTextRole.description))
```

Siehe auch: [`GcwChoiceCard`](41-katalog-eingabe.md#gcwchoicecard) · [`GcwSection`](43-katalog-struktur.md#gcwsection) · [`GcwStack`](43-katalog-struktur.md#gcwstack) · [`GcwNotice`](42-katalog-ausgabe.md#gcwnotice) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §5.3

## GcwStack

![GcwStack](img/widgets/gcwstack-1.png "Senkrechte Folge mit festem Abstand.")

**Zweck:** Senkrechte Abstandsfolge von Kindern.

**Flutter-Basis:** `Column` mit festem Abstand.

**Das Flutter-Widget und die Grenzen des Bausteins:** Flutter-[`Column`](https://api.flutter.dev/flutter/widgets/Column-class.html) hat keinen Abstand zwischen Kindern; Abstände wählt jeder selbst (`SizedBox`). `GcwStack` ist eine `Column` mit dem festen Abstand `GcwMetrics.gap`. Es ist erlaubt, in einer View weiter `Column` zu schreiben; `GcwStack` erspart nur das Abstandsraten. Nicht durchgereicht werden `mainAxisAlignment` und feste Höhen.

**Funktionsweise und Konfiguration:** `children`, `gap` (`null` = `GcwMetrics.gap`). Eine Tool-View darf weiter `Column` verwenden; `GcwStack` erspart nur das Abstandsraten. Abstände sind nur die Werte aus `GcwMetrics` bzw. 4, 8, 16, 24 dp.

**Farben und Formen:** keine eigene Fläche.

**Worauf achten:** Leere Kinder erzeugen nichts. Keine festen Höhen und Breiten in Kindern.

**Falsch und richtig:** Abstände mit `SizedBox(height: 13)` führen zu uneinheitlichen Seiten.

```dart
// WRONG: hand-picked gaps
Column(children: [field1, const SizedBox(height: 13), field2, const SizedBox(height: 21), field3]);

// RIGHT: the gap comes from GcwMetrics (or one of 4, 8, 16, 24 dp via gap:)
GcwStack(children: [field1, field2, field3]);
```

```dart
// Vertical sequence with the standard gap. Children that are null/empty are not built.
GcwStack(
  children: [
    GcwTextInput(field: m.text, label: l10n.text),
    GcwButton.submit(onPressed: m.run),
    if (m.hasHint) GcwNotice(text: l10n.hint),      // conditional child
  ],
)
// A wider gap only from the allowed values:
GcwStack(gap: 24, children: [firstBlock, secondBlock])
```

Siehe auch: [`GcwFieldRow`](43-katalog-struktur.md#gcwfieldrow) · [`GcwSection`](43-katalog-struktur.md#gcwsection) · [`GcwCard`](43-katalog-struktur.md#gcwcard) · [`FormBody`](12-tool-modell.md#formbody) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6. Tool-Seite](50-bildschirme.md#6-tool-seite)

Spezifikation: 04-ui-kit.md §5.3

## GcwFieldRow

![GcwFieldRow schmal](img/widgets/gcwfieldrow-1.png "Schmal: Kinder untereinander.")
![GcwFieldRow breit](img/widgets/gcwfieldrow-2.png "Breit: drei Kinder gleich breit nebeneinander.")

**Zweck:** Gleich breite Nebeneinanderstellung mit Umbruch.

**Flutter-Basis:** `LayoutBuilder` und `Wrap`.

**Das Flutter-Widget und die Grenzen des Bausteins:** Mit Flutter stellst du Felder nebeneinander über [`Row`](https://api.flutter.dev/flutter/widgets/Row-class.html) mit `Expanded`; das bricht bei großer Schrift und schmalen Fenstern. `GcwFieldRow` ist ein `Wrap` in einem [`LayoutBuilder`](https://api.flutter.dev/flutter/widgets/LayoutBuilder-class.html): Passen die Kinder nicht mehr nebeneinander, bricht die Zeile um. Ungleiche Breiten (`flex`) gibt es nicht; ein Knopf neben einem Feld ist eine Suffix-Aktion des Feldes.

**Funktionsweise und Konfiguration:** `children`, `minChildWidth` (Standard 160 dp, mit dem Textskalierer multipliziert). Die Kinder stehen gleich breit nebeneinander, solange jedes mindestens `minChildWidth × Skalierung` hat; sonst bricht die Zeile auf weniger Spalten bis auf eine Spalte um. Ungleiche Breitenverhältnisse gibt es nicht; ein Knopf neben einem Feld ist eine Suffix-Aktion des Feldes.

**Farben und Formen:** Abstand `GcwMetrics.gap`, keine eigene Fläche.

**Worauf achten:** Bei 360 dp zeigt Faktor 1.0 zwei Spalten, Faktor 3.0 eine. `Row` mit `Expanded(flex: …)` ist in Tool-Views nicht zulässig.

**Falsch und richtig:** `Row` mit `Expanded(flex: …)` in einer Tool-View ist nicht zulässig.

```dart
// WRONG: fixed ratio 2:1; overflows at font factor 3.0 on 360 dp
Row(children: [Expanded(flex: 2, child: latField), Expanded(child: lonField)]);

// RIGHT: equal width, wraps to one column when it does not fit
GcwFieldRow(children: [latField, lonField]);
```

```dart
// Two number fields side by side if each gets at least minChildWidth x text scale
// (default 160 dp). At 360 dp: two columns at scale 1.0, one column at scale 3.0.
GcwFieldRow(
  minChildWidth: 160,
  children: [
    GcwNumberInput.decimal(field: m.lat, label: l10n.latitude, suffix: '°'),
    GcwNumberInput.decimal(field: m.lon, label: l10n.longitude, suffix: '°'),
  ],
)
```

Siehe auch: [`GcwStack`](43-katalog-struktur.md#gcwstack) · [`GcwNumberInput`](41-katalog-eingabe.md#gcwnumberinput) · [`GcwDateTimeInput`](41-katalog-eingabe.md#gcwdatetimeinput) · [`GcwListEditor`](41-katalog-eingabe.md#gcwlisteditor) · Konzept: [2. Aufbau eines Tools](10-konzepte.md#2-aufbau-eines-tools) · Bildschirm: [6.1 Tool-Seite auf dem Handy](50-bildschirme.md#61-handy), [6.3 Tool-Seite im Web](50-bildschirme.md#63-web)

Spezifikation: 04-ui-kit.md §5.3
