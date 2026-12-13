import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flatzhare/features/money/presentation/fixed_costs_chart_screen.dart';
import 'package:flatzhare/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes.dart';

/// How each part of the diagram is explained under the bar.
void main() {
  final l = lookupAppLocalizations(const Locale('en'));
  final costs = [
    fixedCost('r', 'Rent', 100000),
    fixedCost('i', 'Internet', 4000, splitEqually: true),
  ];

  List<ChartRow> rows(CostSplit split) => fixedChartRows(
    moneyOverview(
      fixedCosts: costs,
      fixedSplit: FixedSplit(
        split: split,
        bufferCents: 0,
        updatedAt: null,
        version: 1,
      ),
    ),
    'me',
    l,
  );

  ChartRow row(List<ChartRow> rows, String id) =>
      rows.singleWhere((r) => r.memberId == id);

  ChartPart part(ChartRow row, String label) =>
      row.parts.singleWhere((p) => p.label == label);

  test('equal split: nothing to explain', () {
    final r = rows(
      const CostSplit(
        mode: CostSplitMode.equal,
        totalAreaM2: null,
        equalSharePct: 50,
        members: [],
      ),
    );
    for (final p in row(r, 'me').parts) {
      expect(p.basis, isNull);
      expect(p.common, 0);
    }
  });

  test('percent split: the rent by share, the internet equally', () {
    final r = rows(
      const CostSplit(
        mode: CostSplitMode.percent,
        totalAreaM2: null,
        equalSharePct: 50,
        members: [
          CostSplitMember(memberId: 'me', percent: 60),
          CostSplitMember(memberId: 'jonas', percent: 40),
        ],
      ),
    );
    final me = row(r, 'me');
    expect(part(me, 'Rent').cents, 60000);
    expect(part(me, 'Rent').basis, PartBasis.percent);
    expect(part(me, 'Internet').basis, PartBasis.equally);
    expect(me.poolPct, closeTo(60, 0.001));
    expect(row(r, 'jonas').poolPct, closeTo(40, 0.001));
  });

  test('room sizes: common space and room apart, a set share by hand', () {
    final r = rows(
      const CostSplit(
        mode: CostSplitMode.area,
        totalAreaM2: null,
        equalSharePct: 50,
        members: [
          CostSplitMember(memberId: 'me', roomM2: 20),
          CostSplitMember(memberId: 'jonas', amountCents: 30000),
        ],
      ),
    );
    final rent = part(row(r, 'me'), 'Rent');
    expect(rent.basis, PartBasis.rooms);
    expect(rent.cents, 70000);
    expect(rent.common, greaterThan(0));
    expect(rent.common, lessThan(rent.cents));
    expect(row(r, 'me').roomM2, 20);
    expect(part(row(r, 'jonas'), 'Rent').basis, PartBasis.byHand);
    expect(part(row(r, 'jonas'), 'Rent').cents, 30000);
  });
}
