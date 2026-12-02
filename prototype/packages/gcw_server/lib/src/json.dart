/// JSON-Abbildung: Ausgaben, Fehler, HTTP-Status (ADR-0020, ERR-012, BUILD-010).
///
/// Diese Datei ist die **einzige** Stelle, die weiß, wie ein `AppException`
/// zu einem HTTP-Status wird. Der Kern kennt kein HTTP.
library;

import 'dart:convert';
import 'dart:io';

import 'package:gcw_core/gcw_core.dart';

import 'jobs.dart';

/// Tool-Ausgabe → JSON. Der `switch` über die sealed `ToolOutput` erzwingt
/// einen Fall je Ausgabeart; eine neue Art ohne JSON kompiliert nicht.
Map<String, Object?> outputJson(ToolOutput output) => {
  'type': outputType(output),
  'value': switch (output) {
    TextOutput(:final value) => value,
    NumberOutput(:final value) => value,
    // Tabelle: Spaltenköpfe bleiben Textschlüssel (der Client übersetzt).
    TableOutput(:final columnKeys, :final rows) => {
      'columns': columnKeys,
      'rows': rows,
    },
    SectionsOutput(:final sections) => [
      for (final s in sections)
        {'label': s.labelKey, 'output': outputJson(s.output)},
    ],
  },
};

/// Typname und JSON-Schema je Ausgabeart – **eine** Stelle für Antwort und
/// OpenAPI (BUILD-015). Der `switch` ist erschöpfend: Eine neue
/// `ToolOutput`-Art kompiliert erst, wenn sie hier steht.
String outputType(ToolOutput output) => switch (output) {
  TextOutput() => 'text',
  NumberOutput() => 'number',
  TableOutput() => 'table',
  SectionsOutput() => 'sections',
};

/// Beispiel je Ausgabeart, damit `openapi.dart` die Varianten aufzählen kann.
/// Der Test `api_test` prüft, dass jede Art genau einmal vorkommt.
final List<ToolOutput> outputSamples = [
  const TextOutput(''),
  const NumberOutput(0),
  TableOutput(const [], const []),
  const SectionsOutput([]),
];

/// JSON-Schema des Werts je Typname.
Map<String, Object?> outputValueSchema(ToolOutput output) => switch (output) {
  TextOutput() => {'type': 'string'},
  NumberOutput() => {'type': 'number'},
  TableOutput() => {
    'type': 'object',
    'properties': {
      'columns': {
        'type': 'array',
        'items': {'type': 'string'},
      },
      'rows': {
        'type': 'array',
        'items': {
          'type': 'array',
          'items': {'type': 'string'},
        },
      },
    },
  },
  SectionsOutput() => {
    'type': 'array',
    'items': {
      'type': 'object',
      'properties': {
        'label': {'type': 'string'},
        'output': {r'$ref': '#/components/schemas/ToolOutput'},
      },
    },
  },
};

/// Fehlerart → HTTP-Status.
int statusFor(AppException error) => switch (error.kind) {
  ErrorKind.input => HttpStatus.unprocessableEntity,
  ErrorKind.capability => HttpStatus.badRequest,
  ErrorKind.io => HttpStatus.badGateway,
  ErrorKind.limit => HttpStatus.gatewayTimeout,
  ErrorKind.internal => HttpStatus.internalServerError,
};

/// `AppException` → problem+json (RFC 9457). Keine Stacktraces, keine Interna.
Map<String, Object?> problemJson(AppException error) => {
  'type': 'about:blank',
  'title': error.code,
  'code': error.code,
  'kind': error.kind.name,
  if (error.limitKind != null) 'limit': error.limitKind!.name,
  if (error.fields.isNotEmpty) 'fields': error.fields,
};

Map<String, Object?> jobJson(Job job) => {
  'id': job.id,
  'state': job.state.name,
  'done': job.done,
  'total': job.total,
  if (job.output != null) 'output': outputJson(job.output!),
  if (job.error != null) 'problem': problemJson(job.error!),
};

/// Schreibt JSON und schließt die Antwort.
void writeJson(HttpResponse response, int status, Map<String, Object?> body) {
  response
    ..statusCode = status
    ..headers.contentType = status >= 400
        ? ContentType('application', 'problem+json', charset: 'utf-8')
        : ContentType.json
    ..write(jsonEncode(body))
    ..close();
}

/// Kleine Fehlerantwort für Routing und Protokoll (kein Tool-Fehler).
void writeProblem(
  HttpResponse response,
  int status,
  String code,
  String detail,
) => writeJson(response, status, {
  'type': 'about:blank',
  'title': code,
  'code': code,
  'detail': detail,
});
