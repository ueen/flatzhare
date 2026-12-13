import 'package:flatzhare/app.dart';
import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../fakes.dart';

void main() {
  late MockFlatRepository repo;

  setUp(() {
    repo = MockFlatRepository();
    when(() => repo.hasSession()).thenAnswer((_) async => true);
    when(() => repo.cachedState()).thenAnswer((_) async => flatState());
    when(() => repo.fetch()).thenAnswer((_) async => flatState());
  });

  MoneyOverview areaOverview() => moneyOverview(
    fixedCosts: [
      fixedCost('r', 'Rent', 100000),
      fixedCost('i', 'Internet', 4000, paidBy: 'jonas', splitEqually: true),
    ],
    fixedSplit: const FixedSplit(
      split: CostSplit(
        mode: CostSplitMode.area,
        totalAreaM2: null,
        equalSharePct: 50,
        members: [
          CostSplitMember(memberId: 'me', roomM2: 20),
          CostSplitMember(memberId: 'jonas', roomM2: 10),
        ],
      ),
      bufferCents: 500,
      updatedAt: null,
      version: 1,
    ),
    fixedTotals: const [
      FixedTotal(
        memberId: 'me',
        totalCents: 60833,
        bufferCents: 500,
        payTo: [PayTo(memberId: 'jonas', amountCents: 2012)],
      ),
      FixedTotal(
        memberId: 'jonas',
        totalCents: 44167,
        bufferCents: 500,
        payTo: [PayTo(memberId: 'me', amountCents: 42155)],
      ),
    ],
  );

  testWidgets('the diagram shows how everyone\'s month adds up', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final overview = areaOverview();
    await tester.pumpWidget(
      ProviderScope(
        overrides: appOverrides(repo, money: overview),
        child: const FlatzhareApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Money'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fixed costs').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('How it adds up'));
    await tester.pumpAndSettle();

    // Common space 500.00 equally, the other 500.00 by 20 : 10 m².
    expect(find.text('Anna'), findsOneWidget);
    expect(find.text('608.33'), findsOneWidget);
    expect(find.text('Rent'), findsNWidgets(2));
    expect(find.text('583.33'), findsOneWidget);
    expect(find.text('Internet'), findsNWidgets(2));
    expect(find.text('20.00'), findsNWidgets(2));
    expect(find.text('Buffer'), findsNWidgets(2));
    expect(find.text('5.00'), findsNWidgets(2));
    // How the rent came about: half of it equally, the rest by room size.
    expect(find.text('250.00 shared equally'), findsNWidgets(2));
    expect(find.text('333.33 for the room (20 m²)'), findsOneWidget);
    // Internet is split equally, whatever the flat-wide split says.
    expect(find.text('split equally'), findsNWidgets(2));
    expect(find.text('Jonas'), findsOneWidget);
    expect(find.text('441.67'), findsOneWidget);
    expect(find.text('416.67'), findsOneWidget);
    expect(find.text('166.67 for the room (10 m²)'), findsOneWidget);
  });

  testWidgets('a cost\'s icon says whether it\'s split equally', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: appOverrides(repo, money: areaOverview()),
        child: const FlatzhareApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Money'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fixed costs').first);
    await tester.pumpAndSettle();

    Finder iconOf(String title) => find.descendant(
      of: find.widgetWithText(ListTile, title),
      matching: find.byType(Icon),
    );
    // Rent follows the split (the header's pie), Internet is split equally.
    expect(
      tester.widget<Icon>(iconOf('Rent').first).icon,
      Icons.pie_chart_outline,
    );
    expect(
      tester.widget<Icon>(iconOf('Internet').first).icon,
      Icons.view_week_outlined,
    );
  });
}
