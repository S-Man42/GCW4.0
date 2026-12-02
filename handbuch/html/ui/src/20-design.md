# Design: Farben, Formen, Schrift

Das Design folgt dem Prototyp. Dieses Handbuch selbst nutzt dieselbe Palette: Umschalten auf "Hell" oder "Dunkel" in der Kopfleiste zeigt beide Seiten.

<p><a class="big-link" href="https://s-man42.de/gcwizard/ui/prototyp/gcw-paper-prototype.html" target="_blank" rel="noopener">Prototyp (führend) ↗</a></p>

> **Achtung:** Bei jeder Abweichung zwischen dieser Seite und dem Prototyp gilt der Prototyp. Seitenfarben des Prototyps (`--page`, `--page-text`) gehören nicht zur App.

Spezifikation: `02-theme-schrift-sprache.md` §1 bis §3.

## 1. Farben

Der Akzent ist **Orange**. Orange ist ein Signal (Auswahl, Hauptaktion, Fokus, Link), nie Dekoration. Alle Farben stammen aus `Theme.of(context).colorScheme` oder `GcwTokens`. Ein `Color(0x…)` oder `Colors.*` in Tool- oder `ui_kit`-Code ist verboten, Ausnahme siehe Abschnitt 1.3.

### 1.1 Palette und Zuordnung

