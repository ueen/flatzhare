import '../../../core/api/generated/export.dart';
import '../../../l10n/app_localizations.dart';

/// Compares [items] with the important to-dos this device saw before
/// ([seen], their ids; null on the first check, which only remembers).
/// New are open priority to-dos someone else added, oldest first.
({List<Todo> fresh, List<String> seen}) checkPriorityTodos(
  List<Todo> items,
  List<String>? seen,
  String meId,
) {
  final open = [
    for (final t in items)
      if (t.priority && t.doneAt == null) t,
  ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  final known = seen?.toSet();
  return (
    fresh: [
      if (known != null)
        for (final t in open)
          if (t.createdBy != meId && !known.contains(t.id)) t,
    ],
    seen: [for (final t in open) t.id],
  );
}

/// One notification for all new important to-dos.
({String title, String body}) todoAlertText(
  AppLocalizations l,
  List<Todo> fresh,
) => (
  title: l.notifyTodoTitle(fresh.length),
  body: fresh.map((t) => t.text).join(', '),
);
