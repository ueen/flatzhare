import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/ui/errors.dart';
import '../../../core/widgets/content_width.dart';
import '../../../l10n/app_localizations.dart';
import '../data/todo_repository.dart';
import 'priority_icon.dart';

/// Adds a to-do, or edits [todo]: the text, the priority toggle and Save.
/// When editing there is also a delete button (swiping is hard to find on a
/// desktop). The sheet doesn't delete itself; it returns `true` so the list
/// deletes with the usual undo snackbar.
Future<bool> showTodoSheet(BuildContext context, {Todo? todo}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: ContentWidth.phone),
      builder: (_) => TodoSheet(todo: todo),
    ) ??
    false;

class TodoSheet extends ConsumerStatefulWidget {
  const TodoSheet({super.key, this.todo});

  final Todo? todo;

  @override
  ConsumerState<TodoSheet> createState() => _TodoSheetState();
}

class _TodoSheetState extends ConsumerState<TodoSheet> {
  late final _text = TextEditingController(text: widget.todo?.text);
  late bool _priority = widget.todo?.priority ?? false;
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
        await repo.add(text: text, priority: _priority);
      } else {
        await repo.update(todo, todo.copyWith(text: text, priority: _priority));
      }
      if (mounted) Navigator.pop(context);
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
            TextField(
              controller: _text,
              autofocus: widget.todo == null,
              maxLength: 500,
              minLines: 1,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(labelText: l.todoTextLabel),
              onSubmitted: (_) => _save(),
            ),
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(
                errorText(l, error),
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                FilterChip(
                  avatar: PriorityIcon(on: _priority),
                  label: Text(l.todoPriority),
                  selected: _priority,
                  showCheckmark: false,
                  onSelected: (v) => setState(() => _priority = v),
                ),
                const Spacer(),
                if (widget.todo != null) ...[
                  IconButton(
                    tooltip: l.delete,
                    icon: const Icon(Icons.delete_outline),
                    color: theme.colorScheme.error,
                    onPressed: _busy
                        ? null
                        : () => Navigator.pop(context, true),
                  ),
                  const SizedBox(width: 8),
                ],
                ListenableBuilder(
                  listenable: _text,
                  builder: (context, _) => FilledButton(
                    // The theme makes buttons full-width; not inside a Row.
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(112, 48),
                    ),
                    onPressed: _busy || _text.text.trim().isEmpty
                        ? null
                        : _save,
                    child: _busy
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l.save),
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
