# 45 · Lang laufende Tools (Jobs)
Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Entwurf (Neubau nach Review R4) · Datum: 2026-12-02 · Betrifft: U3, Q2, P2, T4
Verbindlich: [`spec/15-jobs.md`](../../spec/15-jobs.md) (JOB-001 bis JOB-026), [`spec/06-fehler.md`](../../spec/06-fehler.md) (ERR-018), [`spec/09-build-server.md`](../../spec/09-build-server.md) (BUILD-012), [ADR-0034](../../adr/ADR-0034-job-stream.md), [ADR-0024](../../adr/ADR-0024-async-jobs.md), [ADR-0042](../../adr/ADR-0042-feldmodell-tool-arten.md)

Manche Tools rechnen Sekunden oder Minuten: ein Brute-Force über alle Schlüssel, eine Suche in Millionen Kombinationen.
Dieses Kapitel erklärt, wie solche Tools gebaut sind, damit die Oberfläche währenddessen nicht einfriert, ein
Fortschrittsbalken läuft und die Nutzerin abbrechen kann. Du lernst den Typ `JobTool`, den Strom von
Ereignissen (`Stream<JobEvent>` mit `JobProgress`, `JobPartial`, `JobDone`, `JobFailed`), den Zweck von
`RunContext.pause`, warum Abbruch ohne eigenen Code funktioniert, die App-Seite mit `JobController` und `GcwJobArea`
und die Server-Seite mit `JobRegistry` (Antwort 202, Status abfragen, `DELETE`, Antwort 429, Zeitlimit).
Danach kannst du ein langes Tool schreiben und testen. Das Tool-Modell insgesamt steht in
[Kapitel 12](12-tool-modell.md), Fehler in [Kapitel 40](40-fehler.md), den Server in [Kapitel 65](65-server.md).

## 1. Kurz oder lang: zwei Formen eines Tools
Die meisten Tools rechnen in Millisekunden. Sie sind eine Funktion: Modell hinein, Ergebnis hinaus
(`CalcTool.run`, `CodecTool.encode` und `decode`). Ein **Job** ist ein Tool, das so lange rechnet, dass man dabei
Rückmeldung braucht. Dafür gibt es eine dritte Tool-Art, `JobTool`:

```dart
// packages/gcw_core/lib/src/tool.dart
/// Kurzes Tool: eine Berechnung, ein Ergebnis. Darf asynchron sein
/// (`FutureOr`), z. B. um ein Asset zu laden.
abstract class CalcTool<M> extends Tool<M> {
  const CalcTool();

  FutureOr<Result<ToolOutput>> run(M model, RunContext ctx);
}

/// Langes Tool: liefert einen Strom von Ereignissen (Fortschritt, Ergebnis).
/// Abbruch = Abo kündigen; das Tool braucht dafür keinen Code (JOB-008).
abstract class JobTool<M> extends Tool<M> {
  const JobTool();

  Stream<JobEvent> runJob(M model, RunContext ctx);
}
```

Ein Tool hat **entweder** `run` **oder** `runJob`, nie beides ([JOB-001](../../spec/15-jobs.md)). Nach außen sehen
beide Formen gleich aus: `ToolEntry.runValues` liefert immer einen `Stream<JobEvent>`. Bei einem kurzen Tool ist das
ein Strom mit genau einem Ereignis (`JobDone` oder `JobFailed`, siehe `resultEvents` in
[Kapitel 40](40-fehler.md)). Dadurch braucht die App nur **eine** Verarbeitung für alles
([JOB-002](../../spec/15-jobs.md)). Die Verzweigung steht in einer Stelle:

```dart
// packages/gcw_core/lib/src/tool.dart (in ToolEntry.runValues)
return switch (tool) {
  CalcTool<Object?> t => resultEvents(t.run(model, ctx)),
  CodecTool<Object?> t => resultEvents(
    valid.mode == 'decode' ? t.decode(model) : t.encode(model),
  ),
  JobTool<Object?> t => t.runJob(model, ctx),
};
```

In der Definition markiert `longRunning: true` ein Job-Tool. Das Flag wirkt vor allem im Server (Abschnitt 6): Dort
darf ein langes Tool nicht innerhalb einer einzigen Anfrage laufen.

## 2. Was ist ein `Stream`? Und warum ein Strom statt eines Rückgabewerts?
Eine Funktion mit Rückgabewert liefert **einmal** etwas, am Ende. Ein Job soll zwischendurch Auskunft geben: „1.000
von 20.000.000 geschafft“, „Teilergebnis gefunden“, „fertig“. Dafür gibt es in Dart den **`Stream<T>`**, eine Folge
von Werten über die Zeit, wie ein Rohr, in das jemand nach und nach etwas wirft. Wer zuhört (`listen`), bekommt jedes Ereignis, sobald
es entsteht.

Einen Strom schreibt man mit `async*` und `yield`: Die Funktion läuft los, und jedes `yield` schickt ein Ereignis an
den Zuhörer, ohne die Funktion zu beenden. Ein `await` darin pausiert, ohne zu blockieren. Vergleich mit `Future`,
`Stream` und `Iterable` in [Kapitel 96](96-dart-flutter-referenz.md).

