# 31 · Zwischenablage und Kontextmenü
Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Entwurf · Datum: 2026-12-02 · Betrifft: U1, U4
Verbindlich: [STATE-039](../../spec/03-zustand.md), [STATE-030](../../spec/03-zustand.md), [UI-027](../../spec/05-ui.md); UI-Spezifikation [06-zustand.md, ST-131–137](../../../ui/doc/spec/06-zustand.md); UI-Handbuch [GcwTextInput](ui/41-katalog-eingabe.html#gcwtextinput), [GcwResult](ui/42-katalog-ausgabe.html#gcwresult).

Beim Lösen eines Rätsels entstehen viele Zwischenergebnisse: ein dekodierter Text, eine Zahlenfolge, eine Koordinate. Man kopiert sie aus einem Tool und fügt sie in ein anderes ein. Dieses Kapitel erklärt, warum GC Wizard dafür eine **eigene App-Zwischenablage** hat, wie man sie in jedem Eingabefeld über ein **eigenes Kontextmenü** erreicht (auch per Rechtsklick im Browser), und wie beides technisch gebaut ist. Danach weißt du, welche Klasse wofür zuständig ist, und kannst den Mechanismus in einem neuen Baustein wiederverwenden.

## 1. Das Problem: Die Systemzwischenablage reicht nicht

Die Zwischenablage des Betriebssystems merkt sich genau **einen** Text. Wer drei Zwischenergebnisse braucht, muss zwischen den Tools hin- und herspringen. Im Browser kommt hinzu, dass eine Webseite die Zwischenablage nur mit Erlaubnis des Nutzers **lesen** darf; der Einfügen-Knopf funktioniert dann nicht oder fragt jedes Mal nach.

Die UI-Spezifikation löst das mit einer zweiten, app-eigenen Zwischenablage ([ST-131–137](../../../ui/doc/spec/06-zustand.md), Entscheidung D7):

- Sie merkt sich die **letzten Einträge** (Standard 10, höchstens 7 Tage alt).
- Sie liegt im normalen App-Speicher und braucht **keine Browser-Berechtigung**.
- Sie **ergänzt** das System-Einfügen, sie ersetzt es nicht: Strg+V und „Einfügen“ der Plattform funktionieren wie gewohnt.
- Die Systemzwischenablage selbst wird nie gespeichert (Datenschutz).

## 2. Das Konzept in einem Bild

```mermaid
%% caption: Kopieren füllt beide Zwischenablagen; das Kontextmenü jedes Textfelds holt Einträge aus der App-Zwischenablage zurück.
flowchart TB
  R["GcwResult: Kopierknopf"] --> S["Systemzwischenablage"]
  R --> A["ClipboardService (Kern)"]
  A --> KV["KeyValueStore: v1/tool_data/clipboard"]
  T["GcwTextInput: Rechtsklick oder Langdruck"] --> M["eigenes Kontextmenü"]
  M --> P["Plattform-Einträge: Ausschneiden, Kopieren, Einfügen"]
  M --> Z["Eintrag Zwischenablage…"]
  Z --> SH["Sheet mit den letzten Einträgen"]
  SH --> A
  SH --> F["Einfügen an der Cursorposition"]
```

Es gibt also drei Bausteine mit je einer Aufgabe (SOLID „S“):

| Baustein | Schicht | Aufgabe | Datei |
|---|---|---|---|
| `ClipboardService` | Kern (reines Dart) | Einträge speichern, Grenzen einhalten | [`clipboard.dart`](../../prototype/packages/gcw_core/lib/src/clipboard.dart) |
| `GcwResult` | App, UI-Kit | Kopieren in beide Zwischenablagen | [`gcw_result.dart`](../../prototype/packages/gcw_app/lib/src/ui_kit/gcw_result.dart) |
| `GcwTextInput` | App, UI-Kit | Kontextmenü mit „Zwischenablage…“, Einfügen | [`gcw_text_input.dart`](../../prototype/packages/gcw_app/lib/src/ui_kit/gcw_text_input.dart) |

## 3. Der Kern-Dienst `ClipboardService`

Warum liegt die Zwischenablage im **Kern** und nicht in der App? Weil sie reine Logik ist: eine Liste mit Grenzen und einer Ablage. Nichts davon braucht Flutter. Im Kern ist sie ohne Gerät testbar ([`clipboard_test.dart`](../../prototype/packages/gcw_core/test/clipboard_test.dart)) und bleibt austauschbar: Die App gibt ihr nur einen `KeyValueStore` (Port, [Kapitel 10](10-architektur.md)).

```dart
// packages/gcw_core/lib/src/clipboard.dart (Auszug)
Future<List<ClipboardEntry>> add(String text) async {
  if (text.isEmpty) return load();
  final cut = text.length > maxTextLength ? text.substring(0, maxTextLength) : text;
  final entries = [
    ClipboardEntry(_newId(), cut, _now()),
    ...(await _read()).where((e) => e.text != cut),
  ];
  final kept = _prune(entries);
  await _store.writeString(_key, jsonEncode({'v': 1, 'data': [for (final e in kept) e.toJson()]}));
  return kept;
}
```

Die Regeln dahinter ([STATE-039](../../spec/03-zustand.md)):

- **Neueste zuerst.** Ein Text, der schon in der Liste steht, rückt nach vorn, statt doppelt zu erscheinen.
- **Grenzen** ([STATE-030](../../spec/03-zustand.md)): erst fallen Einträge weg, die älter als 7 Tage sind, dann alles über 10 Einträgen. Der **neueste** Eintrag bleibt immer, auch wenn er alt ist; sonst wäre ein gerade kopierter Text nach einer langen Pause sofort weg.
- **20 KB je Text.** Eine kopierte Riesentabelle sprengt sonst den Speicher.
- **Datensatz mit Umschlag** `{"v": 1, "data": [...]}` unter `v1/tool_data/clipboard`, wie alle anderen Datensätze ([Kapitel 30](30-zustand.md)). Ein kaputter Eintrag wird übersprungen (`ClipboardEntry.fromJson` liefert `null`), nie mit erfundenen Werten gefüllt.

Uhr und ID-Erzeuger bekommt der Dienst von außen (`now`, `newId`). Darum kann der Test die Zeit vorstellen („8 Tage später“), ohne zu warten.

**Zusammengesetzt** wird der Dienst in der Composition Root: `AppServices` erzeugt ihn mit dem App-Speicher ([`services.dart`](../../prototype/packages/gcw_app/lib/src/services.dart)), Widgets bekommen ihn über die Tool-Seite gereicht und erzeugen ihn nie selbst.

## 4. Kopieren: `GcwResult`

Ein Tool baut **keinen eigenen Kopierknopf**. Das Ergebnis erscheint in `GcwResult`, und dessen Knopf (`gcw_copy`) kopiert in beide Zwischenablagen:

```dart
// packages/gcw_app/lib/src/ui_kit/gcw_result.dart (Auszug)
onPressed: () async {
  await Clipboard.setData(ClipboardData(text: section.copyText)); // System
  await clipboard.add(section.copyText);                          // App (STATE-039)
  if (!context.mounted) return;
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(tr(locale, 'copied'))));
},
```

Weil es nur **diese eine** Stelle gibt, kann kein Tool die App-Zwischenablage vergessen. Bei mehreren Ausgaben (`GcwResult.sections`, z. B. ROT-13 mit Ergebnis und Rotationstabelle) hat jeder Abschnitt seinen eigenen Knopf; eine Tabelle wird als Tab-getrennte Zeilen kopiert, damit sie sich in eine Tabellenkalkulation einfügen lässt.

!wide[proto](proto-tool-medium "ROT-13 im breiten Fenster: Abschnitt Ergebnis und sortierbare Tabelle aller Rotationen, je mit eigenem Kopierknopf")

## 5. Einfügen: das eigene Kontextmenü in `GcwTextInput`

Jedes Textfeld hat ein Kontextmenü: auf dem Handy per **Langdruck**, im Browser und auf dem Desktop per **Rechtsklick**. GC Wizard erweitert dieses Menü um einen Eintrag „Zwischenablage…“ ([UI-027](../../spec/05-ui.md)).

### 5.1 Der richtige Weg: `contextMenuBuilder`

Flutter bietet zwei Wege, ein Textmenü zu verändern. Der alte Weg ersetzt die `selectionControls`; dann muss man Ausschneiden, Kopieren und Einfügen selbst nachbauen und verliert das plattformtypische Aussehen. Der richtige Weg ist `contextMenuBuilder`: Flutter liefert die fertigen Einträge der Plattform, man **hängt nur an**.

```dart
// packages/gcw_app/lib/src/ui_kit/gcw_text_input.dart (Auszug)
Widget gcwTextContextMenu(BuildContext context, EditableTextState state, {...}) {
  final controller = state.widget.controller;
  return AdaptiveTextSelectionToolbar.buttonItems(
    anchors: state.contextMenuAnchors,           // wo das Menü erscheint
    buttonItems: [
      ...state.contextMenuButtonItems,           // Plattform: Ausschneiden, Kopieren, Einfügen, Alles
      ContextMenuButtonItem(
        label: tr(locale, 'clipboard'),          // „Zwischenablage…“
        onPressed: () {
          ContextMenuController.removeAny();     // erst das Menü schließen
          showClipboardSheet(context, clipboard: clipboard, locale: locale,
              onPick: (text) => insertAtCursor(controller, inputType.filter(text)));
        },
      ),
    ],
  );
}
```

- `state.contextMenuButtonItems` enthält genau die Einträge, die gerade sinnvoll sind (ohne Auswahl kein „Kopieren“).
- `AdaptiveTextSelectionToolbar` zeichnet das Menü so, wie es die Plattform erwartet: als schwebende Leiste auf Android, als Pillen-Menü auf iOS, als Liste auf Desktop und Web.
- Der eingefügte Text läuft durch denselben Filter wie die Tastatur (`GcwInputType.filter`). In ein Ziffernfeld kommen also keine Buchstaben, auch nicht über die Zwischenablage.

### 5.2 Rechtsklick im Web

Im Browser gibt es eine Falle: Bei Rechtsklick zeigt **der Browser** sein eigenes Kontextmenü, und Flutters `contextMenuBuilder` kommt nie zum Zug. Genau das ist in der bestehenden App der Fall. Die Lösung ist ein Aufruf beim Start:

```dart
// packages/gcw_app/lib/main.dart (Auszug)
WidgetsFlutterBinding.ensureInitialized();
// Web: Sonst zeigt der Browser bei Rechtsklick sein eigenes Menü.
if (kIsWeb) await BrowserContextMenu.disableContextMenu();
```

`BrowserContextMenu.disableContextMenu()` schaltet das Browser-Menü für die Flutter-Fläche ab; danach landet der Rechtsklick bei Flutter, und unser Menü erscheint. Auf Android und iOS ist der Aufruf nicht nötig. Die Anforderung steht als eigener Satz in [UI-027](../../spec/05-ui.md), weil sie leicht vergessen wird und nur im Browser auffällt.

!wide[proto](proto-contextmenu "Rechtsklick ins Eingabefeld im Browser: Flutters Menü mit den Plattform-Einträgen und Zwischenablage…")

**Geprüft** wurde das im echten Browser (Chrome, Web-Build): Rechtsklick ins ROT-13-Feld zeigt Flutters Menü mit „Paste“, „Select all“ und „Clipboard…“. Dass „Zwischenablage…“ das Sheet öffnet und einfügt, prüft der Widget-Test [`ui_kit_test.dart`](../../prototype/packages/gcw_app/test/ui_kit_test.dart).

### 5.3 Das Sheet

`showClipboardSheet` liest die Einträge aus dem `ClipboardService` und zeigt sie als Liste. Ein Tipp fügt den Text an der **Cursorposition** ein; ist Text markiert, wird die Markierung ersetzt (`insertAtCursor`). Im Zielbild wird daraus das vollständige `GcwClipboardSheet` mit Bearbeiten und Löschen und eine eigene Seite `/clipboard` ([NAV-002](../../spec/04-navigation.md)).

## 6. Ablauf vom Kopieren bis zum Einfügen

```mermaid
%% caption: Ein Ergebnis aus Tool A landet über die App-Zwischenablage im Eingabefeld von Tool B.
sequenceDiagram
  participant U as Nutzerin
  participant R as GcwResult (Tool A)
  participant C as ClipboardService
  participant T as GcwTextInput (Tool B)
  U->>R: Kopierknopf
  R->>C: add(text)
  C-->>R: Liste, neueste zuerst
  U->>T: Rechtsklick ins Feld
  T-->>U: Menü mit Zwischenablage…
  U->>T: Zwischenablage…
  T->>C: load()
  C-->>T: Einträge
  U->>T: Eintrag wählen
  T->>T: insertAtCursor (Filter der Eingabeart)
```

## 7. So setzt du es um

- **Ein Tool:** nichts tun. Text- und Zahlenfelder entstehen über `buildField` als `GcwTextInput`, Ergebnisse über `GcwResult` ([Kapitel 55](55-ui.md)). Beides bringt Kopieren und Kontextmenü mit.
- **Ein neuer Baustein mit Textfeld** (z. B. ein Formeleditor): `contextMenuBuilder: (c, s) => gcwTextContextMenu(c, s, …)` setzen, keinen eigenen Kopier- oder Einfügen-Mechanismus bauen.
- **Testen:** Logik im Kern mit `clipboard_test.dart` (Grenzen, Reihenfolge, Kürzen); das Menü im Widget-Test über `EditableTextState.showToolbar()`; den Rechtsklick im Web einmal im Browser.

## 8. Falsch und richtig

```dart
// FALSCH: eigener Kopierknopf – die App-Zwischenablage sieht den Text nie
IconButton(icon: const Icon(Icons.copy),
    onPressed: () => Clipboard.setData(ClipboardData(text: output)));

// RICHTIG: GcwResult hat den Knopf und schreibt in beide Zwischenablagen
GcwResult(text: output, locale: locale, clipboard: services.clipboard);
```

```dart
// FALSCH: eigene selectionControls – Plattform-Einträge fehlen oder verhalten sich anders
TextField(selectionControls: MyControls());

// RICHTIG: Plattform-Einträge übernehmen und nur „Zwischenablage…“ anhängen
TextField(contextMenuBuilder: (c, s) => gcwTextContextMenu(c, s, ...));
```

## 9. Was der Prototyp noch nicht zeigt

| Zielbild | Prototyp |
|---|---|
| Seite `/clipboard` zum Bearbeiten und Löschen | nur das Auswahl-Sheet |
| Grenzen (Anzahl, Tage) in den Einstellungen änderbar | fest 10 Einträge, 7 Tage |
| Hinweis „unverschlüsselt gespeichert“ (ST-137) | fehlt |
| Snackbar bei gefiltertem Einfügen | fehlt |
