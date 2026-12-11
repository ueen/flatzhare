import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_server.dart';
import '../../../core/config/app_config.dart';
import '../../../core/storage/session_storage.dart';
import '../../../l10n/app_localizations.dart';

/// "Server: …" under the create and join forms, for self-hosters. Faint, so
/// it doesn't distract from the form; it stands out only when a server other
/// than the default is set (e.g. from an invite link), so that is never a
/// surprise.
///
/// Only creating a flat picks the server ([editable]). Joining shows it
/// read-only: the flat already lives somewhere, and a self-hosted invite
/// link brings its server along.
class ServerLink extends ConsumerWidget {
  const ServerLink({super.key, this.editable = false, this.enabled = true});

  final bool editable;
  final bool enabled;

  Future<void> _edit(BuildContext context, WidgetRef ref, String? now) async {
    final picked = await showDialog<_Pick>(
      context: context,
      builder: (_) => _ServerDialog(current: now),
    );
    if (picked == null || picked.base == now) return;
    await ref.read(sessionStorageProvider).saveServer(picked.base);
    ref.invalidate(apiServerProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final server = ref.watch(apiServerProvider).value;
    final theme = Theme.of(context);
    final custom = !ApiServer.isDefault(server);
    final label = Text(
      l.serverLabel(ApiServer.label(server ?? AppConfig.apiBaseUrl)),
    );
    const icon = Icon(Icons.dns_outlined, size: 16);
    final color = custom
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;
    return Center(
      child: Opacity(
        opacity: custom ? 1 : 0.5,
        child: editable
            ? TextButton.icon(
                key: const ValueKey('server-link'),
                style: TextButton.styleFrom(
                  foregroundColor: color,
                  textStyle: theme.textTheme.bodySmall,
                ),
                icon: icon,
                label: label,
                onPressed: enabled ? () => _edit(context, ref, server) : null,
              )
            // Same size and place as the button, just not tappable.
            : Padding(
                key: const ValueKey('server-link'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: IconTheme.merge(
                  data: IconThemeData(color: color),
                  child: DefaultTextStyle.merge(
                    style: theme.textTheme.bodySmall?.copyWith(color: color),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [icon, const SizedBox(width: 8), label],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

/// The dialog's answer: a server, or null for the default.
class _Pick {
  const _Pick(this.base);

  final String? base;
}

class _ServerDialog extends ConsumerStatefulWidget {
  const _ServerDialog({required this.current});

  final String? current;

  @override
  ConsumerState<_ServerDialog> createState() => _ServerDialogState();
}

class _ServerDialogState extends ConsumerState<_ServerDialog> {
  late final _field = TextEditingController(
    text: ApiServer.isDefault(widget.current) ? '' : widget.current,
  );
  String? _error;
  bool _checking = false;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  Future<void> _use() async {
    final l = AppLocalizations.of(context);
    // Empty: back to the default server.
    final base = _field.text.trim().isEmpty
        ? AppConfig.apiBaseUrl
        : ApiServer.normalize(_field.text);
    if (base == null) return setState(() => _error = l.serverInvalid);
    if (ApiServer.isDefault(base)) {
      return Navigator.pop(context, const _Pick(null));
    }
    setState(() {
      _checking = true;
      _error = null;
    });
    final ok = await ref.read(serverCheckProvider)(base);
    if (!mounted) return;
    if (ok) return Navigator.pop(context, _Pick(base));
    setState(() {
      _checking = false;
      _error = l.serverUnreachable;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.serverTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.serverBody),
            const SizedBox(height: 16),
            TextField(
              controller: _field,
              autofocus: true,
              enabled: !_checking,
              keyboardType: TextInputType.url,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: l.serverFieldLabel,
                hintText: ApiServer.label(AppConfig.apiBaseUrl),
                helperText: l.serverFieldHelper,
                helperMaxLines: 3,
                errorText: _error,
                errorMaxLines: 4,
              ),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              onSubmitted: (_) => _use(),
            ),
            if (_checking) ...[
              const SizedBox(height: 16),
              const LinearProgressIndicator(),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _checking ? null : () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        TextButton(
          onPressed: _checking ? null : _use,
          child: Text(l.serverUse),
        ),
      ],
    );
  }
}
