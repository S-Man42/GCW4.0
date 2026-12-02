# Das Tool-Modell im Detail

Diese Seite erklärt, wie sich ein Tool beschreibt und was der Rahmen daraus macht. Sie beginnt bei einem einzelnen Eingabewert (`ToolField`) und endet bei Router, Speicherung, Link und Tests. Wer nur eine Übersicht braucht, liest zuerst [Konzepte](10-konzepte.md). Wer ein Tool baut, liest danach [Tools bauen](60-tools-bauen.md). Diese Seite ist das Nachschlagewerk dazwischen: Jeder Baustein hat einen eigenen Abschnitt, und jeder Bezeichner im Handbuch, der hier erklärt wird, verweist automatisch hierher.

Alle Namen und Signaturen stammen aus der Spezifikation `03-framework.md`. Die Code-Beispiele sind Entwürfe im Sinn der Spezifikation. Sie sind eingeklappt; über den Knöpfen am Seitenanfang lassen sich alle gemeinsam öffnen.

> **Hinweis:** Vorkenntnisse in Flutter sind nicht nötig. Wo ein Flutter-Begriff vorkommt (`ValueNotifier`, `ChangeNotifier`, `Widget`), steht eine Erklärung dabei. Mehr dazu auf der Seite [Flutter-Grundlagen](30-flutter-grundlagen.md).

## 1. Überblick

### 1.1 Das Bild des Ganzen

Ein Tool ist in der Neuentwicklung eine **Beschreibung**, kein Programm mit eigenem Lebenslauf. Der Entwickler schreibt vier Dinge: eine reine Rechenfunktion, ein Modell mit Eingabefeldern, eine Definition mit Texten und Körper und eine View aus fertigen Bausteinen. Alles andere (Liste, Suche, Speichern, Verlauf, Link, Tabs, Laden, Fehlerseite, Tests) erzeugt der Rahmen aus dieser Beschreibung.

```
 logic/              reine Dart-Funktionen: rechnen, kennen weder Felder noch UI
   |  wird aufgerufen von
   v
 ToolModel           deklariert die ToolFields (ID, Typ, Standardwert, Grenzen)
   |                 und berechnet das Ergebnis aus den Feldern (Getter)
   v
 ToolDefinition      ID, Kategorie, Texte, Körper (FormBody oder CustomBody), Fähigkeiten
   |  wird beschrieben durch
   v
 ToolEntry           leichter Teil in der Registry (ID, Texte, load) - Tool-Code bleibt draußen
   |  steht in
   v
 ToolRegistry        Liste, Suche, Favoriten, alte Links: alles ohne Tool-Code
   |  wird gelesen von
   v
 Router              /tool/:id  ->  ToolLoader
   |
   v
 ToolLoader          lädt das Modul nach (nur im Web verzögert), zeigt Rahmen und Ladebalken
   |
   v
 ToolHost            erzeugt das Modell, stellt den Stand her, speichert, fängt Fehler
   |
   v
 View                ToolPage mit ui_kit-Widgets, die an ToolFields gebunden sind
```

### 1.2 Was der Entwickler schreibt, was der Rahmen liefert

| Der Entwickler schreibt | Daraus entsteht ohne weiteren Code |
|---|---|
| Felder im Modell (`text('input')`, `integer('shift', 3, min: 1, max: 25)`) | Speicherformat von "Fortsetzen", Verlauf, Tab-Kopie, Link-Parameter, Web-API-Beschreibung, Test-Eingaben |
| Ergebnis als Getter | Ausgabe, angeheftete Ergebniszeile, Vorschau im Tab, Ergebnis beim Öffnen eines Links |
| `ToolDefinition` mit `id`, `category`, `texts` | Eintrag in Liste, Kategorie, Suche, Favoriten, Alias-Auflösung, Route `/tool/<id>` |
| `FormBody` mit `input`, `options`, `output` | Layout für Handy, Tablet und Web (eine Spalte oder zwei) |
| `requires` / `optional` | Hinweis in Liste und beim Öffnen, deaktivierte Aktion mit Erklärung |
| `licenses` | Eintrag "Lizenzen" im Tool-Menü |

### 1.3 Was gespeichert, verlinkt und getestet wird

| Was | Gespeichert | Im Link | Im Test |
|---|---|---|---|
| Wert eines Feldes | ja (`last`, Tab, Verlauf) | ja, wenn nicht Standard | ja, über die Feld-ID |
| Schlüsselfeld (`sensitive`) | nur im Arbeitsspeicher des Tabs | nie | ja |
| Nicht teilbares Feld (`shareable: false`) | `last` und Tab, nicht im Verlauf | nie | ja |
| Ergebnis | nie, wird neu berechnet | nie | ja, als Erwartung |
| Scrollposition, Aufklappzustand | nie | nie | nein |
| Datei, Bild, Audio | nur ein Hinweis (Name, Typ, Größe) | nie | über Test-Fakes |

### 1.4 Warum es das Konzept gibt

Die Altapp (Flutter, rund tausend Werkzeuge) hat drei Probleme, die sich mit der Anzahl der Tools vervielfachen:

| Problem der Altapp | Folge | Neu |
|---|---|---|
| Der Zustand liegt verstreut in `StatefulWidget`s: jedes Tool hält Controller, `setState` und eigene Variablen. | Kein einheitlicher Weg, den Stand zu sichern, zu kopieren oder zu testen. Jedes Tool macht es anders. | Alle Eingaben sind `ToolField`s im Modell. Das Widget hält keinen Wert. |
| Einstellungen und letzter Stand werden von Hand in die Preferences geschrieben. | Schlüssel, Typen und Fehlerbehandlung unterscheiden sich je Tool. Alte Daten können Abstürze auslösen. | Das Speicherformat folgt aus den Feldern. `fromJson` wirft nie. |
| Die Web-API-Parameter (31 Tools) werden von Hand beschrieben und von Hand ausgelesen. | Beschreibung und Verhalten laufen auseinander. | Parameter = Feld-IDs. Die Beschreibung (`ToolLink.describe`) entsteht aus den Feldern. |

Der Grundsatz: **einmal deklarieren, alles andere folgt.** Eine Eingabe, die das Ergebnis beeinflusst, existiert genau einmal im Modell. Es gibt keine zweite Liste von Parametern, die man vergessen kann.

Spezifikation: 03-framework.md §1 (FW-1 bis FW-8).

## 2. Eingabewerte: `ToolField`

### `ToolField`: ein Eingabewert mit Gedächtnis {#toolfield}
Ein `ToolField<T>` ist **ein einzelner Eingabewert eines Tools**. Technisch ist es ein `ValueNotifier<T>`: ein Flutter-Objekt, das einen Wert hält und alle Hörer benachrichtigt, wenn sich der Wert ändert. Zusätzlich trägt es vier Dinge, die ein gewöhnlicher `ValueNotifier` nicht hat:

