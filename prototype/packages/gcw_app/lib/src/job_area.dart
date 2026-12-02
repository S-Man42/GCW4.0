/// Die Job-Anzeige (JOB-012/013): inline im Ergebnisbereich, linearer Balken,
/// Abbrechen führt zurück auf „idle“.
///
/// Warum ein eigenes Widget? Alle Job-Tools sollen **dieselbe** Darstellung
/// haben. Läge der Balken in jedem Tool, gäbe es bald fünf Varianten. Die
/// Tool-Seite entscheidet nur, *ob* ein Job läuft; das Aussehen liegt hier.
///
/// Sprachliche Hinweise:
/// - `StatelessWidget` reicht: Das Widget bekommt alle Werte von außen.
/// - `value:` von `LinearProgressIndicator` ist `null` für „unbestimmt“;
///   ein Wert zwischen 0 und 1 zeigt den determinierten Fortschritt.
library;

import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

class GcwJobArea extends StatelessWidget {
  const GcwJobArea({
    super.key,
    required this.running,
    required this.done,
    required this.total,
    required this.onCancel,
    required this.cancelLabel,
  });

  /// Läuft gerade ein Job?
  final bool running;

  /// Bereits erledigte Schritte.
  final int done;

  /// Gesamtzahl oder `null`, wenn unbekannt.
  final int? total;

  /// Wird beim Drücken von „Abbrechen“ aufgerufen.
  final VoidCallback onCancel;

  /// Beschriftung kommt von außen (Übersetzung).
  final String cancelLabel;

  @override
  Widget build(BuildContext context) {
    // Kein Job → kein Platzverbrauch.
    if (!running) return const SizedBox.shrink();

    // `total == null` → unbestimmter Balken; sonst Anteil 0…1.
    final value = total == null ? null : (done / total!).clamp(0.0, 1.0);
    final percent = total == null ? '' : '${(value! * 100).round()} %';

    return Card(
      margin: const EdgeInsets.only(top: GcwMetrics.space12),
      child: Padding(
        padding: const EdgeInsets.all(GcwMetrics.space12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LinearProgressIndicator(value: value, minHeight: 8),
            const SizedBox(height: GcwMetrics.space8),
            Row(
              children: [
                // `Expanded` gibt dem Text den freien Platz und verhindert
                // einen Überlauf, wenn die Zahl lang wird (schmale Geräte).
                Expanded(
                  child: Text(
                    percent.isEmpty ? '$done' : '$done / $total · $percent',
                  ),
                ),
                TextButton(
                  key: const ValueKey('cancel'),
                  onPressed: onCancel,
                  child: Text(cancelLabel),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
