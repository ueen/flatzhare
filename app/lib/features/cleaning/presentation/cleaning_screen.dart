import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/ui/errors.dart';
import '../../../core/widgets/content_width.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import '../../flat/presentation/away.dart';

/// The Putzplan tab. For now it holds "who's in the flat": any member can mark
/// any member as away (no cleaning tasks) or back. The plan itself follows in
/// Phase 4 and will sit above this list.
class CleaningScreen extends ConsumerStatefulWidget {
  const CleaningScreen({super.key});

  @override
  ConsumerState<CleaningScreen> createState() => _CleaningScreenState();
}

class _CleaningScreenState extends ConsumerState<CleaningScreen> {
  final _busy = <String>{};

  SessionController get _session =>
      ref.read(sessionControllerProvider.notifier);

  Future<void> _run(String memberId, Future<void> Function() action) async {
    setState(() => _busy.add(memberId));
    try {
      await action();
    } on Object catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy.remove(memberId));
    }
  }

  Future<void> _toggle(Member member, {required bool isMe}) async {
    if (member.status == MemberStatus.away) {
      return _run(member.id, () => _session.setPresent(member.id));
    }
    final action = await askAway(context, _session, member: member, isMe: isMe);
    if (action != null) await _run(member.id, action);
  }

  Future<void> _refresh() async {
    try {
      await _session.refresh();
    } on Object catch (e) {
      if (mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(sessionControllerProvider).value;
    if (state == null) return const SizedBox.shrink();
    final members = [...state.members]
      ..sort((a, b) {
        if (a.id == state.meId) return -1;
        if (b.id == state.meId) return 1;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ContentWidth(
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                l.cleaningWhoIsHome,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                l.cleaningWhoIsHomeHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
            ),
            for (final m in members)
              _PresenceTile(
                member: m,
                isMe: m.id == state.meId,
                busy: _busy.contains(m.id),
                onToggle: () => _toggle(m, isMe: m.id == state.meId),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 32, 16, 0),
              child: Row(
                children: [
                  Icon(
                    Icons.cleaning_services_outlined,
                    color: theme.colorScheme.outline,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l.cleaningPlanSoon,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PresenceTile extends StatelessWidget {
  const _PresenceTile({
    required this.member,
    required this.isMe,
    required this.busy,
    required this.onToggle,
  });

  final Member member;
  final bool isMe;
  final bool busy;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final away = member.status == MemberStatus.away;
    final initial = member.name.isEmpty ? '?' : member.name.characters.first;
    return SwitchListTile(
      secondary: CircleAvatar(
        child: away
            ? const Icon(Icons.luggage_outlined, size: 20)
            : Text(initial.toUpperCase()),
      ),
      title: Text(isMe ? '${member.name} (${l.memberYou})' : member.name),
      subtitle: Text(away ? awayLabel(context, member) : l.cleaningPresent),
      value: away,
      onChanged: busy ? null : (_) => onToggle(),
    );
  }
}
