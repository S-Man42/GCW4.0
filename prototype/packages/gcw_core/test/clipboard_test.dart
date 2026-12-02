// App-Zwischenablage (STATE-030, STATE-039, ui:ST-131–134).
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

void main() {
  late DateTime now;
  late ClipboardService service;
  var counter = 0;

  setUp(() {
    now = DateTime.utc(2026, 1, 10);
    service = ClipboardService(
      InMemoryKeyValueStore(),
      now: () => now,
      newId: () => 'c${counter++}',
    );
  });

  test('neueste zuerst, doppelter Text rückt nach vorn', () async {
    await service.add('a');
    await service.add('b');
    final entries = await service.add('a');
    expect(entries.map((e) => e.text), ['a', 'b']);
  });

  test('höchstens 10 Einträge (ST-133)', () async {
    for (var i = 0; i < 15; i++) {
      await service.add('t$i');
    }
    final entries = await service.load();
    expect(entries, hasLength(10));
    expect(entries.first.text, 't14');
  });

  test('älter als 7 Tage fällt weg, der neueste bleibt immer', () async {
    await service.add('alt');
    now = now.add(const Duration(days: 8));
    expect(
      await service.load(),
      hasLength(1),
    ); // neuester bleibt (auch wenn alt)
    final entries = await service.add('neu');
    expect(entries.map((e) => e.text), ['neu']);
  });

  test('Text wird auf 20 KB gekürzt (ST-132)', () async {
    final entries = await service.add(
      'x' * (ClipboardService.maxTextLength + 5),
    );
    expect(entries.first.text.length, ClipboardService.maxTextLength);
  });
}
