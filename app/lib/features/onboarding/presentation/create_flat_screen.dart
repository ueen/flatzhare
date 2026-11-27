import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/errors.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import 'onboarding_form.dart';

class CreateFlatScreen extends ConsumerStatefulWidget {
  const CreateFlatScreen({super.key});

  @override
  ConsumerState<CreateFlatScreen> createState() => _CreateFlatScreenState();
}

class _CreateFlatScreenState extends ConsumerState<CreateFlatScreen> {
  final _form = GlobalKey<FormState>();
  final _flatName = TextEditingController();
  final _memberName = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _flatName.dispose();
    _memberName.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      // On success the router moves on to the invite screen.
      await ref
          .read(sessionControllerProvider.notifier)
          .create(
            flatName: _flatName.text.trim(),
            memberName: _memberName.text.trim(),
          );
    } on Object catch (e) {
      if (mounted) showError(context, e);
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
      intro: l.createBody,
      action: l.createAction,
      busy: _busy,
      onSubmit: _submit,
      fields: [
        TextFormField(
          controller: _flatName,
          autofocus: true,
          maxLength: 60,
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
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.givenName],
          decoration: InputDecoration(
            labelText: l.yourNameLabel,
            hintText: l.yourNameHint,
          ),
          validator: (v) => requiredText(v, l.fieldRequired),
          onFieldSubmitted: (_) => _submit(),
        ),
      ],
    );
  }
}
