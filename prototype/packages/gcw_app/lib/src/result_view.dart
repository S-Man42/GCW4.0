/// Ergebnis- und Fehlerdarstellung einer Tool-Seite (SRP).
///
/// Warum separat? Die Tool-Seite soll nur zusammensetzen; wie ein Ergebnis
/// aussieht, gehört in ein eigenes Widget. So bleibt die Seite kleiner und die
/// Darstellung ist an einer Stelle testbar.
library;

import 'package:material_ui/material_ui.dart';
import 'package:gcw_core/gcw_core.dart';

import 'tokens.dart';

import 'l10n.dart';
import 'ui_kit/gcw_result.dart';

/// Einheitliche Textform einer Tool-Ausgabe (Verlauf, Kopieren).
/// Tabellen als Tab-getrennte Zeilen, Abschnitte: der erste.
String formatToolOutput(ToolOutput output) => switch (output) {
  TextOutput(:final value) => value,
  NumberOutput(:final value) => formatNumber(value),
  TableOutput(:final rows) => rows.map((r) => r.join('\t')).join('\n'),
  SectionsOutput(:final sections) =>
    sections.isEmpty ? '' : formatToolOutput(sections.first.output),
};

/// Zahl für die Anzeige: höchstens 12 gültige Stellen, ohne Nullen am Ende.
///
/// Warum hier und nicht im Kern? `100 °C → °F` ergibt in `double`
/// `212.00000000000003`. Der Kern liefert den exakten Rechenwert (der Server
/// gibt ihn so als JSON aus); wie viele Stellen man **sieht**, entscheidet die
/// UI (Q1-Prinzip „UI entscheidet über Darstellung“).
String formatNumber(num value) {
  if (value is int) return '$value';
  if (value.isNaN || value.isInfinite) return '$value';
  if (value == value.roundToDouble() && value.abs() < 1e15) {
    return value.toInt().toString();
  }
  final text = value.toStringAsPrecision(12);
  if (text.contains('e')) return text;
  return text.replaceFirst(RegExp(r'\.?0+$'), '');
}

class GcwResultView extends StatelessWidget {
  const GcwResultView({
    super.key,
    required this.locale,
    this.output,
    this.error,
    required this.clipboard,
  });

  final String locale;
  final ToolOutput? output;
  final AppException? error;

  /// Für den Kopierknopf von `GcwResult` (App-Zwischenablage, STATE-039).
  final ClipboardService clipboard;

  @override
  Widget build(BuildContext context) {
    if (error != null) {
      final message = tr(locale, error!.code);
      return Card(
        color: Theme.of(context).colorScheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.all(GcwMetrics.space16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.error_outline),
              const SizedBox(width: GcwMetrics.space8),
              Expanded(
                child: Text(
                  message == error!.code ? error!.code : message,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (output == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(GcwMetrics.space16),
          child: Text(tr(locale, 'result_empty')),
        ),
      );
    }

    // Ausgabe des Kerns → Abschnitte von `GcwResult` (Daten → Darstellung).
    final sections = _sections(output!).toList();
    return GcwResult.sections(
      sections: sections,
      // Mehrere Abschnitte tragen eigene Labels; ein Kartentitel „Ergebnis“
      // darüber wäre doppelt. Ein einzelner Abschnitt zeigt seinen Titel.
      title: sections.length > 1 ? '' : null,
      locale: locale,
      clipboard: clipboard,
      monospace: true, // Ergebnisse in Festbreite (THM-40)
    );
  }

  /// Ein Abschnitt je Ausgabe; Tabellen behalten ihre Zeilen, die Spaltenköpfe
  /// werden hier übersetzt (der Kern liefert Textschlüssel).
  Iterable<GcwResultSection> _sections(ToolOutput output, [String? label]) =>
      switch (output) {
        SectionsOutput(:final sections) => [
          for (final s in sections)
            ..._sections(s.output, tr(locale, s.labelKey)),
        ],
        TableOutput(:final columnKeys, :final rows) => [
          GcwResultSection(
            label: label ?? tr(locale, 'result'),
            columns: [for (final key in columnKeys) tr(locale, key)],
            rows: rows,
          ),
        ],
        TextOutput() || NumberOutput() => [
          GcwResultSection(
            label: label ?? tr(locale, 'result'),
            text: formatToolOutput(output),
          ),
        ],
      };
}
