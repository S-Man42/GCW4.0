# Konzepte: Rahmen und Betrieb

Fortsetzung der Seite [Konzepte: Aufbau, Lebenszyklus, Teilen](10-konzepte.md). Hier stehen Fehlerbehandlung, Profile und Startseite, Werkzeuglisten, Sprachen, die Registry mit Familien und Gruppen sowie die Speicherschicht. Aufbau je Konzept: **Warum**, **Wie** (mit Ablauf Schritt für Schritt und Code), **Sonderfälle**, **Worauf achten**, Verweis auf die Spezifikation.

| Nr. | Konzept | Kernfrage |
|---|---|---|
| [8](#8-fehlerbehandlung) | Fehlerbehandlung | Welcher Fehler wird wo und wie angezeigt? |
| [9](#9-profile-neu-hier-und-erfahren-und-die-startseite) | Profile und Startseite | Wie unterscheiden sich "Neu hier" und "Erfahren"? |
| [10](#10-werkzeuglisten-suche-favoriten) | Werkzeuglisten, Suche, Favoriten | Wie verhalten sich alle Listen gleich? |
| [11](#11-sprachen-und-texte) | Sprachen und Texte | Wie kommt ein Text von der ARB-Datei auf den Bildschirm? |
| [12](#12-registry-familien-gruppen-symboltabellen) | Registry, Familien, Gruppen, Symboltabellen | Wie entstehen über tausend Tools aus Daten? |
| [13](#13-speicherschicht-repositories-und-scopes) | Speicherschicht, Repositories, Scopes | Wo liegen die Daten, und wie kommt eine View dran? |

## 8. Fehlerbehandlung

**Warum.** Es gibt zwei Arten von Fehlern. *Erwartete* Fehler (falsche Eingabe, kaputte Datei, kein Netz, fehlende Fähigkeit) gehören zum normalen Ablauf und werden dem Nutzer erklärt. *Bugs* (`RangeError`, `StateError`) dürfen nicht verschluckt werden, sonst bleiben sie unentdeckt. Dazu kommt ein Wunsch an die Oberfläche: Derselbe Fehler soll in jedem der über tausend Tools gleich aussehen, und kein Tool soll die Anzeigeart selbst wählen.

**Wie.** Der Weg eines Fehlers von der Logik bis zur Anzeige:

```
logic/ (reines Dart)        gibt Result<T> zurück oder wirft AppException      Bugs steigen auf
Model                       leitet Fehler als Zustand ab (Getter) oder fängt in guard()
View                        GcwResultArea, errorText am Feld, GcwErrorView, showGcwSnack
ErrorBoundary(scope)        Build-Fehler im Teilbaum: Fallback, danach Vollfläche + "Erneut versuchen"
ErrorCenter (Ring 50)       ← FlutterError.onError · PlatformDispatcher.onError · guard · StorageProblem
AppLog (Ring 500)
```

### `AppException`: erwartete Fehler als Typ

`AppException` ist eine `sealed class` mit acht Untertypen. "Sealed" heißt: Alle Untertypen stehen in einer Datei, und ein `switch` darüber muss jeden Fall behandeln. Jeder Untertyp trägt `code`, `messageKey` (ARB-Schlüssel), `userAction` und `severity`, aber **nie** Nutzertext oder Eingaben.

| Untertyp | Wofür | Anzeige-Aktion |
|---|---|---|
| `InvalidInputException` | Eingabe ungültig (leer, zu lang, außerhalb des Bereichs, keine Zahl, unbekanntes Zeichen) | schließen |
| `UnsupportedOperationException` | Operation für diese Eingabe nicht möglich | schließen |
| `CapabilityMissingException` | Plattform kann es nicht | schließen |
| `AppIoException` | Datei, Netz, Zeitüberschreitung, Berechtigung | erneut versuchen, wenn `retryable` |
| `CancelledException` | Nutzer hat abgebrochen | nie angezeigt |
| `DataFormatException` | Datei beschädigt, Format unbekannt, abgeschnitten | schließen |
| `LimitExceededException` | Eingabe, Ergebnis, Schleife, Zeit oder Speicher zu groß | schließen |
| `InternalException` | unerwarteter Fehler (Bug) | Fehlerdetails kopieren, melden |

Der Text kommt immer aus **einer** Funktion `errorMessage(l, e)`. Sie enthält einen vollständigen `switch` über alle Untertypen, damit ein neuer Untertyp ohne Text nicht kompiliert:

```dart
// core/error/error_texts.dart (shortened): the ONE place that turns an exception into text
String errorMessage(AppLocalizations l, AppException e) => switch (e) {
      InvalidInputException(:final problem, :final min, :final max) => switch (problem) {
          InputProblem.empty => l.errorInputEmpty,
          InputProblem.tooLong => l.errorInputTooLong(max ?? 0),
          InputProblem.outOfRange => l.errorOutOfRange(min ?? 0, max ?? 0),
          InputProblem.notANumber => l.errorNotANumber,
          InputProblem.unknownChar => l.errorUnknownChar,
          InputProblem.inconsistent => l.errorInconsistent,
        },
      CapabilityMissingException(:final capability) => switch (capability) {
          Capability.camera => l.errorCapabilityCamera,
          Capability.fileSystem => l.errorCapabilityFileSystem,
          // ... one case per Capability value
          _ => l.errorCapabilityGeneric,
        },
      CancelledException() => '',                 // never shown
      InternalException() => l.errorUnexpected,   // the raw message is for the log only
      // ... the remaining subtypes; the compiler complains if one is missing
      _ => l.errorUnexpected,
    };
```

### `Result`: Fehler als Wert

`Result<T>` ist die Rückgabe der Logik: `Ok(value)` bei Erfolg, `Err(AppException)` bei einem erwarteten Fehler. Der Aufrufer sieht am Typ, dass etwas schiefgehen kann, und muss beide Fälle behandeln. Die Klasse liegt in `core/error/result.dart` (kein Flutter-Import), darum darf `logic/` sie benutzen.

```dart
// logic/: expected errors as values. Bugs are never wrapped.
Result<String> rot13(String input) {
  if (input.length > 100000) {
    // a limit is an expected error: the user can shorten the input
    return const Err(LimitExceededException(LimitKind.inputSize, max: 100000));
  }
  return Ok(_rotate(input, 13));
}

// model: the result is a getter, the field error is derived from it, there is no second state.
Result<String> get result => rot13(input.value);

// view: both cases are handled in one place, the area picks the right display.
GcwResultArea<String>(
  result: m.result,                                  // Err(empty) -> neutral placeholder; other Err -> error card
  placeholder: context.l10n.commonEnterInput,
  builder: (text) => GcwResult(text: text, monospace: true),
);

// Inspecting a result directly (rarely needed in views):
m.result.when(
  ok: (text) => debugPrint('${text.length} characters'),
  err: (e) => debugPrint('code: ${e.code}'),         // the code is safe to log, the input is not
);
```

### Wo ein Fehler erscheint

Wo ein Fehler erscheint, bestimmt die **Fehlerklasse**, nie das Tool. Die Anzeigeregeln:

| Fall | Anzeige | Baustein |
|---|---|---|
| Eingabefehler mit Feldbezug | Text **unter dem Feld** (mit Symbol) | `errorText:` des Eingabe-Widgets |
| leeres Feld | nichts (neutral), Platzhalter im Ergebnis | `GcwResultArea(placeholder:)` |
| Berechnung scheitert | Fehlerkarte im Ergebnisbereich, Eingabe bleibt bedienbar | `GcwErrorView(compact: true)` |
| Nebenaktion scheitert (Kopieren, Export) | Snackbar 4 s | `showGcwErrorSnack` |
| Entscheidung nötig (Berechtigung, Überschreiben) | Dialog | `showGcwConfirm` |
| Tool kann nicht starten | Vollfläche | `GcwErrorView` |
| Fähigkeit mit `requires` fehlt | Hinweis statt Inhalt, im Rahmen | `GcwNotice` |
| Speicher im Safe-Mode | dauerhafter, nicht wegklickbarer Hinweis | `GcwNotice(kind: warning)` |
| Abbruch durch den Nutzer | keine Anzeige | – |
| globaler, nicht zuordenbarer Fehler | Snackbar "Unerwarteter Fehler" mit "Details", höchstens eine je 10 s | `ErrorSnackHost` |

Ein Beispiel für jeden der drei häufigsten Fälle:

```dart
// (1) Field error: the text appears below the field, with an icon (never colour alone)
GcwNumberInput(
  field: m.shift,
  label: context.l10n.caesarShift,
  // fieldError returns the text only if the Err belongs to this field id
  errorText: m.result.fieldError(context, m.shift.id),
);

// (2) Side action fails: a snack, and only if the page still exists after the await
Future<void> onExport(BuildContext context, MyModel m) async {
  try {
    await m.export();
  } on AppException catch (e) {
    if (context.mounted) showGcwErrorSnack(context, e, onRetry: () => onExport(context, m));
  }
}

// (3) A decision is needed: a dialog, never for plain information
final overwrite = await showGcwConfirm(
  context: context,
  title: context.l10n.fileExistsTitle,
  message: context.l10n.fileExistsText,
  confirmLabel: context.l10n.commonOverwrite,
  destructive: true,
);
```

### `ToolErrorState`: Fehler bei Aktionen im Modell

Manche Modelle haben Aktionen (Datei öffnen, exportieren, Netzabfrage). Das Mixin `ToolErrorState` gibt ihnen `guard(...)`. Der Handler in der View ruft eine Modellmethode mit `guard` auf. `guard` löscht den alten Fehler, führt die Aktion aus, wandelt eine Ausnahme in `error` um, meldet sie an den `ErrorCenter` (mit `handled: true`, damit keine zweite Anzeige entsteht) und benachrichtigt die View.

```dart
class ExportModel extends ToolModel with ToolErrorState {
  Future<void> export() => guard(() async {
        // An AppException thrown here becomes `error`; a CancelledException stays silent;
        // anything else is wrapped as InternalException and reported once.
        final bytes = await buildFile();
        await adapters.files.save('result.txt', bytes);
      });
}

// view: the handler does not catch, the model does
GcwButton(label: l.commonExport, onPressed: m.export);
// and shows m.error with the shared error widgets
```

### `ErrorBoundary`: Build-Fehler im Teilbaum auffangen

Wirft ein Widget beim Bauen (`build`) eine Ausnahme, ersetzt Flutter es normalerweise durch eine rote Fehlerfläche, im Release durch eine graue. `ErrorBoundary` fängt das ab: Es erkennt, dass sein Teilbaum fehlgeschlagen ist, und ersetzt den **ganzen** Teilbaum durch `GcwErrorView` mit "Erneut versuchen" und, wo es einen Sinn hat, "Eingaben zurücksetzen". Der `ToolHost` verpackt jedes Tool in `ErrorBoundary(scope: 'tool:<id>')`. Ein Fehler in einem Tool zerstört so nur dieses Tool, Rahmen und Navigation bleiben.

```dart
// ToolHost.build (simplified): the tool body sits inside a boundary, the frame sits outside
Widget build(BuildContext context) {
  final body = ErrorBoundary(
    scope: 'tool:${definition.id}',    // shows up in diagnostics, never contains inputs
    onReset: model.reset,              // offers "Eingaben zurücksetzen" if the cause is in the model
    child: switch (definition.body) {
      FormBody b => ToolPage(model: model, body: b),
      CustomBody b => b.builder(context, model),
    },
  );
  // ToolScaffold (title bar, back, menu, share) wraps the boundary and reads the model for sharing
  return frameBuilder?.call(context, model, body) ?? body;
}
```

Wichtig: Eine Boundary fängt **nur** Fehler im Bauen. Fehler in `onPressed`-Handlern, `await` und Layout laufen über `guard` oder die globalen Hooks.

### `ErrorCenter`: der zentrale Fehlersammler

`ErrorCenter` ist ein `ChangeNotifier` mit einem Ringpuffer der letzten 50 Fehler (`ErrorRecord`). Er bekommt alles: Flutter-Fehler (`FlutterError.onError`), nicht abgefangene asynchrone Fehler (`PlatformDispatcher.onError`), `guard` und Speicherprobleme. Gleiche Fehler innerhalb von 5 Sekunden zählt er hoch, statt neue Einträge anzulegen. Er sendet **nichts** übers Netz. Die Hooks setzt der Start als zweiten Schritt, vor jedem Code, der scheitern kann. Der Zugriff läuft über `ErrorCenterScope`, nicht über einen Singleton. `AppLog` ist das Protokoll dazu (Ring von 500 Einträgen, nur feste Texte und Codes).

Der Ablauf bei einem unerwarteten Fehler:

1. Ein `RangeError` fliegt in einem Event-Handler. Weil er keine `AppException` ist, geht er als Bug bis zum Hook `PlatformDispatcher.onError`.
2. Der Hook ruft `center.report(error, stack, scope: 'global')`. Er wird zu `InternalException`, bekommt einen Eintrag im Ring und ein Log.
3. `ErrorSnackHost` zeigt "Unerwarteter Fehler" mit "Details" (höchstens eine Snackbar je 10 Sekunden).
4. "Details" öffnet ein Sheet mit [`GcwErrorView`](42-katalog-ausgabe.md#gcwerrorview). Dort steht der Diagnosetext ohne Nutzerdaten (App-Version, Plattform, Fehlercode, Stack auf 12 Zeilen). "Fehlerdetails kopieren" legt ihn in die Zwischenablage, "Fehler melden" öffnet den Tracker, und der Nutzer fügt den Text ein.

### `ToolJobController`: lange Rechnungen

Arbeit, die bei zulässiger Maximaleingabe länger als eine Bildzeit (16 ms) dauern kann, läuft über `ToolJobController`. Er lebt im Modell, führt eine Aufgabe aus, meldet Fortschritt und bricht auf Wunsch ab. Die Aufgabe ist eine Top-Level- oder `static`-Funktion `JobTask<I, O>(input, sink)`. Das ist wichtig, weil sie in einen anderen `Isolate` wandern kann und deshalb weder Modell noch `BuildContext` einfangen darf (siehe [Isolates](30-flutter-grundlagen.md#8-isolates-und-compute)).

### `JobSink`: Fortschritt und Haltepunkte

`JobSink` ist der Kanal der Aufgabe zurück zum Aufrufer: `progress(double)` meldet den Anteil, `count(int)` einen Zähler ohne bekannte Gesamtzahl, und `await checkpoint()` ist der **Haltepunkt**. Schleifen rufen ihn mindestens alle 1 024 Iterationen. Im Web gibt `checkpoint` die Event-Loop frei (die Oberfläche bleibt bedienbar) und wirft bei Abbruch oder Zeitlimit. In der App kostet er fast nichts.

```dart
// logic/: a long computation as a JobTask. Top-level function, simple input and output.
Future<List<String>> bruteForce(BruteInput input, JobSink sink) async {
  final hits = <String>[];
  for (var key = 0; key < input.keySpace; key++) {
    if (key % 1024 == 0) {
      sink.progress(key / input.keySpace);
      await sink.checkpoint();            // web: yields; throws CancelledException on cancel
    }
    final text = tryKey(input.cipher, key);
    if (looksLikeLanguage(text)) hits.add(text);
  }
  return hits;
}

// model: the controller lives here and is disposed here (cancels a running job)
class BruteForceModel extends ToolModel {
  BruteForceModel() {
    cipher = text('cipher');
    job = ToolJobController<BruteInput, List<String>>(
      bruteForce,
      timeout: const Duration(seconds: 30),      // default; exceeding it gives LimitExceededException(time)
    );
    job.addListener(notifyListeners);
  }
  late final ToolField<String> cipher;
  late final ToolJobController<BruteInput, List<String>> job;

  void start() => job.run(BruteInput(cipher.value, keySpace: 1 << 20));   // starting cancels a previous run

  @override
  void dispose() {
    job.dispose();                                // cancels
    super.dispose();
  }
}

// view: GcwJobArea shows progress, result or error and ALWAYS a "Cancel" button
GcwJobArea<List<String>>(
  controller: m.job,
  builder: (hits) => GcwResult(text: hits.join('\n'), monospace: true),
);
```

**Ablauf eines Jobs.** Der Nutzer tippt "Start". Der Controller geht in `JobRunning`. In der App startet ein Isolate (Fortschritt über einen Port), im Web läuft die Aufgabe in Scheiben von etwa 8 ms auf der Event-Loop. `GcwJobArea` zeigt Fortschrittsbalken, Zähler und "Abbrechen". Bei Erfolg wechselt der Zustand zu `JobDone`, bei Fehler zu `JobFailed` (mit "Erneut versuchen"), bei Abbruch zurück zu `JobIdle` ohne Fehleranzeige. Ändert der Nutzer die Eingabe und startet neu, bricht der alte Lauf ab, und nur der neueste Lauf wirkt.

**Sonderfälle.** Ein Tab-Wechsel entlädt den Host und bricht den Job ab. Ein Link startet einen Job nie von selbst. Tests ersetzen den Läufer durch den `ManualJobRunner` des Harnischs.

**Worauf achten.**

- Jeder Fehler wird nur **einmal** angezeigt. Tools wählen die Anzeigeart nicht.
- Nie `print` (statt dessen `AppLog`), nie `throw Exception('…')`, nie ein leerer `catch`. Ausnahme: `// IGNORE: <Grund>` in der ersten Zeile des Blocks.
- `e.toString()` und `e.message` sind keine Anzeigetexte. Der Text kommt aus `errorMessage(l, e)`.
- Logs und Diagnosen enthalten nie Eingaben, Feldwerte, Dateinamen, Koordinaten oder URLs mit Parametern.
- Event-Handler in Views rufen Modellmethoden mit `guard(...)` auf (Mixin `ToolErrorState`). Sie fangen nicht selbst.
- Nach einem `await` wird nur angezeigt, wenn `context.mounted`.
- Eine Schleife ohne `checkpoint()` friert im Web die Oberfläche ein und ist nicht abbrechbar. Das gilt als Review-Befund.
- Tool-spezifische Fehlertexte (zum Beispiel "Schlüssel passt nicht") laufen über `InvalidInputException` mit `InputProblem.inconsistent` und einem Text-Override in der View, nicht über neue Untertypen.
- `logic/` darf nur `core/error/app_exception.dart`, `core/error/result.dart` und `core/job/job_sink.dart` aus dem Kern importieren.
- `compute()` und `Isolate.run` werden nicht verwendet: Sie bieten keinen Fortschritt und keinen Abbruch.
- Es wird nichts über das Netz gesendet. Eine spätere Meldefunktion bräuchte die ausdrückliche Zustimmung des Nutzers.

Spezifikation: `07-fehler.md` (ERR-1 bis ERR-101), `01-architektur.md` ARC-66. Katalog: [`GcwErrorView`](42-katalog-ausgabe.md#gcwerrorview), [`GcwResultArea`](42-katalog-ausgabe.md#gcwresultarea), [`GcwJobArea`](42-katalog-ausgabe.md#gcwjobarea).

## 9. Profile "Neu hier" und "Erfahren" und die Startseite

**Warum.** Neue Nutzer wollen geführt werden, erfahrene wollen schnell zu ihren Tools. Ein Profil steuert Startseite und Detailgrad der Listen, ohne dass es zwei Apps gibt (D19).

**Wie.** Beim ersten Start erscheint die Willkommensseite (`/welcome`, eine Route außerhalb des Rahmens, kein Dialog). Zwei Auswahlkarten, "Neu hier" ist vorgewählt, "Los geht's" ist der einzige Ausgang. Der Wert heißt im Code `Profile { newcomer, expert }`.

| Profil | Startseite | Listenzeilen |
|---|---|---|
| **Neu hier** | fest: Tipp-Karte, "Beliebte Einstiege" (acht Tools), "Kategorien" (sechs Kacheln) | Beschreibung bis zu zwei Zeilen, zusätzlich Beispiel in Festbreitenschrift |
| **Erfahren** | fünf konfigurierbare Blöcke, je Aus, Liste oder Kacheln, wählbare Reihenfolge, eine Länge (3 oder 5) für alle | Beschreibung eine Zeile |

Die fünf Blöcke: `intents` ("Was möchtest du lösen?"), `recent` (Zuletzt benutzt), `favs` (Favoriten), `freq` (Häufig benutzt), `cats` (Kategorien). Standard bei "Erfahren": `recent` Liste, `favs` Kacheln, `freq` Kacheln, `intents` und `cats` aus.

Das Sheet "Startseite anpassen" ist nur bei "Erfahren" sichtbar. Ziehen am Griff sortiert, Pfeiltasten am Griff tun dasselbe. Jede Änderung wirkt und speichert sofort.

```dart
// What the welcome page and the "customize" sheet do. Only SettingsRepository methods are involved.
final settings = SettingsScope.of(context, listen: false);

// "Los geht's" with the chosen card: sets the profile and resets the start page to its defaults
settings.setProfile(Profile.expert);
await appMeta.dismissWelcome(forever: true);    // onboarded = true; with forever:false only for this session

// Drag a block or press the arrow keys at the handle: BOTH call the same method
settings.setHomeBlocks([
  const HomeBlock('favs', BlockMode.tiles),     // order in the list = order on screen
  const HomeBlock('recent', BlockMode.list),
  const HomeBlock('freq', BlockMode.off),
  const HomeBlock('intents', BlockMode.off),
  const HomeBlock('cats', BlockMode.off),
]);
settings.setBlockLength(5);                      // one length for all blocks: only 3 or 5 are accepted

// The start page decides what to show
final blocks = settings.hasFixedHome ? null : settings.homeBlocks;   // "Neu hier" never reads the blocks
```

**Ablauf: Profilwechsel.**

1. Der Nutzer wählt in den Einstellungen "Neu hier" statt "Erfahren".
2. Hat er seine Startseite angepasst (`homeCustomized`), fragt die App "Startseite zurücksetzen?". Hat er nichts angepasst, wird ohne Rückfrage gewechselt.
3. `setProfile` setzt die Startseite zurück: Bei `expert` auf die Standardblöcke und Länge 3, bei `newcomer` wird das gespeicherte Layout gelöscht.
4. Wählt er dasselbe Profil nochmals, passiert nichts und es gibt keine Rückfrage.

**Worauf achten.**

- Ein Profilwechsel setzt die Startseite auf die Standardwerte des neuen Profils zurück. Nur wenn sie angepasst war, fragt die App vorher.
- Nach dem Update aus der Altapp erscheint die Willkommensseite **neu**. Das Profil wird nie automatisch gesetzt (D4).
- Ein Link auf ein Tool (`/tool/<id>`) umgeht die Willkommensseite und lässt `needsWelcome` unverändert.
- "Nie wieder anzeigen" ist beim Öffnen aus. Ohne den Schalter erscheint die Seite beim nächsten Start wieder.
- Beim Block-Lesen werden unbekannte oder doppelte Block-IDs verworfen. Fehlende Blöcke (neuere App-Version) erscheinen am Ende mit "Aus".
- Die Kachel im Block "Zuletzt benutzt" öffnet mit `_resume=1` ohne Tab. Alle anderen Einstiege öffnen leer.
- Auf `expanded` steht rechts die Karte "Offene Tools" (nur Web-Ansicht, 352 dp).
- Die Dialoge zum Start (Willkommen, "Neu in …", Spendenhinweis) erscheinen erst nach dem ersten Frame, nie im Start selbst.

Spezifikation: `05-app-rahmen.md` §2, §3, `06-zustand.md` §6. Bildschirme: [Willkommen](50-bildschirme.md#2-willkommen), [Startseite](50-bildschirme.md#3-startseite).

## 10. Werkzeuglisten, Suche, Favoriten

**Warum.** Der Katalog ist groß. Eine einzige Listenkomponente ([`GcwToolList`](46-katalog-listen.md#gcwtoollist)) verhindert, dass Kategorie, "Alle Tools", Favoriten und Suche sich unterschiedlich verhalten (D17).

**Wie.**

| Seite | Inhalt | Besonderheit |
|---|---|---|
| Tools (Wurzel) | "Alle Tools (A–Z)", acht Kategorien, "Formelrechner" | `formulasolver` hat keine Kategorieseite und öffnet direkt |
| Kategorie, Gruppe | direkte Mitglieder (Tools und Untergruppen) | Gruppe mit einem Mitglied wird übersprungen (A10) |
| Alle Tools | alle Katalog-Tools | Standardsortierung A–Z |
| Favoriten | dieselbe Liste, gefiltert auf Favoriten | keine eigene Reihenfolge, kein Ziehen |
| Suche | Treffer in Name, Stichwort, Beschreibung, Beispiel | Rangfolge in dieser Reihenfolge |

Verhalten der Liste:

- Sortierung "A–Z", "Häufig", "Zuletzt". Ab 13 Einträgen erscheinen Suchfeld, Filter-Chips ("Alle", "★ Favoriten") und bei A–Z Buchstabengruppen mit angehefteten Köpfen. Ab 40 Einträgen gibt es auf dem Handy eine Buchstabenleiste. Im Web steht oben eine A–Z-Leiste.
- Tippen öffnet leer ohne Tab. Die Pille "Fortsetzen · vor 2 Std." öffnet mit `_resume=1`. Langer Druck oder Rechtsklick öffnet das Optionen-Sheet (Fortsetzen, Leer öffnen, In neuem Tab öffnen, Info, Favorit).
- Stern und Pille sind eigene 48-dp-Ziele und lösen weder Öffnen noch Optionen aus.
- Suche: Teilstring ohne Beachtung von Groß/Klein und Akzenten, in den Texten der App-Sprache. Aktualisiert nach höchstens 150 ms. Gruppen und App-Seiten sind keine Treffer, nur ihre Mitglieder.

```dart
// Registry search is a pure function over ToolEntry data. It never loads tool code.
final hits = ToolRegistry.instance.search('rot 13', context.l10n);
// every word must occur in title, keywords, id or an alias (lower case):
//   "rot 13" matches rotation_rot13 (title "ROT-13", keyword "rot 13") but not caesar

// What the list does when a row is tapped (simplified, app/open_tool.dart)
void onRowTap(BuildContext context, ToolEntry e) {
  RecentsScope.of(context, listen: false).toolOpened(e.id);   // counts usage, moves to the front of "Zuletzt"
  context.push('/tool/${e.id}');                              // empty, no tab
}

// Favorites are a set of tool ids, no order. The star toggles one id.
final favs = FavoritesScope.of(context, listen: false);
favs.toggle('caesar');                    // add or remove
final isFav = FavoritesScope.of(context).isFavorite('caesar');   // listen:true: the star rebuilds on change
```

**Ablauf: Suche.**

1. Der Nutzer tippt "rot 13". Nach 150 ms ohne weiteren Tastendruck ruft die Liste `search` auf.
2. Die Registry zerlegt die Anfrage in Wörter und prüft jedes Wort gegen Titel, Stichwörter, ID und Aliase (normalisiert: klein, ohne Akzente). Passende Katalog-Tools bilden die Treffer.
3. Die Liste zeigt die Treffer in der Rangfolge Name, Stichwort, Beschreibung, Beispiel. Das Absenden oder Öffnen eines Treffers merkt die Anfrage unter "Zuletzt gesucht" (mindestens 2 Zeichen, höchstens 10).
4. Eine leere Trefferliste zeigt eine Leerkarte mit gestricheltem Rahmen, nie eine leere Fläche.

**Worauf achten.**

- Sortierung, Filter und Suchtext sind Ansichtszustand und werden beim Verlassen verworfen.
- Die Zahl "N Tools" zählt Tools mit `placement: catalog`, ohne Auswahlseiten, einschließlich aller Untergruppen.
- Mitglieder einer Gruppe sind nach lokalisiertem Titel sortiert. Feste Anker oben in "Symboltabellen": `symboltablesexamples`, dann `symbol_replacer`.
- Favoriten speichern Tool-IDs. Alte Favoriten (`longId`) löst `byIdOrAlias` über Aliase auf. Unbekannte IDs werden beim Lesen verworfen.
- Reihenfolge von Fokus und Vorlesen entspricht der sichtbaren Reihenfolge. Gruppenköpfe sind Überschriften.
- Die Suchbegriffe stehen in den Übersetzungen (`tool<Id>Keywords`), die Suche funktioniert also je App-Sprache.

Spezifikation: `05-app-rahmen.md` §4 und §5, `06-zustand.md` §10.1, `03-framework.md` §6. Bildschirme: [Suche](50-bildschirme.md#4-suche), [Werkzeuglisten](50-bildschirme.md#5-werkzeuglisten).

## 11. Sprachen und Texte

**Warum.** Texte stehen nie im Code. Neue Sprachen sollen ohne Codeänderung dazukommen (D1).

**Wie.** Eine **ARB-Datei** ist eine JSON-Datei mit Schlüsseln und Texten. Flutters Werkzeug `gen-l10n` erzeugt daraus eine Klasse `AppLocalizations` mit einem typisierten Getter je Schlüssel (siehe [gen-l10n](30-flutter-grundlagen.md#6-texte-gen-l10n-und-arb)).

| Regel | Inhalt |
|---|---|
| Quelle | `lib/core/l10n/arb/app_en.arb`. Neue Schlüssel nur dort. Übersetzte Dateien ändert nur der Crowdin-Austausch. |
| Zugriff | `context.l10n` liefert `AppLocalizations`. Typisierte Getter, kein Zugriff über String-Schlüssel. |
| Schlüsselform | lowerCamelCase, ein Satz je Schlüssel, Plural über ICU (`{count, plural, one{…} other{…}}`). |
| Tool-Texte | `tool<Id>Title`, `tool<Id>Description`, `tool<Id>Example`, `tool<Id>Keywords` (`toolCaesarTitle`). |
| Symboltabellen | `symbolTable<Key>Title`, `…Description`, `…Sym<Bild>`. |
| Sprachen | datengetrieben: jede `app_<code>.arb` ist eine Sprache. Heute 17 aktiv. Eigenbezeichnung im Schlüssel `languageName`. |
| Rückfall | fehlt ein Schlüssel in einer Sprache, gilt je Schlüssel der englische Text. |

### 11.1 Beispiel einer ARB-Datei

```json
{
  "@@locale": "en",
  "languageName": "English",

  "toolCaesarTitle": "Caesar cipher",
  "toolCaesarDescription": "Shifts every letter by a fixed number of places in the alphabet.",
  "toolCaesarExample": "HELLO with shift 3 gives KHOOR",
  "toolCaesarKeywords": "caesar, rotation, shift, rot",

  "caesarShiftSummary": "Shift: {shift}",
  "@caesarShiftSummary": {
    "description": "Collapsed options line of the Caesar tool",
    "placeholders": { "shift": { "type": "int" } }
  },

  "commonEntriesCount": "{count, plural, =0{No entries} one{1 entry} other{{count} entries}}",
  "@commonEntriesCount": {
    "placeholders": { "count": { "type": "int" } }
  },

  "tabsLimitReached": "Maximum {max} tabs. Close a tab.",
  "@tabsLimitReached": {
    "placeholders": { "max": { "type": "int" } }
  },

  "fileSaved": "Saved ''{name}''",
  "@fileSaved": {
    "description": "A doubled apostrophe is the ICU escape for one apostrophe",
    "placeholders": { "name": { "type": "String" } }
  }
}
```

Die deutsche Datei `app_de.arb` enthält dieselben Schlüssel und **dieselben** Platzhalter (`{shift}`, `{count}`, `{max}`, `{name}`). Ein Test prüft das. Eine Sprache ohne Mehrzahlform (Koreanisch) braucht nur `other`.

### 11.2 So benutzt man die Texte

```dart
// A tool passes a function of AppLocalizations, never a key string.
texts: (l) => ToolTexts(
  title: l.toolCaesarTitle,
  description: l.toolCaesarDescription,
  example: l.toolCaesarExample,
  keywords: l.toolCaesarKeywords,   // search terms live in normal translations (D20)
),

// In a view: context.l10n is the shortcut for AppLocalizations.of(context)
Widget build(BuildContext context) {
  final l = context.l10n;
  return Column(children: [
    GcwText(l.caesarShiftSummary(m.shift.value)),          // placeholder = typed parameter: int
    GcwText(l.commonEntriesCount(m.count)),                // plural: "No entries" / "1 entry" / "5 entries"
    GcwText(l.tabsLimitReached(StorageLimits.maxTabs)),    // never build sentences with '+'
  ]);
}
```

### 11.3 Typisierte Datenbeschriftungen

Manche Texte stehen in Datenlisten: Elementnamen, Farben, Wetter, Alphabete. Das sind rund 560 dynamische Schlüssel. Auch sie bleiben in ARB. Weil es keinen Zugriff per String-Schlüssel gibt, hat das Projekt zwei Muster (D21):

```dart
// Pattern 1: a small enum carries its label as a function; the switch must be exhaustive,
// so a new value without a label does not compile.
typedef L10nLabel = String Function(AppLocalizations l);

enum KarolMode {
  move,
  turn;

  L10nLabel get label => switch (this) {
        move => (l) => l.karolModeMove,
        turn => (l) => l.karolModeTurn,
      };
}

// Pattern 2: large tables. The data holds only the data id; a GENERATED map points to the text.
// lib/tools/generated/l10n_tables.g.dart (generated by tool/gen_l10n_tables.dart, never edit)
final Map<String, L10nLabel> ralColorNames = {
  'ral_1000': (l) => l.ralcolorcodes1000,
  'ral_1001': (l) => l.ralcolorcodes1001,
  // ...
};

// In the view: look up the label for a data id
String colorName(BuildContext context, String id) => ralColorNames[id]!(context.l10n);
```

Der Generator bricht ab, wenn ein Eintrag auf einen nicht vorhandenen ARB-Schlüssel zeigt, und ein Test prüft, dass jede Daten-ID einen Eintrag hat.

**Ablauf: Eine neue Übersetzung kommt dazu.**

1. Crowdin liefert `app_pl.arb`. Die Datei kommt unverändert in `lib/core/l10n/arb/`.
2. `flutter gen-l10n` (über `flutter pub get`) nimmt sie in `supportedLocales` auf. Es ändert sich kein Dart-Code.
3. Die Einstellung "Sprache" listet die Sprachen nach Eigenbezeichnung (`languageName`), Eintrag 1 ist "System".
4. Fehlt ein Schlüssel in der Datei, zeigt die App an dieser Stelle den englischen Text.

**Worauf achten.**

- Keine zusammengesetzten Sätze. Platzhalter sind typisiert und in jeder Übersetzung gleich.
- Texte aus Datenlisten (Elemente, Farben, Wetter, Alphabete, rund 560 dynamische Schlüssel) bleiben in ARB. Ein Generator erzeugt je Datenbereich eine typisierte Zuordnung Schlüssel → Text (D21). Keine Textliterale in `logic/`.
- Suchbegriffe (`Keywords`) sind normale Übersetzungen.
- Ein Apostroph im ARB-Text wird als `''` geschrieben, eine geschweifte Klammer ohne Platzhalter als `'{'`.
- Die Schriftstufe (klein 0,875, mittel 1,0, groß 1,25) wirkt zusätzlich zur Systemskalierung und wird auf 0,8 bis 3,0 begrenzt. Lange Übersetzungen müssen bei Skalierung 3,0 und 360 dp Breite ohne Überlauf passen. Labels brechen um.
- Der Sprachcode der Altapp (17 aktive Sprachen) wird 1:1 übernommen. Unbekannte Codes fallen auf System bzw. Englisch.
- Lizenz- und Quellenangaben sind Code-Daten (Eigennamen, Titel, URLs), keine ARB-Texte.
- Fehlertexte laufen über `errorMessage(l, e)`, nie über einen Schlüssel in der Ausnahme.

Spezifikation: `02-theme-schrift-sprache.md` §4.

## 12. Registry, Familien, Gruppen, Symboltabellen

**Warum.** Der Katalog besteht aus Daten. Statt rund 1000 handgeschriebenen Dateien gibt es einen kleinen Satz Bausteine und Tabellen, aus denen Generatoren die Einträge erzeugen.

**Wie.**

| Konzept | Was es ist | Daten aus | Zahl heute |
|---|---|---|---|
| **Einzel-Tool** | Definition, Modell, View, Logik | Handarbeit je Tool | rund 300 Standard-Tools |
| **Familie** ([`ToolFamily<M, P>`](12-tool-modell.md#toolfamily)) | eine View, ein Modell, eine Parametertabelle; jedes `FamilyMember` hat eigene ID, Texte, Aliase | `tools/family_members.csv` | 25 Familien, 375 Mitglieder |
| **Auswahlgruppe** ([`SelectionGroup`](12-tool-modell.md#selectiongroup)) | Listenseite mit `memberIds`; ID `<stamm>_group` oder `category_<snake_case>` | `tools/id_map.csv` | 118 (8 Kategorien, 110 Gruppen) |
| **Symboltabelle** ([`SymbolTableDefinition`](12-tool-modell.md#symboltabledefinition)) | Geheimschrift als Daten; alle teilen eine View | `config.file`, ARB, `tools/symbol_tables.csv` | 374 Datensätze |
| **Ausnahme-Tool** | `CustomBody` oder Sonderlösung | `09a-ausnahmen.md` | 94 |

Die [`ToolRegistry`](12-tool-modell.md#toolregistry) ist das unveränderliche Verzeichnis aller Einträge. `ToolRegistry.assemble(...)` baut sie einmal, prüft sie und macht sie danach unveränderlich. Jedes Mitglied aller Arten wird zu einem [`ToolEntry`](12-tool-modell.md#toolentry). Prüfungen: gültige und eindeutige ID, eindeutige Aliase, keine Kollision mit reservierten Pfaden (`tool, tools, favorites, tabs, symbols, welcome, settings, api, category, group, search`), `form` braucht `FormBody`, `custom` braucht `reason`, jedes Gruppenmitglied existiert, keine Zyklen, keine leere Gruppe. In Debug und Profil bricht ein `assert` mit allen Problemen ab, im Release werden fehlerhafte Einträge verworfen und gemeldet.

```dart
// A family: one view and one model for all members; the table lives in generated data.
final numbersequenceNth = ToolFamily<NumberSequenceModel, SequenceParams>(
  id: 'numbersequence_nth',
  category: ToolCategory.scienceAndTechnology,
  members: nthMembers,                                   // from families.g.dart: id, params, texts, aliases per member
  createModel: (p) => NumberSequenceModel(p),            // the parameters decide which sequence is computed
  body: (p) => FormBody<NumberSequenceModel>(/* one view for all members */ output: nthOutput),
);

// A selection group is plain data: a list page of other tools or groups.
const hashesGroup = SelectionGroup(
  id: 'hashes_group',
  category: ToolCategory.cryptography,
  texts: hashesGroupTexts,
  memberIds: ['hashes_md5', 'hashes_sha1', 'hashes_hmac'],   // members are looked up by id, a tool may appear in several groups
  aliases: ['Hashes_group_old'],                               // old long id keeps working for links and favorites
);

// The registry is assembled once at startup and then installed; it is immutable.
final registry = ToolRegistry.assemble(
  entries: generatedToolEntries,        // lazy ToolEntry list from tool_entries.g.dart
  groups: generatedSelectionGroups,     // eager, pure data
  reservedNames: Routes.reserved,       // no tool id may equal the first path segment of the app
);
ToolRegistry.install(registry);

// Everything the lists and the router need works without loading any tool code:
final entry = ToolRegistry.instance.byIdOrAlias('Caesar_caesar');   // old id -> entry 'caesar'
final members = ToolRegistry.instance.membersOf('hashes_group');
```

**Symboltabellen.** Tippen auf ein Symbol hängt dessen Text an (Entschlüsseln), oder ein Text wird in Symbole umgesetzt (Verschlüsseln). Assets liegen flach in `assets/symbol_tables/` (`<key>.zip`, `<key>_encryption.zip`, `<key>.png`). Fünf Sonder-Painter (`color_honey`, `color_tokki`, `puzzle`, `stippelcode`, `tenctonese_cursive`) bleiben `CustomPainter`.

**Ablauf: Ein neues Familienmitglied kommt dazu.**

1. Man ergänzt eine Zeile in `tools/family_members.csv` (ID, Alias, Parameter) und die ARB-Texte `tool<Id>Title` usw.
2. Die Generatoren in `tool/` laufen in fester Reihenfolge und erzeugen `families.g.dart`, `tool_entries.g.dart` und die Textzuordnungen. Bei fehlender Eingabe brechen sie mit Exit-Code 1 ab.
3. `ToolRegistry.assemble` prüft beim Start (und im Test) ID, Aliase und Gruppenzugehörigkeit.
4. Der Familientest öffnet das neue Mitglied mit einer Beispieleingabe.

**Worauf achten.**

- `ToolRegistry.all` enthält alles, `ToolRegistry.tools` nur Katalog-Tools (`kind != selection && placement == catalog`). Listen, Suche und GUI-Suiten laufen über `tools`.
- IDs sind stabil. Eine veröffentlichte ID ändert sich nie. Umbenennen nur mit zusätzlichem Alias. Alte `longId` und alte IDs lösen über `byIdOrAlias` auf (ohne Beachtung der Groß-/Kleinschreibung).
- Ein Tool darf in mehreren Gruppen stehen (11 Fälle). Es existiert einmal, die Gruppen verweisen.
- Eine Gruppe mit genau einem Mitglied wird übersprungen. Die Gruppe bleibt in der Registry (Alias, Favoriten, alte Links).
- Weicht ein Familienmitglied in der View ab, bleibt es Mitglied und ist zugleich Ausnahme.
- Das HMAC-Schlüsselfeld der Familie `hashes` trägt `sensitive: true`.
- `*.g.dart` in `lib/tools/generated/` werden nie von Hand geändert.
- Zahlen im Handbuch stammen aus den CSV-Dateien der Spezifikation und sind Stand "heute". Tests lesen Zahlen aus den CSV-Dateien, nie als Konstante.

Spezifikation: `03-framework.md` §6 und §7, `09-tools.md`, `09b-familien-und-gruppen.md`. Details und Schnittstellen: [Das Tool-Modell im Detail](12-tool-modell.md#toolregistry). Anleitung: [Tools bauen](60-tools-bauen.md#6-familien).

## 13. Speicherschicht, Repositories und Scopes

**Warum.** Alle Daten (Einstellungen, Verlauf, Favoriten, letzter Stand, Tabs, Zwischenablage) liegen hinter einer kleinen Schnittstelle. Das hält Tests schnell und lässt den Speicher später austauschbar (SQLite ist vertagt, D8). Alles bleibt lokal auf dem Gerät oder im Browser. Es gibt kein Konto und keine Synchronisation.

**Wie.**

| Schicht | Klasse | Aufgabe |
|---|---|---|
| Speicher | [`KeyValueStore`](#keyvaluestore-der-speicher) | nur `String`-Werte. `read` synchron aus dem Cache, `write`, `delete`, `flush` asynchron. Produktiv `PrefsKeyValueStore` (`SharedPreferencesWithCache`), Tests und Safe-Mode `MemoryKeyValueStore`. |
| Format | `RecordIo` | Umschlag `{"v":<Version>,"t":<ms UTC>,"d":{…}}` je Schlüssel, Version wird beim Lesen hochgezogen |
| Schreiben | `WriteScheduler` | höchstens ein ausstehender Schreibvorgang je Schlüssel, Entprellung 400 ms, `flush` beim Pausieren |
| Fachlogik | `SettingsRepository`, `ToolStateRepository`, `HistoryRepository`, `FavoritesRepository`, `RecentsRepository`, `ToolDataRepository`, `AppMetaRepository`, `TabsController` | je ein Datenbereich |
| Bereitstellung | `*Scope` (`InheritedNotifier`) | `SettingsScope.of(context)` liest und hört, `listen: false` für Schreibzugriffe |

### `KeyValueStore`: der Speicher

`KeyValueStore` ist die kleinste Schnittstelle: ein Schlüssel, ein Textwert (JSON). `read` liefert sofort aus dem Cache und wirft nie. Fehlt ein Wert oder ist er unlesbar, kommt `null`. Schreibfehler gehen an einen Fehlerempfänger, nie an den Aufrufer.

```dart
// Interface (lib/core/storage/key_value_store.dart)
abstract interface class KeyValueStore {
  String? read(String key);                 // never throws; null if missing or unreadable
  Future<void> write(String key, String value);
  Future<void> delete(String key);
  List<String> keys(String prefix);
  Future<void> flush();
}

// Keys have the form gcw.v1.<area>.<id>; keys without the prefix "gcw." are never read, changed or deleted.
//   gcw.v1.settings.general     settings of the general area
//   gcw.v1.last.caesar          last state of the tool "caesar"
//   gcw.v1.hist.caesar          history of the tool "caesar"
//   gcw.v1.session.tabs         open tabs
//   gcw.v1.data.clipboard.items app clipboard

// A tests builds a store in memory and counts the physical writes
final store = MemoryKeyValueStore();
final repo = SettingsRepository(io, scheduler, now: () => 1700000000000);
repo.set(themeMode, 'dark');
await scheduler.flush();
expect(store.writes, 1);                    // debounced: many set() calls would still be one write
```

### `SettingsRepository`: Einstellungen und Profil

`SettingsRepository` ist ein `ChangeNotifier` für alle Einstellungen. Eine Einstellung ist ein typisierter Schlüssel `SettingKey<T>(area, name, defaultValue)`. `get` liefert bei fehlendem oder falsch typisiertem Wert den Standardwert und wirft nie. `set` ändert nichts bei gleichem Wert, sonst schreibt es entprellt und benachrichtigt die Hörer. Zusätzlich trägt es das Profil und die Startseitenblöcke (siehe [Profile](#9-profile-neu-hier-und-erfahren-und-die-startseite)). Sensible Einstellungen (`sensitive: true`, heute der API-Schlüssel für EAN) fehlen in Sicherung und Verlauf.

```dart
// Defining and using a setting
const fontLevel = SettingKey<String>('general', 'font_level', 'medium');   // small, medium, large

// In a view: read AND listen. The widget rebuilds when any setting changes.
final level = SettingsScope.of(context).get(fontLevel);

// In an event handler: write only, listen: false so that the handler does not subscribe
void onSelect(BuildContext context, String value) {
  SettingsScope.of(context, listen: false).set(fontLevel, value);
}
```

### Scopes: Repositories im Widget-Baum

Ein **Scope** ist ein [`InheritedNotifier`](30-flutter-grundlagen.md#inheritednotifier-notifier-im-baum-bereitstellen), der ein Repository im Baum bereitstellt. Jeder Scope hat den Konstruktorparameter `repository:` und die Methode `static T of(BuildContext, {bool listen = true})`. Fehlt der Scope, schlägt ein `assert` fehl. `StorageProviders` setzt die Scopes von außen nach innen: Settings, ToolState, History, Favorites, Recents, Tabs, ToolData, AppMeta. Eine Änderung eines Repositories baut nur Widgets neu, die von diesem Scope abhängen.

```dart
// Where the scopes are placed (app/storage_providers.dart, shortened)
Widget build(BuildContext context) {
  return SettingsScope(
    repository: settings,
    child: ToolStateScope(
      repository: toolState,
      child: HistoryScope(
        repository: history,
        child: TabsScope(
          repository: tabs,
          child: widget.child,        // ... Favorites, Recents, ToolData, AppMeta in the same way
        ),
      ),
    ),
  );
}

// Reading from a view
final tabs = TabsScope.of(context);                       // rebuilds when the tab list changes
final count = tabs.count;
// Writing from a handler
TabsScope.of(context, listen: false).closeAll();
```

**Ablauf: Eine Einstellung ändern.**

1. Der Nutzer schaltet "Verlauf speichern" aus. Der Handler ruft `SettingsScope.of(context, listen: false).set(historyEnabled, false)`.
2. `set` vergleicht mit dem alten Wert, ändert den Bereichs-Datensatz und plant über den `WriteScheduler` einen Schreibvorgang (400 ms Entprellung).
3. `notifyListeners` baut alle Widgets neu, die `SettingsScope.of(context)` mit `listen: true` lesen. Der `HistoryRepository` liest den Wert beim nächsten Commit.
4. Nach dem Entprellen schreibt der Scheduler den JSON-Umschlag unter `gcw.v1.settings.general`. Bei `paused` schreibt `flush` sofort.

**Worauf achten.**

- Ein Datensatz liegt in genau einem Schlüssel und wird immer ganz ersetzt.
- Enums werden mit `name` gespeichert (nie Index), Zeiten als `int` (ms UTC).
- Ungültiges JSON: nur dieser Schlüssel wird gelöscht, der Standard greift. Aus dem Speicher dringt nie eine Ausnahme in die UI. Probleme gehen als `StorageProblem` an den `ErrorCenter`, ohne Inhalte.
- Scheitert das Öffnen des Speichers oder passt das Schema nicht, startet der **Safe-Mode**: Standardwerte, Speicher wird nie beschrieben, dauerhafter Hinweis im Rahmen. "Sichern" bleibt nutzbar.
- Der Start folgt einer festen Reihenfolge (Binding, Fehlerhaken, URL-Strategie, Registry, Fähigkeiten, Speicher, Migration, Repositories, Lebenszyklus-Flush, `runApp`). Dialoge erscheinen erst nach dem ersten Frame.
- Die Migration aus der Altapp wandelt Einstellungen, Koordinatenvorgaben, Werkzeug-Einstellungen und tool-eigene Daten einmalig um. Sie ist idempotent und additiv. Das Sichern und Laden (JSON, unverschlüsselt) schließt sensible Einstellungen aus.
- Hintergrund-Isolates lesen und schreiben nie im `KeyValueStore`. Nur das Haupt-Isolate hat Zugriff.
- Feste Grenzen (Verlauf 200 Einträge, Tab 16 KiB, höchstens 20 Tabs) stehen in `StorageLimits`, nirgends hartkodiert.

Spezifikation: `06-zustand.md` §1 bis §5, §11 bis §15, `01-architektur.md` §6. Zustand teilen allgemein: [ChangeNotifier, ValueNotifier, InheritedNotifier](30-flutter-grundlagen.md#2-zustand-teilen-changenotifier-valuenotifier-inheritednotifier).
