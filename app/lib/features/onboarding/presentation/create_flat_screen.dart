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

  /// One field per flatmate; the "+ Add flatmate" link adds another.
  final _flatmates = <TextEditingController>[];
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
    for (final c in _flatmates) {
      c.dispose();
    }
    super.dispose();
  }

  void _addField() => setState(() => _flatmates.add(TextEditingController()));

  void _removeField(TextEditingController c) {
    setState(() => _flatmates.remove(c));
    c.dispose();
  }

  /// The typed flatmate names: empty fields and repeats are left out.
  List<String> get _flatmateNames {
    final seen = <String>{};
    return [
      for (final c in _flatmates)
        if (c.text.trim() case final name
            when name.isNotEmpty && seen.add(name.toLowerCase()))
          name,
    ];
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
    setState(() => _busy = true);
    try {
      // On success the router moves on to the invite screen.
      await ref
          .read(sessionControllerProvider.notifier)
          .create(
            code: code,
            name: _name.text.trim(),
            memberName: _memberName.text.trim(),
            flatmates: _flatmateNames,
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
        _FlatmateFields(
          controllers: _flatmates,
          onAdd: _addField,
          onRemove: _removeField,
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

/// The other flatmates: one name field per tap on "+ Add flatmate".
class _FlatmateFields extends StatelessWidget {
  const _FlatmateFields({
    required this.controllers,
    required this.onAdd,
    required this.onRemove,
  });

  final List<TextEditingController> controllers;
  final VoidCallback onAdd;
  final ValueChanged<TextEditingController> onRemove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, c) in controllers.indexed)
          TextField(
            key: ObjectKey(c),
            controller: c,
            // The newest field takes the focus.
            autofocus: i == controllers.length - 1,
            maxLength: 40,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              hintText: l.flatmatesHint,
              helperText: i == 0 ? l.flatmatesHelper : null,
              helperMaxLines: 3,
              prefixIcon: const Icon(Icons.person_outline),
              suffixIcon: IconButton(
                tooltip: l.flatmateRemove,
                icon: const Icon(Icons.close),
                onPressed: () => onRemove(c),
              ),
            ),
          ),
        TextButton.icon(
          icon: const Icon(Icons.add),
          label: Text(l.addFlatmate),
          onPressed: onAdd,
        ),
      ],
    );
  }
}
