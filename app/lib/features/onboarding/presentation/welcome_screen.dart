import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/widgets/content_width.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  var _confirming = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _confirmDeleted());
  }

  /// The flat was deleted: say so once, then this is the plain landing page.
  Future<void> _confirmDeleted() async {
    if (!mounted || _confirming) return;
    if (ref.read(sessionEndProvider) != SessionEnd.flatDeleted) return;
    _confirming = true;
    final l = AppLocalizations.of(context);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        key: const ValueKey('flat-deleted'),
        icon: const Icon(Icons.delete_outline),
        title: Text(l.flatDeletedTitle),
        content: Text(l.flatDeletedBody, textAlign: TextAlign.center),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.ok),
          ),
        ],
      ),
    );
    _confirming = false;
    if (mounted) ref.read(sessionEndProvider.notifier).set(null);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    ref.listen(sessionEndProvider, (_, next) {
      if (next == SessionEnd.flatDeleted) unawaited(_confirmDeleted());
    });
    final ended = ref.watch(sessionEndProvider);
    return Scaffold(
      body: SafeArea(
        child: ContentWidth(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (ended == SessionEnd.removed)
                  Card(
                    key: const ValueKey('session-ended'),
                    margin: EdgeInsets.zero,
                    color: theme.colorScheme.secondaryContainer,
                    child: ListTile(
                      leading: const Icon(Icons.person_off_outlined),
                      title: Text(l.errorUnauthorized),
                      trailing: IconButton(
                        tooltip: l.ok,
                        icon: const Icon(Icons.close),
                        onPressed: () =>
                            ref.read(sessionEndProvider.notifier).set(null),
                      ),
                    ),
                  ),
                const Spacer(),
                Icon(
                  Icons.home_work_outlined,
                  size: 72,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 24),
                Text(
                  l.appTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.displaySmall,
                ),
                const SizedBox(height: 12),
                Text(
                  l.welcomeTagline,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
                const Spacer(),
                FilledButton(
                  // `go`, not `push`: the router must see /welcome/create to show the invite after.
                  onPressed: () => context.go(Routes.create),
                  child: Text(l.welcomeCreate),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => context.push(Routes.join),
                  child: Text(l.welcomeJoin),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
