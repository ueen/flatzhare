import 'package:flatzhare/app.dart';
import 'package:flatzhare/core/api/api_server.dart';
import 'package:flatzhare/core/router/app_router.dart';
import 'package:flatzhare/core/storage/session_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../fakes.dart';

void main() {
  late MockFlatRepository repo;
  late List<String> checked;
  late bool answers;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    repo = MockFlatRepository();
    when(() => repo.hasSession()).thenAnswer((_) async => false);
    when(
      () => repo.previewJoin(any()),
    ).thenAnswer((_) async => joinPreview('Sunny Side'));
    checked = [];
    answers = true;
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...appOverrides(repo),
          serverCheckProvider.overrideWithValue((base) async {
            checked.add(base);
            return answers;
          }),
        ],
        retry: (_, _) => null,
        child: const FlatzhareApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  String codeField(WidgetTester tester) => tester
      .widget<EditableText>(find.byType(EditableText).first)
      .controller
      .text;

  Future<void> tapServerLink(WidgetTester tester) async {
    final link = find.byKey(const ValueKey('server-link'));
    await tester.scrollUntilVisible(
      link,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(link);
    await tester.pumpAndSettle();
  }

  testWidgets('a self-hosted server is checked before it is used', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Create a flat'));
    await tester.pumpAndSettle();
    await tapServerLink(tester);
    expect(find.text('Server'), findsOneWidget);

    final field = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(field, 'ftp://flat.example.com');
    await tester.tap(find.text('Use'));
    await tester.pumpAndSettle();
    expect(find.text('Enter an https:// address.'), findsOneWidget);
    expect(checked, isEmpty);

    answers = false;
    await tester.enterText(field, 'flat.example.com/api/');
    await tester.tap(find.text('Use'));
    await tester.pumpAndSettle();
    expect(checked, ['https://flat.example.com/api/v1']);
    expect(find.textContaining('No Flatzhare server answers'), findsOneWidget);

    answers = true;
    await tester.tap(find.text('Use'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Server: flat.example.com/api'), findsOneWidget);
    expect(
      await SessionStorage().readServer(),
      'https://flat.example.com/api/v1',
    );

    // Empty goes back to the default, without a check.
    await tapServerLink(tester);
    await tester.enterText(field, '');
    await tester.tap(find.text('Use'));
    await tester.pumpAndSettle();
    expect(checked, hasLength(2));
    expect(await SessionStorage().readServer(), isNull);
    expect(find.text('Server: flat.example.com/api'), findsNothing);
  });

  testWidgets('joining can pick the server and looks the code up there', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Join with an invitation code'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).first,
      'tulip otter mango crane',
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    verify(() => repo.previewJoin('tulip-otter-mango-crane')).called(1);

    await tapServerLink(tester);
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'flat.example.com',
    );
    await tester.tap(find.text('Use'));
    await tester.pumpAndSettle();
    expect(await SessionStorage().readServer(), 'https://flat.example.com/v1');
    expect(find.text('Server: flat.example.com'), findsOneWidget);
    // Same code, asked again on the new server.
    verify(() => repo.previewJoin('tulip-otter-mango-crane')).called(1);
  });

  testWidgets('a pasted invite link sets the server and keeps the code', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Join with an invitation code'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).first,
      'Join us: https://ueen.github.io/flatzhare/join'
      '?server=${Uri.encodeQueryComponent('https://flat.example.com/v1')}'
      '#tulip-otter-mango-crane',
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(await SessionStorage().readServer(), 'https://flat.example.com/v1');
    expect(codeField(tester), 'tulip-otter-mango-crane');
    verify(() => repo.previewJoin('tulip-otter-mango-crane')).called(1);
  });

  testWidgets('an invite link brings its server along', (tester) async {
    await pumpApp(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(FlatzhareApp)),
    );
    container
        .read(routerProvider)
        .go(
          '${Routes.join}?server=${Uri.encodeQueryComponent('https://flat.example.com/v1')}'
          '#tulip-otter-mango-crane',
        );
    await tester.pumpAndSettle();

    expect(await SessionStorage().readServer(), 'https://flat.example.com/v1');
    expect(find.text('Server: flat.example.com'), findsOneWidget);
    verify(() => repo.previewJoin('tulip-otter-mango-crane')).called(1);
  });

  testWidgets('a second invite link on the join screen replaces the first', (
    tester,
  ) async {
    await pumpApp(tester);
    final router = ProviderScope.containerOf(
      tester.element(find.byType(FlatzhareApp)),
    ).read(routerProvider);
    router.go('${Routes.join}#tulip-otter-mango-crane');
    await tester.pumpAndSettle();
    // Only the part after the # changes: the same screen stays.
    router.go(
      '${Routes.join}?server=${Uri.encodeQueryComponent('https://flat.example.com/v1')}'
      '#crane-mango-otter-tulip',
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(codeField(tester), 'crane-mango-otter-tulip');
    expect(await SessionStorage().readServer(), 'https://flat.example.com/v1');
    verify(() => repo.previewJoin('crane-mango-otter-tulip')).called(1);
  });
}
