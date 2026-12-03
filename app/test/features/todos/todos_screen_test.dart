import 'package:flatzhare/app.dart';
import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flatzhare/features/todos/data/todo_repository.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../fakes.dart';

void main() {
  late MockFlatRepository repo;

  setUpAll(() {
    registerFallbackValue(todo('x', 'x'));
    registerFallbackValue(DateTime.utc(2026));
  });

  setUp(() {
    repo = MockFlatRepository();
    when(() => repo.hasSession()).thenAnswer((_) async => true);
    when(() => repo.cachedState()).thenAnswer((_) async => flatState());
    when(() => repo.fetch()).thenAnswer((_) async => flatState());
  });

  Future<void> pump(
    WidgetTester tester,
    List<Todo> todos, {
    TodoRepository? todoRepo,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: appOverrides(repo, todos: todos, todoRepo: todoRepo),
        child: const FlatzhareApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('empty list shows the empty state', (tester) async {
    await pump(tester, []);
    expect(find.text('Nothing to do'), findsOneWidget);
    expect(find.byTooltip('New to-do'), findsOneWidget);
  });

  testWidgets('priority first, newest first, done greyed out below', (
    tester,
  ) async {
    final t = DateTime.now().toUtc().subtract(const Duration(days: 3));
    await pump(tester, [
      todo('a', 'Buy milk', createdAt: t, createdBy: 'jonas'),
      todo('b', 'Fix the tap', createdAt: t.add(const Duration(days: 1))),
      todo('c', 'Pay rent', priority: true, createdAt: t),
      todo('d', 'Old chore', createdAt: t, doneAt: t, doneBy: 'jonas'),
    ]);

    double y(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(y('Pay rent'), lessThan(y('Fix the tap')));
    expect(y('Fix the tap'), lessThan(y('Buy milk')));
    expect(find.text('Added by Jonas 3 days ago'), findsOneWidget);
    expect(find.text('Added by you 2 days ago'), findsOneWidget);

    // Done ones stay visible for everyone, under the separator, greyed out.
    expect(y('Done, cleared after 7 days'), greaterThan(y('Buy milk')));
    expect(y('Old chore'), greaterThan(y('Done, cleared after 7 days')));
    expect(find.text('Done by Jonas'), findsOneWidget);
    final faded = tester.widget<Opacity>(
      find.ancestor(of: find.text('Old chore'), matching: find.byType(Opacity)),
    );
    expect(faded.opacity, lessThan(1));
  });

  testWidgets('the sheet has the text, priority, delete and Save', (
    tester,
  ) async {
    await pump(tester, [todo('a', 'Buy milk')]);
    await tester.tap(find.text('Buy milk'));
    await tester.pumpAndSettle();
    expect(find.text('Priority'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.byTooltip('Delete'), findsOneWidget);
  });

  testWidgets('a new to-do has no delete button', (tester) async {
    await pump(tester, []);
    await tester.tap(find.byTooltip('New to-do'));
    await tester.pumpAndSettle();
    expect(find.text('Save'), findsOneWidget);
    expect(find.byTooltip('Delete'), findsNothing);
  });

  testWidgets('delete in the sheet deletes with undo', (tester) async {
    final todoRepo = MockTodoRepository();
    when(() => todoRepo.delete(any())).thenAnswer((_) async {});
    await pump(tester, [todo('a', 'Buy milk')], todoRepo: todoRepo);
    await tester.tap(find.text('Buy milk'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    final deleted = verify(() => todoRepo.delete(captureAny())).captured;
    expect((deleted.single as Todo).id, 'a');
    expect(find.text('To-do deleted'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
  });

  testWidgets('an old to-do comes back to the top each week', (tester) async {
    final now = DateTime.now().toUtc();
    await pump(tester, [
      todo(
        'a',
        'Water plants',
        createdAt: now.subtract(const Duration(days: 8)),
      ),
      todo('b', 'Buy milk', createdAt: now.subtract(const Duration(days: 2))),
    ]);
    double y(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(y('Water plants'), lessThan(y('Buy milk')));
    expect(find.text('Added by you 8 days ago'), findsOneWidget);
  });

  testWidgets('long-press and drag pins a to-do between its new neighbours', (
    tester,
  ) async {
    final todoRepo = MockTodoRepository();
    final now = DateTime.now().toUtc();
    final items = [
      todo('a', 'First', createdAt: now.subtract(const Duration(hours: 1))),
      todo('b', 'Second', createdAt: now.subtract(const Duration(hours: 3))),
      todo('c', 'Third', createdAt: now.subtract(const Duration(hours: 5))),
    ];
    when(() => todoRepo.move(any(), any())).thenAnswer((_) async {});
    await pump(tester, items, todoRepo: todoRepo);

    final drag = await tester.startGesture(
      tester.getCenter(find.text('First')),
    );
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
    final step =
        tester.getCenter(find.text('Second')).dy -
        tester.getCenter(find.text('First')).dy;
    for (var i = 0; i < 10; i++) {
      await drag.moveBy(Offset(0, step * 0.11));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pump(const Duration(milliseconds: 300));
    await drag.up();
    await tester.pumpAndSettle();

    final captured = verify(
      () => todoRepo.move(captureAny(), captureAny()),
    ).captured;
    expect((captured[0] as Todo).id, 'a');
    final sortAt = captured[1] as DateTime;
    expect(sortAt.isBefore(items[1].createdAt), isTrue);
    expect(sortAt.isAfter(items[2].createdAt), isTrue);
  });

  testWidgets('a normal to-do cannot be dragged above priority ones', (
    tester,
  ) async {
    final todoRepo = MockTodoRepository();
    final now = DateTime.now().toUtc();
    when(() => todoRepo.move(any(), any())).thenAnswer((_) async {});
    await pump(tester, [
      todo('p', 'Urgent', priority: true, createdAt: now),
      todo('a', 'First', createdAt: now.subtract(const Duration(hours: 1))),
      todo('b', 'Second', createdAt: now.subtract(const Duration(hours: 2))),
    ], todoRepo: todoRepo);

    final drag = await tester.startGesture(
      tester.getCenter(find.text('Second')),
    );
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
    final step =
        tester.getCenter(find.text('Second')).dy -
        tester.getCenter(find.text('Urgent')).dy;
    for (var i = 0; i < 10; i++) {
      await drag.moveBy(Offset(0, -step * 0.12));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pump(const Duration(milliseconds: 300));
    await drag.up();
    await tester.pumpAndSettle();

    expect(
      find.text('Priority items stay on top. Tap the ! icon to change that.'),
      findsOneWidget,
    );
    final captured = verify(
      () => todoRepo.move(captureAny(), captureAny()),
    ).captured;
    expect((captured[0] as Todo).id, 'b');
    // Top of the normal group: above "First", but no priority.
    expect(
      (captured[1] as DateTime).isAfter(now.subtract(const Duration(hours: 1))),
      isTrue,
    );
  });
}
