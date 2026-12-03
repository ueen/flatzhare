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
    registerFallbackValue(const Transfer(fromId: '', toId: '', amountCents: 1));
    registerFallbackValue(settlement('x', 'a', 'b', 1));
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
    expect(find.text('Jonas pays you 12.50'), findsNothing);
    await tester.tap(find.text('Settle up'));
    await tester.pumpAndSettle();
    expect(find.text('Jonas pays you 12.50'), findsOneWidget);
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
    expect(find.text('Payment recorded'), findsOneWidget);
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
}
