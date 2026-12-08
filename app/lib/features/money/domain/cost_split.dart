import '../../../core/api/generated/export.dart';

/// The largest net income the API takes (500,000.00 per month).
const maxIncomeCents = 50000000;

/// The largest room the API takes, in m².
const maxRoomM2 = 999.9;

/// The largest whole flat the API takes, in m².
const maxFlatAreaM2 = 9999.9;

/// The largest buffer per person and month the API takes (10,000.00).
const maxBufferCents = 1000000;

/// How the flat's split shares [amount], mirrored from the API
/// (`split_shares` in `api/index.php`) so the editor can preview exactly what
/// the server will compute. Keep both in step; the unit tests use the same
/// cases.
///
/// Only [current] members share. Members the split lists who have left drop
/// out and the others share their part; if nobody listed is left, everyone
/// current shares equally. Away members still share.
Map<String, int> splitShares(
  int amount,
  CostSplit? split,
  List<String> current,
) {
  final mode = split?.mode ?? CostSplitMode.equal;
  if (split == null || mode == CostSplitMode.equal) {
    return equalShares(amount, current);
  }
  final listed = [
    for (final m in split.members)
      if (current.contains(m.memberId)) m,
  ];
  if (listed.isEmpty) return equalShares(amount, current);
  if (mode == CostSplitMode.area) {
    final (common, of) = commonSpace(split);
    return _areaShares(amount, listed, common, of);
  }
  return weightedShares(amount, {
    for (final m in listed)
      m.memberId: mode == CostSplitMode.percent
          ? decimalUnits(m.percent, 100)
          : m.netIncomeCents ?? 0,
  });
}

/// The common space of an area split as a fraction `(common, of)`: from the
/// flat's total area when it is set (everything that isn't someone's room,
/// counting the rooms of everyone listed, also those who left), else
/// `equalSharePct` of 100.
(int, int) commonSpace(CostSplit split) {
  final total = decimalUnits(split.totalAreaM2, 10);
  if (total <= 0) return (split.equalSharePct, 100);
  final rooms = _sum([
    for (final m in split.members) decimalUnits(m.roomM2, 10),
  ]);
  return (total - rooms > 0 ? total - rooms : 0, total);
}

/// Area mode: members set by hand keep their share (a fixed amount, or a
/// percent of the whole amount). Of what's left, [common] ÷ [of] is split
/// equally between the others and the rest by room m². If everyone is set by
/// hand, a leftover (someone listed has left) goes in proportion to their
/// shares.
///
/// [parts], when given, gets the common-space and room part of everyone who
/// goes by room size (both sum to their share).
Map<String, int> _areaShares(
  int amount,
  List<CostSplitMember> listed,
  int common,
  int of, {
  Map<String, AreaPart>? parts,
}) {
  final fixed = <String, int>{};
  final percent = <String, int>{};
  final rooms = <String, int>{};
  for (final m in listed) {
    if (m.amountCents case final cents?) {
      fixed[m.memberId] = cents;
    } else if (m.percent case final p?) {
      percent[m.memberId] = decimalUnits(p, 100);
    } else {
      rooms[m.memberId] = decimalUnits(m.roomM2, 10);
    }
  }
  var left = amount - _sum(fixed.values);
  if (left < 0) {
    return {
      ...weightedShares(amount, fixed),
      for (final id in [...percent.keys, ...rooms.keys]) id: 0,
    };
  }
  final shares = {...fixed};
  if (percent.isNotEmpty) {
    final byPercent = handSetPercentCents(amount, _sum(percent.values));
    shares.addAll(weightedShares(byPercent < left ? byPercent : left, percent));
    left -= byPercent < left ? byPercent : left;
  }
  if (rooms.isEmpty) {
    if (left > 0) {
      weightedShares(
        left,
        shares,
      ).forEach((id, c) => shares[id] = shares[id]! + c);
    }
    return shares;
  }
  // Rounded half up: left × common ÷ of.
  final equalPart = of > 0 ? (2 * left * common + of) ~/ (2 * of) : 0;
  final commonShares = equalShares(equalPart, rooms.keys);
  shares.addAll(commonShares);
  weightedShares(left - equalPart, rooms).forEach((id, c) {
    shares[id] = shares[id]! + c;
    parts?[id] = (common: commonShares[id]!, room: c);
  });
  return shares;
}

/// Someone's share by room size: [common] for the common space, [room] for
/// their own room.
typedef AreaPart = ({int common, int room});

/// For a room-size split: what each person who goes by room size pays of
/// [amount] for the common space and for their room. Empty for other splits
/// and for people whose share is set by hand.
Map<String, AreaPart> areaParts(
  int amount,
  CostSplit? split,
  List<String> current,
) {
  if (split == null || split.mode != CostSplitMode.area) return {};
  final listed = [
    for (final m in split.members)
      if (current.contains(m.memberId)) m,
  ];
  if (listed.isEmpty) return {};
  final (common, of) = commonSpace(split);
  final parts = <String, AreaPart>{};
  _areaShares(amount, listed, common, of, parts: parts);
  return parts;
}

/// Months per period.
int intervalMonths(FixedCostInterval interval) => switch (interval) {
  FixedCostInterval.quarterly => 3,
  FixedCostInterval.yearly => 12,
  _ => 1,
};

/// A fixed cost per month, rounded half up to the cent.
int monthlyCents(int amount, FixedCostInterval interval) {
  final m = intervalMonths(interval);
  return (2 * amount + m) ~/ (2 * m);
}

