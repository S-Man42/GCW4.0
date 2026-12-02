// Test-Helfer für Logiktests (TEST-006): ein Tool per ID mit Rohwerten
// ausführen – genau wie App und Server (`ToolEntry.runValues`).
//
// Warum über die Registry statt direkt `MyTool().run(model)`? So prüft jeder
// Test auch die Feldbeschreibung und die zentrale Prüfung mit. Ein Tippfehler
// im Feldnamen fällt sofort auf (`error_field_unknown`).
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/all_tools.dart';
import 'package:test/test.dart';

/// Führt das Tool aus und liefert das letzte Ereignis.
Future<JobEvent> runTool(String id, Map<String, Object?> values) async {
  final entry = toolEntries.firstWhere((e) => e.id == id);
  final events = await entry
      .runValues(values, RunContext(catalogs: catalogs))
      .toList();
  return events.last;
}

/// Erwartet Erfolg und liefert die Ausgabe.
Future<ToolOutput> runOk(String id, Map<String, Object?> values) async {
  final event = await runTool(id, values);
  expect(event, isA<JobDone>(), reason: '$event');
  return (event as JobDone).output;
}

/// Erwartet einen erwarteten Fehler und liefert ihn.
Future<AppException> runErr(String id, Map<String, Object?> values) async {
  final event = await runTool(id, values);
  expect(event, isA<JobFailed>(), reason: '$event');
  return (event as JobFailed).error;
}
