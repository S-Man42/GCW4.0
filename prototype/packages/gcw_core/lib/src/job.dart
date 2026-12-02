/// Job-Modell (ADR-0034, JOB-001…026).
///
/// Ein langes Tool ist hier **keine** Funktion mit Rückgabewert, sondern ein
/// `Stream<JobEvent>`: Es tropft Ereignisse heraus, während es rechnet.
///
/// Sprachliche Hinweise:
/// - `Stream<T>` ist eine Folge von Werten über die Zeit (wie ein Rohr).
///   `async*` erzeugt ihn: Jedes `yield` schickt einen Wert, `await` pausiert.
/// - `sealed class JobEvent` + `final class`-Varianten: Der `switch` in der UI
///   muss alle vier Fälle behandeln – kein Ereignis kann „vergessen“ werden.
/// - `Future<void> Function()` ist ein **Funktionstyp**: eine Funktion, die
///   nichts zurückgibt (außer einem Future). So bekommt der Kern eine Pause-
///   Funktion, ohne Flutter zu kennen.
library;

import 'assets.dart';
import 'fields.dart' show Catalogs;
import 'result.dart';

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

/// Was ein Tool vom Host braucht – mehr nicht (JOB-007).
///
/// - `pause`: Im Web muss der Browser zwischen Rechenblöcken zeichnen können.
///   Auf VM/Server ist die Funktion ein No-op.
/// - Absichtlich **keine** Locale, keine UI, kein Isolate: Der Kern bleibt
///   flutterfrei und im Server unverändert nutzbar (P2).
final class RunContext {
  final Future<void> Function() pause;

  /// Asset-Quelle (Symboltabellen, große Daten); `null` = keine Assets.
  final AssetSource? assets;

  /// Kataloge der Erweiterungspunkte für die Feldprüfung (ARC-030). App und
  /// Server übergeben `catalogs` aus `lib/catalogs.dart`; leer = keine
  /// Formate/Einheiten/Alphabete (reicht für Tools ohne solche Felder).
  final Catalogs catalogs;

  /// `pause ?? _noop` ist ein **Default**: Wer nichts übergibt, bekommt die
  /// leere Funktion. `const` erlaubt `const RunContext()`.
  const RunContext({
    Future<void> Function()? pause,
    this.assets,
    this.catalogs = const Catalogs(),
  }) : pause = pause ?? _noop;

  static Future<void> _noop() async {}
}

/// Ausgabe eines Tools (hier nur der Ausschnitt, den den Prototyp braucht).
/// `sealed` sorgt dafür, dass die JSON-Abbildung im Server vollständig ist.
sealed class ToolOutput {
  const ToolOutput();
}

final class TextOutput extends ToolOutput {
  final String value;
  const TextOutput(this.value);
}

final class NumberOutput extends ToolOutput {
  final num value;
  const NumberOutput(this.value);
}

/// Tabelle als **Daten** (ADR-0020): Spaltenköpfe als Textschlüssel, Zellen als
/// Text. Kein Widget im Kern – die App zeichnet sie (`GcwResult`), der Server
/// liefert sie als JSON. Jede Zeile hat so viele Zellen wie es Spalten gibt.
final class TableOutput extends ToolOutput {
  final List<String> columnKeys;
  final List<List<String>> rows;
  TableOutput(this.columnKeys, this.rows)
    : assert(rows.every((row) => row.length == columnKeys.length));
}

/// Mehrere Ausgaben eines Laufs, je mit Überschrift (Textschlüssel), z. B.
/// „Ergebnis“ und „Alle Rotationen“. Die App zeigt einen Abschnitt je Eintrag
/// mit eigenem Kopierknopf (ui:`GcwResult.sections`).
final class SectionsOutput extends ToolOutput {
  final List<({String labelKey, ToolOutput output})> sections;
  const SectionsOutput(this.sections);
}
