import 'package:flatzhare/app.dart';
import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flatzhare/features/money/presentation/expense_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../fakes.dart';

void main() {
  late MockFlatRepository repo;
  late MockMoneyRepository money;

  setUpAll(() {
    registerFallbackValue(const Transfer(fromId: '', toId: '', amountCents: 1));
    registerFallbackValue(settlement('x', 'a', 'b', 1));
    registerFallbackValue(expense('x', 'x', 1));
  });

  setUp(() {
    repo = MockFlatRepository();
    when(() => repo.hasSession()).thenAnswer((_) async => true);
    when(() => repo.cachedState()).thenAnswer((_) async => flatState());
    when(() => repo.fetch()).thenAnswer((_) async => flatState());
    money = MockMoneyRepository();
  });

  Future<void> pump(WidgetTester tester, MoneyOverview? overview) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: appOverrides(repo, money: overview, moneyRepo: money),
        child: const FlatzhareApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Money'));
    await tester.pumpAndSettle();
  }

  final owed = moneyOverview(
    balances: const [
      Balance(memberId: 'me', balanceCents: 1250),
      Balance(memberId: 'jonas', balanceCents: -1250),
    ],
    transfers: const [Transfer(fromId: 'jonas', toId: 'me', amountCents: 1250)],
    expenses: [expense('e', 'Groceries', 2500)],
  );

  testWidgets('no expenses yet shows the empty state', (tester) async {
    await pump(tester, moneyOverview());
    expect(find.text('No expenses yet'), findsOneWidget);
    expect(find.byTooltip('Add expense'), findsOneWidget);
  });

  testWidgets('balances, the settle-up suggestion and the expense', (
    tester,
  ) async {
    await pump(tester, owed);
    expect(find.text('Balances'), findsOneWidget);
    expect(find.text('gets back 12.50'), findsOneWidget);
    expect(find.text('owes 12.50'), findsOneWidget);
    // Settling up is folded away until tapped.
    expect(find.text('Jonas pays Anna 12.50'), findsNothing);
    await tester.tap(find.text('Settle up'));
    await tester.pumpAndSettle();
    expect(find.text('Jonas pays Anna 12.50'), findsOneWidget);
    expect(find.text('Groceries'), findsOneWidget);
    expect(find.textContaining('your share 12.50'), findsOneWidget);
  });

  testWidgets('Mark as paid asks first, then records the payment', (
    tester,
  ) async {
    when(
      () => money.settle(any()),
    ).thenAnswer((_) async => settlement('s', 'jonas', 'me', 1250));
    await pump(tester, owed);

    await tester.tap(find.text('Settle up'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Mark as paid'));
    await tester.pumpAndSettle();
    expect(find.text('Mark as paid?'), findsOneWidget);
    verifyNever(() => money.settle(any()));

    await tester.tap(find.text('Mark as paid').last);
    await tester.pumpAndSettle();
    verify(
      () => money.settle(
        const Transfer(fromId: 'jonas', toId: 'me', amountCents: 1250),
      ),
    ).called(1);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('the expense sheet splits between everyone at home', (
    tester,
  ) async {
    await pump(tester, moneyOverview());
    await tester.tap(find.byTooltip('Add expense'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), '10');
    await tester.pumpAndSettle();
    expect(find.text('5.00 each'), findsOneWidget);
  });

  Future<void> openNewExpense(
    WidgetTester tester, {
    String amount = '30',
  }) async {
    await tester.tap(find.byTooltip('Add expense'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Pizza');
    await tester.enterText(find.byType(TextField).at(1), amount);
    await tester.pumpAndSettle();
  }

  bool selected(WidgetTester tester, String id) => tester
      .widget<FilterChip>(
        find.descendant(
          of: find.byKey(ValueKey('split-chip-$id')),
          matching: find.byType(FilterChip),
        ),
      )
      .selected;

  testWidgets('long press on a person splits with only them', (tester) async {
    await pump(tester, moneyOverview());
    await openNewExpense(tester);
    expect(selected(tester, 'me'), isTrue);
    expect(selected(tester, 'jonas'), isTrue);

    await tester.longPress(find.byKey(const ValueKey('split-chip-jonas')));
    await tester.pumpAndSettle();
    expect(selected(tester, 'me'), isFalse);
    expect(selected(tester, 'jonas'), isTrue);
    expect(find.text('30.00 each'), findsOneWidget);

    // Again on the only one: everyone at home.
    await tester.longPress(find.byKey(const ValueKey('split-chip-jonas')));
    await tester.pumpAndSettle();
    expect(selected(tester, 'me'), isTrue);
    expect(find.text('15.00 each'), findsOneWidget);
  });

  testWidgets('someone away shows a plane and is left out by default', (
    tester,
  ) async {
    final away = flatState();
    final state = away.copyWith(
      members: [
        for (final m in away.members)
          m.id == 'jonas' ? m.copyWith(status: MemberStatus.away) : m,
      ],
    );
    when(() => repo.cachedState()).thenAnswer((_) async => state);
    when(() => repo.fetch()).thenAnswer((_) async => state);
    await pump(tester, moneyOverview());
    await openNewExpense(tester);
    final jonas = find.byKey(const ValueKey('split-chip-jonas'));
    expect(
      find.descendant(of: jonas, matching: find.byIcon(Icons.luggage_outlined)),
      findsOneWidget,
    );
    expect(selected(tester, 'jonas'), isFalse);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('split-chip-me')),
        matching: find.byIcon(Icons.luggage_outlined),
      ),
      findsNothing,
    );
  });

  testWidgets('split unequally: Save waits until the amounts add up', (
    tester,
  ) async {
    when(
      () => money.addExpense(
        title: any(named: 'title'),
        amountCents: any(named: 'amountCents'),
        paidBy: any(named: 'paidBy'),
        splitBetween: any(named: 'splitBetween'),
        shares: any(named: 'shares'),
        spentOn: any(named: 'spentOn'),
      ),
    ).thenAnswer((_) async => expense('n', 'Pizza', 3000));
    await pump(tester, moneyOverview());
    await openNewExpense(tester);

    await tester.tap(find.byKey(const ValueKey('split-custom')));
    await tester.pumpAndSettle();
    // It starts from the equal split.
    expect(find.widgetWithText(TextField, '15.00'), findsNWidgets(2));
    expect(find.text('Together 30.00 of 30.00'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('share-me')), '20');
    await tester.pumpAndSettle();
    expect(find.text('Together 35.00 of 30.00, 5.00 too much'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    verifyNever(
      () => money.addExpense(
        title: any(named: 'title'),
        amountCents: any(named: 'amountCents'),
        paidBy: any(named: 'paidBy'),
        splitBetween: any(named: 'splitBetween'),
        shares: any(named: 'shares'),
        spentOn: any(named: 'spentOn'),
      ),
    );

    await tester.enterText(find.byKey(const ValueKey('share-jonas')), '10');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    final captured = verify(
      () => money.addExpense(
        title: 'Pizza',
        amountCents: 3000,
        paidBy: 'me',
        splitBetween: any(named: 'splitBetween'),
        shares: captureAny(named: 'shares'),
        spentOn: any(named: 'spentOn'),
      ),
    ).captured;
    expect(captured.single, const [
      ExpenseShare(memberId: 'me', shareCents: 2000),
      ExpenseShare(memberId: 'jonas', shareCents: 1000),
    ]);
  });

  testWidgets('split by percent: adds up to 100 %, shares add up exactly', (
    tester,
  ) async {
    when(
      () => money.addExpense(
        title: any(named: 'title'),
        amountCents: any(named: 'amountCents'),
        paidBy: any(named: 'paidBy'),
        splitBetween: any(named: 'splitBetween'),
        shares: any(named: 'shares'),
        spentOn: any(named: 'spentOn'),
      ),
    ).thenAnswer((_) async => expense('n', 'Pizza', 1000));
    await pump(tester, moneyOverview());
    await openNewExpense(tester, amount: '10');

    await tester.tap(find.byKey(const ValueKey('split-custom')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('%'));
    await tester.pumpAndSettle();
    // The equal split carries over: 5.00 each is 50 % each.
    expect(find.widgetWithText(TextField, '50'), findsNWidgets(2));
    expect(find.text('Together 100 % of 100 %'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('share-me')), '66,67');
    await tester.pumpAndSettle();
    expect(
      find.text('Together 116.67 % of 100 %, 16.67 % too much'),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    verifyNever(
      () => money.addExpense(
        title: any(named: 'title'),
        amountCents: any(named: 'amountCents'),
        paidBy: any(named: 'paidBy'),
        splitBetween: any(named: 'splitBetween'),
        shares: any(named: 'shares'),
        spentOn: any(named: 'spentOn'),
      ),
    );

    await tester.enterText(find.byKey(const ValueKey('share-jonas')), '33.33');
    await tester.pumpAndSettle();
    expect(find.text('Together 100 % of 100 %'), findsOneWidget);
    // What each percentage comes to.
    expect(find.text('6.67'), findsOneWidget);
    expect(find.text('3.33'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    final captured = verify(
      () => money.addExpense(
        title: 'Pizza',
        amountCents: 1000,
        paidBy: 'me',
        splitBetween: any(named: 'splitBetween'),
        shares: captureAny(named: 'shares'),
        spentOn: any(named: 'spentOn'),
      ),
    ).captured;
    expect(captured.single, const [
      ExpenseShare(memberId: 'me', shareCents: 667),
      ExpenseShare(memberId: 'jonas', shareCents: 333),
    ]);
  });

  testWidgets('an expense is deleted from its sheet, not by swiping', (
    tester,
  ) async {
    when(() => money.deleteExpense(any())).thenAnswer((_) async {});
    await pump(tester, owed);
    expect(find.byType(Dismissible), findsNothing);

    await tester.tap(find.text('Groceries'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('expense-delete')));
    await tester.pumpAndSettle();
    expect(find.text('Delete “Groceries”?'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Delete'),
      ),
    );
    await tester.pumpAndSettle();
    verify(() => money.deleteExpense(owed.expenses.single)).called(1);
    expect(find.byType(ExpenseSheet), findsNothing);
  });

  testWidgets('an unequal expense opens with its amounts set by hand', (
    tester,
  ) async {
    final e = expense('u', 'Wine', 3000).copyWith(
      shares: const [
        ExpenseShare(memberId: 'me', shareCents: 2500),
        ExpenseShare(memberId: 'jonas', shareCents: 500),
      ],
    );
    await pump(tester, moneyOverview(expenses: [e]));
    await tester.tap(find.text('Wine'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, '25.00'), findsOneWidget);
    expect(find.widgetWithText(TextField, '5.00'), findsOneWidget);
    expect(find.text('Split equally'), findsOneWidget);
  });
}
