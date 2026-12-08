import 'package:flatzhare/app.dart';
import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flatzhare/features/cleaning/presentation/cleaning_format.dart';
import 'package:flatzhare/features/cleaning/presentation/cleaning_history_screen.dart';
import 'package:flatzhare/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../fakes.dart';

CleaningHistory history({
  List<CleaningHistoryEntry> entries = const [],
  List<CleaningShare>? shares,
  List<Person> people = people,
}) => CleaningHistory(
  from: '2026-10-31',
  to: '2026-11-27',
  entries: entries,
  shares:
      shares ??
      [
        for (final p in people)
          CleaningShare(memberId: p.id, done: 0, effort: 0, fairEffort: 0),
      ],
  people: people,
);

CleaningHistoryEntry entry(
  String id,
  String task,
  String memberId, {
  String plan = 'Flat',
  String doneOn = '2026-11-27',
  bool small = false,
  String? forMemberId,
}) => CleaningHistoryEntry(
  id: id,
  planName: plan,
  taskName: task,
  memberId: memberId,
  doneOn: doneOn,
  small: small,
  forMemberId: forMemberId,
);

void main() {
  late MockFlatRepository repo;
  late MockCleaningRepository cleaningRepo;

  setUp(() {
    repo = MockFlatRepository();
    cleaningRepo = MockCleaningRepository();
    when(() => repo.hasSession()).thenAnswer((_) async => true);
    when(() => repo.cachedState()).thenAnswer((_) async => flatState());
    when(() => repo.fetch()).thenAnswer((_) async => flatState());
  });

  Future<void> openHistory(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: appOverrides(
          repo,
          cleaning: cleaningOverview(
            plans: [
              cleaningPlan('p', 'Flat', [cleaningTask('t', 'Kitchen')]),
            ],
          ),
          cleaningRepo: cleaningRepo,
        ),
        child: const FlatzhareApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cleaning'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('History'));
    await tester.pumpAndSettle();
  }

  final twoTasks = history(
    entries: [
      entry('c1', 'Bathroom', 'me', forMemberId: 'jonas'),
      entry('c2', 'Trash', 'jonas', doneOn: '2026-11-26', small: true),
    ],
    shares: const [
      CleaningShare(memberId: 'me', done: 1, effort: 3, fairEffort: 2),
      CleaningShare(memberId: 'jonas', done: 1, effort: 1, fairEffort: 2),
    ],
  );

  group('Putzplan history', () {
    testWidgets('shows who did what and everyone\'s share', (tester) async {
      when(() => cleaningRepo.history(28)).thenAnswer((_) async => twoTasks);
      await openHistory(tester);

      expect(find.text('Who did what'), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
      expect(find.text('2 tasks'), findsOneWidget);
      expect(find.text('Anna (you)'), findsOneWidget);
      expect(find.text('Jonas'), findsOneWidget);
      expect(find.text('75% · fair 50%'), findsOneWidget);
      expect(find.text('25% · fair 50%'), findsOneWidget);
      expect(
        find.textContaining('helped out once', findRichText: true),
        findsOneWidget,
      );

      expect(find.text('Bathroom'), findsOneWidget);
      expect(find.text('You · for Jonas'), findsOneWidget);
      expect(find.text('today'), findsOneWidget);
      expect(find.text('Trash'), findsOneWidget);
      expect(find.text('Jonas · small'), findsOneWidget);
      expect(find.text('yesterday'), findsOneWidget);

      // Only the task done for someone else carries the helping-hand badge.
      expect(find.byKey(const ValueKey('helped-badge')), findsOneWidget);
      expect(find.byIcon(helpedIcon), findsNWidgets(2)); // + the legend
    });

    testWidgets('the period switch asks for a longer window', (tester) async {
      when(() => cleaningRepo.history(28)).thenAnswer((_) async => history());
      when(() => cleaningRepo.history(365)).thenAnswer((_) async => twoTasks);
      await openHistory(tester);
      expect(find.text('Nothing done in this period yet.'), findsOneWidget);

      await tester.tap(find.text('1 year'));
      await tester.pumpAndSettle();
      verify(() => cleaningRepo.history(365)).called(1);
      expect(find.text('Nothing done in this period yet.'), findsNothing);
      expect(find.text('Bathroom'), findsOneWidget);
    });

    testWidgets('the info button explains how tasks are shared', (
      tester,
    ) async {
      when(() => cleaningRepo.history(28)).thenAnswer((_) async => twoTasks);
      await openHistory(tester);

      await tester.tap(find.byTooltip('How tasks are shared'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('How tasks are shared'),
        ),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.history_toggle_off), findsOneWidget);
    });

    testWidgets('an error offers a retry', (tester) async {
      var calls = 0;
      when(() => cleaningRepo.history(28)).thenAnswer((_) async {
        if (calls++ == 0) throw Exception('offline');
        return twoTasks;
      });
      await openHistory(tester);
      expect(find.text('Try again'), findsOneWidget);

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Bathroom'), findsOneWidget);
    });
  });

  group('slicesOf', () {
    final l = lookupAppLocalizations(const Locale('en'));

    test('keeps join order and counts helping out', () {
      final names = CleaningNames(l, 'me', people);
      final s = slicesOf(twoTasks, names, l);
      expect(s.map((x) => x.label), ['Anna (you)', 'Jonas']);
      expect(s.map((x) => x.slot), [0, 1]);
      expect(s.map((x) => x.helped), [1, 0]);
      expect(s.map((x) => x.effort), [3, 1]);
    });

    test('from the ninth member on, everyone folds into Others', () {
      final many = [
        for (var i = 0; i < 11; i++)
          Person(id: 'm$i', name: 'M$i', removed: false),
      ];
      final h = history(
        people: many,
        shares: [
          for (var i = 0; i < 11; i++)
            CleaningShare(
              memberId: 'm${10 - i}',
              done: 1,
              effort: 3,
              fairEffort: 3,
            ),
        ],
      );
      final s = slicesOf(h, CleaningNames(l, 'm0', many), l);
      expect(s, hasLength(9));
      expect(s.take(8).map((x) => x.slot), [0, 1, 2, 3, 4, 5, 6, 7]);
      expect(s.last.label, 'Others');
      expect(s.last.done, 3);
      expect(s.last.effort, 9);
      expect(s.last.fair, 9);
    });
  });
}
