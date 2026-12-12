import 'dart:convert';

import 'package:flatzhare/core/api/api_exception.dart';
import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flatzhare/core/storage/session_storage.dart';
import 'package:flatzhare/features/info/application/vault_sync.dart';
import 'package:flatzhare/features/info/data/vault_repository.dart';
import 'package:flatzhare/features/info/domain/flat_info.dart';
import 'package:flatzhare/features/info/domain/vault_crypto.dart';
import 'package:flutter_test/flutter_test.dart';

/// Flatmates' devices talking through an in-memory relay that behaves like
/// the API: it only stores and forwards sealed boxes.
void main() {
  late _Server server;
  late _Device anna, ben;

  setUp(() async {
    server = _Server();
    anna = _Device(server, 'anna', knowsCode: true)
      ..local.info = _info(notes: {'wifi': 'Wi-Fi\nsecret'});
    ben = _Device(server, 'ben', knowsCode: true);
    await anna.sync.refresh(); // registers Anna's device
  });

  /// A new device confirms the first copy it was offered and takes it.
  Future<InfoMerge?> takeFirst(_Device d) async {
    final offer = (await d.sync.refresh()).offers.single;
    final merge = await d.sync.takeOffer(offer);
    await d.sync.refresh();
    return merge;
  }

  /// Ben asks, Anna approves, Ben confirms it's Anna and has the notes.
  Future<void> pair() async {
    expect(await ben.sync.request('bahnhofstr 12'), 1);
    final view = await anna.sync.refresh();
    await anna.sync.approve(view.asks.single);
    await takeFirst(ben);
  }

  test('a new flatmate asks, a flatmate approves, the notes arrive', () async {
    expect(await ben.sync.request('bahnhofstr 12'), 1);
    expect((await ben.sync.refresh()).mine?.status, VaultRequestStatus.open);

    final view = await anna.sync.refresh();
    final ask = view.asks.single;
    expect(ask.address, 'bahnhofstr 12');
    expect(ask.fingerprint, (await ben.sync.refresh()).myFingerprint);

    await anna.sync.approve(ask);
    // Ben's device asks him first whether Anna is a flatmate.
    final offered = await ben.sync.refresh();
    expect(offered.received, isNull);
    expect(ben.local.info.visible, isEmpty);
    final offer = offered.offers.single;
    expect(offer.memberId, 'anna');
    expect(offer.entries, 1);
    // Anna's device code, as her own tab shows it.
    expect(offer.fingerprint, (await anna.sync.refresh()).myFingerprint);
    expect(offered.mine?.status, VaultRequestStatus.answered);

    expect((await ben.sync.takeOffer(offer))?.added, 1);
    final got = await ben.sync.refresh();
    expect(got.offers, isEmpty);
    expect(got.mine, isNull, reason: 'the answered request is closed');
    expect(ben.local.info.visible.single.content, 'Wi-Fi\nsecret');
    expect(server.requests, isEmpty);
    expect(server.envelopes, isEmpty, reason: 'fetched envelopes are gone');
    // Both devices trust each other now.
    expect(ben.local.info.trusts(anna.pubkey), isTrue);
    expect(anna.local.info.trusts(ben.pubkey), isTrue);
    // Each names the other as synced.
    expect((await ben.sync.refresh()).syncedWith, ['anna']);
    expect((await anna.sync.refresh()).syncedWith, ['ben']);
  });

  test('the server only ever sees sealed boxes', () async {
    await ben.sync.request('Bahnhofstr. 12');
    await anna.sync.approve((await anna.sync.refresh()).asks.single);
    final stored = [
      for (final r in server.requests.values)
        for (final b in r.boxes.values) ...[b.ephemeral, b.box],
      for (final e in server.envelopes.values) ...[e.ephemeral, e.box],
    ];
    expect(stored, isNotEmpty);
    // Neither as text nor as the bytes behind the base64.
    final seen = [
      ...stored,
      for (final s in stored) latin1.decode(b64uDecode(s)),
    ].join(' ');
    expect(seen, isNot(contains('Bahnhof')));
    expect(seen, isNot(contains('secret')));
    expect(seen, isNot(contains('tulip')));
  });

  test('a declined request shows as declined to the requester', () async {
    await ben.sync.request('Somewhere 1');
    final ask = (await anna.sync.refresh()).asks.single;
    await anna.sync.decline(ask);
    expect((await anna.sync.refresh()).asks, isEmpty);
    final view = await ben.sync.refresh();
    expect(view.mine?.status, VaultRequestStatus.declined);
    await ben.sync.cancelMine(view.mine!.id);
    expect((await ben.sync.refresh()).mine, isNull);
  });

  test('without the invitation code there is nothing to ask with', () async {
    final eve = _Device(server, 'eve', knowsCode: false);
    expect(
      () => eve.sync.request('Bahnhofstr. 12'),
      throwsA(isA<VaultCodeMissing>()),
    );
  });

  test('a request sealed with another code opens nowhere', () async {
    final eve = _Device(server, 'eve', knowsCode: true, code: 'wrong-words');
    expect(await eve.sync.request('Bahnhofstr. 12'), 1);
    expect((await anna.sync.refresh()).asks, isEmpty);
  });

  test('a change goes to every trusted device', () async {
    await pair();
    ben.local.edit('door', 'Door code 4711');
    await ben.sync.changed();
    final got = await anna.sync.refresh();
    expect(got.received?.added, 1);
    expect(anna.local.info.visible.map((e) => e.headline), [
      'Door code 4711',
      'Wi-Fi',
    ]);
  });

  test('"Get latest" is answered without a tap by a trusted device', () async {
    await pair();
    anna.local.edit('bin', 'Bins on Tuesday');
    // Anna's push got lost; Ben asks for the latest copy.
    await ben.sync.getLatest();
    final annaView = await anna.sync.refresh();
    expect(annaView.asks, isEmpty, reason: 'no card for a trusted device');
    final got = await ben.sync.refresh();
    expect(got.received?.added, 1);
    expect(got.mine, isNull);
    expect(server.requests, isEmpty);
  });

  test('a linked device checks for missed updates every few hours', () async {
    await pair();
    anna.local.edit('bin', 'Bins on Tuesday'); // Anna's push got lost
    expect((await ben.sync.refresh()).linked, isTrue);
    expect(server.requests, isEmpty, reason: 'a copy just came in');

    ben.now = ben.now.add(VaultSync.latestEvery);
    await ben.sync.refresh(); // asks on its own
    expect(server.requests, hasLength(1));
    final annaView = await anna.sync.refresh();
    expect(annaView.asks, isEmpty, reason: 'no card for a trusted device');
    final got = await ben.sync.refresh();
    expect(got.received?.added, 1);
    expect(got.mine, isNull);
    expect(server.requests, isEmpty);

    await ben.sync.refresh();
    expect(server.requests, isEmpty, reason: 'not again so soon');
  });

  test('a device without flatmates on the list is not linked', () async {
    final view = await anna.sync.refresh();
    expect(view.trusted, isFalse, reason: 'not written or approved yet');
    expect(view.linked, isFalse);
    expect(view.syncedWith, isEmpty);
    expect(server.requests, isEmpty);
  });

  test('a copy missing something is answered with the union', () async {
    await pair();
    // Ben adds a note that never went out (no push).
    ben.local.edit('door', 'Door code 4711');
    anna.local.edit('bin', 'Bins on Tuesday');
    await anna.sync.changed();
    await ben.sync.refresh(); // Anna's copy lacks the door code: echo
    await anna.sync.refresh();
    expect(anna.local.info.visible.length, 3);
    expect(ben.local.info.visible.length, 3);
  });

  test(
    'a new invitation code reaches flatmates sealed with the old one',
    () async {
      await pair();
      final old = await anna.sync.currentInvite();
      server.codeRev = 2;
      anna.local.invite = StoredInvite(
        code: 'new-code-words-here',
        codeRev: 2,
        flatKey: _flatKey('new-code-words-here'),
      );
      await anna.sync.afterRotation(old);

      await ben.sync.refresh();
      expect(ben.local.invite?.code, 'new-code-words-here');
      expect(ben.local.invite?.codeRev, 2);

      // Both seal with the new K from now on.
      ben.local.edit('door', 'Door code 4711');
      await ben.sync.changed();
      expect((await anna.sync.refresh()).received?.added, 1);
    },
  );

  test('a device with an old code waits instead of sealing with it', () async {
    await pair();
    server.codeRev = 2; // rotated elsewhere; Ben hasn't got the new code
    ben.local.edit('door', 'Door code 4711');
    await ben.sync.changed();
    expect(server.envelopes, isEmpty);
    expect(() => ben.sync.request('x'), throwsA(isA<VaultCodeMissing>()));
  });

  test('a removed flatmate gets no more updates', () async {
    final carla = _Device(server, 'carla', knowsCode: true);
    await pair();
    await carla.sync.request('Bahnhofstr 12');
    final asks = (await anna.sync.refresh()).asks;
    await anna.sync.approve(asks.single);
    await takeFirst(carla);

    await anna.sync.memberRemoved('ben');
    await ben.sync.refresh(); // drains whatever was sent before
    await carla.sync.refresh();

    anna.local.edit('bin', 'Bins on Tuesday');
    await anna.sync.changed();
    // The relay still lists Ben (as a careless server might), yet nothing
    // goes to him.
    expect(server.envelopes.values.map((e) => e.to), [carla.deviceId]);
    // Ben can't come back by asking again.
    await ben.sync.request('Bahnhofstr 12');
    expect((await anna.sync.refresh()).asks, isEmpty);
  });

  test('a device the server slips in is never sent anything', () async {
    await pair();
    final mallory = _Device(server, 'mallory', knowsCode: false);
    await mallory.sync.getLatest(); // registers, asks for the latest copy
    anna.local.edit('bin', 'Bins on Tuesday');
    await anna.sync.changed();
    await anna.sync.refresh();
    expect(
      server.envelopes.values.where((e) => e.to == mallory.deviceId),
      isEmpty,
    );
  });

  /// Mallory joined with the invitation code and runs a changed app: she
  /// sends a copy that puts her own device on the list, with a "new" code.
  Future<_Device> forger() async {
    final mallory = _Device(server, 'mallory', knowsCode: true)
      ..local.info = _info(notes: {'x': 'Nothing to see'});
    mallory.local.invite = StoredInvite(
      code: 'fake-code-words-here',
      codeRev: 9,
      flatKey: _flatKey(_code), // seals with the real K
    );
    await mallory.sync.refresh(); // registers
    mallory.local.info = mallory.local.info.withDevice(
      TrustedDevice(pubkey: anna.pubkey, memberId: 'anna'),
    );
    await mallory.sync.changed(); // adds herself, sends to Anna
    expect(server.envelopes.values.map((e) => e.to), [anna.deviceId]);
    return mallory;
  }

  test('a copy from a device nobody approved is not taken', () async {
    await pair();
    final mallory = await forger();
    final view = await anna.sync.refresh();
    expect(view.received, isNull);
    expect(anna.local.info.trusts(mallory.pubkey), isFalse);
    expect(anna.local.invite?.code, _code, reason: 'no code from her');
    expect(server.envelopes, hasLength(1), reason: 'left to expire');

    anna.local.edit('bin', 'Bins on Tuesday');
    await anna.sync.changed();
    expect(
      server.envelopes.values.where((e) => e.to == mallory.deviceId),
      isEmpty,
    );
  });

  test('a device that holds the notes alone takes no copy unasked', () async {
    final mallory = await forger();
    expect((await anna.sync.refresh()).received, isNull);
    expect(anna.local.info.trusts(mallory.pubkey), isFalse);
    anna.local.edit('bin', 'Bins on Tuesday');
    await anna.sync.changed();
    expect(
      server.envelopes.values.where((e) => e.to == mallory.deviceId),
      isEmpty,
    );
  });

  test('a request box moved to another device opens nowhere', () async {
    final mallory = _Device(server, 'mallory', knowsCode: false);
    await mallory.sync.getLatest(); // registers
    server.requests.clear();
    await ben.sync.request('Bahnhofstr 12');
    // The server hands Ben's sealed address out with Mallory's key.
    for (final r in server.requests.values.toList()) {
      server.requests[r.id] = _Request(
        r.id,
        r.memberId, // still Ben's name on it, Mallory's device
        mallory.deviceId!,
        r.boxes,
      );
    }
    expect((await anna.sync.refresh()).asks, isEmpty);
  });

  test(
    'a copy waiting on its sender is taken once the sender is known',
    () async {
      final carla = _Device(server, 'carla', knowsCode: true);
      await pair();
      await carla.sync.request('Bahnhofstr 12');
      await anna.sync.approve((await anna.sync.refresh()).asks.single);
      // Ben learns about Carla and sends her a change before she looks.
      await ben.sync.refresh();
      ben.local.edit('door', 'Door code 4711');
      await ben.sync.changed();
      // Both copies ask for an OK; once Carla takes one, the other comes
      // from a device she trusts and is taken on its own.
      final offers = (await carla.sync.refresh()).offers;
      expect(offers.map((o) => o.memberId), unorderedEquals(['anna', 'ben']));
      await carla.sync.takeOffer(
        offers.firstWhere((o) => o.memberId == 'anna'),
      );
      expect((await carla.sync.refresh()).offers, isEmpty);
      expect(carla.local.info.visible.length, 2);
      expect(carla.local.info.trusts(ben.pubkey), isTrue);
      expect(
        server.envelopes.values.where((e) => e.to == carla.deviceId),
        isEmpty,
      );
    },
  );

  test('a first copy from a code holder is dropped when refused', () async {
    // Mallory joined with the code and answers Ben's request with a copy
    // that lists her device, before any real flatmate does.
    final mallory = _Device(server, 'mallory', knowsCode: true);
    await mallory.sync.refresh(); // registers
    await ben.sync.request('bahnhofstr 12');
    await ben.sync.refresh(); // registers Ben's device
    mallory.local.info = _info(notes: {'x': 'Fake Wi-Fi'})
        .withDevice(TrustedDevice(pubkey: mallory.pubkey, memberId: 'mallory'))
        .withDevice(TrustedDevice(pubkey: ben.pubkey, memberId: 'ben'));
    await mallory.sync.changed();

    final offer = (await ben.sync.refresh()).offers.single;
    expect(offer.memberId, 'mallory', reason: 'the name Ben sees is hers');
    expect(ben.local.info.trusts(mallory.pubkey), isFalse);

    await ben.sync.refuseOffer(offer);
    final view = await ben.sync.refresh();
    expect(view.offers, isEmpty);
    expect(view.mine, isNull, reason: 'Ben can ask again');
    expect(ben.local.info.visible, isEmpty);
    expect(ben.local.info.trusts(mallory.pubkey), isFalse);
    expect(server.envelopes.values.where((e) => e.to == ben.deviceId), isEmpty);
  });

  test('a first copy waits for an OK across refreshes', () async {
    await ben.sync.request('bahnhofstr 12');
    await anna.sync.approve((await anna.sync.refresh()).asks.single);
    expect((await ben.sync.refresh()).offers, hasLength(1));
    expect((await ben.sync.refresh()).offers, hasLength(1));
    expect(ben.local.info.visible, isEmpty);
    expect(await takeFirst(ben), isNotNull);
    expect(ben.local.info.trusts(anna.pubkey), isTrue);
  });

  test('an offline push is sent on the next refresh', () async {
    await pair();
    server.offline = true;
    anna.local.edit('bin', 'Bins on Tuesday');
    await anna.sync.changed(); // fails quietly
    server.offline = false;
    expect(server.envelopes, isEmpty);
    await anna.sync.refresh();
    expect((await ben.sync.refresh()).received?.added, 1);
  });
}