Es gibt genau vier Arten von Ereignissen. Sie stehen in
[`job.dart`](../../prototype/packages/gcw_core/lib/src/job.dart):

```dart
// packages/gcw_core/lib/src/job.dart
/// Basis aller Job-Ereignisse. `sealed` = feste Variantenliste.
sealed class JobEvent {
  const JobEvent();
}

/// Fortschritt: `done` von `total`. Ist `total` null, ist der Fortschritt
/// unbestimmt (z. B. „läuft, 5.432.000 Schritte“).
final class JobProgress extends JobEvent {
  final int done;
  final int? total;

  /// Optionaler Schlüssel für eine Phase („Suche läuft“); die UI übersetzt ihn.
  final String? phaseKey;

  const JobProgress(this.done, {this.total, this.phaseKey});
}

/// Teilergebnis, das schon vor dem Ende angezeigt werden darf.
final class JobPartial extends JobEvent {
  final ToolOutput output;
  const JobPartial(this.output);
}

/// Normales Ende mit Ergebnis.
final class JobDone extends JobEvent {
  final ToolOutput output;
  const JobDone(this.output);
}

/// Ende mit Fehler. Abbruch ist **kein** Fehler (ERR-018).
final class JobFailed extends JobEvent {
  final AppException error;
  const JobFailed(this.error);
}
```

```mermaid
%% caption: Die vier Ereignisse eines Jobs (gcw_core/lib/src/job.dart) und der RunContext, den jedes Tool bekommt.
classDiagram
  class JobEvent
  class JobProgress {
    +int done
    +int total
    +String phaseKey
  }
  class JobPartial {
    +ToolOutput output
  }
  class JobDone {
    +ToolOutput output
  }
  class JobFailed {
    +AppException error
  }
  class RunContext {
    +pause()
    +AssetSource assets
  }
  JobEvent <|-- JobProgress
  JobEvent <|-- JobPartial
  JobEvent <|-- JobDone
  JobEvent <|-- JobFailed
```

Was bedeuten die Ereignisse?

- **`JobProgress(done, total)`**: Ein Zwischenstand. `total == null` heißt „unbestimmt“, etwa bei einer Suche ohne
  bekannte Obergrenze; die Oberfläche zeigt dann einen laufenden statt eines gefüllten Balkens. Ein Prozentwert als
  `double` ist unzulässig ([JOB-004](../../spec/15-jobs.md)): Prozent ist eine Darstellung, keine Logik. Der optionale
  `phaseKey` ist ein Textschlüssel („Suche läuft“, „Verifiziere“), den die Oberfläche übersetzt.
- **`JobPartial(output)`**: Ein Teilergebnis, das man schon zeigen darf („bisher beste Lösung“). Der Server hält nur das
  letzte ([JOB-017](../../spec/15-jobs.md)).
- **`JobDone(output)`** und **`JobFailed(error)`**: Das Ende. Genau eines von beiden, danach kommt nichts mehr
  ([JOB-006](../../spec/15-jobs.md)). `JobFailed` trägt dieselbe `AppException` wie jeder andere Fehler.

Die Klasse ist `sealed`. Das hat dieselbe Wirkung wie bei `Result`: Jeder `switch` über ein `JobEvent` muss alle vier
Fälle behandeln, sonst kompiliert er nicht. Ein später hinzugefügtes fünftes Ereignis würde in der App und im Server
sofort sichtbar, nicht erst im Betrieb ([JOB-003](../../spec/15-jobs.md)).

## 3. Ein Job-Tool schreiben: der langsame Zähler
Der Prototyp enthält ein Beispiel-Tool, `slow_counter`: Es zählt bis zu einer Grenze und braucht dafür absichtlich
Zeit. Die Definition ([`definition.dart`](../../prototype/packages/gcw_core/lib/tools/jobs/slow_counter/definition.dart)):

```dart
// packages/gcw_core/lib/tools/jobs/slow_counter/definition.dart
const slowCounterDefinition = ToolDefinition(
  id: 'slow_counter',
  titleKey: 'tool.slow_counter',
  category: 'jobs',
  longRunning: true,
  body: FormBody([
    // Ganzzahl mit Grenzen: 0 und negative Werte sind Eingabefehler.
    FieldSpec('limit', 'slow_counter.limit', IntegerFieldKind(min: 1)),
  ]),
  keywords: ['slow_counter.keywords'],
);
```

Das Tool selbst ([`run.dart`](../../prototype/packages/gcw_core/lib/tools/jobs/slow_counter/run.dart)):

