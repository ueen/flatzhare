import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/ui/errors.dart';
import '../../../l10n/app_localizations.dart';
import '../application/flat_info_controller.dart';
import '../domain/flat_info.dart';
import 'vault_cards.dart';

/// Export the flat info to a JSON file and import one (a backup, or moving
/// to a new flat). In the settings: the tab itself syncs on its own.
class InfoBackupTiles extends ConsumerWidget {
  const InfoBackupTiles({super.key});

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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          leading: const Icon(Icons.upload_outlined),
          title: Text(l.infoExportAction),
          subtitle: Text(l.infoExportHint),
          onTap: () => guarded(() => _export(context, ref)),
        ),
        ListTile(
          leading: const Icon(Icons.download_outlined),
          title: Text(l.infoImportAction),
          subtitle: Text(l.infoImportHint),
          onTap: () => guarded(() => _import(context, ref)),
        ),
      ],
    );
  }
}
