import 'package:intl/intl.dart';

/// The largest amount the API takes (1,000,000.00).
const maxCents = 100000000;

/// Formats integer cents with two decimals, no currency: `1234` → `12.34`
/// (`12,34` in German). Negative amounts keep their sign.
String formatCents(int cents, String locale) =>
    NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: 2,
    ).format(cents / 100);

/// Parses what people type for an amount into cents, or null if it isn't one.
///
/// Accepts `12`, `12.5`, `12,50`, `1'234.50`, `1.234,50`, `1,234.50` and
/// spaces as group separators. A `.` or `,` followed by one or two digits at
/// the end is the decimal mark; any other separator must split groups of
/// three. Only positive amounts up to [maxCents].
int? parseCents(String input) {
  final raw = input.replaceAll(RegExp(r"[\s'’]"), '');
  if (raw.isEmpty) return null;
  var s = raw;

  var fraction = '';
  final decimal = RegExp(r'[.,](\d{1,2})$').firstMatch(s);
  if (decimal != null) {
    fraction = decimal.group(1)!;
    s = s.substring(0, decimal.start);
    if (s.isEmpty) s = '0';
  }
  // What's left is the whole part: plain digits, or groups of three.
  if (!RegExp(r'^\d+$').hasMatch(s)) {
    final groups = RegExp(r'^\d{1,3}(?:([.,])\d{3})(?:\1\d{3})*$');
    final m = groups.firstMatch(s);
    if (m == null) return null;
    // The group mark can't also be the decimal mark (`1,234,5`).
    if (decimal != null && raw[decimal.start] == m.group(1)) {
      return null;
    }
    s = s.replaceAll(m.group(1)!, '');
  }
  if (s.length > 9) return null;
  final cents = int.parse(s) * 100 + int.parse(fraction.padRight(2, '0'));
  return cents < 1 || cents > maxCents ? null : cents;
}

/// Splits [total] equally between [count] people the way the server does:
/// whole cents, the first ones carry the remainder. Used for the preview.
List<int> equalSplit(int total, int count) {
  if (count <= 0) return const [];
  final base = total ~/ count;
  final rest = total - base * count;
  return [for (var i = 0; i < count; i++) base + (i < rest ? 1 : 0)];
}
