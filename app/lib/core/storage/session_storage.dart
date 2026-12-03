import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../api/generated/export.dart';

/// Keeps the member token and the last known flat state on the device.
///
/// The token lives in the OS keystore (Keychain / Keystore). On web,
/// flutter_secure_storage encrypts into localStorage, which is weaker.
class SessionStorage {
  SessionStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const _tokenKey = 'member_token';
  static const _stateKey = 'flat_state';

  /// The flat info (Wi-Fi, codes …); written by the info feature, but it goes
  /// with the session: leaving the flat deletes it.
  static const infoKey = 'flat_info';

  final FlutterSecureStorage _storage;
  String? _token;
  bool _tokenLoaded = false;

  Future<String?> readToken() async {
    if (!_tokenLoaded) {
      _token = await _storage.read(key: _tokenKey);
      _tokenLoaded = true;
    }
    return _token;
  }

  Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
    _token = token;
    _tokenLoaded = true;
  }

  Future<FlatState?> readState() async {
    final raw = await _storage.read(key: _stateKey);
    if (raw == null) return null;
    try {
      return FlatState.fromJson(jsonDecode(raw) as Map<String, Object?>);
    } on Object {
      return null;
    }
  }

  Future<void> saveState(FlatState state) =>
      _storage.write(key: _stateKey, value: jsonEncode(state.toJson()));

  Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _stateKey);
    await _storage.delete(key: infoKey);
    _token = null;
    _tokenLoaded = true;
  }
}

final sessionStorageProvider = Provider<SessionStorage>(
  (ref) => SessionStorage(),
);
