import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/widgets/content_width.dart';
import '../../../l10n/app_localizations.dart';
import 'cleaning_format.dart';

/// A task as edited in the plan editor, before the plan is saved.
class TaskDraft {
  TaskDraft({
    required this.name,
    this.id,
    this.small = false,
    this.weekday,
    this.intervalDays = 7,
    this.dueOn,
    this.included = true,
  });

  factory TaskDraft.of(CleaningTask t) => TaskDraft(
    id: t.id,
    name: t.name,
    small: t.small,
    weekday: t.weekday,
    intervalDays: t.intervalDays,
    dueOn: t.dueOn,
  );

  /// Set for a task that is already saved.
  final String? id;
  String name;

  /// Counts a third of a normal task in the rotation.
  bool small;

  /// ISO weekday (1 = Monday) the task falls on, or null.
  int? weekday;

  /// Every N days, or null. At least one of [weekday] and this is set.
  int? intervalDays;

  /// The saved due date, to show.
  final String? dueOn;

  /// Unticked = left out (a suggestion) or removed on save.
  bool included;

  TaskDraft copy() => TaskDraft(
    id: id,
    name: name,
    small: small,
    weekday: weekday,
    intervalDays: intervalDays,
    dueOn: dueOn,
    included: included,
  );

  CleaningTaskInput toInput() => CleaningTaskInput(
    id: id,
    name: name.trim(),
    small: small,
    weekday: weekday,
    intervalDays: intervalDays,
  );
}

/// Edits [draft] in place. Returns true when saved. With [allTasks] the
/// sheet only edits the schedule, to be copied to every task.
Future<bool> showTaskSheet(
  BuildContext context, {
  required TaskDraft draft,
  required String today,
  required bool isNew,
  bool allTasks = false,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: ContentWidth.phone),
    builder: (_) =>
        TaskSheet(draft: draft, today: today, isNew: isNew, allTasks: allTasks),
  );
  return result ?? false;
}

class TaskSheet extends StatefulWidget {
  const TaskSheet({
    super.key,
    required this.draft,
    required this.today,
    required this.isNew,
    this.allTasks = false,
  });

  final TaskDraft draft;
  final String today;
  final bool isNew;

  /// Only the schedule, for all tasks of the plan at once.
  final bool allTasks;

  @override
  State<TaskSheet> createState() => _TaskSheetState();
}

class _TaskSheetState extends State<TaskSheet> {
  late final TaskDraft _d = widget.draft.copy();
  late final _name = TextEditingController(text: _d.name);

  /// The unit the interval is typed in; a tap on it switches.
  late IntervalUnit _unit = _d.intervalDays == null
      ? IntervalUnit.days
      : IntervalUnit.of(_d.intervalDays!);
  late final _interval = TextEditingController(
    text: _d.intervalDays == null ? '' : '${_d.intervalDays! ~/ _unit.size}',
  );
  bool _tried = false;

  @override
  void dispose() {
    _name.dispose();
    _interval.dispose();
    super.dispose();
  }

  /// The most of [_unit] an interval can be: 365 days, 52 weeks, 12 months.
  int get _maxCount => 365 ~/ _unit.size;

  /// The typed interval in days: null when empty, -1 when it is out of range.
  int? get _days {
    final text = _interval.text.trim();
    if (text.isEmpty) return null;
    final n = int.tryParse(text);
    return n != null && n >= 1 && n <= _maxCount ? n * _unit.size : -1;
  }

  /// Days, weeks, months, days …: the typed number stays.
  void _switchUnit() => setState(() => _unit = _unit.next);

  String? _nameError(AppLocalizations l) =>
      _tried && !widget.allTasks && _name.text.trim().isEmpty
      ? l.cleaningTaskNameMissing
      : null;

  String? _intervalError(AppLocalizations l) =>
      _days == -1 ? l.cleaningIntervalInvalid(_maxCount) : null;

  bool get _noSchedule => _d.weekday == null && _days == null;

  void _save() {
    final l = AppLocalizations.of(context);
    setState(() => _tried = true);
    final noName = !widget.allTasks && _name.text.trim().isEmpty;
    if (noName || _intervalError(l) != null || _noSchedule) {
      return;
    }
    widget.draft
      ..name = _name.text.trim()
      ..small = _d.small
      ..weekday = _d.weekday
      ..intervalDays = _days
      ..included = true;
    Navigator.pop(context, true);
  }

