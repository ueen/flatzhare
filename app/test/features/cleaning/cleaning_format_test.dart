import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flatzhare/features/cleaning/presentation/cleaning_format.dart';
import 'package:flatzhare/l10n/app_localizations.dart';
import 'package:flatzhare/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes.dart';

void main() {
  group('sortedTasks', () {
    final names = CleaningNames(AppLocalizationsEn(), 'me', const [
      Person(id: 'me', name: 'Anna', removed: false),
      Person(id: 'zoe', name: 'Zoe', removed: false),
      Person(id: 'ben', name: 'Ben', removed: false),
    ]);
    List<String> ids(List<CleaningTask> tasks) => [
      for (final t in sortedTasks(tasks, today: '2026-11-27', names: names))
        t.id,
    ];

    test('soonest due first, then mine, then the others by name', () {
      expect(
        ids([
          cleaningTask('later', 'x', dueOn: '2026-11-30'),
          cleaningTask('zoe', 'x', assigneeId: 'zoe'),
          cleaningTask('nobody', 'x', assigneeId: null),
          cleaningTask('ben', 'x', assigneeId: 'ben'),
          cleaningTask('mine', 'x'),
          cleaningTask('overdue', 'x', dueOn: '2026-11-25', assigneeId: 'zoe'),
        ]),
        ['overdue', 'mine', 'ben', 'zoe', 'nobody', 'later'],
      );
    });

    test('a tie keeps the plan order', () {
      expect(
        ids([
          cleaningTask('b', 'x'),
          cleaningTask('a', 'x'),
          cleaningTask('c', 'x'),
        ]),
        ['b', 'a', 'c'],
      );
    });

    test('a task done today stays with today and who did it', () {
      expect(
        ids([
          cleaningTask('mine', 'x'),
          // Done by Ben today: due again next week, now Zoe's.
          cleaningTask(
            'done',
            'x',
            dueOn: '2026-12-04',
            assigneeId: 'zoe',
            lastDoneOn: '2026-11-27',
            lastDoneBy: 'ben',
          ),
          cleaningTask('zoe', 'x', assigneeId: 'zoe'),
        ]),
        ['mine', 'done', 'zoe'],
      );
    });
  });

  group('scheduleText', () {
    Future<String Function({int? weekday, int? intervalDays})> texts(
      WidgetTester tester,
    ) async {
      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      );
      return ({int? weekday, int? intervalDays}) =>
          scheduleText(context, weekday: weekday, intervalDays: intervalDays);
    }

    testWidgets('shows the weekday and the interval when both are set', (
      tester,
    ) async {
      final text = await texts(tester);
      expect(text(intervalDays: 3), 'Every 3 days');
      expect(text(intervalDays: 60), 'Every 2 months');
      expect(text(weekday: 1), 'Every Monday');
      expect(text(weekday: 1, intervalDays: 14), 'Every 2 weeks on Monday');
      expect(
        text(weekday: 1, intervalDays: 3),
        'Every 3 days, starting on a Monday',
      );
    });
  });
}
