import 'package:flatzhare/app.dart';
import 'package:flatzhare/core/api/generated/export.dart';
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

  testWidgets('priority first, newest first, done folded away', (tester) async {
    final t = DateTime.utc(2026, 11, 20);
    await pump(tester, [
      todo('a', 'Buy milk', createdAt: t),
      todo('b', 'Fix the tap', createdAt: t.add(const Duration(days: 1))),
      todo('c', 'Pay rent', priority: true, createdAt: t, assigneeId: 'jonas'),
      todo('d', 'Old chore', createdAt: t, doneAt: t, doneBy: 'jonas'),
    ]);

    double y(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(y('Pay rent'), lessThan(y('Fix the tap')));
    expect(y('Fix the tap'), lessThan(y('Buy milk')));
    expect(find.text('For Jonas · added by you'), findsOneWidget);

    expect(find.text('Old chore'), findsNothing);
    await tester.tap(find.text('Done (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Old chore'), findsOneWidget);
    expect(find.text('Done by Jonas'), findsOneWidget);
  });
}
