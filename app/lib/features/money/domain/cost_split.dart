import '../../../core/api/generated/export.dart';

/// The largest net income the API takes (500,000.00 per month).
const maxIncomeCents = 50000000;

/// The largest room the API takes, in m².
const maxRoomM2 = 999.9;

/// The largest buffer per person and period the API takes (10,000.00).
const maxBufferCents = 1000000;

/// How a fixed cost is shared, mirrored from the API (`fixed_cost_shares` in
/// `api/index.php`) so the sheet can preview exactly what will be booked.
/// Keep both in step; the unit tests use the same cases.
///
/// Only [current] members share. Members the split lists who have left drop
/// out and the others share their part; if nobody listed is left, everyone
/// current shares equally. Away members still share. [bufferCents] is added
/// to every share.
Map<String, int> fixedCostShares(
  int amount, {
  required List<String> current,
  List<String>? splitBetween,
  CostSplit? split,
  int bufferCents = 0,
}) => {
  for (final MapEntry(:key, :value) in _baseShares(
    amount,
    current: current,
    splitBetween: splitBetween,
    split: split,
  ).entries)
    key: value + bufferCents,
};

Map<String, int> _baseShares(
  int amount, {
  required List<String> current,
  List<String>? splitBetween,
  CostSplit? split,
}) {
  final mode = split?.mode ?? CostSplitMode.equal;
  if (split == null || mode == CostSplitMode.equal) {
    final ids = (splitBetween ?? current).where(current.contains).toList();
    return equalShares(amount, ids.isEmpty ? current : ids);
  }
  final listed = [
    for (final m in split.members)
      if (current.contains(m.memberId)) m,
  ];
  if (listed.isEmpty) return equalShares(amount, current);
  if (mode == CostSplitMode.area) {
    return _areaShares(amount, listed, split.equalSharePct);
  }
  return weightedShares(amount, {
    for (final m in listed)
      m.memberId: mode == CostSplitMode.percent
          ? decimalUnits(m.percent, 100)
          : m.netIncomeCents ?? 0,
  });
}

/// Area mode: members set by hand keep their share (a fixed amount, or a
/// percent of the whole amount). Of what's left, `equalSharePct` % is split
/// equally between the others and the rest by room m². If everyone is set by
/// hand, a leftover (someone listed has left) goes in proportion to their
/// shares.
Map<String, int> _areaShares(
  int amount,
  List<CostSplitMember> listed,
  int equalSharePct,
) {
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
  final equalPart = (left * equalSharePct + 50) ~/ 100;
  shares.addAll(equalShares(equalPart, rooms.keys));
  weightedShares(left - equalPart, rooms).forEach((id, c) {
    shares[id] = shares[id]! + c;
  });
  return shares;
}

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
