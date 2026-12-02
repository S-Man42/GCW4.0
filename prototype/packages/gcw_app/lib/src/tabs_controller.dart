/// Tab-Zustand und Persistenz (STATE-012/013/016, ADR-0038).
///
/// Der Host ist nur noch Oberfläche; Lade-/Speicherlogik, Vorschau und aktiver
/// Tab sind eigener, testbarer Zustand (UI-Spec „TabsController“, N9).
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:gcw_core/gcw_core.dart';

import 'services.dart';

final class TabSnapshot {
  final String id;
  final ToolEntry entry;
  final Map<String, Object?> values;
  TabSnapshot(this.id, this.entry, this.values);
}

class TabsController extends ChangeNotifier {
  TabsController(this.services);

  final AppServices services;
  final List<TabSnapshot> tabs = [];
  TabSnapshot? preview;
  int index = 0;

  Future<void> load() async {
    final storage = services.storage;
    final ids = await storage.readStringList('v1/tabs/index') ?? const [];
    final loaded = <TabSnapshot>[];
    for (final id in ids) {
      final record = await _readRecord('v1/tabs/$id');
      if (record == null) continue;
      try {
        final entry = await services.loadTool(record.$1);
        loaded.add(TabSnapshot(id, entry, record.$2));
      } on UnknownToolException {
        continue;
      }
    }
    tabs
      ..clear()
      ..addAll(loaded.take(maxTabs));
    // UI-Spec ST-113: Nach dem Start sind die Tabs da, aber keiner wird
    // angezeigt – die App beginnt auf der Startseite. Eine Vorschau (Tool
    // ohne Tab) überlebt den Neustart nicht.
    if (preview == null) index = 0;
    notifyListeners();
  }

  void open(ToolEntry entry, {Map<String, Object?> initial = const {}}) {
    preview = TabSnapshot(services.newId(), entry, Map.of(initial));
    index = 0;
    _persistPreview();
    notifyListeners();
  }

  Future<void> openById(
    String id, {
    Map<String, Object?> initial = const {},
  }) async {
    try {
      final entry = await services.loadTool(id);
      open(entry, initial: initial);
    } on UnknownToolException {
      // unbekanntes Tool: Startseite bleibt
    }
  }

  /// Höchstzahl offener Tabs (STATE-016).
  static const maxTabs = 20;

  /// Ist die Tab-Liste voll? Dann lehnt `duplicate` ab (STATE-016).
  bool get isFull => tabs.length >= maxTabs;

  /// Legt einen Tab mit diesen Werten an. Liefert `false`, wenn die Liste voll
  /// ist – es wird nie ein vorhandener Tab verdrängt (STATE-016).
  ///
  /// - [afterId] gesetzt („Tab kopieren“, APP-139): Die Kopie kommt direkt
  ///   hinter das Original, die angezeigte Seite bleibt stehen.
  /// - sonst (aus der Vorschau): Der neue Tab kommt ans Ende und wird gezeigt.
  bool duplicate(
    ToolEntry entry,
    Map<String, Object?> values, {
    String? afterId,
  }) {
    if (isFull) return false;
    final copy = TabSnapshot(services.newId(), entry, Map.of(values));
    final original = afterId == null
        ? -1
        : tabs.indexWhere((tab) => tab.id == afterId);
    if (original >= 0) {
      tabs.insert(original + 1, copy);
      // Liegt der angezeigte Tab hinter der Einfügestelle, rückt er nach.
      if (index > original + 1) index++;
    } else {
      tabs.add(copy);
      index = tabs.length;
    }
    _persistTabs();
    notifyListeners();
    return true;
  }

  /// Zeigt den Tab mit dieser ID (STATE-033: nie über die Listenposition).
  void selectId(String id) {
    final position = tabs.indexWhere((tab) => tab.id == id);
    if (position < 0) return;
    select(position + 1);
  }

  /// Intern und für Tests: 0 = kein Tab, 1… = Tab an Position n-1.
  void select(int value) {
    index = value;
    _persistTabs();
    notifyListeners();
  }