const _flatId = 'flat1';
const _code = 'tulip-otter-maple-crane';

/// A stand-in for Argon2id + HKDF: the tests are about the flow.
List<int> _flatKey(String code) => utf8.encode('K:$code').take(32).toList();

FlatInfo _info({Map<String, String> notes = const {}}) => FlatInfo(
  flatId: _flatId,
  entries: [
    for (final MapEntry(:key, :value) in notes.entries)
      InfoEntry(id: key, title: value, updatedAt: 1),
  ],
);

class _Device {
  _Device(
    this.server,
    this.memberId, {
    required bool knowsCode,
    String code = _code,
  }) : repo = _Repo(server, memberId) {
    if (knowsCode) {
      local.invite = StoredInvite(
        code: code,
        codeRev: 1,
        flatKey: _flatKey(code),
      );
    }
    sync = VaultSync(
      repo: repo,
      local: local,
      context: () => VaultContext(
        flatId: _flatId,
        meId: memberId,
        codeRev: server.codeRev,
      ),
      flatKeyOf: (code) async => _flatKey(code),
      clock: () => now,
    );
  }

  DateTime now = DateTime(2026, 12, 8, 12);

  final _Server server;
  final String memberId;
  final _Repo repo;
  final local = _MemLocal();
  late final VaultSync sync;

