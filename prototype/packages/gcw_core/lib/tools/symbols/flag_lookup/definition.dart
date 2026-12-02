/// Flaggen-Nachschlagen: Metadaten. Liest eine Tabelle über den Asset-Port.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const flagLookupDefinition = ToolDefinition(
  id: 'flag_lookup',
  titleKey: 'tool.flag_lookup',
  category: 'symbols',
  body: FormBody([FieldSpec('code', 'flag_lookup.code', TextFieldKind())]),
  keywords: ['flag_lookup.keywords'], // Suchbegriffe als ARB-Text (L10N-012)
);