  void clearPreview() {
    if (preview == null) return;
    preview = null;
    index = 0;
    _persistPreview();
    notifyListeners();
  }

  void closeCurrent() {
    if (preview != null) {
      preview = null;
      _persistPreview();
      notifyListeners();
      return;
    }
    if (index == 0) return;
    final removed = tabs.removeAt(index - 1);
    index = index > tabs.length ? tabs.length : index - 1;
    if (index < 0) index = 0;
    services.storage.remove('v1/tabs/${removed.id}');
    _persistTabs();
    notifyListeners();
  }

  /// Schließt einen Tab über seine ID (Tabs-Seite). Der angezeigte Tab bleibt
  /// angezeigt, auch wenn ein Tab davor verschwindet (Index rückt nach).
  void closeTab(String id) {
    final position = tabs.indexWhere((tab) => tab.id == id);
    if (position < 0) return;
    tabs.removeAt(position);
    if (index == position + 1) {
      index = 0;
    } else if (index > position + 1) {
      index--;
    }
    services.storage.remove('v1/tabs/$id');
    _persistTabs();
    notifyListeners();
  }

  /// Anzahl offener Tabs – eine Quelle für Leiste, Seitenleiste und Tabs-Seite (APP-5).
  int get count => tabs.length;

  /// Wird gerade ein Tool gezeigt (Vorschau oder Tab)?
  bool get showsTool => preview != null || index > 0;

  /// Zum Ziel zurück: Vorschau verwerfen, keinen Tab mehr anzeigen.
  void leaveTool() {
    preview = null;
    index = 0;
    _persistPreview();
    _persistTabs();
    notifyListeners();
  }

  /// Speichert die Werte **des Tabs mit dieser ID**.
  ///
  /// Warum eine ID und kein Listenindex? Beim Schließen eines Tabs rutschen die
  /// folgenden Tabs nach vorn. Ein Rückruf mit altem Index würde sonst die Werte
  /// des Nachbarn überschreiben (STATE-033). Eine unbekannte ID wird ignoriert.
  void snapshotTab(String id, Map<String, Object?> values) {
    final tab = tabs.where((candidate) => candidate.id == id).firstOrNull;
    if (tab == null) return;
    tab.values
      ..clear()
      ..addAll(values);
    _persistTab(tab);
  }

  void snapshotPreview(Map<String, Object?> values) {
    final current = preview;
    if (current == null) return;
    current.values
      ..clear()
      ..addAll(values);
    _persistPreview();
  }

  Future<(String, Map<String, Object?>)?> _readRecord(String key) async {
    final raw = await services.storage.readString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map || decoded['data'] is! Map) return null;
      final data = (decoded['data'] as Map).cast<String, Object?>();
      final toolId = data['toolId'];
      final values = data['values'];
      if (toolId is! String || values is! Map) return null;
      return (toolId, values.cast<String, Object?>());
    } on FormatException {
      return null;
    }
  }

  void _persistTab(TabSnapshot tab) {
    services.storage.writeString(
      'v1/tabs/${tab.id}',
      jsonEncode({
        'v': 1,
        'data': {'toolId': tab.entry.id, 'values': tab.values},
      }),
    );
  }

  void _persistTabs() {
    services.storage.writeStringList('v1/tabs/index', [
      for (final tab in tabs) tab.id,
    ]);
    for (final tab in tabs) {
      _persistTab(tab);
    }
    final active = index > 0 && index <= tabs.length ? tabs[index - 1].id : '';
    services.storage.writeString('v1/tabs/active', active);
  }

  void _persistPreview() {
    final current = preview;
    if (current == null) {
      services.storage.remove('v1/tabs/preview');
      return;
    }
    services.storage.writeString(
      'v1/tabs/preview',
      jsonEncode({
        'v': 1,
        'data': {'toolId': current.entry.id, 'values': current.values},
      }),
    );
  }
}
