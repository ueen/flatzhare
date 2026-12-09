import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/generated/export.dart';
import '../../../core/router/app_router.dart';
import '../../../core/ui/errors.dart';
import '../../../core/widgets/content_width.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import '../../flat/presentation/add_flatmate_link.dart';
import '../../flat/presentation/away.dart';
import '../../flat/presentation/flat_member_avatar.dart';
import '../../sync/application/sync_controller.dart';
import '../data/cleaning_repository.dart';
import 'cleaning_format.dart';
import 'plan_editor_screen.dart';
import 'tally_card.dart';

/// The Putzplan tab: the cleaning plans (Rotation or Pool), the Strichliste,
/// and who is in the flat. Effort weights and fairness scores never show
/// here; the server uses them to pick who's next.
class CleaningScreen extends ConsumerStatefulWidget {
  const CleaningScreen({super.key});

  @override
  ConsumerState<CleaningScreen> createState() => _CleaningScreenState();
}

enum _TaskAction { done, doneBy, reassign, undo }

class _CleaningScreenState extends ConsumerState<CleaningScreen> {
  /// Members or tasks with a request in flight.
  final _busy = <String>{};

  SessionController get _session =>
      ref.read(sessionControllerProvider.notifier);

  CleaningRepository get _repo => ref.read(cleaningRepositoryProvider);

