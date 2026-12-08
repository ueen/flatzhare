import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/ui/errors.dart';
import '../../../l10n/app_localizations.dart';
import '../application/session_controller.dart';
import '../domain/member_names.dart';

/// "+ Add flatmate" under a list of members. A tap opens one name field in
/// place; Enter or the check adds the flatmate and closes it again.
class AddFlatmateLink extends ConsumerStatefulWidget {
  const AddFlatmateLink({super.key, this.onAdded});

  /// Called after the flatmate was added, e.g. to reload a screen.
  final VoidCallback? onAdded;

  @override
  ConsumerState<AddFlatmateLink> createState() => _AddFlatmateLinkState();
}

class _AddFlatmateLinkState extends ConsumerState<AddFlatmateLink> {
  final _name = TextEditingController();
  bool _open = false;
  bool _busy = false;

  /// Shown under the field, e.g. when the name is taken.
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _close() => setState(() {
    _open = false;
    _error = null;
    _name.clear();
  });

  Future<void> _add() async {
    final name = _name.text.trim();
    if (name.isEmpty) return _close();
    final l = AppLocalizations.of(context);
    final members = ref.read(sessionControllerProvider).value?.members ?? [];
    if (nameTaken(members.map((m) => m.name), name)) {
      return setState(() => _error = l.nameTaken(name));
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(sessionControllerProvider.notifier).addMember(name);
      if (!mounted) return;
      _close();
      widget.onAdded?.call();
    } on Object catch (e) {
      if (!mounted) return;
      // Someone added the same name on another phone meanwhile.
      if (ApiException.from(e).isNameTaken) {
        setState(() => _error = l.nameTaken(name));
      } else {
        showError(context, e);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (!_open) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: TextButton.icon(
            icon: const Icon(Icons.add),
            label: Text(l.addFlatmate),
            onPressed: () => setState(() => _open = true),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextField(
              controller: _name,
              autofocus: true,
              enabled: !_busy,
              maxLength: 40,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                hintText: l.flatmatesHint,
                counterText: '',
                isDense: true,
                errorText: _error,
                errorMaxLines: 3,
              ),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              onSubmitted: (_) => _add(),
            ),
          ),
          const SizedBox(width: 4),
          if (_busy)
            const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            )
          else
            IconButton.filledTonal(
              tooltip: l.addFlatmate,
              icon: const Icon(Icons.check),
              onPressed: _add,
            ),
          IconButton(
            tooltip: l.cancel,
            icon: const Icon(Icons.close),
            onPressed: _busy ? null : _close,
          ),
        ],
      ),
    );
  }
}
