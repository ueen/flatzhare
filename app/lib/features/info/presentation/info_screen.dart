import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_linkify/flutter_linkify.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/ui/errors.dart' show confirm;
import '../../../core/widgets/copy_button.dart';
import '../../../core/widgets/explainer.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import '../../shell/presentation/tab_page.dart';
import '../application/flat_info_controller.dart';
import '../application/vault_controller.dart';
import '../domain/flat_info.dart';
import 'info_sheet.dart';
import 'vault_cards.dart';

/// Tab 4: the flat's shared notes (Wi-Fi, door codes, contacts, house
/// rules), each one text whose first line is its title. Kept only on
/// members' devices, encrypted by the OS keystore; the server never sees it.
class InfoScreen extends ConsumerWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final info = ref.watch(flatInfoProvider).value;
    if (info == null) {
      return TabPage(
        slivers: [TabPage.fill(const CircularProgressIndicator())],
      );
    }
    final entries = info.visible;

    return TabPage(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          sliver: SliverList.list(
            children: [
              const VaultCards(),
              if (entries.isEmpty)
                const _Empty()
              else
                for (final e in entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _NoteCard(key: ValueKey(e.id), entry: e),
                  ),
              const SizedBox(height: 12),
              _SyncNote(hasContent: info.hasContent),
            ],
          ),
        ),
      ],
      // The empty state has its own button.
      addTooltip: entries.isEmpty ? null : l.infoNew,
      onAdd: entries.isEmpty ? null : () => _edit(context, ref),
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

/// A quiet box at the end: who the flat info syncs with, a way to get it
/// when it's not on this device yet, and this device's code.
class _SyncNote extends ConsumerWidget {
  const _SyncNote({required this.hasContent});

  final bool hasContent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final view = ref.watch(vaultControllerProvider);
    final joined = hasJoinedFlatmates(ref);
    final members = ref.watch(sessionControllerProvider).value?.members ?? [];
    final names = {for (final m in members) m.id: m.name};
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    // Notes here, but not from the flatmates (the empty state has its own
    // button to ask).
    final canAsk = hasContent && joined && !view.trusted && view.mine == null;
    final synced = [for (final id in view.syncedWith) ?names[id]];
    final code = view.myFingerprint;

    Widget row(IconData icon, Widget text) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 12),
        Expanded(child: text),
      ],
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  row(
                    synced.isEmpty ? Icons.sync_disabled : Icons.sync,
                    Text(
                      synced.isEmpty
                          ? l.infoNotSynced
                          : l.infoSyncedWith(synced.join(', ')),
                      style: style,
                    ),
                  ),
                  if (canAsk)
                    Padding(
                      padding: const EdgeInsets.only(left: 22),
                      child: TextButton(
                        onPressed: () => askFlatmates(context, ref),
                        child: Text(l.vaultAskButton),
                      ),
                    ),
                  const SizedBox(height: 8),
                  row(
                    Icons.lock_outline,
                    TextWithBold(
                      l.infoDeviceCode(code ?? '…'),
                      code ?? '',
                      style: style,
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: l.infoAboutTooltip,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.info_outline),
            onPressed: () => showExplainer(
              context,
              title: l.infoAboutTitle,
              points: [
                (Icons.lock_outline, l.infoAboutDevices),
                (Icons.sync, l.infoAboutSync),
                (Icons.key_outlined, l.infoAboutJoin),
                (Icons.fingerprint, l.infoAboutCode),
                if (kIsWeb) (Icons.public, l.infoPrivacyWeb),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
