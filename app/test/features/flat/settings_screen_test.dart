import 'package:flatzhare/app.dart';
import 'package:flatzhare/core/api/api_exception.dart';
import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flatzhare/core/settings/device_prefs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../fakes.dart';

void main() {
  late MockFlatRepository repo;

  setUpAll(() {
    registerFallbackValue(const UpdateMemberRequest());
    registerFallbackValue(flatState());
  });

  setUp(() {
    repo = MockFlatRepository();
    when(() => repo.hasSession()).thenAnswer((_) async => true);
    when(() => repo.cachedState()).thenAnswer((_) async => flatState());
    when(() => repo.fetch()).thenAnswer((_) async => flatState());
    when(() => repo.forget()).thenAnswer((_) async {});
    when(() => repo.saveState(any())).thenAnswer((_) async {});
  });

  Future<void> openSettings(
    WidgetTester tester, {
    FlatState? state,
    DevicePrefsStore? prefsStore,
    FakeNotifications? notifications,
    DevicePrefs prefs = const DevicePrefs(
      language: 'en',
      notificationsAsked: true,
    ),
  }) async {
    if (state != null) {
      when(() => repo.cachedState()).thenAnswer((_) async => state);
      when(() => repo.fetch()).thenAnswer((_) async => state);
    }
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: appOverrides(
          repo,
          prefsStore: prefsStore,
          notifications: notifications,
          prefs: prefs,
        ),
        retry: (_, _) => null,
        child: const FlatzhareApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Flat settings'));
    await tester.pumpAndSettle();
  }

  group('names', () {
    testWidgets('renaming a flatmate to a taken name keeps the dialog open', (
      tester,
    ) async {
      await openSettings(tester);
      await tester.tap(find.text('Jonas'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), ' anna ');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Someone is already called anna'), findsOne);
      expect(find.byType(AlertDialog), findsOne);
      verifyNever(
        () => repo.updateMember(any(), any(), version: any(named: 'version')),
      );

      // Typing clears the error.
      await tester.enterText(find.byType(TextField), 'Jonas B.');
      await tester.pump();
      expect(find.textContaining('Someone is already called'), findsNothing);
    });

    testWidgets('adding a flatmate with a taken name shows an error', (
      tester,
    ) async {
      await openSettings(tester);
      await tester.tap(find.text('Add flatmate'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'JONAS');
      await tester.tap(find.byTooltip('Add flatmate'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Someone is already called JONAS'), findsOne);
      verifyNever(() => repo.addMember(any()));
    });

    testWidgets('a name taken on another phone meanwhile shows an error', (
      tester,
    ) async {
      when(() => repo.addMember('Mia')).thenThrow(
        const ApiException(ApiErrorKind.conflict, code: 'name_taken'),
      );
      await openSettings(tester);
      await tester.tap(find.text('Add flatmate'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Mia');
      await tester.tap(find.byTooltip('Add flatmate'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Someone is already called Mia'), findsOne);
    });
  });

  testWidgets('a backup can be exported, after a warning', (tester) async {
    await openSettings(tester);
    await tester.scrollUntilVisible(find.text('Export a backup'), 200);
    expect(find.text('Restore a backup'), findsOne);
    await tester.tap(find.text('Export a backup'));
    await tester.pumpAndSettle();
    expect(find.text('Export a backup?'), findsOne);
    expect(find.textContaining('not encrypted'), findsOne);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Export a backup?'), findsNothing);
    verifyNever(() => repo.exportBackup());
  });

  group('this device', () {
    testWidgets('switching to German translates the app and is stored', (
      tester,
    ) async {
      final store = MemoryDevicePrefsStore();
      await openSettings(tester, prefsStore: store);
      await tester.scrollUntilVisible(find.text('Language'), 200);
      expect(find.text('English'), findsOne);
      await tester.tap(find.text('Language'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Deutsch'));
      await tester.pumpAndSettle();

      expect(store.saved?.language, 'de');
      expect(find.text('Sprache'), findsOne);
      expect(find.text('WG-Einstellungen'), findsOne);
    });

    testWidgets('by default the app follows the device language', (
      tester,
    ) async {
      final store = MemoryDevicePrefsStore();
      await openSettings(
        tester,
        prefsStore: store,
        prefs: const DevicePrefs(notificationsAsked: true),
      );
      await tester.scrollUntilVisible(find.text('Language'), 200);
      // The test device speaks English.
      expect(find.text('Device language (English)'), findsOne);
      await tester.tap(find.text('Language'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Deutsch'));
      await tester.pumpAndSettle();
      expect(store.saved?.language, 'de');

      // Back to following the device.
      await tester.tap(find.text('Sprache'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gerätesprache (English)'));
      await tester.pumpAndSettle();
      expect(store.saved, isNotNull);
      expect(store.saved?.language, isNull);
      expect(find.text('Language'), findsOne);
    });

    testWidgets('a colour recolours the app and is stored', (tester) async {
      final store = MemoryDevicePrefsStore();
      await openSettings(tester, prefsStore: store);
      final before = Theme.of(tester.element(find.text('Language')));
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('palette-violet')),
        200,
      );
      await tester.tap(find.byKey(const ValueKey('palette-violet')));
      await tester.pumpAndSettle();

      expect(store.saved?.palette, AppPalette.violet);
      expect(store.saved?.language, 'en');
      final after = Theme.of(tester.element(find.text('Language')));
      expect(after.colorScheme.primary, isNot(before.colorScheme.primary));
      expect(find.text('Violet'), findsOne);
    });
  });

  group('notifications', () {
    final toggle = find.byKey(const ValueKey('notifications-switch'));

    testWidgets('the phone app asks once and turns them on', (tester) async {
      final store = MemoryDevicePrefsStore();
      await openSettings(
        tester,
        prefsStore: store,
        prefs: const DevicePrefs(language: 'en'),
      );
      expect(store.saved?.notificationsAsked, isTrue);
      expect(store.saved?.notifications, isTrue);
      await tester.scrollUntilVisible(toggle, 200);
      expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
    });

    testWidgets('a no to the first ask stays off and is not asked again', (
      tester,
    ) async {
      final store = MemoryDevicePrefsStore();
      await openSettings(
        tester,
        prefsStore: store,
        notifications: FakeNotifications(allowed: false),
        prefs: const DevicePrefs(language: 'en'),
      );
      expect(store.saved?.notificationsAsked, isTrue);
      expect(store.saved?.notifications, isFalse);
      await tester.scrollUntilVisible(toggle, 200);
      expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
    });

    testWidgets('asked before: no new ask', (tester) async {
      final store = MemoryDevicePrefsStore();
      await openSettings(tester, prefsStore: store);
      expect(store.saved, isNull);
    });

    testWidgets('turning them on asks, stores and plans reminders', (
      tester,
    ) async {
      final store = MemoryDevicePrefsStore();
      final n = FakeNotifications();
      await openSettings(tester, prefsStore: store, notifications: n);
      await tester.scrollUntilVisible(toggle, 200);
      expect(find.text('Notifications'), findsOne);
      await tester.tap(toggle);
      await tester.pumpAndSettle();

      expect(store.saved?.notifications, isTrue);
      expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
      expect(find.textContaining('blocked'), findsNothing);

      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(store.saved?.notifications, isFalse);
      expect(n.cancelledAll, 1);
    });

    testWidgets('a no from the OS shows a hint and stays off', (tester) async {
      final store = MemoryDevicePrefsStore();
      await openSettings(
        tester,
        prefsStore: store,
        notifications: FakeNotifications(allowed: false),
      );
      await tester.scrollUntilVisible(toggle, 200);
      await tester.tap(toggle);
      await tester.pumpAndSettle();

      expect(store.saved, isNull);
      expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
      expect(find.textContaining('Notifications are blocked'), findsOne);
    });
  });

  group('delete flat', () {
    final alone = flatState(
      members: [member('me', 'Anna'), member('jonas', 'Jonas', joined: false)],
    );

    testWidgets('alone: two confirmations, then gone with a confirmation', (
      tester,
    ) async {
      when(() => repo.deleteFlat()).thenAnswer((_) async {});
      await openSettings(tester, state: alone);
      await tester.scrollUntilVisible(find.text('Delete flat'), 200);
      await tester.tap(find.text('Delete flat'));
      await tester.pumpAndSettle();
      expect(find.text('Delete Sunny Side?'), findsOne);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('This is permanent'), findsOne);
      await tester.tap(find.text('Delete for good'));
      await tester.pumpAndSettle();

      verify(() => repo.deleteFlat()).called(1);
      expect(find.byKey(const ValueKey('flat-deleted')), findsOne);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('flat-deleted')), findsNothing);
      expect(find.text('Create a flat'), findsOne);
    });

    testWidgets('alone: cancelling the last step keeps the flat', (
      tester,
    ) async {
      await openSettings(tester, state: alone);
      await tester.scrollUntilVisible(find.text('Delete flat'), 200);
      await tester.tap(find.text('Delete flat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      verifyNever(() => repo.deleteFlat());
      expect(find.text('Delete flat'), findsOne);
    });

    testWidgets('with a flatmate who joined: asks them', (tester) async {
      final asked = flatState(
        deletion: FlatDeletion(
          requestedBy: 'me',
          expiresAt: DateTime.now().toUtc().add(const Duration(days: 7)),
        ),
      );
      when(() => repo.requestDeletion()).thenAnswer((_) async => asked.flat);
      await openSettings(tester);
      await tester.scrollUntilVisible(find.text('Ask to delete the flat'), 200);
      await tester.tap(find.text('Ask to delete the flat'));
      await tester.pumpAndSettle();
      expect(find.text('Ask your flatmates?'), findsOne);
      await tester.tap(find.text('Ask'));
      await tester.pumpAndSettle();

      verify(() => repo.requestDeletion()).called(1);
      verifyNever(() => repo.deleteFlat());
      expect(find.text('You asked to delete the flat'), findsWidgets);
      expect(find.text('Withdraw'), findsWidgets);
    });
  });

  group('deletion card', () {
    FlatState requested(String by) => flatState(
      deletion: FlatDeletion(
        requestedBy: by,
        expiresAt: DateTime.now().toUtc().add(const Duration(days: 7)),
      ),
    );

    Future<void> pumpHome(WidgetTester tester, FlatState state) async {
      when(() => repo.cachedState()).thenAnswer((_) async => state);
      when(() => repo.fetch()).thenAnswer((_) async => state);
      await tester.pumpWidget(
        ProviderScope(
          overrides: appOverrides(repo),
          retry: (_, _) => null,
          child: const FlatzhareApp(),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets("a flatmate's request: keep the flat", (tester) async {
      when(
        () => repo.cancelDeletion(),
      ).thenAnswer((_) async => flatState().flat);
      await pumpHome(tester, requested('jonas'));
      expect(find.text('Jonas wants to delete the flat'), findsOne);
      await tester.tap(find.text('Keep'));
      await tester.pumpAndSettle();

      verify(() => repo.cancelDeletion()).called(1);
      expect(find.byKey(const ValueKey('deletion-card')), findsNothing);
    });

    testWidgets("a flatmate's request: confirm deletes it", (tester) async {
      when(() => repo.deleteFlat()).thenAnswer((_) async {});
      await pumpHome(tester, requested('jonas'));
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete for good'));
      await tester.pumpAndSettle();

      verify(() => repo.deleteFlat()).called(1);
      expect(find.text('Flat deleted'), findsOne);
      expect(find.textContaining('Something went wrong'), findsNothing);
    });

    testWidgets('my own request: withdraw it', (tester) async {
      when(
        () => repo.cancelDeletion(),
      ).thenAnswer((_) async => flatState().flat);
      await pumpHome(tester, requested('me'));
      expect(find.text('You asked to delete the flat'), findsOne);
      expect(find.text('Delete'), findsNothing);
      await tester.tap(find.text('Withdraw'));
      await tester.pumpAndSettle();

      verify(() => repo.cancelDeletion()).called(1);
      expect(find.byKey(const ValueKey('deletion-card')), findsNothing);
    });

    testWidgets('a lapsed request is not shown', (tester) async {
      await pumpHome(
        tester,
        flatState(
          deletion: FlatDeletion(
            requestedBy: 'jonas',
            expiresAt: DateTime.now().toUtc().subtract(
              const Duration(minutes: 1),
            ),
          ),
        ),
      );
      expect(find.byKey(const ValueKey('deletion-card')), findsNothing);
    });
  });
}
