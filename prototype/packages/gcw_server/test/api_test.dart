/// Server-Tests ohne Prozessstart.
///
/// Warum so? `startServer(port: 0)` lässt das Betriebssystem einen freien Port
/// wählen. Der Test spricht den Server über echtes HTTP an – also inklusive
/// JSON, Statuscodes und Job-Zuständen, nicht nur der reinen Funktion.
///
/// Sprachliche Hinweise:
/// - `setUpAll` / `tearDownAll` laufen einmal für die ganze Testgruppe.
/// - `expect(..., equals(...))` vergleicht; `anyOf(...)` erlaubt mehrere Werte.
/// - `await` in Tests wartet auf echte Netzwerkantworten.
library;

import 'dart:convert';
import 'dart:io';

import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/all_tools.dart';
import 'package:gcw_server/server.dart';
import 'package:test/test.dart';

late HttpServer _server;
late HttpClient _client;

/// Schickt JSON und liest die Antwort als Karte.
///
/// Der HTTP-Status steht bewusst unter `httpStatus`, damit ein JSON-Feld
/// namens `status` (z. B. `{"status":"ok"}`) ihn nicht überschreibt.
Future<Map<String, Object?>> _call(
  String method,
  String path, [
  Map<String, Object?>? body,
]) async {
  final request = await _client.openUrl(
    method,
    Uri.parse('http://127.0.0.1:${_server.port}$path'),
  );
  if (body != null) {
    request.headers.contentType = ContentType.json;
    request.write(jsonEncode(body));
  }
  final response = await request.close();
  final raw = await response.transform(utf8.decoder).join();
  final decoded = raw.isEmpty ? <String, Object?>{} : jsonDecode(raw) as Map;
  return {
    'httpStatus': response.statusCode,
    ...decoded.cast<String, Object?>(),
  };
}

/// Wie `_call`, aber mit rohem Body (für kaputtes JSON).
Future<Map<String, Object?>> _callRaw(
  String method,
  String path,
  String raw,
) async {
  final request = await _client.openUrl(
    method,
    Uri.parse('http://127.0.0.1:${_server.port}$path'),
  );
  request.headers.contentType = ContentType.json;
  request.write(raw);
  final response = await request.close();
  final text = await response.transform(utf8.decoder).join();
  final decoded = text.isEmpty ? <String, Object?>{} : jsonDecode(text) as Map;
  return {
    'httpStatus': response.statusCode,
    ...decoded.cast<String, Object?>(),
  };
}

