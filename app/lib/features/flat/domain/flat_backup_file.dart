import 'dart:convert';

import '../../../core/api/generated/export.dart';
import '../../info/domain/flat_info.dart';

/// What a backup file holds: the flat's data from the server (to-dos,
/// cleaning, money, the flat's settings) and the flat info from this device.
/// Either part can be missing: an older flat info export has only [info].
class BackupContents {
  const BackupContents({this.server, this.info = const []});

  final FlatBackup? server;
  final List<InfoEntry> info;
}

/// The whole-flat backup file: readable JSON, so it can be kept, or used to
/// move the flat to another server. It is not encrypted; the app says so
/// before exporting.
///
/// It is the server's backup (`GET /v1/flat/backup`) plus an `info` section
/// with the flat info entries. The flat info never goes to the server: it
/// is taken out of the file before restoring, and merged on this device.
abstract final class FlatBackupFile {
  static const format = 'flatzhare-backup';

  static String encode(FlatBackup server, FlatInfo info) {
    final json = jsonDecode(
      jsonEncode({
        ...server.toJson(),
        'info': {
          'entries': [for (final e in info.visible) e.toJson()],
        },
      }),
    );
    return const JsonEncoder.withIndent('  ').convert(_withoutNulls(json));
  }

  /// Reads a backup, or a flat info export from before backups. Throws
  /// [FormatException] if it is neither.
  static BackupContents decode(String text) {
    final json = jsonDecode(text);
    if (json is! Map<String, Object?>) {
      throw const FormatException('not a backup');
    }
    if (json['format'] == InfoFile.format) {
      return BackupContents(info: InfoFile.decode(text));
    }
    if (json['format'] != format) {
      throw const FormatException('not a backup');
    }
    final server = Map<String, Object?>.of(json)..remove('info');
    try {
      return BackupContents(
        server: FlatBackup.fromJson(server),
        info: _entries(json['info']),
      );
    } on TypeError {
      throw const FormatException('broken backup');
    }
  }

  static List<InfoEntry> _entries(Object? info) {
    if (info == null) return const [];
    final list = info is Map<String, Object?> ? info['entries'] : null;
    if (list is! List) throw const FormatException('broken flat info');
    return [
      for (final raw in list)
        if (raw is Map<String, Object?>) InfoEntry.fromJson(raw),
    ];
  }

  /// The file leaves out empty fields, so it stays short and readable.
  static Object? _withoutNulls(Object? value) => switch (value) {
    final Map<String, Object?> map => {
      for (final MapEntry(:key, :value) in map.entries)
        if (value != null) key: _withoutNulls(value),
    },
    final List<Object?> list => [for (final v in list) _withoutNulls(v)],
    _ => value,
  };
}