```dart
// packages/gcw_core/lib/tools/jobs/slow_counter/run.dart
final class SlowCounterTool extends JobTool<SlowCounterModel> {
  const SlowCounterTool();

  @override
  ToolDefinition get definition => slowCounterDefinition;

  @override
  SlowCounterModel create(FieldValues values) =>
      SlowCounterModel(values.integer('limit'));

  @override
  Stream<JobEvent> runJob(SlowCounterModel model, RunContext ctx) async* {
    final total = model.limit;
    for (var i = 0; i < total; i++) {
      if (i % 1000 == 0) {
        yield JobProgress(i, total: total); // Fortschritt melden
        await ctx.pause();
      }
      // Etwas Rechenarbeit, damit der Job nicht sofort fertig ist.
      var h = i;
      for (var k = 0; k < 8; k++) {
        h = (h * 31 + k) & 0x7fffffff;
      }
    }
    yield JobDone(NumberOutput(total)); // genau ein Abschluss
  }
}

ToolEntry createEntry() => const ToolEntry(SlowCounterTool());
```

Lies die Methode in drei Schritten. Die Schleife läuft von 0 bis `total`. Alle 1.000 Schritte meldet sie mit `yield` den
Fortschritt und wartet mit `await ctx.pause()` kurz (Abschnitt 4). Am Ende folgt genau ein `JobDone`. Die
Faustregel „etwa alle 1.000 Arbeitsschritte“ steht in [JOB-005](../../spec/15-jobs.md): Seltener macht den Balken
ruckelig und das Abbrechen träge, häufiger kostet Zeit.

Das Tool enthält **keinen Code für Abbruch**, keine Prüfung „wurde ich abgebrochen“, kein Token. Das ist der zentrale
Gedanke dieses Designs und Thema von Abschnitt 5.

Das Ergebnis ist ein `NumberOutput`. Ungültige Eingaben wie `limit < 1` erledigt die Feldprüfung des Kerns
(`IntegerFieldKind(min: 1)`): Das Tool selbst braucht keine Prüfung.

!shot[proto](proto-job-progress "Der langsame Zähler mit Fortschrittsbalken, Anzeige erledigt von gesamt und dem Knopf Cancel")

## 4. `RunContext` und `pause`: dem Browser Luft geben
Jedes Tool bekommt beim Ausführen einen `RunContext`:

```dart
// packages/gcw_core/lib/src/job.dart
final class RunContext {
  final Future<void> Function() pause;

  /// Asset-Quelle (Symboltabellen, große Daten); `null` = keine Assets.
  final AssetSource? assets;

  const RunContext({Future<void> Function()? pause, this.assets})
    : pause = pause ?? _noop;

  static Future<void> _noop() async {}
}
```

Der `RunContext` enthält **absichtlich nur zwei Dinge** ([JOB-007](../../spec/15-jobs.md)): `assets` (zum Beispiel Symboltabellen) und
`pause`. Keine Sprache, keine Oberfläche, kein Isolate. Dadurch bleibt der Kern flutterfrei und im Server unverändert
nutzbar. `Future<void> Function()` ist ein **Funktionstyp**: eine Funktion ohne Argumente, die ein `Future`
liefert. So bekommt der Kern eine Pause-Funktion, ohne Flutter zu kennen.

**Warum `pause`?** Ein Browser führt Dart-Code in **einem** Thread aus. Läuft eine Schleife zwei Sekunden ohne
Unterbrechung, kann der Browser in dieser Zeit nichts zeichnen: Die Seite wirkt eingefroren, und ein Klick auf
„Abbrechen“ wird nicht einmal gesehen. Mit `await ctx.pause()` gibt der Job die Kontrolle kurz ab. Der Browser zeichnet,
verarbeitet Klicks, und danach läuft der Job weiter. Auf dem Server und in der VM gibt es echte Threads (Isolates),
dort ist `pause` ein leerer Aufruf ([JOB-010](../../spec/15-jobs.md)): `RunContext()` ohne Argumente nutzt `_noop`.

Wie die Hosts `pause` belegen, unterscheidet sich im Prototyp:

| Host | `pause` | Datei |
|---|---|---|
| App | feste Pause von 8 ms bei jedem Aufruf | `job_controller.dart` |
| Server | `Future.delayed(Duration.zero)`: lässt andere Anfragen (zum Beispiel `/health`) zwischendurch laufen | `server.dart` |
| Test | leer (`const RunContext()`) | `run_tool.dart` |

```dart
// packages/gcw_app/lib/src/job_controller.dart
// Mini-Vereinfachung: feste Pause je 1.000 Schritte; der Web-Adapter
// würde zeitbasiert yielden (JOB-010).
final ctx = RunContext(
  pause: () => Future<void>.delayed(const Duration(milliseconds: 8)),
  assets: services.assets,
);
```

Die Spezifikation verlangt **zeitbasiert**: Der Web-Adapter soll nur dann wirklich pausieren, wenn seit der letzten
Pause mindestens 8 ms Rechenzeit vergangen sind ([JOB-010](../../spec/15-jobs.md)). Der Prototyp pausiert bei jedem Aufruf
8 ms; das ist einfacher, kostet aber bei sehr vielen Aufrufen Zeit (bei `limit` 20.000.000 sind es 20.000 Pausen). Der Zähler ist ein
Anschauungsbeispiel, kein Maßstab für echte Tools.

