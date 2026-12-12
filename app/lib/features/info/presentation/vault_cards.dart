import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/ui/errors.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import '../../flat/domain/flat_code.dart';
import '../application/vault_controller.dart';
import '../application/vault_sync.dart';
import '../domain/flat_info.dart' show InfoMerge;

/// Whether another device can send the flat info: a flatmate who opened the
/// app, or this member signed in somewhere else too.
bool hasJoinedFlatmates(WidgetRef ref) {
  final s = ref.watch(sessionControllerProvider).value;
  return s != null &&
      s.members.any((m) => m.id == s.meId ? m.logins > 1 : m.joined);
}

/// Asks for the address and sends the request to the flatmates' devices.
Future<void> askFlatmates(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final address = await showDialog<String>(
    context: context,
    builder: (_) => AddressDialog(
      title: l.vaultAskTitle,
      helper: l.vaultAskBody,
      action: l.vaultSend,
    ),
  );
  if (address == null || address.isEmpty || !context.mounted) return;
  try {
    final asked = await ref
        .read(vaultControllerProvider.notifier)
        .request(address);
    if (asked == 0 && context.mounted) await tell(context, l.vaultAskNobody);
  } on Object catch (e) {
    if (context.mounted) showError(context, e);
  }
}

/// A short message with an OK button.
Future<void> tell(BuildContext context, String text) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    content: Text(text),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(AppLocalizations.of(context).ok),
      ),
    ],
  ),
);

/// [text] with [bold] in bold where it appears (a device code to compare).
class TextWithBold extends StatelessWidget {
  const TextWithBold(this.text, this.bold, {super.key, this.style});

  final String text;
  final String bold;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final i = bold.isEmpty ? -1 : text.indexOf(bold);
    if (i < 0) return Text(text, style: style);
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: text.substring(0, i)),
          TextSpan(
            text: bold,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          TextSpan(text: text.substring(i + bold.length)),
        ],
      ),
    );
  }
}

/// The transfer's cards at the top of the Flat info tab: a new invitation
/// code to type, flatmates asking, this device's own request, and what just
/// came in.
class VaultCards extends ConsumerWidget {
  const VaultCards({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(vaultControllerProvider);
    final invite = ref.watch(currentInviteProvider);
    final session = ref.watch(sessionControllerProvider).value;
    final stale = session != null && invite.hasValue && invite.value == null;
    final names = {
      for (final m in session?.members ?? <Member>[]) m.id: m.name,
    };
    final mine = view.mine;

    final cards = [
      if (stale) const _StaleCodeCard(),
      for (final ask in view.asks)
        _AskCard(
          key: ValueKey(ask.request.id),
          ask: ask,
          name: names[ask.request.memberId],
        ),
      for (final offer in view.offers)
        _OfferCard(
          key: ValueKey(offer.id),
          offer: offer,
          name: names[offer.memberId],
        ),
      // A linked device's open request is only its check for updates.
      if (mine != null &&
          mine.status == VaultRequestStatus.open &&
          !view.linked)
        _WaitingCard(fingerprint: view.myFingerprint ?? ''),
      if (mine != null && mine.status == VaultRequestStatus.declined)
        const _DeclinedCard(),
      if (view.received case final r?) _ReceivedCard(merge: r),
    ];
    if (cards.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        for (final c in cards)
          Padding(padding: const EdgeInsets.only(bottom: 12), child: c),
      ],
    );
  }
}

class _VaultCard extends StatelessWidget {
  const _VaultCard({
    required this.icon,
    required this.title,
    required this.body,
    this.actions = const [],
    this.choice,
    this.tone,
  });

  final IconData icon;
  final String title;
  final List<Widget> body;
  final List<Widget> actions;

  /// Two equal buttons across the card (see [_Choice]), in place of
  /// [actions].
  final Widget? choice;
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      color: tone ?? theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...body,
            if (choice case final c?)
              Padding(padding: const EdgeInsets.fromLTRB(0, 12, 0, 8), child: c)
            else if (actions.isNotEmpty)
              Align(
                alignment: Alignment.centerRight,
                child: Wrap(spacing: 8, children: actions),
              )
            else
              const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

/// Runs [action] with a spinner in place of the buttons; errors show.
class _Busy extends StatefulWidget {
  const _Busy({required this.builder});

  final Widget Function(void Function(Future<void> Function()) run) builder;

