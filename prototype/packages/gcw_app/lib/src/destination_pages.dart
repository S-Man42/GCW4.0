/// Die Ziele „Tools“, „Favoriten“ und „Tabs“ (APP-1, UI-Spec 05 §5 und §7).
///
/// Alle drei sind reine Listen über Daten, die anderswo gehalten werden
/// (Definitionen, `FavoritesStore`, `TabsController`). Sie entscheiden nichts
/// selbst und melden nur „öffne“, „wechsle“ oder „schließe“ zurück.
library;

import 'package:material_ui/material_ui.dart';
import 'package:gcw_core/gcw_core.dart';

import 'tokens.dart';

import 'app_scope.dart';
import 'l10n.dart';
import 'tabs_controller.dart';
import 'tool_tile.dart';

/// Tools-Wurzel: erst die Auswahlgruppen in fester Reihenfolge (T3), dann alle.
///
/// Die Reihenfolge kommt aus `toolGroups` (Definition: `groups` + `order`),
/// nie aus der Reihenfolge, in der der Generator die Ordner findet.
class ToolsPage extends StatelessWidget {
  const ToolsPage({super.key, required this.tools, required this.onOpen});

  final List<ToolDefinition> tools;
  final void Function(ToolDefinition tool) onOpen;

  @override
  Widget build(BuildContext context) {
    final locale = AppScope.of(context).locale;
    final groups = toolGroups(tools);
    final all = [
      ...tools,
    ]..sort((a, b) => tr(locale, a.titleKey).compareTo(tr(locale, b.titleKey)));
    return ListView(
      padding: const EdgeInsets.all(GcwMetrics.space16),
      children: [
        for (final MapEntry(key: group, value: members) in groups.entries) ...[
          // Die Gruppen-ID ist selbst der statische Textschlüssel (L10N-002).
          _SectionTitle(tr(locale, group)),
          for (final tool in members) ...[
            ToolTile(tool: tool, locale: locale, onTap: () => onOpen(tool)),
            const SizedBox(height: GcwMetrics.space8),
          ],
        ],
        _SectionTitle(tr(locale, 'tools_all')),
        for (final tool in all) ...[
          ToolTile(tool: tool, locale: locale, onTap: () => onOpen(tool)),
          const SizedBox(height: GcwMetrics.space8),
        ],
      ],
    );
  }
}

/// Favoriten in der Reihenfolge, in der sie angelegt wurden.
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({
    super.key,
    required this.tools,
    required this.favoriteIds,
    required this.onOpen,
  });

  final List<ToolDefinition> tools;
  final List<String> favoriteIds;
  final void Function(ToolDefinition tool) onOpen;

  @override
  Widget build(BuildContext context) {
    final locale = AppScope.of(context).locale;
    // Favoriten sind eine Menge ohne eigene Reihenfolge (ui:ST-121, D17):
    // angezeigt wird alphabetisch nach Titel. Unbekannte IDs (Tool entfernt)
    // werden übersprungen, nicht gelöscht.
    final favorites = tools.where((t) => favoriteIds.contains(t.id)).toList()
      ..sort(
        (a, b) => tr(locale, a.titleKey).compareTo(tr(locale, b.titleKey)),
      );
    if (favorites.isEmpty) {
      return _Empty(
        text: tr(locale, 'favorites_empty'),
        icon: Icons.star_outline,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(GcwMetrics.space16),
      itemCount: favorites.length,
      separatorBuilder: (_, _) => const SizedBox(height: GcwMetrics.space8),
      itemBuilder: (_, i) => ToolTile(
        tool: favorites[i],
        locale: locale,
        onTap: () => onOpen(favorites[i]),
      ),
    );
  }
}

/// Tabs-Seite: alle offenen Tools, wechseln oder schließen (U3, APP-5).
class TabsPage extends StatelessWidget {
  const TabsPage({super.key, required this.tabs});

  final TabsController tabs;

  @override
  Widget build(BuildContext context) {
    final locale = AppScope.of(context).locale;
    if (tabs.tabs.isEmpty) {
      return _Empty(
        text: tr(locale, 'no_open_tools'),
        icon: Icons.tab_outlined,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(GcwMetrics.space16),
      itemCount: tabs.tabs.length,
      separatorBuilder: (_, _) => const SizedBox(height: GcwMetrics.space8),
      itemBuilder: (_, i) {
        final tab = tabs.tabs[i];
        return Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            key: ValueKey('tabs.${tab.id}'),
            leading: CircleAvatar(
              child: Icon(ToolTile.iconFor(tab.entry.definition.category)),
            ),
            title: Text(tr(locale, tab.entry.definition.titleKey)),
            onTap: () => tabs.selectId(tabs.tabs[i].id),
            trailing: IconButton(
              tooltip: tr(locale, 'close'),
              icon: const Icon(Icons.close),
              onPressed: () => tabs.closeTab(tab.id),
            ),
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      GcwMetrics.space4,
      GcwMetrics.space8,
      GcwMetrics.space4,
      GcwMetrics.space8,
    ),
    child: Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelLarge,
    ),
  );
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text, required this.icon});
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(GcwMetrics.space24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48),
          const SizedBox(height: GcwMetrics.space12),
          Text(text, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}
