import 'package:flatzhare/app.dart';
import 'package:flatzhare/core/api/api_exception.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../fakes.dart';

const _first = 'tulip-otter-mango-crane';
const _second = 'acorn-bagel-cider-dodge';

void main() {
  late MockFlatRepository repo;

  setUp(() {
    repo = MockFlatRepository();
    when(() => repo.hasSession()).thenAnswer((_) async => false);
  });

  Future<void> openCreate(
    WidgetTester tester, {
    List<String> codes = const [_first, _second],
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: appOverrides(repo, codes: codes),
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

  testWidgets('shows the code made on the device and creates with it', (
    tester,
  ) async {
    when(
      () => repo.create(code: _first, name: 'Sunny Side', memberName: 'Anna'),
    ).thenAnswer((_) async => flatState());

    await openCreate(tester);
    expect(find.text(_first), findsOneWidget);
    // The code can't be typed; only the flat's display name and the user's name.
    expect(find.byType(TextFormField), findsNWidgets(2));

    // Both are required.
    await tapCreate(tester);
    expect(find.text('Please fill this in.'), findsNWidgets(2));

    await tester.enterText(find.byType(TextFormField).at(0), ' Sunny Side ');
    await tester.enterText(find.byType(TextFormField).at(1), ' Anna ');
    await tapCreate(tester);

    verify(
      () => repo.create(code: _first, name: 'Sunny Side', memberName: 'Anna'),
    ).called(1);
    expect(find.text('Your flat is ready'), findsOneWidget);
    expect(find.text('Invite to Sunny Side'), findsOneWidget);
    expect(find.text(_first), findsOneWidget);
  });

  testWidgets('"Other words" makes a new code', (tester) async {
    await openCreate(tester);
    await tester.tap(find.text('Other words'));
    await tester.pumpAndSettle();
    expect(find.text(_second), findsOneWidget);
  });

  testWidgets('a code another flat has is replaced and the user is told', (
    tester,
  ) async {
    when(
      () => repo.create(
        code: _first,
        name: any(named: 'name'),
        memberName: any(named: 'memberName'),
      ),
    ).thenThrow(const ApiException(ApiErrorKind.conflict, code: 'code_taken'));

    await openCreate(tester);
    await tester.enterText(find.byType(TextFormField).at(0), 'Home');
    await tester.enterText(find.byType(TextFormField).at(1), 'Anna');
    await tapCreate(tester);

    expect(find.textContaining('Another flat already has'), findsOneWidget);
    expect(find.text(_second), findsOneWidget);
  });

  testWidgets('no server: the error shows and the code stays', (tester) async {
    when(
      () => repo.create(
        code: _first,
        name: any(named: 'name'),
        memberName: any(named: 'memberName'),
      ),
    ).thenThrow(const ApiException(ApiErrorKind.network));

    await openCreate(tester);
    await tester.enterText(find.byType(TextFormField).at(0), 'Home');
    await tester.enterText(find.byType(TextFormField).at(1), 'Anna');
    await tapCreate(tester);

    expect(
      find.text("Can't reach the server. Check your connection."),
      findsOneWidget,
    );
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text(_first), findsOneWidget);
  });

  testWidgets('each tap on Add flatmate adds a name field', (tester) async {
    when(
      () => repo.create(
        code: any(named: 'code'),
        name: any(named: 'name'),
        memberName: any(named: 'memberName'),
        flatmates: any(named: 'flatmates'),
      ),
    ).thenAnswer((_) async => flatState());

    // Tall enough that every field is built.
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openCreate(tester);
    await tester.enterText(find.byType(TextFormField).at(0), 'Home');
    await tester.enterText(find.byType(TextFormField).at(1), 'Anna');
    final fields = find.widgetWithText(TextField, "A flatmate's name");
    expect(fields, findsNothing);

    for (final name in [' Jonas ', 'jonas', 'Mia', 'anna ', 'Lea', '']) {
      await tester.tap(find.text('Add flatmate'));
      await tester.pumpAndSettle();
      if (name.isNotEmpty) await tester.enterText(fields.last, name);
    }
    expect(find.byTooltip('Remove'), findsNWidgets(6));

    // Remove Lea's field again.
    await tester.tap(find.byTooltip('Remove').at(4));
    await tester.pumpAndSettle();
    expect(find.text('Lea'), findsNothing);

    // Two flatmates can't share a name, and the user can't add themselves.
    await tapCreate(tester);
    expect(
      find.textContaining('Someone is already called jonas.'),
      findsOneWidget,
    );
    expect(
      find.text("That's your own name. Enter another flatmate here."),
      findsOneWidget,
    );
    verifyNever(
      () => repo.create(
        code: any(named: 'code'),
        name: any(named: 'name'),
        memberName: any(named: 'memberName'),
        flatmates: any(named: 'flatmates'),
      ),
    );

    // Without the repeats it goes through; empty fields are left out.
    await tester.tap(find.byTooltip('Remove').at(3));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove').at(1));
    await tester.pumpAndSettle();
    await tapCreate(tester);
    verify(
      () => repo.create(
        code: _first,
        name: 'Home',
        memberName: 'Anna',
        flatmates: ['Jonas', 'Mia'],
      ),
    ).called(1);
  });

  testWidgets('a name the server already has shows the hint', (tester) async {
    when(
      () => repo.create(
        code: any(named: 'code'),
        name: any(named: 'name'),
        memberName: any(named: 'memberName'),
      ),
    ).thenThrow(const ApiException(ApiErrorKind.conflict, code: 'name_taken'));

    await openCreate(tester);
    await tester.enterText(find.byType(TextFormField).at(0), 'Home');
    await tester.enterText(find.byType(TextFormField).at(1), 'Anna');
    await tapCreate(tester);
    expect(
      find.textContaining('Someone in the flat already has this name.'),
      findsOneWidget,
    );
  });
}
