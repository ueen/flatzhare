import 'dart:convert';

import 'package:flatzhare/features/info/domain/flat_info.dart';
import 'package:flatzhare/features/info/domain/vault_crypto.dart';
import 'package:flutter_test/flutter_test.dart';

/// The test vectors from docs/PROTOCOL-vault.md (docs/tools/vault_vectors.py).
const flatId = '01M8Y52BQA6WRBME7GZNTKF1XN';
const requesterId = '01M8Z0NCXG8XADVWFDY524902P';
const holderDevice = '01M8Z1DEV1CE00000000000000';
const newDevice = '01M8Z2DEV1CE00000000000000';
const kHex = 'c9384d4b4da9fa127b07163e5e11e7a575f558bb4f21f799ddbf6242854cbcfd';
const payloadText =
    '{"format":"flatzhare-info","version":1,"address":"Bahnhofstr. 12a",'
    '"address_updated_at":1765065600000,"code":"tulip-otter-maple-crane",'
    '"code_rev":2,"devices":[{"pubkey":"B6N8vBQgk8i3VdwbEOhstCY3StFqqFPtC9_AsrhtHHw",'
    '"member_id":"01M8Z0NCXG8XADVWFDY524902P","removed":false}],"entries":[]}';
const addressBox =
    '6465666768696a6b6c6d6e6fcc9f8a43c426ed3ec5f8f7e816c6d1928765f770'
    '64f2981e4f3393cafc24a4';
const infoBox =
    '8c8d8e8f9091929394959697d8e3451438d52cb316d84738ae1ff269c9c3bb8311f1138c'
    'd5fc827dc693b6a77f2eb9fd2603d4d0976c801ffff40231aae2dafe245942581b3a16d2'
    'f19910f4b5aa719a7fed3f733d3f4164fb4ea17cac006fce748db998d74423fefed805e2'
    '23238aafc4c429e5c17b60c270c9bef17f3c94518d0ccc35c6d3dd00fd0d46ecc93a514c'
    '95a3c93147c04283836415a84329c0304e9894f32f510539d3fb5d2a8b5d9c3a6be68a7e'
    'e9cce9b02ecfaa837b90bac43a8d1c9ca85a7a6da9076c3978d776004f13cd69e77ca400'
    '52490ab9587819fe7e36ba1c52d8b9d390b7c54d4b262d23d9f7976441577c79eb66988a'
    'd005ba10c6fa943ea9abd52f7a748be91c07423cf67adc370e3f36afe92c878d46a02263'
    '5603082de647e4c46292cdfc878b094d0505041ec47b4fb9f9037c';

String hex(List<int> bytes) =>
    [for (final b in bytes) b.toRadixString(16).padLeft(2, '0')].join();

List<int> unhex(String s) => [
  for (var i = 0; i < s.length; i += 2)
    int.parse(s.substring(i, i + 2), radix: 16),
];

List<int> run(int from, int length) => [
  for (var i = 0; i < length; i++) from + i,
];

