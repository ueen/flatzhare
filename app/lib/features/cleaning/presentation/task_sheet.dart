import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/api/generated/export.dart';
import '../../../l10n/app_localizations.dart';
import 'cleaning_format.dart';

/// A task as edited in the plan editor, before the plan is saved.
class TaskDraft {
  TaskDraft({
    required this.name,
    this.id,
    this.weight = 1,
    this.schedule = TaskSchedule.interval,
    this.intervalDays = 7,
    Set<int>? weekdays,
    this.everyWeeks = 1,
    this.nextDue,
    this.dueOn,
    this.included = true,
  }) : weekdays = weekdays ?? {};

  factory TaskDraft.of(CleaningTask t) => TaskDraft(
    id: t.id,
    name: t.name,
    weight: t.weight,
    schedule: t.schedule == TaskSchedule.weekdays
        ? TaskSchedule.weekdays
        : TaskSchedule.interval,
    intervalDays: t.intervalDays ?? 7,
    weekdays: t.weekdays.toSet(),
    everyWeeks: t.everyWeeks ?? 1,
    dueOn: t.dueOn,
  );

  /// Set for a task that is already saved.
  final String? id;
  String name;
  int weight;
  TaskSchedule schedule;
  int intervalDays;
  Set<int> weekdays;
  int everyWeeks;

  /// A new due date picked in the sheet; null keeps it (or today when new).
  String? nextDue;

  /// The saved due date, to show.
  final String? dueOn;

  /// Unticked = left out (a suggestion) or removed on save.
  bool included;

  TaskDraft copy() => TaskDraft(
    id: id,
    name: name,
    weight: weight,
    schedule: schedule,
    intervalDays: intervalDays,
    weekdays: {...weekdays},
    everyWeeks: everyWeeks,
    nextDue: nextDue,
    dueOn: dueOn,
    included: included,
  );

  CleaningTaskInput toInput() => CleaningTaskInput(
    id: id,
    name: name.trim(),
    weight: weight,
    schedule: schedule,
    intervalDays: schedule == TaskSchedule.interval ? intervalDays : null,
    weekdays: schedule == TaskSchedule.weekdays
        ? (weekdays.toList()..sort())
        : null,
    everyWeeks: schedule == TaskSchedule.weekdays ? everyWeeks : 1,
    nextDue: nextDue,
  );
}

/// Edits [draft] in place. Returns true when saved.
Future<bool> showTaskSheet(
  BuildContext context, {
  required TaskDraft draft,
  required String today,
  required bool isNew,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => TaskSheet(draft: draft, today: today, isNew: isNew),
  );
  return result ?? false;
}

class TaskSheet extends StatefulWidget {
  const TaskSheet({
    super.key,
    required this.draft,
    required this.today,
    required this.isNew,
  });

  final TaskDraft draft;
  final String today;
  final bool isNew;

  @override
  State<TaskSheet> createState() => _TaskSheetState();
}

class _TaskSheetState extends State<TaskSheet> {
  late final TaskDraft _d = widget.draft.copy();
  late final _name = TextEditingController(text: _d.name);
  late final _interval = TextEditingController(text: '${_d.intervalDays}');
  bool _tried = false;

  @override
  void dispose() {
    _name.dispose();
    _interval.dispose();
    super.dispose();
  }

  int? get _days {
    final n = int.tryParse(_interval.text.trim());
    return n != null && n >= 1 && n <= 365 ? n : null;
  }

  String? _nameError(AppLocalizations l) =>
      _tried && _name.text.trim().isEmpty ? l.cleaningTaskNameMissing : null;

  String? _intervalError(AppLocalizations l) =>
      _d.schedule == TaskSchedule.interval && _days == null
      ? l.cleaningIntervalInvalid
      : null;

  String? _weekdaysError(AppLocalizations l) =>
      _tried && _d.schedule == TaskSchedule.weekdays && _d.weekdays.isEmpty
      ? l.cleaningWeekdaysMissing
      : null;

