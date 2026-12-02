/// App-Zwischenablage (UI-Spec 06 ST-131–137, STATE-030, STATE-039).
///
/// **Warum eine eigene Zwischenablage neben der des Systems?** Beim Rätseln
/// kopiert man viele Zwischenergebnisse. Die Systemzwischenablage hält nur den
/// letzten Text, und im Web braucht Lesen eine Browser-Berechtigung. Die
/// App-Zwischenablage merkt sich die letzten Einträge, funktioniert ohne
/// Berechtigung und **ergänzt** das System-Einfügen, statt es zu ersetzen (D7).
///
/// Reines Dart im Kern: Die Liste, die Grenzen und die Ablage sind Logik ohne
/// Flutter (testbar, auch im Server nutzbar). Das System-Clipboard bedient nur
/// die App (`ui_kit/gcw_text_input.dart`, `ui_kit/gcw_result.dart`).
library;

import 'dart:convert';

import 'key_value_store.dart';

/// Ein Eintrag: stabile `id`, Text, Zeitpunkt (ms UTC).
final class ClipboardEntry {
  final String id;
  final String text;
  final DateTime created;
  const ClipboardEntry(this.id, this.text, this.created);

  Map<String, Object?> toJson() => {
    'id': id,
    'text': text,
    'created': created.toUtc().millisecondsSinceEpoch,
  };

  /// `null` bei kaputten Daten (ERR-004: nichts erfinden).
  static ClipboardEntry? fromJson(Object? json) {
    if (json case {
      'id': final String id,
      'text': final String text,
      'created': final int ms,
    }) {
      return ClipboardEntry(
        id,
        text,
        DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true),
      );
    }
    return null;
  }
}

final class ClipboardService {
  ClipboardService(
    this._store, {
    required DateTime Function() now,
    required String Function() newId,
    this.maxItems = 10,
    this.keepDays = 7,
  }) : _now = now,
       _newId = newId;

  final KeyValueStore _store;
  final DateTime Function() _now;
  final String Function() _newId;

  /// Grenzen nach ST-133 (Standard 10 Einträge, 7 Tage).
  final int maxItems;
  final int keepDays;

  /// Ein Text wird auf 20 KB gekürzt (ST-132).
  static const maxTextLength = 20 * 1024;
  static const _key = 'v1/tool_data/clipboard';

  /// Einträge, neueste zuerst, bereits um zu alte bereinigt.
  Future<List<ClipboardEntry>> load() async => _prune(await _read());

  /// Merkt sich einen kopierten Text. Doppelte Texte rücken nach vorn,
  /// statt zweimal zu erscheinen. Leere Texte werden ignoriert.
  Future<List<ClipboardEntry>> add(String text) async {
    if (text.isEmpty) return load();
    final cut = text.length > maxTextLength
        ? text.substring(0, maxTextLength)
        : text;
    final entries = [
      ClipboardEntry(_newId(), cut, _now()),
      ...(await _read()).where((e) => e.text != cut),
    ];
    final kept = _prune(entries);
    await _store.writeString(
      _key,
      jsonEncode({
        'v': 1,
        'data': [for (final e in kept) e.toJson()],
      }),
    );
    return kept;
  }

  Future<void> clear() => _store.remove(_key);

  /// Erst Alter, dann Anzahl (ST-133); der neueste Eintrag bleibt immer.
  List<ClipboardEntry> _prune(List<ClipboardEntry> entries) {
    final limit = _now().subtract(Duration(days: keepDays));
    final fresh = [
      for (final (i, e) in entries.indexed)
        if (i == 0 || e.created.isAfter(limit)) e,
    ];
    return fresh.take(maxItems).toList();
  }

  Future<List<ClipboardEntry>> _read() async {
    final raw = await _store.readString(_key);
    if (raw == null) return [];
    try {
      if (jsonDecode(raw) case {'v': 1, 'data': final List<Object?> data}) {
        return [
          for (final item in data)
            if (ClipboardEntry.fromJson(item) case final entry?) entry,
        ];
      }
    } on FormatException {
      // kaputte Ablage: leer beginnen
    }
    return [];
  }
}
