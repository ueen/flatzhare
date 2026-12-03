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
    this.small = false,
    this.weekday,
    this.intervalDays = 7,
    this.nextDue,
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

  /// A new due date picked in the sheet; null keeps it (or today when new).
  String? nextDue;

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
    nextDue: nextDue,
    dueOn: dueOn,
    included: included,
  );

  CleaningTaskInput toInput() => CleaningTaskInput(
    id: id,
    name: name.trim(),
    small: small,
    weekday: weekday,
    intervalDays: intervalDays,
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
  late final _interval = TextEditingController(
    text: _d.intervalDays == null ? '' : '${_d.intervalDays}',
  );
  bool _tried = false;

  @override
  void dispose() {
    _name.dispose();
    _interval.dispose();
    super.dispose();
  }

  /// The typed interval: null when empty, -1 when it isn't 1 … 365.
  int? get _days {
    final text = _interval.text.trim();
    if (text.isEmpty) return null;
    final n = int.tryParse(text);
    return n != null && n >= 1 && n <= 365 ? n : -1;
  }

  String? _nameError(AppLocalizations l) =>
      _tried && _name.text.trim().isEmpty ? l.cleaningTaskNameMissing : null;

  String? _intervalError(AppLocalizations l) =>
      _days == -1 ? l.cleaningIntervalInvalid : null;

  bool get _noSchedule => _d.weekday == null && _days == null;

  void _save() {
    final l = AppLocalizations.of(context);
    setState(() => _tried = true);
    if (_name.text.trim().isEmpty || _intervalError(l) != null || _noSchedule) {
      return;
    }
    widget.draft
      ..name = _name.text.trim()
      ..small = _d.small
      ..weekday = _d.weekday
      ..intervalDays = _days
      ..nextDue = _d.nextDue
      ..included = true;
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

  /// What the two boxes mean together, in one sentence.
  String _summary(AppLocalizations l) {
    final days = _days;
    final weekday = _d.weekday;
    if (weekday == null) {
      return days == null || days < 0 ? '' : l.cleaningScheduleAfterDone(days);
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
    final next = _d.nextDue ?? (widget.isNew ? widget.today : _d.dueOn);
    final summary = _summary(l);
    final missing = _tried && _noSchedule;

    final weekdayBox = _ScheduleBox(
      icon: Icons.calendar_today_outlined,
      title: l.cleaningWeekdayBox,
      active: _d.weekday != null,
      error: missing,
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
      child: TextField(
        controller: _interval,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          isDense: true,
          prefixText: '${l.cleaningIntervalLabel} ',
          suffixText: l.cleaningIntervalSuffix,
          hintText: '7',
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
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.compress),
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
    required this.child,
  });

  final IconData icon;
  final String title;
  final bool active;
  final bool error;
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
              Text(title, style: theme.textTheme.labelLarge),
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}
