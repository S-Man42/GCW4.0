/// Der App-Rahmen: vier Ziele, Tabs, Seitenleiste oder untere Leiste (U1, U3).
///
/// Nach UI-Spezifikation `05-app-rahmen.md` §1 (D24):
/// - genau vier Ziele: Start, Tools, Favoriten, Tabs (APP-1);
/// - `compact` (< 600 dp): untere Leiste, im Tool ausgeblendet (APP-6–8);
/// - `medium`/`expanded`: Seitenleiste 248 dp mit „Offene Tools“ und „Menü“
///   unten; sie bleibt auch im Tool sichtbar (APP-11–18);
/// - die Zahl am Ziel „Tabs“ kommt immer aus `TabsController.count` (APP-5).
///
/// Diese Datei ist nur Darstellung. Zustand liegt in `TabsController` (Tabs),
/// `FavoritesStore` (Favoriten) und den Stores für Verlauf und Nutzung.
///
/// Flutter-Begriffe für Einsteiger:
/// - `IndexedStack` zeigt genau ein Kind, **hält aber alle am Leben**. Darum
///   behält jeder Tab seine Eingaben, wenn man wechselt (U3).
/// - `ValueKey('tab-<id>')` sagt Flutter, welches Kind welcher Tab ist. Ohne
///   Schlüssel würde Flutter nach Position zuordnen – nach dem Schließen eines
///   Tabs bekäme der Nachbar den falschen Zustand (STATE-033).
/// - `addPostFrameCallback`: „nach dem ersten Zeichnen ausführen“. Erst dann
///   gibt es einen fertigen Baum, in den ein Deeplink ein Tool öffnen kann.
/// - `addListener` + `setState`: Der Rahmen hört auf `TabsController` und
///   `FavoritesStore` (beide `ChangeNotifier`) und baut sich bei jeder
///   Meldung neu. `ListenableBuilder` wäre die feinere Alternative.
library;

import 'package:material_ui/material_ui.dart';
import 'package:gcw_core/gcw_core.dart';

import 'src/tokens.dart';

import 'src/app_scope.dart';
import 'src/deeplink.dart';
import 'src/destination_pages.dart';
import 'src/history.dart';
import 'src/history_page.dart';
import 'src/home_page.dart';
import 'src/l10n.dart';
import 'src/services.dart';
import 'src/settings_page.dart';
import 'src/tabs_controller.dart';
import 'src/tool_page.dart';

/// Die vier Ziele des Rahmens, in dieser Reihenfolge (APP-1).
enum AppDestination { start, tools, favorites, tabs }

class TabHost extends StatefulWidget {
  const TabHost({super.key, required this.services});

  final AppServices services;

  @override
  State<TabHost> createState() => _TabHostState();
}

class _TabHostState extends State<TabHost> {
  late final TabsController _tabs;
  AppDestination _destination = AppDestination.start;
  List<HistoryEntry> _history = [];
  Map<String, DateTime> _lastUsed = {};
  String _coordinateFormat = coordinateFormats.first.key;

  AppServices get _services => widget.services;