Zielbild: Die App führt `runJob` in einem **Isolate** aus, einem eigenen Dart-Thread mit eigenem Speicher, und
spiegelt die Ereignisse als Strom zurück ([JOB-011](../../spec/15-jobs.md), [JOB-022](../../spec/15-jobs.md)). Das Tool
startet nie selbst ein Isolate. Im Prototyp läuft der Job im Hauptthread; die Isolate-Lösung ist nicht gebaut.

## 5. Abbrechen ohne Code im Tool
Wie bricht man einen Job ab? Die klassische Antwort ist ein Abbruch-Token, das die Schleife regelmäßig prüft
(`if (token.isCancelled) return;`). Das hat zwei Nachteile: Man kann die Prüfung vergessen, und jedes Tool braucht
dafür Code. [ADR-0034](../../adr/ADR-0034-job-stream.md) wählt den umgekehrten Weg: Abbruch ist
**`StreamSubscription.cancel()`**. Wer einen Strom abonniert (`listen`), bekommt ein Objekt `StreamSubscription`.
Ruft er `cancel()` auf, beendet Dart den `async*`-Generator **am nächsten `yield`**. Danach laufen keine
Ereignisse mehr ([JOB-008](../../spec/15-jobs.md), [JOB-009](../../spec/15-jobs.md)).

Das ist Struktur statt Disziplin: Ein Tool, das `yield` benutzt, kann gar nicht anders als abbrechbar sein. Es gibt eine
Bedingung: Zwischen zwei `yield` muss die Arbeit kurz sein. Eine Schleife ohne `yield` kann nicht unterbrochen
werden. Darum gilt die Faustregel von Abschnitt 3: alle etwa 1.000 Schritte ein `yield`.

Abbruch ist **kein Fehler** ([ERR-018](../../spec/06-fehler.md)): Der Strom endet einfach, ohne `JobFailed`. Die Oberfläche kehrt in den
Ruhezustand zurück und zeigt keine Fehlermeldung.

## 6. Die App-Seite: `JobController` und `GcwJobArea`
Die Tool-Seite führt kein Tool selbst aus. Sie gibt `Run` an den **`JobController`**
([`job_controller.dart`](../../prototype/packages/gcw_app/lib/src/job_controller.dart)), einen `ChangeNotifier`, der
Abo, Fortschritt, Ergebnis und Fehler hält. Die Seite hört nur zu und zeichnet.

```dart
// packages/gcw_app/lib/src/job_controller.dart
class JobController extends ChangeNotifier {
  JobController(this.services);

  final AppServices services;

  StreamSubscription<JobEvent>? _subscription;
  int _runId = 0;

  bool running = false;
  int done = 0;
  int? total;
  ToolOutput? output;
  AppException? error;

  Future<void> start(ToolEntry entry, Map<String, Object?> values) async {
    final runId = ++_runId;
    // Altes Abo beenden, ohne den neuen Lauf zu blockieren: Der runId-Waechter
    // verwirft verspaetete Ereignisse des alten Laufs (JOB-014).
    if (_subscription != null) unawaited(_subscription!.cancel());

    running = true;
    done = 0;
    total = null;
    output = null;
    error = null;
    notifyListeners();
    // … RunContext bauen (Abschnitt 4)
```

Was hier passiert, Zeile für Zeile:

- **`++_runId`** vergibt jedem Start eine Nummer. Drückt die Nutzerin zweimal schnell „Run“, laufen kurz zwei Jobs.
  Ereignisse des alten Laufs, die noch unterwegs sind, tragen die alte Nummer und werden verworfen
  (`if (runId != _runId) return;`). So gewinnt der **neueste** Lauf („latest wins“, [JOB-014](../../spec/15-jobs.md)).
- **`unawaited(…cancel())`** beendet das alte Abo, ohne auf das Ende zu warten. Das alte Abo darf den neuen Lauf nicht
  aufhalten.
- Danach wird der Zustand zurückgesetzt und `notifyListeners()` ruft die Oberfläche.

Das Abo selbst verarbeitet die vier Ereignisse mit einem `switch` (der Auszug steht in
[Kapitel 40](40-fehler.md), Abschnitt 5). Endet der Strom, ohne dass `JobDone` oder `JobFailed` kam, setzt
`onDone` den Fehler `error_internal`, damit die Oberfläche nicht ewig im Zustand „läuft“ steht
([JOB-006](../../spec/15-jobs.md)). Abbrechen und Aufräumen:

```dart
// packages/gcw_app/lib/src/job_controller.dart
Future<void> cancel() async {
  await _subscription?.cancel();
  _subscription = null;
  running = false;
  done = 0;
  total = null;
  notifyListeners();
}

@override
void dispose() {
  _subscription?.cancel();
  super.dispose();
}
```

`dispose` kündigt das Abo, wenn die Seite aus dem Baum verschwindet (`tool_page.dart` ruft dafür `_job.dispose()`). Verlässt die Nutzerin die Seite, bricht der Job ab. Die Spezifikation verlangt zusätzlich: Ein
**Tab-Wechsel** bricht den Job ab, Eingaben bleiben ([NAV-011](../../spec/04-navigation.md),
[JOB-015](../../spec/15-jobs.md)). Weil der Rahmen die Tabs in einem `IndexedStack` am Leben hält
([Kapitel 35](35-navigation.md)), wird eine Tool-Seite beim bloßen Wechsel nicht entladen. Aus dem Code folgt, dass ein Job im
Hintergrund-Tab weiterläuft, bis der Tab geschlossen wird. Das ist nicht getestet und weicht von JOB-015 ab.

