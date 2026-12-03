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

  test('visible puts Wi-Fi first, then sorts by title', () {
    final info = FlatInfo(
      flatId: 'f',
      entries: [
        note('1', 1, title: 'Zebra'),
        note('2', 1, title: 'apple'),
        const InfoEntry(
          id: '3',
          kind: InfoKind.wifi,
          ssid: 'Net',
          updatedAt: 1,
        ),
      ],
    );
    expect(info.visible.map((e) => e.id), ['3', '2', '1']);
  });

  group('wifiQr', () {
    test('escapes special characters', () {
      const e = InfoEntry(
        id: 'w',
        kind: InfoKind.wifi,
        ssid: r'My;Net',
        password: r'a:b,c"d\e',
        updatedAt: 1,
      );
      expect(e.wifiQr, r'WIFI:T:WPA;S:My\;Net;P:a\:b\,c\"d\\e;;');
    });

    test('open networks have no password field', () {
      const e = InfoEntry(
        id: 'w',
        kind: InfoKind.wifi,
        ssid: 'Cafe',
        password: 'ignored',
        security: WifiSecurity.none,
        updatedAt: 1,
      );
      expect(e.wifiQr, 'WIFI:T:nopass;S:Cafe;;');
    });
  });

  group('InfoFile', () {
    test('round-trips visible entries, without tombstones', () {
      final info = FlatInfo(
        flatId: 'f',
        address: 'secret street 1',
        entries: [note('a', 1), note('b', 2, deleted: true)],
      );
      final text = InfoFile.encode(info);
      expect(text, isNot(contains('secret street')));
      expect(InfoFile.decode(text), [note('a', 1)]);
    });

    test('rejects other files', () {
      expect(() => InfoFile.decode('{"entries": []}'), throwsFormatException);
      expect(() => InfoFile.decode('nope'), throwsFormatException);
      expect(
        () => InfoFile.decode('{"format": "flatzhare-info"}'),
        throwsFormatException,
      );
    });
  });

  test('normaliseAddress ignores case, punctuation and spacing', () {
    expect(normaliseAddress('  Bahnhofstr. 12a '), 'bahnhofstr 12a');
    expect(normaliseAddress('BAHNHOFSTR 12A'), 'bahnhofstr 12a');
    expect(
      normaliseAddress('Grosse-Strasse 3'),
      normaliseAddress('Große Straße 3'),
    );
  });

  test('newInfoId is 32 hex characters', () {
    expect(newInfoId(), matches(RegExp(r'^[0-9a-f]{32}$')));
  });
}
