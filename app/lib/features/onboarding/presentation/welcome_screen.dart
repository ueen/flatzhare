import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/widgets/content_width.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ended = ref.watch(sessionEndProvider);
    return Scaffold(
      body: SafeArea(
        child: ContentWidth(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (ended != null)
                  Card(
                    key: const ValueKey('session-ended'),
                    margin: EdgeInsets.zero,
                    color: theme.colorScheme.secondaryContainer,
                    child: ListTile(
                      leading: Icon(
                        ended == SessionEnd.flatDeleted
                            ? Icons.delete_outline
                            : Icons.person_off_outlined,
                      ),
                      title: Text(
                        ended == SessionEnd.flatDeleted
                            ? l.errorFlatDeleted
                            : l.errorUnauthorized,
                      ),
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
