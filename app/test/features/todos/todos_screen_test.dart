import 'package:flatzhare/app.dart';
import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../fakes.dart';

void main() {
  late MockFlatRepository repo;

  setUp(() {
    repo = MockFlatRepository();
    when(() => repo.hasSession()).thenAnswer((_) async => true);
    when(() => repo.cachedState()).thenAnswer((_) async => flatState());
    when(() => repo.fetch()).thenAnswer((_) async => flatState());
  });

  Future<void> pump(WidgetTester tester, List<Todo> todos) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: appOverrides(repo, todos: todos),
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
    final t = DateTime.utc(2026, 11, 20);
    await pump(tester, [
      todo('a', 'Buy milk', createdAt: t, createdBy: 'jonas'),
      todo('b', 'Fix the tap', createdAt: t.add(const Duration(days: 1))),
      todo('c', 'Pay rent', priority: true, createdAt: t),
      todo('d', 'Old chore', createdAt: t, doneAt: t, doneBy: 'jonas'),
    ]);

    double y(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(y('Pay rent'), lessThan(y('Fix the tap')));
    expect(y('Fix the tap'), lessThan(y('Buy milk')));
    expect(find.text('Added by Jonas'), findsOneWidget);

    // Done ones stay visible for everyone, under the separator, greyed out.
    expect(y('Done · cleared after 7 days'), greaterThan(y('Buy milk')));
    expect(y('Old chore'), greaterThan(y('Done · cleared after 7 days')));
    expect(find.text('Done by Jonas'), findsOneWidget);
    final faded = tester.widget<Opacity>(
      find.ancestor(of: find.text('Old chore'), matching: find.byType(Opacity)),
    );
    expect(faded.opacity, lessThan(1));
  });

  testWidgets('the sheet has just the text, priority and Save', (tester) async {
    await pump(tester, [todo('a', 'Buy milk')]);
    await tester.tap(find.text('Buy milk'));
    await tester.pumpAndSettle();
    expect(find.text('Priority'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Delete'), findsNothing);
  });
}
