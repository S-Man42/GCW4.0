// Test-Harness für UI-Tests (TEST-005, Q2, Szenario 12).
//
// Zwei Wege, je nach Frage:
// - `pumpTool`: **eine** Tool-Seite ohne Rahmen. Schnell, für „funktioniert
//   dieses Tool in der Oberfläche?“. Das ist der Regelfall für Tool-Autoren.
// - `pumpApp`: die ganze App mit Rahmen, Tabs und Speicher. Für Rahmen-,
//   Navigations- und Persistenztests.
//
// Beide nutzen `inMemoryServices()`: kein Gerät, kein echtes Dateisystem,
// feste Uhr und fortlaufende IDs – jeder Lauf ist gleich.
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/main.dart';
import 'package:gcw_app/src/app_scope.dart';
import 'package:gcw_app/src/services.dart';
import 'package:gcw_app/src/tool_page.dart';
import 'package:material_ui/material_ui.dart';

import 'test_services.dart';

/// Feste Testfläche in logischen Pixeln (DPR 1). Standard: compact.
void setSurface(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Startet die ganze App.
Future<AppServices> pumpApp(
  WidgetTester tester, {
  Size size = const Size(500, 1500),
  AppServices? services,
}) async {
  setSurface(tester, size);
  final used = services ?? inMemoryServices();
  await tester.pumpWidget(PrototypeApp(services: used));
  await tester.pumpAndSettle();
  return used;
}

/// Zeigt genau eine Tool-Seite, wie der Rahmen sie zeigen würde.
Future<void> pumpTool(
  WidgetTester tester,
  String id, {
  Map<String, Object?> values = const {},
  AppServices? services,
  String locale = 'en',
}) async {
  setSurface(tester, const Size(500, 1400));
  final used = services ?? inMemoryServices();
  final entry = await used.loadTool(id);
  await tester.pumpWidget(
    AppScope(
      locale: locale,
      themeMode: ThemeMode.light,
      fontLevel: FontSizeLevel.medium,
      onLocaleChanged: (_) {},
      onThemeToggled: () {},
      onFontLevelChanged: (_) {},
      child: MaterialApp(
        home: Scaffold(
          body: ToolPage(entry: entry, services: used, initialValues: values),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Text in ein Feld schreiben (Schlüssel `field.<id>`).
Future<void> enter(WidgetTester tester, String fieldId, String text) =>
    tester.enterText(find.byKey(ValueKey('field:$fieldId')), text);

/// „Berechnen“ drücken und warten, bis alles fertig ist.
Future<void> run(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('run')));
  await tester.pumpAndSettle();
}

/// Eine Auswahl in einem Dropdown-Feld treffen (Beschriftung der Option).
Future<void> choose(WidgetTester tester, String fieldId, String label) async {
  await tester.tap(
    find
        .byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('field:$fieldId'),
        )
        .first,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}
