import 'package:flatzhare/app.dart';
import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flatzhare/features/info/application/vault_sync.dart';
import 'package:flatzhare/features/info/data/info_store.dart';
import 'package:flatzhare/features/info/domain/flat_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_linkify/flutter_linkify.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../fakes.dart';

/// Keeps the flat info in memory instead of the keystore.
class MemoryInfoStore extends InfoStore {
  MemoryInfoStore([this.info]);

  FlatInfo? info;

  @override
  Future<FlatInfo?> read() async => info;

  @override
  Future<void> write(FlatInfo info) async => this.info = info;
}

void main() {
  late MockFlatRepository repo;
  late MemoryInfoStore store;

  setUp(() {
    repo = MockFlatRepository();
    when(() => repo.hasSession()).thenAnswer((_) async => true);
    when(() => repo.cachedState()).thenAnswer((_) async => flatState());
    when(() => repo.fetch()).thenAnswer((_) async => flatState());
    store = MemoryInfoStore();
  });

  Future<void> openInfo(
    WidgetTester tester, {
    FakeVaultController Function()? vault,
    String? inviteCode = 'tulip-otter-mango-crane',
  }) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...appOverrides(repo, vault: vault, inviteCode: inviteCode),
          infoStoreProvider.overrideWithValue(store),
        ],
        child: const FlatzhareApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Flat info'));
    await tester.pumpAndSettle();
  }

  testWidgets('empty state, then add a note as one text', (tester) async {
    await openInfo(tester);
    expect(find.text('Nothing here yet'), findsOneWidget);

    await tester.tap(find.text('Add note'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      'Wi-Fi\nFlatNet / hunter22\nhttps://router.example.ch',
    );
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final saved = store.info!.entries.single;
    expect(saved.kind, InfoKind.note);
    expect(saved.title, isEmpty);
    expect(saved.text, 'Wi-Fi\nFlatNet / hunter22\nhttps://router.example.ch');
    expect(saved.updatedBy, 'me');
    expect(find.text('Nothing here yet'), findsNothing);

    // The first line is the bold title, the rest is shown with links.
    final title = tester.widget<Linkify>(find.widgetWithText(Linkify, 'Wi-Fi'));
    expect(title.style?.fontWeight, FontWeight.w700);
    expect(
      find.widgetWithText(
        Linkify,
        'FlatNet / hunter22\nhttps://router.example.ch',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a one-line note is plain text, and both kinds copy', (
    tester,
  ) async {
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    store.info = const FlatInfo(
      flatId: 'flat',
      entries: [
        InfoEntry(id: 'a', text: 'Door code 4711', updatedAt: 1),
        InfoEntry(id: 'b', text: 'Wi-Fi\nFlatNet / hunter22', updatedAt: 1),
      ],
    );
    await openInfo(tester);

    final line = tester.widget<Linkify>(
      find.widgetWithText(Linkify, 'Door code 4711'),
    );
    expect(line.style?.fontWeight, isNot(FontWeight.w700));
    final title = tester.widget<Linkify>(find.widgetWithText(Linkify, 'Wi-Fi'));
    expect(title.style?.fontWeight, FontWeight.w700);

    final copy = find.byTooltip('Copy');
    expect(copy, findsNWidgets(2));
    // Sorted by title: "Door code 4711" first.
    await tester.tap(copy.at(0));
    await tester.tap(copy.at(1));
    await tester.pump(const Duration(seconds: 3));
    expect(copied, ['Door code 4711', 'FlatNet / hunter22']);
  });

  testWidgets('an older note with a title opens as one text', (tester) async {
    store.info = const FlatInfo(
      flatId: 'flat',
      entries: [
        InfoEntry(id: 'a', title: 'Door code', text: '4711', updatedAt: 1),
      ],
    );
    await openInfo(tester);
    await tester.tap(find.text('Door code'));
    await tester.pumpAndSettle();
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, 'Door code\n4711');

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final e = store.info!.entries.single;
    expect((e.title, e.text), ('', 'Door code\n4711'));
  });

  testWidgets('another flat\'s copy is not shown', (tester) async {
    store.info = const FlatInfo(
      flatId: 'other',
      entries: [InfoEntry(id: 'a', title: 'Secret', updatedAt: 1)],
    );
    await openInfo(tester);
    expect(find.text('Secret'), findsNothing);
    expect(find.text('Nothing here yet'), findsOneWidget);
  });

  testWidgets('deleting a note asks first and leaves a tombstone', (
    tester,
  ) async {
    store.info = const FlatInfo(
      flatId: 'flat',
      entries: [
        InfoEntry(id: 'a', title: 'Door code', text: '4711', updatedAt: 1),
      ],
    );
    await openInfo(tester);
    await tester.tap(find.text('Door code'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete “Door code”?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();

    final e = store.info!.entries.single;
    expect(e.deleted, isTrue);
    expect(e.text, isEmpty);
    expect(find.text('Door code'), findsNothing);
  });

  group('flat info transfer', () {
    testWidgets('a flatmate on an empty tab can ask for the flat info', (
      tester,
    ) async {
      final vault = FakeVaultController();
      await openInfo(tester, vault: () => vault);

      await tester.tap(find.text('Get the flat info from flatmates'));
      await tester.pumpAndSettle();
      expect(find.text('Enter the address'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Bahnhofstr. 12');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();

      expect(vault.calls, contains('request Bahnhofstr. 12'));
    });

    testWidgets('the button needs another device that can send it', (
      tester,
    ) async {
      // Alone in the flat, signed in on one device: nobody could answer.
      final alone = flatState(
        members: [
          member('me', 'Anna'),
          member('jonas', 'Jonas', joined: false),
        ],
      );
      when(() => repo.cachedState()).thenAnswer((_) async => alone);
      when(() => repo.fetch()).thenAnswer((_) async => alone);
      await openInfo(tester);
      expect(find.text('Get the flat info from flatmates'), findsNothing);
    });

    testWidgets('own second device can send it', (tester) async {
      final twoDevices = flatState(
        members: [
          member('me', 'Anna', logins: 2),
          member('jonas', 'Jonas', joined: false),
        ],
      );
      when(() => repo.cachedState()).thenAnswer((_) async => twoDevices);
      when(() => repo.fetch()).thenAnswer((_) async => twoDevices);
      await openInfo(tester);
      expect(find.text('Get the flat info from flatmates'), findsOneWidget);
    });

    testWidgets('no flatmate has the app yet: says so', (tester) async {
      final vault = FakeVaultController(const VaultView(), 0);
      await openInfo(tester, vault: () => vault);

      await tester.tap(find.text('Get the flat info from flatmates'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Bahnhofstr. 12');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();

      expect(find.textContaining('None of your flatmates'), findsOneWidget);
    });

    testWidgets('a request shows the typed address and can be sent', (
      tester,
    ) async {
      final vault = FakeVaultController(
        VaultView(
          asks: [
            VaultAsk(
              request: VaultRequest(
                id: 'r1',
                memberId: 'jonas',
                deviceId: 'd2',
                pubkey: 'key',
                status: VaultRequestStatus.open,
                closedBy: null,
                ephemeral: 'e',
                box: 'b',
                createdAt: DateTime.utc(2026, 12, 7),
                expiresAt: DateTime.utc(2026, 12, 8),
              ),
              address: 'bahnhofstr 12',
              fingerprint: 'K7QF-M2XD',
            ),
          ],
        ),
      );
      await openInfo(tester, vault: () => vault);

      expect(find.text('Jonas asks for the flat info'), findsOneWidget);
      expect(find.text('Address typed: bahnhofstr 12'), findsOneWidget);
      expect(find.textContaining("Is that your flat's address?"), findsOne);
      expect(find.textContaining('K7QF-M2XD'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Send'));
      await tester.pumpAndSettle();
      expect(vault.calls, contains('approve r1'));
      expect(find.text('Jonas asks for the flat info'), findsNothing);
    });

    testWidgets('a first copy names the sender and waits for an OK', (
      tester,
    ) async {
      final vault = FakeVaultController(
        const VaultView(
          offers: [
            VaultOffer(
              id: 'e1',
              memberId: 'jonas',
              entries: 3,
              fingerprint: 'J0NA-5KEY',
            ),
          ],
        ),
      );
      await openInfo(tester, vault: () => vault);

      expect(find.text('Jonas sent you the flat info'), findsOneWidget);
      expect(find.text('3 entries'), findsOneWidget);
      expect(find.textContaining('Is Jonas one of your flatmates?'), findsOne);
      // Their device code, to compare with their Flat info tab.
      expect(find.textContaining('Device code: J0NA-5KEY'), findsOne);
      // Both answers are the same size, side by side.
      final no = tester.getRect(
        find.widgetWithText(OutlinedButton, 'Not my flatmate'),
      );
      final yes = tester.getRect(find.widgetWithText(FilledButton, 'Take it'));
      expect(no.size, yes.size);
      expect(no.top, yes.top);

      await tester.tap(find.text('Not my flatmate'));
      await tester.pumpAndSettle();
      expect(vault.calls, contains('refuse e1'));
      expect(find.text('Jonas sent you the flat info'), findsNothing);
    });

    testWidgets('a linked device says it syncs, and shows no waiting card', (
      tester,
    ) async {
      store.info = const FlatInfo(
        flatId: 'flat',
        entries: [InfoEntry(id: 'a', text: 'Door code', updatedAt: 1)],
      );
      final vault = FakeVaultController(
        VaultView(
          trusted: true,
          linked: true,
          syncedWith: ['jonas'],
          myFingerprint: 'ANNA-PH0N',
          // Its own update check, answered by a flatmate's device.
          mine: VaultRequest(
            id: 'r1',
            memberId: 'me',
            deviceId: 'd1',
            pubkey: 'key',
            status: VaultRequestStatus.open,
            closedBy: null,
            ephemeral: null,
            box: null,
            createdAt: DateTime.utc(2026, 12, 7),
            expiresAt: DateTime.utc(2026, 12, 8),
          ),
        ),
      );
      await openInfo(tester, vault: () => vault);

      expect(find.text('Synced with Jonas'), findsOne);
      expect(
        find.text('Only on devices. Your device code: ANNA-PH0N'),
        findsOne,
      );

      // The info button explains a bit more.
      await tester.tap(find.byTooltip('About flat info'));
      await tester.pumpAndSettle();
      expect(find.text('How flat info stays private'), findsOne);
      expect(find.textContaining('Waiting'), findsNothing);
      expect(find.text('Get the flat info from flatmates'), findsNothing);
    });

    testWidgets('notes that are not from the flatmates offer to get theirs', (
      tester,
    ) async {
      store.info = const FlatInfo(
        flatId: 'flat',
        entries: [InfoEntry(id: 'a', text: 'Door code', updatedAt: 1)],
      );
      final vault = FakeVaultController();
      await openInfo(tester, vault: () => vault);

      expect(find.text('Not synced'), findsOne);
      await tester.tap(find.text('Get the flat info from flatmates'));
      await tester.pumpAndSettle();
      expect(find.text('Enter the address'), findsOneWidget);
    });

    testWidgets('a new invitation code from a flatmate can be typed in', (
      tester,
    ) async {
      when(
        () => repo.adoptCode(
          any(),
          flatName: any(named: 'flatName'),
          codeRev: any(named: 'codeRev'),
        ),
      ).thenAnswer((_) async => true);
      final vault = FakeVaultController();
      await openInfo(tester, vault: () => vault, inviteCode: null);

      expect(find.text('New invitation code'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, 'tulip-otter-maple-crane'),
        'Otter Tulip Mango Crane',
      );
      await tester.tap(find.text('Use code'));
      await tester.pumpAndSettle();

      verify(
        () => repo.adoptCode(
          'otter-tulip-mango-crane',
          flatName: 'Sunny Side',
          codeRev: 1,
        ),
      ).called(1);
      expect(vault.calls, contains('getLatest'));
    });

    testWidgets('a wrong code says so', (tester) async {
      when(
        () => repo.adoptCode(
          any(),
          flatName: any(named: 'flatName'),
          codeRev: any(named: 'codeRev'),
        ),
      ).thenAnswer((_) async => false);
      await openInfo(tester, inviteCode: null);

      await tester.enterText(
        find.widgetWithText(TextField, 'tulip-otter-maple-crane'),
        'otter-tulip-mango-crane',
      );
      await tester.tap(find.text('Use code'));
      await tester.pumpAndSettle();
      expect(
        find.text("That isn't this flat's current invitation code."),
        findsOneWidget,
      );
    });
  });
}