  @override
  void initState() {
    super.initState();
    _tabs = TabsController(_services)..addListener(_rebuild);
    _services.favorites.addListener(_rebuild);
    _tabs.load();
    _services.favorites.load();
    _services.history.load().then((entries) {
      if (mounted) setState(() => _history = entries);
    });
    _services.usage.lastUsed().then((times) {
      if (mounted) setState(() => _lastUsed = times);
    });
    _services.storage.readString('v1/settings/coord.default').then((stored) {
      // Nur bekannte Formate übernehmen; ein altes, entferntes bleibt Standard.
      if (stored != null && mounted && coordinateFormatByKey(stored) != null) {
        setState(() => _coordinateFormat = stored);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _openFromLink());
  }

  @override
  void dispose() {
    _tabs
      ..removeListener(_rebuild)
      ..dispose();
    _services.favorites.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  void _openFromLink() {
    final target = parseToolLink(Uri.base);
    if (target == null || _services.toolById(target.toolId) == null) return;
    _tabs.openById(target.toolId, initial: target.values);
  }

  void _open(ToolDefinition tool) => _tabs.openById(tool.id);

  /// Ein Ziel antippen öffnet immer dessen Wurzel (APP-10).
  void _go(AppDestination destination) {
    _tabs.leaveTool();
    setState(() => _destination = destination);
  }

  Future<void> _saveHistory(HistoryEntry entry) async {
    final entries = await _services.history.add(entry);
    await _services.usage.increment(entry.toolId);
    final times = await _services.usage.lastUsed();
    if (mounted) {
      setState(() {
        _history = entries;
        _lastUsed = times;
      });
    }
  }

  Future<void> _openHistory() async {
    final selected = await Navigator.of(context).push<HistoryEntry>(
      MaterialPageRoute(
        builder: (_) => HistoryPage(
          entries: _history,
          titleKeys: {for (final t in _services.tools) t.id: t.titleKey},
        ),
      ),
    );
    if (selected == null || !mounted) return;
    await _tabs.openById(selected.toolId, initial: selected.values);
  }

  Future<void> _openSettings() async {
    final scope = AppScope.of(context);
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => SettingsPage(
          coordinateFormat: _coordinateFormat,
          fontLevel: scope.fontLevel,
          onFontLevelChanged: scope.onFontLevelChanged,
          secrets: _services.secrets,
          onCoordinateFormatChanged: (key) async {
            setState(() => _coordinateFormat = key);
            await _services.storage.writeString(
              'v1/settings/coord.default',
              key,
            );
          },
          onClearHistory: () async {
            await _services.history.clear();
            if (mounted) setState(() => _history = []);
          },
          onClearUsage: () async {
            await _services.usage.clear();
            if (mounted) setState(() => _lastUsed = {});
          },
        ),
      ),
    );
  }

  /// Das Menü (APP-14): Einstellungen, Verlauf, Sprache, Design.
  Future<void> _openMenu(String locale) async {
    final scope = AppScope.of(context);
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: Text(tr(locale, 'settings')),
              onTap: () {
                Navigator.of(sheet).pop();
                _openSettings();
              },
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: Text(tr(locale, 'history')),
              onTap: () {
                Navigator.of(sheet).pop();
                _openHistory();
              },
            ),
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(tr(locale, 'language')),
              onTap: () {
                Navigator.of(sheet).pop();
                scope.onLocaleChanged(locale == 'de' ? 'en' : 'de');
              },
            ),
            ListTile(
              leading: const Icon(Icons.brightness_6),
              title: Text(tr(locale, 'theme')),
              onTap: () {
                Navigator.of(sheet).pop();
                scope.onThemeToggled();
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Die Seite des gewählten Ziels (wenn kein Tool gezeigt wird).
  Widget _destinationPage() => switch (_destination) {
    AppDestination.start => HomePage(
      onOpen: _open,
      tools: _services.tools,
      lastUsed: _lastUsed,
    ),
    AppDestination.tools => ToolsPage(tools: _services.tools, onOpen: _open),
    AppDestination.favorites => FavoritesPage(
      tools: _services.tools,
      favoriteIds: _services.favorites.ids,
      onOpen: _open,
    ),
    AppDestination.tabs => TabsPage(tabs: _tabs),
  };

  ToolPage _toolPage(TabSnapshot tab, {required bool preview}) => ToolPage(
    key: ValueKey('${preview ? 'preview' : 'tab'}-${tab.id}'),
    entry: tab.entry,
    services: _services,
    initialValues: tab.values,
    defaultCoordinateFormat: _coordinateFormat,
    onSaved: _saveHistory,
    onDuplicate: (values) => _duplicate(tab, values, preview: preview),
    onSnapshot: preview
        ? _tabs.snapshotPreview
        : (values) => _tabs.snapshotTab(tab.id, values),
  );

  /// "In neuen Tab kopieren": aus der Vorschau ans Ende, aus einem Tab direkt
  /// hinter das Original (APP-139). Volle Liste → Hinweis statt Verdrängen.
  void _duplicate(
    TabSnapshot tab,
    Map<String, Object?> values, {
    required bool preview,
  }) {
    final ok = _tabs.duplicate(
      tab.entry,
      values,
      afterId: preview ? null : tab.id,
    );
    if (!ok) {
      final locale = AppScope.of(context).locale;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(tr(locale, 'tabs_full'))));
    }
  }

