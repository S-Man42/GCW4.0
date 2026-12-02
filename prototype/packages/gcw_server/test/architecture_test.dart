// Architekturtest: Der Server hängt nur vom Kern ab, nie von der App/Flutter.
import 'dart:io';

import 'package:test/test.dart';

void main() {
  test('Server importiert weder Flutter noch die App', () {
    final lib = Directory('lib').existsSync()
        ? Directory('lib')
        : Directory('packages/gcw_server/lib');
    final files = lib
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

    for (final file in files) {
      final text = file.readAsStringSync();
      expect(text.contains('package:flutter'), isFalse, reason: file.path);
      expect(text.contains('package:material_ui'), isFalse, reason: file.path);
      expect(text.contains('package:gcw_app'), isFalse, reason: file.path);
    }
  });
}