  String get pubkey => local.device!.key.pubkey;
  String? get deviceId => repo.deviceId;
}

class _MemLocal implements VaultLocal {
  FlatInfo info = _info();
  VaultDeviceState? device;
  StoredInvite? invite;
  int _clock = 10;

  /// Adds or changes a note here, without pushing it.
  void edit(String id, String text) =>
      info = info.put(InfoEntry(id: id, title: text, updatedAt: _clock++));

  @override
  Future<FlatInfo> read() async => info;

  @override
  Future<FlatInfo> update(FlatInfo Function(FlatInfo) change) async =>
      info = change(info);

  @override
  Future<VaultDeviceState?> readDevice() async => device;

  @override
  Future<void> saveDevice(VaultDeviceState d) async => device = d;

  @override
  Future<StoredInvite?> readInvite() async => invite;

  @override
  Future<void> saveInvite(StoredInvite i) async => invite = i;
}

class _Request {
  _Request(this.id, this.memberId, this.deviceId, this.boxes);

  final String id;
  final String memberId;
  final String deviceId;
  final Map<String, ({String ephemeral, String box})> boxes;
  VaultRequestStatus status = VaultRequestStatus.open;
}

typedef _Envelope = ({String to, String from, String ephemeral, String box});

class _Server {
  int codeRev = 1;
  bool offline = false;
  final devices = <String, ({String memberId, String pubkey})>{};
  final requests = <String, _Request>{};
  final envelopes = <String, _Envelope>{};
  var _next = 0;