Der Fortschritt hat eine **eigene Anzeige**, damit alle Job-Tools gleich aussehen. `GcwJobArea`
([`job_area.dart`](../../prototype/packages/gcw_app/lib/src/job_area.dart)) erscheint **inline im Ergebnisbereich**, nicht als
Dialog ([JOB-012](../../spec/15-jobs.md)):

```dart
// packages/gcw_app/lib/src/job_area.dart
@override
Widget build(BuildContext context) {
  // Kein Job → kein Platzverbrauch.
  if (!running) return const SizedBox.shrink();

  // `total == null` → unbestimmter Balken; sonst Anteil 0…1.
  final value = total == null ? null : (done / total!).clamp(0.0, 1.0);
  final percent = total == null ? '' : '${(value! * 100).round()} %';
  // … Card mit LinearProgressIndicator(value: value, minHeight: 8),
  // Text "done / total · percent" und TextButton "Abbrechen" (Key 'cancel')
}
```

`LinearProgressIndicator(value: null)` zeichnet einen laufenden, unbestimmten Balken. Ein Wert zwischen 0 und 1 füllt
ihn. `clamp(0.0, 1.0)` verhindert, dass ein `done` größer als `total` den Balken aus dem Rahmen laufen lässt. Das
Abbrechen-Knopf gibt es **nur hier**: Ein früherer Stand des Prototyps zeigte „Cancel“ zweimal; die Tool-Seite verlässt sich
jetzt darauf, dass es in der Job-Anzeige genau einmal steht.

```mermaid
%% caption: Ein Job in der App. Die Tool-Seite startet über den JobController, der Strom liefert Ereignisse, GcwJobArea zeigt den Fortschritt, Cancel kündigt das Abo.
sequenceDiagram
  participant N as Nutzerin
  participant P as ToolPage
  participant J as JobController
  participant E as ToolEntry
  participant T as SlowCounterTool
  N->>P: drückt Run
  P->>J: start mit entry und values
  J->>E: runValues mit RunContext
  E->>T: runJob
  loop alle 1000 Schritte
    T-->>J: JobProgress done von total
    J-->>P: notifyListeners
    P-->>N: Balken wächst
    T->>T: await ctx.pause
  end
  N->>P: drückt Cancel
  P->>J: cancel
  J->>T: subscription.cancel
  Note over T: endet am nächsten yield
  J-->>P: running ist false
```

Der Zustand, den die Oberfläche sieht, lässt sich in vier Phasen beschreiben ([JOB-013](../../spec/15-jobs.md)):

```mermaid
%% caption: Zustände der Job-Anzeige in der App (abgeleitet aus running, output und error im JobController). Abbrechen führt zurück auf idle.
stateDiagram-v2
  [*] --> idle
  idle --> running : start
  running --> running : JobProgress oder JobPartial
  running --> done : JobDone
  running --> failed : JobFailed
  running --> idle : cancel
  done --> running : start
  failed --> running : start
  done --> idle : reset
  failed --> idle : reset
```

Das Diagramm ist eine Lesehilfe: Der `JobController` hat kein Feld „Zustand“, die Phase ergibt sich aus `running`,
`output` und `error`. `reset()` setzt die Anzeige zurück (zum Beispiel beim Mitgliederwechsel einer Familie).

Der UI-Test „Job: Fortschritt und Abbruch“ in
[`field_renderer_test.dart`](../../prototype/packages/gcw_app/test/field_renderer_test.dart) prüft den Ablauf mit
echten Widgets: Grenze 20.000.000 eingeben, „Run“ drücken, 50 ms warten, dann muss ein `LinearProgressIndicator` da
sein; „Cancel“ drücken, und er muss verschwinden.

## 7. Die Server-Seite: Jobs über HTTP
Im Server gibt es keine Oberfläche und keinen Strom, den jemand live beobachtet. Ein Aufruf, der Minuten dauert, würde
die Verbindung blockieren (Zeitlimits von Proxys, offene Sockets). Darum laufen lange Tools als **Job**: Der Client
startet ihn, bekommt sofort eine ID und fragt den Stand später ab. Die Regeln stehen in
[JOB-016 bis JOB-026](../../spec/15-jobs.md).

| Anfrage | Antwort | Bedeutung |
|---|---|---|
| `POST /tools/<id>/jobs` mit JSON-Body | `202 Accepted` mit `id`, `state`, `done`, `total`, `statusUrl` | Job gestartet |
| `GET /jobs/<id>` | `200` mit Stand und, wenn vorhanden, `output` oder `problem` | Fortschritt abfragen |
| `DELETE /jobs/<id>` | `200` mit Zustand `cancelled`, oder `409` | abbrechen |
| `POST /tools/<id>` auf ein Job-Tool | `409` mit Code `use_job_endpoint` | falscher Endpunkt ([JOB-016](../../spec/15-jobs.md)) |
| `POST /tools/<id>/jobs` auf ein kurzes Tool | `409` mit Code `not_a_job_tool` | kein Job-Tool |
| `POST …/jobs`, wenn schon zwei laufen | `429` mit `Retry-After: 5` | Grenze erreicht ([JOB-024](../../spec/15-jobs.md)) |
| `GET /jobs/<unbekannt>` | `404` mit `unknown_job` | abgelaufen oder nie vorhanden |

