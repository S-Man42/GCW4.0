/// Datensatz einer Symboltabelle (ADR-0025: Daten, keine Logik).
///
/// Im Prototyp liest `flag_lookup` die Einträge aus einer JSON-Datei über den
/// Port `AssetSource`; im Zielbild kommen Bild-ZIP und `config.file` dazu.
library;

final class SymbolEntry {
  final String code;
  final String name;
  const SymbolEntry(this.code, this.name);

  /// Liest einen Eintrag aus JSON. `null`, wenn ein Pflichtfeld fehlt – der
  /// Aufrufer entscheidet, ob das ein Fehler ist.
  static SymbolEntry? fromJson(Map<String, Object?> json) {
    final code = json['code'];
    final name = json['name'];
    if (code is! String || name is! String) return null;
    return SymbolEntry(code, name);
  }
}
