/// Eine Tool-Seite: Mitglieder-Auswahl (Familie) oder Formular, Ergebnis, Job.
///
/// Die Seite kennt **kein** einzelnes Tool. Sie liest die Beschreibung aus der
/// `ToolDefinition` und setzt drei Bausteine zusammen (SRP):
///
/// | Baustein        | Datei                    | Aufgabe                        |
/// |-----------------|--------------------------|--------------------------------|
/// | `ToolForm`      | `tool_form.dart`         | Eingabewerte, Startwerte       |
/// | `buildField`    | `fields/field_renderer`  | ein Widget je Feldart          |
/// | `JobController` | `job_controller.dart`    | Lauf, Fortschritt, Abbruch     |
///
/// Neue Tools, Folgen, Formate oder Einheiten brauchen deshalb keinen neuen
/// Screen (T1, U1).
///
/// Flutter-Begriffe für Einsteiger:
/// - `StatefulWidget` + `State`: Das Widget ist die (unveränderliche)
///   Beschreibung, der `State` lebt so lange wie die Seite im Baum steht.
/// - `initState`/`dispose`: einmal beim Einhängen bzw. Aushängen. Alles, was
///   in `initState` entsteht (Controller, Listener), wird in `dispose` frei.
/// - `setState(() {...})`: „mein Zustand hat sich geändert, bitte neu bauen“.
/// - `mounted`: `false`, sobald die Seite aus dem Baum entfernt wurde. Nach
///   einem `await` immer prüfen, bevor man `setState` aufruft.
/// - `WidgetsBindingObserver`: bekommt App-Ereignisse wie „App geht in den
///   Hintergrund“ (`didChangeAppLifecycleState`) – dann wird gespeichert.
/// - `LayoutBuilder`: liefert die echte verfügbare Breite; daraus entscheidet
///   die Seite ein- oder zweispaltig (eine GUI für alle Größen, U1).
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:gcw_core/gcw_core.dart';

import 'tokens.dart';

import 'app_scope.dart';
import 'fields/field_renderer.dart';
import 'history.dart';
import 'job_area.dart';
import 'job_controller.dart';
import 'l10n.dart';
import 'member_list.dart';
import 'result_view.dart';
import 'services.dart';
import 'tool_form.dart';

class ToolPage extends StatefulWidget {
  const ToolPage({
    super.key,
    required this.entry,
    required this.services,
    this.initialValues = const {},
    this.defaultCoordinateFormat,
    this.onSaved,
    this.onDuplicate,
    this.onSnapshot,
  });

  final ToolEntry entry;
  final AppServices services;

  /// Startwerte aus Tab, Verlauf oder Link (leer = neues Tool).
  final Map<String, Object?> initialValues;

  /// Standard-Koordinatenformat aus den Einstellungen (D2.1).
  final String? defaultCoordinateFormat;

  /// Nach dem Verlassen mit Inhalt: Verlaufseintrag speichern.
  final Future<void> Function(HistoryEntry entry)? onSaved;

  /// „In neuen Tab kopieren“: dasselbe Tool mit diesen Werten (U3).
  final void Function(Map<String, Object?> values)? onDuplicate;

  /// Meldet den aktuellen Stand (Tab-Persistenz, STATE-012).
  final void Function(Map<String, Object?> values)? onSnapshot;

  @override
  State<ToolPage> createState() => _ToolPageState();
}

class _ToolPageState extends State<ToolPage> with WidgetsBindingObserver {
  late final ToolForm _form;
  late final JobController _job;

  /// Entprellt Tab-Snapshots: nicht bei jedem Tastendruck schreiben.
  Timer? _snapshotTimer;

  /// Verhindert doppeltes Speichern (Pause + Dispose).
  bool _savedOnLeave = false;