  String id(String prefix) => '$prefix${_next++}';

  void check() {
    if (offline) throw const ApiException(ApiErrorKind.network);
  }
}

/// One device's view of the relay, as the API answers it.
class _Repo implements VaultRepository {
  _Repo(this.server, this.memberId);

  final _Server server;
  final String memberId;
  String? deviceId;

  static final _now = DateTime.utc(2026, 12, 7);

  String _me() {
    final id = deviceId;
    if (id == null || !server.devices.containsKey(id)) {
      throw const ApiException(ApiErrorKind.conflict, code: 'no_device');
    }
    return id;
  }

  @override
  Future<String> register(String pubkey) async {
    server.check();
    for (final MapEntry(:key, :value) in server.devices.entries) {
      if (value.pubkey != pubkey) continue;
      if (key != deviceId) {
        throw const ApiException(ApiErrorKind.conflict, code: 'key_taken');
      }
      return key;
    }
    final id = deviceId ?? server.id('d');
    server.devices[id] = (memberId: memberId, pubkey: pubkey);
    return deviceId = id;
  }

  @override
  Future<List<VaultDevice>> devices() async {
    server.check();
    return [
      for (final MapEntry(:key, :value) in server.devices.entries)
        if (key != deviceId)
          VaultDevice(
            deviceId: key,
            memberId: value.memberId,
            pubkey: value.pubkey,
          ),
    ];
  }