  void _save() {
    final l = AppLocalizations.of(context);
    setState(() => _tried = true);
    if (_name.text.trim().isEmpty ||
        _intervalError(l) != null ||
        _weekdaysError(l) != null) {
      return;
    }
    final target = widget.draft
      ..name = _name.text.trim()
      ..weight = _d.weight
      ..schedule = _d.schedule
      ..intervalDays = _days ?? _d.intervalDays
      ..weekdays = _d.weekdays
      ..everyWeeks = _d.everyWeeks
      ..nextDue = _d.nextDue
      ..included = true;
    assert(target.name.isNotEmpty);
    Navigator.pop(context, true);
  }

  Future<void> _pickNextDue() async {
    final today = DateTime.parse(widget.today);
    final current = DateTime.tryParse(_d.nextDue ?? _d.dueOn ?? '');
    final picked = await showDatePicker(
      context: context,
      initialDate: current == null || current.isBefore(today) ? today : current,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() {
      _d.nextDue =
          '${picked.year.toString().padLeft(4, '0')}-'
          '${picked.month.toString().padLeft(2, '0')}-'
          '${picked.day.toString().padLeft(2, '0')}';
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final weekdays = _d.schedule == TaskSchedule.weekdays;
    final next = _d.nextDue ?? (widget.isNew ? widget.today : _d.dueOn);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.isNew ? l.cleaningTaskNew : l.cleaningTaskEdit,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              autofocus: widget.isNew,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l.cleaningTaskName,
                hintText: l.cleaningTaskNameHint,
                errorText: _nameError(l),
              ),
            ),
            const SizedBox(height: 8),
            Text(l.cleaningScheduleLabel, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<TaskSchedule>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: TaskSchedule.interval,
                  icon: const Icon(Icons.autorenew),
                  label: Text(l.cleaningScheduleIntervalLabel),
                ),
                ButtonSegment(
                  value: TaskSchedule.weekdays,
                  icon: const Icon(Icons.calendar_view_week_outlined),
                  label: Text(l.cleaningScheduleWeekdaysLabel),
                ),
              ],
              selected: {_d.schedule},
              onSelectionChanged: (s) => setState(() => _d.schedule = s.first),
            ),
            const SizedBox(height: 16),
            if (!weekdays)
              TextField(
                controller: _interval,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l.cleaningIntervalLabel,
                  suffixText: l.cleaningIntervalSuffix,
                  helperText: l.cleaningIntervalHelp,
                  helperMaxLines: 2,
                  errorText: _intervalError(l),
                ),
              )
            else ...[
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (var day = 1; day <= 7; day++)
                    FilterChip(
                      label: Text(weekdayShort(context, day)),
                      selected: _d.weekdays.contains(day),
                      onSelected: (on) => setState(
                        () =>
                            on ? _d.weekdays.add(day) : _d.weekdays.remove(day),
                      ),
                    ),
                ],
              ),
              if (_weekdaysError(l) case final error?)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    error,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: _d.everyWeeks,
                decoration: InputDecoration(labelText: l.cleaningRepeatLabel),
                items: [
                  for (final n in {1, 2, 3, 4, _d.everyWeeks}.toList()..sort())
                    DropdownMenuItem(
                      value: n,
                      child: Text(l.cleaningEveryWeeks(n)),
                    ),
                ],
                onChanged: (n) => setState(() => _d.everyWeeks = n ?? 1),
              ),
            ],
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: Text(l.cleaningNextDue),
              subtitle: Text(
                next == null ? '' : dueText(context, widget.today, next),
              ),
              trailing: TextButton(
                onPressed: _pickNextDue,
                child: Text(l.cleaningChangeDate),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l.cleaningEffortLabel(effortText(l, _d.weight)),
              style: theme.textTheme.titleSmall,
            ),
            Slider(
              value: _d.weight.toDouble(),
              min: 1,
              max: 5,
              divisions: 4,
              label: effortText(l, _d.weight),
              onChanged: (v) => setState(() => _d.weight = v.round()),
            ),
            Text(
              l.cleaningEffortHelp,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: Text(l.done)),
          ],
        ),
      ),
    );
  }
}
