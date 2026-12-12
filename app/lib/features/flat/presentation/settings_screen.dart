import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/router/app_router.dart';
import '../../../core/ui/errors.dart';
import '../../../core/ui/member_colors.dart';
import '../../../core/widgets/content_width.dart';
import '../../../l10n/app_localizations.dart';
import '../application/session_controller.dart';
import '../domain/flat_code.dart';
import '../domain/member_names.dart';
import 'add_flatmate_link.dart';
import 'away.dart';
import 'deletion.dart';
import 'device_settings.dart';
import 'flat_backup.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _busy = false;

  SessionController get _session =>
      ref.read(sessionControllerProvider.notifier);

  /// Runs an action with a progress bar; errors show in a dialog.
  Future<void> _do(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on Object catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _rename({
    required String title,
    required String current,
    required int maxLength,
    required Future<void> Function(String) save,
    String? hint,
    String? Function(String)? validate,
  }) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _TextDialog(
        title: title,
        initial: current,
        maxLength: maxLength,
        hint: hint,
        validate: validate,
      ),
    );
    if (name == null || name.isEmpty || name == current) return;
    await _do(() => save(name));
  }

  Future<void> _rotate() async {
    final l = AppLocalizations.of(context);
    final ok = await confirm(
      context,
      title: l.rotateConfirmTitle,
      body: l.rotateConfirmBody,
      action: l.rotateConfirm,
    );
    if (!ok) return;
    var done = false;
    await _do(() async {
      await _session.rotateCode();
      done = true;
    });
    // Show the new code right away.
    if (done && mounted) unawaited(context.push(Routes.invite));
  }

  Future<void> _remove(Member member) async {
    final l = AppLocalizations.of(context);
    final ok = await confirm(
      context,
      title: l.removeConfirmTitle(member.name),
      body: l.removeConfirmBody,
      action: l.removeConfirm,
      destructive: true,
    );
    if (ok) await _do(() => _session.removeMember(member.id));
  }

  Future<void> _signOut() async {
    final l = AppLocalizations.of(context);
    final ok = await confirm(
      context,
      title: l.signOutConfirmTitle,
      body: l.signOutConfirmBody,
      action: l.signOutConfirm,
    );
    // The router takes the user to the welcome screen once the session is gone.
    if (ok) await _do(_session.signOut);
  }

  Future<void> _leave() async {
    final l = AppLocalizations.of(context);
    final ok = await confirm(
      context,
      title: l.leaveConfirmTitle,
      body: l.leaveConfirmBody,
      action: l.leaveConfirm,
      destructive: true,
    );
    // The router takes the user to the welcome screen once the session is gone.
    if (ok) await _do(_session.leave);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(sessionControllerProvider).value;
    // Not in the list (just removed by a flatmate): the router leaves soon.
    final me = state?.members.where((m) => m.id == state.meId).firstOrNull;
    if (state == null || me == null) return const Scaffold();
    final others = state.members.where((m) => m.id != state.meId).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    final deletion = openDeletion(state);
    final ids = [for (final m in state.members) m.id];

    return Scaffold(
      appBar: AppBar(
        title: Text(l.settingsTitle),
        bottom: _busy
            ? const PreferredSize(
                preferredSize: Size.fromHeight(4),
                child: LinearProgressIndicator(),
              )
            : null,
      ),
      body: AbsorbPointer(
        absorbing: _busy,
        child: ContentWidth(
          child: RefreshIndicator(
            onRefresh: () => _do(_session.refresh),
            child: ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: [
                _Header(l.settingsFlat),
                ListTile(
                  leading: const Icon(Icons.home_outlined),
                  title: Text(state.flat.name),
                  subtitle: Text(l.flatNameLabel),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () => _rename(
                    title: l.flatNameLabel,
                    current: state.flat.name,
                    maxLength: 40,
                    hint: l.flatNameHelper,
                    save: _session.renameFlat,
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.key_outlined),
                  title: Text(switch (ref.watch(currentInviteProvider).value) {
                    final invite? => FlatCodeFormat.pretty(invite.code),
                    null => l.inviteUnknownShort,
                  }),
                  subtitle: Text(l.inviteAction),
                  trailing: const Icon(Icons.person_add_alt_outlined),
                  onTap: () => context.push(Routes.invite),
                ),
                ListTile(
                  leading: const Icon(Icons.autorenew),
                  title: Text(l.rotateAction),
                  subtitle: Text(l.rotateHint),
                  onTap: _rotate,
                ),
                _Header(l.settingsMembers),
                _MemberTile(
                  member: me,
                  slot: memberSlot(ids, me.id),
                  isMe: true,
                  onTap: () => _rename(
                    title: l.yourNameLabel,
                    current: me.name,
                    maxLength: 40,
                    save: _session.renameMe,
                    validate: (name) => _nameCheck(l, others, name),
                  ),
                ),
                for (final m in others)
                  _MemberTile(
                    member: m,
                    slot: memberSlot(ids, m.id),
                    onTap: () => _rename(
                      title: l.memberNameTitle,
                      current: m.name,
                      maxLength: 40,
                      save: (name) => _session.renameMember(m.id, name),
                      validate: (name) => _nameCheck(l, [
                        me,
                        ...others.where((o) => o.id != m.id),
                      ], name),
                    ),
                    onRemove: () => _remove(m),
                  ),
                const AddFlatmateLink(),
                _Header(l.settingsBackup),
                const FlatBackupTiles(),
                _Header(l.settingsDevice),
                const DeviceSettings(),
                ListTile(
                  leading: const Icon(Icons.phonelink_erase_outlined),
                  title: Text(l.signOutAction),
                  subtitle: Text(l.signOutHint),
                  onTap: _signOut,
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                    ),
                    icon: const Icon(Icons.logout),
                    label: Text(l.leaveAction),
                    onPressed: _leave,
                  ),
                ),
                const SizedBox(height: 12),
                if (deletion != null)
                  // Answered on the card, which every tab shows too.
                  const DeletionCard(
                    margin: EdgeInsets.symmetric(horizontal: 16),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        backgroundColor: theme.colorScheme.errorContainer,
                        foregroundColor: theme.colorScheme.onErrorContainer,
                      ),
                      icon: const Icon(Icons.delete_outline),
                      label: Text(
                        needsApproval(state)
                            ? l.deleteFlatAskAction
                            : l.deleteFlatAction,
                      ),
                      onPressed: () =>
                          startDeletion(context, state, _session, _do),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({
    required this.member,
    required this.slot,
    required this.onTap,
    this.isMe = false,
    this.onRemove,
  });

  final Member member;
  final int slot;
  final bool isMe;
  final VoidCallback onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final away = member.status == MemberStatus.away;
    final status = switch ((member.joined, away)) {
      (false, true) =>
        '${l.memberNotJoined}, ${_lowerFirst(awayLabel(context, member))}',
      (false, false) => l.memberNotJoined,
      (true, true) => awayLabel(context, member),
      (true, false) => null,
    };
    // Shown when someone uses the app on more than one device.
    final logins = member.logins > 1 ? l.memberLogins(member.logins) : null;
    final subtitle = [?status, ?logins].join('\n');
    return ListTile(
      onTap: onTap,
      leading: MemberAvatar(name: member.name, slot: slot),
      title: Text(member.name),
      subtitle: subtitle.isEmpty ? null : Text(subtitle),
      trailing: onRemove == null
          ? const Icon(Icons.edit_outlined)
          : IconButton(
              tooltip: l.memberRemove,
              icon: const Icon(Icons.person_remove_outlined),
              onPressed: onRemove,
            ),
    );
  }
}

class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    required this.initial,
    required this.maxLength,
    this.hint,
    this.validate,
  });

  final String title;
  final String initial;
  final int maxLength;
  final String? hint;

  /// An error for the typed text, or null; the dialog stays open on errors.
  final String? Function(String)? validate;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _controller = TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    final error = widget.validate?.call(text);
    if (error != null) return setState(() => _error = error);
    Navigator.pop(context, text);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: widget.maxLength,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          helperText: widget.hint,
          helperMaxLines: 3,
          errorText: _error,
          errorMaxLines: 3,
        ),
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        TextButton(onPressed: _submit, child: Text(l.save)),
      ],
    );
  }
}

/// Renaming onto another flatmate's name isn't allowed.
String? _nameCheck(AppLocalizations l, Iterable<Member> others, String name) =>
    nameTaken(others.map((m) => m.name), name) ? l.nameTaken(name) : null;

String _lowerFirst(String s) =>
    s.isEmpty ? s : s[0].toLowerCase() + s.substring(1);