  /// What the two boxes mean together, in one sentence.
  String _summary(AppLocalizations l) {
    final days = _days;
    final weekday = _d.weekday;
    if (weekday == null) {
      return days == null || days < 0
          ? ''
          : l.cleaningScheduleAfterDone(spanText(l, days));
    }
    return scheduleText(
      context,
      weekday: weekday,
      intervalDays: days == null || days < 0 ? null : days,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final summary = _summary(l);
    final missing = _tried && _noSchedule;

    final weekdayBox = _ScheduleBox(
      icon: Icons.calendar_today_outlined,
      title: l.cleaningWeekdayBox,
      active: _d.weekday != null,
      error: missing,
      clearLabel: l.cleaningClearWeekday,
      onClear: () => setState(() => _d.weekday = null),
      child: Wrap(
        spacing: 4,
        runSpacing: 4,
        children: [
          for (var day = 1; day <= 7; day++)
            ChoiceChip(
              label: Text(weekdayShort(context, day)),
              showCheckmark: false,
              visualDensity: VisualDensity.compact,
              selected: _d.weekday == day,
              onSelected: (on) => setState(() => _d.weekday = on ? day : null),
            ),
        ],
      ),
    );
    final intervalBox = _ScheduleBox(
      icon: Icons.autorenew,
      title: l.cleaningIntervalBox,
      active: _days != null && _days! > 0,
      error: missing,
      clearLabel: l.cleaningClearInterval,
      onClear: () => setState(_interval.clear),
      child: TextField(
        controller: _interval,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          isDense: true,
          prefixText: '${l.cleaningIntervalLabel} ',
          suffixIcon: Tooltip(
            message: l.cleaningIntervalUnitHint,
            child: TextButton.icon(
              key: const ValueKey('interval-unit'),
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                visualDensity: VisualDensity.compact,
              ),
              onPressed: _switchUnit,
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.unfold_more, size: 18),
              label: Text(_unit.label(l)),
            ),
          ),
          // Not a number: an empty box must never look filled in.
          hintText: 'X',
          errorText: _intervalError(l),
        ),
      ),
    );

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
              widget.allTasks
                  ? l.cleaningScheduleAllTitle
                  : widget.isNew
                  ? l.cleaningTaskNew
                  : l.cleaningTaskEdit,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            if (widget.allTasks)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  l.cleaningScheduleAllHint,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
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
            LayoutBuilder(
              builder: (context, constraints) => constraints.maxWidth >= 480
                  ? IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(flex: 3, child: weekdayBox),
                          const SizedBox(width: 8),
                          Expanded(flex: 2, child: intervalBox),
                        ],
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        weekdayBox,
                        const SizedBox(height: 8),
                        intervalBox,
                      ],
                    ),
            ),
            const SizedBox(height: 8),
            Text(
              missing ? l.cleaningScheduleMissing : summary,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: missing
                    ? theme.colorScheme.error
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            if (!widget.allTasks)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(smallTaskIcon),
                title: Text(l.cleaningSmallTask),
                subtitle: Text(l.cleaningSmallTaskHint),
                value: _d.small,
                onChanged: (v) => setState(() => _d.small = v),
              ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _save, child: Text(l.done)),
          ],
        ),
      ),
    );
  }
}

/// One of the two schedule parts (weekday, interval): outlined, filled with
/// the primary tint while it is in use.
class _ScheduleBox extends StatelessWidget {
  const _ScheduleBox({
    required this.icon,
    required this.title,
    required this.active,
    required this.error,
    required this.clearLabel,
    required this.onClear,
    required this.child,
  });

  final IconData icon;
  final String title;
  final bool active;
  final bool error;

  /// Shown as a ✕ while the part is in use, to take it out again.
  final String clearLabel;
  final VoidCallback onClear;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: active
            ? scheme.primaryContainer.withValues(alpha: 0.45)
            : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: error
              ? scheme.error
              : active
              ? scheme.primary
              : scheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: active ? scheme.primary : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(child: Text(title, style: theme.textTheme.labelLarge)),
              if (active)
                IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  tooltip: clearLabel,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 28,
                    height: 28,
                  ),
                  onPressed: onClear,
                )
              else
                const SizedBox(height: 28),
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}
