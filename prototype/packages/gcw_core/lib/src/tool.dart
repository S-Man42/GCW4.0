/// Der Tool-Vertrag: Definition (Daten), Tool (Verhalten), Eintrag (Aufruf).
/// (TOOL-001–042, ADR-0003, ADR-0028, ADR-0033, ADR-0039, ADR-0042)
///
/// Überblick für Einsteiger:
///
/// | Baustein          | Wo                 | Was er enthält                        |
/// |-------------------|--------------------|---------------------------------------|
/// | `ToolDefinition`  | `definition.dart`  | nur Daten: ID, Titel, Felder, Gruppen |
/// | `CalcTool<M>` …   | `run.dart`         | `create` (Modell bauen) + Rechnen     |
/// | `ToolEntry`       | generiert          | prüft Werte, ruft das Tool auf        |
///
/// Es gibt **drei Arten** von Tools. Die Art ist ein Typ, kein Schalter:
/// - `CalcTool`: rechnet einmal und liefert ein `Result` (Division, Flaggen).
/// - `CodecTool`: hat zwei Richtungen `encode`/`decode` (ROT-13, Base64).
/// - `JobTool`: läuft lange und meldet Fortschritt (Langsamer Zähler).
///
/// Warum `sealed`? `ToolEntry.runValues` macht einen `switch` über die Art. Der
/// Compiler prüft, dass jede Art behandelt ist. Ein Tool kann nicht „ein
/// bisschen Codec“ sein – genau das verlangt T5 („sauber unterscheidbar“).
library;

import 'dart:async';

import 'fields.dart';
import 'job.dart';
import 'result.dart';

/// Ob ein Tool im REST-Server erreichbar ist (ADR-0030).
enum ServerExposure { exposed, omitted }

/// Datenbeschreibung der Oberfläche. Die App zeichnet daraus die Seite; das
/// Tool selbst enthält keine Widgets (U1, UI-008).
sealed class ToolBody {
  const ToolBody();

  /// Die Eingabefelder, egal welche Variante.
  List<FieldSpec> get fields;
}

/// Regelfall: Felder untereinander, darunter das Ergebnis.
final class FormBody extends ToolBody {
  @override
  final List<FieldSpec> fields;
  const FormBody(this.fields);
}

/// Familie: erst ein Mitglied wählen, dann dieselben Felder für alle.
final class FamilyBody extends ToolBody {
  final List<Choice> members;
  @override
  final List<FieldSpec> fields;
  const FamilyBody(this.members, this.fields);
}

/// Metadaten eines Tools. **Nur Daten**, keine Funktionen: Diese Klasse wird
/// beim App-Start für Liste und Suche geladen, das Tool-Modul erst beim Öffnen
/// (TOOL-002, TOOL-023, P4).
final class ToolDefinition {
  /// Stabile ID (snake_case). Steht in Links, Verlauf, Tabs und REST.
  final String id;

  /// Statischer Textschlüssel des Titels, nie `'tool.' + id` (L10N-002).
  final String titleKey;
  final String category;
  final ToolBody body;

  /// `true` = Codec-Tool: Die UI zeigt den Umschalter, der Schlüssel `mode`
  /// ist erlaubt. Muss zur Tool-Art passen (TOOL-030; geprüft in `rot13_test`).
  final bool codec;

  /// `true` = Job-Tool: Fortschritt, Abbruch, im Server nur als Job.
  final bool longRunning;
  final ServerExposure server;

  /// Suchbegriffe (Textschlüssel oder Wörter), beim Tool statt zentral.
  final List<String> keywords;

  /// Auswahlgruppen, in denen das Tool erscheint (TOOL-012).
  final List<String> groups;

  /// Position in Gruppen (kleiner = weiter vorn); gleiche Werte nach `id` (T3).
  final int order;

  const ToolDefinition({
    required this.id,
    required this.titleKey,
    required this.category,
    required this.body,
    this.codec = false,
    this.longRunning = false,
    this.server = ServerExposure.exposed,
    this.keywords = const [],
    this.groups = const [],
    this.order = 0,
  });

