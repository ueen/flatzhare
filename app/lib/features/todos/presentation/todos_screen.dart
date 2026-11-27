import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/generated/export.dart';
import '../../../core/ui/errors.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import '../../sync/application/sync_controller.dart';
import '../data/todo_repository.dart';
import '../domain/todo_order.dart';
import 'todo_sheet.dart';

/// Tab 1: the flat's shared to-do list. Priority first, then newest; ticked-off
/// items fold into a "Done" section until the server clears them.
class TodosScreen extends ConsumerStatefulWidget {
  const TodosScreen({super.key});

  @override
  ConsumerState<TodosScreen> createState() => _TodosScreenState();
}

class _TodosScreenState extends ConsumerState<TodosScreen> {
  /// Swiped away and waiting for the cache to catch up (a Dismissible must
  /// leave the tree at once).
  final _dismissed = <String>{};
  bool _showDone = false;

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

  Future<void> _openSheet(FlatState flat, [Todo? todo]) async {
    final delete = await showTodoSheet(context, flat: flat, todo: todo);
    if (delete && todo != null && mounted) _delete(todo);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final flat = ref.watch(sessionControllerProvider).value;
    final list = ref.watch(todoListProvider);
    if (flat == null) return const SizedBox.shrink();

    final cached = list.value;
    final Widget body;
    if (cached == null) {
      body = list.hasError
          ? _Message(
              icon: Icons.cloud_off_outlined,
              title: errorText(l, list.error!),
            )
          : const Center(child: CircularProgressIndicator());
    } else {
      final sections = TodoSections.of(
        cached.items.where((t) => !_dismissed.contains(t.id)),
      );
      body = sections.isEmpty
          ? _Message(
              icon: Icons.checklist,
              title: l.todosEmptyTitle,
              body: l.todosEmptyBody,
            )
          : _buildList(context, flat, sections, cached.doneRetentionDays);
    }

    return Scaffold(
      body: RefreshIndicator(onRefresh: _refresh, child: body),
      floatingActionButton: FloatingActionButton(
        tooltip: l.todoNew,
        onPressed: () => _openSheet(flat),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    FlatState flat,
    TodoSections sections,
    int retentionDays,
  ) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget tile(Todo todo) => _TodoTile(
      key: ValueKey(todo.id),
      todo: todo,
      flat: flat,
      onToggleDone: () => _toggleDone(todo, flat.meId),
      onTogglePriority: () => _togglePriority(todo),
      onTap: () => _openSheet(flat, todo),
      onDelete: () => _delete(todo),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // Mobile-first: phone-width column, but the whole width scrolls.
        final side = math.max(0.0, (constraints.maxWidth - 560) / 2);
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(side, 8, side, 96),
          children: [
            for (final todo in sections.open) tile(todo),
            if (sections.done.isNotEmpty) ...[
              if (sections.open.isNotEmpty) const Divider(height: 24),
              ListTile(
                title: Text(
                  l.todosDone(sections.done.length),
                  style: theme.textTheme.titleSmall,
                ),
                trailing: Icon(
                  _showDone ? Icons.expand_less : Icons.expand_more,
                ),
                onTap: () => setState(() => _showDone = !_showDone),
              ),
              if (_showDone) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    l.todosDoneHint(retentionDays),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                for (final todo in sections.done) tile(todo),
              ],
            ],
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
    required this.onToggleDone,
    required this.onTogglePriority,
    required this.onTap,
    required this.onDelete,
  });

  final Todo todo;
  final FlatState flat;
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
    final assignee = _name(todo.assigneeId);
    final creator = _name(todo.createdBy);
    return [
      if (todo.assigneeId == me)
        l.todoMetaForMe
      else if (assignee != null)
        l.todoMetaFor(assignee),
      if (todo.createdBy == me)
        l.todoMetaAddedByMe
      else if (creator != null)
        l.todoMetaAddedBy(creator),
    ].join(' · ').nullIfEmpty;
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
                icon: todo.priority
                    ? Icon(Icons.flag, color: scheme.error)
                    : Icon(Icons.outlined_flag, color: scheme.outline),
              ),
      ),
    );
  }
}

/// Empty and error states; scrollable so pull-to-refresh still works.
class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.title, this.body});

  final IconData icon;
  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 56, color: theme.colorScheme.outline),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                  if (body case final body?) ...[
                    const SizedBox(height: 8),
                    Text(
                      body,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

extension on String {
  String? get nullIfEmpty => isEmpty ? null : this;
}