| Bestandteil | Bedeutung | Beispiel (`shift` im Caesar-Tool) |
|---|---|---|
| `id` | stabiler Name; erscheint im Speicherformat, im Link und in der Web-API | `'shift'` |
| `defaultValue` | Wert, den das Feld nach `reset()` und bei ungültigen Daten hat | `3` |
| `meta` | Metadaten: Art (`FieldKind`), Grenzen, Auswahlwerte, `shareable`, `sensitive` (siehe [`FieldMeta`](#fieldmeta)) | Art `integer`, `min: 1`, `max: 25` |
| Kodierung | `toJson`/`fromJson` (Speicher, Verlauf), `toWire`/`fromWire` (Link) | `3` wird zu `3` und zu `"3"` |

Ein Feld wird **nie direkt erzeugt**. Der Konstruktor ist privat. Ein Feld entsteht nur über die Fabrikmethoden des Modells (`text`, `integer`, `decimal`, `flag`, `choice`, `pick`, `dateTime`, `stringList`, `keyValues`). Dadurch kennt das Modell alle seine Felder und kann sie speichern, wiederherstellen und beschreiben.

```dart
// A field in isolation: what the factory gives you (core/tool/tool_model.dart)
class DemoModel extends ToolModel {
  DemoModel() {
    // 'shift' is the id, 3 the default, min/max end up in field.meta
    shift = integer('shift', 3, min: 1, max: 25);
  }
  late final ToolField<int> shift;
}

void main() {
  final m = DemoModel();
  print(m.shift.id);            // shift
  print(m.shift.value);         // 3        (ValueNotifier: the current value)
  print(m.shift.defaultValue);  // 3
  print(m.shift.meta.kind);     // FieldKind.integer
  print(m.shift.meta.max);      // 25
  print(m.shift.isDefault);     // true

  m.shift.value = 7;            // notifies the field's listeners and the model
  print(m.shift.isDefault);     // false
  print(m.shift.toJson());      // 7        (what the storage keeps)
  print(m.shift.toWire());      // "7"      (what the link carries)

  m.shift.reset();              // back to the default value 3
  m.dispose();                  // releases all fields
}
```

#### Lebenszyklus eines Feldes

| Phase | Was passiert |
|---|---|
| Erzeugen | Der Konstruktor des Modells ruft die Fabrik. Das Feld hat den Standardwert und keinen Hörer. Die Fabrik prüft die ID (Muster, eindeutig, kein Präfix `_`) per `assert`. |
| Wiederherstellen | Der Host ruft `model.restore(map)` mit dem Startzustand (Link, `last`, Tab). Je Feld läuft `fromJson`. Das Feld bleibt gültig, auch bei Unsinn in den Daten. |
| Benutzen | Ein Widget schreibt `field.value = x`. Das Feld benachrichtigt seine Hörer, das Modell benachrichtigt seine Hörer, der Host startet den Speicher-Timer. |
| Zurücksetzen | `field.reset()` setzt den Standardwert, `model.reset()` alle Felder. |
| Freigeben | `model.dispose()` gibt alle Felder frei, wenn das Tool geschlossen wird. |

#### Wie ein Widget an ein Feld gebunden wird

Jedes Eingabe-Widget aus `ui_kit/` nimmt genau **ein** `field:`. Die Parameter `value:` und `onChanged:` gibt es nicht. Das Widget liest `field.value`, schreibt `field.value = x` und hält keinen eigenen Wert. Grenzen und Auswahllisten holt es sich aus dem Feld, nicht aus einem zweiten Parameter.

```dart
// Binding: pass the field, nothing else. min/max come from field.meta,
// the choices of the segment control come from ChoiceField.values.
GcwChoice.enumField(
  field: m.mode,                       // ChoiceField<CaesarMode>
  label: context.l10n.commonMode,
  labelOf: (v) => v == CaesarMode.encrypt ? context.l10n.commonEncrypt : context.l10n.commonDecrypt,
),
GcwNumberInput(
  field: m.shift,                      // ToolField<int>, min 1, max 25 in meta
  label: context.l10n.toolCaesarShift,
),
GcwTextInput(
  field: m.input,                      // ToolField<String>
  label: context.l10n.toolCaesarInput,
),
```

Die Bausteine hören selbst auf ihr Feld. Eigene Teile einer View, die vom Wert eines Feldes abhängen (zum Beispiel ein bedingtes zweites Feld), baut man mit `ListenableBuilder` oder `ValueListenableBuilder`. Beide bauen nur ihren Teilbaum neu, wenn sich der Notifier ändert:

```dart
// A view part that depends on a field value: rebuild only this subtree.
// m.key exists in every mode and keeps its value while it is hidden.
input: (context, m) => ListenableBuilder(
  listenable: m.mode,                          // a ChoiceField is a Listenable
  builder: (context, _) => Column(children: [
    GcwChoice.enumField(field: m.mode, label: context.l10n.commonMode, labelOf: modeLabel(context)),
    GcwTextInput(field: m.input, label: context.l10n.commonInput),
    if (m.mode.value == VigenereMode.withKey)
      GcwTextInput(field: m.key, label: context.l10n.toolVigenereKey),
  ]),
),

// The same with ValueListenableBuilder, when you need the value itself:
ValueListenableBuilder<int>(
  valueListenable: m.shift,
  builder: (context, shift, _) => Text(context.l10n.toolCaesarSummary(shift)),
),
```

> **Achtung:** Alle Felder existieren in jedem Modus (FW-6). Ein Feld, das nur in einem Modus sichtbar ist, wird trotzdem im Konstruktor deklariert. Die View blendet es aus. Es erst bei Bedarf zu erzeugen, würde Speicherung, Link und Tests brechen.

#### Was automatisch aus einem Feld entsteht

Jede Deklaration wirkt an sechs Stellen, ohne dass das Tool etwas dafür schreibt:

| Wirkung | Wie |
|---|---|
| Speichern ("Fortsetzen") | `model.snapshot()` sammelt `{id: toJson()}` aller Felder; der Host schreibt es als `last` |
| Verlauf | derselbe Snapshot, gefiltert nach `shareable` und `sensitive` |
| Link-Parameter | Parametername = Feld-ID, Wert = `toWire()` (siehe [`ToolLink`](#toollink)) |
| Tab-Kopie | der Snapshot des Tabs; "Tab kopieren" legt einen zweiten Tab mit gleichem Stand an |
| Web-API-Beschreibung | `ToolLink.describe(model)` liefert je Feld Name, Art, Standard, Grenzen, Auswahlwerte |
| Tests | Testfälle nennen Felder über die ID (`inputs: {'shift': 5}`); Rundlauftests laufen über alle Felder |

#### Was `snapshot()` ergibt

```dart
// A caesar model after the user typed "Hello", chose decrypt and shift 5
final m = CaesarModel();
m.input.value = 'Hello';
m.mode.value = CaesarMode.decrypt;
m.shift.value = 5;

final data = m.snapshot();
print(jsonEncode(data));
// {"input":"Hello","mode":"decrypt","shift":5}
//   - the enum is stored by its name, never by its index
//   - every field is in the snapshot, also fields that still have their default value

// Restoring is the same in reverse. Unknown keys are ignored, missing fields keep their value.
final copy = CaesarModel()..restore(data);
print(copy.shift.value);   // 5
```

Der Snapshot enthält **alle** Felder, auch solche mit Standardwert. Der Link enthält dagegen nur Felder, die vom Standard abweichen.

#### Der Link, der daraus entsteht

```dart
// Same model as above. mode=decrypt and shift=5 differ from the defaults, input too.
final uri = ToolLink.encode(caesarTool, m);
print(uri);    // /tool/caesar?input=Hello&mode=decrypt&shift=5

// With https://gcwizard.net in front, this is the share link:
//   https://gcwizard.net/tool/caesar?input=Hello&mode=decrypt&shift=5
// Parameter names are the field ids. There is no mapping table.

// If shift is back at its default, it disappears from the link:
m.shift.reset();
print(ToolLink.encode(caesarTool, m));    // /tool/caesar?input=Hello&mode=decrypt
```

#### Regeln für Feld-IDs

| Regel | Grund |
|---|---|
| Muster `^[a-z][a-z0-9_]*$` (Kleinbuchstaben, Ziffern, Unterstrich; beginnt mit einem Buchstaben) | gültiger Parametername in Adresse und JSON |
| eindeutig je Modell | zwei Felder mit gleicher ID würden sich im Snapshot überschreiben; `assert` beim Erzeugen |
| beginnt nie mit `_` | `_tab` und `_resume` sind lokale Router-Parameter und werden vor dem Start entfernt |
| stabil | gespeicherte Stände und geteilte Links enthalten die ID. Umbenennen geht nur mit Migration der gespeicherten Stände |
| bei Tools mit Web-API: der alte Parametername (`input`, `key`, `mode`, `a`, `lang`, `content`) | alte Links bleiben gültig. Die Tabelle steht in `09-tools.md` §8 |

> **Hinweis:** `tab` und `resume` ohne Unterstrich sind als Feld-ID erlaubt. Der Router-Parameter heißt `_tab`, das Feld `tab` ist ein anderer Name.

#### Standardwert, `reset` und `isDefault`

- Der Standardwert ist der Wert, den ein leeres Tool zeigt. Er wird bei der Deklaration festgelegt (`integer('shift', 3, …)` hat den Standard 3, `text('input')` den leeren Text).
- `reset()` setzt ein Feld auf den Standardwert. `model.reset()` tut das für alle Felder; der "Zurücksetzen"-Knopf des Rahmens ruft es.
- `isDefault` vergleicht **nach Inhalt**: zwei Listen mit gleichen Elementen sind gleich, auch wenn es verschiedene Objekte sind. Records vergleichen sich bereits nach Wert. Der Link lässt Felder mit `isDefault` weg, und `model.isPristine` ("nichts geändert") ist wahr, wenn jedes Feld `isDefault` ist.
- `encodeDefault()` liefert den Standardwert JSON-sicher (ein Enum als sein `name`, ein `DateTime` als Text). Die Web-API-Beschreibung nutzt ausschließlich diesen Wert.

#### Ungültige Werte fallen auf den Standard zurück

`fromJson` und `fromWire` **werfen nie**. Kommt aus einem Link, einem alten Verlaufseintrag oder einer Sicherung ein Wert, der nicht passt, setzt das Feld seinen Standardwert. Es gibt keine Fehlerseite und keine Ausnahme.

| Eingabe | Feld | Ergebnis |
|---|---|---|
| `shift=abc` | `integer('shift', 3, min: 1, max: 25)` | `3` (kein ganzzahliger Text) |
| `shift=40` | dasselbe | `3` (außerhalb `min`/`max`) |
| `mode=zzz` | `choice('mode', …, CaesarMode.encrypt)` | `encrypt` (unbekannter Name) |
| `foo=1` (kein solches Feld) | | nichts ändert sich |
| `alphabet=normal` | `pick(…, legacyNames: {'normal': 'forward'})` | `forward` (Altname wird abgebildet) |

#### `sensitive` und `shareable`

Zwei Schalter in den Metadaten steuern, wohin ein Wert gelangen darf:

| Schalter | Standard | Wirkung |
|---|---|---|
| `shareable: false` | `true` | Der Wert bleibt aus Link und Verlauf heraus. Er bleibt in `last` und in der Tab-Kopie erhalten. |
| `sensitive: true` | `false` | Der Wert bleibt aus `last`, Tab-Speicher, Link und (ohne Schalter) Verlauf heraus. Er lebt nur im Arbeitsspeicher des Tabs und fehlt nach einem Neustart. |

Ein typischer Fall ist der Schlüssel einer Verschlüsselung (zum Beispiel das HMAC-Schlüsselfeld der Hash-Familie):

```dart
// A key must never end up in a shared link, in "continue" storage or in the history.
class HmacModel extends ToolModel {
  HmacModel() {
    message = text('input');
    algorithm = pick('algorithm', const ['sha256', 'sha512'], 'sha256');
    key = text('key', sensitive: true);            // never in link, last or tab storage
    notes = text('notes', shareable: false);       // kept in last/tab, but not in link or history
  }
  late final ToolField<String> message, key, notes;
  late final PickField algorithm;
}

// Effect:
final m = HmacModel()..message.value = 'abc'..key.value = 'secret';
m.snapshot();                           // {input: abc, algorithm: sha256, notes: }  - no key
m.snapshot(includeSensitive: true);     // key included (history only if the user enabled it)
m.sensitiveSnapshot();                  // {key: secret}  - held in memory by the open tab
ToolLink.encode(hmacTool, m);           // /tool/hmac?input=abc  - no key
```

> **Achtung:** Die Abwehr liegt im **Erzeugen** eines Links. Steht ein Wert für ein `sensitive`-Feld in einer fremden Adresse, setzt `ToolLink.apply` ihn beim Öffnen trotzdem. Das ist gewollt: Lesen bleibt tolerant, Schreiben ist streng.

#### Was KEIN Feld ist

| Ding | Warum kein Feld | Wohin stattdessen |
|---|---|---|
| Ergebnis (verschlüsselter Text, Tabelle, Berechnung) | Ein Ergebnis folgt aus den Feldern. Würde man es speichern, könnte es veralten. | Getter im Modell oder reine Funktion in `logic/` |
| Ansichtszustand (Scrollposition, aufgeklappter Abschnitt, Seite eines `GcwPager`, Suchtext in einer Liste) | gehört nicht zum Stand des Tools, wird nicht gespeichert und nicht geteilt | `ValueNotifier<T>` in der View |
| Datei, Bild, Audio | Binärdaten gehören nie in den Speicher oder in einen Link | [`ToolAssetSlot`](#toolassetslot) |
| Fortschritt eines laufenden Jobs | flüchtig, bricht beim Verlassen ab | `ToolJobController` im Modell (siehe [Fehlerbehandlung](11-konzepte-rahmen.md#8-fehlerbehandlung)) |

```dart
// View state that is NOT a field: a local ValueNotifier, owned by a State, disposed with it.
class _TableViewState extends State<TableView> {
  final ValueNotifier<bool> _expanded = ValueNotifier<bool>(false);   // not saved, not shared

  @override
  void dispose() {
    _expanded.dispose();            // always release what you created
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: _expanded,
        builder: (context, open, _) => GcwSection(
          title: context.l10n.commonDetails,
          child: open ? widget.details : const SizedBox.shrink(),
        ),
      );
}
```

#### Ein Anti-Pattern und seine Korrektur

Das folgende Modell sieht harmlos aus, verletzt aber fünf Regeln:

```dart
// WRONG - do not do this
class BadCaesarModel extends ToolModel {
  BadCaesarModel() {
    input = text('_input');                 // (1) id starts with '_': forbidden, assert fails
    shift = integer('shift', 3, min: 1, max: 25);
    result = text('result');                // (2) the result is stored as a field
    notifyListeners();                      // (3) notifies at start: the host sees a "change"
  }
  late final ToolField<String> input, result;
  late final ToolField<int> shift;
  ToolField<String>? key;                   // (4) created later, only in one mode

  void useKeyMode() {
    key = text('key');                      // (4) fields must exist in every mode, from the constructor
  }

  void recompute() {
    result.value = rotate(input.value, shift.value);   // (2) goes stale, ends up in link and history
  }
}
```

| Nr. | Fehler | Folge |
|---|---|---|
| 1 | ID mit `_` am Anfang | `assert` im Debug-Build; kollidiert mit lokalen Router-Parametern |
| 2 | Ergebnis als Feld, von Hand nachgeführt | Wird vergessen oder veraltet. Landet im Link, im Verlauf und im Speicher und blockiert "unverändert". |
| 3 | `notifyListeners()` im Konstruktor | Der Host hält jedes Öffnen für eine Änderung und überschreibt `last` |
| 4 | Feld wird erst später erzeugt | Es fehlt im Snapshot und im Link, bis es erzeugt wird. Die Beschreibung der Web-API ist unvollständig. |

Richtig:

```dart
// RIGHT - fields in the constructor, in every mode; the result is a getter
class CaesarModel extends ToolModel {
  CaesarModel() {
    input = text('input');
    shift = integer('shift', 3, min: 1, max: 25);
    key = text('key');                       // always exists; the view hides it when not needed
  }
  late final ToolField<String> input, key;
  late final ToolField<int> shift;

  // Derived on demand, never stored, can never be stale
  String get result => rotate(input.value, shift.value);
}
```

Spezifikation: 03-framework.md §2 (FW-9 bis FW-21), §11; `04-ui-kit.md` §1.2; `06-zustand.md` (Verlauf, `last`, Tabs).

## 3. Feldarten und Metadaten

### `FieldKind`: die neun Feldarten {#fieldkind}
`FieldKind` ist die Aufzählung der Feldarten. Sie hat genau die Werte `text`, `integer`, `decimal`, `flag`, `choice`, `pick`, `dateTime`, `stringList` und `keyValues`. Neue Werte werden nur am Ende ergänzt. Welche Art ein Feld hat, bestimmt die Fabrik, mit der es erzeugt wird.

| `FieldKind` | Fabrik | Dart-Typ | JSON (`toJson`) | Link (`toWire`) | Passendes Widget | Beispiel |
|---|---|---|---|---|---|---|
| `text` | `text('input')` | `String` | `"Hello"` | `Hello` | `GcwTextInput` | `input = text('input')` |
| `integer` | `integer('shift', 3, min: 1, max: 25)` | `int` | `5` | `5` | `GcwNumberInput` | Verschiebung |
| `decimal` | `decimal('brightness', 0, min: -1, max: 1)` | `double` | `0.5` | `0.5` | `GcwNumberInput.decimal` | Reglerwert |
| `flag` | `flag('show_sum', initial: true)` | `bool` | `true` | `true` | `GcwSwitch` | Schalter |
| `choice` | `choice('mode', CaesarMode.values, CaesarMode.encrypt)` | `E extends Enum` | `"decrypt"` (der `name`) | `decrypt` | `GcwChoice.enumField` | Modus mit wenigen Werten |
| `pick` | `pick('alphabet', keys, 'forward')` | `String` (Schlüssel) | `"forward"` | `forward` | `GcwChoice.pickField` | Auswahl aus einer Datenliste |
| `dateTime` | `dateTime('date', initial)` | `DateTime` | `"2024-05-01T00:00:00.000Z"` (UTC) | derselbe Text | `GcwDateTimeInput` | Datum und Uhrzeit |
| `stringList` | `stringList('items')` | `List<String>` | `["a","b"]` | `["a","b"]` (JSON-Text) | `GcwListEditor` | Liste von Wörtern |
| `keyValues` | `keyValues('map')` | `List<(String, String)>` | `[["a","b"]]` | `[["a","b"]]` (JSON-Text) | `GcwListEditor` | Zuordnungstabelle |

Fehlerfälle beim Dekodieren (alle ergeben den Standardwert):

| Art | Wann der Standardwert gilt |
|---|---|
| `text`, `flag` | nie (jeder Text ist ein Text; bei `flag` zählt nur `true`) |
| `integer` | Text nicht ganzzahlig, Wert außerhalb `min`/`max` |
| `decimal` | Text keine Zahl (Grenzen werden beim Dekodieren nicht geprüft) |
| `choice` | unbekannter `name` |
| `pick` | weder Schlüssel noch Altname |
| `dateTime` | Text kein ISO-8601 |
| `stringList`, `keyValues` | kein JSON, keine Liste, bei `keyValues` ein Element nicht der Länge 2 (das **ganze** Feld fällt dann auf den Standard) |

```dart
// One of each kind in one model (shortened). All parameters after the positional ones are named and optional.
class DemoModel extends ToolModel {
  DemoModel() {
    text1   = text('input');                                        // FieldKind.text
    count   = integer('count', 10, min: 1, max: 100);               // FieldKind.integer
    ratio   = decimal('ratio', 0.5, min: 0, max: 1);                // FieldKind.decimal
    upper   = flag('upper', initial: true);                         // FieldKind.flag
    mode    = choice('mode', DemoMode.values, DemoMode.encode);     // FieldKind.choice
    alpha   = pick('alphabet', const ['latin', 'greek'], 'latin');  // FieldKind.pick
    when    = dateTime('when', DateTime.utc(2024, 5, 1));           // FieldKind.dateTime
    words   = stringList('words');                                  // FieldKind.stringList
    pairs   = keyValues('pairs');                                   // FieldKind.keyValues
  }
  late final ToolField<String> text1;
  late final ToolField<int> count;
  late final ToolField<double> ratio;
  late final ToolField<bool> upper;
  late final ChoiceField<DemoMode> mode;
  late final PickField alpha;
  late final ToolField<DateTime> when;
  late final ToolField<List<String>> words;
  late final ToolField<List<(String, String)>> pairs;
}
```

> **Tipp:** `choice` oder `pick`? Wenige feste Werte, die im Code ein Enum sind (Modus, Richtung), sind `choice`. Eine Datenliste (Alphabete, Codebücher, mehr als etwa 12 Einträge oder zur Laufzeit gebaut) ist `pick`.

### `FieldMeta`: Metadaten eines Feldes {#fieldmeta}
`FieldMeta` ist ein unveränderliches Objekt, das jedes Feld in `field.meta` trägt. Die Fabriken füllen es aus ihren Parametern. Widgets und die Web-API-Beschreibung lesen es.

| Eigenschaft | Typ | Bedeutung |
|---|---|---|
| `kind` | `FieldKind` | Art des Feldes |
| `min`, `max` | `num?` | Grenzen bei `integer` und `decimal`; `null`, wenn es keine gibt |
| `choices` | `List<String>` | Auswahlwerte bei `choice` und `pick`, nie Anzeigetexte; sonst leer |
| `shareable` | `bool` | Standard `true`; `false` hält den Wert aus Link und Verlauf |
| `sensitive` | `bool` | Standard `false`; `true` hält den Wert aus `last`, Tabs, Link und Verlauf |

```dart
// Reading metadata (core/tool/tool_model.dart)
@immutable
class FieldMeta {
  const FieldMeta({required this.kind, this.min, this.max, this.choices = const [],
      this.shareable = true, this.sensitive = false});
  final FieldKind kind;
  final num? min, max;
  final List<String> choices;
  final bool shareable;   // in share link and history
  final bool sensitive;   // never in link, never in last/tabs storage; in history only on request
}

// A widget never needs a second parameter for the limits:
final shift = model.shift;                 // ToolField<int>
print(shift.meta.min);                     // 1
print(shift.meta.max);                     // 25
print(shift.meta.kind == FieldKind.integer);   // true
```

### `ChoiceField`: Auswahl aus einem Enum {#choicefield}
`ChoiceField<E extends Enum>` ist die Rückgabe von `choice`. Es ist ein `ToolField<E>` mit der zusätzlichen Eigenschaft `values`. `GcwChoice.enumField(field: …)` liest die Werte aus dem Feld; an der Aufrufstelle gibt es keine zweite Liste. Gespeichert und verlinkt wird der `name` des Enum-Wertes, **nie der Index**. Dadurch bleibt ein Link gültig, wenn jemand die Reihenfolge der Enum-Werte ändert.

```dart
enum CaesarMode { encrypt, decrypt }

class CaesarModel extends ToolModel {
  CaesarModel() {
    // (id, all values, initial value)
    mode = choice('mode', CaesarMode.values, CaesarMode.encrypt);
  }
  late final ChoiceField<CaesarMode> mode;
}

// Usage
print(m.mode.values);         // [CaesarMode.encrypt, CaesarMode.decrypt]
m.mode.value = CaesarMode.decrypt;
print(m.mode.toJson());       // decrypt   (the name, never the index)
m.mode.fromWire('decrypt');   // sets decrypt
m.mode.fromWire('zzz');       // unknown name: falls back to the default, encrypt
```

> **Achtung:** Enum-Werte umbenennen verhält sich wie eine Feld-ID umbenennen: gespeicherte Stände und Links mit dem alten Namen fallen auf den Standardwert.

### `PickField`: Auswahl aus einer Schlüsselliste {#pickfield}
`PickField` ist die Rückgabe von `pick`. Es ist ein `ToolField<String>` mit `keys` (die erlaubten Schlüssel) und `legacyNames` (Abbildung eines alten Wertes auf einen neuen Schlüssel). Gespeichert wird der **Schlüssel**, nie der Anzeigetext, denn der Anzeigetext hängt von der Sprache ab. `meta.choices` enthält die Schlüssel. Das Widget (`GcwChoice.pickField`) bekommt die Anzeigetexte über `labelOf`.

```dart
class LetterValuesModel extends ToolModel {
  LetterValuesModel() {
    input = text('input');
    alphabet = pick(
      'alphabet',
      const ['forward', 'reverse'],            // the keys that are stored and linked
      'forward',                               // initial key
      // old web API values -> new keys; used when an old link or stored state is read
      legacyNames: const {'normal': 'forward', 'rev': 'reverse'},
    );
  }
  late final ToolField<String> input;
  late final PickField alphabet;
}

// In the view: the key is translated to a localized label only for display
GcwChoice.pickField(
  field: m.alphabet,
  label: context.l10n.toolAlphabetValuesAlphabet,
  labelOf: (key) => alphabetLabel(context.l10n, key),
)

// Reading old data
m.alphabet.fromWire('normal');    // legacy name: becomes 'forward'
m.alphabet.fromWire('unknown');   // neither key nor legacy name: default 'forward'
```

Spezifikation: 03-framework.md §2 (FW-9, FW-10, FW-17, FW-18 und die Tabelle der Kodierung je Art).

## 4. Das Modell

### `ToolModel`: Felder und abgeleitete Ergebnisse {#toolmodel}
`ToolModel` ist die Basisklasse für den Zustand eines Tools. Es erweitert `ChangeNotifier` (ein Flutter-Objekt, das Hörer benachrichtigt). Jede Änderung eines Feldes benachrichtigt das Modell. Ein Modell hat drei Aufgaben:

1. **Felder registrieren.** Im Konstruktor ruft es die Fabriken auf. Jede Fabrik legt das Feld an und trägt es in `fields` ein.
2. **Ergebnisse ableiten.** Getter berechnen das Ergebnis aus den Feldern. Ein gespeichertes Ergebnis gibt es nicht.
3. **Zustand herausgeben und annehmen.** `snapshot` und `restore` lesen und schreiben alle Felder.

| Mitglied | Aufgabe |
|---|---|
| `fields` | alle Felder (unveränderliche Liste) |
| Fabriken `text`, `integer`, `decimal`, `flag`, `choice`, `pick`, `dateTime`, `stringList`, `keyValues` | erzeugen und registrieren Felder |
| `isPristine` | wahr, wenn jedes Feld den Standardwert hat. Geladene Assets zählen nicht. |
| `preview` | erster nichtleerer, nicht sensibler Text-Feldwert, getrimmt und auf 80 Zeichen gekürzt; `''`, wenn keiner existiert. Erscheint im Verlauf und auf der Tab-Karte. |
| `snapshot({includeSensitive = false, shareableOnly = false})` | `{id: toJson()}` aller Felder, die die beiden Filter durchlassen |
| `sensitiveSnapshot()` | nur die Werte der sensiblen Felder |
| `unsharedFieldIds` | IDs aller Felder mit `shareable: false` |
| `restore(Map)` | ruft je enthaltener Feld-ID `fromJson`; unbekannte Schlüssel werden ignoriert, fehlende Felder behalten ihren Wert |
| `reset()` | setzt alle Felder auf den Standard |
| `assets`, `asset(slot)` | registrierte `ToolAssetSlot`s |
| `applyExtra(Object extra)` | nimmt eine Übergabe aus dem Arbeitsspeicher eines anderen Tools an (Standard: ignorieren) |
| `dispose()` | gibt alle Felder und Slots frei |

Ein Modell kennt **keinen** `BuildContext` und bekommt keine Dienste: `createModel` hat keine Parameter. Dienste holt die View über `*Scope`. Ein Modell ruft `notifyListeners` nur bei einer Änderung durch Nutzer oder Aktion, nie beim Start.

Das Ergebnis ist ein Getter. Fehler sind Werte vom Typ `Result<T>`: entweder `Ok(wert)` oder `Err(ausnahme)`. Die Ausgabe (`GcwResultArea`) zeigt beides passend an. Das Konzept steht auf der Seite [Rahmen und Betrieb](11-konzepte-rahmen.md#8-fehlerbehandlung).

```dart
// lib/tools/cryptography/caesar/model.dart - a complete model with comments
import 'package:gc_wizard/core/error/app_exception.dart';
import 'package:gc_wizard/core/error/result.dart';
import 'package:gc_wizard/core/tool/tool_model.dart';
import 'package:gc_wizard/tools/cryptography/caesar/logic/caesar.dart';

enum CaesarMode { encrypt, decrypt }

class CaesarModel extends ToolModel {
  CaesarModel() {
    // All fields are declared here, in every mode. Ids are the old web API names.
    input = text('input');
    mode = choice('mode', CaesarMode.values, CaesarMode.encrypt);
    shift = integer('shift', 3, min: 1, max: 25);
  }

  late final ToolField<String> input;
  late final ChoiceField<CaesarMode> mode;
  late final ToolField<int> shift;

  /// Derived on every read: never stored, never stale.
  /// Empty input is a neutral error: the output shows nothing, not an error box.
  Result<String> get result {
    if (input.value.isEmpty) {
      return const Err(InvalidInputException(fieldId: 'input', problem: InputProblem.empty));
    }
    final amount = mode.value == CaesarMode.encrypt ? shift.value : -shift.value;
    return Ok(rotate(input.value, amount));
  }
}

// Behavior you get for free from ToolModel:
//   model.isPristine        true until the user changes a field
//   model.preview           'Hello' after typing Hello (first non-empty, non-sensitive String)
//   model.snapshot()        {input: Hello, mode: encrypt, shift: 3}
//   model.restore({...})    tolerant: unknown keys ignored, invalid values -> defaults
//   model.reset()           all fields back to their defaults
//   model.dispose()         called by ToolHost when the tool is closed
```

#### Übergabe aus einem anderen Tool: `applyExtra`

Ein Tool gibt Objekte, die nicht in eine Adresse passen (eine Kartenanfrage, ein Bild), über `ToolHost.extra` weiter. Das Zielmodell nimmt sie in `applyExtra` an. `extra` wird nie gespeichert und ist nach F5 weg.

```dart
// A target model that accepts a handover from another tool (memory only)
class OpenMapModel extends ToolModel {
  OpenMapModel() {
    content = text('content');          // old web API name; the link carries the map data
  }
  late final ToolField<String> content;
  MapRequest? request;                  // not a field: lives in memory, not in the link

  @override
  void applyExtra(Object extra) {
    if (extra is MapRequest) {
      request = extra;                  // the host calls this once, before it attaches its listener
    }                                   // anything else is ignored
  }
}
```

### `ToolAssetSlot`: Binärdaten im Arbeitsspeicher {#toolassetslot}
Dateien, Bilder und Audio sind kein Feld. Sie liegen in einem `ToolAssetSlot`, der nur im Arbeitsspeicher der Sitzung lebt. Ein Slot ist ein `ValueNotifier<ToolAsset?>`. Das `ToolAsset` trägt `slot`, `name` (nur der Dateiname, nie ein Pfad), `mime` und `bytes`.

| Regel | Wert |
|---|---|
| Binärdaten im `KeyValueStore`, Verlauf, `last`, Tab oder Sicherung | nie |
| Größe je Slot | höchstens `maxBytes`, Standard 25 MiB; `load(asset)` liefert sonst `false` und behält den alten Wert |
| Budget je Sitzung | 128 MiB; Überschreitung zeigt einen Hinweis (`AppException`), keinen Absturz |
| Was gespeichert wird | nur ein `AssetHint(slot, name, mime, size)` |
| Nach dem Wiederherstellen | der Rahmen setzt `slot.expected`; die UI zeigt "Datei erneut wählen: Name (Größe)". Es gibt kein automatisches Öffnen. |
| "Tab kopieren" | kopiert nicht die Bytes, nur `expected` |

```dart
// A model with one asset slot and two parameters (excerpt of image_colorcorrections)
class ColorCorrectionModel extends ToolModel {
  ColorCorrectionModel() {
    // asset() registers the slot with the model and returns it
    image = asset(ToolAssetSlot('image', accept: const ['image/png', 'image/jpeg']));
    brightness = decimal('brightness', 0, min: -1, max: 1);   // parameters ARE fields
    contrast = decimal('contrast', 0, min: -1, max: 1);
  }
  late final ToolAssetSlot image;                // bytes: memory only
  late final ToolField<double> brightness, contrast;
}

// Loading from a picker result (done by GcwFileInput, shown here for clarity)
final ok = model.image.load(ToolAsset(
  slot: 'image', name: 'photo.png', mime: 'image/png', bytes: bytes,   // name only, never a path
));
if (!ok) {
  // too large: the old value is kept, the frame shows a hint
}
// A model that only has a loaded image is still isPristine: it creates no history entry.
```

Spezifikation: 03-framework.md §3 (FW-22 bis FW-37), §3.1 (FW-38 bis FW-43).

## 5. Die Definition

### `ToolDefinition`: die vollständige Beschreibung {#tooldefinition}
`ToolDefinition<M>` beschreibt ein Tool vollständig: Identität, Texte, Modell, Körper und Eigenschaften. Aus ihr entstehen Eintrag, Route und Menü. Sie liegt in `definition.dart` des Tool-Ordners.

| Feld | Typ | Standard | Bedeutung |
|---|---|---|---|
| `id` | `String` | Pflicht | stabil, `^[a-z][a-z0-9_]*$`, über alle Definitionen, Aliase und Gruppen eindeutig |
| `category` | `ToolCategory` | Pflicht | genau eine Kategorie |
| `texts` | `ToolTexts Function(AppLocalizations)` | Pflicht | lokalisierte Texte (siehe [`ToolTexts`](#tooltexts)) |
| `createModel` | `M Function()` | Pflicht | erzeugt ein neues Modell; ohne Parameter |
| `body` | `ToolBody<M>` | Pflicht | `FormBody` oder `CustomBody` |
| `kind` | `ToolKind` | `form` | `form`, `selection`, `symbolTable`, `custom` |
| `requires` | `Set<Capability>` | leer | Fähigkeiten, ohne die das Tool nichts zeigt (Hinweis statt Inhalt) |
| `optional` | `Set<Capability>` | leer | Fähigkeiten, ohne die eine Aktion deaktiviert ist (siehe [`Capability`](#capability)) |
| `isBeta` | `bool` | `false` | Beta-Kennzeichnung |
| `aliases` | `List<String>` | leer | alte IDs, alte `longId`, Deeplink-Namen |
| `placement` | `ToolPlacement` | `catalog` | wo das Tool erreichbar ist |
| `subRoutes` | `List<ToolSubRoute<M>>` | leer | Unterseiten desselben Modells |
| `licenses` | `List<ToolLicense>` | leer | Quellenangaben |
| `icon` | `IconData?` | `null` | Symbol |
| `allowTabs` | `bool` | `true` | `false` entfernt "In neuem Tab öffnen" und "Tab kopieren" |
| `menuItems` | `List<ToolMenuItem<M>>` | leer | tool-eigene Menüeinträge |
| `showHelp` | `bool` | `true` | `false` unterdrückt den Handbuch-Eintrag im Tool-Menü |

Die **Kategorien** (`ToolCategory`): `cryptography`, `coordinates`, `scienceAndTechnology`, `imagesAndFiles`, `games`, `generalCodebreakers`, `formulaSolver`, `symbolTables`, `misc`. Jede außer `formulaSolver` hat eine Auswahlseite `category_<snake_case>`.

**Lizenzen** (`ToolLicense`) sind eine sealed Klasse mit elf Untertypen: `OnlineArticle`, `Font`, `PortedCode`, `Image`, `PrivatePermission`, `OnlineBook`, `CodeLibrary`, `OfflineBook`, `API`, `OfflineArticle`, `File`. Die Daten sind Code-Daten (Eigennamen, Titel, URLs), keine ARB-Texte.

**Unterseiten** (`ToolSubRoute(path, builder)`) sind Seiten **desselben** Modells, relativ zu `/tool/<id>/` (zum Beispiel `element/:key`). Werte an ein **anderes** Tool gehen über `ToolLink` oder `ToolHost.extra`, nie über eine Navigator-Route.

**Menüeinträge** (`ToolMenuItem(label, icon, onSelected, enabled)`) stehen in der Definition, nie in der View. Der Rahmen zeigt sie im Tool-Menü zuerst. Fehler meldet `onSelected` als `AppException`.

`ToolDefinition.copyWith` kopiert jedes Feld. Testumhüllungen und Familien nutzen es.

```dart
// lib/tools/cryptography/caesar/definition.dart - all common properties, commented
final caesarTool = ToolDefinition<CaesarModel>(
  id: 'caesar',                                   // stable; also the route /tool/caesar
  category: ToolCategory.cryptography,            // exactly one category
  aliases: const ['Caesar_caesar'],               // old longId: old links and favourites still resolve
  texts: (l) => ToolTexts(
    title: l.toolCaesarTitle,
    description: l.toolCaesarDescription,
    example: l.toolCaesarExample,
    keywords: l.toolCaesarKeywords,
  ),
  createModel: CaesarModel.new,                   // no parameters, no services
  body: FormBody<CaesarModel>(/* see section 7 */ output: (context, m) => GcwResult(text: '')),
  isBeta: false,
  allowTabs: true,                                // tab entries appear if the setting "Tabs" is on, too
  showHelp: true,                                 // handbook entry in the tool menu
  licenses: const [
    OnlineArticle(
      author: 'Example Author',
      title: 'Caesar cipher',
      sourceUrl: 'https://example.org/caesar',
    ),
  ],
  menuItems: [
    ToolMenuItem<CaesarModel>(
      label: (l) => l.toolCaesarMenuBruteForce,
      icon: Icons.manage_search,
      onSelected: (context, m) async { /* errors are reported as AppException */ },
      enabled: (m) => m.input.value.isNotEmpty,    // null would mean: always enabled
    ),
  ],
);
```

### `ToolTexts`: Titel, Beschreibung, Suchbegriffe {#tooltexts}
`ToolTexts` bündelt die vier lokalisierten Texte eines Tools: `title`, `description`, `example` (Standard `''`) und `keywords` (Standard `''`). Die Definition liefert sie über eine Funktion `ToolTexts Function(AppLocalizations)`. Es gibt keinen Zugriff über String-Schlüssel, nur über die erzeugten Getter. Die Suche durchsucht `title`, `keywords`, `id` und Aliase, nicht die Beschreibung.

```dart
// definition.dart: the texts come from the generated AppLocalizations getters
texts: (l) => ToolTexts(
  title: l.toolCaesarTitle,                // list, search, title bar
  description: l.toolCaesarDescription,    // list row and info sheet
  example: l.toolCaesarExample,            // optional: "Hello -> Khoor"
  keywords: l.toolCaesarKeywords,          // searchable: "caesar rotation shift substitution"
),
```

```json
// lib/core/l10n/arb/app_en.arb (excerpt): key rule tool<Id>Title / Description / Example / Keywords
{
  "toolCaesarTitle": "Caesar cipher",
  "toolCaesarDescription": "Shifts every letter by a fixed number of places.",
  "toolCaesarExample": "Hello → Khoor (shift 3)",
  "toolCaesarKeywords": "caesar rotation shift substitution"
}
```

### `ToolPlacement`: wo ein Tool erreichbar ist {#toolplacement}
`ToolPlacement` hat drei Werte:

| Wert | Bedeutung | Beispiel |
|---|---|---|
| `catalog` | gelistet und durchsuchbar (Standard) | `caesar` |
| `appMenu` | nur über das Menü erreichbar | `settings_general`, `mainmenu_about`, `licenses` |
| `linkOnly` | nur über Link oder Übergabe erreichbar | `clipboard_editor`, `iau_constellation_single` |

Die Registry zählt nur `catalog`-Tools in Listen und Suche (`tools`). Die App-Seiten (Einstellungen, Über, Lizenzen) sind Definitionen mit `kind: custom`, `CustomBody(reason: 'app page')` und Kategorie `misc`.

Spezifikation: 03-framework.md §4 (FW-44 bis FW-65).

## 6. Der Eintrag und das Nachladen

### `ToolEntry`: der leichte Teil eines Tools {#toolentry}
Die Startseite, die Liste und die Suche brauchen von einem Tool nur Titel, Kategorie und Aliase, nicht sein Modell und seine View. Bei über tausend Tools wäre alles zu laden zu groß, vor allem im Web. Deshalb gibt es `ToolEntry`: den leichten Teil der Definition, der beim Start immer geladen ist, plus eine Funktion `load`, die den Rest nachlädt.

| Im Eintrag (sofort) | In der Definition (beim Öffnen nachgeladen) |
|---|---|
| `id`, `category`, `texts`, `kind`, `placement`, `aliases`, `requires`, `isBeta`, `icon`, `subRoutePaths`, `allowTabs`, `load` | Modell, Körper (`FormBody`/`CustomBody`), `createModel`, `licenses`, `menuItems`, Builder der Unterseiten, `logic/` |

Der Generator `tool/gen_tool_entries.dart` erzeugt die Einträge. Er schreibt `lib/tools/generated/tool_entries.g.dart` mit **einem Eintrag je Tool, Familienmitglied und Symboltabelle**. Die Texte stammen aus `tools/id_map.csv` und der Schlüsselregel `tool<Id>Title/Description/Example/Keywords`. Die Datei wird nie von Hand geändert.

```dart
// lib/tools/generated/tool_entries.g.dart - GENERATED, never edit by hand (excerpt)
import '../cryptography/caesar/definition.dart' deferred as t_caesar;   // loaded on demand (web)

final entries = <ToolEntry>[
  ToolEntry(
    id: 'caesar',
    category: ToolCategory.cryptography,
    aliases: const ['Caesar_caesar'],
    texts: (l) => ToolTexts(title: l.toolCaesarTitle, description: l.toolCaesarDescription),
    // the only place that touches tool code: runs when the user opens the tool
    load: () async {
      await t_caesar.loadLibrary();       // downloads the part file in the web build; instant in the app
      return t_caesar.caesarTool;         // the ToolDefinition
    },
  ),
  // ... one entry per tool, family member and symbol table
];

// In tests and for app pages there is no generator: wrap a loaded definition
final entry = ToolEntry.eager(caesarTool);    // load returns the definition at once
```

Regeln für das Nachladen:

| Regel | Folge |
|---|---|
| Aus `core/`, `ui_kit/` und `app/` darf nur `tools/registry.dart`, `tools/generated/tool_entries.g.dart` und `tools/generated/selection_groups.g.dart` importiert werden | andere Importe würden den Tool-Code in die Startdatei ziehen |
| Tools importieren einander nie. Gemeinsamer Code liegt in `lib/tools/<kategorie>/_common/` | sonst entstehen versteckte Abhängigkeiten und das Nachladen ist wirkungslos |
| Verzögert wird nur im Web. In App (Android/iOS) und in Tests liefert `load` sofort. | Tests brauchen keine Wartezeiten |
| Mehrere Einträge einer Familie teilen dieselbe verzögerte Bibliothek | ein Download für alle Mitglieder |
| Ein Test lädt jeden Eintrag und vergleicht `texts`, `allowTabs`, `subRoutePaths`, `id` und `placement` mit der geladenen Definition | Eintrag und Definition laufen nicht auseinander |

Spezifikation: 03-framework.md §5 (FW-66 bis FW-76).

## 7. Körper und Layout

### `FormBody`: das Standardformular {#formbody}
`FormBody<M>` ist der Körper fast aller Tools. Er hat drei Fächer (Slots) und eine optionale Ergebniszeile. Jeder Slot ist eine Funktion `(BuildContext, M) → Widget`, die aus dem Modell die Widgets baut.

| Slot | Pflicht | Inhalt |
|---|---|---|
| `input` | nein | Eingabe: die Felder des Tools |
| `options` | nein | einklappbare Optionen, meist in `GcwSettings` mit einer Zusammenfassung |
| `output` | **ja** | Ergebnis |
| `resultSummary` | nein | `String? Function(M)`: eine Zeile, die auf dem Handy über der Tastatur festgehalten wird, solange getippt wird. `null` = keine Zeile. |

Ist `input` nicht gesetzt, baut `ToolPage` die Spalte aus den vorhandenen Teilen. So entstehen Tools nur mit Ausgabe, zum Beispiel Referenztabellen.

```dart
// definition.dart: a complete FormBody with all slots
body: FormBody<CaesarModel>(
  // Fach 1: the fields. Each widget binds ONE field via field:
  input: (context, m) => GcwStack(children: [
    GcwChoice.enumField(
      field: m.mode,
      label: context.l10n.commonMode,
      labelOf: (v) => v == CaesarMode.encrypt ? context.l10n.commonEncrypt : context.l10n.commonDecrypt,
    ),
    GcwTextInput(field: m.input, label: context.l10n.toolCaesarInput),
  ]),

  // Fach 2: collapsible settings; the summary is what you see while it is collapsed
  options: (context, m) => GcwSettings(
    summary: context.l10n.toolCaesarSummary(m.shift.value),
    children: [GcwNumberInput(field: m.shift, label: context.l10n.toolCaesarShift)],
  ),

  // Fach 3 (required): GcwResultArea shows Ok as result, Err as message or nothing (neutral error)
  output: (context, m) => GcwResultArea<String>(
    result: m.result,
    builder: (text) => GcwResult(text: text, monospace: true),
  ),

  // pinned above the keyboard on phones while typing; null when there is nothing to show
  resultSummary: (m) => m.result.when(ok: (t) => t, err: (_) => null),
),
```

### `CustomBody`: die ganze Fläche {#custombody}
`CustomBody<M>(builder, reason)` gibt dem Tool die ganze Fläche. Der Rahmen liefert nur Titelzeile, Zurück, Menü, Teilen und Fehlergrenze. `reason` ist ein Pflichtfeld: Es begründet, warum das Standardschema nicht reicht. Ist es leer, meldet die Registry `customWithoutReason`. Alle Tools mit `CustomBody` stehen auf der Seite [Ausnahme-Tools](61-ausnahmen-liste.md).

Das Tool passt sich mit **einer** View an die Fensterklasse an (`windowClassOf(context)`), nicht mit zwei Dateien.

| Wann `FormBody` | Wann `CustomBody` |
|---|---|
| Eingaben, Optionen, ein Ergebnis | Karte, Spielfeld, Editor, Zeichenfläche, Vollfläche |
| Layout durch `ToolPage` | eigenes Layout nach `WindowClass` |
| Standardfall | braucht Begründung und ein eigenes Testrezept |

```dart
// definition.dart: an exception tool. reason is mandatory and appears in the exception list.
body: CustomBody<ColorCorrectionModel>(
  reason: 'preview stays pinned while sliders scroll; output is an image, not a text result',
  builder: (context, m) {
    final preview = ColorCorrectionPreview(model: m);
    final controls = ColorCorrectionControls(model: m);
    // one view for every window class
    return switch (windowClassOf(context)) {
      WindowClass.compact => Column(children: [
          ConstrainedBox(                     // pinned preview, at most 40 % of the height
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.4),
            child: preview,
          ),
          Expanded(child: SingleChildScrollView(child: controls)),
        ]),
      _ => GcwFieldRow(                       // wide: preview and sliders side by side
          minChildWidth: 320,
          children: [preview, SingleChildScrollView(child: controls)],
        ),
    };
  },
),
```

### `ToolPage`: das Layout aus dem Körper {#toolpage}
`ToolPage<M>` baut aus einem `FormBody` und dem Modell die Seite. Das Tool bestimmt **was** angezeigt wird, `ToolPage` bestimmt **wo**. Der Host ruft `ToolPage` auf, ein Tool tut es nie selbst.

| Fensterklasse | Aufbau |
|---|---|
| `compact` | eine `ListView` mit Rand 16, 14, 16, 24. Reihenfolge Eingabe, Optionen, Ausgabe, dazwischen je 14 Abstand. Fehlende Slots entfallen samt Abstand. |
| `medium` / `expanded` | zwei unabhängig scrollende Spalten, zentriert, Höchstbreite 1240, Außenrand 22, Spaltenabstand 22. Links Eingabe und Optionen (14 Abstand), rechts die Ausgabe. |
| ohne `input` und `options` | die Ausgabe nutzt die volle Breite |
| `compact` mit Tastatur und `resultSummary` ungleich `null` | `PinnedResultBar(text:)` über der Tastatur: Karte mit einer Zeile und 48-dp-Kopierknopf |

Tool-Views verwenden keine festen Breiten oder Höhen und keine `Expanded`-Flex-Werte. `ToolPage` setzt die Schlüssel `tool_input`, `tool_options` und `tool_output` auf die Slots. Eingabe-Widgets tragen `field:<id>`; Tests finden Widgets darüber.

```dart
// core/layout/tool_page.dart (signature): used by ToolHost, not by tools
class ToolPage<M extends ToolModel> extends StatelessWidget {
  const ToolPage({super.key, required this.body, required this.model});
  final FormBody<M> body;
  final M model;
}

// What the host does with the two body types:
Widget content = switch (definition.body) {
  FormBody<M> b   => ToolPage<M>(body: b, model: model),      // standard layout
  CustomBody<M> b => b.builder(context, model),               // tool owns the area
};
```

### `WindowClass`: Breite entscheidet {#windowclass}
`WindowClass` ist die Aufzählung `compact`, `medium`, `expanded`. `windowClassOf(context)` liest die Fensterbreite: unter 600 dp ist es `compact`, unter 1100 dp `medium`, sonst `expanded`. Die Grenze 1100 dp ist ein Vorschlag, der beim Projektstart gemessen wird. Handy quer und Tablet quer fallen unter `medium`; kein Tool braucht ein eigenes Querformat. Navigation, Seitenleiste, Verlauf-Panel und Tab-Leiste gehören dem Rahmen, nicht dem Tool.

```dart
// core/layout/window_class.dart
enum WindowClass { compact, medium, expanded }
WindowClass windowClassOf(BuildContext context);

// In a CustomBody only. FormBody tools never ask for the window class.
final wide = windowClassOf(context) != WindowClass.compact;
```

Spezifikation: 03-framework.md §4.2 (FW-50 bis FW-54), §8 (FW-112 bis FW-123).

## 8. Zur Laufzeit

### `ToolRegistry`: das Verzeichnis aller Tools {#toolregistry}
`ToolRegistry` ist das unveränderliche Verzeichnis aller `ToolEntry`s. Sie wird einmal über `ToolRegistry.assemble(...)` gebaut und dabei geprüft. Es gibt kein `register(...)`. Sie liefert immer `ToolEntry`, nie `ToolDefinition`, und lädt dabei keinen Tool-Code.

| Mitglied | Liefert |
|---|---|
| `assemble(entries, definitions, sources, groups, symbolTables, reservedNames)` | baut und validiert. Produktiv kommen Tools als verzögerte `entries`; `definitions`, `sources` und `symbolTables` werden sofort zu `ToolEntry.eager` (Tests, App-Seiten). |
| `ToolRegistry.instance`, `install(r)` | die installierte Registry; `StateError`, wenn keine installiert ist |
| `all` | **alles**: Katalog-Tools, Auswahlseiten, App-Seiten. Alte Links laufen darüber. |
| `tools` | **nur Katalog-Tools** (`kind != selection && placement == catalog`). Listen, Suche und GUI-Suiten laufen darüber. |
| `byCategory(c)` | Einträge einer Kategorie (mit Auswahlseiten, ohne App-Seiten) |
| `ofKind(k)`, `membersOf(groupId)` | nach Art; Mitglieder einer Gruppe in deklarierter Reihenfolge |
| `byIdOrAlias(String)` | löst ID, Alias, alte `longId` und Auswahl-IDs ohne Beachtung der Groß-/Kleinschreibung auf; unbekannt: `null` |
| `search(query, l)` | Wörter der Anfrage; ein Eintrag passt, wenn **jedes** Wort in Titel, Suchbegriffen, ID oder Alias vorkommt. Leere Anfrage: alle `tools`. |
| `load(idOrAlias)` | lädt die Definition **einmal**, danach dieselbe Instanz. Parallele Aufrufer teilen ein `Future`. Ein **Fehlschlag wird nicht gemerkt**, damit "Erneut versuchen" wirkt. |
| `problems` | Liste von `RegistryProblem(kind, id, detail)` |

`assemble` prüft: ID-Form (`badId`), eindeutige ID (`duplicateId`), eindeutige Aliase (`duplicateAlias`), keine Kollision mit `reservedNames` (`reservedName`), `form` braucht `FormBody` (`formWithoutFormBody`), `custom` braucht nichtleeren `reason` (`customWithoutReason`), jedes Gruppenmitglied existiert (`unknownGroupMember`), keine Zyklen (`groupCycle`), keine leere Gruppe (`emptyGroup`). Im Debug-Build wirft ein `assert` mit allen Problemen. Im Release-Build werden fehlerhafte Einträge verworfen und stehen in `problems`.

```dart
// Building and using the registry (tests; the app builds it once at start)
final registry = ToolRegistry.assemble(
  definitions: [caesarTool, rot13Tool],            // wrapped by ToolEntry.eager
  groups: [hashesGroup],                           // SelectionGroup: data only
  reservedNames: Routes.reserved,                  // no id or alias may equal a first path segment
);
ToolRegistry.install(registry);

final reg = ToolRegistry.instance;
reg.byIdOrAlias('Caesar_caesar');                  // ToolEntry for 'caesar' (old longId, case-insensitive)
reg.byIdOrAlias('gibtsnicht');                     // null
reg.tools.length;                                  // catalog tools only
reg.search('rot 13', l10n).map((e) => e.id);       // every word must match title, keywords, id or alias

// load() is the only call that touches tool code
final ToolDefinition<ToolModel> def = await reg.load('caesar');
assert(identical(def, await reg.load('Caesar_caesar')));   // loaded once, same instance
```

### `ToolLoader`: lädt das Modul {#toolloader}
`ToolLoader` ist das Widget hinter der Route `/tool/:id`. Es zeigt **sofort** den Rahmen (Titel aus `entry.texts`, Zurück-Knopf, Ladebalken), lädt das Modul über die übergebene Funktion `load` (`ToolLoadFn`) und baut danach den `ToolHost` mit unveränderten Parametern.

| Situation | Verhalten |
|---|---|
| Laden läuft | Rahmen mit Titel und `LinearProgressIndicator` |
| Laden gelingt | `ToolHost(definition, initial, resume, tabId, extra, frameBuilder: …)` |
| Laden scheitert (offline, Teildatei fehlt) | Fehler wird zu `AppIoException(IoKind.network, retryable: true)`, der Originalfehler geht in das Log. Im Toolbereich steht `GcwErrorView` mit "Erneut versuchen". Der Rohtext ist nie sichtbar. Liste und andere Tools bleiben nutzbar. |
| "Erneut versuchen" | ersetzt das `Future` im State und lädt neu |
| Drehen, Theme-Wechsel | startet das Laden **nicht** neu: das `Future` entsteht einmal in `initState` |
| Deep Link als erste Seite | "Zurück" führt zu `/` |

```dart
// app/tool_loader.dart (signature). In production load is ToolRegistry.load;
// a test passes a failing or slow function.
typedef ToolLoadFn = Future<ToolDefinition<ToolModel>> Function(String id);

class ToolLoader extends StatefulWidget {
  const ToolLoader({super.key, required this.entry, required this.load,
      this.initial, this.resume = false, this.tabId, this.extra});
  final ToolEntry entry;
  final ToolLoadFn load;
  final Map<String, String>? initial;    // query of the link, local params already removed
  final bool resume;
  final String? tabId;
  final Object? extra;
}

// A loader test with a load function that fails once, then succeeds:
var calls = 0;
Future<ToolDefinition<ToolModel>> flaky(String id) async {
  if (calls++ == 0) throw Exception('offline');     // becomes AppIoException(network, retryable: true)
  return caesarTool;
}
```

### `ToolHost`: der Wirt des Modells {#toolhost}
`ToolHost<M>` ist das Widget, in dem ein Tool lebt. Es erzeugt das Modell, stellt den Startzustand her, speichert Änderungen entprellt, schreibt den Verlauf und fängt Fehler der View ab.

| Parameter | Bedeutung |
|---|---|
| `definition` | die geladene `ToolDefinition<M>` |
| `initial` | Startwerte aus einem Link oder Verlaufseintrag (`Map<String, Object?>?`; Strings sind erlaubt, `fromJson` ist tolerant) |
| `resume` | `true` stellt den letzten Stand (`last`) wieder her |
| `tabId` | lokal, kommt nie in einen geteilten Link |
| `extra` | Übergabe im Arbeitsspeicher, wird nie gespeichert |
| `frameBuilder` | baut Titelzeile, Teilen, Zurücksetzen **innerhalb** des Hosts mit dem Modell (der `ToolScaffold` sitzt so oberhalb der Fehlergrenze) |

**Startzustand** (der Host kennt zwei Arten: ohne Tab und mit Tab):

| Start | Quelle |
|---|---|
| mit bekanntem Tab | Stand des Tabs; `initial` und `resume` werden ignoriert |
| ohne Tab, `initial` gesetzt (Link) | `initial` |
| ohne Tab, `resume == true` | `last` des Tools |
| sonst | leer (Standardwerte) |

**Reihenfolge beim Start:** `createModel`, `restore(Start)`, `applyExtra(extra)`, **danach** Listener anhängen. Deshalb gilt das Wiederherstellen nicht als Änderung.

**Speichern und Verlauf:**

| Regel | Wert |
|---|---|
| Änderungs-Flag | `_dirty`, gesetzt bei jeder Änderung nach dem Start |
| Entprellung | 400 ms nach der letzten Änderung, dann `_saveNow` |
| Ohne Tab | `saveLast`, wenn `_dirty && !isPristine`. `clearLast`, wenn `_dirty && isPristine` und mit "Fortsetzen" gestartet. Sonst nichts. |
| Mit Tab | `tabs.update` immer, `saveLast` bei Änderung, nie `clearLast` |
| App geht in den Hintergrund (`paused`, `hidden`, `detached`) | Debounce abbrechen, sofort speichern; danach leert `StorageLifecycle` den Schreibspeicher |
| Verlassen (`dispose`) | speichern; nur ein Host **ohne** Tab bei `_dirty && !isPristine` schreibt einen Verlaufseintrag `leave` (Snapshot mit `shareableOnly: true`, `preview`, `AssetHint`s); danach `tabs.release`, dann `model.dispose()` |
| Tab | committet nichts beim Verlassen. `TabsController.close` committet **einmal** `tabClosed`. |
| Nur Asset geladen | `isPristine` bleibt wahr: kein Verlaufseintrag |
| Fehlergrenze | `ErrorBoundary(scope: 'tool:<id>', onReset: model.reset)` um den Körper |

```dart
// How the loader builds the host (FW-156); the frame sits inside the host and reads the model
ToolHost<ToolModel>(
  definition: definition,
  initial: initial,                      // link query, local params removed (null when empty)
  resume: resume,
  tabId: tabId,
  extra: extra,
  // ToolScaffold: title bar, back, menu, share link, reset (see 05-app-rahmen.md)
  frameBuilder: (context, model, child) =>
      ToolScaffold(definition: definition, model: model, child: child),
)

// Simplified save decision in the host (see FW-144, FW-145)
void saveNow() {
  if (tabId != null) {
    tabs.update(tabId!, tabState());                       // always keeps the tab current
    if (dirty && !model.isPristine) saveLast(id, model.snapshot());
    return;                                                // never clearLast with a tab
  }
  if (dirty && !model.isPristine) saveLast(id, model.snapshot());
  else if (dirty && model.isPristine && resume) clearLast(id);
}
```

#### Was passiert, wenn …

| Ereignis | Ablauf |
|---|---|
| **Tool aus der Liste geöffnet** | Route `/tool/<id>`. Der Router liest nur den `ToolEntry`. `ToolLoader` zeigt den Rahmen und lädt das Modul. `ToolHost` startet leer, ohne Tab. Es wird nichts gespeichert. |
| **Link geöffnet** (`/tool/caesar?input=Hello&shift=5`) | Router entfernt lokale Parameter und übergibt die Query als `initial`. Der Host ruft `restore` (`fromWire`-tolerant). Das Ergebnis erscheint sofort. Ein Job-Tool startet **nicht** automatisch. Kein Tab; `last` bleibt, bis der Nutzer etwas ändert. |
| **Fortsetzen** (`?_resume=1`) | Host ohne Tab mit `resume`. Er lädt `last`. Leert der Nutzer danach das Tool, löscht der Host `last`. |
| **In neuem Tab geöffnet** (`?_tab=<tabId>`) | Der Aufrufer legt den Tab an (`tabs.open`), der Host nie. Der Host startet mit dem Stand des Tabs, ruft `tabs.attach` und aktualisiert den Tab bei jeder Änderung. Eine unbekannte `_tab` wird still ignoriert. |
| **Eingabe getippt** | Das Widget schreibt `field.value`. Feld und Modell benachrichtigen. Die Ausgabe zeigt das neue Ergebnis. Der Host setzt `_dirty` und startet 400 ms Debounce. Nach 400 ms Ruhe wird gespeichert. |
| **App geht in den Hintergrund** | Der Host bricht den Debounce ab und speichert sofort. Danach schreibt `StorageLifecycle` aus. Ohne diesen Schritt ginge die Änderung der letzten 400 ms bei App-Ende verloren. |
| **Tool verlassen** | `dispose`: speichern. Ohne Tab und geändert: Verlaufseintrag `leave`. Mit Tab: nichts, `tabs.release` (Tab und Stand bleiben). Laufende Jobs werden abgebrochen, `model.dispose()` gibt Felder und Slots frei. |
| **Fehler in der View** | `ErrorBoundary` fängt ihn ab, zeigt die Fehlerseite im Toolbereich. "Zurücksetzen" ruft `model.reset`. Rahmen und andere Tools bleiben nutzbar. |

### `ToolLink`: Adresse und Beschreibung {#toollink}
`ToolLink` erzeugt und liest Adressen aus Feldern. Parameternamen sind die Feld-IDs; es gibt keine Zuordnungstabelle.

| Funktion | Aufgabe |
|---|---|
| `ToolLink.encode(d, m, {withInputs = true})` | liefert `Uri(path: '/tool/<d.id>', queryParameters: …)`. Die Query enthält nur Felder mit `shareable && !sensitive && !isDefault`, Wert `toWire()`. Mit `withInputs: false` gibt es keine Query. `encode` kürzt nie und erzeugt nie `_tab` oder `_resume`. |
| `ToolLink.apply(m, query)` | ruft je Feld-ID in der Query `fromWire`. Ungültige Werte fallen auf den Standard, unbekannte Parameter ändern nichts. |
| `ToolLink.describe(m)` | maschinenlesbare Beschreibung: je Feld `name`, `kind`, `default`, `min`, `max`, `choices` (nur wenn nichtleer). |

Die vollständige https-Adresse entsteht als `AppLinks.webBase` (`https://gcwizard.net`) plus `encode`. Sie ist in App und Web gleich. Es gibt kein eigenes Schema, weil nur https-Links ohne installierte App im Browser weiterfunktionieren. Regeln zu Länge (über 8 000 Zeichen bietet das Teilen-Sheet "Link ohne Eingaben") und zu Job-Tools stehen in `08-web-und-plattform.md` §1.

```dart
// core/tool/tool_link.dart (signature)
abstract final class ToolLink {
  static Uri encode(ToolDefinition d, ToolModel m, {bool withInputs = true});
  static void apply(ToolModel m, Map<String, String> query);
  static List<Map<String, Object?>> describe(ToolModel m);
}

// Encode: only fields that differ from the default and are shareable and not sensitive
final m = CaesarModel()..input.value = 'Hello'..shift.value = 5;
final uri = ToolLink.encode(caesarTool, m);
print(uri);                                   // /tool/caesar?input=Hello&shift=5
print('https://gcwizard.net$uri');            // the share link

// Apply: tolerant reading, as the host does for initial
final other = CaesarModel();
ToolLink.apply(other, {'input': 'Hello', 'shift': 'abc', 'unknown': '1'});
print(other.input.value);                     // Hello
print(other.shift.value);                     // 3 (abc is invalid: default)

// Describe: the web API documentation, derived from the fields
print(jsonEncode(ToolLink.describe(m)));
// [{"name":"input","kind":"text","default":""},
//  {"name":"mode","kind":"choice","default":"encrypt","choices":["encrypt","decrypt"]},
//  {"name":"shift","kind":"integer","default":3,"min":1,"max":25}]
// (excerpt: only the keys that apply to the field are shown; the enum default is its name)
```

Spezifikation: 03-framework.md §6 (FW-77 bis FW-92), §9 (FW-124 bis FW-150), §10 (FW-151 bis FW-156), §11 (FW-157 bis FW-162), §12 (Router).

## 9. Familien, Gruppen, Symboltabellen, Fähigkeiten

### `ToolFamily`: viele Tools, eine View {#toolfamily}
Manche Tools unterscheiden sich nur durch Parameter eines gemeinsamen Basis-Widgets, zum Beispiel 37 Zahlenfolgen in je fünf Tool-Arten. Eine `ToolFamily<M, P>` besteht aus **einer** View, **einem** Modell und einer Datentabelle von `FamilyMember<P>`. Sie ist kein neuer Tool-Typ, sondern ein Erzeuger (`ToolDefinitionSource`): `definitions()` macht aus jedem Mitglied eine `ToolDefinition<M>` mit `kind: form`.

Jedes Mitglied hat eine eigene stabile `id`, `params`, `texts`, `aliases` und `isBeta`. Die Mitglieder-Tabelle ist Daten in `lib/tools/generated/families.g.dart`, erzeugt aus `tools/family_members.csv`. Es gibt 25 Familien mit 375 Mitgliedern. Für jede Familie läuft ein Test über alle Mitglieder.

```dart
// core/tool/tool_family.dart (signature, excerpt)
final class ToolFamily<M extends ToolModel, P> implements ToolDefinitionSource {
  const ToolFamily({required this.id, required this.category, required this.members,
      required this.createModel, required this.body});
  final String id;                                       // e.g. 'numbersequence_nth'
  final ToolCategory category;
  final List<FamilyMember<P>> members;
  final M Function(P params) createModel;
  final ToolBody<M> Function(P params) body;             // one view for all members
}

// One member: own id, own texts, own aliases. The view is shared.
FamilyMember<SequenceParams>(
  id: 'bell_numbersequence_nth',
  params: SequenceParams(kind: SequenceKind.bell),        // the only thing that differs
  texts: (l) => ToolTexts(title: l.toolBellNumbersequenceNthTitle, description: l.toolBellNumbersequenceNthDescription),
  aliases: const ['numbersequence_nth'],
)

// What definitions() does for each member (FW-95), in words of code:
ToolDefinition<M>(
  id: member.id, category: category, texts: member.texts, aliases: member.aliases, isBeta: member.isBeta,
  createModel: () => createModel(member.params),
  body: body(member.params),
)
```

### `SelectionGroup`: eine Liste von Tools {#selectiongroup}
`SelectionGroup(id, category, texts, memberIds, aliases)` ist die frühere Auswahlseite: eine Liste von Tools oder anderen Gruppen. Sie sind reine Daten (118 Stück: 8 Kategorie-Seiten und 110 Gruppen) in `lib/tools/generated/selection_groups.g.dart`, erzeugt aus `tools/group_members.csv`. Handgeschriebene Auswahl-Widgets gibt es nicht. IDs lauten `<stamm>_group`, Kategorie-Seiten `category_<snake_case>`.

| Regel | Folge |
|---|---|
| Ein Tool darf in mehreren Gruppen stehen | es existiert einmal, die Gruppen verweisen (`wherigo` in zwei Gruppen) |
| Gruppen mit genau einem Mitglied werden übersprungen | die Eltern-Liste zeigt direkt das Mitglied; `/group/<id>` leitet per `replace` auf `/tool/<mitglied>` |
| Mitglieder sind alphabetisch nach dem lokalisierten Titel sortiert | feste Anker oben in `category_symbol_tables`: `symboltablesexamples`, dann `symbol_replacer` |
| Gruppen sind keine Suchtreffer | nur ihre Mitglieder erscheinen |

```dart
// core/tool/selection_group.dart (signature) with one example value
final class SelectionGroup {
  const SelectionGroup({required this.id, required this.category, required this.texts,
      required this.memberIds, this.aliases = const []});
  final String id;                                       // e.g. 'hashes_group'
  final ToolCategory category;
  final ToolTexts Function(AppLocalizations l) texts;
  final List<String> memberIds;                          // ids of tools or other groups
  final List<String> aliases;                            // old longId
}

// Generated data, one line per group (excerpt)
SelectionGroup(
  id: 'hashes_group',
  category: ToolCategory.cryptography,
  texts: (l) => ToolTexts(title: l.toolHashesGroupTitle, description: l.toolHashesGroupDescription),
  memberIds: ['hashes_md5', 'hashes_sha256', 'urwigo_hashbreaker'],
  aliases: ['Hashes_hashes'],
)
```

### `SymbolTableDefinition`: eine Geheimschrift als Daten {#symboltabledefinition}
Alle Symboltabellen (Bildtabellen für Geheimschriften) sind Daten und teilen **eine** View. `SymbolTableDefinition` beschreibt eine Tabelle: ID, Schlüssel der Bilddateien, Titel, Suchbegriffe, Zuordnungen, Sortierung, Sonderzeichner. `symbolTableTool(d)` macht daraus eine `ToolDefinition<ToolModel>` mit `kind: symbolTable` und `CustomBody` (Galerie und Übersetzung). Die erzeugten Definitionen stehen in `lib/tools/generated/symbol_tables.g.dart`.

| Eigenschaft | Bedeutung |
|---|---|
| `id`, `symbolKey` | `symboltables_adlam`, `adlam` (Name der Asset-Dateien) |
| `title`, `description` | lokalisierte Texte; `description` ist `null`, wenn die Tabelle keine hat |
| `keywords`, `ignore`, `keepCase`, `specialMappings`, `translate` | Suche und Zuordnung Bild ↔ Text |
| `sort`, `painter` | Sortierung (`SymbolSort`) und Zeichner (`SymbolPainter`; `!= standard` schaltet das Feld `special_encryption` ein) |
| `afterDecode`, `beforeEncode`, `alwaysIgnoreUnknown` | Umrechnungs-Hooks (zum Beispiel `zamoniannumbers`) |
| `licenses` | Quellenangaben der Tabelle |

Assets liegen flach in `assets/symbol_tables/` (`<key>.zip`, `<key>_encryption.zip`, `<key>.png`) mit **einem** Eintrag in der `pubspec.yaml`. Neue Tabellen anlegen: [Tools bauen](60-tools-bauen.md#7-symboltabellen).

```dart
// One generated table (excerpt); no hand-written ToolDefinition per table
SymbolTableDefinition(
  id: 'symboltables_adlam',
  symbolKey: 'adlam',                                  // assets/symbol_tables/adlam.zip, adlam.png
  title: (l) => l.symbolTableAdlamTitle,
  keywords: const ['adlam', 'fulani', 'symbol'],       // old symbolSearchStrings + 'symbol'
  caseSensitive: false,
  translate: {'comma': (l) => l.symbolTableAdlamSymComma},   // image key -> localized symbol text
  sort: SymbolSort.standard,
  painter: SymbolPainter.standard,
)
```

### `Capability`: was die Plattform kann {#capability}
`Capability` ist die Aufzählung dessen, was eine Plattform können muss: `camera`, `fileSystem`, `geolocation`, `audioOutput`, `midi`, `clipboardRead`, `share`. `PlatformCapabilities.supports(Capability)` beantwortet "kann die Plattform es?". Ein Tool **deklariert** seinen Bedarf und prüft nie selbst die Plattform:

| Stufe | Deklaration | Wirkung, wenn die Fähigkeit fehlt |
|---|---|---|
| nötig | `requires: {Capability.fileSystem}` | Das Tool bleibt in der Liste mit einem Hinweis. Das Öffnen zeigt den Grund statt des Inhalts. |
| nützlich | `optional: {Capability.share}` | Das Tool bleibt voll nutzbar. Die betroffene Aktion ist deaktiviert und erklärt den Grund. |

Kein Tool wird ausgeblendet. Beide Stufen setzt der Rahmen oder `ui_kit` um, nie das Tool. `Capability.camera` meint Bildaufnahme und Dateiauswahl, keinen Kamera-Scan.

```dart
// platform/capabilities.dart (signature)
enum Capability { camera, fileSystem, geolocation, audioOutput, midi, clipboardRead, share }

abstract interface class PlatformCapabilities {
  bool supports(Capability c);
}

// In a definition: declare, do not check
final hexViewerTool = ToolDefinition<HexViewerModel>(
  id: 'hexviewer',
  category: ToolCategory.imagesAndFiles,
  requires: {Capability.fileSystem},     // without it: the tool explains why, instead of showing content
  optional: {Capability.share},          // without it: the share action is disabled with a reason
  // ...
  texts: (l) => ToolTexts(title: l.toolHexviewerTitle, description: l.toolHexviewerDescription),
  createModel: HexViewerModel.new,
  body: FormBody<HexViewerModel>(output: (context, m) => GcwResult(text: m.dump)),
);

// WRONG, never in a tool: if (kIsWeb) { ... }   // platform checks live only in lib/platform/
```

Spezifikation: 03-framework.md §7 (FW-93 bis FW-111), §13 (FW-176 bis FW-182); `09-tools.md` §3, §5, §6.

## 10. Durchgehendes Beispiel: Caesar

Dieses Beispiel führt ein Tool von der Rechenfunktion bis zum Test. Jeder Schritt entspricht einer Datei in `lib/tools/cryptography/caesar/`. Die Beispiele sind Entwürfe im Sinn der Spezifikation.

### 10.1 Logik (reines Dart)

```dart
// lib/tools/cryptography/caesar/logic/caesar.dart
// Pure Dart: no Flutter import, no UI text, no knowledge of fields or storage.

/// Rotates ASCII letters by [shift] places (negative shifts rotate backwards).
/// Case is kept; every other character stays unchanged.
String rotate(String input, int shift) {
  final out = StringBuffer();
  for (final unit in input.codeUnits) {
    // 'A'..'Z' rotate inside the upper case range, 'a'..'z' inside the lower case range
    final base = (unit >= 0x41 && unit <= 0x5A)
        ? 0x41
        : (unit >= 0x61 && unit <= 0x7A)
            ? 0x61
            : -1;
    // Dart's % returns a non-negative number for a positive divisor, so negative shifts work
    out.writeCharCode(base < 0 ? unit : (unit - base + shift) % 26 + base);
  }
  return out.toString();
}
```

```dart
// test/tools/cryptography/caesar/logic/caesar_test.dart - unit test with known test vectors
import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/cryptography/caesar/logic/caesar.dart';

void main() {
  test('T-TL rotate shifts letters and keeps case', () {
    expect(rotate('Hello, World!', 3), 'Khoor, Zruog!');
  });
  test('T-TL rotate with a negative shift reverses it', () {
    expect(rotate(rotate('Geocaching', 5), -5), 'Geocaching');
  });
}
```

### 10.2 Modell

```dart
// lib/tools/cryptography/caesar/model.dart
import 'package:gc_wizard/core/error/app_exception.dart';
import 'package:gc_wizard/core/error/result.dart';
import 'package:gc_wizard/core/tool/tool_model.dart';
import 'package:gc_wizard/tools/cryptography/caesar/logic/caesar.dart';

enum CaesarMode { encrypt, decrypt }

class CaesarModel extends ToolModel {
  CaesarModel() {
    input = text('input');                                          // old web API names
    mode = choice('mode', CaesarMode.values, CaesarMode.encrypt);
    shift = integer('shift', 3, min: 1, max: 25);                   // out of range -> default 3
  }

  late final ToolField<String> input;
  late final ChoiceField<CaesarMode> mode;
  late final ToolField<int> shift;

  // The result is derived, not stored. Empty input is a neutral error (nothing is shown).
  Result<String> get result {
    if (input.value.isEmpty) {
      return const Err(InvalidInputException(fieldId: 'input', problem: InputProblem.empty));
    }
    return Ok(rotate(input.value, mode.value == CaesarMode.encrypt ? shift.value : -shift.value));
  }
}
```

### 10.3 Definition

```dart
// lib/tools/cryptography/caesar/definition.dart
import 'package:gc_wizard/core/tool/tool_definition.dart';
import 'package:gc_wizard/ui_kit/ui_kit.dart';
import 'package:gc_wizard/tools/cryptography/caesar/model.dart';

// The generator finds this variable by the entry in tool_entries.g.dart
final caesarTool = ToolDefinition<CaesarModel>(
  id: 'caesar',
  category: ToolCategory.cryptography,
  aliases: const ['Caesar_caesar'],                   // old longId
  texts: (l) => ToolTexts(
    title: l.toolCaesarTitle,
    description: l.toolCaesarDescription,
    example: l.toolCaesarExample,
    keywords: l.toolCaesarKeywords,
  ),
  createModel: CaesarModel.new,
  body: FormBody<CaesarModel>(
    input: (context, m) => GcwStack(children: [
      GcwChoice.enumField(
        field: m.mode,
        label: context.l10n.commonMode,
        labelOf: (v) => v == CaesarMode.encrypt ? context.l10n.commonEncrypt : context.l10n.commonDecrypt,
      ),
      GcwTextInput(field: m.input, label: context.l10n.toolCaesarInput),
    ]),
    options: (context, m) => GcwSettings(
      summary: context.l10n.toolCaesarSummary(m.shift.value),
      children: [GcwNumberInput(field: m.shift, label: context.l10n.toolCaesarShift)],
    ),
    output: (context, m) => GcwResultArea<String>(
      result: m.result,
      builder: (text) => GcwResult(text: text, monospace: true),
    ),
    resultSummary: (m) => m.result.when(ok: (t) => t, err: (_) => null),
  ),
);
```

### 10.4 Texte

```json
// lib/core/l10n/arb/app_en.arb (excerpt). Only English; other languages are translated later.
{
  "toolCaesarTitle": "Caesar cipher",
  "toolCaesarDescription": "Shifts every letter by a fixed number of places.",
  "toolCaesarExample": "Hello → Khoor (shift 3)",
  "toolCaesarKeywords": "caesar rotation shift substitution",
  "toolCaesarInput": "Text",
  "toolCaesarShift": "Shift",
  "toolCaesarSummary": "Shift {shift}",
  "@toolCaesarSummary": { "placeholders": { "shift": { "type": "int" } } }
}
```

### 10.5 Tests

```dart
// test/tools/cryptography/caesar_gui_test.dart - the standard suite runs the real app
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
    ]);
```

```dart
// test/tools/cryptography/caesar/model_test.dart - what the framework promises for every model
import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/core/tool/tool_link.dart';
import 'package:gc_wizard/tools/cryptography/caesar/definition.dart';
import 'package:gc_wizard/tools/cryptography/caesar/model.dart';

void main() {
  test('snapshot and restore give the same model', () {
    final a = CaesarModel()..input.value = 'Hello'..shift.value = 5;
    final b = CaesarModel()..restore(a.snapshot());
    expect(b.input.value, 'Hello');
    expect(b.shift.value, 5);
    a.dispose();
    b.dispose();
  });

  test('link contains only non-default fields', () {
    final m = CaesarModel()..input.value = 'Hello'..shift.value = 5;
    final uri = ToolLink.encode(caesarTool, m);
    expect(uri.path, '/tool/caesar');
    expect(uri.queryParameters, {'input': 'Hello', 'shift': '5'});   // mode is the default: left out
    m.dispose();
  });

  test('invalid link values fall back to the default', () {
    final m = CaesarModel();
    ToolLink.apply(m, {'shift': 'abc', 'mode': 'zzz'});
    expect(m.shift.value, 3);
    expect(m.mode.value, CaesarMode.encrypt);
    m.dispose();
  });
}
```

### 10.6 Was du jetzt umsonst bekommst

Nach `dart run tool/gen_tool_entries.dart` ist das Tool vollständig eingebunden. Dafür war kein weiterer Code nötig:

| Gewinn | Woher |
|---|---|
| Eintrag in "Kryptographie", Suche nach "caesar", "rotation", "Caesar_caesar" | `ToolEntry` aus `id`, `aliases`, `texts` |
| Route `/tool/caesar` und Nachladen im Web | `ToolLoader`, `deferred as` im erzeugten Eintrag |
| Link `…/tool/caesar?input=Hello&shift=5` zum Teilen und Öffnen | `ToolLink` aus den Feldern |
| alte Links `…/#/Caesar_caesar?input=…` | Alias, Umschreibung in `index.html` |
| "Fortsetzen", Verlauf, Tabs und Tab-Kopie | `ToolHost` aus `snapshot`/`restore` |
| Speichern bei App-Ende ohne Datenverlust | Lifecycle-Beobachter des Hosts |
| Layout für Handy (eine Spalte), Tablet und Web (zwei Spalten), angeheftete Ergebniszeile über der Tastatur | `ToolPage` und `resultSummary` |
| Fehlerseite statt Absturz, "Erneut versuchen" beim Ladefehler | `ErrorBoundary`, `ToolLoader` |
| maschinenlesbare Web-API-Beschreibung | `ToolLink.describe` |
| Tests: Rundlauf, Überlauf bei 360 dp und großer Schrift, Registry-Prüfungen | `toolGuiSuite`, Registry-Suite |

Spezifikation: 03-framework.md §1 (Beispiel); `10-tests.md` §1 und §4.

## 11. Häufige Fehler

| Fehler | Folge | Richtig |
|---|---|---|
| Feld-ID beginnt mit `_` oder enthält Großbuchstaben | `assert` im Debug-Build; Kollision mit `_tab`/`_resume` | Muster `^[a-z][a-z0-9_]*$`, kein `_` am Anfang |
| zwei Felder mit gleicher ID | Snapshot und Link überschreiben sich | IDs je Modell eindeutig |
| Feld-ID später umbenannt | gespeicherte Stände und alte Links fallen auf den Standard | ID stabil lassen oder Migration schreiben |
| Alte Web-API-Parameternamen nicht als Feld-IDs verwendet | alte Links füllen nichts | `input`, `key`, `mode`, `a`, `lang`, `content` übernehmen |
| Ergebnis als `ToolField` gespeichert | veraltet, landet in Link und Verlauf, macht das Tool nie "unverändert" | Getter im Modell oder Funktion in `logic/` |
| Feld nur in einem Modus erzeugt | fehlt im Snapshot und im Link; Web-API unvollständig | alle Felder im Konstruktor; die View blendet aus |
| `notifyListeners()` im Konstruktor oder beim Wiederherstellen | der Host hält das Öffnen für eine Änderung und überschreibt `last` | nur bei Änderung durch Nutzer oder Aktion benachrichtigen |
| `value:` und `onChanged:` an einem Eingabe-Widget | gibt es nicht; Zustand würde doppelt gehalten | `field: m.xyz` |
| eigenes `TextEditingController`/`setState` in der Tool-View | Zustand außerhalb des Modells; nicht gespeichert, nicht geteilt | Feld im Modell, Baustein aus `ui_kit/` |
| Binärdaten (Bild, Datei) als Feld | würden gespeichert und verlinkt | `ToolAssetSlot` |
| Schlüssel ohne `sensitive: true` | der Schlüssel steht im Link und im Verlauf | `text('key', sensitive: true)` |
| Anzeigetext statt Schlüssel bei `pick` gespeichert | Wert hängt von der Sprache ab; Links brechen | Schlüssel speichern, Text über `labelOf` |
| Enum-Index statt `name` im Datenformat | Umsortieren des Enums verändert gespeicherte Stände | `choice` speichert den `name` automatisch |
| Alte Werte nicht in `legacyNames` | alte Links fallen auf den Standard | Abbildung alter Wert → neuer Schlüssel eintragen |
| `CustomBody` ohne `reason` | `customWithoutReason` in der Registry | nichtleere Begründung; Tool in der Ausnahmeliste führen |
| `FormBody` bei `kind: custom` oder `CustomBody` bei `kind: form` | `formWithoutFormBody` bzw. falsche Art | `kind` und Körper passend wählen |
| Plattformprüfung (`kIsWeb`) im Tool | Tool verhält sich im Web anders als geplant; Architekturtest schlägt an | `requires`/`optional` mit `Capability` |
| Ein Tool importiert ein anderes Tool | Nachladen wirkungslos; Architekturtest schlägt an | gemeinsamer Code in `_common/`, Übergabe über `ToolLink` oder `extra` |
| `core/`, `ui_kit/` oder `app/` importiert Tool-Code | Tool landet in der Startdatei | nur `registry.dart` und die erzeugten Dateien importieren |
| `tool_entries.g.dart` von Hand geändert | Änderung geht beim nächsten Lauf des Generators verloren | `dart run tool/gen_tool_entries.dart` |
| feste Breiten oder Höhen, `Expanded(flex:)` in der View | Überlauf bei großer Schrift, schlechtes Layout auf dem Tablet | `GcwFieldRow` und die Layoutregeln von `ToolPage` |
| `createModel` greift auf Dienste zu | nicht möglich; `createModel` hat keine Parameter | Dienste in der View über `*Scope` |
| Tool-ID oder Alias entspricht einem Pfad der App (`settings`, `api`, `group`, …) | `reservedName`; im Release wird der Eintrag verworfen | andere ID wählen (`Routes.reserved`) |

Spezifikation: 03-framework.md §2 bis §4, §6, §9 und §14 (Sonderfälle), `60-tools-bauen.md` §9 (Checkliste).
