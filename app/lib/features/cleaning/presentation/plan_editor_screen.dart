import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/ui/errors.dart';
import '../../../core/widgets/content_width.dart';
import '../../../l10n/app_localizations.dart';
import '../data/cleaning_repository.dart';
import 'cleaning_format.dart';
import 'task_sheet.dart';

/// Opens the plan editor for a new plan, or for [plan].
Future<void> openPlanEditor(
  BuildContext context, {
  required String today,
  CleaningPlan? plan,
  bool firstPlan = false,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    fullscreenDialog: true,
    builder: (_) =>
        PlanEditorScreen(plan: plan, today: today, firstPlan: firstPlan),
  ),
);

/// Ready-made tasks for a new plan: ticked for the flat's first plan.
List<TaskDraft> suggestedTasks(AppLocalizations l, {required bool ticked}) => [
  TaskDraft(name: l.cleaningSuggestBathroom, included: ticked),
  TaskDraft(name: l.cleaningSuggestKitchen, included: ticked),
  TaskDraft(
    name: l.cleaningSuggestTrash,
    small: true,
    intervalDays: 3,
    included: ticked,
  ),
  TaskDraft(name: l.cleaningSuggestVacuum, included: ticked),
  TaskDraft(name: l.cleaningSuggestFloors, intervalDays: 14, included: ticked),
];

/// Name, mode and tasks of a plan. The "small" flag only shows up here.
class PlanEditorScreen extends ConsumerStatefulWidget {
  const PlanEditorScreen({
    super.key,
    required this.today,
    this.plan,
    this.firstPlan = false,
  });

  final CleaningPlan? plan;
  final String today;

  /// The flat has no plan yet: the suggestions start ticked.
  final bool firstPlan;

  @override
  ConsumerState<PlanEditorScreen> createState() => _PlanEditorScreenState();
}

