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

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [flatRepositoryProvider.overrideWithValue(repo)],
        retry: (_, _) => null,
        child: const FlatzhareApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a new device lands on the welcome screen', (tester) async {
    await pumpApp(tester);
    expect(find.text('Create a flat'), findsOneWidget);
    expect(find.text('Join with a flat code'), findsOneWidget);
  });

  testWidgets('joining with a messy code normalises it and opens the tabs', (
    tester,
  ) async {
    when(
      () => repo.join(code: 'tulip-otter-maple-crane', memberName: 'Jonas'),
    ).thenAnswer((_) async => flatState());

    await pumpApp(tester);
    await tester.tap(find.text('Join with a flat code'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Tulip Otter MAPLE crane',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '  Jonas ');
    await tester.tap(find.text('Join flat'));
    await tester.pumpAndSettle();

    verify(
      () => repo.join(code: 'tulip-otter-maple-crane', memberName: 'Jonas'),
    ).called(1);
    expect(find.text('tulip · otter · maple · crane'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('a wrong code is shown on the field', (tester) async {
    when(
      () => repo.join(
        code: any(named: 'code'),
        memberName: any(named: 'memberName'),
      ),
    ).thenThrow(const ApiException(ApiErrorKind.notFound));

    await pumpApp(tester);
    await tester.tap(find.text('Join with a flat code'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'one two');
    await tester.enterText(find.byType(TextFormField).at(1), 'Jonas');
    await tester.tap(find.text('Join flat'));
    await tester.pumpAndSettle();
    expect(find.text('A flat code is four words.'), findsOneWidget);
    verifyNever(
      () => repo.join(
        code: any(named: 'code'),
        memberName: any(named: 'memberName'),
      ),
    );

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'one two three four',
    );
    await tester.tap(find.text('Join flat'));
    await tester.pumpAndSettle();
    expect(
      find.text('No flat with this code. Check the four words.'),
      findsOneWidget,
    );
  });
}
