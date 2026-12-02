/// Division: Metadaten. Das einfachste Rechen-Tool mit Fehlerpfad.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const divideDefinition = ToolDefinition(
  id: 'divide',
  titleKey: 'tool.divide',
  category: 'math',
  body: FormBody([
    // `DecimalFieldKind`: der Kern nimmt `int` und `double` an und liefert `double`.
    FieldSpec('numerator', 'divide.numerator', DecimalFieldKind()),
    FieldSpec('denominator', 'divide.denominator', DecimalFieldKind()),
  ]),
  keywords: ['divide.keywords'], // Suchbegriffe als ARB-Text (L10N-012)
  groups: ['group.calculators'],
  order: 10,
);