| Token | Rolle | Hell | Dunkel | Ziel in Flutter |
|---|---|---|---|---|
| `canvas` | Seitenhintergrund | [[swatch #F5F3ED]] | [[swatch #2A2B33]] | `scaffoldBackgroundColor`, `surfaceContainerLow` |
| `surface` | Karten, Kacheln, Listenflächen | [[swatch #FFFFFF]] | [[swatch #33333D]] | `colorScheme.surface` |
| `raised` | Menüs, erhöhte Flächen (hell mit Rand `hairline`) | [[swatch #FFFFFF]] | [[swatch #3D3E49]] | `surfaceContainerHigh` |
| `sheet` | Sheets und Dialoge | [[swatch #F1EEE5]] | [[swatch #3D3E49]] | `GcwTokens.sheet` |
| `field` | Eingabefelder, Suchfeld, Segmentspur, Schalterspur | [[swatch #FFFFFF]] | [[swatch #26282F]] | `GcwTokens.fieldFill` |
| `hairline` | Trennlinien, Kartenrand (nur dekorativ) | [[swatch #D9D4C7]] | [[swatch #4F505E]] | `GcwTokens.hairline`, `outlineVariant` |
| `border-strong` | Rahmen interaktiver Elemente | [[swatch #85807A]] | [[swatch #7C7E8E]] | `colorScheme.outline` |
| `text` | Haupttext | [[swatch #1E1E24]] | [[swatch #FFFFFF]] | `onSurface`, `inverseSurface` (Snackbar) |
| `text2` | Beschreibungen, Untertitel | [[swatch #4A4A55]] | [[swatch #C9CBD3]] | `onSurfaceVariant`, `GcwTokens.textSecondary` |
| `text3` | Hinweise, Platzhalter | [[swatch #6B6B76]] | [[swatch #B0B2BE]] | `GcwTokens.textTertiary` |
| `accent` | Flächen, Hauptaktion, Auswahl | [[swatch #FF9800]] | [[swatch #FFAB40]] | `colorScheme.primary` |
| `accent-text` | orange Schrift, Links, Fokusring | [[swatch #9A4F00]] | [[swatch #FFAB40]] | `GcwTokens.accentText` |
| `on-accent` | Text auf Akzentfläche | [[swatch #1E1E24]] | [[swatch #1F1F26]] | `colorScheme.onPrimary` |
| `accent-soft` | Hintergrund ausgewählter Elemente | [[swatch #FFE8C7]] | [[swatch #4A3D2A]] | `GcwTokens.accentSoft` |
| `error` | Fehler | [[swatch #C62828]] | [[swatch #FF8A80]] | `colorScheme.error` |
| `success` | Erfolg | [[swatch #1B6E3C]] | [[swatch #69F0AE]] | `GcwTokens.success` |
| `scrim` | Abdunkelung hinter Sheets | [[swatch #1E1E24]] bei 35 % | [[swatch #000000]] bei 55 % | `GcwTokens.scrim` |
| `formula-variable` | Variable im Formeltext | [[swatch #B35900]] | [[swatch #FFA726]] | `GcwTokens.formulaVariable` |

Weitere Abbildungen: Snackbar-Text ist `canvas` (`onInverseSurface`). `colorScheme.secondary` und `tertiary` bleiben die Werte aus `ColorScheme.fromSeed` und dienen nur den Formelfarben Operator und Zahl. Sie erreichen auf `surface` mindestens 4,5:1.

> **Tipp:** Wer eine Farbe sucht, fragt nach der **Rolle** ("Text auf Akzentfläche"), nicht nach dem Wert. Die Rolle steht in der Tabelle, der Wert steht nur in `gcw_theme.dart`.

Die Spalte "Ziel in Flutter" nennt, **wo** der Wert im Code liegt. Es gibt zwei Ablagen: das `ColorScheme` von Flutter (Standardrollen wie `primary` oder `onSurface`, siehe [`ColorScheme`](30-flutter-grundlagen.md#colorscheme-farbrollen-von-material-3)) und `GcwTokens` für alles, was Material nicht kennt (Feldfüllung, Haarlinie, orange Schrift).

### `GcwTokens`: eigene Farben neben dem ColorScheme

`GcwTokens` ist eine `ThemeExtension`: eine eigene Klasse mit Farben, die Flutter im `ThemeData` mitführt und beim Wechsel von hell nach dunkel weich überblendet (`lerp`). So gibt es für Rollen, die das `ColorScheme` nicht hat, trotzdem einen benannten Platz im Theme statt einer losen Konstante.

```dart
// lib/core/theme/gcw_theme.dart: the token class. One field per role that ColorScheme does not offer.
@immutable
class GcwTokens extends ThemeExtension<GcwTokens> {
  const GcwTokens({
    required this.accentSoft,     // background of selected items
    required this.accentText,     // orange TEXT, links, focus ring (accent itself is too light as text)
    required this.hairline,       // decorative separators, card border
    required this.fieldFill,      // input fields, search field, switch track
    required this.sheet,          // sheet and dialog background
    required this.textSecondary,  // descriptions
    required this.textTertiary,   // hints, placeholders
    required this.scrim,          // dimming behind sheets
    required this.success,
    required this.formulaVariable,
  });

  final Color accentSoft, accentText, hairline, fieldFill, sheet;
  final Color textSecondary, textTertiary, scrim, success, formulaVariable;

  // copyWith and lerp list EVERY field. A test fails if a field is forgotten.
  @override
  GcwTokens copyWith({Color? accentSoft, Color? accentText /* ... */}) => GcwTokens(
        accentSoft: accentSoft ?? this.accentSoft,
        accentText: accentText ?? this.accentText,
        hairline: hairline, fieldFill: fieldFill, sheet: sheet, textSecondary: textSecondary,
        textTertiary: textTertiary, scrim: scrim, success: success, formulaVariable: formulaVariable,
      );

  @override
  GcwTokens lerp(GcwTokens? other, double t) => other == null
      ? this
      : GcwTokens(
          accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
          accentText: Color.lerp(accentText, other.accentText, t)!,
          hairline: Color.lerp(hairline, other.hairline, t)!,
          // ... one Color.lerp per field
          fieldFill: Color.lerp(fieldFill, other.fieldFill, t)!, sheet: Color.lerp(sheet, other.sheet, t)!,
          textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
          textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
          scrim: Color.lerp(scrim, other.scrim, t)!, success: Color.lerp(success, other.success, t)!,
          formulaVariable: Color.lerp(formulaVariable, other.formulaVariable, t)!,
        );
}

// Access from a widget: Theme.of(context).extension<GcwTokens>()!  (see the example in 1.5)
```

### 1.2 Kontrast, Fokus, Auswahl

Berechnete Kontrastverhältnisse (WCAG). Ein Test rechnet sie aus `buildTheme` nach.

| Paar | Hell | Dunkel | Mindestwert |
|---|---|---|---|
| `text` auf `canvas` | 14,94 | 14,08 | 4,5 |
| `text2` auf `surface` | 8,74 | 7,71 | 4,5 |
| `text3` auf `surface` | 5,26 | 5,92 | 4,5 |
| `accent-text` auf `surface` | 6,01 | 6,63 | 4,5 |
| `accent-text` auf `accent-soft` | 5,05 | 5,60 | 4,5 |
| `on-accent` auf `accent` | 7,69 | 8,70 | 4,5 |
| `error` auf `surface` | 5,62 | 5,47 | 4,5 |
| `border-strong` auf `field` | 3,91 | 3,67 | 3,0 (Nicht-Text) |
| `hairline` auf `canvas` | 1,33 | 1,77 | nur dekorativ |

- Orange Schrift im hellen Theme ist immer `accent-text`, **nie** `accent` (`#FF9800` hat auf `surface` nur 2,16:1). Das gilt für Links, Fokusring und Akzentschrift.
- Der Fokusring ist 2 dp breit in `accent-text`.
- Fokus, Auswahl und Fehler sind nie nur durch Farbe erkennbar. Auswahl hat zusätzlich 2-dp-Rahmen oder Fettschrift, Fehler zusätzlich Text und Symbol, Links einen Unterstrich.
- `hairline` trägt keine Information und ist von der Kontrastpflicht ausgenommen.
- Orange Flächen tragen dunkle Schrift (`on-accent`), nie weiße.

### 1.3 Datenfarben

Feste Farbwerte sind **nur** für Daten erlaubt: Farbtabellen (RAL, Pantone), Spielfelder, Karten. Jede solche Zeile trägt den Kommentar `// GCW-DATA-COLOR`. Beschriftung, Rahmen, Fokus und Auswahl um eine Datenfarbe herum nehmen Tokens aus dem Theme, nie die Datenfarbe selbst. Ein Architekturtest findet jedes `Color(0x…)` und `Colors.*` ohne diesen Kommentar und nennt Datei und Zeile.

```dart
// A colour table is data, so fixed values are allowed. The frame around it is not data.
const ralGreen = Color(0xFF2F7F4F); // GCW-DATA-COLOR
Container(
  color: ralGreen,                                         // the swatch itself
  child: Text(name, style: Theme.of(context).textTheme.bodyMedium),  // label uses theme colours
);
```

> **Achtung:** Eine Datenfarbe darf nie die einzige Information sein. Der Name oder Code steht immer als Text daneben.

### 1.4 `buildTheme`: das ganze Theme an einer Stelle

`buildTheme(Brightness)` setzt die Palette der Tabelle 1.1 in ein `ThemeData` um. Die App ruft es zweimal auf (hell und dunkel) und übergibt beide an die App-Hülle. Nur diese Datei darf Farbwerte enthalten.

```dart
// lib/core/theme/gcw_theme.dart: the palette lives in exactly one place
ThemeData buildTheme(Brightness brightness) {
  // _lightPalette and _darkPalette are plain const objects with one field per row of table 1.1
  final p = brightness == Brightness.light ? _lightPalette : _darkPalette;

  // Step 1: start from a seed so that every ColorScheme role has a sensible value ...
  final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFFFF9800), brightness: brightness)
      // Step 2: ... then override every role of the mapping table with the palette value
      .copyWith(
        surface: p.surface,
        surfaceContainerLow: p.canvas,
        surfaceContainerHigh: p.raised,
        primary: p.accent,
        onPrimary: p.onAccent,        // dark text on orange, never white
        onSurface: p.text,
        onSurfaceVariant: p.text2,
        outline: p.borderStrong,      // border of interactive elements
        outlineVariant: p.hairline,
        error: p.error,
        inverseSurface: p.text,       // snackbar background
        onInverseSurface: p.canvas,   // snackbar text
      );

  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: p.canvas,
    // Step 3: the extra tokens travel with the theme
    extensions: [
      GcwTokens(
        accentSoft: p.accentSoft, accentText: p.accentText, hairline: p.hairline,
        fieldFill: p.field, sheet: p.sheet, textSecondary: p.text2, textTertiary: p.text3,
        scrim: p.scrim, success: p.success, formulaVariable: p.formulaVariable,
      ),
    ],
    // Step 4: component themes read the palette, so no widget needs its own colours or shadows
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.field,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(GcwMetrics.fieldRadius),
        borderSide: BorderSide(color: p.borderStrong),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(GcwMetrics.fieldRadius),
        borderSide: BorderSide(color: p.accentText, width: GcwMetrics.focusWidth),   // focus ring 2 dp
      ),
    ),
    snackBarTheme: const SnackBarThemeData(elevation: 0),   // no shadows anywhere
    // segmentedButtonTheme, switchTheme, bottomSheetTheme, dialogTheme, ...
  );
}

// app/gcw_app.dart: both variants are given to the app shell; the user setting picks one
MaterialApp.router(
  theme: buildTheme(Brightness.light),
  darkTheme: buildTheme(Brightness.dark),
  themeMode: settings.themeMode,        // system, light or dark
  routerConfig: router,
);
```

### 1.5 Farben und Abstände im Widget beziehen

Ein Widget fragt nach der **Rolle**, nie nach dem Wert. Das gilt für Farben, Abstände, Radien und Schrift gleichermaßen. Zuerst das Falsche, danach das Richtige:

```dart
// WRONG: fixed values. Breaks dark mode, breaks the font setting, fails the architecture test.
Container(
  padding: const EdgeInsets.all(13),                 // arbitrary spacing
  decoration: BoxDecoration(
    color: const Color(0xFFFFFFFF),                   // white is wrong in the dark theme
    border: Border.all(color: Colors.grey),           // Colors.* is forbidden outside data colours
    borderRadius: BorderRadius.circular(10),          // the card radius is 16
    boxShadow: [BoxShadow(blurRadius: 4)],            // no shadows in this design
  ),
  child: Text(
    'Result',
    style: TextStyle(fontSize: 15, color: Colors.orange),   // fixed size, and orange text is not readable
  ),
);
```

```dart
// RIGHT: roles from the theme. Light and dark mode, font level and contrast come for free.
Widget buildResultCard(BuildContext context, String text) {
  final scheme = Theme.of(context).colorScheme;       // standard Material roles
  final tokens = Theme.of(context).extension<GcwTokens>()!;   // GcwTokens: our own roles
  final textTheme = Theme.of(context).textTheme;

  return Container(
    padding: const EdgeInsets.all(GcwMetrics.pagePadding),
    decoration: BoxDecoration(
      color: scheme.surface,                               // "surface": cards and tiles
      border: Border.all(color: tokens.hairline),          // decorative 1 dp border
      borderRadius: BorderRadius.circular(GcwMetrics.cardRadius),
    ),
    child: Text(
      text,
      style: textTheme.bodyMedium?.copyWith(color: tokens.accentText),   // orange TEXT is accentText, never accent
    ),
  );
}

// BEST: do not build the card yourself. GcwCard and GcwResult already do exactly this.
GcwCard(child: GcwResult(text: text, monospace: true));
```

> **Achtung:** Auch ein Wert, der "gerade passt", ist falsch, wenn er fest im Widget steht: Er stimmt dann in einem der beiden Themes nicht. Der Architekturtest findet jedes `Color(0x…)` und `Colors.*` ohne `// GCW-DATA-COLOR` und nennt Datei und Zeile.

## 2. Formen, Abstände, Tippziele

| Größe | Wert |
|---|---|
| Abstände | 4 · 8 · 12 · 16 · 24 · 32 dp. Zwischen Feldern 12 dp (`GcwMetrics.gap`), Seitenrand Handy 16 dp (`pagePadding`) |
| Radius Feld | 12 dp |
| Radius Karte, Kachel | 16 dp |
| Radius Sheet (unten) | 24 dp, nur obere Ecken |
| Radius Dialog (`medium`, `expanded`) | 20 dp, Höchstbreite 560 dp |
| Radius Suchfeld, Segmentleiste, Schalter, Pille | voll (Pille) |
| Mindest-Tippziel | 48 × 48 dp, wächst **nicht** mit der Schrift |
| Rahmen dekorativ | 1 dp `hairline` (Karten, Kacheln) |
| Rahmen interaktiv | 1 dp `border-strong` (Felder, Schalter, Segmente) |
| Fokusring | 2 dp `accent-text` |
| Schatten | **keine** |

Tiefe entsteht durch Fläche und Rahmen. In allen Component-Themes ist `elevation` 0 oder `shadowColor` transparent. Die Snackbar nutzt `inverseSurface` (= `text`) als Hintergrund und hat ebenfalls keinen Schatten.

```dart
// lib/ui_kit/_internal/gcw_metrics.dart
abstract final class GcwMetrics {
  static const double minTap = 48;            // minimum tap target (dp)
  static const double gap = 12;               // spacing between fields
  static const double pagePadding = 16;       // page margin on phones
  static const double fieldRadius = 12, cardRadius = 16, sheetRadius = 24;
  static const double dialogMaxWidth = 560;   // dialog on wide windows
  static const double hairline = 1, focusWidth = 2;
}
```

Regeln für Layouts:

- Nie feste Höhen oder Breiten für Inhalt. Erlaubt sind `minHeight`, `minWidth` und `maxWidth` (zum Beispiel in Dialogen).
- Sichtbar kleinere Elemente (Chip 36 dp, Pille 32 dp) erhalten die 48-dp-Fläche über `ConstrainedBox(minHeight, minWidth)` und `HitTestBehavior.opaque`.
- Auf `medium` und `expanded` erscheinen Sheets als zentrierter Dialog, auf `compact` als Bottom Sheet.
- `ToolPage` auf `compact`: eine Spalte mit Rand `16, 14, 16, 24`. Auf `medium` und `expanded`: zwei Spalten, höchstens 1240 dp, Außenrand und Spaltenabstand je 22.
- Der Test `meetsGuideline(androidTapTargetGuideline)` muss für jedes `ui_kit`-Widget bestehen.

## 3. Typografie

### 3.1 Schriften

| Familie | Verwendung | Schnitte |
|---|---|---|
| **Noto Sans** | Oberfläche und Unicode-Rückfall (`fontFamilyFallback`) | Regular, Italic, Bold, BoldItalic |
| **Courier Prime** | Ergebnisse, Code, Festbreitentabellen, Koordinaten | Regular, Italic, Bold, BoldItalic |

Beide stehen unter der SIL Open Font License und werden mitgeliefert. Roboto entfällt. Noto Sans dient zugleich als Unicode-Rückfall. Dieses Handbuch nutzt dieselben Familien, sofern sie auf dem Gerät installiert sind, sonst die Systemschrift.

### 3.2 Schriftstufen und Rollen

Der Nutzer wählt eine von drei Stufen (`FontSizeLevel`): klein 0,875, mittel 1,0 (Standard), groß 1,25. Es gibt keinen Schieberegler. `GcwTextScale` setzt `TextScaler.linear(clamp(systemScale × level.factor, 0.8, 3.0))`. Die Stufe wirkt zusätzlich zur Systemskalierung.

| Rolle | Mittel (dp) | Klein | Groß | Verwendung | `TextTheme` |
|---|---|---|---|---|---|
| `title` | 20 / w600 | 17,5 | 25 | AppBar-Titel, Dialogtitel | `titleLarge` |
| `headline` | 17 / w600 | 14,9 | 21,3 | Kartentitel, Abschnitt | `titleMedium` |
| `body` | 16 | 14 | 20 | Eingabe, Listen | `bodyMedium` |
| `label` | 13 / w500 | 11,4 | 16,3 | Feldbeschriftung | `labelMedium` |
| `caption` | 12 | 10,5 | 15 | Hinweise, Beschreibung | `bodySmall` |
| `mono` | 16 (Courier Prime) | 14 | 20 | Ergebnisse, Koordinaten | eigener Stil mit `kMonoFont` |

`GcwText` bietet die Rollen `body`, `description`, `hint`, `mono`, `bold`, `link`, `error`. `link` hat immer einen Unterstrich und die Farbe `accent-text`.

Regeln:

- Kein `TextStyle(fontSize: n)` und keine festen Pixelhöhen in Widgets. Größen kommen aus `Theme.of(context).textTheme`.
- Ergebnisse, Code und Festbreitentabellen verwenden `mono`. Alles andere Noto Sans.
- Labels und Fließtext **brechen um**. Nur Sekundärtext darf auf ein bis zwei Zeilen mit Ellipse gekürzt werden. Der volle Text steht dann in `Tooltip` oder `Semantics.label`.
- Jedes `ui_kit`-Widget und jede Tool-Seite besteht ohne Überlauf bei 360 dp Breite und Skalierung 3,0.

## 4. Regel `style: auto`

Ein Baustein mit mehreren Darstellungen hat einen Enum `…Style` mit dem Standard `auto`. Die View entscheidet **nicht**. Der Baustein wählt anhand von Anzahl, Beschriftungsbreite und Fensterklasse.

| Widget | Entscheidung bei `auto` |
|---|---|
| `GcwChoice` | 2 bis 4 Optionen und alle Labels passen: **Segmente**. Sonst **Auswahlfeld** (kompakt als Sheet, mittel und weit als Menü, ab 13 Optionen mit Suche). |
| `GcwNumberInput` | ganzzahlig, `min` und `max` gesetzt, Spanne ≤ 100: **Stepper**. Sonst Zahlenfeld. Schieber nur ausdrücklich. |
| `GcwSwitch` | An/Aus-Zeile. Checkbox nur ausdrücklich. |
| `GcwDateTimeInput` | immer Zahlenfelder. Kalenderknopf nur im Bereich des Standard-Pickers. |
| `GcwTable` | Filterfeld ab 20 Zeilen. Waagerechtes Scrollen, wenn die Mindestbreiten nicht passen. |
| `GcwSettings` | kompakt eingeklappt, mittel und weit ausgeklappt. |
| `GcwButton` | volle Breite auf kompakt, sonst Inhaltsbreite. |
| `showGcwSheet` | kompakt Bottom Sheet, mittel und weit Dialog. |

**Messregel "Label passt":** `TextPainter` mit dem aktuellen `MediaQuery.textScaler` und `maxLines: 1`. Ein Segment passt, wenn `labelWidth + 24 dp ≤ (verfügbare Breite − 6 dp) / n`. Die Messung läuft in einem `LayoutBuilder` und ist damit bei jeder Schriftstufe, Sprache und Breite aktuell. Segmente umbrechen nie. Passt ein Label nicht, wechselt `auto` zum Auswahlfeld.

### 4.1 Beispiele: dieselbe Zeile, verschiedene Darstellung

Die View schreibt in allen Fällen dieselbe Zeile ohne `style:`. Was der Nutzer sieht, hängt von den Daten und der Breite ab:

```dart
// ONE line in the view. No style parameter, no if (isWeb), no width check.
GcwChoice.enumField(
  field: m.mode,                       // CaesarMode { encrypt, decrypt }: two options
  label: l.commonMode,
  labelOf: (v) => v == CaesarMode.encrypt ? l.commonEncrypt : l.commonDecrypt,
);
```

| Fall | Eingabedaten | Ergebnis bei `auto` |
|---|---|---|
| zwei Optionen, kurze Labels ("Verschlüsseln", "Entschlüsseln") | `ChoiceField` mit 2 Werten, 360 dp Breite, Schrift mittel | **Segmente** nebeneinander |
| dieselben zwei Optionen, Schrift groß (Faktor 1,25) und Sprache mit langen Wörtern | Label passt nicht mehr in die Hälfte der Breite | **Auswahlfeld** (kompakt: Sheet beim Tippen). Segmente würden umbrechen, das ist verboten. |
| fünf Optionen | mehr als vier | **Auswahlfeld** |
| 40 Optionen (Alphabete) | ab 13 Optionen | **Auswahlfeld mit Suche** (kompakt als Sheet, weit als Menü) |
| `GcwNumberInput` für `integer('shift', 3, min: 1, max: 25)` | ganzzahlig, `min` und `max`, Spanne 24 (≤ 100) | **Stepper** mit Plus und Minus |
| `GcwNumberInput` für `decimal('factor', 1.0)` oder Spanne 5000 | Dezimalzahl oder große Spanne | **Zahlenfeld** |
| `GcwSettings` auf dem Handy und im Browser | `compact` oder `medium`/`expanded` | eingeklappt oder ausgeklappt |
| `GcwButton.submit` im Formular | `compact` oder breiter | volle Breite oder Inhaltsbreite |
| `showGcwSheet` mit Eingabe | `compact` oder breiter | Bottom Sheet oder zentrierter Dialog |

Wie ein Baustein diese Entscheidung trifft, zeigt die vereinfachte Fassung der Regel "Label passt" aus `GcwChoice`:

```dart
// Simplified: how GcwChoice decides between segments and a picker (ui_kit, not in a tool)
class _AutoChoice extends StatelessWidget {
  const _AutoChoice({required this.labels});
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder gives the real width. Because the check runs inside build, it is current
    // after a rotation, a font level change or a language change.
    return LayoutBuilder(builder: (context, constraints) {
      final scaler = MediaQuery.textScalerOf(context);          // includes the system scale AND our level
      final style = Theme.of(context).textTheme.labelLarge!;
      final perSegment = (constraints.maxWidth - 6) / labels.length;

      bool fits(String label) {
        final painter = TextPainter(
          text: TextSpan(text: label, style: style),
          textScaler: scaler,
          maxLines: 1,
          textDirection: Directionality.of(context),
        )..layout();
        return painter.width + 24 <= perSegment;               // 24 dp: padding of a segment
      }

      final useSegments = labels.length >= 2 && labels.length <= 4 && labels.every(fits);
      return useSegments ? const _Segments() : const _Picker();   // segments never wrap
    });
  }
}
```

Eine Abweichung von `auto` ist die Ausnahme und braucht eine Begründung in der Zeile davor:

```dart
// A style other than auto needs a reason in the line above (checked by an architecture test).
// GCW-STYLE: ten long labels must stay a picker, even on wide windows
GcwChoice.enumField(field: m.mode, label: l.modeLabel, labelOf: labelOfMode, style: GcwChoiceStyle.picker);
```

> **Tipp:** Wer `style:` setzen will, hat meist ein Layout-Problem, das der Baustein besser löst. Nur wenn die Entscheidung von `auto` fachlich falsch ist, kommt `// GCW-STYLE: <Grund>` infrage.

## 5. Kurzcheckliste für eine neue Oberfläche

| Prüfung | Soll |
|---|---|
| Farben | nur Tokens und `colorScheme`; Datenfarben mit `// GCW-DATA-COLOR` |
| Orange Schrift | `accent-text`, nicht `accent` |
| Formen | Feld 12, Karte 16, Sheet 24; keine Schatten |
| Tippziel | mindestens 48 × 48 dp |
| Schrift | `textTheme`-Rollen; `mono` für Ergebnisse |
| Überlauf | 360 dp × Skalierung 3,0 fehlerfrei |
| Zustand | Fokus, Auswahl, Fehler nicht nur über Farbe |
| Darstellung | `style: auto` (sonst `// GCW-STYLE`) |
| Vergleich | Prototyp hell und dunkel daneben |
