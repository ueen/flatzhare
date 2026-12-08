import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'app.dart';
import 'core/api/api_providers.dart';
import 'core/settings/device_prefs.dart';
import 'core/storage/session_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Clean URLs on web, keeping the #code of invite links (/join#<code>).
  setUrlStrategy(PathUrlStrategy(BrowserPlatformLocation(), true));
  final info = await PackageInfo.fromPlatform();
  final storage = SessionStorage();
  final prefs = DevicePrefs.fromJson(await storage.readDevicePrefs());
  runApp(
    ProviderScope(
      // Errors are shown to the user, who decides when to retry.
      retry: (_, _) => null,
      overrides: [
        appVersionProvider.overrideWithValue(info.version),
        sessionStorageProvider.overrideWithValue(storage),
        initialDevicePrefsProvider.overrideWithValue(prefs),
      ],
      child: const FlatzhareApp(),
    ),
  );
}
