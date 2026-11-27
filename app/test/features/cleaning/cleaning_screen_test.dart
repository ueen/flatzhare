import 'package:flatzhare/app.dart';
import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../fakes.dart';

void main() {
  late MockFlatRepository repo;

  setUpAll(() => registerFallbackValue(const UpdateMemberRequest()));

  setUp(() {
    repo = MockFlatRepository();
    when(() => repo.hasSession()).thenAnswer((_) async => true);
    when(() => repo.cachedState()).thenAnswer((_) async => flatState());
    when(() => repo.fetch()).thenAnswer((_) async => flatState());
  });

  Future<void> openCleaning(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(overrides: appOverrides(repo), child: const FlatzhareApp()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cleaning'));
    await tester.pumpAndSettle();
  }

  testWidgets('lists everyone, me first, all in the flat', (tester) async {
    await openCleaning(tester);
    expect(find.text("Who's in the flat"), findsOneWidget);
    expect(find.text('Anna (you)'), findsOneWidget);
    expect(find.text('Jonas'), findsOneWidget);
    expect(find.text('In the flat'), findsNWidgets(2));
    expect(
      tester.getTopLeft(find.text('Anna (you)')).dy,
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
    await tester.tap(find.text("Until I'm back"));
    await tester.pumpAndSettle();

    final body =
        verify(
              () => repo.updateMember('jonas', captureAny(), version: 1),
            ).captured.single
            as UpdateMemberRequest;
    expect(body.status, MemberStatus.away);
    expect(find.text('Away'), findsOneWidget);
  });
}
