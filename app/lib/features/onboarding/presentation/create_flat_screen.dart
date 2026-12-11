import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/ui/errors.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import '../../flat/data/invite_key_deriver.dart';
import '../../flat/domain/flat_code.dart';
import '../../flat/domain/member_names.dart';
import 'onboarding_form.dart';
import 'server_link.dart';

/// Shows the 4-word code made on this device (read-only, it is the invite) and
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

  /// The invitation code; the server only ever sees a value derived from it.
  late String _code = ref.read(newInviteCodeProvider)();

  /// Deriving takes a moment, so it starts once the words stop changing.
  Timer? _warmUp;

  /// Set while the submit waits for the derivation, to say why it takes long.
  bool _securing = false;

  @override
  void initState() {
    super.initState();
    _scheduleWarmUp();
  }

  @override
  void dispose() {
    _warmUp?.cancel();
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

  /// The typed flatmate names; empty fields are left out. Repeats can't get
  /// here, the fields' validators catch them.
  List<String> get _flatmateNames => [
    for (final c in _flatmates)
      if (c.text.trim() case final name when name.isNotEmpty) name,
  ];

  /// A flatmate field can't repeat the user's name or an earlier flatmate's.
  String? _validateFlatmate(AppLocalizations l, TextEditingController c) {
    final name = c.text.trim();
    if (name.isEmpty) return null;
    if (nameKey(name) == nameKey(_memberName.text)) return l.nameIsYours;
    final earlier = _flatmates.takeWhile((o) => o != c).map((o) => o.text);
    return nameTaken(earlier, name) ? l.nameTaken(name) : null;
  }

  void _newWords() {
    setState(() => _code = ref.read(newInviteCodeProvider)());
    _scheduleWarmUp();
  }

  void _scheduleWarmUp() {
    _warmUp?.cancel();
    final code = _code;
    _warmUp = Timer(const Duration(milliseconds: 600), () {
      // Errors show up again on submit.
      ref.read(inviteKeyDeriverProvider).derive(code).ignore();
    });
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final code = _code;
    setState(() {
      _busy = true;
      _securing = !ref.read(inviteKeyDeriverProvider).isReady(code);
    });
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
      // Another flat has these words: offer different ones.
      if (ApiException.from(e).isCodeTaken) _newWords();
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _securing = false;
        });
      }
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
      busyText: _securing ? l.inviteSecuring : null,
      onSubmit: _submit,
      footer: ServerLink(editable: true, enabled: !_busy),
      fields: [
        _CodeCard(code: _code, onNew: _busy ? null : _newWords),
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
        // The flatmates follow right under the user's name, without the
        // usual gap between fields.
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _memberName,
              maxLength: 40,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.givenName],
              decoration: InputDecoration(
                labelText: l.yourNameLabel,
                hintText: l.yourNameHint,
                // No "0/40" line, so "+ Add flatmate" sits right below.
                counterText: '',
              ),
              validator: (v) => requiredText(v, l.fieldRequired),
            ),
            _FlatmateFields(
              controllers: _flatmates,
              onAdd: _addField,
              onRemove: _removeField,
              validator: (c) => _validateFlatmate(l, c),
            ),
          ],
        ),
      ],
    );
  }
}

/// The code made on this device: shown, never typed.
class _CodeCard extends StatelessWidget {
  const _CodeCard({required this.code, this.onNew});

  final String code;
  final VoidCallback? onNew;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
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
            SelectableText(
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
    required this.validator,
  });

  final List<TextEditingController> controllers;
  final VoidCallback onAdd;
  final ValueChanged<TextEditingController> onRemove;
  final String? Function(TextEditingController) validator;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, c) in controllers.indexed) ...[
          const SizedBox(height: 12),
          TextFormField(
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
              errorMaxLines: 3,
              counterText: '',
              prefixIcon: const Icon(Icons.person_outline),
              suffixIcon: IconButton(
                tooltip: l.flatmateRemove,
                icon: const Icon(Icons.close),
                onPressed: () => onRemove(c),
              ),
            ),
            validator: (_) => validator(c),
          ),
        ],
        const SizedBox(height: 4),
        TextButton.icon(
          icon: const Icon(Icons.add),
          label: Text(l.addFlatmate),
          onPressed: onAdd,
        ),
      ],
    );
  }
}
