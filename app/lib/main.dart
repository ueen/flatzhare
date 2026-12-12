import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'app.dart';
import 'core/api/api_providers.dart';
import 'core/settings/device_prefs.dart';
import 'core/storage/session_storage.dart';
import 'features/notifications/application/background_check.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The bundled Roboto's licence, for the licences page.
  LicenseRegistry.addLicense(() async* {
    final ofl = await rootBundle.loadString('assets/fonts/roboto/OFL.txt');
    yield LicenseEntryWithLineBreaks(['Roboto'], ofl);
  });
  // Clean URLs on web, keeping the #code of invite links (/join#<code>).
  setUrlStrategy(PathUrlStrategy(BrowserPlatformLocation(), true));
  final info = await PackageInfo.fromPlatform();
  final storage = SessionStorage();
  final prefs = DevicePrefs.fromJson(await storage.readDevicePrefs());
  // Morning checks while the app is closed (Android and iOS).
  if (prefs.notifications) {
    try {
      await initBackgroundCheck(enabled: true);
    } on Object {
      // Without it, the app still checks while open.
    }
  }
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