  /// Alle Schlüssel, die dieses Tool annimmt (TOOL-041) – abgeleitet, nie gepflegt.
  Set<String> get acceptedKeys {
    final fields = body.fields;
    return {
      for (final field in fields) field.id,
      if (body is FamilyBody) memberKey,
      if (codec) modeKey,
      if (fields.any((f) => f.kind is CoordinateFieldKind)) ...[
        formatKey,
        subtypeKey,
      ],
    };
  }
}

/// Basis aller Tools. `M` ist das Modell, das `create` aus geprüften Werten baut.
sealed class Tool<M> {
  const Tool();

  ToolDefinition get definition;

  /// Baut das Modell aus **bereits geprüften** Werten. Hier steht keine
  /// Typprüfung mehr – die hat der Kern erledigt (ADR-0042).
  M create(FieldValues values);
}

/// Kurzes Tool: eine Berechnung, ein Ergebnis. Darf asynchron sein
/// (`FutureOr`), z. B. um ein Asset zu laden.
abstract class CalcTool<M> extends Tool<M> {
  const CalcTool();

  FutureOr<Result<ToolOutput>> run(M model, RunContext ctx);
}

/// Encode/Decode-Tool: zwei reine Funktionen. Welche läuft, entscheidet der
/// Kern anhand des Schlüssels `mode` – das Tool sieht die Richtung nie (T5).
abstract class CodecTool<M> extends Tool<M> {
  const CodecTool();

  Result<ToolOutput> encode(M model);
  Result<ToolOutput> decode(M model);
}

/// Langes Tool: liefert einen Strom von Ereignissen (Fortschritt, Ergebnis).
/// Abbruch = Abo kündigen; das Tool braucht dafür keinen Code (JOB-008).
abstract class JobTool<M> extends Tool<M> {
  const JobTool();

  Stream<JobEvent> runJob(M model, RunContext ctx);
}

/// Wandelt ein (ggf. asynchrones) `Result` in den einheitlichen Ereignisstrom.
Stream<JobEvent> resultEvents(FutureOr<Result<ToolOutput>> result) async* {
  switch (await result) {
    case Ok(:final value):
      yield JobDone(value);
    case Err(:final error):
      yield JobFailed(error);
  }
}

/// Eintrag in der Registry: ein typgelöschter Adapter um ein Tool.
///
/// *Typgelöscht* (type erasure) heißt: Die Registry ist eine `List<ToolEntry>`,
/// obwohl jedes Tool ein anderes Modell `M` hat. App und Server rufen nur
/// `runValues` auf und müssen den Modelltyp nie kennen.
final class ToolEntry {
  final Tool<Object?> tool;
  const ToolEntry(this.tool);

  ToolDefinition get definition => tool.definition;
  String get id => definition.id;

  /// **Einziger** Einstieg für App und Server: prüfen, Modell bauen, ausführen.
  Stream<JobEvent> runValues(Map<String, Object?> values, RunContext ctx) {
    final body = definition.body;
    final checked = validateValues(
      body.fields,
      values,
      members: body is FamilyBody ? [for (final m in body.members) m.id] : null,
      codec: definition.codec,
      catalogs: ctx.catalogs,
    );
    final FieldValues valid;
    switch (checked) {
      case Err(:final error):
        return resultEvents(Err(error));
      case Ok(:final value):
        valid = value;
    }
    final model = tool.create(valid);
    return switch (tool) {
      CalcTool<Object?> t => resultEvents(t.run(model, ctx)),
      CodecTool<Object?> t => resultEvents(
        valid.mode == 'decode' ? t.decode(model) : t.encode(model),
      ),
      JobTool<Object?> t => t.runJob(model, ctx),
    };
  }
}

/// Ein Tool mit dieser ID gibt es nicht (alter Tab, veralteter Link).
/// Eigener Typ statt `StateError`: `Error` heißt Programmierfehler (TOOL-042).
final class UnknownToolException implements Exception {
  final String id;
  const UnknownToolException(this.id);

  @override
  String toString() => 'UnknownToolException($id)';
}
