import '../../../core/api/generated/export.dart';

/// The largest net income the API takes (500,000.00 per month).
const maxIncomeCents = 50000000;

/// The largest room the API takes, in m².
const maxRoomM2 = 999.9;

/// How a fixed cost is shared, mirrored from the API (`fixed_cost_shares` in
/// `api/index.php`) so the sheet can preview exactly what will be booked.
/// Keep both in step; the unit tests use the same cases.
///
/// Only [current] members share. Members the split lists who have left drop
/// out and the others share their part; if nobody listed is left, everyone
/// current shares equally. Away members still share.
Map<String, int> fixedCostShares(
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
  final weights = <String, int>{
    for (final m in split.members)
      if (current.contains(m.memberId))
        m.memberId: switch (mode) {
          CostSplitMode.area =>
            decimalUnits(m.roomM2, 10) * decimalUnits(m.factor, 100),
          CostSplitMode.percent => decimalUnits(m.percent, 100),
          _ => m.netIncomeCents ?? 0,
        },
  };
  if (weights.isEmpty) return equalShares(amount, current);
  if (mode != CostSplitMode.area) return weightedShares(amount, weights);
  final equalPart = (amount * split.equalSharePct + 50) ~/ 100;
  final shares = equalShares(equalPart, weights.keys);
  weightedShares(amount - equalPart, weights).forEach((id, cents) {
    shares[id] = shares[id]! + cents;
  });
  return shares;
}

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
/// `amount × weight` stays below 2^53 for every mode (at most 1e8 × 5e7), so
/// this is exact on the web too.
Map<String, int> weightedShares(int amount, Map<String, int> weights) {
  final ids = weights.keys.toList()..sort();
  final total = weights.values.fold(0, (a, b) => a + b);
  if (total <= 0) return equalShares(amount, ids);
  final shares = <String, int>{};
  final rests = <String, int>{};
  var given = 0;
  for (final id in ids) {
    final exact = amount * weights[id]!;
    shares[id] = exact ~/ total;
    rests[id] = exact % total;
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
