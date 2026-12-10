import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/ui/errors.dart';
import '../../../l10n/app_localizations.dart';
import '../application/session_controller.dart';

/// The open request to delete the flat, if it hasn't lapsed yet (the cached
/// state may be older than the server's).
FlatDeletion? openDeletion(FlatState? state, {DateTime? now}) {
  final d = state?.flat.deletion;
  if (d == null) return null;
  return d.expiresAt.isAfter(now ?? DateTime.now()) ? d : null;
}

/// Whether anyone besides this member has joined: then deleting needs a
/// flatmate to confirm.
bool needsApproval(FlatState state) =>
    state.members.any((m) => m.id != state.meId && m.joined);

/// The last word before deleting: a bottom sheet that says it can't be undone.
Future<bool> confirmPermanent(BuildContext context) async {
  final ok = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    // Takes the height it needs and scrolls on short screens.
    isScrollControlled: true,
    builder: (context) {
      final l = AppLocalizations.of(context);
      final theme = Theme.of(context);
      final scheme = theme.colorScheme;
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.delete_forever, size: 48, color: scheme.error),
              const SizedBox(height: 12),
              Text(
                l.deleteFlatPermanentTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                l.deleteFlatPermanentBody,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: scheme.error,
                  foregroundColor: scheme.onError,
                ),
                icon: const Icon(Icons.delete_forever),
                label: Text(l.deleteFlatForGood),
                onPressed: () => Navigator.pop(context, true),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l.cancel),
              ),
            ],
          ),
        ),
      );
    },
  );
  return ok ?? false;
}

/// The settings button: deletes right away when nobody else has joined
/// (after two confirmations), otherwise asks the flatmates.
Future<void> startDeletion(
  BuildContext context,
  FlatState state,
  SessionController session,
  Future<void> Function(Future<void> Function()) run,
) async {
  final l = AppLocalizations.of(context);
  if (needsApproval(state)) {
    final ok = await confirm(
      context,
      title: l.deleteFlatAskTitle,
      body: l.deleteFlatAskBody,
      action: l.deleteFlatAsk,
      destructive: true,
    );
    if (ok) await run(session.requestDeletion);
    return;
  }
  final ok = await confirm(
    context,
    title: l.deleteFlatConfirmTitle(state.flat.name),
    body: l.deleteFlatConfirmBody,
    action: l.deleteFlatContinue,
    destructive: true,
  );
  if (!ok || !context.mounted) return;
  // The router takes the user to the welcome screen once the flat is gone.
  if (await confirmPermanent(context)) await run(session.deleteFlat);
}

/// An open request to delete the flat: flatmates confirm or keep the flat,
/// the requester can withdraw it. Shown on top of every tab.
class DeletionCard extends ConsumerStatefulWidget {
  const DeletionCard({super.key, this.margin = EdgeInsets.zero});

  final EdgeInsetsGeometry margin;

  @override
  ConsumerState<DeletionCard> createState() => _DeletionCardState();
}

class _DeletionCardState extends ConsumerState<DeletionCard> {
  var _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on Object catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(sessionControllerProvider).value;
    final deletion = openDeletion(state);
    if (state == null || deletion == null) return const SizedBox.shrink();

    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final session = ref.read(sessionControllerProvider.notifier);
    final mine = deletion.requestedBy == state.meId;
    final name = state.members
        .where((m) => m.id == deletion.requestedBy)
        .map((m) => m.name)
        .firstOrNull;
    final date = DateFormat.MMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(deletion.expiresAt.toLocal());

    return Padding(
      padding: widget.margin,
      child: Card(
        key: const ValueKey('deletion-card'),
        margin: EdgeInsets.zero,
        color: scheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: scheme.onErrorContainer),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.delete_outline, color: scheme.onErrorContainer),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        mine
                            ? l.deletionMineTitle
                            : l.deletionTheirsTitle(name ?? l.deletionSomeone),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  mine ? l.deletionMineBody(date) : l.deletionTheirsBody(date),
                ),
                const SizedBox(height: 12),
                if (_busy)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(8),
                      child: SizedBox.square(
                        dimension: 24,
                        child: CircularProgressIndicator(strokeWidth: 3),
                      ),
                    ),
                  )
                else if (mine)
                  Align(
                    alignment: Alignment.centerRight,
                    child: _choice(
                      context,
                      icon: Icons.undo,
                      label: l.deletionWithdraw,
                      onPressed: () => _run(session.cancelDeletion),
                    ),
                  )
                else
                  // Two equal answers: neither is the "right" one.
                  Row(
                    children: [
                      Expanded(
                        child: _choice(
                          context,
                          icon: Icons.delete_outline,
                          label: l.deletionConfirm,
                          onPressed: () async {
                            if (await confirmPermanent(context)) {
                              await _run(session.deleteFlat);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _choice(
                          context,
                          icon: Icons.home_outlined,
                          label: l.deletionKeep,
                          onPressed: () => _run(session.cancelDeletion),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 6),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _choice(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: scheme.onErrorContainer,
        side: BorderSide(color: scheme.onErrorContainer.withValues(alpha: .5)),
        minimumSize: const Size(0, 44),
      ),
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(label, overflow: TextOverflow.ellipsis),
    );
  }
}