  @override
  State<_Busy> createState() => _BusyState();
}

class _BusyState extends State<_Busy> {
  var _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    await runOrShowError(context, action);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => _busy
      ? const Padding(
          padding: EdgeInsets.all(8),
          child: SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
        )
      : widget.builder(_run);
}

/// "No" and "yes" side by side, the same size.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.no,
    required this.onNo,
    required this.yes,
    required this.onYes,
  });

  final String no;
  final Future<void> Function() onNo;
  final String yes;
  final Future<void> Function() onYes;

  @override
  Widget build(BuildContext context) {
    // The theme stretches buttons; here each takes half the row.
    const size = Size(0, 48);
    return Center(
      child: _Busy(
        builder: (run) => Row(
          spacing: 8,
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(minimumSize: size),
                onPressed: () => run(onNo),
                child: Text(no, textAlign: TextAlign.center),
              ),
            ),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(minimumSize: size),
                onPressed: () => run(onYes),
                child: Text(yes, textAlign: TextAlign.center),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AskCard extends ConsumerWidget {
  const _AskCard({super.key, required this.ask, required this.name});

  final VaultAsk ask;
  final String? name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final vault = ref.read(vaultControllerProvider.notifier);
    return _VaultCard(
      icon: Icons.key_outlined,
      title: l.vaultRequestTitle(name ?? l.vaultSomeone),
      body: [
        Text(
          l.vaultRequestTyped(ask.address),
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(l.vaultRequestCheck),
        const SizedBox(height: 4),
        TextWithBold(
          l.vaultRequestDevice(ask.fingerprint),
          ask.fingerprint,
          style: theme.textTheme.bodyMedium,
        ),
      ],
      choice: _Choice(
        no: l.vaultDecline,
        onNo: () => vault.decline(ask),
        yes: l.vaultSend,
        onYes: () => vault.approve(ask),
      ),
    );
  }
}

/// A flatmate's device sent the first copy: is it really a flatmate?
class _OfferCard extends ConsumerWidget {
  const _OfferCard({super.key, required this.offer, required this.name});

  final VaultOffer offer;
  final String? name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final vault = ref.read(vaultControllerProvider.notifier);
    final who = name ?? l.vaultSomeone;
    return _VaultCard(
      icon: Icons.mark_email_unread_outlined,
      title: l.vaultOfferTitle(who),
      body: [
        Text(l.vaultOfferEntries(offer.entries)),
        const SizedBox(height: 4),
        Text(l.vaultOfferCheck(who)),
        const SizedBox(height: 4),
        TextWithBold(l.vaultOfferDevice(offer.fingerprint), offer.fingerprint),
      ],
      choice: _Choice(
        no: l.vaultOfferRefuse,
        onNo: () => vault.refuseOffer(offer),
        yes: l.vaultOfferTake,
        onYes: () => vault.takeOffer(offer),
      ),
    );
  }
}

class _WaitingCard extends ConsumerWidget {
  const _WaitingCard({required this.fingerprint});

  final String fingerprint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return _VaultCard(
      icon: Icons.hourglass_top,
      title: l.vaultWaitingTitle,
      body: [TextWithBold(l.vaultWaitingBody(fingerprint), fingerprint)],
      actions: [
        _Busy(
          builder: (run) => TextButton(
            onPressed: () => run(
              () => ref.read(vaultControllerProvider.notifier).cancelMine(),
            ),
            child: Text(l.cancel),
          ),
        ),
      ],
    );
  }
}

class _DeclinedCard extends ConsumerWidget {
  const _DeclinedCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final vault = ref.read(vaultControllerProvider.notifier);
    return _VaultCard(
      icon: Icons.block,
      title: l.vaultDeclinedTitle,
      tone: Theme.of(context).colorScheme.errorContainer,
      body: [Text(l.vaultDeclinedBody)],
      choice: _Choice(
        no: l.cancel,
        onNo: vault.cancelMine,
        yes: l.vaultTryAgain,
        onYes: () async {
          await vault.cancelMine();
          if (context.mounted) await askFlatmates(context, ref);
        },
      ),
    );
  }
}

class _ReceivedCard extends ConsumerWidget {
  const _ReceivedCard({required this.merge});

  final InfoMerge merge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
        child: Row(
          children: [
            const Icon(Icons.sync, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                l.vaultReceived(merge.added, merge.changed, merge.removed),
              ),
            ),
            IconButton(
              tooltip: l.ok,
              icon: const Icon(Icons.close),
              onPressed: () =>
                  ref.read(vaultControllerProvider.notifier).dismissReceived(),
            ),
          ],
        ),
      ),
    );
  }
}

/// A flatmate made a new invitation code: this device needs it to keep
/// sealing and opening the flat info.
class _StaleCodeCard extends ConsumerStatefulWidget {
  const _StaleCodeCard();

  @override
  ConsumerState<_StaleCodeCard> createState() => _StaleCodeCardState();
}

class _StaleCodeCardState extends ConsumerState<_StaleCodeCard> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _use() async {
    final l = AppLocalizations.of(context);
    final code = FlatCodeFormat.tryNormalize(_controller.text);
    if (code == null) {
      setState(() => _error = l.vaultStaleWrong);
      return;
    }
    final ok = await ref
        .read(sessionControllerProvider.notifier)
        .adoptCode(code);
    if (!mounted) return;
    if (!ok) {
      setState(() => _error = l.vaultStaleWrong);
      return;
    }
    await ref.read(vaultControllerProvider.notifier).getLatest();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _VaultCard(
      icon: Icons.vpn_key_outlined,
      title: l.vaultStaleTitle,
      body: [
        Text(l.vaultStaleBody),
        const SizedBox(height: 8),
        TextField(
          controller: _controller,
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(
            hintText: 'tulip-otter-maple-crane',
            errorText: _error,
          ),
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
        ),
      ],
      actions: [
        _Busy(
          builder: (run) => FilledButton(
            onPressed: () => run(_use),
            child: Text(l.vaultStaleUse),
          ),
        ),
      ],
    );
  }
}

/// Asks a new flatmate for the flat's address.
class AddressDialog extends StatefulWidget {
  const AddressDialog({
    super.key,
    required this.title,
    required this.helper,
    required this.action,
  });

  final String title;
  final String helper;
  final String action;

  @override
  State<AddressDialog> createState() => _AddressDialogState();
}

class _AddressDialogState extends State<AddressDialog> {
  late final _controller = TextEditingController();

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
        maxLength: 120,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          helperText: widget.helper,
          helperMaxLines: 4,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        TextButton(onPressed: _submit, child: Text(widget.action)),
      ],
    );
  }
}
