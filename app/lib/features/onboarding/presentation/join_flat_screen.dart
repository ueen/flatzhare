import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/generated/export.dart';
import '../../../core/ui/errors.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import '../../flat/data/flat_repository.dart';
import '../../flat/data/invite_key_deriver.dart';
import '../../flat/domain/flat_code.dart';
import '../../flat/domain/member_names.dart';
import 'onboarding_form.dart';

/// Join with the invitation code. As soon as the code is complete, the screen
/// looks up the flat and offers the flatmates who were added by name but
/// haven't joined yet ("Who are you?"), plus "Someone new".
class JoinFlatScreen extends ConsumerStatefulWidget {
  const JoinFlatScreen({super.key, this.initialCode});

  /// From an invite link (`/join#<code>`, or the older `/join/<code>`).
  final String? initialCode;

  @override
  ConsumerState<JoinFlatScreen> createState() => _JoinFlatScreenState();
}

/// The "Someone new" choice.
const _newMember = '';

class _JoinFlatScreenState extends ConsumerState<JoinFlatScreen> {
  final _form = GlobalKey<FormState>();
  late final _code = TextEditingController(
    text: FlatCodeFormat.tryNormalize(widget.initialCode ?? '') ?? '',
  );
  final _memberName = TextEditingController();
  bool _busy = false;
  String? _codeError;

  /// The flat behind [_previewCode], once looked up.
  JoinPreview? _preview;
  String? _previewCode;
  Timer? _debounce;

  /// The code being looked up (deriving takes a moment, on the web longer).
  String? _looking;

  /// Set while the submit waits for the derivation.
  bool _checking = false;

  /// A member id from [_preview], [_newMember], or `null` before choosing.
  String? _choice;
  String? _choiceError;

  /// From the server: a joined flatmate already has the typed name.
  String? _nameError;

  @override
  void initState() {
    super.initState();
    _code.addListener(_codeChanged);
    if (_code.text.isNotEmpty) unawaited(_loadPreview(_code.text));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _code.dispose();
    _memberName.dispose();
    super.dispose();
  }

  String? get _normalizedCode => FlatCodeFormat.tryNormalize(_code.text);

  List<OpenMember> get _open => _preview?.openMembers ?? const [];

  /// The name field shows when there's nobody to pick or "Someone new" is picked.
  bool get _asNew => _open.isEmpty || _choice == _newMember;

  void _codeChanged() {
    final code = _normalizedCode;
    if (code == _previewCode) return;
    _debounce?.cancel();
    if (_preview != null || _codeError != null) {
      setState(() {
        _preview = null;
        _previewCode = null;
        _choice = null;
        _codeError = null;
      });
    }
    if (code != null) {
      _debounce = Timer(
        const Duration(milliseconds: 400),
        () => _loadPreview(code),
      );
    }
  }

  /// Looks up [code]. Returns false when the code belongs to no flat. Other
  /// errors leave the preview empty, so joining under a new name still works.
  Future<bool> _loadPreview(String code) async {
    _debounce?.cancel();
    if (mounted) setState(() => _looking = code);
    try {
      final preview = await ref.read(flatRepositoryProvider).previewJoin(code);
      if (mounted && _normalizedCode == code) {
        setState(() {
          _preview = preview;
          _previewCode = code;
          if (!{..._open.map((m) => m.id), _newMember}.contains(_choice)) {
            _choice = null;
          }
        });
      }
      return true;
    } on Object catch (e) {
      if (ApiException.from(e).kind != ApiErrorKind.notFound) return true;
      if (mounted && _normalizedCode == code) {
        setState(() {
          _codeError = AppLocalizations.of(context).errorCodeNotFound;
          _preview = null;
          _previewCode = null;
        });
      }
      return false;
    } finally {
      if (mounted && _looking == code) setState(() => _looking = null);
    }
  }

