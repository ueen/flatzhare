import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/widgets/content_width.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import '../../flat/presentation/deletion.dart';
import '../../sync/application/sync_controller.dart';

enum HomeTab { todos, cleaning, money, info }

extension HomeTabX on HomeTab {
  IconData get icon => switch (this) {
    HomeTab.todos => Icons.checklist_outlined,
    HomeTab.cleaning => Icons.cleaning_services_outlined,
    HomeTab.money => Icons.payments_outlined,
    HomeTab.info => Icons.menu_book_outlined,
  };

  IconData get selectedIcon => switch (this) {
    HomeTab.todos => Icons.checklist,
    HomeTab.cleaning => Icons.cleaning_services,
    HomeTab.money => Icons.payments,
    HomeTab.info => Icons.menu_book,
  };

  String label(AppLocalizations l) => switch (this) {
    HomeTab.todos => l.tabTodos,
    HomeTab.cleaning => l.tabCleaning,
    HomeTab.money => l.tabMoney,
    HomeTab.info => l.tabInfo,
  };
}

/// The four tabs with the flat name on top. Keeps everything fresh while the
/// app is in the foreground: on open, on resume and every 30 s.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const pollInterval = Duration(seconds: 30);

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  late final AppLifecycleListener _lifecycle;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // onShow/onHide fire on every platform (on web, pause/resume never do):
    // hidden = another app or browser tab is in front.
    _lifecycle = AppLifecycleListener(
      onShow: () {
        _refresh();
        _startTimer();
      },
      onHide: _stopTimer,
    );
    _refresh();
    _startTimer();
  }

  @override
  void dispose() {
    _stopTimer();
    _lifecycle.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(HomeShell.pollInterval, (_) => _refresh());
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  /// Background sync: errors are ignored, the cached state stays on screen.
  Future<void> _refresh() async {
    try {
      await ref.read(syncControllerProvider).sync();
    } on Object {
      // Offline or server hiccup; the next tick tries again.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    // The display name; the 4-word code is only for inviting.
    final name = ref.watch(
      sessionControllerProvider.select((s) => s.value?.flat.name),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(name ?? l.appTitle),
        actions: [
          IconButton(
            tooltip: l.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(Routes.settings),
          ),
        ],
      ),
      body: Column(
        children: [
          const ContentWidth(
            child: DeletionCard(margin: EdgeInsets.fromLTRB(12, 4, 12, 8)),
          ),
          Expanded(child: widget.shell),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: widget.shell.currentIndex,
        onDestinationSelected: (i) => widget.shell.goBranch(
          i,
          initialLocation: i == widget.shell.currentIndex,
        ),
        destinations: [
          for (final tab in HomeTab.values)
            NavigationDestination(
              icon: Icon(tab.icon),
              selectedIcon: Icon(tab.selectedIcon),
              label: tab.label(l),
            ),
        ],
      ),
    );
  }
}
