/// Client-side shape check for the 4-word flat code (the server knows the word list).
///
/// Mirrors the API's normalisation: case-insensitive, any non-letters separate words.
abstract final class FlatCodeFormat {
  static const wordCount = 4;

  /// `"Tulip Otter-maple_CRANE"` → `"tulip-otter-maple-crane"`, or null if it isn't 4 words.
  static String? tryNormalize(String input) {
    final words = input
        .toLowerCase()
        .split(RegExp('[^a-z]+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.length != wordCount) return null;
    return words.join('-');
  }

  /// For display: `tulip-otter-maple-crane` → `tulip · otter · maple · crane`.
  static String pretty(String code) => code.split('-').join(' · ');
}
