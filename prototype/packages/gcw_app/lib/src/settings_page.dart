/// Einstellungen (Auszug): Sprache, Theme, Verlauf/Nutzung löschen.
///
/// Warum eine eigene Seite? Einstellungen sind eine App-Seite, kein Tool. Die
/// Werte liegen im `AppScope` (Sprache/Theme) bzw. in den Stores. Die vollständige
/// Gliederung steht in der UI-Spec (UIX-SCR-002); dieser Auszug zeigt das Muster.
library;

import 'package:material_ui/material_ui.dart';
import 'package:gcw_core/gcw_core.dart';

import 'tokens.dart';

import 'app_scope.dart';
import 'l10n.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.onClearHistory,
    required this.onClearUsage,
    required this.coordinateFormat,
    required this.onCoordinateFormatChanged,
    required this.fontLevel,
    required this.onFontLevelChanged,
    required this.secrets,
  });

  final Future<void> Function() onClearHistory;
  final Future<void> Function() onClearUsage;
  final String coordinateFormat;
  final void Function(String key) onCoordinateFormatChanged;
  final FontSizeLevel fontLevel;
  final void Function(FontSizeLevel value) onFontLevelChanged;

  /// Port für geheime Werte; die Seite kennt das Plugin dahinter nicht.
  final SecretStore secrets;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final locale = scope.locale;

    return Scaffold(
      appBar: AppBar(title: Text(tr(locale, 'settings'))),
      body: ListView(
        padding: const EdgeInsets.all(GcwMetrics.space16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.language),
              title: Text(tr(locale, 'settings.language')),
              subtitle: Align(
                alignment: Alignment.centerLeft,
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'en', label: Text('EN')),
                    ButtonSegment(value: 'de', label: Text('DE')),
                  ],
                  selected: {locale},
                  onSelectionChanged: (values) =>
                      scope.onLocaleChanged(values.first),
                ),
              ),
            ),
          ),
          const SizedBox(height: GcwMetrics.space8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.brightness_6),
              title: Text(tr(locale, 'settings.theme')),
              subtitle: Text(scope.themeMode.name),
              trailing: IconButton(
                onPressed: scope.onThemeToggled,
                icon: const Icon(Icons.contrast),
              ),
            ),
          ),
          const SizedBox(height: GcwMetrics.space8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.my_location),
              title: Text(tr(locale, 'settings.coordinate_format')),
              subtitle: DropdownButton<String>(
                isExpanded: true,
                value: coordinateFormat,
                items: [
                  for (final format in coordinateFormats)
                    DropdownMenuItem(
                      value: format.key,
                      child: Text(
                        tr(locale, format.titleKey),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) onCoordinateFormatChanged(value);
                },
              ),
            ),
          ),
          const SizedBox(height: GcwMetrics.space8),
          // Drei Schriftstufen wie in der UI-Spec (THM-33). Die Systemskala
          // multipliziert der Rahmen in `main.dart`; hier wird nur die Stufe
          // gewählt, damit die Änderung sofort sichtbar ist.
          Card(
            child: ListTile(
              leading: const Icon(Icons.format_size),
              title: Text(tr(locale, 'settings.text_scale')),
              subtitle: Align(
                alignment: Alignment.centerLeft,
                child: SegmentedButton<FontSizeLevel>(
                  key: const ValueKey('settings.font_level'),
                  // Ohne Haken bleibt Platz für drei Wörter in 360 dp (kein Umbruch).
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: FontSizeLevel.small,
                      label: Text(tr(locale, 'font.small')),
                    ),
                    ButtonSegment(
                      value: FontSizeLevel.medium,
                      label: Text(tr(locale, 'font.medium')),
                    ),
                    ButtonSegment(
                      value: FontSizeLevel.large,
                      label: Text(tr(locale, 'font.large')),
                    ),
                  ],
                  selected: {fontLevel},
                  onSelectionChanged: (values) =>
                      onFontLevelChanged(values.first),
                ),
              ),
            ),
          ),
          const SizedBox(height: GcwMetrics.space8),
          // Demo für den Port `SecretStore` (STATE-026/028): geheime Werte
          // gehen nie in den normalen Speicher und nie in den Verlauf.
          _SecretTokenCard(secrets: secrets, locale: locale),
          const SizedBox(height: GcwMetrics.space8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.delete_outline),
              title: Text(tr(locale, 'settings.clear_history')),
              onTap: () async {
                await onClearHistory();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(tr(locale, 'settings.cleared'))),
                  );
                }
              },
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.insights_outlined),
              title: Text(tr(locale, 'settings.clear_usage')),
              onTap: () async {
                await onClearUsage();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(tr(locale, 'settings.cleared'))),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Ein geheimer Demo-Wert, gespeichert über `SecretStore` (ADR-0037).
///
/// `StatefulWidget`, weil die Karte den Controller und den Ladezustand hält.
/// Der Wert wird beim Öffnen gelesen (`initState`) und erst auf „Speichern“
/// geschrieben – nie bei jedem Tastendruck.
class _SecretTokenCard extends StatefulWidget {
  const _SecretTokenCard({required this.secrets, required this.locale});

  final SecretStore secrets;
  final String locale;

  @override
  State<_SecretTokenCard> createState() => _SecretTokenCardState();
}

class _SecretTokenCardState extends State<_SecretTokenCard> {
  static const _key = 'demo_token';
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.secrets.read(_key).then((value) {
      if (mounted && value != null) _controller.text = value;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final value = _controller.text.trim();
    value.isEmpty
        ? await widget.secrets.delete(_key)
        : await widget.secrets.write(_key, value);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(tr(widget.locale, 'settings.token_saved'))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = widget.locale;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(GcwMetrics.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              key: const ValueKey('settings.token'),
              controller: _controller,
              obscureText: true, // sensibler Wert: nie im Klartext zeigen
              decoration: InputDecoration(
                labelText: tr(locale, 'settings.token'),
                helperText: tr(locale, 'settings.token_hint'),
                helperMaxLines: 3,
              ),
            ),
            const SizedBox(height: GcwMetrics.space8),
            FilledButton(
              key: const ValueKey('settings.token.save'),
              onPressed: _save,
              child: Text(tr(locale, 'settings.token_save')),
            ),
          ],
        ),
      ),
    );
  }
}
