import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flatzhare/features/flat/domain/eff_short_words.dart';
import 'package:flatzhare/features/flat/domain/flat_code.dart';
import 'package:flatzhare/features/flat/domain/invite_keys.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the word list is frozen', () {
    // Changing a word breaks every invitation code made with it.
    expect(effShortWords, hasLength(1295));
    expect(
      sha256.convert(utf8.encode(effShortWords.join('\n'))).toString(),
      'd2ee5adec14a5e9a63ab145e169bbb052091c4d8b5fae9d36a55099f76cf3072',
    );
  });

  group('tryNormalize', () {
    test('is forgiving about case and separators', () {
      for (final typed in [
        ' Tulip  Otter-mango CRANE ',
        'tulip-otter-mango-crane',
        'tulip_otter.mango, crane',
      ]) {
        expect(FlatCodeFormat.tryNormalize(typed), 'tulip-otter-mango-crane');
      }
    });

    test('needs 4 words from the list', () {
      expect(FlatCodeFormat.tryNormalize('tulip otter mango'), isNull);
      expect(
        FlatCodeFormat.tryNormalize('tulip otter mango crane acid'),
        isNull,
      );
      expect(FlatCodeFormat.tryNormalize('tulip otter mango cran'), isNull);
      expect(FlatCodeFormat.unknownWords('tulip otr mango cran'), [
        'otr',
        'cran',
      ]);
    });
  });

  test('generate makes valid codes', () {
    final random = Random(1);
    for (var i = 0; i < 50; i++) {
      final code = FlatCodeFormat.generate(random);
      expect(FlatCodeFormat.tryNormalize(code), code);
    }
  });

  test('derivation matches the protocol test vector', () async {
    // The protocol's example ("maple" isn't in the list, the derivation
    // doesn't care).
    final keys = await deriveInviteKeys('tulip-otter-maple-crane');
    expect(keys.join, 'lAAm3wIgus5tpmd2kZheJ_i4YXxl2Dtb4VHGZmPk6FI');
    expect(
      hex(keys.flatKey),
      'c9384d4b4da9fa127b07163e5e11e7a575f558bb4f21f799ddbf6242854cbcfd',
    );
    expect(InviteKeys.decode(keys.encode()).flatKey, keys.flatKey);
  });

  test('keys from the vector seed (the web worker computes the seed in '
      'WebAssembly)', () async {
    final seed = [
      for (var i = 0; i < 64; i += 2)
        int.parse(
          '7002b17804da80d86f4a44594873a4556b04c718eb0fd850f8ecdf1659c86d35'
              .substring(i, i + 2),
          radix: 16,
        ),
    ];
    final keys = await inviteKeysFromSeed(seed);
    expect(keys.join, 'lAAm3wIgus5tpmd2kZheJ_i4YXxl2Dtb4VHGZmPk6FI');
    expect(
      hex(keys.flatKey),
      'c9384d4b4da9fa127b07163e5e11e7a575f558bb4f21f799ddbf6242854cbcfd',
    );
  });
}

String hex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