  /// Die gerade gezeigte Tool-ID (für Stern und Seitenleiste).
  String? get _currentToolId {
    if (_tabs.index > 0) return _tabs.tabs[_tabs.index - 1].entry.id;
    return _tabs.preview?.entry.id;
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final locale = scope.locale;
    // Fensterklassen nach UI-Spec: < 600 compact, < 1100 medium, sonst expanded.
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 600;
    final expanded = width >= 1100;
    final inTool = _tabs.showsTool;
    final toolId = _currentToolId;

    final pages = IndexedStack(
      index: _tabs.index,
      children: [
        if (_tabs.preview case final preview?)
          _toolPage(preview, preview: true)
        else
          _destinationPage(),
        for (final tab in _tabs.tabs) _toolPage(tab, preview: false),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        // Im Tool auf compact: Zurück zum Ziel, von dem aus geöffnet wurde (APP-19).
        leading: compact && inTool
            ? BackButton(onPressed: _tabs.leaveTool)
            : null,
        title: Text(tr(locale, 'app.title')),
        actions: [
          if (toolId != null) ...[
            IconButton(
              key: const ValueKey('favorite'),
              tooltip: tr(
                locale,
                _services.favorites.contains(toolId)
                    ? 'favorite_remove'
                    : 'favorite_add',
              ),
              onPressed: () => _services.favorites.toggle(toolId),
              icon: Icon(
                _services.favorites.contains(toolId)
                    ? Icons.star
                    : Icons.star_outline,
              ),
            ),
            IconButton(
              tooltip: tr(locale, 'close'),
              onPressed: _tabs.closeCurrent,
              icon: const Icon(Icons.close),
            ),
          ],
          IconButton(
            tooltip: tr(locale, 'history'),
            onPressed: _openHistory,
            icon: const Icon(Icons.history),
          ),
          if (compact)
            IconButton(
              tooltip: tr(locale, 'menu'),
              onPressed: () => _openMenu(locale),
              icon: const Icon(Icons.more_vert),
            ),
        ],
      ),
      body: compact
          ? pages
          : Row(
              children: [
                _Sidebar(
                  locale: locale,
                  destination: inTool ? null : _destination,
                  tabs: _tabs,
                  onDestination: _go,
                  onMenu: () => _openMenu(locale),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: pages),
                // „Offene Tools“ rechts nur auf expanded und auf der Startseite.
                if (expanded && !inTool && _destination == AppDestination.start)
                  SizedBox(
                    width: 320,
                    child: _OpenTools(locale: locale, tabs: _tabs),
                  ),
              ],
            ),
      bottomNavigationBar: compact && !inTool
          ? NavigationBar(
              selectedIndex: _destination.index,
              onDestinationSelected: (i) => _go(AppDestination.values[i]),
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: const Icon(Icons.home),
                  label: tr(locale, 'start'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.apps_outlined),
                  selectedIcon: const Icon(Icons.apps),
                  label: tr(locale, 'tools'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.star_outline),
                  selectedIcon: const Icon(Icons.star),
                  label: tr(locale, 'favorites'),
                ),
                // APP-7: Zählerkasten statt Symbol.
                NavigationDestination(
                  icon: _TabCounter(count: _tabs.count),
                  label: tr(locale, 'tabs'),
                ),
              ],
            )
          : null,
    );
  }
}

