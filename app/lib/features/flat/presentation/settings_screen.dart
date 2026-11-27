import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/router/app_router.dart';
import '../../../core/ui/errors.dart';
import '../../../core/widgets/content_width.dart';
import '../../../l10n/app_localizations.dart';
import '../application/session_controller.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _busy = false;

  SessionController get _session =>
      ref.read(sessionControllerProvider.notifier);

  /// Runs an action with a progress bar; shows [success] or the error.
  Future<void> _do(Future<void> Function() action, {String? success}) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted && success != null) showSnack(context, success);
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
  }) async {
    final l = AppLocalizations.of(context);
    final name = await showDialog<String>(
      context: context,
      builder: (_) =>
          _TextDialog(title: title, initial: current, maxLength: maxLength),
    );
    if (name == null || name.isEmpty || name == current) return;
    await _do(() => save(name), success: l.saved);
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
    await _do(_session.rotateCode, success: l.rotated);
  }

  Future<void> _toggleAway(bool away) async {
    if (!away) return _do(_session.setPresent);
    final l = AppLocalizations.of(context);
    final choice = await showDialog<_AwayChoice>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.awayDialogTitle),
        content: Text(l.awayDialogBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, _AwayChoice.open),
            child: Text(l.awayNoDates),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, _AwayChoice.dates),
            child: Text(l.awayPickDates),
          ),
        ],
      ),
    );
    if (!mounted || choice == null) return;
    if (choice == _AwayChoice.open) return _do(_session.setAway);

    final today = DateUtils.dateOnly(DateTime.now());
    final range = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365 * 2)),
    );
    if (range == null) return;
    await _do(
      () => _session.setAway(from: _ymd(range.start), until: _ymd(range.end)),
    );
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
    if (state == null) return const Scaffold();
    final me = state.members.firstWhere((m) => m.id == state.meId);
    final others = state.members.where((m) => m.id != state.meId).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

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
                    maxLength: 60,
                    save: _session.renameFlat,
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.person_add_alt_outlined),
                  title: Text(l.inviteAction),
                  onTap: () => context.push(Routes.invite),
                ),
                ListTile(
                  leading: const Icon(Icons.autorenew),
                  title: Text(l.rotateAction),
                  subtitle: Text(l.rotateHint),
                  onTap: _rotate,
                ),
                _Header(l.settingsMe),
                ListTile(
                  leading: const Icon(Icons.badge_outlined),
                  title: Text(me.name),
                  subtitle: Text(l.yourNameLabel),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () => _rename(
                    title: l.yourNameLabel,
                    current: me.name,
                    maxLength: 40,
                    save: _session.renameMe,
                  ),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.luggage_outlined),
                  title: Text(l.awayTitle),
                  subtitle: Text(
                    me.status == MemberStatus.away
                        ? awayLabel(context, me)
                        : l.awaySubtitle,
                  ),
                  value: me.status == MemberStatus.away,
                  onChanged: _toggleAway,
                ),
                _Header(l.settingsMembers),
                _MemberTile(member: me, isMe: true),
                for (final m in others)
                  _MemberTile(member: m, onRemove: () => _remove(m)),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum _AwayChoice { open, dates }

String _ymd(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

/// "Away", "Away until 3 Dec 2026", "Away 1 Dec – 3 Dec 2026", …
String awayLabel(BuildContext context, Member m) {
  final l = AppLocalizations.of(context);
  final fmt = DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag());
  String f(String ymd) => fmt.format(DateTime.parse(ymd));
  final from = m.awayFrom;
  final until = m.awayUntil;
  if (from != null && until != null) {
    return l.memberAwayRange(f(from), f(until));
  }
  if (until != null) return l.memberAwayUntil(f(until));
  if (from != null) return l.memberAwayFrom(f(from));
  return l.memberAway;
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
  const _MemberTile({required this.member, this.isMe = false, this.onRemove});

  final Member member;
  final bool isMe;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final away = member.status == MemberStatus.away;
    final initial = member.name.isEmpty ? '?' : member.name.characters.first;
    return ListTile(
      leading: CircleAvatar(child: Text(initial.toUpperCase())),
      title: Text(isMe ? '${member.name} (${l.memberYou})' : member.name),
      subtitle: away ? Text(awayLabel(context, member)) : null,
      trailing: onRemove == null
          ? null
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
  });

  final String title;
  final String initial;
  final int maxLength;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.pop(context, _controller.text.trim());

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
