import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../storage/session_storage.dart';
import 'generated/export.dart';

/// The installed app version (from package_info_plus), overridden in main().
final appVersionProvider = Provider<String>((ref) => '0.0.0');

final dioProvider = Provider<Dio>((ref) {
  final storage = ref.watch(sessionStorageProvider);
  final appVersion = ref.watch(appVersionProvider);
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'X-Flatzhare-App-Version': appVersion},
    ),
  );
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        // A self-hosted server, if this device uses one.
        options.baseUrl = await storage.readServer() ?? AppConfig.apiBaseUrl;
        final token = await storage.readToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
    ),
  );
  return dio;
});

final apiProvider = Provider<FlatzhareApi>(
  (ref) => FlatzhareApi(ref.watch(dioProvider)),
);
