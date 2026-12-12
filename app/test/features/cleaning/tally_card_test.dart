import 'package:flatzhare/features/cleaning/presentation/tally_card.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('lists are spread evenly over the boxes', () {
    expect(TallyBoard.boxSizes(0, 4), isEmpty);
    expect(TallyBoard.boxSizes(3, 4), [3]);
    expect(TallyBoard.boxSizes(5, 4), [3, 2]);
    expect(TallyBoard.boxSizes(8, 3), [3, 3, 2]);
    expect(TallyBoard.boxSizes(4, 1), [1, 1, 1, 1]);
  });

  test('up to four columns, fewer on narrow screens', () {
    expect(TallyBoard.columnsFor(320), 3);
    expect(TallyBoard.columnsFor(600), 4);
    expect(TallyBoard.columnsFor(100), 1);
  });

  test('marks wrap onto more lines, up to four', () {
    // 50 px: one group of five per line.
    expect(TallyMarksPainter.perLine(50), 1);
    expect(TallyMarksPainter.heightFor(0, 50), 20);
    expect(TallyMarksPainter.heightFor(5, 50), 20);
    expect(TallyMarksPainter.heightFor(6, 50), 46);
    expect(TallyMarksPainter.heightFor(500, 50), 4 * 20 + 3 * 6);
    expect(TallyMarksPainter.perLine(80), 3);
    expect(TallyMarksPainter.perLine(79), 2);
  });

  test('a long word shrinks the header instead of breaking', () {
    // The test font draws every letter as wide as the font size.
    const style = TextStyle(fontSize: 14);
    expect(FitWordsText.fitFontSize('Dish washer', style, 200), 14);
    expect(
      FitWordsText.fitFontSize('Dishwasher', style, 120),
      closeTo(11.9, 0.01),
    );
    expect(FitWordsText.fitFontSize('Dishwasher', style, 70), 11);
  });
}