  Future<void> _submit() async {
    setState(() {
      _codeError = null;
      _choiceError = null;
      _nameError = null;
    });
    if (!_form.currentState!.validate()) return;
    final code = _normalizedCode!;
    final l = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _checking = !ref.read(inviteKeyDeriverProvider).isReady(code);
    });
    try {
      if (_previewCode != code) {
        // Typed and submitted before the lookup ran: look first, so nobody
        // skips past their own name.
        if (!await _loadPreview(code)) return;
        if (_open.isNotEmpty) {
          setState(() => _choiceError = l.joinPickYourself);
          return;
        }
      }
      if (_choice == null && _open.isNotEmpty) {
        setState(() => _choiceError = l.joinPickYourself);
        return;
      }
      await ref
          .read(sessionControllerProvider.notifier)
          .join(
            code: code,
            memberId: _asNew ? null : _choice,
            memberName: _asNew ? _memberName.text.trim() : null,
          );
    } on Object catch (e) {
      if (!mounted) return;
      final error = ApiException.from(e);
      if (error.kind == ApiErrorKind.notFound && _asNew) {
        setState(() => _codeError = l.errorCodeNotFound);
      } else if (error.isNameTaken) {
        setState(() => _nameError = l.nameTaken(_memberName.text.trim()));
      } else if (error.isNameUnclaimed) {
        // Added by name after the lookup: show them so they can pick it.
        await _loadPreview(code);
        if (mounted) _form.currentState!.validate();
      } else if (error.code == 'already_joined' ||
          error.kind == ApiErrorKind.notFound) {
        // Someone took that place meanwhile (or it was removed): pick again.
        setState(() {
          _choice = null;
          _choiceError = l.joinAlreadyJoined;
        });
        await _loadPreview(code);
      } else {
        showError(context, e);
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _checking = false;
        });
      }
    }
  }

  /// Joining as someone new under the name of a flatmate who was added but
  /// hasn't joined: that's probably them, so point at their chip.
  String? _validateName(AppLocalizations l, String value) =>
      nameTaken(_open.map((m) => m.name), value)
      ? l.nameUnclaimed(value.trim())
      : null;

  /// "An invitation code is four words", or which words aren't in the list.
  String? _validateCode(AppLocalizations l, String? value) {
    final input = value ?? '';
    if (FlatCodeFormat.tryNormalize(input) != null) return null;
    final unknown = FlatCodeFormat.unknownWords(input);
    return unknown.isEmpty
        ? l.flatCodeInvalid
        : l.flatCodeUnknownWords(unknown.join(', '));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final hasCode = _code.text.isNotEmpty;
    final preview = _preview;
    return OnboardingForm(
      formKey: _form,
      title: l.joinTitle,
      intro: preview == null ? l.joinBody : null,
      action: l.joinAction,
      busy: _busy,
      busyText: _checking ? l.inviteChecking : null,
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
          validator: (v) => _validateCode(l, v),
        ),
        if (_looking != null && !_busy && _looking == _normalizedCode)
          Row(
            children: [
              const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l.inviteChecking,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        if (preview != null)
          Text(
            l.joinFlatName(preview.flatName),
            style: theme.textTheme.titleMedium,
          ),
        if (_open.isNotEmpty)
          _WhoAreYou(
            open: _open,
            choice: _choice,
            error: _choiceError,
            onChoose: (id) => setState(() {
              _choice = id;
              _choiceError = null;
            }),
          ),
        if (_asNew)
          TextFormField(
            controller: _memberName,
            autofocus: hasCode && _open.isEmpty,
            maxLength: 40,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.givenName],
            decoration: InputDecoration(
              labelText: l.yourNameLabel,
              hintText: l.yourNameHint,
              errorText: _nameError,
              errorMaxLines: 4,
            ),
            onChanged: (_) {
              if (_nameError != null) setState(() => _nameError = null);
            },
            validator: (v) =>
                requiredText(v, l.fieldRequired) ?? _validateName(l, v!),
            onFieldSubmitted: (_) => _submit(),
          ),
      ],
    );
  }
}

class _WhoAreYou extends StatelessWidget {
  const _WhoAreYou({
    required this.open,
    required this.choice,
    required this.error,
    required this.onChoose,
  });

  final List<OpenMember> open;
  final String? choice;
  final String? error;
  final ValueChanged<String> onChoose;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final error = this.error;
    Widget chip(String id, String label, {IconData? icon}) => ChoiceChip(
      label: Text(label),
      avatar: icon == null ? null : Icon(icon, size: 18),
      selected: choice == id,
      onSelected: (_) => onChoose(id),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.joinWhoAreYou, style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in open) chip(m.id, m.name),
            chip(_newMember, l.joinSomeoneNew, icon: Icons.person_add_alt),
          ],
        ),
        if (error != null) ...[
          const SizedBox(height: 8),
          Text(
            error,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }
}
