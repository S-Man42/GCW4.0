/// Composition Root: Die App baut ihre Dienste an **einer** Stelle (SOLID „D“).
///
/// Widgets erzeugen keine Stores und keine Plattform-Objekte (ARC-007/012).
/// Im Test werden ein `InMemoryKeyValueStore`, eine feste Uhr und fortlaufende
/// IDs eingesetzt (`test/support/test_services.dart`).
///
/// Beim Start lädt die App nur `toolDefinitions` (Daten für Liste und Suche).
/// Ein Tool-Modul kommt erst mit `loadTool` beim Öffnen – im Web als eigener
/// JavaScript-Teil (deferred import, P4).
library;

import 'package:gcw_core/gcw_core.dart' as core;
import 'package:gcw_core/gcw_core.dart';

import 'favorites.dart';
import 'flavor.dart';
import 'history.dart';
import 'prefs_key_value_store.dart';
import 'root_bundle_asset_source.dart';
import 'secret_store.dart';
import 'usage.dart';

/// `typedef` gibt Funktionstypen einen Namen: lesbarer als die volle Signatur.
typedef Clock = DateTime Function();
typedef IdGenerator = String Function();
typedef ToolLoader = Future<ToolEntry> Function(String id);

final class AppServices {
  final HistoryStore history;
  final UsageStore usage;
  final FavoritesStore favorites;

  /// Geheime Werte (Token, Schlüssel) – nie im `KeyValueStore` (STATE-026).
  final SecretStore secrets;

  /// App-Zwischenablage (Kern-Dienst, STATE-039).
  final ClipboardService clipboard;
  final KeyValueStore storage;
  final AssetSource assets;
  final Clock now;
  final IdGenerator newId;

  /// Metadaten für Liste, Suche und Gruppen; lädt keine Tool-Module.
  final List<ToolDefinition> tools;

  /// Lädt ein Tool-Modul bei Bedarf (Web: eigener Chunk).
  final ToolLoader loadTool;

  AppServices({
    required this.history,
    required this.usage,
    required this.storage,
    required this.assets,
    required this.now,
    required this.newId,
    required this.tools,
    required this.loadTool,
    required this.secrets,
    FavoritesStore? favorites,
    ClipboardService? clipboard,
  }) : favorites = favorites ?? FavoritesStore(storage),
       clipboard =
           clipboard ?? ClipboardService(storage, now: now, newId: newId);

  /// Produktionsaufbau. `factory`: ein Konstruktor, der erst Teile baut und
  /// dann das fertige Objekt zurückgibt (hier: ein Store für alle Dienste).
  factory AppServices.standard() {
    final storage = PrefsKeyValueStore(prefix: storagePrefix);
    return AppServices(
      history: HistoryStore(storage),
      usage: UsageStore(storage),
      storage: storage,
      assets: const RootBundleAssetSource(),
      now: DateTime.now,
      newId: () => DateTime.now().microsecondsSinceEpoch.toString(),
      tools: core.toolDefinitions,
      loadTool: core.loadTool,
      secrets: SecureSecretStore(),
    );
  }

  /// Tool-Definition zu einer ID oder `null` (alter Link, entferntes Tool).
  ToolDefinition? toolById(String id) {
    for (final tool in tools) {
      if (tool.id == id) return tool;
    }
    return null;
  }
}
