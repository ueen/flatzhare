import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/ui/errors.dart';
import '../../../l10n/app_localizations.dart';
import '../../info/application/flat_info_controller.dart';
import '../../info/domain/flat_info.dart';
import '../../info/presentation/vault_cards.dart';
import '../../sync/application/sync_controller.dart';
import '../data/flat_repository.dart';
import '../domain/flat_backup_file.dart';

/// Export the whole flat to a file and restore one: to-dos, cleaning plans,
/// tallies, money, the flat's settings and the flat info. No history, and
/// nothing that belongs to one device (language, colours).
class FlatBackupTiles extends ConsumerStatefulWidget {
  const FlatBackupTiles({super.key});

  @override
  ConsumerState<FlatBackupTiles> createState() => _FlatBackupTilesState();
}

class _FlatBackupTilesState extends ConsumerState<FlatBackupTiles> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    try {
      await action();
    } on Object catch (e) {
      if (mounted) showError(context, e);
    }
  }

  /// Shows progress while [work] talks to the server.
  Future<T> _working<T>(Future<T> Function() work) async {
    setState(() => _busy = true);
    try {
      return await work();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _export() async {
    final l = AppLocalizations.of(context);
    final ok = await confirm(
      context,
      title: l.backupExportTitle,
      body: l.backupExportBody,
      action: l.backupExport,
    );
    if (!ok) return;
    final server = await _working(
      () => ref.read(flatRepositoryProvider).exportBackup(),
    );
    final info = await ref.read(flatInfoProvider.future);
    final bytes = utf8.encode(FlatBackupFile.encode(server, info));
    final day = DateFormat('yyyy-MM-dd').format(DateTime.now());
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: 'application/json')],
        fileNameOverrides: ['flatzhare-backup-$day.json'],
      ),
    );
  }

  Future<void> _import() async {
    final l = AppLocalizations.of(context);
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (files.isEmpty || !mounted) return;
    final BackupContents contents;
    try {
      contents = FlatBackupFile.decode(
        utf8.decode(await files.first.readAsBytes()),
      );
    } on Object {
      if (mounted) await tell(context, l.backupImportInvalid);
      return;
    }
    if (!mounted) return;
    final server = contents.server;
    if (server == null) return _importInfo(contents.info);

    final locale = Localizations.localeOf(context).toLanguageTag();
    final from = server.exportedAt;
    final ok = await confirm(
      context,
      title: l.backupImportTitle,
      body: l.backupImportBody(
        from == null ? '?' : DateFormat.yMMMd(locale).format(from.toLocal()),
      ),
      action: l.backupImport,
      destructive: true,
    );
    if (!ok) return;
    final (result, merge) = await _working(() async {
      final result = await ref
          .read(flatRepositoryProvider)
          .restoreBackup(server);
      // Only on this device: the flat info never goes to the server.
      final info = ref.read(flatInfoProvider.notifier);
      final merge = await info.preview(contents.info);
      if (!merge.isEmpty) await info.apply(merge);
      await ref.read(syncControllerProvider).syncAll();
      return (result, merge);
    });
    if (!mounted) return;
    await tell(
      context,
      [
        l.backupRestored(
          result.todos,
          result.cleaningPlans,
          result.tallies,
          result.expenses,
          result.fixedCosts,
        ),
        if (!merge.isEmpty)
          '${l.tabInfo}: ${l.infoImportSummary(merge.added, merge.changed, merge.removed)}',
        if (result.membersAdded > 0)
          '\n${l.backupMembersAdded(result.membersAdded)}',
      ].join('\n'),
    );
  }

  /// A flat info export from before whole-flat backups: merged after a look
  /// at what it changes.
  Future<void> _importInfo(List<InfoEntry> entries) async {
    final l = AppLocalizations.of(context);
    final controller = ref.read(flatInfoProvider.notifier);
    final merge = await controller.preview(entries);
    if (!mounted) return;
    if (merge.isEmpty) return tell(context, l.infoImportNothing);
    final ok = await confirm(
      context,
      title: l.backupInfoTitle,
      body: l.infoImportSummary(merge.added, merge.changed, merge.removed),
      action: l.backupImport,
    );
    if (ok) await controller.apply(merge);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          key: const ValueKey('backup-export'),
          leading: const Icon(Icons.upload_outlined),
          title: Text(l.backupExportAction),
          subtitle: Text(l.backupExportHint),
          enabled: !_busy,
          onTap: () => _run(_export),
        ),
        ListTile(
          key: const ValueKey('backup-import'),
          leading: const Icon(Icons.settings_backup_restore),
          title: Text(l.backupImportAction),
          subtitle: Text(l.backupImportHint),
          enabled: !_busy,
          onTap: () => _run(_import),
        ),
        if (_busy) const LinearProgressIndicator(),
      ],
    );
  }
}
