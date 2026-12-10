import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../storage/session_storage.dart';

/// Which Flatzhare API this device talks to. Usually the app's default
/// ([AppConfig.apiBaseUrl]); a self-hosted one is picked on the create or
/// join screen, or comes with an invite link (`/join?server=…#code`), and is
/// then kept with the session.
abstract final class ApiServer {
  /// Hosts where plain http is fine: this machine, and the Android emulator's
  /// way to reach it.
  static const _localHosts = {'localhost', '127.0.0.1', '10.0.2.2'};

  /// The API base URL for what someone typed, e.g. `flat.example.com/api`
  /// gives `https://flat.example.com/api/v1`. Null if it can't be one: not
  /// https (except on this machine), or no host.
  static String? normalize(String input) {
    var text = input.trim();
    if (text.isEmpty) return null;
    if (!text.contains('://')) text = 'https://$text';
    final uri = Uri.tryParse(text);
    if (uri == null || uri.host.isEmpty || uri.userInfo.isNotEmpty) {
      return null;
    }
    final local = _localHosts.contains(uri.host) || AppConfig.isDev;
    if (uri.scheme != 'https' && !(uri.scheme == 'http' && local)) return null;
    var path = uri.path;
    while (path.endsWith('/')) {
      path = path.substring(0, path.length - 1);
    }
    if (!path.endsWith('/v1')) path = '$path/v1';
    final port = uri.hasPort ? ':${uri.port}' : '';
    return '${uri.scheme}://${uri.host}$port$path';
  }

  /// A short label for [base]: host and path, without the scheme and `/v1`.
  static String label(String base) {
    final uri = Uri.parse(base);
    var path = uri.path;
    if (path.endsWith('/v1')) path = path.substring(0, path.length - 3);
    final port = uri.hasPort ? ':${uri.port}' : '';
    return '${uri.host}$port$path';
  }

  static bool isDefault(String? base) =>
      base == null || base == AppConfig.apiBaseUrl;
}

/// Asks [base] whether a Flatzhare API answers there (`GET /health`).
typedef ServerCheck = Future<bool> Function(String base);

Future<bool> _checkServer(String base) async {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 8),
    ),
  );
  try {
    final response = await dio.get<Object?>('$base/health');
    final data = response.data;
    return data is Map && data['status'] == 'ok' && data['api_version'] != null;
  } on Object {
    return false;
  } finally {
    dio.close();
  }
}

final serverCheckProvider = Provider<ServerCheck>((ref) => _checkServer);

/// The server this device uses now (null: the app's default).
final apiServerProvider = FutureProvider.autoDispose<String?>(
  (ref) => ref.watch(sessionStorageProvider).readServer(),
);
