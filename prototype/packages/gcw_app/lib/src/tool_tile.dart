/// Eine Zeile in jeder Toolliste (Start, Tools, Favoriten): ein Baustein statt
/// drei Kopien. Ändert sich das Aussehen, ändert sich nur diese Datei (U1).
library;

import 'package:material_ui/material_ui.dart';
import 'package:gcw_core/gcw_core.dart';

import 'l10n.dart';

class ToolTile extends StatelessWidget {
  const ToolTile({
    super.key,
    required this.tool,
    required this.locale,
    required this.onTap,
  });

  final ToolDefinition tool;
  final String locale;
  final VoidCallback onTap;

  /// Kategorie → Symbol. Reine Anzeigehilfe, keine Logik.
  static IconData iconFor(String category) => switch (category) {
    'crypto' => Icons.lock_outline,
    'numbers' => Icons.tag,
    'math' => Icons.calculate_outlined,
    'coords' => Icons.my_location,
    'symbols' => Icons.flag_outlined,
    'science' => Icons.science_outlined,
    'jobs' => Icons.hourglass_bottom,
    _ => Icons.build_outlined,
  };

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: ListTile(
      key: ValueKey('tool.${tool.id}'),
      leading: CircleAvatar(child: Icon(iconFor(tool.category))),
      title: Text(
        tr(locale, tool.titleKey),
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(tool.category),
      trailing: Icon(tool.longRunning ? Icons.timelapse : Icons.chevron_right),
      onTap: onTap,
    ),
  );
}
