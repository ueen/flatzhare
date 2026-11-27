import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/ui/errors.dart';
import '../../../l10n/app_localizations.dart';
import '../data/todo_repository.dart';

/// Adds a to-do, or edits [todo]. Saves itself; returns `true` when the user
/// asked to delete [todo] (the list handles that, with undo).
Future<bool> showTodoSheet(
  BuildContext context, {
  required FlatState flat,
  Todo? todo,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => TodoSheet(flat: flat, todo: todo),
  );
  return result ?? false;
}

class TodoSheet extends ConsumerStatefulWidget {
  const TodoSheet({super.key, required this.flat, this.todo});

  final FlatState flat;
  final Todo? todo;

  @override
  ConsumerState<TodoSheet> createState() => _TodoSheetState();
}

class _TodoSheetState extends ConsumerState<TodoSheet> {
  late final _text = TextEditingController(text: widget.todo?.text);
  late bool _priority = widget.todo?.priority ?? false;
  late String? _assigneeId = widget.todo?.assigneeId;
  bool _busy = false;
  Object? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final text = _text.text.trim();
    if (text.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final repo = ref.read(todoRepositoryProvider);
    try {
      final todo = widget.todo;
      if (todo == null) {
        await repo.add(
          text: text,
          priority: _priority,
          assigneeId: _assigneeId,
        );
      } else {
        await repo.update(
          todo,
          todo.copyWith(
            text: text,
            priority: _priority,
            assigneeId: _assigneeId,
          ),
        );
      }
      if (mounted) Navigator.pop(context, false);
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final editing = widget.todo != null;
    final meId = widget.flat.meId;
    final error = _error;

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
              editing ? l.todoEdit : l.todoNew,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _text,
              autofocus: !editing,
              maxLength: 500,
              minLines: 1,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(labelText: l.todoTextLabel),
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilterChip(
                avatar: Icon(_priority ? Icons.flag : Icons.outlined_flag),
                label: Text(l.todoPriority),
                selected: _priority,
                showCheckmark: false,
                onSelected: (v) => setState(() => _priority = v),
              ),
            ),
            const SizedBox(height: 16),
            Text(l.todoFor, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: Text(l.todoForAnyone),
                  selected: _assigneeId == null,
                  onSelected: (_) => setState(() => _assigneeId = null),
                ),
                for (final m in widget.flat.members)
                  ChoiceChip(
                    label: Text(
                      m.id == meId ? '${m.name} (${l.memberYou})' : m.name,
                    ),
                    selected: _assigneeId == m.id,
                    onSelected: (_) => setState(() => _assigneeId = m.id),
                  ),
              ],
            ),
            if (error != null) ...[
              const SizedBox(height: 16),
              Text(
                errorText(l, error),
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                if (editing)
                  TextButton.icon(
                    onPressed: _busy
                        ? null
                        : () => Navigator.pop(context, true),
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                    ),
                    icon: const Icon(Icons.delete_outline),
                    label: Text(l.todoDelete),
                  ),
                const Spacer(),
                ListenableBuilder(
                  listenable: _text,
                  builder: (context, _) => FilledButton(
                    onPressed: _busy || _text.text.trim().isEmpty
                        ? null
                        : _save,
                    child: _busy
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(editing ? l.save : l.todoAdd),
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
