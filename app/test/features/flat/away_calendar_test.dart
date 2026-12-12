import 'package:flatzhare/features/flat/presentation/away.dart';
import 'package:flatzhare/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<(DateTime?, DateTime)? Function()> open(WidgetTester tester) async {
    (DateTime?, DateTime)? popped;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                popped = await showDialog<(DateTime?, DateTime)>(
                  context: context,
                  builder: (_) => AwayCalendar(today: DateTime(2026, 12, 11)),
                ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return () => popped;
  }

  testWidgets('one tap on the day back, leaving today', (tester) async {
    final result = await open(tester);
    await tester.tap(find.text('20'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(result(), (null, DateTime(2026, 12, 20)));
  });

  testWidgets('a day already past is the day leaving', (tester) async {
    final result = await open(tester);
    // Forgot to say so: left on Monday.
    await tester.tap(find.text('7'));
    await tester.pumpAndSettle();
    expect(find.text('Today'), findsNothing);
    await tester.tap(find.text('14'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(result(), (DateTime(2026, 12, 7), DateTime(2026, 12, 14)));
  });

  testWidgets('leaving goes back four weeks, not more', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(find.text('November 2026'), findsOneWidget);
    // 27 days back is the 14th; the 13th is out of reach.
    final enabled = tester.widget<InkWell>(
      find.ancestor(of: find.text('14'), matching: find.byType(InkWell)),
    );
    final disabled = tester.widget<InkWell>(
      find.ancestor(of: find.text('13'), matching: find.byType(InkWell)),
    );
    expect(enabled.onTap, isNotNull);
    expect(disabled.onTap, isNull);
    expect(
      tester
          .widget<IconButton>(
            find.ancestor(
              of: find.byIcon(Icons.chevron_left),
              matching: find.byType(IconButton),
            ),
          )
          .onPressed,
      isNull,
    );
  });
}
