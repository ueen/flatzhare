import 'package:flatzhare/app.dart';
import 'package:flatzhare/core/api/api_exception.dart';
import 'package:flatzhare/core/api/generated/export.dart';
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
    when(
      () => repo.previewJoin(any()),
    ).thenAnswer((_) async => joinPreview('Sunny Side'));
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: appOverrides(repo),
        retry: (_, _) => null,
        child: const FlatzhareApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openJoin(WidgetTester tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Join with an invitation code'));
    await tester.pumpAndSettle();
  }

  testWidgets('a new device lands on the welcome screen', (tester) async {
    await pumpApp(tester);
    expect(find.text('Create a flat'), findsOneWidget);
    expect(find.text('Join with an invitation code'), findsOneWidget);
  });

  testWidgets('joining with a messy code normalises it and opens the tabs', (
    tester,
  ) async {
    when(
      () => repo.join(code: 'tulip-otter-mango-crane', memberName: 'Jonas'),
    ).thenAnswer((_) async => flatState());

    await pumpApp(tester);
    await tester.tap(find.text('Join with an invitation code'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).at(0),
      ' Tulip  Otter-MANGO_crane ',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '  Jonas ');
    await tester.tap(find.text('Join flat'));
    await tester.pumpAndSettle();

    verify(
      () => repo.join(code: 'tulip-otter-mango-crane', memberName: 'Jonas'),
    ).called(1);
    // The app bar shows the flat's display name.
    expect(find.text('Sunny Side'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('a wrong code is shown on the field', (tester) async {
    when(
      () => repo.join(
        code: any(named: 'code'),
        memberName: any(named: 'memberName'),
      ),
    ).thenThrow(const ApiException(ApiErrorKind.notFound));
    when(
      () => repo.previewJoin(any()),
    ).thenThrow(const ApiException(ApiErrorKind.notFound));

    await pumpApp(tester);
    await tester.tap(find.text('Join with an invitation code'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'tulip otter');
    await tester.enterText(find.byType(TextFormField).at(1), 'Jonas');
    await tester.tap(find.text('Join flat'));
    await tester.pumpAndSettle();
    expect(find.text('An invitation code is four words.'), findsOneWidget);

    // A typo: the word that isn't in the list is named.
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'tulip otter maple crane',
    );
    await tester.tap(find.text('Join flat'));
    await tester.pumpAndSettle();
    expect(
      find.text('Not in the word list: maple. Check the spelling.'),
      findsOneWidget,
    );
    verifyNever(
      () => repo.join(
        code: any(named: 'code'),
        memberName: any(named: 'memberName'),
      ),
    );

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'tulip otter mango crane',
    );
    await tester.tap(find.text('Join flat'));
    await tester.pumpAndSettle();
    expect(
      find.text('No flat with this code. Check the four words.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'the invite shows who hasn\'t joined yet; picking a name claims it',
    (tester) async {
      when(() => repo.previewJoin('tulip-otter-mango-crane')).thenAnswer(
        (_) async => joinPreview('Sunny Side', [
          const JoinMember(id: 'm2', name: 'Jonas', joined: false),
          const JoinMember(id: 'm3', name: 'Mia', joined: false),
        ]),
      );
      when(
        () => repo.join(code: 'tulip-otter-mango-crane', memberId: 'm3'),
      ).thenAnswer((_) async => flatState());

      await openJoin(tester);
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'tulip otter mango crane',
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.text("You're joining Sunny Side"), findsOneWidget);
      expect(find.text('Who are you?'), findsOneWidget);
      // No name field until "Someone new" is picked.
      expect(find.byType(TextFormField), findsOneWidget);

      await tester.tap(find.text('Join flat'));
      await tester.pumpAndSettle();
      expect(find.text('Pick your name, or Someone new.'), findsOneWidget);

      await tester.tap(find.text('Someone new'));
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsNWidgets(2));
      final name = tester.widget<EditableText>(
        find.descendant(
          of: find.widgetWithText(TextFormField, 'Your name'),
          matching: find.byType(EditableText),
        ),
      );
      expect(name.focusNode.hasFocus, isTrue, reason: 'ready to type');

      await tester.tap(find.text('Mia'));
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsOneWidget);
      await tester.tap(find.text('Join flat'));
      await tester.pumpAndSettle();

      verify(
        () => repo.join(code: 'tulip-otter-mango-crane', memberId: 'm3'),
      ).called(1);
      expect(find.byType(NavigationBar), findsOneWidget);
    },
  );

  testWidgets('a flatmate removed meanwhile asks to pick again', (
    tester,
  ) async {
    var members = [
      const JoinMember(id: 'm2', name: 'Jonas', joined: false),
      const JoinMember(id: 'm3', name: 'Mia', joined: false),
    ];
    when(
      () => repo.previewJoin(any()),
    ).thenAnswer((_) async => joinPreview('Sunny Side', members));
    when(
      () => repo.join(
        code: any(named: 'code'),
        memberId: 'm3',
      ),
    ).thenAnswer((_) async {
      members = [const JoinMember(id: 'm2', name: 'Jonas', joined: false)];
      throw const ApiException(ApiErrorKind.notFound, code: 'not_found');
    });

    await openJoin(tester);
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'tulip-otter-mango-crane',
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mia'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Join flat'));
    await tester.pumpAndSettle();

    expect(
      find.text('That flatmate is no longer in the flat. Pick again.'),
      findsOneWidget,
    );
    expect(find.text('Mia'), findsNothing);
    expect(find.text('Jonas'), findsOneWidget);
  });

  testWidgets('picking a flatmate who joined signs this device in as them', (
    tester,
  ) async {
    when(() => repo.previewJoin(any())).thenAnswer(
      (_) async => joinPreview('Sunny Side', [
        const JoinMember(id: 'm1', name: 'Anna', joined: true),
        const JoinMember(id: 'm2', name: 'Jonas', joined: false),
      ]),
    );
    when(
      () => repo.join(code: 'tulip-otter-mango-crane', memberId: 'm1'),
    ).thenAnswer((_) async => flatState());

    await openJoin(tester);
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'tulip-otter-mango-crane',
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anna'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('This device signs in as Anna.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Join flat'));
    await tester.pumpAndSettle();

    verify(
      () => repo.join(code: 'tulip-otter-mango-crane', memberId: 'm1'),
    ).called(1);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('someone new under an open name is pointed at that name', (
    tester,
  ) async {
    when(() => repo.previewJoin(any())).thenAnswer(
      (_) async => joinPreview('Sunny Side', [
        const JoinMember(id: 'm2', name: 'Jonas', joined: false),
      ]),
    );

    await openJoin(tester);
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'tulip-otter-mango-crane',
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Someone new'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(1), ' jonas');
    await tester.tap(find.text('Join flat'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining("jonas is already on the list. If that's you"),
      findsOneWidget,
    );
    verifyNever(
      () => repo.join(
        code: any(named: 'code'),
        memberName: any(named: 'memberName'),
      ),
    );
  });

  testWidgets('a name a joined flatmate has shows under the field', (
    tester,
  ) async {
    when(
      () => repo.join(
        code: any(named: 'code'),
        memberName: 'Anna',
      ),
    ).thenThrow(const ApiException(ApiErrorKind.conflict, code: 'name_taken'));
    when(
      () => repo.join(
        code: any(named: 'code'),
        memberName: 'Anna B.',
      ),
    ).thenAnswer((_) async => flatState());

    await openJoin(tester);
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'tulip-otter-mango-crane',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'Anna');
    await tester.tap(find.text('Join flat'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Someone is already called Anna.'),
      findsOneWidget,
    );

    // Typing clears the hint; with an initial it goes through.
    await tester.enterText(find.byType(TextFormField).at(1), 'Anna B.');
    await tester.pump();
    expect(find.textContaining('Someone is already called'), findsNothing);
    await tester.tap(find.text('Join flat'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