/// Seitenleiste für medium/expanded (APP-11–18).
class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.locale,
    required this.destination,
    required this.tabs,
    required this.onDestination,
    required this.onMenu,
  });

  final String locale;

  /// Hervorgehobenes Ziel; `null` im Tool (APP-16).
  final AppDestination? destination;
  final TabsController tabs;
  final void Function(AppDestination) onDestination;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget item(
      AppDestination d,
      IconData icon,
      String key, {
      Widget? trailing,
    }) => ListTile(
      key: ValueKey('nav.${d.name}'),
      selected: destination == d,
      leading: Icon(icon),
      title: Text(
        tr(locale, key),
        style: destination == d
            ? const TextStyle(fontWeight: FontWeight.w700)
            : null,
      ),
      trailing: trailing,
      onTap: () => onDestination(d),
    );
    return SizedBox(
      width: 248,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                ListTile(
                  leading: const CircleAvatar(
                    radius: 19,
                    child: Icon(Icons.explore),
                  ),
                  title: Text(
                    'GC Wizard',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                item(AppDestination.start, Icons.home_outlined, 'start'),
                item(AppDestination.tools, Icons.apps_outlined, 'tools'),
                item(AppDestination.favorites, Icons.star_outline, 'favorites'),
                item(
                  AppDestination.tabs,
                  Icons.tab_outlined,
                  'tabs',
                  trailing: Text('${tabs.count}'),
                ),
                if (tabs.count > 0) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      GcwMetrics.space16,
                      GcwMetrics.space16,
                      GcwMetrics.space16,
                      GcwMetrics.space4,
                    ),
                    child: Semantics(
                      header: true,
                      child: Text(
                        tr(locale, 'open_tools').toUpperCase(),
                        style: theme.textTheme.labelMedium,
                      ),
                    ),
                  ),
                  for (var i = 0; i < tabs.tabs.length; i++)
                    ListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.only(
                        left: GcwMetrics.space32,
                        right: GcwMetrics.space16,
                      ),
                      selected: tabs.index == i + 1,
                      title: Text(
                        tr(locale, tabs.tabs[i].entry.definition.titleKey),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () => tabs.selectId(tabs.tabs[i].id),
                    ),
                ],
              ],
            ),
          ),
          const Divider(height: 1),
          // APP-14: „Menü“ am unteren Rand verankert.
          ListTile(
            key: const ValueKey('nav.menu'),
            leading: const Icon(Icons.menu),
            title: Text(tr(locale, 'menu')),
            onTap: onMenu,
          ),
        ],
      ),
    );
  }
}

/// „Offene Tools“ rechts auf der Startseite (expanded).
class _OpenTools extends StatelessWidget {
  const _OpenTools({required this.locale, required this.tabs});

  final String locale;
  final TabsController tabs;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(GcwMetrics.space12),
    child: Card(
      child: ListView(
        shrinkWrap: true,
        children: [
          ListTile(
            title: Text(
              tr(locale, 'open_tools'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (tabs.count == 0)
            ListTile(dense: true, title: Text(tr(locale, 'no_open_tools')))
          else
            for (var i = 0; i < tabs.tabs.length; i++)
              ListTile(
                dense: true,
                leading: const Icon(Icons.build_outlined),
                title: Text(tr(locale, tabs.tabs[i].entry.definition.titleKey)),
                onTap: () => tabs.selectId(tabs.tabs[i].id),
              ),
        ],
      ),
    ),
  );
}

/// Zählerkasten für das Ziel „Tabs“ (APP-7): 26 dp, 2-dp-Rahmen, Zahl fett.
class _TabCounter extends StatelessWidget {
  const _TabCounter({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('nav.tabs.counter'),
    width: 26,
    height: 26,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      border: Border.all(
        width: 2,
        color: Theme.of(context).colorScheme.onSurface,
      ),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text('$count', style: const TextStyle(fontWeight: FontWeight.w700)),
  );
}
