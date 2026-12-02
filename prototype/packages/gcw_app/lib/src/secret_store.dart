/// Keystore-Adapter für geheime Werte (ADR-0037, STATE-026).
///
/// **Wozu im Prototyp?** Zur Anschauung, wie ein Tool oder eine Einstellung
/// einen geheimen Wert (API-Schlüssel, Token) ablegt: Die Einstellungsseite
/// hat ein Feld „Demo-Token“, das über diesen Adapter gespeichert wird. Kein
/// Tool braucht ihn bisher.
///
/// Warum `flutter_secure_storage`? Es nutzt Android Keystore, iOS/macOS
/// Keychain und im Web WebCrypto + localStorage. Der Kern sieht davon nichts:
/// Er kennt nur den Port `SecretStore` (`gcw_core/lib/src/secrets.dart`).
/// Diese Datei ist die **einzige** Stelle mit dem Plugin (Wrapper-Pflicht, Q4).
///
/// Wichtig: Im Web ist das nur **Best Effort** (kein Schutz gegen XSS). Die UI
/// kennzeichnet das (STATE-028).
library;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:gcw_core/gcw_core.dart';

final class SecureSecretStore implements SecretStore {
  SecureSecretStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

/// Für Tests: hält Werte nur im Speicher. Gleicher Vertrag, kein Plugin.
final class InMemorySecretStore implements SecretStore {
  final Map<String, String> _values = {};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;

  @override
  Future<void> delete(String key) async => _values.remove(key);
}
