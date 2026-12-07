import 'package:flatzhare/app.dart';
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
}