  @override
  Future<List<VaultRequest>> requests() async {
    server.check();
    return [
      for (final r in server.requests.values)
        if (r.deviceId == deviceId || r.status == VaultRequestStatus.open)
          VaultRequest(
            id: r.id,
            memberId: r.memberId,
            deviceId: r.deviceId,
            pubkey: server.devices[r.deviceId]!.pubkey,
            status: r.status,
            closedBy: null,
            ephemeral: r.boxes[deviceId]?.ephemeral,
            box: r.boxes[deviceId]?.box,
            createdAt: _now,
            expiresAt: _now.add(const Duration(days: 1)),
          ),
    ];
  }

  @override
  Future<void> createRequest(List<SealedBox> boxes) async {
    server.check();
    final me = _me();
    server.requests.removeWhere((_, r) => r.deviceId == me);
    final id = server.id('r');
    server.requests[id] = _Request(id, memberId, me, {
      for (final b in boxes) b.deviceId: (ephemeral: b.ephemeral, box: b.box),
    });
  }

  @override
  Future<void> cancelRequest(String id) async {
    server.check();
    if (server.requests[id]?.deviceId != deviceId) {
      throw const ApiException(ApiErrorKind.notFound);
    }
    server.requests.remove(id);
  }

  @override
  Future<void> declineRequest(String id) async {
    server.check();
    final r = server.requests[id];
    if (r == null) throw const ApiException(ApiErrorKind.notFound);
    r.status = VaultRequestStatus.declined;
  }

  @override
  Future<List<VaultEnvelope>> envelopes() async {
    server.check();
    return [
      for (final MapEntry(:key, :value) in server.envelopes.entries)
        if (value.to == deviceId)
          VaultEnvelope(
            id: key,
            fromMemberId: value.from,
            ephemeral: value.ephemeral,
            box: value.box,
            createdAt: _now,
          ),
    ];
  }

  @override
  Future<void> send(List<SealedBox> envelopes, {String? requestId}) async {
    server.check();
    _me();
    for (final e in envelopes) {
      server.envelopes[server.id('e')] = (
        to: e.deviceId,
        from: memberId,
        ephemeral: e.ephemeral,
        box: e.box,
      );
    }
    if (requestId != null) {
      server.requests[requestId]?.status = VaultRequestStatus.answered;
    }
  }

  @override
  Future<void> deleteEnvelope(String id) async {
    server.check();
    server.envelopes.remove(id);
  }
}