  Future<void> _run(String id, Future<void> Function() action) async {
    setState(() => _busy.add(id));
    try {
      await action();
    } on Object catch (e) {
      if (ApiException.from(e).kind == ApiErrorKind.unauthorized) {
        await _session.expire(e);
        return;
      }
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy.remove(id));
    }
  }

  Future<void> _refresh() =>
      _run('refresh', () => ref.read(syncControllerProvider).syncAll());

  // ── presence ──────────────────────────────────────────────────────────────

  Future<void> _toggleAway(Member member, {required bool isMe}) async {
    if (member.status == MemberStatus.away) {
      return _run(member.id, () => _session.setPresent(member.id));
    }
    final action = await askAway(context, _session, member: member, isMe: isMe);
    if (action != null) await _run(member.id, action);
  }

  // ── tasks ─────────────────────────────────────────────────────────────────

  Future<void> _complete(CleaningTask task, {String? by}) =>
      _run(task.id, () => _repo.complete(task, memberId: by));

  Future<void> _undo(CleaningTask task) async {
    final id = task.lastCompletionId;
    if (id == null) return;
    await _run(task.id, () => _repo.undo(id));
  }

  Future<void> _assign(CleaningTask task, String memberId) =>
      _run(task.id, () => _repo.assign(task, memberId));

  /// "Did you do it?": me, or one of the others, with the one whose turn it
  /// was highlighted. Then the task is done for whoever was picked.
  Future<void> _doneBy(
    CleaningTask task,
    FlatState flat,
    CleaningNames names,
  ) async {
    final assignee = task.assigneeId;
    final id = await showDialog<String>(
      context: context,
      builder: (context) => _WhoDialog(
        title: AppLocalizations.of(context).cleaningDidYouDoIt,
        meLabel: AppLocalizations.of(context).cleaningYesMe,
        othersLabel: AppLocalizations.of(context).cleaningNoItWas,
        highlightHint: AppLocalizations.of(context).cleaningWasUp,
        meId: flat.meId,
        members: flat.members,
        highlightId: assignee,
        names: names,
      ),
    );
    if (id != null) await _complete(task, by: id == flat.meId ? null : id);
  }

  /// The Done button: straight away for my own (or nobody's) task, else ask
  /// who did it.
  Future<void> _done(CleaningTask task, FlatState flat, CleaningNames names) {
    final assignee = task.assigneeId;
    if (assignee == null || assignee == flat.meId) return _complete(task);
    return _doneBy(task, flat, names);
  }

  /// "Übernehmen": who does it next time, me or someone else at home.
  Future<void> _reassign(
    CleaningTask task,
    FlatState flat,
    CleaningNames names,
  ) async {
    final l = AppLocalizations.of(context);
    final id = await showDialog<String>(
      context: context,
      builder: (context) => _WhoDialog(
        title: l.cleaningWhoDoesIt,
        meLabel: l.cleaningMe,
        othersLabel: l.cleaningOrSomeoneElse,
        highlightHint: l.cleaningHasItNow,
        meId: flat.meId,
        members: [
          for (final m in flat.members)
            if (m.status != MemberStatus.away) m,
        ],
        highlightId: task.assigneeId,
        names: names,
      ),
    );
    if (id != null && id != task.assigneeId) await _assign(task, id);
  }

  Future<void> _taskActions(
    CleaningPlan plan,
    CleaningTask task,
    FlatState flat,
    CleaningOverview o,
  ) async {
    final l = AppLocalizations.of(context);
    final names = CleaningNames(l, flat.meId, o.people);
    final rotation = plan.mode != CleaningMode.pool;
    final doneToday = task.state == TaskState.done;
    final picked = await showModalBottomSheet<(_TaskAction, String?)>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (context) => _TaskActionsSheet(
        task: task,
        today: o.today,
        names: names,
        rotation: rotation,
        doneToday: doneToday,
        meId: flat.meId,
        members: flat.members,
      ),
    );
    if (picked == null || !mounted) return;
    final (action, memberId) = picked;
    switch (action) {
      case _TaskAction.done:
        await _doneBy(task, flat, names);
      case _TaskAction.doneBy:
        await _complete(task, by: memberId == flat.meId ? null : memberId);
      case _TaskAction.reassign:
        await _reassign(task, flat, names);
      case _TaskAction.undo:
        await _undo(task);
    }
  }

  // ── tallies ───────────────────────────────────────────────────────────────

  Future<void> _mark(Tally tally, String memberId) => _run(
    '${tally.id}:$memberId',
    () => _repo.addMark(tally, memberId: memberId),
  );

  Future<void> _unmark(Tally tally, String memberId) => _run(
    '${tally.id}:$memberId',
    () => _repo.removeMark(tally, memberId: memberId),
  );

  // ── build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final flat = ref.watch(sessionControllerProvider).value;
    final overview = ref.watch(cleaningOverviewProvider);
    if (flat == null) return const SizedBox.shrink();
    final o = overview.value;
    final members = [...flat.members]
      ..sort((a, b) {
        if (a.id == flat.meId) return -1;
        if (b.id == flat.meId) return 1;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
    final names = CleaningNames(l, flat.meId, [
      ...?o?.people,
      for (final m in flat.members)
        if (!(o?.people.any((p) => p.id == m.id) ?? false))
          Person(id: m.id, name: m.name, removed: false),
    ]);

    Widget header(String text, {Widget? action}) => Padding(
      padding: EdgeInsets.fromLTRB(16, 20, 8, action == null ? 8 : 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          ?action,
        ],
      ),
    );

    final List<Widget> plans;
    if (o == null) {
      plans = [
        Padding(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: overview.hasError
                ? Text(errorText(l, overview.error!))
                : const CircularProgressIndicator(),
          ),
        ),
      ];
    } else if (o.plans.isEmpty) {
      plans = [
        _SetupCard(
          onSetUp: () =>
              openPlanEditor(context, today: o.today, firstPlan: true),
        ),
      ];
    } else {
      plans = [
        header(
          l.cleaningPlansTitle,
          action: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: l.cleaningHistoryOpen,
                icon: const Icon(Icons.pie_chart_outline),
                onPressed: () => context.push(Routes.cleaningHistory),
              ),
              IconButton(
                tooltip: l.cleaningPlanAdd,
                icon: const Icon(Icons.add),
                onPressed: () => openPlanEditor(context, today: o.today),
              ),
            ],
          ),
        ),
        for (final plan in o.plans)
          _PlanCard(
            plan: plan,
            today: o.today,
            names: names,
            busy: _busy,
            onEdit: () => openPlanEditor(context, today: o.today, plan: plan),
            onDone: (task) => _done(task, flat, names),
            onUndo: _undo,
            onMore: (task) => _taskActions(plan, task, flat, o),
          ),
      ];
    }

    final memberIds = [for (final m in members) m.id];

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ContentWidth(
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            ...plans,
            if (o != null) ...[
              header(
                l.tallyTitle,
                action: IconButton(
                  tooltip: l.tallyNew,
                  icon: const Icon(Icons.add),
                  onPressed: () => showTallySheet(context),
                ),
              ),
              if (o.tallies.isEmpty)
                _TallyEmpty(onAdd: () => showTallySheet(context))
              else
                for (final t in o.tallies)
                  TallyCard(
                    key: ValueKey(t.id),
                    tally: t,
                    names: names,
                    today: o.today,
                    memberIds: memberIds,
                    busy: _busy,
                    onMark: (id) => _mark(t, id),
                    onUnmark: (id) => _unmark(t, id),
                    onEdit: () => showTallySheet(context, tally: t),
                  ),
            ],
            header(l.cleaningWhoIsHome),
            for (final m in members)
              _PresenceTile(
                member: m,
                isMe: m.id == flat.meId,
                busy: _busy.contains(m.id),
                onToggle: () => _toggleAway(m, isMe: m.id == flat.meId),
              ),
            AddFlatmateLink(onAdded: _refresh),
          ],
        ),
      ),
    );
  }
}