Der Ablauf sieht so aus:

```mermaid
%% caption: Ein Job über REST. POST startet und liefert sofort 202, GET fragt den Stand ab, DELETE bricht ab und liefert beim zweiten Mal 409.
sequenceDiagram
  participant C as Client
  participant S as GcwApi
  participant R as JobRegistry
  participant T as SlowCounterTool
  C->>S: POST /tools/slow_counter/jobs mit limit
  S->>R: start mit entry und values
  R->>T: runValues, abonniert den Strom
  R-->>S: Started mit Job
  S-->>C: 202 mit id und statusUrl
  C->>S: GET /jobs/id
  S-->>C: 200 state running, done, total
  C->>S: DELETE /jobs/id
  S->>R: cancel
  R->>T: subscription.cancel
  S-->>C: 200 state cancelled
  C->>S: DELETE /jobs/id
  S-->>C: 409 not_running
```

Die Verwaltung liegt in `JobRegistry`
([`jobs.dart`](../../prototype/packages/gcw_server/lib/src/jobs.dart)). Ein Job hat einen Zustand, einen Fortschritt und
das letzte Ergebnis:

```dart
// packages/gcw_server/lib/src/jobs.dart
/// `running` → `done` | `failed` | `cancelled` (JOB-018).
enum JobState { running, done, failed, cancelled }

final class Job {
  Job(this.id, this.entry);

  final String id;
  final ToolEntry entry;
  JobState state = JobState.running;
  int done = 0;
  int? total;
  ToolOutput? output;
  AppException? error;
  DateTime touched = DateTime.now();
  // …
}
```

```mermaid
%% caption: Zustände eines Server-Jobs (JobState in gcw_server/lib/src/jobs.dart).
stateDiagram-v2
  [*] --> running : POST jobs
  running --> done : JobDone
  running --> failed : JobFailed oder Zeitlimit
  running --> cancelled : DELETE
  done --> [*] : nach jobTtl entfernt
  failed --> [*] : nach jobTtl entfernt
  cancelled --> [*] : nach jobTtl entfernt
```

Das Starten ist der Kern der Verwaltung:

```dart
// packages/gcw_server/lib/src/jobs.dart
StartResult start(
  ToolEntry entry,
  Map<String, Object?> values,
  RunContext ctx,
) {
  _prune();
  final running = _jobs.values.where((j) => j.state == JobState.running);
  if (running.length >= _config.maxConcurrentJobs) return TooManyJobs();

  final job = Job(_newId(), entry);
  _jobs[job.id] = job;
  job._subscription = entry
      .runValues(values, ctx)
      .listen(
        (event) => _apply(job, event),
        onError: (Object error) =>
            _fail(job, const AppException('error_internal')),
        cancelOnError: true,
      );
  // Sicherheitsnetz: Kein Job läuft ewig (JOB-024).
  Timer(_config.jobTimeout, () {
    if (job.state == JobState.running) {
      unawaited(job._subscription?.cancel());
      _fail(job, AppException.limit(kind: LimitKind.time));
    }
  });
  return Started(job);
}
```

Mehrere Entscheidungen stecken darin:

- **`_prune()`** räumt zuerst beendete Jobs ab, die älter als `jobTtl` (10 Minuten) sind, damit der Speicher nicht
  wächst. Jobs leben nur im Arbeitsspeicher; ein Neustart des Servers verliert sie
  ([JOB-019](../../spec/15-jobs.md)).
- **Begrenzung:** Laufen schon `maxConcurrentJobs` (Standard 2), kommt `TooManyJobs`, und der Server antwortet mit `429`. Es
  gibt keine Warteschlange: Wer zu viel schickt, bekommt eine klare Antwort statt einer endlosen Wartezeit.
- **Zufällige IDs:** `_newId()` nutzt `Random.secure()` mit 12 Zufallsbytes, kodiert als Base64. Fortlaufende Nummern wären
  erratbar; mit der ID kann jeder den Job abfragen oder abbrechen.
- **Zeitlimit:** Ein `Timer` bricht den Job nach `jobTimeout` ab und setzt `failed` mit `AppException.limit(kind: time)`.
  Das Limit ist ein Sicherheitsnetz gegen Jobs, die nie fertig werden.
- **Dasselbe `runValues` wie die App:** Der Server hat keine Job-Logik pro Tool. Das Tool kann in der App und im Server
  genau denselben Code laufen lassen.

