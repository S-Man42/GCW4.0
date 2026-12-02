/// Schnittstelle für geheime Werte (STATE-026, ADR-0037).
///
/// Der Kern kennt nur diese drei Methoden; die App entscheidet, **wie** gespeichert
/// wird (Android Keystore, iOS Keychain, Web Best Effort). Dadurch bleibt der Kern
/// flutterfrei und im Server ohne Plugin nutzbar.
library;

abstract interface class SecretStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}
