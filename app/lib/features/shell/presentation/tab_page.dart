import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/ui/errors.dart';
import '../../../core/widgets/content_width.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import '../../flat/presentation/deletion.dart';
import '../../sync/application/sync_controller.dart';

/// The frame every tab shares, so they all look and scroll the same: the flat
/// name in an app bar that scrolls away and comes back when you scroll up,
/// pull to refresh, a phone-width column (the whole width still scrolls), the
/// card for a pending flat deletion, and an optional add button.
///
/// A tab only provides its [slivers].
class TabPage extends ConsumerWidget {
  const TabPage({super.key, required this.slivers, this.onAdd, this.addTooltip})
    : assert((onAdd == null) == (addTooltip == null));

  /// The tab's content, top to bottom. Each one is laid out in the column.
  final List<Widget> slivers;

  /// Shows the round add button when set.
  final VoidCallback? onAdd;
  final String? addTooltip;

  /// Fills the space below the app bar, for a spinner, an error or an empty
  /// state, and keeps it centred.
  static Widget fill(Widget child) =>
      // hasScrollBody: true sizes it to the remaining space without asking the
      // child for its intrinsic height (LayoutBuilders can't answer that).
      SliverFillRemaining(child: Center(child: child));

  static Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(syncControllerProvider).syncAll();
    } on Object catch (e) {
      if (context.mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    // The display name; the 4-word code is only for inviting.
    final name = ref.watch(
      sessionControllerProvider.select((s) => s.value?.flat.name),
    );
    final onAdd = this.onAdd;
    // Room to scroll the last row out from under the add button.
    final bottom = onAdd == null ? 32.0 : 96.0;

    return Scaffold(
      body: RefreshIndicator(
        edgeOffset: kToolbarHeight + MediaQuery.paddingOf(context).top,
        onRefresh: () => _refresh(context, ref),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final side = math.max(
              0.0,
              (constraints.maxWidth - ContentWidth.phone) / 2,
            );
            final content = [
              const SliverToBoxAdapter(
                child: DeletionCard(margin: EdgeInsets.fromLTRB(12, 4, 12, 8)),
              ),
              ...slivers,
            ];
            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverAppBar(
                  floating: true,
                  snap: true,
                  title: Text(name ?? l.appTitle),
                  actions: [
                    IconButton(
                      tooltip: l.settingsTitle,
                      icon: const Icon(Icons.settings_outlined),
                      onPressed: () => context.push(Routes.settings),
                    ),
                  ],
                ),
                for (final (i, sliver) in content.indexed)
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      side,
                      0,
                      side,
                      i == content.length - 1 ? bottom : 0,
                    ),
                    sliver: sliver,
                  ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: onAdd == null
          ? null
          : FloatingActionButton(
              // The tabs stay alive side by side; default hero tags would
              // clash whenever a route is pushed on top.
              heroTag: null,
              tooltip: addTooltip,
              onPressed: onAdd,
              child: const Icon(Icons.add),
            ),
    );
  }
}
