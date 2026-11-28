import 'package:flatzhare/features/money/domain/cents.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseCents', () {
    test('plain and decimal amounts', () {
      expect(parseCents('12'), 1200);
      expect(parseCents('12.5'), 1250);
      expect(parseCents('12,50'), 1250);
      expect(parseCents(' 0.05 '), 5);
      expect(parseCents(',5'), 50);
    });

    test('group separators', () {
      expect(parseCents("1'234.50"), 123450);
      expect(parseCents('1.234,50'), 123450);
      expect(parseCents('1,234.50'), 123450);
      expect(parseCents('1 234,5'), 123450);
      expect(parseCents('1,234'), 123400);
      expect(parseCents('123.456'), 12345600);
      expect(parseCents('1.000.000'), maxCents);
    });

    test('rejects what is not an amount', () {
      for (final bad in [
        '',
        '  ',
        'abc',
        '0',
        '0.00',
        '-5',
        '12.345.6',
        '1,234,5',
        '12.5.0',
        '1.23.4',
        '10000000.01',
      ]) {
        expect(parseCents(bad), isNull, reason: bad);
      }
    });

    test('the upper limit is inclusive', () {
      expect(parseCents('1000000'), maxCents);
      expect(parseCents('1000000.01'), isNull);
    });
  });

  test('formatCents uses two decimals and the locale mark', () {
    expect(formatCents(1234, 'en'), '12.34');
    expect(formatCents(1234, 'de'), '12,34');
    expect(formatCents(-500, 'en'), '-5.00');
    expect(formatCents(123456, 'en'), '1,234.56');
  });

  test('equalSplit gives the remainder to the first people', () {
    expect(equalSplit(1000, 3), [334, 333, 333]);
    expect(equalSplit(1001, 2), [501, 500]);
    expect(equalSplit(5, 0), isEmpty);
    expect(equalSplit(2, 4), [1, 1, 0, 0]);
    expect(equalSplit(1000, 3).reduce((a, b) => a + b), 1000);
  });
}
