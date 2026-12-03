import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/generated/export.dart';
import '../../../core/ui/errors.dart';
import '../../../core/ui/message_view.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import '../../sync/application/sync_controller.dart';
import '../data/todo_repository.dart';
import '../domain/todo_order.dart';
import 'priority_icon.dart';
import 'todo_sheet.dart';

/// Tab 1: the flat's shared to-do list, for everyone. Priority first, then
/// newest; an old item comes back to the top every week since it was added,
/// unless someone moved it by hand (long-press and drag). Ticked-off items
/// stay visible (greyed out, below a divider) so all see they're done, until
/// the server clears them after a few days.
class TodosScreen extends ConsumerStatefulWidget {
  const TodosScreen({super.key});

  @override
  ConsumerState<TodosScreen> createState() => _TodosScreenState();
}

class _TodosScreenState extends ConsumerState<TodosScreen> {
  /// Swiped away and waiting for the cache to catch up (a Dismissible must
  /// leave the tree at once).
  final _dismissed = <String>{};

  /// Dropped here by hand and not yet back from the cache, so the row doesn't
  /// jump back for a frame.
  final _moved = <String, DateTime>{};

  TodoRepository get _repo => ref.read(todoRepositoryProvider);

  Future<void> _act(Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (e) {
      if (ApiException.from(e).kind == ApiErrorKind.unauthorized) {
        await ref.read(sessionControllerProvider.notifier).expire();
        return;
      }
      if (mounted) showError(context, e);
    }
  }

  Future<void> _refresh() =>
      _act(() => ref.read(syncControllerProvider).syncAll());

  void _toggleDone(Todo todo, String meId) => _act(
    () => _repo.update(
      todo,
      todo.doneAt == null
          ? todo.copyWith(doneAt: DateTime.now().toUtc(), doneBy: meId)
          : todo.copyWith(doneAt: null, doneBy: null),
    ),
  );

  void _togglePriority(Todo todo) =>
      _act(() => _repo.update(todo, todo.copyWith(priority: !todo.priority)));

