// Verlauf: Grenzen, Schlüssel, kaputte Datensätze (STATE-010, STATE-038).
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/history.dart';
import 'package:gcw_core/gcw_core.dart';

HistoryEntry _entry(int i) => HistoryEntry(
  id: 'e$i',
  toolId: 'rotation_rot13',
  at: DateTime(2026, 1, 1).add(Duration(minutes: i)),
  summary: 's$i',
  values: {'input': 'x$i'},
);

void main() {
  test('Verlauf ist auf 1.000 Einträge begrenzt, neueste zuerst', () async {
    final storage = InMemoryKeyValueStore();
    final store = HistoryStore(storage);
    for (var i = 0; i < HistoryStore.maxEntries + 5; i++) {
      await store.add(_entry(i));
    }
    final entries = await store.load();
    expect(entries, hasLength(HistoryStore.maxEntries));
    expect(entries.first.id, 'e${HistoryStore.maxEntries + 4}');
    // Verworfene Datensätze sind wirklich gelöscht.
    expect(await storage.readString('v1/history/e0'), isNull);
  });

  test('Schlüssel nach STATE-008 mit Umschlag {v, data}', () async {
    final storage = InMemoryKeyValueStore();
    await HistoryStore(storage).add(_entry(1));
    expect(await storage.readStringList('v1/history/index'), ['e1']);
    expect(await storage.readString('v1/history/e1'), startsWith('{"v":1,'));
  });

  test(
    'kaputter Datensatz wird übersprungen, nicht erfunden (ERR-004)',
    () async {
      final storage = InMemoryKeyValueStore();
      final store = HistoryStore(storage);
      await store.add(_entry(1));
      await storage.writeString('v1/history/e1', '{"v":1,"data":{"id":""}}');
      expect(await store.load(), isEmpty);
    },
  );
}
