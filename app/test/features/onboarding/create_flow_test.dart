import 'package:flatzhare/app.dart';
import 'package:flatzhare/core/api/api_exception.dart';
import 'package:flatzhare/features/flat/data/flat_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../fakes.dart';

void main() {
  late MockFlatRepository repo;

  setUp(() {
    repo = MockFlatRepository();
    when(() => repo.hasSession()).thenAnswer((_) async => false);
  });

  Future<void> openCreate(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [flatRepositoryProvider.overrideWithValue(repo)],
        retry: (_, _) => null,
        child: const FlatzhareApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create a flat'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the reserved code read-only and creates with it', (
    tester,
  ) async {
    when(
      () => repo.reserveCode(),
    ).thenAnswer((_) async => reservation('tulip-otter-maple-crane'));
    when(
      () => repo.create(code: 'tulip-otter-maple-crane', memberName: 'Anna'),
    ).thenAnswer((_) async => flatState());

    await openCreate(tester);
    expect(find.text('tulip · otter · maple · crane'), findsOneWidget);
    // Only the name can be typed.
    expect(find.byType(TextFormField), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), ' Anna ');
    await tester.tap(find.text('Create flat'));
    await tester.pumpAndSettle();

    verify(
      () => repo.create(code: 'tulip-otter-maple-crane', memberName: 'Anna'),
    ).called(1);
    expect(find.text('Your flat is ready'), findsOneWidget);
  });

  testWidgets('"Other words" reserves a new code', (tester) async {
    final codes = ['tulip-otter-maple-crane', 'acorn-bagel-cider-dodge'];
    when(
      () => repo.reserveCode(),
    ).thenAnswer((_) async => reservation(codes.removeAt(0)));

    await openCreate(tester);
    await tester.tap(find.text('Other words'));
    await tester.pumpAndSettle();
    expect(find.text('acorn · bagel · cider · dodge'), findsOneWidget);
  });

  testWidgets('an expired code is replaced and the user is told', (
    tester,
  ) async {
    final codes = ['tulip-otter-maple-crane', 'acorn-bagel-cider-dodge'];
    when(
      () => repo.reserveCode(),
    ).thenAnswer((_) async => reservation(codes.removeAt(0)));
    when(
      () => repo.create(
        code: 'tulip-otter-maple-crane',
        memberName: any(named: 'memberName'),
      ),
    ).thenThrow(
      const ApiException(ApiErrorKind.conflict, code: 'code_expired'),
    );

    await openCreate(tester);
    await tester.enterText(find.byType(TextFormField), 'Anna');
    await tester.tap(find.text('Create flat'));
    await tester.pumpAndSettle();

    expect(find.textContaining('That code ran out'), findsOneWidget);
    expect(find.text('acorn · bagel · cider · dodge'), findsOneWidget);
  });

  testWidgets('no server: the error shows and Create stays disabled', (
    tester,
  ) async {
    var fail = true;
    when(() => repo.reserveCode()).thenAnswer((_) async {
      if (fail) throw const ApiException(ApiErrorKind.network);
      return reservation('tulip-otter-maple-crane');
    });

    await openCreate(tester);
    expect(
      find.text("Can't reach the server. Check your connection."),
      findsOneWidget,
    );
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);

    fail = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('tulip · otter · maple · crane'), findsOneWidget);
  });
}
