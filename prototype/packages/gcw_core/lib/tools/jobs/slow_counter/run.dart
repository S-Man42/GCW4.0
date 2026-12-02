/// Langsamer Zähler: ein `JobTool` – liefert einen Strom von Ereignissen.
///
/// Für Einsteiger:
/// - `async*` macht aus der Funktion einen **Stream**: Jedes `yield` schickt
///   ein Ereignis an den Zuhörer (App oder Server), ohne die Funktion zu beenden.
/// - `await ctx.pause()` gibt die Kontrolle kurz ab. Im Browser gibt es nur
///   einen Thread; ohne Pause würde die Oberfläche einfrieren (JOB-010).
/// - Abbruch braucht **keinen** Code: Kündigt der Zuhörer das Abo, läuft die
///   Funktion nach dem nächsten `yield` nicht weiter (JOB-008).
library;

import '../../../src/fields.dart';
import '../../../src/job.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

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
