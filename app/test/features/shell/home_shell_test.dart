import 'package:flatzhare/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../fakes.dart';

void main() {
  testWidgets('checks every 5 s on the To-dos tab, every 30 s elsewhere', (
    tester,
  ) async {
    final repo = MockFlatRepository();
    when(repo.hasSession).thenAnswer((_) async => true);
    when(repo.cachedState).thenAnswer((_) async => flatState());
    when(repo.fetch).thenAnswer((_) async => flatState());
    final sync = MockSyncController();
    when(sync.sync).thenAnswer((_) async {});
    when(sync.syncAll).thenAnswer((_) async {});

    await tester.pumpWidget(
      ProviderScope(
        overrides: appOverrides(repo, syncController: sync),
        child: const FlatzhareApp(),
      ),
    );
    await tester.pumpAndSettle();
    clearInteractions(sync);

    // A flatmate's new to-do shows up within seconds.
    await tester.pump(const Duration(seconds: 5));
    verify(sync.sync).called(1);
    await tester.pump(const Duration(seconds: 5));
    verify(sync.sync).called(1);

    await tester.tap(find.text('Money'));
    await tester.pump();
    clearInteractions(sync);
    await tester.pump(const Duration(seconds: 25));
    verifyNever(sync.sync);
    await tester.pump(const Duration(seconds: 5));
    verify(sync.sync).called(1);

    // Back on the list: it catches up at once.
    await tester.tap(find.text('To-dos'));
    await tester.pump();
    verify(sync.sync).called(1);
  });
}