Die Auswertung der Ereignisse (`_apply`) ist der Gegenpart des `switch` im `JobController`: `JobProgress` setzt
`done` und `total`, `JobPartial` überschreibt `output` (es gilt nur das letzte), `JobDone` setzt `output` und den Zustand `done`, `JobFailed`
setzt `failed`. `cancel` kündigt das Abo und setzt `cancelled`; auf einem nicht laufenden Job liefert es `false`, und
die Antwort ist `409`.

Die Konfiguration steht gebündelt in [`config.dart`](../../prototype/packages/gcw_server/lib/src/config.dart):

```dart
// packages/gcw_server/lib/src/config.dart
const ServerConfig({
  this.assetRoot = 'packages/gcw_core',
  this.maxConcurrentJobs = 2,
  this.jobTtl = const Duration(minutes: 10),
  this.syncTimeout = const Duration(seconds: 10),
  this.jobTimeout = const Duration(seconds: 30),
});
```

Kurze Tools haben ein eigenes Zeitlimit (`syncTimeout`, 10 s, Antwort `504`, siehe [Kapitel 40](40-fehler.md)). Ein Job
läuft höchstens `jobTimeout` (Standard 10 Minuten, JOB-026). `ServerConfig.fromEnvironment()` liest `GCW_JOB_MAX`,
`GCW_JOB_TTL_MS`, `GCW_JOB_TIMEOUT_MS`, `GCW_TIMEOUT_MS` und `GCW_ASSET_ROOT`.

```mermaid
%% caption: Grenzen des Servers für Jobs. Mehr als zwei gleichzeitige Jobs bekommen 429, ein Job endet spätestens nach dem Zeitlimit.
flowchart TB
  A["POST jobs"] --> B{"laufende Jobs gleich Grenze"}
  B -->|"ja"| C["429 und Retry-After 5"]
  B -->|"nein"| D["Job starten, 202"]
  D --> E{"Ende vor Zeitlimit"}
  E -->|"ja"| F["done oder failed"]
  E -->|"nein"| G["Abo kuendigen, failed mit error_limit"]
```

## 8. So setzt du es um
**Ein neues langes Tool anlegen.** Die Schritte unterscheiden sich von einem normalen Tool
([Kapitel 20](20-neues-tool.md)) nur an vier Stellen:

1. In `definition.dart` setzt du `longRunning: true`. Das Flag steuert die Server-Route.
2. In `run.dart` erbt die Klasse von `JobTool<MeinModell>` und überschreibt `runJob(model, ctx)` mit `async*`.
3. In der Schleife meldest du etwa alle 1.000 Schritte `yield JobProgress(i, total: total)` und rufst danach
   `await ctx.pause()`.
4. Am Ende genau **ein** `yield JobDone(…)` oder `yield JobFailed(…)`. Dann `return` oder Ende der Methode.

```dart
// Vorlage nach packages/gcw_core/lib/tools/jobs/slow_counter/run.dart
@override
Stream<JobEvent> runJob(MeinModell model, RunContext ctx) async* {
  final total = model.limit;
  for (var i = 0; i < total; i++) {
    if (i % 1000 == 0) {
      yield JobProgress(i, total: total);
      await ctx.pause();
    }
    // … ein Arbeitsschritt
  }
  yield JobDone(NumberOutput(total));
}
```

Was du **nicht** tust: keine Abbruchprüfung einbauen, keinen eigenen Fortschrittsbalken zeichnen, keine Texte für die Oberfläche
erzeugen, kein Isolate starten, keine Zeit oder Zufallszahl über den `RunContext` holen
([JOB-007](../../spec/15-jobs.md), [JOB-020](../../spec/15-jobs.md)). Fehler meldest du als `yield JobFailed(AppException(…))`.

**Den Job testen.** Der Kerntest läuft ohne Oberfläche. `runValues` liefert den Strom, `toList()` sammelt alle
Ereignisse (genau wie `runTool` in `test/support/run_tool.dart`):

```dart
// Test-Skizze nach dem Muster von run_tool.dart
final entry = toolEntries.firstWhere((e) => e.id == 'slow_counter');
final events = await entry.runValues({'limit': 3000}, const RunContext()).toList();
expect(events.whereType<JobProgress>(), isNotEmpty);
expect(events.last, isA<JobDone>());
```

Der Abbruch-Test nutzt `listen` statt `toList`, wartet auf das erste `JobProgress` und ruft `cancel()` auf. Danach darf kein
`JobDone` mehr eintreffen. Der Prototyp prüft den Abbruch in der Oberfläche
(`field_renderer_test.dart`, „Job: Fortschritt und Abbruch“) und im Server (`api_test.dart`, „Job: 202, Fortschritt,
Abbruch, 409 beim zweiten DELETE“). Einen reinen Kerntest für den Abbruch gibt es nicht.

**Einen Job per REST ausprobieren.** Nach dem Start des Servers ([Kapitel 65](65-server.md)):

```powershell
$job = Invoke-RestMethod -Method Post -Uri http://localhost:8080/tools/slow_counter/jobs -ContentType 'application/json' -Body '{"limit": 2000000}'
Invoke-RestMethod -Uri "http://localhost:8080/jobs/$($job.id)"
Invoke-RestMethod -Method Delete -Uri "http://localhost:8080/jobs/$($job.id)"
```

