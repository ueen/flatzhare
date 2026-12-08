import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flatzhare/features/cleaning/application/cleaning_notifications.dart';
import 'package:flatzhare/features/cleaning/domain/cleaning_alerts.dart';
import 'package:flatzhare/l10n/app_localizations_de.dart';
import 'package:flatzhare/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes.dart';

void main() {
  final en = AppLocalizationsEn();

  CleaningOverview overviewWith(
    List<CleaningTask> tasks, {
    CleaningMode mode = CleaningMode.rotation,
    String today = '2026-11-27',
  }) => cleaningOverview(
    today: today,
    plans: [cleaningPlan('p', 'Plan', tasks, mode: mode)],
  );

  group('checkCompletions', () {
    final bathDone = cleaningTask(
      'bath',
      'Bathroom',
      assigneeId: 'me',
      state: TaskState.done,
      lastDoneOn: '2026-11-27',
      lastDoneBy: 'jonas',
      lastCompletionId: 'c2',
    );

    test('the first check only remembers', () {
      final r = checkCompletions(overviewWith([bathDone]), null, 'me');
      expect(r.alerts, isEmpty);
      expect(r.seen['bath']!.completions, ['c2']);
    });

    test('announces what someone else did, "for me" on my turn', () {
      final seen = {
        'bath': const SeenTask(completions: ['c1'], assigneeId: 'me'),
      };
      final r = checkCompletions(overviewWith([bathDone]), seen, 'me');
      expect(r.alerts, hasLength(1));
      expect(r.alerts.single.doerName, 'Jonas');
      expect(r.alerts.single.forMe, isTrue);
      expect(r.seen['bath']!.completions, ['c2', 'c1']);
    });

    test('pool tasks are never "for me"', () {
      final seen = {
        'bath': const SeenTask(completions: ['c1'], assigneeId: 'me'),
      };
      final r = checkCompletions(
        overviewWith([bathDone], mode: CleaningMode.pool),
        seen,
        'me',
      );
      expect(r.alerts.single.forMe, isFalse);
    });

    test('stays quiet for my own, known, undone and old completions', () {
      final seen = {
        'a': const SeenTask(completions: ['x']),
        'b': const SeenTask(completions: ['y', 'old']),
        'c': const SeenTask(completions: []),
        'd': const SeenTask(completions: []),
      };
      final tasks = [
        cleaningTask(
          'a',
          'Mine',
          lastDoneOn: '2026-11-27',
          lastDoneBy: 'me',
          lastCompletionId: 'm1',
        ),
        // Undo of y brings back an older completion this device knows.
        cleaningTask(
          'b',
          'Undone',
          lastDoneOn: '2026-11-20',
          lastDoneBy: 'jonas',
          lastCompletionId: 'old',
        ),
        cleaningTask(
          'c',
          'Last week',
          lastDoneOn: '2026-11-20',
          lastDoneBy: 'jonas',
          lastCompletionId: 'w1',
        ),
        cleaningTask(
          'd',
          'Yesterday',
          lastDoneOn: '2026-11-26',
          lastDoneBy: 'jonas',
          lastCompletionId: 'y1',
        ),
      ];
      final r = checkCompletions(overviewWith(tasks), seen, 'me');
      expect(r.alerts.map((a) => a.taskName), ['Yesterday']);
      expect(r.seen['b']!.completions, ['old', 'y']);
    });

    test('remembers at most three completions per task', () {
      final seen = {
        'bath': const SeenTask(completions: ['c1', 'c0', 'c-1']),
      };
      final r = checkCompletions(overviewWith([bathDone]), seen, 'me');
      expect(r.seen['bath']!.completions, ['c2', 'c1', 'c0']);
    });

    test('at most five thank-yous at once', () {
      final tasks = [
        for (var i = 0; i < 8; i++)
          cleaningTask(
            't$i',
            'Task $i',
            lastDoneOn: '2026-11-27',
            lastDoneBy: 'jonas',
            lastCompletionId: 'c$i',
          ),
      ];
      final r = checkCompletions(overviewWith(tasks), const {}, 'me');
      expect(r.alerts, hasLength(maxDoneAlerts));
      expect(r.seen, hasLength(8));
    });

    test('SeenTask survives JSON', () {
      final json = seenToJson({
        'bath': const SeenTask(completions: ['c2', 'c1'], assigneeId: 'me'),
      });
      final back = seenFromJson(json)!;
      expect(back['bath']!.completions, ['c2', 'c1']);
      expect(back['bath']!.assigneeId, 'me');
      expect(seenFromJson({'bad': 3}), isNull);
    });
  });

  group('texts', () {
    const alert = DoneAlert(
      taskId: 'bath',
      taskName: 'Bathroom',
      doerName: 'Jonas',
      completionId: 'c2',
      forMe: false,
    );

    test('a thank-you names the task and the doer, the same every time', () {
      final a = doneAlertText(en, alert);
      expect(a.title, 'Bathroom is done');
      expect(a.body, contains('Jonas'));
      expect(doneAlertText(en, alert).body, a.body);
    });

    test('"for me" says they did it for me, also in German', () {
      const forMe = DoneAlert(
        taskId: 'bath',
        taskName: 'Bad',
        doerName: 'Jonas',
        completionId: 'c2',
        forMe: true,
      );
      expect(doneAlertText(en, forMe).body, en.notifyDidItForYou('Jonas'));
      final de = AppLocalizationsDe();
      expect(doneAlertText(de, forMe).title, 'Bad ist erledigt');
    });

    test('a reminder has one line per kind', () {
      final text = reminderText(
        en,
        const Reminder(
          day: '2026-11-27',
          due: ['Bathroom', 'Trash'],
          overdue: ['Kitchen'],
          pool: [],
        ),
      );
      expect(
        text.body,
        'Your turn today: Bathroom, Trash\nStill open: Kitchen',
      );
    });
  });

  group('planReminders', () {
    final me = member('me', 'Anna');

    test('my due and overdue tasks, and the pool, per day', () {
      final overview = cleaningOverview(
        plans: [
          cleaningPlan('r', 'Rotation', [
            cleaningTask('bath', 'Bathroom', dueOn: '2026-11-27'),
            cleaningTask('kitchen', 'Kitchen', dueOn: '2026-11-25'),
            cleaningTask('trash', 'Trash', dueOn: '2026-11-29'),
            cleaningTask('floor', 'Floors', assigneeId: 'jonas'),
          ]),
          cleaningPlan('p', 'Pool', [
            cleaningTask('vac', 'Vacuum', dueOn: '2026-11-28'),
          ], mode: CleaningMode.pool),
        ],
      );
      final r = planReminders(overview, me, days: 3);
      expect(r.map((x) => x.day), ['2026-11-27', '2026-11-28', '2026-11-29']);
      expect(r[0].due, ['Bathroom']);
      expect(r[0].overdue, ['Kitchen']);
      expect(r[0].pool, isEmpty);
      expect(r[1].overdue, ['Bathroom', 'Kitchen']);
      expect(r[1].pool, ['Vacuum']);
      expect(r[2].due, ['Trash']);
    });

    test('done today: nothing today', () {
      final overview = overviewWith([
        cleaningTask(
          'bath',
          'Bathroom',
          dueOn: '2026-12-04',
          state: TaskState.done,
        ),
      ]);
      expect(planReminders(overview, me, days: 7), isEmpty);
    });

    test('no reminders on away days', () {
      final overview = overviewWith([cleaningTask('bath', 'Bathroom')]);
      final away = me.copyWith(awayFrom: '2026-11-27', awayUntil: '2026-11-28');
      expect(planReminders(overview, away, days: 3).map((x) => x.day), [
        '2026-11-29',
      ]);
      expect(planReminders(overview, null), isEmpty);
    });
  });

  group('dates', () {
    test('isAwayOn: status without dates, the range with', () {
      final m = member('me', 'Anna');
      expect(isAwayOn(m, '2026-11-27', '2026-11-27'), isFalse);
      expect(
        isAwayOn(
          m.copyWith(status: MemberStatus.away),
          '2026-12-30',
          '2026-11-27',
        ),
        isTrue,
      );
      final from = m.copyWith(awayFrom: '2026-12-01');
      expect(isAwayOn(from, '2026-11-30', '2026-11-27'), isFalse);
      expect(isAwayOn(from, '2027-01-01', '2026-11-27'), isTrue);
    });

    test('addDays crosses months and years', () {
      expect(addDays('2026-11-30', 1), '2026-12-01');
      expect(addDays('2026-12-31', 1), '2027-01-01');
      expect(addDays('2026-03-01', -1), '2026-02-28');
    });

    test('stableHash is stable', () {
      expect(stableHash('c2'), stableHash('c2'));
      expect(stableHash(''), 0);
    });
  });

  group('notifyCleaning', () {
    final bathDone = cleaningTask(
      'bath',
      'Bathroom',
      state: TaskState.done,
      dueOn: '2026-12-04',
      lastDoneOn: '2026-11-27',
      lastDoneBy: 'jonas',
      lastCompletionId: 'c2',
    );
    final overview = overviewWith([
      bathDone,
      cleaningTask('trash', 'Trash', dueOn: '2026-11-28'),
    ]);

    Future<Map<String, SeenTask>> run(
      FakeNotifications n, {
      bool showAlerts = true,
      DateTime? now,
    }) => notifyCleaning(
      overview: overview,
      seen: const {},
      meId: 'me',
      me: member('me', 'Anna'),
      notifications: n,
      l: en,
      showAlerts: showAlerts,
      now: now ?? DateTime(2026, 11, 27, 8),
    );

    test('shows thank-yous and plans morning reminders', () async {
      final n = FakeNotifications()
        ..scheduled.add((id: 1, at: DateTime(2000), title: 'old', body: ''));
      final seen = await run(n);
      expect(n.shown.single.title, 'Bathroom is done');
      expect(n.shown.single.id, doneAlertIdBase + stableHash('bath') % 900000);
      expect(seen['bath']!.completions, ['c2']);
      // The old plan is gone; today has nothing (Bathroom done today).
      expect(n.scheduled.map((s) => s.at), [
        for (var d = 28; d <= 30; d++) DateTime(2026, 11, d, reminderHour),
        for (var d = 1; d <= 3; d++) DateTime(2026, 12, d, reminderHour),
      ]);
      expect(n.scheduled.first.body, 'Your turn today: Trash');
      expect(n.scheduled[1].body, 'Still open: Trash');
    });

    test('in front: no thank-you; no scheduling where it can not', () async {
      final n = FakeNotifications(canSchedule: false);
      await run(n, showAlerts: false);
      expect(n.shown, isEmpty);
      expect(n.scheduled, isEmpty);
    });

    test("skips today's reminder once 9 o'clock has passed", () async {
      final todo = overviewWith([cleaningTask('trash', 'Trash')]);
      final n = FakeNotifications();
      await notifyCleaning(
        overview: todo,
        seen: null,
        meId: 'me',
        me: member('me', 'Anna'),
        notifications: n,
        l: en,
        showAlerts: true,
        now: DateTime(2026, 11, 27, 10),
      );
      expect(n.scheduled.first.at, DateTime(2026, 11, 28, reminderHour));
    });
  });
}
