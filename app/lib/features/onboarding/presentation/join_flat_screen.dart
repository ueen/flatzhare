import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/api_server.dart';
import '../../../core/api/generated/export.dart';
import '../../../core/config/app_config.dart';
import '../../../core/storage/session_storage.dart';
import '../../../core/ui/errors.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import '../../flat/data/flat_repository.dart';
import '../../flat/data/invite_key_deriver.dart';
import '../../flat/domain/flat_code.dart';
import '../../flat/domain/member_names.dart';
import 'onboarding_form.dart';
import 'server_link.dart';

/// Join with the invitation code. As soon as the code is complete, the screen
/// looks up the flat and offers its flatmates ("Who are you?"), plus "Someone
/// new". Picking a flatmate who already joined signs this device in as them
/// too, so one person can use the app on several devices.
class JoinFlatScreen extends ConsumerStatefulWidget {
  const JoinFlatScreen({super.key, this.initialCode, this.initialServer});

  /// From an invite link (`/join#<code>`, or the older `/join/<code>`). A
  /// code without a server means the flat is on the default server.
  final String? initialCode;

  /// A self-hosted server from the invite link (`/join?server=…#<code>`).
  final String? initialServer;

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

  /// Picking "Someone new" puts the cursor in the name field (and opens the
  /// keyboard on a phone), so typing can start at once.
  final _nameFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _code.addListener(_codeChanged);
    if (widget.initialCode != null) {
      unawaited(_useLink(widget.initialCode!, widget.initialServer));
    }
  }

  /// Another invite link opened while this screen shows (only the part after
  /// the `#` changed, so the browser didn't load the page again).
  @override
  void didUpdateWidget(JoinFlatScreen old) {
    super.didUpdateWidget(old);
    final code = widget.initialCode;
    if (code != null &&
        (code != old.initialCode ||
            widget.initialServer != old.initialServer)) {
      unawaited(_useLink(code, widget.initialServer));
    }
  }

  /// An invite link says where the flat lives: its server (none = the
  /// default) and code. Takes both, then looks the flat up.
  Future<void> _useLink(String code, String? server) async {
    final base = ApiServer.normalize(server ?? '');
    await ref
        .read(sessionStorageProvider)
        .saveServer(base == null || ApiServer.isDefault(base) ? null : base);
    ref.invalidate(apiServerProvider);
    if (!mounted) return;
    final normalized = FlatCodeFormat.tryNormalize(code) ?? code;
    _previewCode = null;
    if (_code.text != normalized) {
      _code.text = normalized; // runs _codeChanged, which looks it up
    } else if (_normalizedCode != null) {
      await _loadPreview(_normalizedCode!);
    }
  }

  /// Another server picked under the form: the code may belong to a flat there.
  void _serverChanged() {
    final code = _normalizedCode;
    setState(() {
      _preview = null;
      _previewCode = null;
      _choice = null;
      _codeError = null;
    });
    if (code != null) unawaited(_loadPreview(code));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _code.dispose();
    _memberName.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  String? get _normalizedCode => FlatCodeFormat.tryNormalize(_code.text);

  List<JoinMember> get _members => _preview?.members ?? const [];

  /// The name field shows when there's nobody to pick or "Someone new" is picked.
  bool get _asNew => _members.isEmpty || _choice == _newMember;

  void _codeChanged() {
    // A pasted invite link (or the whole shared message): take its server
    // and keep only the code in the field.
    final link = _code.text.contains('/join')
        ? AppConfig.parseInviteLink(_code.text)
        : null;
    if (link != null) {
      unawaited(_useLink(link.code, link.server));
      return;
    }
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
          if (!{..._members.map((m) => m.id), _newMember}.contains(_choice)) {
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
        if (_members.isNotEmpty) {
          setState(() => _choiceError = l.joinPickYourself);
          return;
        }
      }
      if (_choice == null && _members.isNotEmpty) {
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
      } else if (error.kind == ApiErrorKind.notFound) {
        // That flatmate was removed meanwhile: pick again.
        setState(() {
          _choice = null;
          _choiceError = l.joinMemberGone;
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

  /// Joining as someone new under a flatmate's name: that's probably them,
  /// so point at their chip.
  String? _validateName(AppLocalizations l, String value) =>
      nameTaken(_members.map((m) => m.name), value)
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
      footer: ServerLink(enabled: !_busy, onChanged: _serverChanged),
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
        if (_members.isNotEmpty)
          _WhoAreYou(
            members: _members,
            choice: _choice,
            error: _choiceError,
            onChoose: (id) {
              setState(() {
                _choice = id;
                _choiceError = null;
              });
              if (id == _newMember) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) _nameFocus.requestFocus();
                });
              }
            },
          ),
        if (_asNew)
          TextFormField(
            controller: _memberName,
            focusNode: _nameFocus,
            autofocus: hasCode && _members.isEmpty,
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
    required this.members,
    required this.choice,
    required this.error,
    required this.onChoose,
  });

  final List<JoinMember> members;
  final String? choice;
  final String? error;
  final ValueChanged<String> onChoose;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final error = this.error;
    final picked = members.where((m) => m.id == choice).firstOrNull;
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
            for (final m in members) chip(m.id, m.name),
            chip(_newMember, l.joinSomeoneNew, icon: Icons.person_add_alt),
          ],
        ),
        if (picked != null && picked.joined) ...[
          const SizedBox(height: 8),
          Text(
            l.joinSignInHint(picked.name),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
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
