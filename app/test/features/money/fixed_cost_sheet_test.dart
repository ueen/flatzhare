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
    registerFallbackValue(flatState());
    registerFallbackValue(
      const FixedCostRequest(title: 'x', amountCents: 1, paidBy: 'me'),
    );
    registerFallbackValue(moneyOverview().fixedSplit);
    registerFallbackValue(moneyOverview().fixedSplit.split);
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
    when(
      () => money.saveFixedSplit(any(), any(), any()),
    ).thenAnswer((_) async => moneyOverview().fixedSplit);
  });

  Future<void> openFixedCosts(
    WidgetTester tester, [
    List<FixedCost> costs = const [],
    List<FixedTotal> totals = const [],
  ]) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: appOverrides(
          repo,
          money: moneyOverview(fixedCosts: costs, fixedTotals: totals),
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

  /// The split and buffer sent from the split sheet.
  (CostSplit, int) savedSplit() {
    final captured = verify(
      () => money.saveFixedSplit(any(), captureAny(), captureAny()),
    ).captured;
    return (captured[0] as CostSplit, captured[1] as int);
  }

  /// Opens the split sheet with 1500.00 rent to divide.
  Future<void> openSplit(WidgetTester tester) async {
    await openFixedCosts(tester, [fixedCost('f', 'Rent', 150000)]);
    await tester.tap(find.text("How it's split"));
    await tester.pumpAndSettle();
  }

  testWidgets('a new cost is sent with the split-equally switch', (
    tester,
  ) async {
    await openFixedCosts(tester);
    await tester.tap(find.byTooltip('Add fixed cost'));
    await tester.pumpAndSettle();
    await type(tester, 'What for?', 'Internet');
    await type(tester, 'Amount per period', '60');
    await tapIn(tester, find.text('Quarterly'));
    expect(find.text('20.00 a month'), findsOneWidget);
    await tapIn(tester, find.text('Split equally'));

    await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
    final r = saved();
    expect(r.title, 'Internet');
    expect(r.amountCents, 6000);
    expect(r.interval, FixedCostInterval.quarterly);
    expect(r.splitEqually, isTrue);
    // Nobody in particular pays it unless picked (a flat account).
    expect(r.paidBy, isNull);
  });

  testWidgets('who pays the provider can be picked, and picked away', (
    tester,
  ) async {
    await openFixedCosts(tester);
    await tester.tap(find.byTooltip('Add fixed cost'));
    await tester.pumpAndSettle();
    await type(tester, 'What for?', 'Rent');
    await type(tester, 'Amount per period', '1500');
    expect(find.text('Nobody, a flat account'), findsOneWidget);
    expect(
      find.text('Everyone pays their part into the flat account.'),
      findsOneWidget,
    );
    await tapIn(tester, find.byKey(const ValueKey('fixed-cost-payer')));
    await tapIn(tester, find.text('Jonas').last);
    expect(
      find.text("This person gets the others' shares back."),
      findsOneWidget,
    );
    await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
    expect(saved().paidBy, 'jonas');
  });

  testWidgets('by room size: live shares and the split that is sent', (
    tester,
  ) async {
    await openSplit(tester);
    expect(find.textContaining('add up to 1,500.00 a month'), findsOneWidget);
    await tapIn(tester, find.widgetWithText(ChoiceChip, 'By room size'));
    expect(find.widgetWithText(TextField, 'Shared equally'), findsOneWidget);

    await tester.enterText(rowField('Room', 0), '20');
    await tester.enterText(rowField('Room', 1), '10');
    await tester.pumpAndSettle();
    // 750 shared equally, 750 by 20:10 m².
    expect(find.text('875.00'), findsOneWidget);
    expect(find.text('625.00'), findsOneWidget);

    await type(tester, 'Buffer per person and month', '10');
    expect(find.text('885.00'), findsOneWidget);

    await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
    final (split, buffer) = savedSplit();
    expect(buffer, 1000);
    expect(split.mode, CostSplitMode.area);
    expect(split.equalSharePct, 50);
    expect(split.totalAreaM2, isNull);
    expect(
      {for (final m in split.members) m.memberId: m.roomM2},
      {'me': 20, 'jonas': 10},
    );
  });

  testWidgets('by room size: a typed share replaces the room and stands out', (
    tester,
  ) async {
    await openSplit(tester);
    await tapIn(tester, find.widgetWithText(ChoiceChip, 'By room size'));
    await tester.enterText(rowField('Room', 0), '20');
    await tester.enterText(rowField('Room', 1), '10');
    await tester.pumpAndSettle();

    TextField field(String name, String id) =>
        tester.widget<TextField>(find.byKey(ValueKey('split-$name-$id')));
    bool decides(String name, String id) =>
        field(name, id).decoration!.enabledBorder != null;

    // The rooms decide, so the rooms stand out.
    expect(decides('room', 'me'), isTrue);
    expect(decides('areaPercent', 'me'), isFalse);

    // A typed percent decides Anna's share instead: her room goes, and the
    // percent field is the one that stands out.
    await tester.enterText(
      find.byKey(const ValueKey('split-areaPercent-me')),
      '70',
    );
    await tester.pumpAndSettle();
    expect(field('room', 'me').controller!.text, isEmpty);
    expect(field('areaAmount', 'me').controller!.text, isEmpty);
    expect(decides('areaPercent', 'me'), isTrue);
    expect(decides('room', 'me'), isFalse);
    // Jonas still goes by his room.
    expect(field('room', 'jonas').controller!.text, '10');
    expect(decides('room', 'jonas'), isTrue);

    // Then an amount: the percent goes.
    await tester.enterText(
      find.byKey(const ValueKey('split-areaAmount-me')),
      '900',
    );
    await tester.pumpAndSettle();
    expect(field('areaPercent', 'me').controller!.text, isEmpty);
    expect(decides('areaAmount', 'me'), isTrue);
  });

  testWidgets('by room size: common space from the whole flat', (tester) async {
    await openSplit(tester);
    await tapIn(tester, find.widgetWithText(ChoiceChip, 'By room size'));
    await tester.enterText(rowField('Room', 0), '20');
    await tester.enterText(rowField('Room', 1), '10');
    await tapIn(tester, find.text('From flat size'));
    await type(tester, 'Whole flat', '60');
    // 30 m² of 60 are common, so half is shared equally.
    expect(
      find.text('30 m² common space, so 50 % is shared equally.'),
      findsOneWidget,
    );
    expect(find.text('875.00'), findsOneWidget);

    await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
    final (split, _) = savedSplit();
    expect(split.totalAreaM2, 60);
  });

  testWidgets('by percent: Save waits until it adds up to 100', (tester) async {
    await openSplit(tester);
    await tapIn(tester, find.widgetWithText(ChoiceChip, 'By percent'));
    await tester.enterText(rowField('Share', 0), '60');
    await tester.enterText(rowField('Share', 1), '30');
    await tester.pumpAndSettle();
    expect(find.text('Together: 90.00 %, 10.00 % missing'), findsOneWidget);

    await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
    expect(find.text('The percentages must add up to 100.'), findsOneWidget);
    verifyNever(() => money.saveFixedSplit(any(), any(), any()));

    await tester.enterText(rowField('Share', 1), '40');
    await tester.pumpAndSettle();
    await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
    final (split, _) = savedSplit();
    expect(split.mode, CostSplitMode.percent);
    expect(
      {for (final m in split.members) m.memberId: m.percent},
      {'me': 60, 'jonas': 40},
    );
  });

  testWidgets('equally: every flatmate is listed with their share', (
    tester,
  ) async {
    await openSplit(tester);
    expect(find.byKey(const ValueKey('equal-row-me')), findsOneWidget);
    expect(find.byKey(const ValueKey('equal-row-jonas')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('equal-row-jonas')),
        matching: find.text('Jonas'),
      ),
      findsOneWidget,
    );
    expect(find.text('750.00'), findsNWidgets(2));
    // Adding someone stays possible below the list.
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Add flatmate'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a flatmate added in the split sheet gets their own row', (
    tester,
  ) async {
    when(
      () => repo.addMember('Mia'),
    ).thenAnswer((_) async => member('mia', 'Mia'));
    when(() => repo.saveState(any())).thenAnswer((_) async {});
    await openSplit(tester);
    await tapIn(tester, find.widgetWithText(ChoiceChip, 'By room size'));
    expect(rowField('Room', 1), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Room'), findsNWidgets(2));

    // The screen behind the sheet has one too.
    await tapIn(
      tester,
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Add flatmate'),
      ),
    );
    await tester.enterText(
      find.widgetWithText(TextField, "A flatmate's name"),
      'Mia',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    verify(() => repo.addMember('Mia')).called(1);
    expect(find.widgetWithText(TextField, 'Room'), findsNWidgets(3));

    await tester.enterText(rowField('Room', 0), '20');
    await tester.enterText(rowField('Room', 1), '10');
    await tester.enterText(rowField('Room', 2), '10');
    await tester.pumpAndSettle();
    await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
    final (split, _) = savedSplit();
    expect(
      {for (final m in split.members) m.memberId: m.roomM2},
      {'me': 20, 'jonas': 10, 'mia': 10},
    );
  });

  testWidgets('the screen shows what everyone pays and to whom', (
    tester,
  ) async {
    await openFixedCosts(
      tester,
      [
        fixedCost('f', 'Rent', 150000),
        fixedCost('i', 'Internet', 6000, paidBy: 'jonas', splitEqually: true),
      ],
      const [
        FixedTotal(
          memberId: 'me',
          totalCents: 78000,
          bufferCents: 0,
          payTo: [PayTo(memberId: 'jonas', amountCents: 3000)],
        ),
        FixedTotal(
          memberId: 'jonas',
          totalCents: 78000,
          bufferCents: 0,
          payTo: [PayTo(memberId: 'me', amountCents: 75000)],
        ),
      ],
    );
    // The month's total heads what everyone pays, once, lined up with
    // their amounts.
    final total = find.byKey(const ValueKey('fixed-costs-total'));
    expect(find.text('Per month'), findsOneWidget);
    expect(
      find.descendant(of: total, matching: find.text('Per month')),
      findsOneWidget,
    );
    final sum = find.descendant(of: total, matching: find.text('1,560.00'));
    expect(sum, findsOneWidget);
    expect(
      tester.getTopRight(sum).dx,
      tester.getTopRight(find.text('780.00').first).dx,
    );
    expect(find.textContaining('split equally'), findsOneWidget);
    expect(
      find.text('30.00 to Jonas\ngets 750.00 from the others'),
      findsOneWidget,
    );
    expect(
      find.text('750.00 to Anna\ngets 30.00 from the others'),
      findsOneWidget,
    );
  });
}
