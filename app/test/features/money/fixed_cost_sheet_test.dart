import 'package:flatzhare/app.dart';
import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../fakes.dart';

void main() {
  late MockFlatRepository repo;
  late MockMoneyRepository money;

  setUpAll(() {
    registerFallbackValue(fixedCost('x', 'x', 1));
    registerFallbackValue(
      const FixedCostRequest(title: 'x', amountCents: 1, paidBy: 'me'),
    );
  });

  setUp(() {
    repo = MockFlatRepository();
    when(() => repo.hasSession()).thenAnswer((_) async => true);
    when(() => repo.cachedState()).thenAnswer((_) async => flatState());
    when(() => repo.fetch()).thenAnswer((_) async => flatState());
    money = MockMoneyRepository();
    when(
      () => money.saveFixedCost(any(), any()),
    ).thenAnswer((_) async => fixedCost('f', 'Rent', 1));
  });

  Future<void> openFixedCosts(
    WidgetTester tester, [
    List<FixedCost> costs = const [],
  ]) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: appOverrides(
          repo,
          money: moneyOverview(fixedCosts: costs),
          moneyRepo: money,
        ),
        child: const FlatzhareApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Money'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fixed costs'));
    await tester.pumpAndSettle();
  }

  Future<void> tapIn(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String label, String text) async {
    final field = find.widgetWithText(TextField, label);
    await tester.ensureVisible(field);
    await tester.enterText(field, text);
    await tester.pumpAndSettle();
  }

  /// The row fields of one mode, in member order (Anna, Jonas).
  Finder rowField(String label, int i) =>
      find.widgetWithText(TextField, label).at(i);

  FixedCostRequest saved() =>
      verify(() => money.saveFixedCost(any(), captureAny())).captured.single
          as FixedCostRequest;

  Future<void> newRent(WidgetTester tester) async {
    await openFixedCosts(tester);
    await tester.tap(find.byTooltip('Add fixed cost'));
    await tester.pumpAndSettle();
    await type(tester, 'What for?', 'Rent');
    await type(tester, 'Amount per period', '1500');
  }

  testWidgets('by room size: live shares and the split that is sent', (
    tester,
  ) async {
    await newRent(tester);
    await tapIn(tester, find.widgetWithText(ChoiceChip, 'By room size'));
    expect(find.widgetWithText(TextField, 'Shared equally'), findsOneWidget);

    await tester.enterText(rowField('Room', 0), '20');
    await tester.enterText(rowField('Room', 1), '10');
    await tester.pumpAndSettle();
    // 750 shared equally, 750 by 20:10 m².
    expect(find.text('875.00'), findsOneWidget);
    expect(find.text('625.00'), findsOneWidget);

    await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
    final r = saved();
    expect(r.amountCents, 150000);
    expect(r.splitBetween, isNull);
    expect(r.split!.mode, CostSplitMode.area);
    expect(r.split!.equalSharePct, 50);
    expect(
      {for (final m in r.split!.members) m.memberId: m.roomM2},
      {'me': 20, 'jonas': 10},
    );
  });

  testWidgets('by room size: set by hand, and a buffer per person', (
    tester,
  ) async {
    await newRent(tester);
    await tapIn(tester, find.widgetWithText(ChoiceChip, 'By room size'));
    await tester.enterText(rowField('Room', 0), '20');
    await tester.enterText(rowField('Room', 1), '10');
    await tester.enterText(rowField('Amount', 1), '500');
    await tester.pumpAndSettle();
    // Jonas pays 500.00, so Anna pays the other 1000.00: 66.67 %.
    expect(find.text('66.67'), findsOneWidget);
    expect(find.text('set by hand'), findsOneWidget);

    // Everyone set by hand and it doesn't add up: said right away.
    await tester.enterText(rowField('Share', 0), '40');
    await tester.pumpAndSettle();
    expect(
      find.text(
        'When everyone is set by hand, the shares must add up to the amount.',
      ),
      findsOneWidget,
    );

    // A percent replaces the amount.
    await tester.enterText(rowField('Share', 1), '60');
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(rowField('Amount', 1)).controller!.text,
      isEmpty,
    );
    expect(find.textContaining('must add up'), findsNothing);

    await type(tester, 'Buffer per person', '10');
    await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
    final r = saved();
    expect(r.bufferCents, 1000);
    expect(
      {
        for (final m in r.split!.members)
          m.memberId: (m.roomM2, m.percent, m.amountCents),
      },
      {'me': (20, 40, null), 'jonas': (10, 60, null)},
    );
  });

  testWidgets('by percent: Save waits until it adds up to 100', (tester) async {
    await newRent(tester);
    await tapIn(tester, find.widgetWithText(ChoiceChip, 'By percent'));
    await tester.enterText(rowField('Share', 0), '60');
    await tester.enterText(rowField('Share', 1), '30');
    await tester.pumpAndSettle();
    expect(find.text('Together: 90.00 %'), findsOneWidget);

    await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
    expect(find.text('The percentages must add up to 100.'), findsOneWidget);
    verifyNever(() => money.saveFixedCost(any(), any()));

    await tester.enterText(rowField('Share', 1), '40');
    await tester.pumpAndSettle();
    await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
    final r = saved();
    expect(r.split!.mode, CostSplitMode.percent);
    expect(
      {for (final m in r.split!.members) m.memberId: m.percent},
      {'me': 60, 'jonas': 40},
    );
  });

  testWidgets('parts add up to the amount and are sent', (tester) async {
    await newRent(tester);
    await tapIn(tester, find.text('Break it down'));
    // The first part starts with the whole amount.
    await tester.enterText(rowField('Part', 0), 'Base rent');
    await tester.enterText(rowField('Amount', 0), '1300');
    await tapIn(tester, find.text('Add a part'));
    await tester.enterText(rowField('Part', 1), 'Heating');
    await tester.enterText(rowField('Amount', 1), '250');
    await tester.pumpAndSettle();
    expect(find.text('The sum of the parts below'), findsOneWidget);

    await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
    final r = saved();
    expect(r.amountCents, 155000);
    expect(r.split!.mode, CostSplitMode.equal);
    expect(r.parts, const [
      FixedCostPart(label: 'Base rent', amountCents: 130000),
      FixedCostPart(label: 'Heating', amountCents: 25000),
    ]);
  });

  testWidgets('the list shows the split mode and your share', (tester) async {
    await openFixedCosts(tester, [
      fixedCost(
        'f',
        'Rent',
        150000,
        split: const CostSplit(
          mode: CostSplitMode.area,
          equalSharePct: 50,
          members: [
            CostSplitMember(memberId: 'me', roomM2: 20),
            CostSplitMember(memberId: 'jonas', roomM2: 10),
          ],
        ),
        shares: const [
          ExpenseShare(memberId: 'me', shareCents: 87500),
          ExpenseShare(memberId: 'jonas', shareCents: 62500),
        ],
      ),
    ]);
    expect(find.textContaining('paid by you, by room size'), findsOneWidget);
    expect(find.text('you: 875.00'), findsOneWidget);
  });
}
