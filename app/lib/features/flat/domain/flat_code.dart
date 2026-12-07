import 'dart:math';

import 'eff_short_words.dart';

/// The 4-word invitation code. The app makes it and checks it; the server
/// never sees it (docs/PROTOCOL-vault.md, "From the code to K").
abstract final class FlatCodeFormat {
  static const wordCount = 4;

  static final _words = effShortWords.toSet();

  /// `" Tulip  Otter-mango_CRANE "` → `"tulip-otter-mango-crane"`, or null
  /// unless it is exactly 4 words from the list. Anything that isn't a letter
  /// separates words.
  static String? tryNormalize(String input) {
    final words = _split(input);
    if (words.length != wordCount || !words.every(_words.contains)) {
      return null;
    }
    return words.join('-');
  }

  /// The typed words that aren't in the list, to point out a typo.
  static List<String> unknownWords(String input) =>
      _split(input).where((w) => !_words.contains(w)).toList();

  /// A new code from a secure random generator.
  static String generate([Random? random]) {
    final r = random ?? Random.secure();
    return [
      for (var i = 0; i < wordCount; i++)
        effShortWords[r.nextInt(effShortWords.length)],
    ].join('-');
  }

  /// For display: the code exactly as stored, e.g. `tulip-otter-mango-crane`.
  static String pretty(String code) => code;

  static List<String> _split(String input) => input
      .toLowerCase()
      .split(RegExp('[^a-z]+'))
      .where((w) => w.isNotEmpty)
      .toList();
}