void main() {
  final k = unhex(kHex);

  test('device keys and fingerprint', () async {
    final holder = await DeviceKey.fromPrivate(run(0x41, 32));
    final device = await DeviceKey.fromPrivate(run(0x01, 32));
    expect(
      hex(holder.publicKey),
      '64b101b1d0be5a8704bd078f9895001fc03e8e9f9522f188dd128d9846d48466',
    );
    expect(
      hex(device.publicKey),
      '07a37cbc142093c8b755dc1b10e86cb426374ad16aa853ed0bdfc0b2b86d1c7c',
    );
    expect(await fingerprint(device.publicKey), 'AAA8·FFF7');
    expect(device.pubkey, 'B6N8vBQgk8i3VdwbEOhstCY3StFqqFPtC9_AsrhtHHw');
    expect(b64uDecode(device.pubkey), device.publicKey);

    final copy = DeviceKey.fromJson(device.toJson());
    expect(copy.privateKey, device.privateKey);
    expect(copy.publicKey, device.publicKey);
  });

  test('the address box matches the vector and opens', () async {
    final holder = await DeviceKey.fromPrivate(run(0x41, 32));
    final info = SealFor.address(
      flatId: flatId,
      requesterId: requesterId,
      holderDeviceId: holderDevice,
    );
    final sealed = await seal(
      flatKey: k,
      to: holder.publicKey,
      info: info,
      plaintext: utf8.encode('Bahnhofstr. 12a'),
      sender: await DeviceKey.fromPrivate(run(0x21, 32)),
      nonce: run(100, 12),
    );
    expect(
      hex(sealed.ephemeral),
      '5869aff450549732cbaaed5e5df9b30a6da31cb0e5742bad5ad4a1a768f1a67b',
    );
    expect(hex(sealed.box), addressBox);

    final opened = await open(
      flatKey: k,
      me: holder,
      ephemeral: sealed.ephemeral,
      box: sealed.box,
      info: info,
    );
    expect(utf8.decode(opened!), 'Bahnhofstr. 12a');
  });

  test('the payload and the info box match the vector', () async {
    final device = await DeviceKey.fromPrivate(run(0x01, 32));
    final payload = InfoPayload.encode(
      FlatInfo(
        flatId: flatId,
        address: 'Bahnhofstr. 12a',
        addressUpdatedAt: 1765065600000,
        devices: [TrustedDevice(pubkey: device.pubkey, memberId: requesterId)],
      ),
      code: 'tulip-otter-maple-crane',
      codeRev: 2,
    );
    expect(utf8.decode(payload), payloadText);

    final info = SealFor.info(flatId: flatId, deviceId: newDevice);
    final sealed = await seal(
      flatKey: k,
      to: device.publicKey,
      info: info,
      plaintext: payload,
      sender: await DeviceKey.fromPrivate(run(0x61, 32)),
      nonce: run(140, 12),
    );
    expect(
      hex(sealed.ephemeral),
      '244fe3b963e899dd295baffce248d3530f3a9a7479ba063002680ebfe7adad49',
    );
    expect(hex(sealed.box), infoBox);

    final opened = await open(
      flatKey: k,
      me: device,
      ephemeral: sealed.ephemeral,
      box: sealed.box,
      info: info,
    );
    final decoded = InfoPayload.decode(opened!, flatId);
    expect(decoded.code, 'tulip-otter-maple-crane');
    expect(decoded.codeRev, 2);
    expect(decoded.info.address, 'Bahnhofstr. 12a');
    expect(decoded.info.devices.single.memberId, requesterId);
  });

  test('a box does not open with the wrong K, recipient or purpose', () async {
    final device = await DeviceKey.fromPrivate(run(0x01, 32));
    final other = await DeviceKey.generate();
    final info = SealFor.info(flatId: flatId, deviceId: newDevice);
    final sealed = await seal(
      flatKey: k,
      to: device.publicKey,
      info: info,
      plaintext: utf8.encode('hello'),
    );
    Future<List<int>?> tryOpen({
      List<int>? flatKey,
      DeviceKey? me,
      List<int>? purpose,
      List<int>? box,
    }) => open(
      flatKey: flatKey ?? k,
      me: me ?? device,
      ephemeral: sealed.ephemeral,
      box: box ?? sealed.box,
      info: purpose ?? info,
    );

    expect(utf8.decode((await tryOpen())!), 'hello');
    expect(await tryOpen(flatKey: List.filled(32, 7)), isNull);
    expect(await tryOpen(me: other), isNull);
    expect(
      await tryOpen(
        purpose: SealFor.info(flatId: flatId, deviceId: 'x'),
      ),
      isNull,
    );
    final tampered = [...sealed.box]..[20] ^= 1;
    expect(await tryOpen(box: tampered), isNull);
    expect(await tryOpen(box: [1, 2, 3]), isNull);
  });

  test('a payload from another app is refused', () {
    expect(
      () => InfoPayload.decode(utf8.encode('{"format":"x"}'), flatId),
      throwsFormatException,
    );
  });

  group('mergeCopy', () {
    InfoEntry entry(String id, int at, {bool deleted = false}) =>
        InfoEntry(id: id, text: '$id@$at', updatedAt: at, deleted: deleted);

    test('entries, the address and devices merge both ways alike', () {
      final a = FlatInfo(
        flatId: flatId,
        address: 'Old 1',
        addressUpdatedAt: 10,
        entries: [entry('a', 1), entry('b', 5)],
        devices: const [
          TrustedDevice(pubkey: 'A', memberId: 'm1'),
          TrustedDevice(pubkey: 'B', memberId: 'm2'),
        ],
      );
      final b = FlatInfo(
        flatId: flatId,
        address: 'New 2',
        addressUpdatedAt: 20,
        entries: [entry('b', 6, deleted: true), entry('c', 3)],
        devices: const [
          TrustedDevice(pubkey: 'B', memberId: 'm2', removed: true),
          TrustedDevice(pubkey: 'C', memberId: 'm3'),
        ],
      );

      final ab = a.mergeCopy(b);
      expect(ab.added, 1);
      expect(ab.removed, 1);
      expect(ab.changed, 1); // the address
      expect(ab.info.address, 'New 2');
      expect(ab.info.visible.map((e) => e.id), ['a', 'c']);
      expect(ab.info.trusts('A'), isTrue);
      expect(ab.info.trusts('B'), isFalse);
      expect(ab.info.trusts('C'), isTrue);

      final ba = b.mergeCopy(a);
      expect(ba.info.address, 'New 2');
      expect(ba.info.visible.map((e) => e.id), ['a', 'c']);
      expect(ba.info.trusts('B'), isFalse);

      expect(a.mergeCopy(a).isEmpty, isTrue);
    });

    test('withoutMember marks their devices removed', () {
      const info = FlatInfo(
        flatId: flatId,
        devices: [
          TrustedDevice(pubkey: 'A', memberId: 'm1'),
          TrustedDevice(pubkey: 'A2', memberId: 'm1'),
          TrustedDevice(pubkey: 'B', memberId: 'm2'),
        ],
      );
      final out = info.withoutMember('m1');
      expect(out.trusts('A'), isFalse);
      expect(out.trusts('A2'), isFalse);
      expect(out.trusts('B'), isTrue);
      // Adding a removed device again doesn't bring it back.
      expect(
        out
            .withDevice(const TrustedDevice(pubkey: 'A', memberId: 'm1'))
            .trusts('A'),
        isFalse,
      );
    });
  });
}
