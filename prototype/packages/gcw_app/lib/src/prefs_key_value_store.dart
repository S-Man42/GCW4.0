/// SharedPreferences als Adapter für den Kern-Port `KeyValueStore`.
///
/// Nur diese Datei kennt das Plugin/die Plattform. Stores und Widgets arbeiten
/// mit der Schnittstelle (ARCH-005/006). Der optionale Präfix trennt
/// Build-Kanäle im Web (BUILD-020).
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class PrefsKeyValueStore implements KeyValueStore {
  PrefsKeyValueStore({this.prefix = ''});

  /// z. B. `gold/`; leer für die Normal-Variante.
  final String prefix;
  SharedPreferences? _prefs;

  Future<SharedPreferences> get _instance async =>
      _prefs ??= await SharedPreferences.getInstance();

  String _key(String key) => '$prefix$key';

  @override
  Future<String?> readString(String key) async =>
      (await _instance).getString(_key(key));

  @override
  Future<void> writeString(String key, String value) async =>
      (await _instance).setString(_key(key), value);

  @override
  Future<List<String>?> readStringList(String key) async =>
      (await _instance).getStringList(_key(key));

  @override
  Future<void> writeStringList(String key, List<String> value) async =>
      (await _instance).setStringList(_key(key), value);

  @override
  Future<void> remove(String key) async => (await _instance).remove(_key(key));

  @override
  Future<Set<String>> keys() async {
    final all = (await _instance).getKeys();
    if (prefix.isEmpty) return all;
    // Stores arbeiten mit unpräfixierten Schlüsseln (history., v1/...).
    return {
      for (final key in all)
        if (key.startsWith(prefix)) key.substring(prefix.length),
    };
  }
}