void main() {
  setUpAll(() async {
    _server = await startServer(port: 0);
    _client = HttpClient();
  });

  tearDownAll(() async {
    _client.close(force: true);
    await _server.close(force: true);
  });

  test('GET /health antwortet', () async {
    final response = await _call('GET', '/health');
    expect(response['httpStatus'], 200);
    expect(response['status'], 'ok');
  });

  test('GET /tools listet genau die exponierten Tools', () async {
    final response = await _call('GET', '/tools');
    expect(response['httpStatus'], 200);
    // Erwartung aus der Registry ableiten, nicht fest verdrahten: Ein neues
    // Tool soll sonst die Pipeline rot machen, obwohl alles korrekt ist.
    final expected = toolEntries
        .where((e) => e.definition.server == ServerExposure.exposed)
        .length;
    expect(response['tools'] as List, hasLength(expected));
  });

  test('GET /tools/<id> liefert Metadaten', () async {
    final response = await _call('GET', '/tools/rotation_rot13');
    expect(response['httpStatus'], 200);
    expect(response['id'], 'rotation_rot13');
    expect(response['titleKey'], 'tool.rotation_rot13');
  });

  test('GET /tools/<id> unbekannt → 404', () async {
    final response = await _call('GET', '/tools/gibt_es_nicht');
    expect(response['httpStatus'], 404);
  });

  test('kaputtes JSON → 400 problem+json', () async {
    final response = await _callRaw('POST', '/tools/rotation_rot13', '{');
    expect(response['httpStatus'], 400);
    expect(response['code'], 'invalid_json');
    expect(response['detail'], isNot(contains('FormatException')));
  });

  test('falscher Feldtyp → 422', () async {
    final response = await _call('POST', '/tools/divide', {
      'numerator': 'eins',
      'denominator': 2,
    });
    expect(response['httpStatus'], 422);
    expect(response['code'], 'error_field_type');
  });

  test('Symboltabelle aus dem Asset: Flagge DE', () async {
    final response = await _call('POST', '/tools/flag_lookup', {'code': 'DE'});
    expect(response['httpStatus'], 200);
    expect(response['value'], contains('Germany'));
  });

  test('GET /openapi.json enthält exponierte Tools', () async {
    final response = await _call('GET', '/openapi.json');
    expect(response['httpStatus'], 200);
    final paths = response['paths'] as Map;
    expect(paths.keys, contains('/tools/rotation_rot13'));
  });

  test('kurzes Tool: ROT-13 über JSON', () async {
    final response = await _call('POST', '/tools/rotation_rot13', {
      'input': 'abc',
    });
    expect(response['httpStatus'], 200);
    // Zwei Abschnitte: Ergebnistext und Tabelle aller Rotationen.
    expect(response['type'], 'sections');
    final sections = response['value']! as List;
    final first = (sections[0] as Map)['output'] as Map;
    expect(first, {'type': 'text', 'value': 'nop'});
    final table = ((sections[1] as Map)['output'] as Map)['value'] as Map;
    expect((table['rows'] as List), hasLength(26));
    expect((table['rows'] as List)[13], ['13', 'nop']);
  });

  test('Fehlerpfad: Division durch Null → 422 + problem+json', () async {
    final response = await _call('POST', '/tools/divide', {
      'numerator': 1,
      'denominator': 0,
    });
    expect(response['httpStatus'], 422);
    expect(response['code'], 'error_divide_by_zero');
    expect(response['kind'], 'input');
  });

  test('langes Tool synchron → 409 (Job-Endpunkt nutzen)', () async {
    final response = await _call('POST', '/tools/slow_counter', {
      'limit': 1000,
    });
    expect(response['httpStatus'], 409);
    expect(response['code'], 'use_job_endpoint');
  });

  test('Job: 202, Fortschritt, Abbruch, 409 beim zweiten DELETE', () async {
    final created = await _call('POST', '/tools/slow_counter/jobs', {
      'limit': 2000000,
    });
    expect(created['httpStatus'], 202);
    final id = created['id'] as String;

    // Kurz warten, damit der Job rechnet und Fortschritt meldet.
    await Future<void>.delayed(const Duration(milliseconds: 150));
    final status = await _call('GET', '/jobs/$id');
    expect(status['httpStatus'], 200);
    expect(status['state'], anyOf('running', 'done'));

    final cancelled = await _call('DELETE', '/jobs/$id');
    expect(cancelled['httpStatus'], anyOf(200, 409));

    final second = await _call('DELETE', '/jobs/$id');
    expect(second['httpStatus'], 409);
  });

  test('unbekanntes Tool → 404', () async {
    final response = await _call('POST', '/tools/nope', {});
    expect(response['httpStatus'], 404);
  });

  // TOOL-041: nichts still annehmen, nichts still abschneiden.
  test('unbekanntes Feld → 422 error_field_unknown', () async {
    final response = await _call('POST', '/tools/rotation_rot13', {
      'input': 'abc',
      'extra': 1,
    });
    expect(response['httpStatus'], HttpStatus.unprocessableEntity);
    expect(response['code'], 'error_field_unknown');
    expect(response['fields'], {'field': 'extra'});
  });

  test('Kommazahl als Index → 422 statt Abschneiden', () async {
    final response = await _call('POST', '/tools/number_sequences', {
      'member': 'primes',
      'index': 1.5,
    });
    expect(response['httpStatus'], HttpStatus.unprocessableEntity);
    expect(response['code'], 'error_field_integer');
    expect(response['fields'], {'field': 'index'});
  });

  test('Einheiten über REST: 0 °C = 273.15 K', () async {
    final response = await _call('POST', '/tools/unit_converter', {
      'category': 'temperature',
      'value': 0,
      'from': 'celsius',
      'to': 'kelvin',
    });
    expect(response['httpStatus'], 200);
    expect(response['value'], closeTo(273.15, 1e-9));
  });

  test('ServerConfig liest die Variablen aus BUILD-013', () {
    final config = ServerConfig.fromEnvironment({
      'HOST': '0.0.0.0',
      'GCW_JOB_MAX': '5',
      'GCW_TIMEOUT_MS': '1500',
      'GCW_ASSET_ROOT': 'x',
    });
    expect(config.host, '0.0.0.0');
    expect(config.maxConcurrentJobs, 5);
    expect(config.syncTimeout, const Duration(milliseconds: 1500));
    expect(config.assetRoot, 'x');
  });

  test('jede Ausgabeart steht genau einmal im OpenAPI (BUILD-015)', () async {
    final doc = await _call('GET', '/openapi.json');
    final schemas = (doc['components']! as Map)['schemas'] as Map;
    final variants = (schemas['ToolOutput'] as Map)['oneOf'] as List;
    final types = [
      for (final v in variants)
        (((v as Map)['properties'] as Map)['type'] as Map)['enum'],
    ];
    expect(types, [
      ['text'],
      ['number'],
      ['table'],
      ['sections'],
    ]);
  });

  test('OpenAPI: Feldarten werden zu Typen, Startwerte zu default', () async {
    final doc = await _call('GET', '/openapi.json');
    Map<String, Object?> props(String id) {
      final post = ((doc['paths']! as Map)['/tools/$id'] as Map)['post'] as Map;
      final body = post['requestBody'] as Map;
      final schema = ((body['content'] as Map)['application/json'] as Map);
      return ((schema['schema'] as Map)['properties'] as Map)
          .cast<String, Object?>();
    }

    final seq = props('number_sequences');
    expect(seq['index'], {
      'type': 'integer',
      'minimum': 0,
      'maximum': 100000,
      'default': 0,
    });
    final rot = props('rotation_rot13');
    expect((rot['mode']! as Map)['default'], 'encode');
    final alphabet = props('alphabet_values')['alphabet']! as Map;
    expect(alphabet['enum'], containsAll(['az', 'de']));
  });

  test('unbekannter Decoder im Multitool → 422', () async {
    final response = await _call('POST', '/tools/multi_tool', {
      'input': 'abc',
      'decoders': ['rot13', 'zzz'],
    });
    expect(response['httpStatus'], HttpStatus.unprocessableEntity);
    expect(response['code'], 'error_choice_unknown');
    expect(response['fields'], {'field': 'decoders', 'value': 'zzz'});
  });

  test('OpenAPI beschreibt Eingabe, Ausgabe, Fehler und Jobs', () async {
    final doc = await _call('GET', '/openapi.json');
    final paths = doc['paths']! as Map<String, Object?>;
    final sequences = paths['/tools/number_sequences']! as Map<String, Object?>;
    final post = sequences['post']! as Map<String, Object?>;
    final schema =
        (((post['requestBody']! as Map)['content'] as Map)['application/json']
                as Map)['schema']
            as Map;
    expect(schema['additionalProperties'], isFalse);
    expect((schema['properties'] as Map).containsKey('member'), isTrue);
    expect(
      (post['responses']! as Map).keys,
      containsAll(['200', '400', '422']),
    );
    expect(paths.containsKey('/tools/slow_counter/jobs'), isTrue);
    expect(paths.containsKey('/tools/slow_counter'), isFalse);
    expect(paths.containsKey('/jobs/{id}'), isTrue);
  });
}
