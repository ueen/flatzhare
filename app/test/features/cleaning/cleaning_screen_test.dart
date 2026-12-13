import 'package:flatzhare/app.dart';
import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flatzhare/features/cleaning/presentation/tally_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:mocktail/mocktail.dart';

import '../../fakes.dart';

void main() {
  late MockFlatRepository repo;
  late MockCleaningRepository cleaningRepo;

  setUpAll(() {
    registerFallbackValue(const UpdateMemberRequest());
    registerFallbackValue(flatState());
    registerFallbackValue(
      const CleaningPlanRequest(
        name: '',
        mode: CleaningMode.rotation,
        tasks: [],
      ),
    );
    registerFallbackValue(cleaningTask('x', 'x'));
    registerFallbackValue(tally('x', 'x'));
    registerFallbackValue(
      const TallyRequest(name: '', period: TallyPeriod.week),
    );
  });

  setUp(() {
    repo = MockFlatRepository();
    cleaningRepo = MockCleaningRepository();
    when(() => repo.hasSession()).thenAnswer((_) async => true);
    when(() => repo.cachedState()).thenAnswer((_) async => flatState());
    when(() => repo.fetch()).thenAnswer((_) async => flatState());
    when(() => repo.saveState(any())).thenAnswer((_) async {});
  });

  Future<void> openCleaning(
    WidgetTester tester, {
    CleaningOverview? overview,
    double width = 800,
  }) async {
    tester.view.physicalSize = Size(width, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: appOverrides(
          repo,
          cleaning: overview,
          cleaningRepo: cleaningRepo,
        ),
        child: const FlatzhareApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cleaning'));
    await tester.pumpAndSettle();
  }

  // A task's subtitle: when, a small avatar, then who.
  Finder subtitle(String when, String who) =>
      find.textContaining(RegExp('^$when\\W+$who\$'), findRichText: true);

  group('presence', () {
    testWidgets('lists everyone, me first, all in the flat', (tester) async {
      await openCleaning(tester);
      expect(find.text("Who's in the flat"), findsOneWidget);
      expect(find.text('Anna'), findsOneWidget);
      expect(find.text('Jonas'), findsOneWidget);
      expect(find.text('In the flat'), findsNWidgets(2));
      // On = in the flat.
      expect(
        tester.widgetList<Switch>(find.byType(Switch)).map((s) => s.value),
        everyElement(isTrue),
      );
      expect(
        tester.getTopLeft(find.text('Anna')).dy,
        lessThan(tester.getTopLeft(find.text('Jonas')).dy),
      );
    });

    testWidgets('any member can pause another member', (tester) async {
      final away = member(
        'jonas',
        'Jonas',
        version: 2,
      ).copyWith(status: MemberStatus.away);
      when(
        () => repo.updateMember('jonas', any(), version: 1),
      ).thenAnswer((_) async => away);

      await openCleaning(tester);
      await tester.tap(
        find.descendant(
          of: find.widgetWithText(SwitchListTile, 'Jonas'),
          matching: find.byType(Switch),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('How long is Jonas away?'), findsOneWidget);
      await tester.tap(find.text('Until back'));
      await tester.pumpAndSettle();

      final body =
          verify(
                () => repo.updateMember('jonas', captureAny(), version: 1),
              ).captured.single
              as UpdateMemberRequest;
      expect(body.status, MemberStatus.away);
      expect(find.text('Away'), findsOneWidget);
    });

    testWidgets(
      'with dates, leaving is today and only the way back is picked',
      (tester) async {
        when(
          () => repo.updateMember('jonas', any(), version: 1),
        ).thenAnswer((_) async => member('jonas', 'Jonas', version: 2));

        await openCleaning(tester);
        await tester.tap(
          find.descendant(
            of: find.widgetWithText(SwitchListTile, 'Jonas'),
            matching: find.byType(Switch),
          ),
        );
        await tester.pumpAndSettle();
        // The default sits on the right, tinted.
        expect(find.widgetWithText(FilledButton, 'Until back'), findsOneWidget);
        await tester.tap(find.text('Pick dates'));
        await tester.pumpAndSettle();
        expect(find.text('Today'), findsOneWidget);
        final save = find.widgetWithText(FilledButton, 'Save');
        expect(tester.widget<FilledButton>(save).onPressed, isNull);

        // Straight into the calendar: one tap on the day back is enough.
        await tester.tap(find.byTooltip('Next month'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('15'));
        await tester.pumpAndSettle();
        await tester.tap(save);
        await tester.pumpAndSettle();

        final body =
            verify(
                  () => repo.updateMember('jonas', captureAny(), version: 1),
                ).captured.single
                as UpdateMemberRequest;
        expect(body.status, MemberStatus.away);
        expect(body.awayFrom, isNull);
        final now = DateTime.now();
        final back = DateTime(now.year, now.month + 1, 15);
        expect(body.awayUntil, DateFormat('yyyy-MM-dd').format(back));
      },
    );
  });

  group('plans', () {
    testWidgets('one schedule can be set for all tasks, and cleared', (
      tester,
    ) async {
      when(
        () => cleaningRepo.savePlan(any(), any()),
      ).thenAnswer((_) async => cleaningPlan('p', 'Cleaning plan', const []));

      await openCleaning(tester);
      await tester.tap(find.text('Set up plan'));
      await tester.pumpAndSettle();
      final all = find.text('When, for all');
      await tester.ensureVisible(all);
      await tester.tap(all);
      await tester.pumpAndSettle();
      expect(find.text('When, for all tasks'), findsOneWidget);
      // The tasks differ in interval: nothing to clear yet.
      expect(find.byTooltip('Clear the interval'), findsNothing);
      await tester.tap(find.text('Mon'));
      await tester.pumpAndSettle();
      // Set now, so it can be taken out again.
      await tester.tap(find.byTooltip('Clear the weekday'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Clear the weekday'), findsNothing);
      await tester.tap(find.text('Mon'));
      await tester.tap(find.widgetWithText(FilledButton, 'Done'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      final body =
          verify(
                () => cleaningRepo.savePlan(any(), captureAny()),
              ).captured.single
              as CleaningPlanRequest;
      expect([for (final t in body.tasks) t.weekday], everyElement(1));
      expect([for (final t in body.tasks) t.intervalDays], everyElement(null));
      expect([for (final t in body.tasks) t.nextDue], everyElement(null));
    });

    testWidgets('"When, for all" leaves the unticked tasks alone', (
      tester,
    ) async {
      when(
        () => cleaningRepo.savePlan(any(), any()),
      ).thenAnswer((_) async => cleaningPlan('p', 'Cleaning plan', const []));
      Finder tick(String task) => find.descendant(
        of: find.widgetWithText(ListTile, task),
        matching: find.byType(Checkbox),
      );

      await openCleaning(tester);
      await tester.tap(find.text('Set up plan'));
      await tester.pumpAndSettle();
      await tester.tap(tick('Mop the floors'));
      await tester.pumpAndSettle();
      final all = find.text('When, for all');
      await tester.ensureVisible(all);
      await tester.tap(all);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mon'));
      await tester.tap(find.widgetWithText(FilledButton, 'Done'));
      await tester.pumpAndSettle();
      // Ticked again afterwards: it kept its own schedule.
      await tester.ensureVisible(tick('Mop the floors'));
      await tester.tap(tick('Mop the floors'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      final body =
          verify(
                () => cleaningRepo.savePlan(any(), captureAny()),
              ).captured.single
              as CleaningPlanRequest;
      final floors = body.tasks.singleWhere((t) => t.name == 'Mop the floors');
      expect(floors.weekday, isNull);
      expect(floors.intervalDays, 14);
      expect([
        for (final t in body.tasks)
          if (t != floors) t.weekday,
      ], everyElement(1));
    });

    testWidgets('a tap on the unit switches days, weeks and months', (
      tester,
    ) async {
      when(
        () => cleaningRepo.savePlan(any(), any()),
      ).thenAnswer((_) async => cleaningPlan('p', 'Cleaning plan', const []));

      await openCleaning(tester);
      await tester.tap(find.text('Set up plan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clean the bathroom'));
      await tester.pumpAndSettle();

      final unit = find.byKey(const ValueKey('interval-unit'));
      // Weekly reads in weeks; the typed number stays when switching.
      expect(
        find.descendant(of: unit, matching: find.text('weeks')),
        findsOneWidget,
      );
      await tester.tap(unit);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: unit, matching: find.text('months')),
        findsOneWidget,
      );
      await tester.enterText(
        find.ancestor(of: unit, matching: find.byType(TextField)),
        '2',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Done'));
      await tester.pumpAndSettle();
      expect(find.text('Every 2 months'), findsOneWidget);

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      final body =
          verify(
                () => cleaningRepo.savePlan(any(), captureAny()),
              ).captured.single
              as CleaningPlanRequest;
      expect(body.tasks.first.intervalDays, 60);
    });

    testWidgets('first setup offers ticked suggestions and saves them', (
      tester,
    ) async {
      when(
        () => cleaningRepo.savePlan(any(), any()),
      ).thenAnswer((_) async => cleaningPlan('p', 'Cleaning plan', const []));

      await openCleaning(tester);
      expect(find.text('Set up your cleaning plan'), findsOneWidget);
      await tester.tap(find.text('Set up plan'));
      await tester.pumpAndSettle();

      expect(find.text('New plan'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Cleaning plan'), findsOneWidget);
      expect(find.text('5 chosen'), findsOneWidget);
      expect(find.text('Clean the bathroom'), findsOneWidget);

      // Leave out the floors, switch to Pool.
      await tester.tap(
        find.descendant(
          of: find.widgetWithText(ListTile, 'Mop the floors'),
          matching: find.byType(Checkbox),
        ),
      );
      await tester.tap(find.text('Pool'));
      await tester.pumpAndSettle();
      expect(find.text('4 chosen'), findsOneWidget);

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final body =
          verify(
                () => cleaningRepo.savePlan(any(), captureAny()),
              ).captured.single
              as CleaningPlanRequest;
      expect(body.name, 'Cleaning plan');
      expect(body.mode, CleaningMode.pool);
      expect(
        [for (final t in body.tasks) t.name],
        [
          'Clean the bathroom',
          'Clean the kitchen',
          'Take out the trash',
          'Vacuum',
        ],
      );
      expect(body.tasks.first.small, isFalse);
      expect(body.tasks[2].small, isTrue);
      expect(body.tasks[2].intervalDays, 3);
      expect(find.text('New plan'), findsNothing);
    });

    testWidgets('rotation shows who is next and flags overdue tasks', (
      tester,
    ) async {
      final bathroom = cleaningTask(
        'bath',
        'Clean the bathroom',
        assigneeId: 'jonas',
        dueOn: '2026-11-25',
        state: TaskState.overdue,
      );
      final kitchen = cleaningTask(
        'kitchen',
        'Clean the kitchen',
        dueOn: '2026-11-30',
        state: TaskState.upcoming,
      );
      await openCleaning(
        tester,
        overview: cleaningOverview(
          plans: [
            cleaningPlan('p', 'Weekly', [kitchen, bathroom]),
          ],
        ),
      );

      expect(find.text('Weekly'), findsOneWidget);
      expect(subtitle('Overdue by 2 days', 'Jonas'), findsOneWidget);
      expect(subtitle('Due .+', 'Anna'), findsOneWidget);
      // The overdue one first, though it comes second in the plan.
      expect(
        tester.getTopLeft(find.text('Clean the bathroom')).dy,
        lessThan(tester.getTopLeft(find.text('Clean the kitchen')).dy),
      );
      // No effort or scores outside the editor.
      expect(find.textContaining('Effort'), findsNothing);
    });

    testWidgets('Done marks the task, quietly', (tester) async {
      final task = cleaningTask('bath', 'Clean the bathroom');
      when(() => cleaningRepo.complete(task, memberId: null)).thenAnswer(
        (_) async => cleaningPlan('p', 'Weekly', [
          cleaningTask(
            'bath',
            'Clean the bathroom',
            state: TaskState.upcoming,
            lastCompletionId: 'c1',
          ),
        ]),
      );

      await openCleaning(
        tester,
        overview: cleaningOverview(
          plans: [
            cleaningPlan('p', 'Weekly', [task]),
          ],
        ),
      );
      await tester.tap(find.byTooltip('Mark as done'));
      await tester.pumpAndSettle();

      verify(() => cleaningRepo.complete(task, memberId: null)).called(1);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('a task done today stays ticked in its place', (tester) async {
      final done = cleaningTask(
        'bath',
        'Clean the bathroom',
        assigneeId: 'jonas',
        dueOn: '2026-12-04',
        state: TaskState.done,
        lastDoneBy: 'me',
        lastDoneOn: '2026-11-27',
        lastCompletionId: 'c1',
      );
      final after = cleaningTask('bath', 'Clean the bathroom');
      when(() => cleaningRepo.undo('c1')).thenAnswer(
        (_) async => cleaningPlan('p', 'Weekly', [
          after,
          cleaningTask('kitchen', 'Clean the kitchen'),
        ]),
      );
      await openCleaning(
        tester,
        overview: cleaningOverview(
          plans: [
            cleaningPlan('p', 'Weekly', [
              done,
              cleaningTask('kitchen', 'Clean the kitchen'),
            ]),
          ],
        ),
      );
      expect(subtitle('Done today', 'Anna'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Clean the bathroom')).dy,
        lessThan(tester.getTopLeft(find.text('Clean the kitchen')).dy),
      );
      // No second Done the same day, only undo.
      expect(find.byTooltip('Mark as done'), findsOneWidget);
      expect(find.byTooltip('Undo “done”'), findsOneWidget);
      await tester.longPress(find.text('Clean the bathroom'));
      await tester.pumpAndSettle();
      expect(find.text('Undo “done”'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Done'),
        ),
        findsNothing,
      );
      Navigator.of(tester.element(find.byType(BottomSheet))).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.check_circle));
      await tester.pumpAndSettle();
      verify(() => cleaningRepo.undo('c1')).called(1);
    });

    testWidgets("Done on someone else's task asks who did it", (tester) async {
      final task = cleaningTask(
        'bath',
        'Clean the bathroom',
        assigneeId: 'jonas',
      );
      final after = cleaningPlan('p', 'Weekly', [
        cleaningTask('bath', 'Clean the bathroom', state: TaskState.upcoming),
      ]);
      when(
        () => cleaningRepo.complete(task, memberId: any(named: 'memberId')),
      ).thenAnswer((_) async => after);

      await openCleaning(
        tester,
        overview: cleaningOverview(
          plans: [
            cleaningPlan('p', 'Weekly', [task]),
          ],
        ),
      );
      await tester.tap(find.byTooltip('Mark as done'));
      await tester.pumpAndSettle();
      expect(find.text('Did you do it?'), findsOneWidget);
      // Jonas had it: highlighted.
      expect(find.text('was up'), findsOneWidget);
      await tester.tap(find.text('Jonas').last);
      await tester.pumpAndSettle();
      verify(() => cleaningRepo.complete(task, memberId: 'jonas')).called(1);

      await tester.tap(find.byTooltip('Mark as done'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yes, I did'));
      await tester.pumpAndSettle();
      verify(() => cleaningRepo.complete(task, memberId: null)).called(1);
    });

    testWidgets('Take over asks who did it, nobody is preselected', (
      tester,
    ) async {
      final task = cleaningTask(
        'bath',
        'Clean the bathroom',
        assigneeId: 'jonas',
      );
      when(
        () => cleaningRepo.complete(task, memberId: any(named: 'memberId')),
      ).thenAnswer((_) async => cleaningPlan('p', 'Weekly', [task]));

      await openCleaning(
        tester,
        overview: cleaningOverview(
          plans: [
            cleaningPlan('p', 'Weekly', [task]),
          ],
        ),
      );
      await tester.longPress(find.text('Clean the bathroom'));
      await tester.pumpAndSettle();
      // Take over replaces Done here: one tile, not two doing the same.
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(ListTile),
        ),
        findsOneWidget,
      );
      expect(
        find.text('Done instead of Jonas, you pick by whom'),
        findsOneWidget,
      );
      await tester.tap(find.text('Take over'));
      await tester.pumpAndSettle();
      verifyNever(
        () => cleaningRepo.complete(task, memberId: any(named: 'memberId')),
      );
      expect(find.text('Did you do it?'), findsOneWidget);
      await tester.tap(find.text('Yes, I did'));
      await tester.pumpAndSettle();
      verify(() => cleaningRepo.complete(task, memberId: null)).called(1);
    });

    testWidgets('my own task: Done is mine, Take over asks who did it', (
      tester,
    ) async {
      final task = cleaningTask('bath', 'Clean the bathroom');
      when(
        () => cleaningRepo.complete(task, memberId: any(named: 'memberId')),
      ).thenAnswer((_) async => cleaningPlan('p', 'Weekly', [task]));
      await openCleaning(
        tester,
        overview: cleaningOverview(
          plans: [
            cleaningPlan('p', 'Weekly', [task]),
          ],
        ),
      );
      await tester.longPress(find.text('Clean the bathroom'));
      await tester.pumpAndSettle();
      final sheet = find.byType(BottomSheet);
      expect(
        find.descendant(of: sheet, matching: find.byIcon(Icons.swap_horiz)),
        findsOneWidget,
      );
      expect(
        find.text('Done instead of you, you pick by whom'),
        findsOneWidget,
      );
      // Someone else did it: Take over, then pick them.
      await tester.tap(find.text('Take over'));
      await tester.pumpAndSettle();
      expect(find.text('Did you do it?'), findsOneWidget);
      await tester.tap(find.text('Jonas').last);
      await tester.pumpAndSettle();
      verify(() => cleaningRepo.complete(task, memberId: 'jonas')).called(1);

      // Done counts it for me, nobody asked.
      await tester.longPress(find.text('Clean the bathroom'));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: sheet, matching: find.text('Done')));
      await tester.pumpAndSettle();
      expect(find.text('Did you do it?'), findsNothing);
      verify(() => cleaningRepo.complete(task, memberId: null)).called(1);
    });

    testWidgets('a tap on the task does what its Done button does', (
      tester,
    ) async {
      final task = cleaningTask('bath', 'Clean the bathroom');
      when(
        () => cleaningRepo.complete(task, memberId: null),
      ).thenAnswer((_) async => cleaningPlan('p', 'Weekly', [task]));
      await openCleaning(
        tester,
        overview: cleaningOverview(
          plans: [
            cleaningPlan('p', 'Weekly', [task]),
          ],
        ),
      );
      await tester.tap(find.text('Clean the bathroom'));
      await tester.pumpAndSettle();
      verify(() => cleaningRepo.complete(task, memberId: null)).called(1);
      expect(find.byType(BottomSheet), findsNothing);
    });

    testWidgets('pool: a long press lists who did it', (tester) async {
      final task = cleaningTask('a', 'Wipe the counter', assigneeId: null);
      when(
        () => cleaningRepo.complete(task, memberId: any(named: 'memberId')),
      ).thenAnswer(
        (_) async =>
            cleaningPlan('p', 'Kitchen duty', [task], mode: CleaningMode.pool),
      );
      await openCleaning(
        tester,
        overview: cleaningOverview(
          plans: [
            cleaningPlan('p', 'Kitchen duty', mode: CleaningMode.pool, [task]),
          ],
        ),
      );
      await tester.longPress(find.text('Wipe the counter'));
      await tester.pumpAndSettle();
      final sheet = find.byType(BottomSheet);
      expect(
        find.descendant(of: sheet, matching: find.text('Done by')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: sheet, matching: find.text('Anna')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: sheet, matching: find.text('Take over')),
        findsNothing,
      );
      await tester.tap(
        find.descendant(of: sheet, matching: find.text('Jonas')),
      );
      await tester.pumpAndSettle();
      verify(() => cleaningRepo.complete(task, memberId: 'jonas')).called(1);
    });

    testWidgets('pool shows the round and who did what', (tester) async {
      await openCleaning(
        tester,
        overview: cleaningOverview(
          plans: [
            cleaningPlan('p', 'Kitchen duty', mode: CleaningMode.pool, [
              cleaningTask('a', 'Wipe the counter', assigneeId: null),
              cleaningTask(
                'b',
                'Clean the fridge',
                assigneeId: null,
                state: TaskState.done,
                lastDoneBy: 'jonas',
                lastDoneOn: '2026-11-26',
                lastCompletionId: 'c',
              ),
            ]),
          ],
        ),
      );
      expect(find.text('Pool, 1 of 2 done'), findsOneWidget);
      expect(subtitle('Done yesterday', 'Jonas'), findsOneWidget);
    });
  });

  group('tally', () {
    testWidgets('tapping a box adds a mark, holding it takes one back', (
      tester,
    ) async {
      final dishes = tally(
        't',
        'Empty the dishwasher',
        counts: const {'me': 3, 'jonas': 1},
        previous: const {'jonas': 4, 'me': 2},
      );
      when(
        () => cleaningRepo.addMark(dishes, memberId: 'jonas'),
      ).thenAnswer((_) async {});
      when(
        () => cleaningRepo.addMark(dishes, memberId: 'me'),
      ).thenAnswer((_) async {});
      when(
        () => cleaningRepo.removeMark(dishes, memberId: 'me'),
      ).thenAnswer((_) async {});

      await openCleaning(tester, overview: cleaningOverview(tallies: [dishes]));
      expect(find.text('Empty the dishwasher'), findsOneWidget);
      expect(find.text('This week'), findsOneWidget);

      await tester.tap(
        find.bySemanticsLabel('Empty the dishwasher: +1 for Jonas'),
      );
      await tester.pumpAndSettle();
      verify(() => cleaningRepo.addMark(dishes, memberId: 'jonas')).called(1);
      expect(find.byType(SnackBar), findsNothing);

      await tester.tap(
        find.bySemanticsLabel('Empty the dishwasher: +1 for Anna'),
      );
      await tester.pumpAndSettle();
      verifyNever(() => cleaningRepo.removeMark(any(), memberId: 'me'));
      await tester.longPress(
        find.bySemanticsLabel('Empty the dishwasher: +1 for Anna'),
      );
      await tester.pumpAndSettle();
      verify(() => cleaningRepo.removeMark(dishes, memberId: 'me')).called(1);
    });

    testWidgets('several lists share one box, as columns', (tester) async {
      final lists = [
        for (final n in ['Dishes', 'Bins', 'Plants', 'Towels', 'Glass'])
          tally(n, n, counts: const {'me': 12, 'jonas': 2}),
      ];
      // A phone: three columns fit, so five lists are 3 + 2.
      await openCleaning(
        tester,
        overview: cleaningOverview(tallies: lists),
        width: 390,
      );
      expect(find.byKey(const ValueKey('tally-box')), findsNWidgets(2));
      for (final n in ['Dishes', 'Bins', 'Plants', 'Towels', 'Glass']) {
        expect(find.text(n), findsOneWidget);
      }
      expect(tester.takeException(), isNull, reason: 'nothing overflows');
      // The headers and the marks make their rows tall enough.
      final header = find.ancestor(
        of: find.text('Dishes'),
        matching: find.byType(InkWell),
      );
      expect(tester.getSize(header.first).height, greaterThan(30));
      final cell = find.bySemanticsLabel('Dishes: +1 for Anna');
      expect(tester.getSize(cell).height, greaterThan(46));
    });

    testWidgets('the ring shows who did how much, and the last period', (
      tester,
    ) async {
      final dishes = tally(
        't',
        'Dishes',
        counts: const {'me': 3, 'jonas': 1},
        previous: const {'jonas': 4, 'me': 2},
      );
      await openCleaning(tester, overview: cleaningOverview(tallies: [dishes]));
      await tester.tap(find.byTooltip('Who did how much'));
      await tester.pumpAndSettle();
      expect(find.text('4 marks'), findsOneWidget);
      expect(find.text('3 marks'), findsOneWidget);
      expect(find.text('75% fair 50%'), findsOneWidget);
      expect(find.text('25% fair 50%'), findsOneWidget);
      expect(find.text('Last week Jonas 4, Anna 2'), findsOneWidget);
    }, skip: true); // The shares chart is hidden for now (2026-12-13).

    testWidgets('a new tally needs a name', (tester) async {
      when(
        () => cleaningRepo.saveTally(any(), any()),
      ).thenAnswer((_) async => tally('t', 'Dishes'));

      await openCleaning(tester);
      await tester.tap(find.text('No tally yet'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(find.text('Give the list a name.'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Dishes');
      await tester.tap(find.text('Month'));
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      final body =
          verify(
                () => cleaningRepo.saveTally(any(), captureAny()),
              ).captured.single
              as TallyRequest;
      expect(body.name, 'Dishes');
      expect(body.period, TallyPeriod.month);
      expect(body.rolling, isTrue, reason: 'rolling is the default');
    });

    testWidgets('a rolling tally says so; the sheet can turn it off', (
      tester,
    ) async {
      final dishes = tally(
        't',
        'Dishes',
        rolling: true,
        periodStart: '2026-11-24',
        previous: const {'jonas': 1},
      );
      when(
        () => cleaningRepo.saveTally(any(), any()),
      ).thenAnswer((_) async => dishes);

      await openCleaning(tester, overview: cleaningOverview(tallies: [dishes]));
      expect(find.text('Last 7 days'), findsOneWidget);
      // The shares chart is hidden for now.
      expect(find.byTooltip('Who did how much'), findsNothing);

      await tester.tap(find.byTooltip('Edit'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rolling'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      final body =
          verify(
                () => cleaningRepo.saveTally(dishes, captureAny()),
              ).captured.single
              as TallyRequest;
      expect(body.rolling, isFalse);
    });

    testWidgets('reset to zero asks first', (tester) async {
      final dishes = tally('t', 'Dishes', counts: const {'me': 2});
      when(() => cleaningRepo.resetTally(dishes)).thenAnswer((_) async {});

      await openCleaning(tester, overview: cleaningOverview(tallies: [dishes]));
      await tester.tap(find.byTooltip('Edit'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Reset to zero'));
      await tester.tap(find.text('Reset to zero'));
      await tester.pumpAndSettle();
      expect(find.text('Reset “Dishes” to zero?'), findsOneWidget);
      verifyNever(() => cleaningRepo.resetTally(any()));

      await tester.tap(find.widgetWithText(TextButton, 'Reset to zero'));
      await tester.pumpAndSettle();
      verify(() => cleaningRepo.resetTally(dishes)).called(1);
      expect(find.byType(TallySheet), findsNothing);
    });

    testWidgets('after a reset the card counts from that day', (tester) async {
      final dishes = tally(
        't',
        'Dishes',
        rolling: true,
        periodStart: '2026-11-26',
        resetOn: '2026-11-26',
      );
      await openCleaning(tester, overview: cleaningOverview(tallies: [dishes]));
      expect(find.textContaining('Since '), findsOneWidget);
    });
  });
}