  void _delete(Todo todo) {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _dismissed.add(todo.id));
    _act(() async {
      try {
        await _repo.delete(todo);
      } on Object {
        if (mounted) setState(() => _dismissed.remove(todo.id));
        rethrow;
      }
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l.todoDeleted),
            action: SnackBarAction(
              label: l.undo,
              onPressed: () => _act(() => _repo.restore(todo)),
            ),
          ),
        );
    });
  }

  Future<void> _openSheet([Todo? todo]) async {
    final delete = await showTodoSheet(context, todo: todo);
    if (delete && todo != null && mounted) _delete(todo);
  }

  /// [newIndex] as [SliverReorderableList] reports it (before removal). Items
  /// only move within their group: priority stays on top.
  void _reorder(List<Todo> open, int oldIndex, int newIndex, DateTime now) {
    var target = newIndex > oldIndex ? newIndex - 1 : newIndex;
    final todo = open[oldIndex];
    final priorities = open.where((t) => t.priority).length;
    final lo = todo.priority ? 0 : priorities;
    final hi = todo.priority ? priorities - 1 : open.length - 1;
    if (target < lo || target > hi) {
      target = target.clamp(lo, hi);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).todoMoveOnlyInGroup),
          ),
        );
    }
    final group = open.sublist(lo, hi + 1);
    final sortAt = TodoSections.sortAtForMove(
      group,
      oldIndex - lo,
      target - lo,
      now,
    );
    if (sortAt == null) return;
    setState(() => _moved[todo.id] = sortAt);
    _act(() async {
      try {
        await _repo.move(todo, sortAt);
      } finally {
        if (mounted) setState(() => _moved.remove(todo.id));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final flat = ref.watch(sessionControllerProvider).value;
    final list = ref.watch(todoListProvider);
    if (flat == null) return const SizedBox.shrink();

    final cached = list.value;
    final now = DateTime.now();
    final Widget body;
    if (cached == null) {
      body = list.hasError
          ? MessageView(
              icon: Icons.cloud_off_outlined,
              title: errorText(l, list.error!),
            )
          : const Center(child: CircularProgressIndicator());
    } else {
      final sections = TodoSections.of([
        for (final t in cached.items)
          if (!_dismissed.contains(t.id))
            _moved.containsKey(t.id) ? t.copyWith(sortAt: _moved[t.id]) : t,
      ], now: now);
      body = sections.isEmpty
          ? MessageView(
              icon: Icons.checklist,
              title: l.todosEmptyTitle,
              body: l.todosEmptyBody,
            )
          : _buildList(context, flat, sections, cached.doneRetentionDays, now);
    }

    return Scaffold(
      body: RefreshIndicator(onRefresh: _refresh, child: body),
      floatingActionButton: FloatingActionButton(
        // The tabs stay alive side by side; default hero tags would clash
        // whenever a route is pushed on top.
        heroTag: null,
        tooltip: l.todoNew,
        onPressed: _openSheet,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    FlatState flat,
    TodoSections sections,
    int retentionDays,
    DateTime now,
  ) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget tile(Todo todo) => _TodoTile(
      key: ValueKey(todo.id),
      todo: todo,
      flat: flat,
      now: now,
      onToggleDone: () => _toggleDone(todo, flat.meId),
      onTogglePriority: () => _togglePriority(todo),
      onTap: () => _openSheet(todo),
      onDelete: () => _delete(todo),
    );
    final open = sections.open;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Mobile-first: phone-width column, but the whole width scrolls.
        final side = math.max(0.0, (constraints.maxWidth - 560) / 2);
        return CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(side, 8, side, 0),
              sliver: SliverReorderableList(
                itemCount: open.length,
                onReorder: (from, to) => _reorder(open, from, to, now),
                proxyDecorator: (child, _, animation) => AnimatedBuilder(
                  animation: animation,
                  builder: (context, child) => Material(
                    elevation: 6 * Curves.easeOut.transform(animation.value),
                    color: theme.colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(12),
                    clipBehavior: Clip.antiAlias,
                    child: child,
                  ),
                  child: child,
                ),
                itemBuilder: (context, i) =>
                    ReorderableDelayedDragStartListener(
                      key: ValueKey(open[i].id),
                      index: i,
                      child: Semantics(
                        onLongPressHint: l.todoReorderHint,
                        child: tile(open[i]),
                      ),
                    ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(side, 0, side, 96),
              sliver: SliverList.list(
                children: [
                  if (sections.done.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                      child: Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              l.todosDoneHint(retentionDays),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.outline,
                              ),
                            ),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),
                    ),
                    for (final todo in sections.done) tile(todo),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TodoTile extends StatelessWidget {
  const _TodoTile({
    super.key,
    required this.todo,
    required this.flat,
    required this.now,
    required this.onToggleDone,
    required this.onTogglePriority,
    required this.onTap,
    required this.onDelete,
  });

  final Todo todo;
  final FlatState flat;
  final DateTime now;
  final VoidCallback onToggleDone;
  final VoidCallback onTogglePriority;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  String? _name(String? id) {
    for (final m in flat.members) {
      if (m.id == id) return m.name;
    }
    return null;
  }

  String? _meta(AppLocalizations l) {
    final me = flat.meId;
    if (todo.doneAt != null) {
      if (todo.doneBy == me) return l.todoMetaDoneByMe;
      final by = _name(todo.doneBy);
      return by == null ? null : l.todoMetaDoneBy(by);
    }
    final age = l.todoAge(TodoSections.daysSinceAdded(todo, now));
    final creator = todo.createdBy == me
        ? l.todoMetaAddedByMe
        : switch (_name(todo.createdBy)) {
            final String name => l.todoMetaAddedBy(name),
            null => null,
          };
    return creator == null
        ? l.todoMetaAddedAge(age)
        : l.todoMetaWithAge(creator, age);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final done = todo.doneAt != null;
    final meta = _meta(l);

    return Dismissible(
      key: ValueKey('dismiss-${todo.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        color: scheme.errorContainer,
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
      ),
      // Done: greyed out, but still there so everyone sees it's been done.
      child: Opacity(
        opacity: done ? 0.55 : 1,
        child: ListTile(
          onTap: onTap,
          leading: Checkbox(value: done, onChanged: (_) => onToggleDone()),
          title: Text(
            todo.text,
            style: done
                ? TextStyle(
                    decoration: TextDecoration.lineThrough,
                    color: scheme.onSurfaceVariant,
                  )
                : null,
          ),
          subtitle: meta == null ? null : Text(meta),
          trailing: done
              ? null
              : IconButton(
                  tooltip: todo.priority
                      ? l.todoUnmarkPriority
                      : l.todoMarkPriority,
                  onPressed: onTogglePriority,
                  icon: PriorityIcon(on: todo.priority),
                ),
        ),
      ),
    );
  }
}
