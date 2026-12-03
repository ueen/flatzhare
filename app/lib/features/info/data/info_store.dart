import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/storage/session_storage.dart';
import '../domain/flat_info.dart';

/// Keeps the flat info on this device only, in the OS keystore (Keychain /
/// Keystore). On web, flutter_secure_storage encrypts into localStorage,
/// which is weaker; the tab says so. Leaving the flat deletes it
/// ([SessionStorage.clear]).
class InfoStore {
  InfoStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  Future<FlatInfo?> read() async {
    final raw = await _storage.read(key: SessionStorage.infoKey);
    if (raw == null) return null;
    try {
      return FlatInfo.fromJson(jsonDecode(raw) as Map<String, Object?>);
    } on Object {
      return null;
    }
  }

  Future<void> write(FlatInfo info) => _storage.write(
    key: SessionStorage.infoKey,
    value: jsonEncode(info.toJson()),
  );
}

final infoStoreProvider = Provider<InfoStore>((ref) => InfoStore());
