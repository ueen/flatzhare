import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/ui/errors.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/copy_button.dart';
import '../../../l10n/app_localizations.dart';
import '../application/flat_info_controller.dart';
import '../domain/flat_info.dart';
import 'info_sheet.dart';

/// Tab 4: the flat's shared notes (Wi-Fi, door codes, contacts, house
/// rules). Kept only on members' devices, encrypted by the OS keystore;
/// the server never sees it.
class InfoScreen extends ConsumerWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final info = ref.watch(flatInfoProvider).value;
    if (info == null) return const Center(child: CircularProgressIndicator());
    final entries = info.visible;

    return Scaffold(
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            if (entries.isEmpty)
              const _Empty()
            else
              for (final e in entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: e.kind == InfoKind.wifi
                      ? _WifiCard(key: ValueKey(e.id), entry: e)
                      : _NoteCard(key: ValueKey(e.id), entry: e),
                ),
            const SizedBox(height: 12),
            _AddressTile(address: info.address),
            const _FileActions(),
            const SizedBox(height: 16),
            const _PrivacyNote(),
          ],
        ),
      ),
      floatingActionButton: entries.isEmpty
          ? null
          : FloatingActionButton(
              heroTag: null,
              tooltip: l.infoNew,
              onPressed: () => _edit(context, ref),
              child: const Icon(Icons.add),
            ),
    );
  }
}

/// Opens the editor for [entry] (or a new one) and deletes on request.
Future<void> _edit(
  BuildContext context,
  WidgetRef ref, {
  InfoEntry? entry,
  InfoKind kind = InfoKind.note,
}) async {
  final delete = await showInfoSheet(context, entry: entry, kind: kind);
  if (!delete || entry == null || !context.mounted) return;
  final l = AppLocalizations.of(context);
  final ok = await confirm(
    context,
    title: l.infoDeleteTitle(_titleOf(entry)),
    body: l.infoDeleteBody,
    action: l.delete,
    destructive: true,
  );
  if (ok) await ref.read(flatInfoProvider.notifier).remove(entry.id);
}

String _titleOf(InfoEntry e) =>
    e.title.isNotEmpty ? e.title : (e.kind == InfoKind.wifi ? e.ssid : '…');

class _Empty extends ConsumerWidget {
  const _Empty();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
      child: Column(
        children: [
          Icon(
            Icons.menu_book_outlined,
            size: 56,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            l.infoEmptyTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            l.infoEmptyBody,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            icon: const Icon(Icons.wifi),
            label: Text(l.infoAddWifi),
            onPressed: () => _edit(context, ref, kind: InfoKind.wifi),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.notes),
            label: Text(l.infoAddNote),
            onPressed: () => _edit(context, ref),
          ),
        ],
      ),
    );
  }
}

/// A card's header: icon, title and trailing buttons; tapping edits.
class _CardShell extends ConsumerWidget {
  const _CardShell({
    required this.entry,
    required this.icon,
    required this.children,
    this.actions = const [],
  });

  final InfoEntry entry;
  final IconData icon;
  final List<Widget> actions;
  final List<Widget> children;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _edit(context, ref, entry: entry),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: theme.colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _titleOf(entry),
                      style: theme.textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ...actions,
                  // Keeps the header as tall as one with buttons.
                  const SizedBox(height: 48),
                ],
              ),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class _WifiCard extends StatefulWidget {
  const _WifiCard({super.key, required this.entry});

  final InfoEntry entry;

  @override
  State<_WifiCard> createState() => _WifiCardState();
}

