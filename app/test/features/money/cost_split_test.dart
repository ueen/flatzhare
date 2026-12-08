import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flatzhare/features/money/domain/cost_split.dart';
import 'package:flutter_test/flutter_test.dart';

/// The same cases as the API's UnitTest, so app preview and server agree.
void main() {
  test('weightedShares', () {
    expect(weightedShares(100, {'c': 1, 'a': 1, 'b': 1}), {
      'a': 34,
      'b': 33,
      'c': 33,
    });
    // 75.75 / 25.25: the leftover cent goes to the larger remainder.
    expect(weightedShares(101, {'b': 1, 'a': 3}), {'a': 76, 'b': 25});
    // Equal remainders: the smaller id gets it.
    expect(weightedShares(3, {'b': 1, 'a': 1}), {'a': 2, 'b': 1});
    expect(weightedShares(1000, {'a': 0, 'b': 0}), {'a': 500, 'b': 500});
    expect(weightedShares(1000, {'a': 0, 'b': 7}), {'a': 0, 'b': 1000});
    final big = weightedShares(100000000, {'a': 9999000, 'b': 1, 'c': 7777777});
    expect(big.values.fold(0, (a, b) => a + b), 100000000);
  });

  CostSplitMember room(String id, num m2) =>
      CostSplitMember(memberId: id, roomM2: m2);
  const abc = ['a', 'b', 'c'];
  CostSplit area(List<CostSplitMember> members, {int pct = 50, num? total}) =>
      CostSplit(
        mode: CostSplitMode.area,
        equalSharePct: pct,
        totalAreaM2: total,
        members: members,
      );

  test('by room size', () {
    final rooms = [room('a', 20), room('b', 15), room('c', 10)];
    expect(splitShares(150000, area(rooms), abc), {
      'a': 58333,
      'b': 50000,
      'c': 41667,
    });
    final split = area(rooms, pct: 0);
    expect(splitShares(150000, split, abc), {
      'a': 66667,
      'b': 50000,
      'c': 33333,
    });
    // Cleo left; a new member who isn't in the split pays nothing.
    expect(splitShares(150000, split, ['a', 'b', 'd']), {
      'a': 85714,
      'b': 64286,
    });
    // Nobody listed is left: equal.
    expect(splitShares(150000, split, ['d', 'e']), {'d': 75000, 'e': 75000});
  });

  test('by the total area of the flat', () {
    final rooms = [room('a', 20), room('b', 15), room('c', 10)];
    // 35 of 80 m² is common space; the percentage is then ignored.
    expect(commonSpace(area(rooms, pct: 0, total: 80)), (350, 800));
    expect(splitShares(150000, area(rooms, pct: 0, total: 80), abc), {
      'a': 59375,
      'b': 50000,
      'c': 40625,
    });
    // Cleo left: her room is still not common space.
    expect(splitShares(150000, area(rooms, pct: 0, total: 80), ['a', 'b']), {
      'a': 81027,
      'b': 68973,
    });
    expect(splitShares(150000, area(rooms, total: 45), abc), {
      'a': 66667,
      'b': 50000,
      'c': 33333,
    });
  });

  test('set by hand', () {
    var split = area([
      const CostSplitMember(memberId: 'a', roomM2: 20, amountCents: 70000),
      room('b', 15),
      room('c', 10),
    ]);
    // Anna pays 700.00; of the 800.00 left, 400.00 equally, 400.00 as 15 : 10.
    expect(splitShares(150000, split, abc), {
      'a': 70000,
      'b': 44000,
      'c': 36000,
    });
    // 40 % of the whole amount; of the 900.00 left, half equally.
    split = area([
      const CostSplitMember(memberId: 'a', roomM2: 20, percent: 40),
      room('b', 15),
      room('c', 10),
    ]);
    expect(splitShares(150000, split, abc), {
      'a': 60000,
      'b': 49500,
      'c': 40500,
    });
    // Everyone set by hand, and it adds up.
    final all = area(const [
      CostSplitMember(memberId: 'a', amountCents: 90000),
      CostSplitMember(memberId: 'b', percent: 40),
    ]);
    expect(splitShares(150000, all, ['a', 'b']), {'a': 90000, 'b': 60000});
    // Ben left: Anna, the only one listed who is still here, pays it all.
    expect(splitShares(150000, all, ['a', 'c']), {'a': 150000});
    // The costs went down below the amount set by hand: in proportion.
    expect(splitShares(50000, all, ['a']), {'a': 50000});
  });

  test('by percent, by income, equally', () {
    const percent = CostSplit(
      mode: CostSplitMode.percent,
      totalAreaM2: null,
      members: [
        CostSplitMember(memberId: 'a', percent: 33.33),
        CostSplitMember(memberId: 'b', percent: 33.33),
        CostSplitMember(memberId: 'c', percent: 33.34),
      ],
    );
    expect(splitShares(10000, percent, abc), {'a': 3333, 'b': 3333, 'c': 3334});
    const income = CostSplit(
      mode: CostSplitMode.income,
      totalAreaM2: null,
      members: [
        CostSplitMember(memberId: 'a', netIncomeCents: 300000),
        CostSplitMember(memberId: 'b', netIncomeCents: 100000),
        CostSplitMember(memberId: 'c', netIncomeCents: 0),
      ],
    );
    expect(splitShares(1000, income, abc), {'a': 750, 'b': 250, 'c': 0});
    expect(splitShares(1000, null, abc), {'a': 334, 'b': 333, 'c': 333});
  });

  test('monthlyCents', () {
    expect(monthlyCents(150000, FixedCostInterval.monthly), 150000);
    expect(monthlyCents(10000, FixedCostInterval.quarterly), 3333);
    expect(monthlyCents(120000, FixedCostInterval.yearly), 10000);
    expect(monthlyCents(100, FixedCostInterval.yearly), 8);
    expect(monthlyCents(2, FixedCostInterval.quarterly), 1);
  });

  test('areaParts: common space and room per person', () {
    final rooms = [room('a', 20), room('b', 15), room('c', 10)];
    final parts = areaParts(150000, area(rooms), abc);
    expect(parts, {
      'a': (common: 25000, room: 33333),
      'b': (common: 25000, room: 25000),
      'c': (common: 25000, room: 16667),
    });
    // They add up to the shares the split gives.
    final shares = splitShares(150000, area(rooms), abc);
    parts.forEach((id, p) => expect(p.common + p.room, shares[id]));
    // Set by hand: no parts for them.
    final hand = [
      room('a', 20),
      const CostSplitMember(memberId: 'b', amountCents: 30000),
      room('c', 10),
    ];
    expect(areaParts(150000, area(hand), abc).keys, ['a', 'c']);
    expect(areaParts(150000, null, abc), isEmpty);
  });

  test('fixedCostPlan', () {
    FixedCost cost(
      String id,
      int amount,
      FixedCostInterval interval,
      String paidBy, {
      bool equally = false,
    }) => FixedCost(
      id: id,
      title: id,
      amountCents: amount,
      interval: interval,
      monthlyCents: monthlyCents(amount, interval),
      paidBy: paidBy,
      splitEqually: equally,
      active: true,
      shares: const [],
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      version: 1,
    );
    final plan = fixedCostPlan(
      [
        cost('r1', 150000, FixedCostInterval.monthly, 'a'),
        cost('r2', 6000, FixedCostInterval.monthly, 'b', equally: true),
        cost('r3', 120000, FixedCostInterval.yearly, 'a'),
      ],
      area([room('a', 20), room('b', 15), room('c', 10)]),
      1000,
      abc,
    );
    expect(plan.shares['r2'], {'a': 2000, 'b': 2000, 'c': 2000});
    expect(plan.shares['r1'], {'a': 58333, 'b': 50001, 'c': 41666});
    expect(plan.shares['r3'], {'a': 3889, 'b': 3333, 'c': 2778});
    expect(plan.totals, const [
      FixedTotal(
        memberId: 'a',
        totalCents: 65222,
        bufferCents: 1000,
        payTo: [PayTo(memberId: 'b', amountCents: 2031)],
      ),
      FixedTotal(
        memberId: 'b',
        totalCents: 56334,
        bufferCents: 1000,
        payTo: [PayTo(memberId: 'a', amountCents: 54298)],
      ),
      FixedTotal(
        memberId: 'c',
        totalCents: 47444,
        bufferCents: 1000,
        payTo: [
          PayTo(memberId: 'a', amountCents: 45401),
          PayTo(memberId: 'b', amountCents: 2043),
        ],
      ),
    ]);
  });

  test('parseDecimal', () {
    expect(parseDecimal('12', decimals: 1), 12);
    expect(parseDecimal(' 12,5 ', decimals: 1), 12.5);
    expect(parseDecimal('12.55', decimals: 1), isNull);
    expect(parseDecimal('33.34', decimals: 2), 33.34);
    expect(parseDecimal('50', decimals: 0), 50);
    expect(parseDecimal('5.5', decimals: 0), isNull);
    expect(parseDecimal('-1', decimals: 2), isNull);
    expect(parseDecimal('', decimals: 2), isNull);
    expect(parseDecimal('1e3', decimals: 2), isNull);
  });
}
