import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_linkify/flutter_linkify.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/ui/errors.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/copy_button.dart';
import '../../../l10n/app_localizations.dart';
import '../application/flat_info_controller.dart';
import '../application/vault_controller.dart';
import '../domain/flat_info.dart';
import 'info_sheet.dart';
import 'vault_cards.dart';

/// Tab 4: the flat's shared notes (Wi-Fi, door codes, contacts, house
/// rules), each one text whose first line is its title. Kept only on members' devices, encrypted by the OS keystore;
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
            VaultCards(address: info.address),
            if (entries.isEmpty)
              const _Empty()
            else
              for (final e in entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _NoteCard(key: ValueKey(e.id), entry: e),
                ),
            const SizedBox(height: 12),
            _AddressTile(address: info.address),
            _FileActions(hasContent: info.hasContent),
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
}) async {
  final delete = await showInfoSheet(context, entry: entry);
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

String _titleOf(InfoEntry e) => e.headline.isEmpty ? '…' : e.headline;

/// Opens a tapped link or e-mail address outside the app.
Future<void> _open(LinkableElement link) async {
  final uri = Uri.tryParse(link.url);
  if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
}

const _linkOptions = LinkifyOptions(humanize: false, defaultToHttps: true);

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
            icon: const Icon(Icons.add),
            label: Text(l.infoAddNote),
            onPressed: () => _edit(context, ref),
          ),
          // A new flatmate: the others have it already.
          if (hasJoinedFlatmates(ref) &&
              ref.watch(vaultControllerProvider).mine == null) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.key_outlined),
              label: Text(l.vaultAskButton),
              onPressed: () => askFlatmates(context, ref),
            ),
          ],
        ],
      ),
    );
  }
}

/// One note. With several lines the first is the bold title and the rest is
/// shown below; a single line is just text. Links are tappable, the copy
/// button copies the text (without the title). Tapping the card edits it.
class _NoteCard extends ConsumerWidget {
  const _NoteCard({super.key, required this.entry});

  final InfoEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final details = entry.details;
    // One line: no title, just the text.
    final single = details.isEmpty;
    final copyText = single ? entry.headline : details;
    final linkStyle = TextStyle(
      color: theme.colorScheme.primary,
      decoration: TextDecoration.underline,
      decorationColor: theme.colorScheme.primary,
    );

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
                  Icon(Icons.notes, color: theme.colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Linkify(
                      text: _titleOf(entry),
                      onOpen: _open,
                      options: _linkOptions,
                      style: single
                          ? theme.textTheme.bodyLarge
                          : theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      linkStyle: linkStyle,
                      maxLines: single ? null : 2,
                      overflow: single ? null : TextOverflow.ellipsis,
                    ),
                  ),
                  if (copyText.isNotEmpty)
                    CopyButton(
                      text: copyText,
                      tooltip: l.infoCopy,
                      tonal: false,
                    ),
                  // Keeps the header as tall as one with a button.
                  const SizedBox(height: 48),
                ],
              ),
              if (details.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 36, right: 8),
                  child: Linkify(
                    text: details,
                    onOpen: _open,
                    options: _linkOptions,
                    style: theme.textTheme.bodyLarge,
                    linkStyle: linkStyle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddressTile extends ConsumerWidget {
  const _AddressTile({required this.address});

  final String address;

  Future<void> _change(BuildContext context, WidgetRef ref) async {
    final next = await showDialog<String>(
      context: context,
      builder: (context) {
        final l = AppLocalizations.of(context);
        return AddressDialog(
          initial: address,
          title: l.infoAddressLabel,
          helper: l.infoAddressHint,
          action: l.save,
        );
      },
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

/// Export to and import from a JSON file (a backup, or moving to a new flat).
class _FileActions extends ConsumerWidget {
  const _FileActions({required this.hasContent});

  /// Whether there is something here already, so "Get latest" makes sense.
  final bool hasContent;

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
      if (context.mounted) await tell(context, l.infoImportInvalid);
      return;
    }
    final controller = ref.read(flatInfoProvider.notifier);
    final merge = await controller.preview(entries);
    if (!context.mounted) return;
    if (merge.isEmpty) {
      await tell(context, l.infoImportNothing);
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
      child: Wrap(
        spacing: 8,
        children: [
          if (hasContent && hasJoinedFlatmates(ref))
            TextButton.icon(
              icon: const Icon(Icons.sync),
              label: Text(l.vaultGetLatest),
              onPressed: () => guarded(() async {
                await ref.read(vaultControllerProvider.notifier).getLatest();
                if (context.mounted) await tell(context, l.vaultGetLatestDone);
              }),
            ),
          TextButton.icon(
            icon: const Icon(Icons.upload_outlined),
            label: Text(l.infoExport),
            onPressed: () => guarded(() => _export(context, ref)),
          ),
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