class _PlanEditorScreenState extends ConsumerState<PlanEditorScreen> {
  late final _name = TextEditingController(text: widget.plan?.name);
  late CleaningMode _mode = widget.plan?.mode == CleaningMode.pool
      ? CleaningMode.pool
      : CleaningMode.rotation;
  List<TaskDraft>? _tasks;
  bool _tried = false;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_tasks != null) return;
    final l = AppLocalizations.of(context);
    final plan = widget.plan;
    if (plan == null) {
      if (widget.firstPlan) _name.text = l.cleaningPlanDefaultName;
      _tasks = suggestedTasks(l, ticked: widget.firstPlan);
    } else {
      _tasks = [for (final t in plan.tasks) TaskDraft.of(t)];
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  List<TaskDraft> get _included => [
    for (final t in _tasks!)
      if (t.included) t,
  ];

  Future<void> _editTask(TaskDraft task) async {
    final saved = await showTaskSheet(
      context,
      draft: task,
      today: widget.today,
      isNew: task.id == null,
    );
    if (saved) setState(() {});
  }

  Future<void> _addTask() async {
    final task = TaskDraft(name: '');
    final saved = await showTaskSheet(
      context,
      draft: task,
      today: widget.today,
      isNew: true,
    );
    if (saved) setState(() => _tasks!.add(task));
  }

  /// One schedule for every ticked task; starts from theirs when they agree.
  Future<void> _scheduleAll() async {
    final tasks = _included;
    if (tasks.isEmpty) return;
    T? common<T>(T Function(TaskDraft) of) =>
        tasks.every((t) => of(t) == of(tasks.first)) ? of(tasks.first) : null;
    final draft = TaskDraft(
      name: '',
      weekday: common<int?>((t) => t.weekday),
      intervalDays: common<int?>((t) => t.intervalDays),
    );
    final saved = await showTaskSheet(
      context,
      draft: draft,
      today: widget.today,
      isNew: false,
      allTasks: true,
    );
    if (!saved) return;
    setState(() {
      for (final t in tasks) {
        t
          ..weekday = draft.weekday
          ..intervalDays = draft.intervalDays;
      }
    });
  }

  Future<void> _save() async {
    setState(() => _tried = true);
    // Both problems show inline: under the name, and in place of the count.
    if (_name.text.trim().isEmpty || _included.isEmpty) return;
    await _run(
      () => ref
          .read(cleaningRepositoryProvider)
          .savePlan(
            widget.plan,
            CleaningPlanRequest(
              name: _name.text.trim(),
              mode: _mode,
              tasks: [for (final t in _included) t.toInput()],
            ),
          ),
    );
  }

  Future<void> _delete() async {
    final plan = widget.plan!;
    final l = AppLocalizations.of(context);
    final ok = await confirm(
      context,
      title: l.cleaningPlanDeleteTitle(plan.name),
      body: l.cleaningPlanDeleteBody,
      action: l.delete,
      destructive: true,
    );
    if (!ok || !mounted) return;
    await _run(() => ref.read(cleaningRepositoryProvider).deletePlan(plan));
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) Navigator.pop(context);
    } on Object catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        showError(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tasks = _tasks!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.plan == null ? l.cleaningPlanNew : l.cleaningPlanEdit,
        ),
        actions: [
          if (widget.plan != null)
            IconButton(
              tooltip: l.delete,
              color: theme.colorScheme.error,
              icon: const Icon(Icons.delete_outline),
              onPressed: _busy ? null : _delete,
            ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(72, 40)),
              onPressed: _busy ? null : _save,
              child: Text(l.save),
            ),
          ),
        ],
      ),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            TextField(
              controller: _name,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l.cleaningPlanName,
                hintText: l.cleaningPlanNameHint,
                errorText: _tried && _name.text.trim().isEmpty
                    ? l.cleaningPlanNameMissing
                    : null,
              ),
            ),
            const SizedBox(height: 8),
            Text(l.cleaningModeLabel, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<CleaningMode>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: CleaningMode.rotation,
                  icon: const Icon(Icons.sync_alt),
                  label: Text(l.cleaningModeRotation),
                ),
                ButtonSegment(
                  value: CleaningMode.pool,
                  icon: const Icon(Icons.checklist),
                  label: Text(l.cleaningModePool),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (s) => setState(() => _mode = s.first),
            ),
            const SizedBox(height: 12),
            _ModeExplainer(mode: _mode),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.cleaningTasksLabel,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                if (_tried && _included.isEmpty)
                  Text(
                    l.cleaningPlanNeedsTask,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  )
                else
                  Text(
                    l.cleaningTasksChosen(_included.length),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
              ],
            ),
            if (widget.plan == null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  l.cleaningSuggestionsHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
              ),
            const SizedBox(height: 4),
            for (final t in tasks)
              _TaskDraftTile(
                key: ObjectKey(t),
                task: t,
                today: widget.today,
                onTick: (on) => setState(() => t.included = on),
                onTap: () => _editTask(t),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                TextButton.icon(
                  onPressed: _addTask,
                  icon: const Icon(Icons.add),
                  label: Text(l.cleaningTaskAdd),
                ),
                const Spacer(),
                // Under the tasks' edit buttons: their schedule, all at once.
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: TextButton.icon(
                    onPressed: _included.isEmpty ? null : _scheduleAll,
                    icon: const Icon(Icons.event_repeat),
                    label: Text(l.cleaningScheduleAll),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// What the chosen mode does, in plain words.
class _ModeExplainer extends StatelessWidget {
  const _ModeExplainer({required this.mode});

  final CleaningMode mode;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final pool = mode == CleaningMode.pool;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              pool ? Icons.checklist : Icons.sync_alt,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                pool ? l.cleaningModePoolHelp : l.cleaningModeRotationHelp,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskDraftTile extends StatelessWidget {
  const _TaskDraftTile({
    super.key,
    required this.task,
    required this.today,
    required this.onTick,
    required this.onTap,
  });

  final TaskDraft task;
  final String today;
  final ValueChanged<bool> onTick;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final removed = !task.included && task.id != null;
    final schedule = scheduleText(
      context,
      weekday: task.weekday,
      intervalDays: task.intervalDays,
    );
    final subtitle = removed
        ? l.cleaningTaskRemovedOnSave
        : task.small
        ? '$schedule, ${l.cleaningSmallTag}'
        : schedule;
    return ListTile(
      contentPadding: const EdgeInsets.only(right: 4),
      leading: Checkbox(
        value: task.included,
        onChanged: (v) => onTick(v ?? false),
      ),
      title: Text(
        task.name,
        style: task.included
            ? null
            : TextStyle(color: theme.colorScheme.outline),
      ),
      subtitle: Text(
        subtitle,
        style: removed ? TextStyle(color: theme.colorScheme.error) : null,
      ),
      trailing: IconButton(
        tooltip: l.edit,
        icon: const Icon(Icons.edit_outlined),
        onPressed: onTap,
      ),
      onTap: onTap,
    );
  }
}