class _WifiCardState extends State<_WifiCard> {
  bool _show = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final e = widget.entry;
    final hasPassword =
        e.security != WifiSecurity.none && e.password.isNotEmpty;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return _CardShell(
      entry: e,
      icon: Icons.wifi,
      actions: [
        IconButton(
          tooltip: l.infoQr,
          icon: const Icon(Icons.qr_code_2),
          onPressed: () => _showQr(context, e),
        ),
      ],
      children: [
        if (e.title.isNotEmpty && e.title != e.ssid)
          Padding(
            padding: const EdgeInsets.only(left: 36, bottom: 4),
            child: Text(l.infoNetwork(e.ssid), style: muted),
          ),
        Padding(
          padding: const EdgeInsets.only(left: 36),
          child: hasPassword
              ? Row(
                  children: [
                    Expanded(
                      child: Text(
                        _show ? e.password : '•' * 10,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w500,
                          letterSpacing: _show ? 0.5 : 2,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: _show ? l.infoHidePassword : l.infoShowPassword,
                      icon: Icon(
                        _show
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () => setState(() => _show = !_show),
                    ),
                    CopyButton(
                      text: e.password,
                      tooltip: l.infoCopyPassword,
                      tonal: false,
                    ),
                  ],
                )
              : Text(l.infoNoPassword, style: muted),
        ),
      ],
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({super.key, required this.entry});

  final InfoEntry entry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final e = entry;
    return _CardShell(
      entry: e,
      icon: Icons.notes,
      actions: [
        if (e.text.isNotEmpty)
          CopyButton(text: e.text, tooltip: l.infoCopy, tonal: false),
      ],
      children: [
        if (e.text.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 36, right: 8),
            child: Text(e.text, style: theme.textTheme.bodyLarge),
          ),
      ],
    );
  }
}

void _showQr(BuildContext context, InfoEntry e) {
  final l = AppLocalizations.of(context);
  showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (context) {
      final theme = Theme.of(context);
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(e.ssid, style: theme.textTheme.titleLarge),
            const SizedBox(height: 16),
            // Dark on white whatever the theme, or cameras struggle.
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: QrImageView(
                data: e.wifiQr,
                size: 220,
                semanticsLabel: l.infoQr,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l.infoQrHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _AddressTile extends ConsumerWidget {
  const _AddressTile({required this.address});

  final String address;

  Future<void> _change(BuildContext context, WidgetRef ref) async {
    final next = await showDialog<String>(
      context: context,
      builder: (_) => _AddressDialog(initial: address),
    );
    if (next == null || next == address) return;
    await ref.read(flatInfoProvider.notifier).setAddress(next);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListTile(
      leading: const Icon(Icons.location_on_outlined),
      title: Text(
        address.isEmpty ? l.infoAddressEmpty : address,
        style: address.isEmpty
            ? TextStyle(color: theme.colorScheme.onSurfaceVariant)
            : null,
      ),
      subtitle: Text(l.infoAddressLabel),
      trailing: const Icon(Icons.edit_outlined),
      onTap: () => _change(context, ref),
    );
  }
}

class _AddressDialog extends StatefulWidget {
  const _AddressDialog({required this.initial});

  final String initial;

  @override
  State<_AddressDialog> createState() => _AddressDialogState();
}

class _AddressDialogState extends State<_AddressDialog> {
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
      title: Text(l.infoAddressLabel),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 120,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          helperText: l.infoAddressHint,
          helperMaxLines: 4,
        ),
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

/// Export to and import from a JSON file (a backup, or moving to a new flat).
class _FileActions extends ConsumerWidget {
  const _FileActions();

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final ok = await confirm(
      context,
      title: l.infoExportTitle,
      body: l.infoExportBody,
      action: l.infoExport,
    );
    if (!ok) return;
    final info = await ref.read(flatInfoProvider.future);
    final bytes = utf8.encode(InfoFile.encode(info));
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: 'application/json')],
        fileNameOverrides: const ['flatzhare-info.json'],
      ),
    );
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (files.isEmpty || !context.mounted) return;
    final List<InfoEntry> entries;
    try {
      entries = InfoFile.decode(utf8.decode(await files.first.readAsBytes()));
    } on Object {
      if (context.mounted) _tell(context, l.infoImportInvalid);
      return;
    }
    final controller = ref.read(flatInfoProvider.notifier);
    final merge = await controller.preview(entries);
    if (!context.mounted) return;
    if (merge.isEmpty) {
      _tell(context, l.infoImportNothing);
      return;
    }
    final ok = await confirm(
      context,
      title: l.infoImportTitle,
      body: l.infoImportSummary(merge.added, merge.changed, merge.removed),
      action: l.infoImport,
    );
    if (ok) await controller.apply(merge);
  }

  void _tell(BuildContext context, String text) => showDialog<void>(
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    Future<void> guarded(Future<void> Function() action) async {
      try {
        await action();
      } on Object catch (e) {
        if (context.mounted) showError(context, e);
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          TextButton.icon(
            icon: const Icon(Icons.upload_outlined),
            label: Text(l.infoExport),
            onPressed: () => guarded(() => _export(context, ref)),
          ),
          const SizedBox(width: 8),
          TextButton.icon(
            icon: const Icon(Icons.download_outlined),
            label: Text(l.infoImport),
            onPressed: () => guarded(() => _import(context, ref)),
          ),
        ],
      ),
    );
  }
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lock_outline,
            size: 18,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              kIsWeb ? '${l.infoPrivacy} ${l.infoPrivacyWeb}' : l.infoPrivacy,
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}