(Der Port ist Standard 8080 in `startServer`. Die Befehle sind die HTTP-Aufrufe aus Abschnitt 7 und im Handbuch nicht
ausgeführt.)

## 9. Häufige Fehler
| Fehler | Folge | Richtig |
|---|---|---|
| Schleife ohne `yield` und `pause` | Oberfläche friert ein (Web), Abbruch wirkt nicht | alle etwa 1.000 Schritte `yield JobProgress` und `await ctx.pause()` |
| zwei Abschlüsse (`JobDone` und danach `JobFailed`) | der zweite wird ignoriert oder verwirrt den Host | genau ein Abschluss ([JOB-006](../../spec/15-jobs.md)) |
| Abbruch-Flag im Tool | doppelter, vergessbarer Mechanismus | `cancel()` am Abo, sonst nichts |
| Prozentwert als `double` melden | Darstellung in der Logik ([JOB-004](../../spec/15-jobs.md)) | `done` und `total` |
| eigener Fortschrittsdialog im Tool | uneinheitlich, `Navigator.pop` im `build` | `GcwJobArea` ([JOB-012](../../spec/15-jobs.md)) |
| `longRunning` vergessen | im Server läuft das Tool synchron im Request und kann in das Zeitlimit laufen | `longRunning: true` in der Definition |
| Abbruch als Fehler melden | Nutzerin sieht eine Fehlermeldung für ihre eigene Aktion | Abbruch ist stilles Ende ([ERR-018](../../spec/06-fehler.md)) |
| Job-ID im Server fortlaufend | erratbar | zufällige IDs ([JOB-019](../../spec/15-jobs.md)) |

## 10. Wo steht was
| Thema | Spezifikation | Prototyp | Test |
|---|---|---|---|
| Ereignisse, `JobTool` | [JOB-001 bis JOB-006](../../spec/15-jobs.md) | `job.dart`, `tool.dart`, `slow_counter/run.dart` | `registry_coverage_test.dart` (Tool vorhanden) |
| `RunContext`, `pause` | [JOB-007, JOB-010](../../spec/15-jobs.md) | `job.dart`, `job_controller.dart`, `server.dart` | – |
| Abbruch | [JOB-008, JOB-009](../../spec/15-jobs.md), [ERR-018](../../spec/06-fehler.md) | `job_controller.dart` (`cancel`, `dispose`) | `field_renderer_test.dart` (Job), `api_test.dart` |
| Anzeige | [JOB-012, JOB-013](../../spec/15-jobs.md) | `job_area.dart` | `field_renderer_test.dart` (Job) |
| „Latest wins“ | [JOB-014](../../spec/15-jobs.md) | `job_controller.dart` (`_runId`) | – |
| Server-Jobs | [JOB-016 bis JOB-026](../../spec/15-jobs.md), [BUILD-012](../../spec/09-build-server.md) | `server.dart`, `jobs.dart`, `config.dart` | `api_test.dart` |
| Isolate in der App | [JOB-011, JOB-022, JOB-023](../../spec/15-jobs.md) | **nicht gebaut** | – |
| 30-s-Limit in der App | [JOB-021](../../spec/15-jobs.md) | **nicht gebaut** | – |

Anforderungen: [U3, Q2, P2, T4](../../anforderungen.md).

## 11. Abweichungen zwischen Spezifikation und Prototyp
- **Isolate:** [JOB-011](../../spec/15-jobs.md) will `runJob` in der App in einem Isolate. Der Prototyp läuft im
  Hauptthread und gibt per `pause` Luft.
- **Zeitlimit in der App:** [JOB-021](../../spec/15-jobs.md) verlangt 30 s auch in der App (`ToolDefinition.timeLimit`).
  Im Prototyp gibt es das Limit nur im Server (`jobTimeout`).
- **Zeitbasierte Pause:** [JOB-010](../../spec/15-jobs.md) verlangt Pausen nur, wenn seit dem letzten Yield 8 ms vergangen
  sind. Der Prototyp pausiert bei jedem Aufruf 8 ms.
- **Konfiguration des Servers:** [BUILD-013](../../spec/09-build-server.md) und [JOB-026](../../spec/15-jobs.md) nennen die
  Variablen `GCW_JOB_MAX`, `GCW_JOB_TTL_MS`, `GCW_JOB_TIMEOUT_MS` und `GCW_TIMEOUT_MS`. Der Prototyp liest sie alle; das Job-Zeitlimit ist wie in
  [JOB-026](../../spec/15-jobs.md) 600000 ms.
- **Neustart bei geänderter Eingabe:** [JOB-014](../../spec/15-jobs.md) verlangt neuen Start, wenn sich die Eingabe während
  des Laufs ändert. Der Prototyp startet nur neu, wenn die Nutzerin erneut „Run“ drückt.
- **Tab-Wechsel:** [JOB-015](../../spec/15-jobs.md) und [NAV-011](../../spec/04-navigation.md) verlangen Abbruch beim
  Tab-Wechsel, der Prototyp bricht beim Entladen der Seite ab.