/// The first visit: what a plan is, and a button to set one up.
class _SetupCard extends StatelessWidget {
  const _SetupCard({required this.onSetUp});

  final VoidCallback onSetUp;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.cleaning_services_outlined,
              size: 40,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(l.cleaningSetupTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(l.cleaningSetupBody),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onSetUp,
              icon: const Icon(Icons.add),
              label: Text(l.cleaningSetupAction),
            ),
          ],
        ),
      ),
    );
  }
}

class _TallyEmpty extends StatelessWidget {
  const _TallyEmpty({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(Icons.tag, color: theme.colorScheme.outline),
      title: Text(l.tallyEmpty),
      subtitle: Text(l.tallyHelp),
      onTap: onAdd,
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.today,
    required this.names,
    required this.busy,
    required this.onEdit,
    required this.onDone,
    required this.onUndo,
    required this.onMore,
  });

  final CleaningPlan plan;
  final String today;
  final CleaningNames names;
  final Set<String> busy;
  final VoidCallback onEdit;
  final Future<void> Function(CleaningTask) onDone;
  final Future<void> Function(CleaningTask) onUndo;

  /// The long press: the task's other actions.
  final ValueChanged<CleaningTask> onMore;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final pool = plan.mode == CleaningMode.pool;
    final doneCount = plan.tasks.where((t) => t.state == TaskState.done).length;
    // In the plan's own order: ticking a task never moves it.
    final tasks = plan.tasks;

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 4, 0),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(plan.name, style: theme.textTheme.titleMedium),
                      Text(
                        pool
                            ? '${modeText(l, plan.mode)}, '
                                  '${l.cleaningRoundProgress(doneCount, plan.tasks.length)}'
                            : modeText(l, plan.mode),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.outline,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l.cleaningPlanEdit,
                  icon: const Icon(Icons.tune),
                  onPressed: onEdit,
                ),
              ],
            ),
          ),
          if (pool)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: plan.tasks.isEmpty ? 0 : doneCount / plan.tasks.length,
                  minHeight: 6,
                ),
              ),
            ),
          for (final t in tasks)
            if (pool)
              _PoolTaskTile(
                key: ValueKey(t.id),
                task: t,
                today: today,
                names: names,
                busy: busy.contains(t.id),
                onToggle: () =>
                    t.state == TaskState.done ? onUndo(t) : onDone(t),
                onMore: () => onMore(t),
              )
            else
              _RotationTaskTile(
                key: ValueKey(t.id),
                task: t,
                today: today,
                names: names,
                busy: busy.contains(t.id),
                onToggle: () =>
                    t.state == TaskState.done ? onUndo(t) : onDone(t),
                onMore: () => onMore(t),
              ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

/// A round avatar with the first letter of [name].
/// "Overdue by 2 days" in red, other due texts muted.
/// The due date in a task's subtitle. After a name ("Jonas, due today") the
/// first letter is lowercased; the due strings start with a plain word in
/// both languages.
TextSpan _dueSpan(
  BuildContext context,
  String today,
  CleaningTask task, {
  bool afterName = false,
}) {
  final scheme = Theme.of(context).colorScheme;
  final overdue = task.state == TaskState.overdue;
  final text = dueText(context, today, task.dueOn);
  return TextSpan(
    text: afterName && text.isNotEmpty
        ? text[0].toLowerCase() + text.substring(1)
        : text,
    style: overdue
        ? TextStyle(color: scheme.error, fontWeight: FontWeight.w600)
        : null,
  );
}

class _RotationTaskTile extends StatelessWidget {
  const _RotationTaskTile({
    super.key,
    required this.task,
    required this.today,
    required this.names,
    required this.busy,
    required this.onToggle,
    required this.onMore,
  });

  final CleaningTask task;
  final String today;
  final CleaningNames names;
  final bool busy;

  /// Done, or (when it was done today) undo. A tap on the row does the same.
  final VoidCallback onToggle;

  /// A long press: the other actions.
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final assignee = task.assigneeId;
    final mine = assignee == names.meId;
    final overdue = task.state == TaskState.overdue;
    final upcoming = task.state == TaskState.upcoming;
    // Done today: it stays ticked until tomorrow.
    final done = task.state == TaskState.done;
    final by = task.lastDoneBy;
    final on = task.lastDoneOn;
    final muted = TextStyle(color: scheme.outline);
    return ListTile(
      onTap: busy || (done && task.lastCompletionId == null) ? null : onToggle,
      onLongPress: busy ? null : onMore,
      leading: Badge(
        isLabelVisible: overdue,
        backgroundColor: scheme.error,
        smallSize: 12,
        child: assignee == null
            ? CircleAvatar(
                backgroundColor: scheme.surfaceContainerHighest,
                child: Icon(Icons.person_off_outlined, color: scheme.outline),
              )
            : FlatMemberAvatar(id: assignee, name: names.of(assignee)),
      ),
      title: Text(
        task.name,
        style: done
            ? muted.copyWith(decoration: TextDecoration.lineThrough)
            : null,
      ),
      subtitle: done && by != null && on != null
          ? Text(
              l.cleaningDoneBy(
                names.short(by),
                pastDayText(context, today, on),
              ),
              style: muted,
            )
          : Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: assignee == null
                        ? l.cleaningNobodyHome
                        : names.short(assignee),
                    style: mine
                        ? const TextStyle(fontWeight: FontWeight.w600)
                        : null,
                  ),
                  const TextSpan(text: ', '),
                  _dueSpan(context, today, task, afterName: true),
                ],
              ),
            ),
      trailing: busy
          ? const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : done
          ? IconButton(
              tooltip: l.cleaningUndoDone,
              icon: Icon(Icons.check_circle, color: scheme.primary),
              onPressed: task.lastCompletionId == null ? null : onToggle,
            )
          : upcoming
          ? IconButton(
              tooltip: l.cleaningMarkDone,
              icon: const Icon(Icons.check_circle_outline),
              onPressed: onToggle,
            )
          : FilledButton.tonal(
              onPressed: onToggle,
              style: FilledButton.styleFrom(
                minimumSize: const Size(72, 40),
                backgroundColor: overdue ? scheme.errorContainer : null,
                foregroundColor: overdue ? scheme.onErrorContainer : null,
              ),
              child: Text(l.cleaningDone),
            ),
    );
  }
}

