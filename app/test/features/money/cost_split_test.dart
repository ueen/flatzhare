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

  test('by room size', () {
    var split = CostSplit(
      mode: CostSplitMode.area,
      equalSharePct: 50,
      members: [room('a', 20), room('b', 15), room('c', 10)],
    );
    const abc = ['a', 'b', 'c'];
    expect(
      fixedCostShares(150000, current: abc, splitBetween: abc, split: split),
      {'a': 58333, 'b': 50000, 'c': 41667},
    );
    split = split.copyWith(equalSharePct: 0);
    expect(fixedCostShares(150000, current: abc, split: split), {
      'a': 66667,
      'b': 50000,
      'c': 33333,
    });
    // Cleo left; a new member who isn't in the split pays nothing.
    expect(fixedCostShares(150000, current: ['a', 'b', 'd'], split: split), {
      'a': 85714,
      'b': 64286,
    });
    // Nobody listed is left: equal.
    expect(fixedCostShares(150000, current: ['d', 'e'], split: split), {
      'd': 75000,
      'e': 75000,
    });
  });

  test('set by hand, and the buffer', () {
    const abc = ['a', 'b', 'c'];
    var split = CostSplit(
      mode: CostSplitMode.area,
      equalSharePct: 50,
      members: [
        const CostSplitMember(memberId: 'a', roomM2: 20, amountCents: 70000),
        room('b', 15),
        room('c', 10),
      ],
    );
    // Anna pays 700.00; of the 800.00 left, 400.00 equally, 400.00 as 15 : 10.
    expect(fixedCostShares(150000, current: abc, split: split), {
      'a': 70000,
      'b': 44000,
      'c': 36000,
    });
    // 40 % of the whole amount; of the 900.00 left, half equally.
    split = split.copyWith(
      members: [
        const CostSplitMember(memberId: 'a', roomM2: 20, percent: 40),
        room('b', 15),
        room('c', 10),
      ],
    );
    expect(fixedCostShares(150000, current: abc, split: split), {
      'a': 60000,
      'b': 49500,
      'c': 40500,
    });
    // Everyone set by hand, and it adds up.
    const all = CostSplit(
      mode: CostSplitMode.area,
      equalSharePct: 50,
      members: [
        CostSplitMember(memberId: 'a', amountCents: 90000),
        CostSplitMember(memberId: 'b', percent: 40),
      ],
    );
    expect(fixedCostShares(150000, current: ['a', 'b'], split: all), {
      'a': 90000,
      'b': 60000,
    });
    // Ben left: Anna, the only one listed who is still here, pays it all.
    expect(fixedCostShares(150000, current: ['a', 'c'], split: all), {
      'a': 150000,
    });
    // A buffer goes on top of every share.
    expect(fixedCostShares(1000, current: ['a', 'b'], bufferCents: 100), {
      'a': 600,
      'b': 600,
    });
    expect(
      fixedCostShares(
        150000,
        current: ['a', 'b'],
        split: all,
        bufferCents: 100,
      ),
      {'a': 90100, 'b': 60100},
    );
  });

  test('by percent, by income, equally', () {
    const abc = ['a', 'b', 'c'];
    const percent = CostSplit(
      mode: CostSplitMode.percent,
      equalSharePct: 50,
      members: [
        CostSplitMember(memberId: 'a', percent: 33.33),
        CostSplitMember(memberId: 'b', percent: 33.33),
        CostSplitMember(memberId: 'c', percent: 33.34),
      ],
    );
    expect(fixedCostShares(10000, current: abc, split: percent), {
      'a': 3333,
      'b': 3333,
      'c': 3334,
    });
    const income = CostSplit(
      mode: CostSplitMode.income,
      equalSharePct: 50,
      members: [
        CostSplitMember(memberId: 'a', netIncomeCents: 300000),
        CostSplitMember(memberId: 'b', netIncomeCents: 100000),
        CostSplitMember(memberId: 'c', netIncomeCents: 0),
      ],
    );
    expect(fixedCostShares(1000, current: abc, split: income), {
      'a': 750,
      'b': 250,
      'c': 0,
    });
    expect(fixedCostShares(1000, current: abc, splitBetween: ['a', 'c', 'x']), {
      'a': 500,
      'c': 500,
    });
    expect(fixedCostShares(1000, current: abc, splitBetween: ['x']), {
      'a': 334,
      'b': 333,
      'c': 333,
    });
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
