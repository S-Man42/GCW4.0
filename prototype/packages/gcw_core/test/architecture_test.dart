// Architekturtest: Der Kern bleibt flutterfrei, kennt die App nicht und
// importiert kein anderes Tool.
//
// Warum als Test? Regeln wie ARC-001/ARC-008 sind nur so viel wert, wie sie
// geprüft werden. Kommentare werden vor der Prüfung entfernt, damit ein
// erwähnter Import in einer Erklärung nicht als Verstoß zählt.
import 'dart:io';

import 'package:test/test.dart';

/// Entfernt `//`- und `/* */`-Kommentare grob (ausreichend für Importprüfungen).
String stripComments(String source) {
  final withoutBlock = source.replaceAll(
    RegExp(r'/\*.*?\*/', dotAll: true),
    '',
  );
  return withoutBlock
      .split('\n')
      .map((line) => line.split('//').first)
      .join('\n');
}

void main() {
  test('Kern importiert weder Flutter, App noch dart:io', () {
    final lib = Directory('lib').existsSync()
        ? Directory('lib')
        : Directory('packages/gcw_core/lib');
    final files = lib
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

    for (final file in files) {
      final text = stripComments(file.readAsStringSync());
      expect(text.contains('package:flutter'), isFalse, reason: file.path);
      expect(text.contains('package:material_ui'), isFalse, reason: file.path);
      expect(text.contains('dart:ui'), isFalse, reason: file.path);
      expect(text.contains('package:gcw_app'), isFalse, reason: file.path);
      expect(text.contains('package:gcw_server'), isFalse, reason: file.path);
      expect(text.contains("import 'dart:io'"), isFalse, reason: file.path);
    }
  });

  // ARC-030: Der innere Kern (`src/`) hängt nicht von seinen Plugins ab. Die
  // generierten Listen importieren die Tool-Ordner; `src/` darf sie deshalb
  // nicht importieren, sondern bekommt sie als `Catalogs` herein.
  test('src/ importiert keine generierten Dateien (ARC-030)', () {
    final src = Directory('lib/src').existsSync()
        ? Directory('lib/src')
        : Directory('packages/gcw_core/lib/src');
    for (final file in src.listSync(recursive: true).whereType<File>()) {
      final text = stripComments(file.readAsStringSync());
      expect(text.contains('.g.dart'), isFalse, reason: file.path);
    }
  });

  // ARC-031: Die App lädt Tools einzeln (deferred). `all_tools.dart` würde
  // alle Tools ins Hauptbündel ziehen.
  test('App-Code importiert all_tools.dart nicht (ARC-031)', () {
    final app = Directory('../gcw_app/lib').existsSync()
        ? Directory('../gcw_app/lib')
        : Directory('packages/gcw_app/lib');
    for (final file in app.listSync(recursive: true).whereType<File>()) {
      final text = stripComments(file.readAsStringSync());
      expect(text.contains('all_tools.dart'), isFalse, reason: file.path);
    }
  });

  test('Ein Tool importiert kein anderes Tool (außer _common)', () {
    final lib = Directory('lib').existsSync()
        ? Directory('lib')
        : Directory('packages/gcw_core/lib');
    final toolFiles = lib
        .listSync(recursive: true)
        .whereType<File>()
        .where(
          (file) => file.path.replaceAll(r'\', '/').contains('/lib/tools/'),
        );

    String toolPrefix(String path) {
      final normalized = path.replaceAll(r'\', '/');
      final marker = normalized.indexOf('/lib/tools/');
      if (marker < 0) return '';
      final parts = normalized
          .substring(marker + '/lib/tools/'.length)
          .split('/');
      if (parts.length < 2) return '';
      return '${parts[0]}/${parts[1]}';
    }

    for (final file in toolFiles) {
      final own = toolPrefix(file.path);
      final text = stripComments(file.readAsStringSync());

      for (final line in text.split('\n')) {
        final match = RegExp(r'''import\s+['"]([^'"]+)['"]''').firstMatch(line);
        if (match == null) continue;
        final target = match.group(1)!;
        String resolved;
        if (target.startsWith('package:gcw_core/')) {
          resolved =
              '${lib.path}/${target.substring('package:gcw_core/'.length)}';
        } else if (target.startsWith('dart:')) {
          continue;
        } else {
          resolved = Uri.file(file.absolute.path).resolve(target).toFilePath();
        }
        final targetTool = toolPrefix(resolved);
        if (targetTool.isEmpty) continue; // src/, generated, _common
        if (targetTool == own || targetTool.endsWith('/_common')) continue;
        fail('${file.path} importiert ein anderes Tool: $target');
      }
    }
  });

  test('definition.dart bleibt logikfrei (TOOL-002/ADR-0026)', () {
    final lib = Directory('lib').existsSync()
        ? Directory('lib')
        : Directory('packages/gcw_core/lib');
    final definitions = lib
        .listSync(recursive: true)
        .whereType<File>()
        .where(
          (file) =>
              file.path.replaceAll(r'\', '/').endsWith('/definition.dart'),
        );

    for (final file in definitions) {
      final text = stripComments(file.readAsStringSync());
      for (final line in text.split('\n')) {
        final match = RegExp(r'''import\s+['"]([^'"]+)['"]''').firstMatch(line);
        if (match == null) continue;
        final target = match.group(1)!;
        final allowed =
            target.startsWith('dart:') ||
            target.endsWith('/src/tool.dart') ||
            target.endsWith('/src/fields.dart') ||
            target == 'members_data.dart' ||
            // Reine Daten-Erweiterungspunkte (Einheiten, Konstanten …), ADR-0042.
            RegExp(r'/\w+_registry\.g\.dart$').hasMatch(target);
        if (!allowed) {
          fail('${file.path} importiert Logik: $target');
        }
      }
    }
  });
}
