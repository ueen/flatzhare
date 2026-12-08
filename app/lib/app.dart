import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/config/app_config.dart';
import 'core/router/app_router.dart';
import 'core/settings/device_prefs.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';

class FlatzhareApp extends ConsumerWidget {
  const FlatzhareApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(devicePrefsProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: AppConfig.isDev,
      theme: AppTheme.light(prefs.palette.seed),
      darkTheme: AppTheme.dark(prefs.palette.seed),
      locale: prefs.language == null ? null : Locale(prefs.language!),
      // English unless the device (or the browser) prefers German.
      localeListResolutionCallback: (locales, _) => resolveAppLocale(locales),
      routerConfig: ref.watch(routerProvider),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
