import 'package:flatzhare/app.dart';
import 'package:flatzhare/core/api/api_exception.dart';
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
        overrides: appOverrides(repo),
        retry: (_, _) => null,
        child: const FlatzhareApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create a flat'));
    await tester.pumpAndSettle();
  }

  /// The button sits below the fields; scroll to it first.
  Future<void> tapCreate(WidgetTester tester) async {
    final button = find.widgetWithText(FilledButton, 'Create flat');
    // The list builds lazily: scroll it in, then all the way into view.
    await tester.scrollUntilVisible(
      button,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  testWidgets('shows the reserved code read-only and creates with it', (
    tester,
  ) async {
    when(
      () => repo.reserveCode(),
    ).thenAnswer((_) async => reservation('tulip-otter-maple-crane'));
    when(
      () => repo.create(
        code: 'tulip-otter-maple-crane',
        name: 'Sunny Side',
        memberName: 'Anna',
      ),
    ).thenAnswer((_) async => flatState());

    await openCreate(tester);
    expect(find.text('tulip-otter-maple-crane'), findsOneWidget);
    // The code can't be typed; only the flat's display name and the user's name.
    expect(find.byType(TextFormField), findsNWidgets(2));

    // Both are required.
    await tapCreate(tester);
    expect(find.text('Please fill this in.'), findsNWidgets(2));

    await tester.enterText(find.byType(TextFormField).at(0), ' Sunny Side ');
    await tester.enterText(find.byType(TextFormField).at(1), ' Anna ');
    await tapCreate(tester);

    verify(
      () => repo.create(
        code: 'tulip-otter-maple-crane',
        name: 'Sunny Side',
        memberName: 'Anna',
      ),
    ).called(1);
    expect(find.text('Your flat is ready'), findsOneWidget);
    expect(find.text('Invite to Sunny Side'), findsOneWidget);
  });

  testWidgets('"Other words" reserves a new code', (tester) async {
    final codes = ['tulip-otter-maple-crane', 'acorn-bagel-cider-dodge'];
    when(
      () => repo.reserveCode(),
    ).thenAnswer((_) async => reservation(codes.removeAt(0)));

    await openCreate(tester);
    await tester.tap(find.text('Other words'));
    await tester.pumpAndSettle();
    expect(find.text('acorn-bagel-cider-dodge'), findsOneWidget);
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
        name: any(named: 'name'),
        memberName: any(named: 'memberName'),
      ),
    ).thenThrow(
      const ApiException(ApiErrorKind.conflict, code: 'code_expired'),
    );

    await openCreate(tester);
    await tester.enterText(find.byType(TextFormField).at(0), 'Home');
    await tester.enterText(find.byType(TextFormField).at(1), 'Anna');
    await tapCreate(tester);

    expect(find.textContaining('That code ran out'), findsOneWidget);
    expect(find.text('acorn-bagel-cider-dodge'), findsOneWidget);
  });

  testWidgets('flatmates are added as chips and sent with the flat', (
    tester,
  ) async {
    when(
      () => repo.reserveCode(),
    ).thenAnswer((_) async => reservation('tulip-otter-maple-crane'));
    when(
      () => repo.create(
        code: any(named: 'code'),
        name: any(named: 'name'),
        memberName: any(named: 'memberName'),
        flatmates: any(named: 'flatmates'),
      ),
    ).thenAnswer((_) async => flatState());

    await openCreate(tester);
    await tester.enterText(find.byType(TextFormField).at(0), 'Home');
    await tester.enterText(find.byType(TextFormField).at(1), 'Anna');
    final flatmate = find.widgetWithText(TextField, 'Who else lives here?');
    await tester.enterText(flatmate, ' Jonas ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    // The same name twice (any case) stays one chip.
    await tester.enterText(flatmate, 'jonas');
    await tester.tap(find.byTooltip('Add'));
    await tester.pumpAndSettle();
    await tester.enterText(flatmate, 'Mia');
    await tester.tap(find.byTooltip('Add'));
    await tester.pumpAndSettle();
    await tester.enterText(flatmate, 'Lea');
    await tester.tap(find.byTooltip('Add'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(InputChip, 'Jonas'), findsOneWidget);

    // Remove Lea again.
    tester
        .widget<InputChip>(find.widgetWithText(InputChip, 'Lea'))
        .onDeleted!();
    await tester.pumpAndSettle();
    expect(find.widgetWithText(InputChip, 'Lea'), findsNothing);
    // A name still in the field is added on Create.
    await tester.enterText(flatmate, 'Sam');
    await tapCreate(tester);

    verify(
      () => repo.create(
        code: 'tulip-otter-maple-crane',
        name: 'Home',
        memberName: 'Anna',
        flatmates: ['Jonas', 'Mia', 'Sam'],
      ),
    ).called(1);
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
    final create = find.widgetWithText(FilledButton, 'Create flat');
    await tester.scrollUntilVisible(
      create,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    final button = tester.widget<FilledButton>(create);
    expect(button.onPressed, isNull);

    fail = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('tulip-otter-maple-crane'), findsOneWidget);
  });
}
