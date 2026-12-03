import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/ui/errors.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import '../../flat/data/flat_repository.dart';
import '../../flat/domain/flat_code.dart';
import 'onboarding_form.dart';

/// Shows the 4-word code the server picked (read-only, it is the invite) and
/// asks for a display name for the flat, the user's name and, optionally, the
/// other flatmates' names (they pick their name when they join).
class CreateFlatScreen extends ConsumerStatefulWidget {
  const CreateFlatScreen({super.key});

  @override
  ConsumerState<CreateFlatScreen> createState() => _CreateFlatScreenState();
}

class _CreateFlatScreenState extends ConsumerState<CreateFlatScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _memberName = TextEditingController();
  final _flatmate = TextEditingController();
  final _flatmates = <String>[];
  bool _busy = false;

  /// The reserved code, `null` while loading or after an error.
  String? _code;
  Object? _codeError;

  @override
  void initState() {
    super.initState();
    _reserve();
  }

  @override
  void dispose() {
    _name.dispose();
    _memberName.dispose();
    _flatmate.dispose();
    super.dispose();
  }

  /// Moves the typed name into the list; duplicates are ignored.
  void _addFlatmate() {
    final name = _flatmate.text.trim();
    if (name.isEmpty) return;
    setState(() {
      final taken = _flatmates.any(
        (n) => n.toLowerCase() == name.toLowerCase(),
      );
      if (!taken) _flatmates.add(name);
      _flatmate.clear();
    });
  }

  Future<void> _reserve() async {
    setState(() {
      _code = null;
      _codeError = null;
    });
    try {
      final reservation = await ref.read(flatRepositoryProvider).reserveCode();
      if (mounted) setState(() => _code = reservation.code);
    } on Object catch (e) {
      if (mounted) setState(() => _codeError = e);
    }
  }

  Future<void> _submit() async {
    final code = _code;
    if (code == null || !_form.currentState!.validate()) return;
    // A name still in the field counts too.
    _addFlatmate();
    setState(() => _busy = true);
    try {
      // On success the router moves on to the invite screen.
      await ref
          .read(sessionControllerProvider.notifier)
          .create(
            code: code,
            name: _name.text.trim(),
            memberName: _memberName.text.trim(),
            flatmates: List.of(_flatmates),
          );
    } on Object catch (e) {
      if (!mounted) return;
      showError(context, e);
      if (ApiException.from(e).isCodeExpired) await _reserve();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return OnboardingForm(
      formKey: _form,
      title: l.createTitle,
      action: l.createAction,
      busy: _busy,
      enabled: _code != null,
      onSubmit: _submit,
      fields: [
        _CodeCard(
          code: _code,
          error: _codeError,
          onNew: _busy ? null : _reserve,
        ),
        TextFormField(
          controller: _name,
          autofocus: true,
          maxLength: 40,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: l.flatNameLabel,
            hintText: l.flatNameHint,
          ),
          validator: (v) => requiredText(v, l.fieldRequired),
        ),
        TextFormField(
          controller: _memberName,
          maxLength: 40,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.givenName],
          decoration: InputDecoration(
            labelText: l.yourNameLabel,
            hintText: l.yourNameHint,
          ),
          validator: (v) => requiredText(v, l.fieldRequired),
        ),
        _FlatmatesField(
          controller: _flatmate,
          names: _flatmates,
          onAdd: _addFlatmate,
          onRemove: (name) => setState(() => _flatmates.remove(name)),
        ),
      ],
    );
  }
}

/// The server-picked code: shown, never typed.
class _CodeCard extends StatelessWidget {
  const _CodeCard({required this.code, required this.error, this.onNew});

  final String? code;
  final Object? error;
  final VoidCallback? onNew;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final code = this.code;
    final error = this.error;

    final Widget body;
    if (error != null) {
      body = Column(
        children: [
          Text(
            errorText(l, error),
            textAlign: TextAlign.center,
            style: TextStyle(color: theme.colorScheme.error),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: onNew,
            icon: const Icon(Icons.refresh),
            label: Text(l.retry),
          ),
        ],
      );
    } else if (code == null) {
      body = const Padding(
        padding: EdgeInsets.all(12),
        child: SizedBox.square(
          dimension: 28,
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
      );
    } else {
      body = Column(
        children: [
          Text(
            FlatCodeFormat.pretty(code),
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          TextButton.icon(
            onPressed: onNew,
            icon: const Icon(Icons.casino_outlined),
            label: Text(l.createCodeNew),
          ),
        ],
      );
    }

    return Card.filled(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          children: [
            Text(
              l.createCodeLabel,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            body,
          ],
        ),
      ),
    );
  }
}

/// Names of the other flatmates: type a name, Enter or the + button adds it
/// as a chip.
class _FlatmatesField extends StatelessWidget {
  const _FlatmatesField({
    required this.controller,
    required this.names,
    required this.onAdd,
    required this.onRemove,
  });

  final TextEditingController controller;
  final List<String> names;
  final VoidCallback onAdd;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          maxLength: 40,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: l.flatmatesLabel,
            hintText: l.flatmatesHint,
            helperText: l.flatmatesHelper,
            helperMaxLines: 3,
            suffixIcon: IconButton(
              tooltip: l.flatmateAdd,
              icon: const Icon(Icons.add),
              onPressed: onAdd,
            ),
          ),
          // Keep the keyboard open for the next name.
          onSubmitted: (_) => onAdd(),
          onEditingComplete: () {},
        ),
        if (names.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final name in names)
                InputChip(label: Text(name), onDeleted: () => onRemove(name)),
            ],
          ),
        ],
      ],
    );
  }
}
