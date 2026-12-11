import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/content_width.dart';
import '../../../l10n/app_localizations.dart';
import '../application/flat_info_controller.dart';
import '../domain/flat_info.dart';

/// Adds a note, or edits [entry]. Returns `true` when the user tapped
/// delete; the screen asks before deleting.
Future<bool> showInfoSheet(BuildContext context, {InfoEntry? entry}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: ContentWidth.phone),
      builder: (_) => InfoSheet(entry: entry),
    ) ??
    false;

/// One text field: the first line is the title, the rest the note.
class InfoSheet extends ConsumerStatefulWidget {
  const InfoSheet({super.key, this.entry});

  final InfoEntry? entry;

  @override
  ConsumerState<InfoSheet> createState() => _InfoSheetState();
}

class _InfoSheetState extends ConsumerState<InfoSheet> {
  // Older entries (separate title, Wi-Fi fields) open as one text.
  late final _text = TextEditingController(text: widget.entry?.content);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  bool get _canSave => _text.text.trim().isNotEmpty;

  Future<void> _save() async {
    if (!_canSave) return;
    final entry = InfoEntry(
      id: widget.entry?.id ?? newInfoId(),
      text: _text.text.trim(),
      updatedAt: 0,
    );
    await ref.read(flatInfoProvider.notifier).save(entry);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);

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
              autofocus: widget.entry == null,
              minLines: 5,
              maxLines: 14,
              maxLength: 2000,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l.infoNoteLabel,
                alignLabelWithHint: true,
                helperText: l.infoNoteHint,
                helperMaxLines: 3,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Spacer(),
                if (widget.entry != null) ...[
                  IconButton(
                    tooltip: l.delete,
                    icon: const Icon(Icons.delete_outline),
                    color: theme.colorScheme.error,
                    onPressed: () => Navigator.pop(context, true),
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
                    onPressed: _canSave ? _save : null,
                    child: Text(l.save),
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
