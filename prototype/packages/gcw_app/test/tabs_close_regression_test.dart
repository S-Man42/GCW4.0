// Widget-Regression zu STATE-033: Ein Tab schließen darf die Werte eines
// anderen Tabs nicht verändern (Zusammenspiel mit `ToolPage.dispose`).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/tabs_controller.dart';

import 'support/pump.dart';
import 'support/test_services.dart';

void main() {
  testWidgets('Tab schließen lässt den Nachbartab unverändert', (tester) async {
    final services = inMemoryServices();
    // Zwei Tabs vorab ablegen (wie vor einem Neustart).
    final seed = TabsController(services);
    final entry = await services.loadTool('rotation_rot13');
    seed.duplicate(entry, {'input': 'AAA'});
    seed.duplicate(entry, {'input': 'BBB'});
    await pumpApp(tester, services: services);

    // Ersten Tab öffnen (baut seine ToolPage), dann über die Tabs-Seite schließen.
    await tester.tap(find.text('Tabs').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ROT-13').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close').hitTestable());
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 600));

    final ids = await services.storage.readStringList('v1/tabs/index');
    final raw = await services.storage.readString('v1/tabs/${ids!.single}');
    final values = (jsonDecode(raw!) as Map)['data']['values'] as Map;
    expect(values['input'], 'BBB');
  });
}
