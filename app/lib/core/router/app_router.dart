import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/cleaning/presentation/cleaning_history_screen.dart';
import '../../features/cleaning/presentation/cleaning_screen.dart';
import '../../features/flat/application/session_controller.dart';
import '../../features/flat/presentation/invite_screen.dart';
import '../../features/flat/presentation/settings_screen.dart';
import '../../features/info/presentation/info_screen.dart';
import '../../features/money/presentation/fixed_costs_chart_screen.dart';
import '../../features/money/presentation/fixed_costs_screen.dart';
import '../../features/money/presentation/money_history_screen.dart';
import '../../features/money/presentation/money_screen.dart';
import '../../features/onboarding/presentation/create_flat_screen.dart';
import '../../features/onboarding/presentation/join_flat_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/onboarding/presentation/welcome_screen.dart';
import '../../features/shell/presentation/home_shell.dart';
import '../../features/todos/presentation/todos_screen.dart';
import '../api/api_exception.dart';

abstract final class Routes {
  static const splash = '/splash';
  static const welcome = '/welcome';

  /// Under welcome, so `go` keeps a back button and redirects see the real location.
  static const create = '/welcome/create';
  static const join = '/join';
  static const invite = '/invite';
  static const settings = '/settings';
  static const fixedCosts = '/fixed-costs';
  static const fixedCostsChart = '/fixed-costs/chart';
  static const moneyHistory = '/money-history';
  static const cleaningHistory = '/cleaning-history';
  static const todos = '/todos';
  static const cleaning = '/cleaning';
  static const money = '/money';
  static const info = '/info';
}

/// Where the session state says the user may be.
///
/// Pure, so it is unit-tested without a widget tree.
@visibleForTesting
String? redirectFor(AsyncValue<Object?> session, Uri uri) {
  final path = uri.path;
  final onboarding =
      path == Routes.welcome ||
      path == Routes.create ||
      path == Routes.join ||
      path.startsWith('${Routes.join}/');

  // An app that is too old stops at the splash, even with a cached flat.
  final tooOld =
      session.error is ApiException &&
      (session.error! as ApiException).kind == ApiErrorKind.updateRequired;
  if (!session.hasValue || tooOld) {
    // Still loading, or failed with nothing cached: the splash shows progress or the error.
    if (path == Routes.splash) return null;
    final from = path == '/'
        ? ''
        : '?from=${Uri.encodeComponent(uri.removeFragment().toString())}';
    // An invite code after the # stays there: never in a query string, which
    // the browser would send to the server on a reload.
    final fragment = uri.hasFragment ? '#${uri.fragment}' : '';
    return '${Routes.splash}$from$fragment';
  }

  final inFlat = session.value != null;
  if (path == Routes.splash) {
    // Loaded: continue to where the user was heading (e.g. a /join#<code> link).
    var from = Uri.tryParse(uri.queryParameters['from'] ?? '');
    if (from == null || from.path.isEmpty || from.path == Routes.splash) {
      return inFlat ? Routes.todos : Routes.welcome;
    }
    if (uri.hasFragment) from = from.replace(fragment: uri.fragment);
    return redirectFor(session, from) ?? from.toString();
  }
  if (!inFlat) {
    return onboarding ? null : Routes.welcome;
  }
  // Just created a flat: show the code to share first.
  if (path == Routes.create) return '${Routes.invite}?welcome=1';
  if (onboarding || path == '/') return Routes.todos;
  return null;
}

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final routerProvider = Provider<GoRouter>((ref) {
  // Re-runs redirects whenever the session changes (joined, left, removed).
  final refresh = ValueNotifier<int>(0);
  ref
    ..listen(sessionControllerProvider, (_, _) => refresh.value++)
    ..onDispose(refresh.dispose);

  final router = GoRouter(
    navigatorKey: _rootKey,
    initialLocation: Routes.todos,
    refreshListenable: refresh,
    redirect: (context, state) =>
        redirectFor(ref.read(sessionControllerProvider), state.uri),
    routes: [
      GoRoute(path: '/', redirect: (_, _) => Routes.todos),
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: Routes.welcome,
        builder: (_, _) => const WelcomeScreen(),
        routes: [
          GoRoute(path: 'create', builder: (_, _) => const CreateFlatScreen()),
        ],
      ),
      GoRoute(
        path: Routes.join,
        // The code comes after the #, so it never reaches a server.
        builder: (_, state) => JoinFlatScreen(
          initialCode: state.uri.fragment.isEmpty ? null : state.uri.fragment,
          initialServer: state.uri.queryParameters['server'],
        ),
        routes: [
          // Older links: /join/<code>.
          GoRoute(
            path: ':code',
            builder: (_, state) =>
                JoinFlatScreen(initialCode: state.pathParameters['code']),
          ),
        ],
      ),
      GoRoute(
        path: Routes.invite,
        builder: (_, state) => InviteScreen(
          firstTime: state.uri.queryParameters['welcome'] == '1',
        ),
      ),
      GoRoute(path: Routes.settings, builder: (_, _) => const SettingsScreen()),
      GoRoute(
        path: Routes.fixedCosts,
        builder: (_, _) => const FixedCostsScreen(),
      ),
      GoRoute(
        path: Routes.fixedCostsChart,
        builder: (_, _) => const FixedCostsChartScreen(),
      ),
      GoRoute(
        path: Routes.moneyHistory,
        builder: (_, _) => const MoneyHistoryScreen(),
      ),
      GoRoute(
        path: Routes.cleaningHistory,
        builder: (_, _) => const CleaningHistoryScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => HomeShell(shell: shell),
        branches: [
          for (final (path, tab) in [
            (Routes.todos, HomeTab.todos),
            (Routes.cleaning, HomeTab.cleaning),
            (Routes.money, HomeTab.money),
            (Routes.info, HomeTab.info),
          ])
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: path,
                  builder: (_, _) => switch (tab) {
                    HomeTab.todos => const TodosScreen(),
                    HomeTab.cleaning => const CleaningScreen(),
                    HomeTab.money => const MoneyScreen(),
                    HomeTab.info => const InfoScreen(),
                  },
                ),
              ],
            ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
