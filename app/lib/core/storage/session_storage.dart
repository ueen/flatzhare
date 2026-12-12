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
  static const _inviteKey = 'invite';
  static const _vaultDeviceKey = 'vault_device';
  static const _fairGuessesKey = 'fair_guesses';
  static const _cleaningSeenKey = 'cleaning_seen';
  static const _todosSeenKey = 'todos_seen';

  /// A self-hosted API's base URL; missing means the app's default.
  static const _serverKey = 'server';

  /// Language and colour (DevicePrefs). Not part of the session: they stay
  /// when the member leaves the flat.
  static const _devicePrefsKey = 'device_prefs';

  /// The flat info (Wi-Fi, codes …); written by the info feature, but it goes
  /// with the session: leaving the flat deletes it.
  static const infoKey = 'flat_info';

  final FlutterSecureStorage _storage;
  String? _token;
  bool _tokenLoaded = false;
  String? _server;
  bool _serverLoaded = false;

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

  /// The API this device uses, or null for the app's default. Picked before
  /// creating or joining a flat, and kept until the device leaves it.
  Future<String?> readServer() async {
    if (!_serverLoaded) {
      _server = await _storage.read(key: _serverKey);
      _serverLoaded = true;
    }
    return _server;
  }

  Future<void> saveServer(String? base) async {
    if (base == null) {
      await _storage.delete(key: _serverKey);
    } else {
      await _storage.write(key: _serverKey, value: base);
    }
    _server = base;
    _serverLoaded = true;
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

  /// The invitation code this device knows, with K derived from it. The
  /// server never sees either; only this device can show the code again.
  Future<StoredInvite?> readInvite() async {
    final raw = await _storage.read(key: _inviteKey);
    if (raw == null) return null;
    try {
      return StoredInvite.fromJson(jsonDecode(raw) as Map<String, Object?>);
    } on Object {
      return null;
    }
  }

  Future<void> saveInvite(StoredInvite invite) =>
      _storage.write(key: _inviteKey, value: jsonEncode(invite.toJson()));

  /// This device's key for the flat info transfer and its device id, as
  /// JSON (see VaultDeviceState). Goes with the session.
  Future<Map<String, Object?>?> readVaultDevice() async {
    final raw = await _storage.read(key: _vaultDeviceKey);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, Object?>;
    } on Object {
      return null;
    }
  }

  Future<void> saveVaultDevice(Map<String, Object?> json) =>
      _storage.write(key: _vaultDeviceKey, value: jsonEncode(json));

  /// The member's guesses of their Putzplan share (see FairGuess), as JSON.
  /// Only this device keeps them; they go with the session.
  Future<List<Map<String, Object?>>> readFairGuesses() async {
    final raw = await _storage.read(key: _fairGuessesKey);
    if (raw == null) return const [];
    try {
      return [
        for (final e in jsonDecode(raw) as List<Object?>)
          e! as Map<String, Object?>,
      ];
    } on Object {
      return const [];
    }
  }

  Future<void> saveFairGuesses(List<Map<String, Object?>> json) =>
      _storage.write(key: _fairGuessesKey, value: jsonEncode(json));

  /// What the Putzplan notifications last saw (see SeenTask), as JSON, or
  /// null before the first check. Goes with the session.
  Future<Map<String, Object?>?> readCleaningSeen() async {
    try {
      final raw = await _storage.read(key: _cleaningSeenKey);
      if (raw == null) return null;
      return jsonDecode(raw) as Map<String, Object?>;
    } on Object {
      return null;
    }
  }

  Future<void> saveCleaningSeen(Map<String, Object?> json) =>
      _storage.write(key: _cleaningSeenKey, value: jsonEncode(json));

  /// The important to-dos the notifications last saw (their ids), or null
  /// before the first check. Goes with the session.
  Future<List<String>?> readTodosSeen() async {
    try {
      final raw = await _storage.read(key: _todosSeenKey);
      if (raw == null) return null;
      return (jsonDecode(raw) as List<Object?>).cast<String>();
    } on Object {
      return null;
    }
  }

  Future<void> saveTodosSeen(List<String> ids) =>
      _storage.write(key: _todosSeenKey, value: jsonEncode(ids));

  Future<Map<String, Object?>> readDevicePrefs() async {
    try {
      final raw = await _storage.read(key: _devicePrefsKey);
      if (raw == null) return const {};
      return jsonDecode(raw) as Map<String, Object?>;
    } on Object {
      return const {};
    }
  }

  Future<void> saveDevicePrefs(Map<String, Object?> json) =>
      _storage.write(key: _devicePrefsKey, value: jsonEncode(json));

  Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _stateKey);
    await _storage.delete(key: _inviteKey);
    await _storage.delete(key: infoKey);
    await _storage.delete(key: _vaultDeviceKey);
    await _storage.delete(key: _fairGuessesKey);
    await _storage.delete(key: _cleaningSeenKey);
    await _storage.delete(key: _todosSeenKey);
    await _storage.delete(key: _serverKey);
    _token = null;
    _tokenLoaded = true;
    _server = null;
    _serverLoaded = true;
  }
}

/// The invitation code as of revision [codeRev] of the flat, and its K.
class StoredInvite {
  const StoredInvite({
    required this.code,
    required this.codeRev,
    required this.flatKey,
  });

  factory StoredInvite.fromJson(Map<String, Object?> json) => StoredInvite(
    code: json['code']! as String,
    codeRev: json['code_rev']! as int,
    flatKey: base64Url.decode(json['k']! as String),
  );

  final String code;
  final int codeRev;
  final List<int> flatKey;

  Map<String, Object?> toJson() => {
    'code': code,
    'code_rev': codeRev,
    'k': base64Url.encode(flatKey),
  };
}

final sessionStorageProvider = Provider<SessionStorage>(
  (ref) => SessionStorage(),
);
