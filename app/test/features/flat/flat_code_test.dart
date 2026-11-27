import 'package:flatzhare/features/flat/domain/flat_code.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('normalises like the API', () {
    expect(
      FlatCodeFormat.tryNormalize('  Tulip Otter-maple_CRANE '),
      'tulip-otter-maple-crane',
    );
    expect(
      FlatCodeFormat.tryNormalize('tulip.otter,maple  crane'),
      'tulip-otter-maple-crane',
    );
  });

  test('rejects anything that is not four words', () {
    expect(FlatCodeFormat.tryNormalize(''), isNull);
    expect(FlatCodeFormat.tryNormalize('tulip-otter-maple'), isNull);
    expect(FlatCodeFormat.tryNormalize('a b c d e'), isNull);
  });

  test('pretty prints for reading aloud', () {
    expect(
      FlatCodeFormat.pretty('tulip-otter-maple-crane'),
      'tulip · otter · maple · crane',
    );
  });
}