/// What everyone pays per month for the fixed costs, and to whom, mirrored
/// from `fixed_cost_plan` in `api/index.php`. [costs] are the active ones.
///
/// Costs marked `splitEqually` are shared equally. The others add up to one
/// pool that [split] divides; each person's part of the pool is then spread
/// over the pool costs one at a time (in id order). The buffer is per person
/// on top, for those who pay something, and goes to the people they pay.
({Map<String, Map<String, int>> shares, List<FixedTotal> totals}) fixedCostPlan(
  List<FixedCost> costs,
  CostSplit? split,
  int bufferCents,
  List<String> current,
) {
  final shares = <String, Map<String, int>>{};
  final pool = <String, int>{};
  for (final c in costs) {
    final monthly = monthlyCents(c.amountCents, c.interval);
    if (c.splitEqually) {
      shares[c.id] = equalShares(monthly, current);
    } else {
      pool[c.id] = monthly;
    }
  }
  final quota = splitShares(_sum(pool.values), split, current);
  for (final id in pool.keys.toList()..sort()) {
    final part = weightedShares(pool[id]!, quota);
    part.forEach((m, cents) => quota[m] = quota[m]! - cents);
    shares[id] = part;
  }

  final owed = <String, Map<String, int>>{};
  for (final c in costs) {
    shares[c.id]?.forEach((m, cents) {
      final toPayers = owed.putIfAbsent(m, () => {});
      toPayers[c.paidBy] = (toPayers[c.paidBy] ?? 0) + cents;
    });
  }
  final totals = <FixedTotal>[];
  for (final m in current) {
    final toPayers = {...?owed[m]};
    final buffer = _sum(toPayers.values) > 0 ? bufferCents : 0;
    if (buffer > 0) {
      weightedShares(
        buffer,
        toPayers,
      ).forEach((payer, cents) => toPayers[payer] = toPayers[payer]! + cents);
    }
    final payers = toPayers.keys.toList()..sort();
    totals.add(
      FixedTotal(
        memberId: m,
        totalCents: _sum(toPayers.values),
        bufferCents: buffer,
        payTo: [
          for (final p in payers)
            if (p != m && toPayers[p]! > 0)
              PayTo(memberId: p, amountCents: toPayers[p]!),
        ],
      ),
    );
  }
  return (shares: shares, totals: totals);
}

/// The monthly total of the costs the flat's split divides (those not split
/// equally). [costs] are the active ones.
int splitPoolCents(List<FixedCost> costs) => _sum([
  for (final c in costs)
    if (!c.splitEqually) monthlyCents(c.amountCents, c.interval),
]);

/// [basisPoints] (10000 = 100 %) of [amount], rounded to the cent.
int handSetPercentCents(int amount, int basisPoints) =>
    (amount * basisPoints + 5000) ~/ 10000;

int _sum(Iterable<int> values) => values.fold(0, (a, b) => a + b);

/// Whole cents, equal parts; in id order, the first ones carry the remainder.
Map<String, int> equalShares(int amount, Iterable<String> ids) {
  final sorted = ids.toSet().toList()..sort();
  if (sorted.isEmpty) return {};
  final base = amount ~/ sorted.length;
  final rest = amount - base * sorted.length;
  return {for (final (i, id) in sorted.indexed) id: base + (i < rest ? 1 : 0)};
}

/// Splits [amount] by [weights] with the largest-remainder method: everyone
/// gets the rounded-down share, and the cents left over go to the largest
/// remainders (ties to the smaller id). All weights zero = equal.
///
Map<String, int> weightedShares(int amount, Map<String, int> weights) {
  final ids = weights.keys.toList()..sort();
  final total = weights.values.fold(0, (a, b) => a + b);
  if (total <= 0) return equalShares(amount, ids);
  final shares = <String, int>{};
  final rests = <String, int>{};
  var given = 0;
  // Above 2^53 doubles (the web) lose cents, so go through BigInt there.
  final big = amount * total > 9007199254740991;
  for (final id in ids) {
    if (big) {
      final exact = BigInt.from(amount) * BigInt.from(weights[id]!);
      shares[id] = (exact ~/ BigInt.from(total)).toInt();
      rests[id] = (exact % BigInt.from(total)).toInt();
    } else {
      final exact = amount * weights[id]!;
      shares[id] = exact ~/ total;
      rests[id] = exact % total;
    }
    given += shares[id]!;
  }
  final order = [...ids]
    ..sort((x, y) {
      final byRest = rests[y]!.compareTo(rests[x]!);
      return byRest != 0 ? byRest : x.compareTo(y);
    });
  for (var i = 0; i < amount - given; i++) {
    shares[order[i]] = shares[order[i]]! + 1;
  }
  return shares;
}

/// `12.5` at scale 10 → `125`, rounded half away from zero like PHP.
int decimalUnits(num? value, int scale) =>
    value == null ? 0 : (value * scale).round();

/// Parses a typed decimal (`12.5` or `12,5`) with at most [decimals] places,
/// or null when it isn't one. No group separators: rooms and percentages are
/// small numbers.
num? parseDecimal(String input, {required int decimals}) {
  final s = input.trim().replaceAll(',', '.');
  final pattern = decimals == 0
      ? RegExp(r'^\d{1,4}$')
      : RegExp('^\\d{1,4}(\\.\\d{1,$decimals})?\$');
  if (!pattern.hasMatch(s)) return null;
  return num.parse(s);
}
