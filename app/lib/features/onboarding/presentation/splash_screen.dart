import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/web_base_io.dart'
    if (dart.library.js_interop) '../../../core/config/web_base_web.dart';
import '../../../core/ui/errors.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';

/// Shown while the session loads, or when it can't load and nothing is cached.
/// A start that hangs (network requests have time-outs, but storage in the
/// browser can get stuck) offers a reload after [slowAfter].
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  static const slowAfter = Duration(seconds: 12);

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  late final Timer _timer;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(SplashScreen.slowAfter, () {
      if (mounted) setState(() => _slow = true);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  /// In the browser a fresh page load, which also restarts the storage
  /// workers; in the apps another try.
  void _reload() {
    if (!reloadPage()) ref.invalidate(sessionControllerProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final session = ref.watch(sessionControllerProvider);
    final Widget child;
    if (session.hasError && !session.isLoading) {
      child = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.cloud_off_outlined,
            size: 48,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            errorText(l, session.error!),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => ref.invalidate(sessionControllerProvider),
            child: Text(l.retry),
          ),
        ],
      );
    } else {
      child = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          if (_slow) ...[
            const SizedBox(height: 24),
            Text(
              l.splashSlow,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(onPressed: _reload, child: Text(l.splashReload)),
          ],
        ],
      );
    }
    return Scaffold(
      body: Center(
        child: Padding(padding: const EdgeInsets.all(24), child: child),
      ),
    );
  }
}
