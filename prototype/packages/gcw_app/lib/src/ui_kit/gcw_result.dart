/// `GcwResult`: der eine Ergebnisblock jedes Tools (UI-Handbuch 42, UI-Spec 04 §4.1).
///
/// Karte mit Titel, markierbarem Inhalt und **Kopierknopf** (Schlüssel
/// `gcw_copy`) in der Kopfzeile. Kopieren schreibt in die Systemzwischenablage
/// **und** in die App-Zwischenablage (STATE-039); darum bauen Tools keine
/// eigenen Kopierknöpfe. Langer Text klappt nach `maxCollapsedLines` ein,
/// „Alles anzeigen“ öffnet ein Sheet.
///
/// `GcwResult.sections` zeigt mehrere Ausgaben in **einer** Karte, je
/// Abschnitt mit Label und eigenem Kopierknopf. Ein Abschnitt hat entweder
/// Text oder eine Tabelle; die Tabelle zeichnet keine eigene Karte.
library;

import 'package:flutter/services.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../tokens.dart';
import 'gcw_table.dart';

/// Ein Abschnitt: Label + Text **oder** Tabelle (Kopfzeile + Zeilen).
final class GcwResultSection {
  const GcwResultSection({
    required this.label,
    this.text,
    this.columns,
    this.rows,
  }) : assert((text == null) != (rows == null), 'Text oder Tabelle');

  final String label;
  final String? text;
  final List<String>? columns;
  final List<List<String>>? rows;

  /// Was der Kopierknopf kopiert: Text bzw. Tabelle als Tab-getrennte Zeilen.
  String get copyText =>
      text ?? [columns!, ...rows!].map((r) => r.join('\t')).join('\n');
}

class GcwResult extends StatelessWidget {
  /// Ein Ergebnistext. `title: null` zeigt „Ergebnis“, `''` keinen Titel.
  GcwResult({
    super.key,
    required String text,
    required this.locale,
    required this.clipboard,
    String? title,
    this.monospace = false,
    this.maxCollapsedLines = 12,
  }) : sections = [GcwResultSection(label: title ?? '', text: text)],
       title = title;

  /// Mehrere Abschnitte in einer Karte, je mit eigenem Kopierknopf.
  const GcwResult.sections({
    super.key,
    required this.sections,
    required this.locale,
    required this.clipboard,
    this.title,
    this.monospace = false,
    this.maxCollapsedLines = 12,
  });

  final List<GcwResultSection> sections;
  final String locale;
  final ClipboardService clipboard;
  final String? title;
  final bool monospace;

  /// `0` = nie einklappen.
  final int maxCollapsedLines;

  @override
  Widget build(BuildContext context) {
    if (sections.every((s) => (s.text ?? s.copyText).isEmpty)) {
      return const SizedBox.shrink(); // leeres Ergebnis: keine Karte
    }
    final single = sections.length == 1;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(GcwMetrics.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != '')
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title ?? tr(locale, 'result'),
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  // Ein Abschnitt: Kopierknopf in der Kopfzeile (UI-Spec).
                  if (single) _copyButton(context, sections.first),
                ],
              ),
            for (final section in sections) ...[
              const SizedBox(height: GcwMetrics.space8),
              if (!single)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        section.label,
                        style: theme.textTheme.labelLarge,
                      ),
                    ),
                    _copyButton(context, section),
                  ],
                ),
              if (section.text case final text?)
                _text(context, text)
              else
                GcwTable(
                  columns: [
                    for (final c in section.columns!) GcwTableColumn(c),
                  ],
                  rows: section.rows!,
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _text(BuildContext context, String text) {
    final style = monospace
        ? Theme.of(context).textTheme.headlineSmall
        : Theme.of(context).textTheme.bodyLarge;
    final lines = '\n'.allMatches(text).length + 1;
    final collapsed = maxCollapsedLines > 0 && lines > maxCollapsedLines;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectableText(
          collapsed
              ? text.split('\n').take(maxCollapsedLines).join('\n')
              : text,
          key: const ValueKey('result'),
          style: style,
        ),
        if (collapsed)
          TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(GcwMetrics.space16),
                  child: SelectableText(text, style: style),
                ),
              ),
            ),
            child: Text(tr(locale, 'show_all')),
          ),
      ],
    );
  }

  Widget _copyButton(BuildContext context, GcwResultSection section) =>
      IconButton(
        key: const ValueKey('gcw_copy'),
        tooltip: tr(locale, 'copy'),
        icon: const Icon(Icons.copy),
        onPressed: () async {
          await Clipboard.setData(ClipboardData(text: section.copyText));
          await clipboard.add(section.copyText); // App-Zwischenablage
          if (!context.mounted) return;
          ScaffoldMessenger.maybeOf(context)
              ?.showSnackBar(SnackBar(content: Text(tr(locale, 'copied'))));
        },
      );
}
