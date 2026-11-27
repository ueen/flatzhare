import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/ui/errors.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import '../../flat/domain/flat_code.dart';
import 'onboarding_form.dart';

class JoinFlatScreen extends ConsumerStatefulWidget {
  const JoinFlatScreen({super.key, this.initialCode});

  /// From a `/join/<code>` invite link.
  final String? initialCode;

  @override
  ConsumerState<JoinFlatScreen> createState() => _JoinFlatScreenState();
}

class _JoinFlatScreenState extends ConsumerState<JoinFlatScreen> {
  final _form = GlobalKey<FormState>();
  late final _code = TextEditingController(
    text: FlatCodeFormat.tryNormalize(widget.initialCode ?? '') ?? '',
  );
  final _memberName = TextEditingController();
  bool _busy = false;
  String? _codeError;

  @override
  void dispose() {
    _code.dispose();
    _memberName.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _codeError = null);
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(sessionControllerProvider.notifier)
          .join(
            code: FlatCodeFormat.tryNormalize(_code.text)!,
            memberName: _memberName.text.trim(),
          );
    } on Object catch (e) {
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      final kind = ApiException.from(e).kind;
      if (kind == ApiErrorKind.notFound) {
        setState(() => _codeError = l.errorCodeNotFound);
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
    final hasCode = _code.text.isNotEmpty;
    return OnboardingForm(
      formKey: _form,
      title: l.joinTitle,
      intro: l.joinBody,
      action: l.joinAction,
      busy: _busy,
      onSubmit: _submit,
      fields: [
        TextFormField(
          controller: _code,
          autofocus: !hasCode,
          autocorrect: false,
          enableSuggestions: false,
          keyboardType: TextInputType.visiblePassword,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: l.flatCodeLabel,
            hintText: l.flatCodeHint,
            errorText: _codeError,
          ),
          validator: (v) => FlatCodeFormat.tryNormalize(v ?? '') == null
              ? l.flatCodeInvalid
              : null,
        ),
        TextFormField(
          controller: _memberName,
          autofocus: hasCode,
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
