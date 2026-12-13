import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/settings/device_prefs.dart';
import '../../../l10n/app_localizations.dart';
import '../../cleaning/data/cleaning_repository.dart';
import '../../notifications/application/flat_notifications.dart';
import '../../sync/application/sync_controller.dart';
import '../../todos/data/todo_repository.dart';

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

/// The four tabs and the bottom navigation (each tab draws its own frame with
/// TabPage). Keeps everything fresh while the app is in the foreground: on
/// open, on resume and every 30 s, or every 5 s on the To-dos tab, so a
/// flatmate's new to-do shows up while both have the list open.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const pollInterval = Duration(seconds: 30);

  /// On the To-dos tab: close to live. The check is one small request.
  static const livePollInterval = Duration(seconds: 5);

  /// On the web with notifications on, a hidden tab still checks this
  /// often, so thank-yous arrive while another tab is in front.
  static const hiddenPollInterval = Duration(minutes: 2);

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  late final AppLifecycleListener _lifecycle;
  Timer? _timer;
  bool _hidden = false;

  bool get _onTodos => widget.shell.currentIndex == HomeTab.todos.index;

  Duration get _interval =>
      _onTodos ? HomeShell.livePollInterval : HomeShell.pollInterval;

  @override
  void initState() {
    super.initState();
    // onShow/onHide fire on every platform (on web, pause/resume never do):
    // hidden = another app or browser tab is in front.
    _lifecycle = AppLifecycleListener(
      onShow: () {
        _hidden = false;
        _refresh();
        _startTimer();
      },
      onHide: _onHide,
    );
    // Every new Putzplan and to-do list goes past the notifications
    // (thank-yous, the next reminders, new important to-dos).
    ref.listenManual(cleaningOverviewProvider, (_, next) {
      final overview = next.value;
      if (overview != null) {
        unawaited(ref.read(flatNotificationsProvider).checkCleaning(overview));
      }
    }, fireImmediately: true);
    ref.listenManual(todoListProvider, (_, next) {
      final list = next.value;
      if (list != null) {
        unawaited(ref.read(flatNotificationsProvider).checkTodos(list.items));
      }
    }, fireImmediately: true);
    _refresh();
    _startTimer();
    // Once per phone: the OS asks whether Flatzhare may notify.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_askForNotifications());
    });
  }

  Future<void> _askForNotifications() async {
    try {
      await ref.read(flatNotificationsProvider).askOnce();
    } on Object {
      // No prompt possible now; the switch in Settings still works.
    }
  }

  @override
  void didUpdateWidget(HomeShell old) {
    super.didUpdateWidget(old);
    if (_hidden || old.shell.currentIndex == widget.shell.currentIndex) return;
    // Another pace for the new tab; the To-dos tab catches up at once.
    if (_onTodos) _refresh();
    _startTimer();
  }

  void _onHide() {
    _hidden = true;
    if (kIsWeb && ref.read(devicePrefsProvider).notifications) {
      _startTimer(HomeShell.hiddenPollInterval);
    } else {
      _stopTimer();
    }
  }

  @override
  void dispose() {
    _stopTimer();
    _lifecycle.dispose();
    super.dispose();
  }

  void _startTimer([Duration? every]) {
    _timer?.cancel();
    _timer = Timer.periodic(every ?? _interval, (_) => _refresh());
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
    // Each tab draws its own app bar and content through TabPage.
    return Scaffold(
      body: widget.shell,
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
