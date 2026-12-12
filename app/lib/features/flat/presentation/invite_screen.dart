import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/api/api_server.dart';
import '../../../core/config/app_config.dart';
import '../../../core/router/app_router.dart';
import '../../../core/ui/errors.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/copy_button.dart';
import '../../../l10n/app_localizations.dart';
import '../application/session_controller.dart';
import '../domain/flat_code.dart';

/// The invitation code to share: words with share + copy, QR of the join
/// link, and a pinned Done button. Only devices that made or typed the
/// current code know it (the server doesn't); others offer a new one.
class InviteScreen extends ConsumerWidget {
  const InviteScreen({super.key, this.firstTime = false});

  /// Right after creating the flat: "Done" leads into the app.
  final bool firstTime;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final flat = ref.watch(sessionControllerProvider).value?.flat;
    final invite = ref.watch(currentInviteProvider);
    if (flat == null || invite.isLoading) return const Scaffold();
    final code = invite.value?.code;

    void done() => firstTime ? context.go(Routes.todos) : context.pop();

    return Scaffold(
      appBar: AppBar(
        title: Text(firstTime ? l.inviteWelcome : l.inviteTitle),
        automaticallyImplyLeading: !firstTime,
      ),
      body: SafeArea(
        child: ContentWidth(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                l.inviteFlatName(flat.name),
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(l.inviteBody, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 24),
              if (code == null)
                const _UnknownCode()
              else
                _CodeAndQr(code: code),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: ContentWidth.phone),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: FilledButton(onPressed: done, child: Text(l.done)),
            ),
          ),
        ),
      ),
    );
  }
}

const double _gap = 16;

class _CodeAndQr extends ConsumerWidget {
  const _CodeAndQr({required this.code});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final server = ref.watch(apiServerProvider).value;
    final link = AppConfig.inviteLink(code, server: server);
    final shareText = link == null
        ? l.inviteShareTextNoLink(code)
        : l.inviteShareText(code, link);
    return Column(
      children: [
        Card.filled(
          child: Padding(
            // One gap for the edges and between code and buttons.
            padding: const EdgeInsets.all(_gap),
            child: Row(
              children: [
                Expanded(
                  child: SelectableText(
                    FlatCodeFormat.pretty(code),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                const SizedBox(width: _gap),
                IconButton.filledTonal(
                  tooltip: l.inviteShare,
                  icon: const Icon(Icons.share),
                  onPressed: () => SharePlus.instance.share(
                    ShareParams(text: shareText, subject: l.appTitle),
                  ),
                ),
                const SizedBox(width: _gap),
                // The link, which brings the server along; the code alone
                // only without a web app.
                CopyButton(
                  text: link ?? code,
                  tooltip: link == null ? l.inviteCopy : l.inviteCopyLink,
                ),
              ],
            ),
          ),
        ),
        if (!ApiServer.isDefault(server)) ...[
          const SizedBox(height: 12),
          Text(
            l.inviteServerNote(ApiServer.label(server!)),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        if (link != null) ...[
          const SizedBox(height: 24),
          Center(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: QrImageView(data: link, size: 200, semanticsLabel: link),
            ),
          ),
        ],
      ],
    );
  }
}

/// This device doesn't know the current code (it joined before the code
/// changed, or it's a new install): ask a flatmate, or make a new one.
class _UnknownCode extends ConsumerStatefulWidget {
  const _UnknownCode();

  @override
  ConsumerState<_UnknownCode> createState() => _UnknownCodeState();
}

class _UnknownCodeState extends ConsumerState<_UnknownCode> {
  bool _busy = false;

  Future<void> _rotate() async {
    final l = AppLocalizations.of(context);
    final ok = await confirm(
      context,
      title: l.rotateConfirmTitle,
      body: l.rotateConfirmBody,
      action: l.rotateConfirm,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(sessionControllerProvider.notifier).rotateCode();
    } on Object catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card.filled(
      child: Padding(
        padding: const EdgeInsets.all(_gap),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.inviteUnknownTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(l.inviteUnknownBody),
            const SizedBox(height: _gap),
            OutlinedButton.icon(
              onPressed: _busy ? null : _rotate,
              icon: _busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.autorenew),
              label: Text(_busy ? l.inviteSecuring : l.rotateAction),
            ),
          ],
        ),
      ),
    );
  }
}
