import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/router/app_router.dart';
import '../../../core/ui/errors.dart';
import '../../../core/widgets/content_width.dart';
import '../../../l10n/app_localizations.dart';
import '../application/session_controller.dart';
import '../domain/flat_code.dart';

/// The flat code to share: words, QR of the join link, share + copy.
class InviteScreen extends ConsumerWidget {
  const InviteScreen({super.key, this.firstTime = false});

  /// Right after creating the flat: "Done" leads into the app.
  final bool firstTime;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final flat = ref.watch(sessionControllerProvider).value?.flat;
    if (flat == null) return const Scaffold();
    final link = flat.joinUrl;
    final shareText = link == null
        ? l.inviteShareTextNoLink(flat.code)
        : l.inviteShareText(flat.code, link);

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
              Card.filled(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: SelectableText(
                    FlatCodeFormat.pretty(flat.code),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
              if (link != null) ...[
                const SizedBox(height: 24),
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: QrImageView(
                      data: link,
                      size: 200,
                      semanticsLabel: link,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton.icon(
                icon: const Icon(Icons.share),
                label: Text(l.inviteShare),
                onPressed: () => SharePlus.instance.share(
                  ShareParams(text: shareText, subject: l.appTitle),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                icon: const Icon(Icons.copy),
                label: Text(l.inviteCopy),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: flat.code));
                  if (context.mounted) showSnack(context, l.inviteCopied);
                },
              ),
              const SizedBox(height: 12),
              TextButton(onPressed: done, child: Text(l.done)),
            ],
          ),
        ),
      ),
    );
  }
}