class _PoolTaskTile extends StatelessWidget {
  const _PoolTaskTile({
    super.key,
    required this.task,
    required this.today,
    required this.names,
    required this.busy,
    required this.onToggle,
    required this.onMore,
  });

  final CleaningTask task;
  final String today;
  final CleaningNames names;
  final bool busy;

  /// Tick or untick; a tap on the row does the same.
  final VoidCallback onToggle;

  /// A long press: done by someone else, or undo.
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final done = task.state == TaskState.done;
    final by = task.lastDoneBy;
    final on = task.lastDoneOn;
    return ListTile(
      onTap: busy || (done && task.lastCompletionId == null) ? null : onToggle,
      onLongPress: busy ? null : onMore,
      leading: busy
          ? const SizedBox.square(
              dimension: 40,
              child: Padding(
                padding: EdgeInsets.all(10),
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          : Checkbox(
              value: done,
              onChanged: done && task.lastCompletionId == null
                  ? null
                  : (_) => onToggle(),
            ),
      title: Text(
        task.name,
        style: done
            ? TextStyle(
                color: scheme.outline,
                decoration: TextDecoration.lineThrough,
              )
            : null,
      ),
      subtitle: done && by != null && on != null
          ? Text(
              l.cleaningDoneBy(
                names.short(by),
                pastDayText(context, today, on),
              ),
              style: TextStyle(color: scheme.outline),
            )
          : Text.rich(_dueSpan(context, today, task)),
    );
  }
}

class _TaskActionsSheet extends StatelessWidget {
  const _TaskActionsSheet({
    required this.task,
    required this.today,
    required this.names,
    required this.rotation,
    required this.doneToday,
    required this.meId,
    required this.members,
  });

