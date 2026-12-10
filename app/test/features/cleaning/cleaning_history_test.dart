import 'package:flatzhare/app.dart';
import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flatzhare/features/cleaning/domain/fair_guess.dart';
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

  Future<void> openHistory(
    WidgetTester tester, {
    MemoryFairGuessStore? fairGuesses,
  }) async {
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
          fairGuesses: fairGuesses,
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
      // In the shares, and under the trash he took out.
      expect(find.text('Jonas'), findsNWidgets(2));
      expect(find.text('75% fair 50%'), findsOneWidget);
      expect(find.text('25% fair 50%'), findsOneWidget);
      expect(
        find.textContaining('helped out once', findRichText: true),
        findsOneWidget,
      );

      expect(find.text('Bathroom'), findsOneWidget);
      expect(find.text('Anna'), findsOneWidget); // only names, never "You"
      expect(find.text('You for Jonas'), findsNothing);
      expect(find.byTooltip('for Jonas'), findsOneWidget);
      expect(find.text('today'), findsOneWidget);
      expect(find.text('Trash'), findsOneWidget);
      // Small tasks carry their symbol after the title, not a word.
      expect(find.byKey(const ValueKey('small-badge')), findsOneWidget);
      expect(find.textContaining('small'), findsNothing);
      expect(find.text('yesterday'), findsOneWidget);

      // Only the task done for someone else carries the helping hand, after
      // its title.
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

  group('fair share guess', () {
    // I did 3 of the effort with a fair share of 2: more than my share.
    final threeTasks = history(
      entries: [
        entry('c1', 'Bathroom', 'me'),
        entry('c2', 'Kitchen', 'me', doneOn: '2026-11-25'),
        entry('c3', 'Trash', 'jonas', doneOn: '2026-11-24'),
      ],
      shares: const [
        CleaningShare(memberId: 'me', done: 2, effort: 3, fairEffort: 2),
        CleaningShare(memberId: 'jonas', done: 1, effort: 1, fairEffort: 2),
      ],
    );
    final hidden = find.byKey(const ValueKey('share-hidden'));
    final result = find.byKey(const ValueKey('fair-guess'));
    FairGuess asked(int daysAgo, FairShare? guess) => FairGuess(
      at: DateTime.now().subtract(Duration(days: daysAgo)),
      guess: guess,
      days: 28,
    );

    testWidgets('asks first, then shows a wrong guess with a cross', (
      tester,
    ) async {
      when(() => cleaningRepo.history(28)).thenAnswer((_) async => threeTasks);
      final store = MemoryFairGuessStore([]);
      await openHistory(tester, fairGuesses: store);

      expect(find.text('Before you look'), findsOneWidget);
      expect(hidden, findsOneWidget);
      // Asked on the card itself, not in a dialog, and the list waits.
      expect(find.byType(Dialog), findsNothing);
      expect(find.text('Bathroom'), findsNothing);
      await tester.tap(find.text('About my fair share'));
      await tester.pumpAndSettle();

      expect(find.text('Before you look'), findsNothing);
      expect(hidden, findsNothing);
      expect(find.text('Bathroom'), findsOneWidget);
      expect(store.saved.single.guess, FairShare.fair);
      expect(store.saved.single.days, 28);
      expect(find.text('Your guess: About my fair share'), findsOneWidget);
      expect(
        find.text('Not quite: you did more than your share'),
        findsOneWidget,
      );
      expect(
        find.descendant(of: result, matching: find.byIcon(Icons.cancel)),
        findsOneWidget,
      );
    });

    testWidgets('a right guess gets a tick', (tester) async {
      when(() => cleaningRepo.history(28)).thenAnswer((_) async => threeTasks);
      await openHistory(tester, fairGuesses: MemoryFairGuessStore([]));
      await tester.tap(find.text('More than my share'));
      await tester.pumpAndSettle();

      expect(find.text('Your guess: More than my share'), findsOneWidget);
      expect(find.text('Spot on'), findsOneWidget);
      expect(
        find.descendant(of: result, matching: find.byIcon(Icons.check_circle)),
        findsOneWidget,
      );
    });

    testWidgets('the X skips it and shows the pie', (tester) async {
      when(() => cleaningRepo.history(28)).thenAnswer((_) async => threeTasks);
      final store = MemoryFairGuessStore([]);
      await openHistory(tester, fairGuesses: store);
      await tester.tap(find.byTooltip('Skip'));
      await tester.pumpAndSettle();

      expect(find.text('Before you look'), findsNothing);
      expect(hidden, findsNothing);
      expect(result, findsNothing);
      expect(find.text('Bathroom'), findsOneWidget);
      expect(store.saved.single.guess, isNull);
    });

    testWidgets('within a month it shows the last guess without asking', (
      tester,
    ) async {
      when(() => cleaningRepo.history(28)).thenAnswer((_) async => threeTasks);
      await openHistory(
        tester,
        fairGuesses: MemoryFairGuessStore([asked(10, FairShare.less)]),
      );

      expect(find.text('Before you look'), findsNothing);
      expect(find.text('Your guess: Less than my share'), findsOneWidget);
      expect(
        find.text('Not quite: you did more than your share'),
        findsOneWidget,
      );

      // Not on the longer periods, the guess was about 4 weeks.
      when(() => cleaningRepo.history(91)).thenAnswer((_) async => threeTasks);
      await tester.tap(find.text('3 months'));
      await tester.pumpAndSettle();
      expect(result, findsNothing);
    });

    testWidgets('a month later it asks again', (tester) async {
      when(() => cleaningRepo.history(28)).thenAnswer((_) async => threeTasks);
      final store = MemoryFairGuessStore([asked(31, FairShare.more)]);
      await openHistory(tester, fairGuesses: store);

      expect(find.text('Before you look'), findsOneWidget);
      // The old guess doesn't show while the new question is open.
      expect(result, findsNothing);
      await tester.tap(find.text('Less than my share'));
      await tester.pumpAndSettle();
      expect(store.saved.map((g) => g.guess), [FairShare.more, FairShare.less]);
    });

    testWidgets('not asked with fewer than 3 tasks done', (tester) async {
      when(() => cleaningRepo.history(28)).thenAnswer((_) async => twoTasks);
      await openHistory(tester, fairGuesses: MemoryFairGuessStore([]));
      expect(find.text('Before you look'), findsNothing);
      expect(hidden, findsNothing);
    });
  });

  group('fairShareOf', () {
    test('within 20% of the fair share is about fair', () {
      expect(fairShareOf(10, 10), FairShare.fair);
      expect(fairShareOf(12, 10), FairShare.fair);
      expect(fairShareOf(8, 10), FairShare.fair);
      expect(fairShareOf(13, 10), FairShare.more);
      expect(fairShareOf(7, 10), FairShare.less);
      expect(fairShareOf(3, 2), FairShare.more);
    });

    test('without a fair share, anything done is more', () {
      expect(fairShareOf(0, 0), FairShare.fair);
      expect(fairShareOf(1, 0), FairShare.more);
    });

    test('asks again after 30 days; a guess survives JSON', () {
      final now = DateTime.utc(2026, 12, 8);
      final g = FairGuess(
        at: now.subtract(const Duration(days: 29)),
        guess: FairShare.less,
        days: 28,
      );
      expect(guessDue(const [], now), isTrue);
      expect(guessDue([g], now), isFalse);
      expect(guessDue([g], now.add(const Duration(days: 1))), isTrue);
      final back = FairGuess.fromJson(g.toJson());
      expect(back.guess, FairShare.less);
      expect(back.at, g.at);
      expect(back.days, 28);
      expect(FairGuess.fromJson({...g.toJson(), 'guess': null}).guess, isNull);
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
