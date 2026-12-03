import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../application/flat_info_controller.dart';
import '../domain/flat_info.dart';

/// Adds an entry of [kind], or edits [entry]. Returns `true` when the user
/// tapped delete; the screen asks before deleting.
Future<bool> showInfoSheet(
  BuildContext context, {
  InfoEntry? entry,
  InfoKind kind = InfoKind.note,
}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => InfoSheet(entry: entry, kind: entry?.kind ?? kind),
    ) ??
    false;

class InfoSheet extends ConsumerStatefulWidget {
  const InfoSheet({super.key, this.entry, this.kind = InfoKind.note});

  final InfoEntry? entry;
  final InfoKind kind;

  @override
  ConsumerState<InfoSheet> createState() => _InfoSheetState();
}

class _InfoSheetState extends ConsumerState<InfoSheet> {
  late InfoKind _kind = widget.kind;
  late final _title = TextEditingController(text: widget.entry?.title);
  late final _text = TextEditingController(text: widget.entry?.text);
  late final _ssid = TextEditingController(text: widget.entry?.ssid);
  late final _password = TextEditingController(text: widget.entry?.password);
  late WifiSecurity _security = widget.entry?.security ?? WifiSecurity.wpa;
  bool _showPassword = false;

  @override
  void dispose() {
    _title.dispose();
    _text.dispose();
    _ssid.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _canSave => switch (_kind) {
    InfoKind.wifi => _ssid.text.trim().isNotEmpty,
    InfoKind.note =>
      _title.text.trim().isNotEmpty || _text.text.trim().isNotEmpty,
  };

  Future<void> _save() async {
    if (!_canSave) return;
    final wifi = _kind == InfoKind.wifi;
    final entry = InfoEntry(
      id: widget.entry?.id ?? newInfoId(),
      kind: _kind,
      title: _title.text.trim(),
      // Only what the kind shows is kept, so nothing hidden lingers.
      text: wifi ? '' : _text.text.trim(),
      ssid: wifi ? _ssid.text.trim() : '',
      password: wifi && _security != WifiSecurity.none ? _password.text : '',
      security: _security,
      updatedAt: 0,
    );
    await ref.read(flatInfoProvider.notifier).save(entry);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final wifi = _kind == InfoKind.wifi;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: ListenableBuilder(
          listenable: Listenable.merge([_title, _text, _ssid]),
          builder: (context, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<InfoKind>(
                segments: [
                  ButtonSegment(
                    value: InfoKind.wifi,
                    icon: const Icon(Icons.wifi),
                    label: Text(l.infoKindWifi),
                  ),
                  ButtonSegment(
                    value: InfoKind.note,
                    icon: const Icon(Icons.notes),
                    label: Text(l.infoKindNote),
                  ),
                ],
                selected: {_kind},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setState(() => _kind = s.first),
              ),
              const SizedBox(height: 16),
              if (wifi) ...[
                TextField(
                  controller: _ssid,
                  autofocus: widget.entry == null,
                  maxLength: 64,
                  decoration: InputDecoration(labelText: l.infoSsidLabel),
                ),
                if (_security != WifiSecurity.none)
                  TextField(
                    controller: _password,
                    obscureText: !_showPassword,
                    autocorrect: false,
                    enableSuggestions: false,
                    maxLength: 128,
                    decoration: InputDecoration(
                      labelText: l.infoPasswordLabel,
                      suffixIcon: IconButton(
                        tooltip: _showPassword
                            ? l.infoHidePassword
                            : l.infoShowPassword,
                        icon: Icon(
                          _showPassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                        onPressed: () =>
                            setState(() => _showPassword = !_showPassword),
                      ),
                    ),
                  ),
                Text(l.infoSecurityLabel, style: theme.textTheme.labelLarge),
                const SizedBox(height: 8),
                SegmentedButton<WifiSecurity>(
                  segments: [
                    const ButtonSegment(
                      value: WifiSecurity.wpa,
                      label: Text('WPA'),
                    ),
                    const ButtonSegment(
                      value: WifiSecurity.wep,
                      label: Text('WEP'),
                    ),
                    ButtonSegment(
                      value: WifiSecurity.none,
                      label: Text(l.infoSecurityNone),
                    ),
                  ],
                  selected: {_security},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) =>
                      setState(() => _security = s.first),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _title,
                  maxLength: 60,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(labelText: l.infoTitleOptional),
                ),
              ] else ...[
                TextField(
                  controller: _title,
                  autofocus: widget.entry == null,
                  maxLength: 60,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(labelText: l.infoTitleLabel),
                ),
                TextField(
                  controller: _text,
                  minLines: 3,
                  maxLines: 10,
                  maxLength: 2000,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(labelText: l.infoTextLabel),
                ),
              ],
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
                  FilledButton(
                    // The theme makes buttons full-width; not inside a Row.
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(112, 48),
                    ),
                    onPressed: _canSave ? _save : null,
                    child: Text(l.save),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
