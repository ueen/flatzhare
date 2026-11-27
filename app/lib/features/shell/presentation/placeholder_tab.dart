import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/errors.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import 'home_shell.dart';

/// Stand-in for a tab whose feature lands in a later phase.
class PlaceholderTab extends ConsumerWidget {
  const PlaceholderTab({super.key, required this.tab});

  final HomeTab tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return RefreshIndicator(
      onRefresh: () async {
        try {
          await ref.read(sessionControllerProvider.notifier).refresh();
        } on Object catch (e) {
          if (context.mounted) showError(context, e);
        }
      },
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(tab.icon, size: 56, color: theme.colorScheme.outline),
                    const SizedBox(height: 16),
                    Text(
                      '${tab.label(l)}: ${l.tabComingSoon}',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l.tabComingSoonBody,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
