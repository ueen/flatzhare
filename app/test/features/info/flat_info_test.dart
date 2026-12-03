import 'package:flatzhare/features/info/domain/flat_info.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  InfoEntry note(
    String id,
    int at, {
    String title = 'Door',
    bool deleted = false,
  }) => InfoEntry(id: id, title: title, updatedAt: at, deleted: deleted);

  group('merge', () {
    test('counts added, changed and removed; newer copy wins', () {
      final mine = FlatInfo(
        flatId: 'f',
        entries: [note('a', 10), note('b', 10), note('c', 10)],
      );
      final m = mine.merge([
        note('a', 20, title: 'Door code'), // changed
        note('b', 5, title: 'old'), // older: ignored
        note('c', 20, deleted: true), // removed
        note('d', 1), // added
        note('e', 1, deleted: true), // unknown tombstone: no count
      ]);
      expect((m.added, m.changed, m.removed), (1, 1, 1));
      final byId = {for (final e in m.info.entries) e.id: e};
      expect(byId['a']!.title, 'Door code');
      expect(byId['b']!.title, 'Door');
      expect(byId['c']!.deleted, isTrue);
      expect(m.info.visible.map((e) => e.id), unorderedEquals(['a', 'b', 'd']));
    });

    test('merging the same entries again changes nothing', () {
      final info = FlatInfo(flatId: 'f', entries: [note('a', 10)]);
      expect(info.merge(info.entries).isEmpty, isTrue);
    });

    test('a tie picks the same copy on both sides', () {
      final x = note('a', 10, title: 'x');
      final y = note('a', 10, title: 'y');
      expect(x.isNewerThan(y), isNot(y.isNewerThan(x)));
      final left = FlatInfo(flatId: 'f', entries: [x]).merge([y]).info;
      final right = FlatInfo(flatId: 'f', entries: [y]).merge([x]).info;
      expect(left.entries.single, right.entries.single);
    });
  });

  test('visible sorts by the first line', () {
    final info = FlatInfo(
      flatId: 'f',
      entries: [
        note('1', 1, title: 'Zebra'),
        const InfoEntry(id: '2', text: 'apple\npie', updatedAt: 1),
        const InfoEntry(
          id: '3',
          kind: InfoKind.wifi,
          ssid: 'Net',
          updatedAt: 1,
        ),
      ],
    );
    expect(info.visible.map((e) => e.id), ['2', '3', '1']);
  });

  group('one text, first line is the title', () {
    test('a note splits into headline and details', () {
      const e = InfoEntry(
        id: 'n',
        text: '  Landlord\nMrs Muster\nhttps://example.ch  ',
        updatedAt: 1,
      );
      expect(e.headline, 'Landlord');
      expect(e.details, 'Mrs Muster\nhttps://example.ch');
      expect(
        const InfoEntry(id: 'n', text: 'Bin day', updatedAt: 1).details,
        isEmpty,
      );
    });

    test('an older note with a separate title reads as one text', () {
      const e = InfoEntry(id: 'n', title: 'Door', text: '4711', updatedAt: 1);
      expect(e.content, 'Door\n4711');
      expect((e.headline, e.details), ('Door', '4711'));
    });

    test('an older Wi-Fi entry reads as one text', () {
      const named = InfoEntry(
        id: 'w',
        kind: InfoKind.wifi,
        title: 'Wi-Fi',
        ssid: 'FlatNet',
        password: 'hunter22',
        updatedAt: 1,
      );
      expect(named.content, 'Wi-Fi\nFlatNet\nhunter22');
      const open = InfoEntry(
        id: 'w',
        kind: InfoKind.wifi,
        ssid: 'Cafe',
        password: 'ignored',
        security: WifiSecurity.none,
        updatedAt: 1,
      );
      expect(open.content, 'Cafe');
    });
  });
}