  ToolDefinition get _definition => widget.entry.definition;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _form = ToolForm(
      _definition,
      initial: widget.initialValues,
      defaultCoordinateFormat: widget.defaultCoordinateFormat,
    )..addListener(_onFormChanged);
    _job = JobController(widget.services)..addListener(_rebuild);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _snapshotTimer?.cancel();
    unawaited(_saveOnLeave());
    _job
      ..removeListener(_rebuild)
      ..dispose(); // beendet ein laufendes Abo (JOB-013)
    _form
      ..removeListener(_onFormChanged)
      ..dispose();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  void _onFormChanged() {
    _rebuild();
    _savedOnLeave = false;
    _snapshotTimer?.cancel();
    _snapshotTimer = Timer(const Duration(milliseconds: 400), () {
      if (mounted) widget.onSnapshot?.call(_form.snapshot());
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Beim Pausieren nur den Tab-Stand sichern – das System darf die App danach
    // beenden. Einen Verlaufseintrag gibt es bei Pause nicht (ui:ST-68).
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _snapshotTimer?.cancel();
      widget.onSnapshot?.call(_form.snapshot());
    }
  }

  Future<void> _run() => _job.start(widget.entry, _form.values());

  void _selectMember(String? id) {
    _job.reset();
    _form.setMember(id);
  }

  /// Speichert beim Verlassen, nicht nach jedem Lauf (STATE-015).
  Future<void> _saveOnLeave() async {
    if (_savedOnLeave) return;
    _savedOnLeave = true;
    // Tab-Stand immer melden, damit ein Neustart ihn hat.
    widget.onSnapshot?.call(_form.snapshot());

    final output = _job.output;
    final error = _job.error;
    if (!_form.hasInput && output == null && error == null) return;
    final onSaved = widget.onSaved;
    if (onSaved == null) return;

    final text = output == null
        ? (error?.code ?? '-')
        : formatToolOutput(output);
    await onSaved(
      HistoryEntry(
        id: widget.services.newId(),
        toolId: widget.entry.id,
        at: widget.services.now(),
        summary: text.length > 80 ? '${text.substring(0, 80)}…' : text,
        values: _form.snapshot(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppScope.of(context).locale;
    final body = _definition.body;
    final showMembers = body is FamilyBody && _form.member == null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        GcwMetrics.space16,
        GcwMetrics.space12,
        GcwMetrics.space16,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(
            title: _title(locale),
            onBack: body is FamilyBody && !showMembers
                ? () => _selectMember(null)
                : null,
            backLabel: tr(locale, 'back'),
            copyLabel: tr(locale, 'copy_tab'),
            onCopy: () => widget.onDuplicate?.call(_form.values()),
          ),
          const SizedBox(height: GcwMetrics.space8),
          Expanded(
            child: showMembers
                ? GcwMemberList(
                    locale: locale,
                    members: body.members,
                    onSelect: _selectMember,
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final form = _buildForm(locale);
                      final result = GcwResultView(
                        locale: locale,
                        output: _job.output,
                        error: _job.error,
                        clipboard: widget.services.clipboard,
                      );
                      // Ab 600 dp: Eingabe links, Ergebnis rechts (UI-Spec FW-114).
                      final wide = constraints.maxWidth >= 600;
                      return SingleChildScrollView(
                        padding: const EdgeInsets.only(
                          bottom: GcwMetrics.space24,
                        ),
                        child: wide
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: form),
                                  const SizedBox(width: GcwMetrics.space16),
                                  Expanded(child: result),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  form,
                                  const SizedBox(height: GcwMetrics.space16),
                                  result,
                                ],
                              ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _title(String locale) {
    final title = tr(locale, _definition.titleKey);
    final body = _definition.body;
    if (body is! FamilyBody || _form.member == null) return title;
    final member = body.members.firstWhere((m) => m.id == _form.member);
    return '$title · ${tr(locale, member.labelKey)}';
  }

  Widget _buildForm(String locale) {
    // Welches Feld hat der Kern beanstandet? Nur dieses wird markiert.
    final errorField = _job.error?.fields['field'];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(GcwMetrics.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Encode/Decode kommt aus der Definition (T5), nicht aus dem Tool.
            if (_definition.codec) ...[
              SegmentedButton<String>(
                key: const ValueKey('codec.mode'),
                segments: [
                  ButtonSegment(
                    value: 'encode',
                    icon: const Icon(Icons.lock_outline),
                    label: Text(tr(locale, 'codec.encode')),
                  ),
                  ButtonSegment(
                    value: 'decode',
                    icon: const Icon(Icons.lock_open),
                    label: Text(tr(locale, 'codec.decode')),
                  ),
                ],
                selected: {_form.mode},
                onSelectionChanged: (values) => _form.setMode(values.first),
              ),
              const SizedBox(height: GcwMetrics.space12),
            ],
            for (final field in _definition.body.fields)
              Padding(
                padding: const EdgeInsets.only(bottom: GcwMetrics.space12),
                child: buildField(
                  FieldRenderContext(
                    field: field,
                    form: _form,
                    locale: locale,
                    clipboard: widget.services.clipboard,
                    errorCode: errorField == field.id ? _job.error!.code : null,
                  ),
                ),
              ),
            FilledButton.icon(
              key: const ValueKey('run'),
              onPressed: _run,
              icon: const Icon(Icons.play_arrow),
              label: Text(tr(locale, 'run')),
            ),
            // Abbrechen gibt es genau einmal: in der Job-Anzeige darunter.
            GcwJobArea(
              running: _job.running,
              done: _job.done,
              total: _job.total,
              onCancel: _job.cancel,
              cancelLabel: tr(locale, 'cancel'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kopfzeile der Tool-Seite. Ein eigenes kleines Widget statt einer langen
/// `build`-Methode: flache Bäume sind leichter zu lesen und zu testen (U1).
class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.onBack,
    required this.backLabel,
    required this.copyLabel,
    required this.onCopy,
  });

  final String title;
  final VoidCallback? onBack;
  final String backLabel;
  final String copyLabel;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (onBack != null)
        IconButton(
          tooltip: backLabel,
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back),
        ),
      Expanded(
        child: Text(title, style: Theme.of(context).textTheme.titleLarge),
      ),
      IconButton(
        tooltip: copyLabel,
        onPressed: onCopy,
        icon: const Icon(Icons.content_copy),
      ),
    ],
  );
}
