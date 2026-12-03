import 'package:flatzhare/app.dart';
import 'package:flatzhare/features/info/data/info_store.dart';
import 'package:flatzhare/features/info/domain/flat_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qr_flutter/qr_flutter.dart';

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

  Future<void> openInfo(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...appOverrides(repo),
          infoStoreProvider.overrideWithValue(store),
        ],
        child: const FlatzhareApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Flat info'));
    await tester.pumpAndSettle();
  }

  testWidgets('empty state, then add a Wi-Fi and show its QR code', (
    tester,
  ) async {
    await openInfo(tester);
    expect(find.text('Nothing here yet'), findsOneWidget);

    await tester.tap(find.text('Add Wi-Fi'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Network name'),
      'FlatNet',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Password'),
      'hunter22',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final saved = store.info!.entries.single;
    expect(saved.kind, InfoKind.wifi);
    expect(saved.ssid, 'FlatNet');
    expect(saved.password, 'hunter22');
    expect(saved.updatedBy, 'me');
    expect(find.text('Nothing here yet'), findsNothing);
    expect(find.text('FlatNet'), findsOneWidget);
    // The password stays hidden until asked for.
    expect(find.text('hunter22'), findsNothing);

    await tester.tap(find.byTooltip('QR code'));
    await tester.pumpAndSettle();
    final qr = tester.widget<QrImageView>(find.byType(QrImageView));
    expect(qr, isNotNull);
    expect(
      find.text('Scan it with the phone camera to join the network.'),
      findsOneWidget,
    );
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
}
