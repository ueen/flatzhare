import 'dart:convert';

import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flatzhare/features/flat/domain/flat_backup_file.dart';
import 'package:flatzhare/features/info/domain/flat_info.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final server = FlatBackup(
    format: 'flatzhare-backup',
    version: 1,
    exportedAt: DateTime.utc(2026, 12, 10, 9),
    members: const [
      BackupMember(id: 'm1', name: 'Anna', left: false),
      BackupMember(id: 'm2', name: 'Cleo', left: true),
    ],
    flat: const BackupFlat(name: 'Sunny Side'),
    todos: const [BackupTodo(text: 'Buy soap', priority: true)],
  );
  const info = FlatInfo(
    flatId: 'f1',
    entries: [
      InfoEntry(id: 'a', title: 'Wi-Fi', text: 'secret', updatedAt: 5),
      InfoEntry(id: 'b', deleted: true, updatedAt: 6),
    ],
  );

  test('a backup holds the server part and the visible flat info', () {
    final text = FlatBackupFile.encode(server, info);
    final json = jsonDecode(text) as Map<String, Object?>;
    expect(json['format'], 'flatzhare-backup');
    expect(json['members'], hasLength(2));
    // Empty fields are left out, so the file stays readable.
    expect(text, isNot(contains('null')));
    expect((json['info']! as Map)['entries'], hasLength(1));

    final back = FlatBackupFile.decode(text);
    expect(back.server, server);
    expect(back.info.single.text, 'secret');
  });

  test('the flat info never goes to the server', () {
    final back = FlatBackupFile.decode(FlatBackupFile.encode(server, info));
    expect(jsonEncode(back.server!.toJson()), isNot(contains('secret')));
  });

  test('a flat info export from before backups is read as flat info', () {
    final back = FlatBackupFile.decode(InfoFile.encode(info));
    expect(back.server, isNull);
    expect(back.info.single.id, 'a');
  });

  test('a backup without flat info is fine', () {
    final json = jsonDecode(FlatBackupFile.encode(server, info)) as Map;
    final back = FlatBackupFile.decode(jsonEncode(json..remove('info')));
    expect(back.server!.todos!.single.text, 'Buy soap');
    expect(back.info, isEmpty);
  });

  test('anything else is refused', () {
    for (final text in [
      'not json',
      '[]',
      '{"format": "something"}',
      '{"format": "flatzhare-backup", "version": 1}',
      '{"format": "flatzhare-backup", "version": 1, "members": [], '
          '"info": {"entries": 3}}',
    ]) {
      expect(
        () => FlatBackupFile.decode(text),
        throwsFormatException,
        reason: text,
      );
    }
  });
}