  final CleaningTask task;
  final String today;
  final CleaningNames names;
  final bool rotation;
  final bool doneToday;
  final String meId;
  final List<Member> members;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final by = task.lastDoneBy;
    final on = task.lastDoneOn;
    final last = by != null && on != null
        ? l.cleaningLastDone(names.short(by), pastDayText(context, today, on))
        : l.cleaningNeverDone;
    final schedule = scheduleText(
      context,
      weekday: task.weekday,
      intervalDays: task.intervalDays,
    );
    void pick(_TaskAction a, [String? memberId]) =>
        Navigator.pop<(_TaskAction, String?)>(context, (a, memberId));
    // Me first, then the others by name.
    final people = [...members]
      ..sort((a, b) {
        if (a.id == meId) return -1;
        if (b.id == meId) return 1;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(task.name, style: theme.textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  '$schedule, $last',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
              ],
            ),
          ),
          if (!doneToday && !rotation) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 4),
              child: Text(
                l.cleaningDoneByWho,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            for (final m in people)
              ListTile(
                leading: FlatMemberAvatar(id: m.id, name: m.name, size: 32),
                title: Text(
                  m.id == meId ? '${m.name} (${l.memberYou})' : m.name,
                ),
                onTap: () => pick(_TaskAction.doneBy, m.id),
              ),
          ],
          if (!doneToday && rotation)
            ListTile(
              leading: const Icon(Icons.check_circle_outline),
              title: Text(l.cleaningDone),
              onTap: () => pick(_TaskAction.done),
            ),
          if (rotation)
            ListTile(
              leading: const Icon(Icons.swap_horiz),
              title: Text(l.cleaningTakeOver),
              onTap: () => pick(_TaskAction.reassign),
            ),
          // Only for a slip of the finger: today's tick can be taken back.
          if (task.lastCompletionId != null && on == today)
            ListTile(
              leading: const Icon(Icons.undo),
              title: Text(l.cleaningUndoDone),
              subtitle: Text(last),
              onTap: () => pick(_TaskAction.undo),
            ),
        ],
      ),
    );
  }
}

/// Picks a member: a big button for me, then the others, the one whose turn
/// it is highlighted.
class _WhoDialog extends StatelessWidget {
  const _WhoDialog({
    required this.title,
    required this.meLabel,
    required this.othersLabel,
    required this.highlightHint,
    required this.meId,
    required this.members,
    required this.highlightId,
    required this.names,
  });

  final String title;
  final String meLabel;
  final String othersLabel;
  final String highlightHint;
  final String meId;
  final List<Member> members;
  final String? highlightId;
  final CleaningNames names;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final others =
        [
          for (final m in members)
            if (m.id != meId) m,
        ]..sort((a, b) {
          if (a.id == highlightId) return -1;
          if (b.id == highlightId) return 1;
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });
    final meHighlighted = highlightId == meId;
    return AlertDialog(
      title: Text(title),
      contentPadding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
              onPressed: () => Navigator.pop(context, meId),
              icon: const Icon(Icons.check),
              label: Text(
                meHighlighted ? '$meLabel ($highlightHint)' : meLabel,
              ),
            ),
            if (others.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 16, 8, 4),
                child: Text(
                  othersLabel,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              for (final m in others)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    tileColor: m.id == highlightId
                        ? scheme.secondaryContainer
                        : null,
                    leading: FlatMemberAvatar(id: m.id, name: m.name, size: 32),
                    title: Text(m.name),
                    subtitle: m.id == highlightId ? Text(highlightHint) : null,
                    onTap: () => Navigator.pop(context, m.id),
                  ),
                ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
      ],
    );
  }
}

class _PresenceTile extends StatelessWidget {
  const _PresenceTile({
    required this.member,
    required this.isMe,
    required this.busy,
    required this.onToggle,
  });

  final Member member;
  final bool isMe;
  final bool busy;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final away = member.status == MemberStatus.away;
    return SwitchListTile(
      secondary: away
          ? const CircleAvatar(child: Icon(Icons.luggage_outlined, size: 20))
          : FlatMemberAvatar(id: member.id, name: member.name),
      title: Text(isMe ? '${member.name} (${l.memberYou})' : member.name),
      subtitle: Text(away ? awayLabel(context, member) : l.cleaningPresent),
      // On = in the flat and in the rotation.
      value: !away,
      onChanged: busy ? null : (_) => onToggle(),
    );
  }
}
