import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/router/app_router.dart';
import '../../../core/widgets/content_width.dart';
import '../../../l10n/app_localizations.dart';
import '../application/session_controller.dart';
import '../domain/flat_code.dart';

/// The invitation code to share: words with share + copy, QR of the join
/// link, and a pinned Done button.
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
                  // One gap for the edges and between code and buttons.
                  padding: const EdgeInsets.all(_gap),
                  child: Row(
                    children: [
                      Expanded(
                        child: SelectableText(
                          FlatCodeFormat.pretty(flat.code),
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
                      _CopyButton(text: flat.code, tooltip: l.inviteCopy),
                    ],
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
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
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

/// Copies [text]; the icon turns into a check for a moment instead of a toast.
class _CopyButton extends StatefulWidget {
  const _CopyButton({required this.text, required this.tooltip});

  final String text;
  final String tooltip;

  @override
  State<_CopyButton> createState() => _CopyButtonState();
}

class _CopyButtonState extends State<_CopyButton> {
  Timer? _reset;

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.text));
    if (!mounted) return;
    _reset?.cancel();
    setState(() => _reset = Timer(const Duration(seconds: 2), _clear));
  }

  void _clear() {
    if (mounted) setState(() => _reset = null);
  }

  @override
  Widget build(BuildContext context) {
    final copied = _reset != null;
    return IconButton.filledTonal(
      tooltip: widget.tooltip,
      onPressed: _copy,
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 150),
        child: Icon(copied ? Icons.check : Icons.copy, key: ValueKey(copied)),
      ),
    );
  }
}

const double _gap = 16;
