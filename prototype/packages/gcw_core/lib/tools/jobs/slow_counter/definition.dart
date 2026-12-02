/// Langsamer Zähler: Metadaten. `longRunning: true` macht es zum Job:
/// Fortschritt und Abbruch in der UI, im Server nur als `/jobs`-Ressource.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const slowCounterDefinition = ToolDefinition(
  id: 'slow_counter',
  titleKey: 'tool.slow_counter',
  category: 'jobs',
  longRunning: true,
  body: FormBody([
    // Ganzzahl mit Grenzen: 0 und negative Werte sind Eingabefehler.
    FieldSpec('limit', 'slow_counter.limit', IntegerFieldKind(min: 1)),
  ]),
  keywords: ['slow_counter.keywords'], // Suchbegriffe als ARB-Text (L10N-012)
);
