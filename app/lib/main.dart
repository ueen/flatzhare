import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'app.dart';
import 'core/api/api_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Clean URLs on web, keeping the #code of invite links (/join#<code>).
  setUrlStrategy(PathUrlStrategy(BrowserPlatformLocation(), true));
  final info = await PackageInfo.fromPlatform();
  runApp(
    ProviderScope(
      // Errors are shown to the user, who decides when to retry.
      retry: (_, _) => null,
      overrides: [appVersionProvider.overrideWithValue(info.version)],
      child: const FlatzhareApp(),
    ),
  );
}
