import 'dart:convert';

import '../../../core/api/api_exception.dart';
import '../../../core/api/generated/export.dart';
import '../../../core/storage/session_storage.dart';
import '../data/vault_repository.dart';
import '../domain/flat_info.dart';
import '../domain/vault_crypto.dart';

/// This device's key for the transfer, and the id the server gave it.
class VaultDeviceState {
  const VaultDeviceState({required this.key, this.deviceId});

  factory VaultDeviceState.fromJson(Map<String, Object?> json) =>
      VaultDeviceState(
        key: DeviceKey.fromJson(json),
        deviceId: json['device_id'] as String?,
      );

  final DeviceKey key;
  final String? deviceId;

  Map<String, Object?> toJson() => {...key.toJson(), 'device_id': deviceId};
}

/// What the transfer needs to know about the session.
class VaultContext {
  const VaultContext({
    required this.flatId,
    required this.meId,
    required this.codeRev,
  });

  final String flatId;
  final String meId;

  /// The flat's current code revision, as the server last said.
  final int codeRev;
}

/// Where the transfer keeps its state on this device.
abstract interface class VaultLocal {
  Future<FlatInfo> read();

  /// Applies [change] to the flat info at once (nothing else in between) and
  /// returns the result. Doesn't push it: that's the caller's job.
  Future<FlatInfo> update(FlatInfo Function(FlatInfo) change);

  Future<VaultDeviceState?> readDevice();
  Future<void> saveDevice(VaultDeviceState device);
  Future<StoredInvite?> readInvite();
  Future<void> saveInvite(StoredInvite invite);
}

/// A flatmate's device asks for the flat info, with an address that opened.
class VaultAsk {
  const VaultAsk({
    required this.request,
    required this.address,
    required this.fingerprint,
  });

  final VaultRequest request;

  /// The address as the requester typed it.
  final String address;

  /// Of the requester's key, to compare with their screen.
  final String fingerprint;
}

/// A first copy of the flat info, from a flatmate's device this device
/// doesn't know yet. Taken only once the person here says the sender is
/// really a flatmate: taking it also means trusting the devices it lists.
class VaultOffer {
  const VaultOffer({
    required this.id,
    required this.memberId,
    required this.entries,
    required this.fingerprint,
  });

  /// The envelope's id.
  final String id;

  /// Whose device sent it, as the server lists it.
  final String memberId;

  /// How many entries the copy holds.
  final int entries;

  /// Of the sending device's key, to compare with the sender's screen.
  final String fingerprint;
}

/// What the tab shows about the transfer.
class VaultView {
  const VaultView({
    this.asks = const [],
    this.offers = const [],
    this.mine,
    this.myFingerprint,
    this.received,
    this.trusted = false,
    this.linked = false,
    this.syncedWith = const [],
  });

  /// Requests waiting for this member's OK.
  final List<VaultAsk> asks;

  /// First copies waiting for this person's OK.
  final List<VaultOffer> offers;

  /// This device's own request (open or declined), if any.
  final VaultRequest? mine;

  /// Of this device's key, shown while waiting.
  final String? myFingerprint;

  /// What the last refresh merged in from flatmates, if anything changed.
  final InfoMerge? received;

  /// Whether this device is on the trusted list: a flatmate approved it,
  /// or it wrote the flat info itself.
  final bool trusted;

  /// Whether this device swaps changes with a flatmate's on its own (both
  /// are on the trusted list). Its open request is then only a check for
  /// missed updates, not one to approve.
  final bool linked;

  /// The members whose devices this one swaps changes with, in the order
  /// they were trusted (this member too, when signed in elsewhere).
  final List<String> syncedWith;

  VaultView copyWith({
    List<VaultAsk>? asks,
    List<VaultOffer>? offers,
    VaultRequest? Function()? mine,
    InfoMerge? Function()? received,
  }) => VaultView(
    asks: asks ?? this.asks,
    offers: offers ?? this.offers,
    mine: mine != null ? mine() : this.mine,
    myFingerprint: myFingerprint,
    received: received != null ? received() : this.received,
    trusted: trusted,
    linked: linked,
    syncedWith: syncedWith,
  );
}

/// Moves the flat info between this device and the flatmates' devices
/// (docs/PROTOCOL-vault.md): asking, approving, pushing changes and taking a
/// new invitation code from a flatmate. One step at a time.
class VaultSync {
  VaultSync({
    required VaultRepository repo,
    required VaultLocal local,
    required VaultContext? Function() context,
    required Future<List<int>> Function(String code) flatKeyOf,
    DateTime Function() clock = DateTime.now,
  }) : _repo = repo,
       _local = local,
       _context = context,
       _flatKeyOf = flatKeyOf,
       _clock = clock;

  final VaultRepository _repo;
  final VaultLocal _local;
  final VaultContext? Function() _context;
  final Future<List<int>> Function(String code) _flatKeyOf;
  final DateTime Function() _clock;

  Future<void> _queue = Future.value();
  bool _registered = false;

  /// A push that failed (offline …): tried again on the next refresh. With
  /// the key it must be sealed with, after a rotation.
  bool _pushPending = false;
  List<int>? _pendingSealKey;
  Future<void>? _queuedPush;

  /// When this device last asked for updates it may have missed.
  DateTime? _askedLatest;

  /// First copies from the last refresh, opened, waiting for an OK.
  var _held = <String, _Held>{};

  /// How often a linked device asks for missed updates on its own. An
  /// envelope waits a day at most, so a device that was off longer missed it.
  static const latestEvery = Duration(hours: 6);

  Future<T> _serial<T>(Future<T> Function() step) {
    final next = _queue.then((_) => step());
    _queue = next.then((_) {}, onError: (_) {});
    return next;
  }

  /// Fetches what flatmates sent and asked. Merges incoming copies, takes a
  /// newer invitation code from them, answers "Get latest" from trusted
  /// devices on its own, and returns the rest for the tab.
  Future<VaultView> refresh() => _serial(() async {
    final ctx = _context();
    if (ctx == null) return const VaultView();
    final me = await _device();
    final requests = await _repo.requests();
    final envelopes = await _repo.envelopes();

    // 1. Copies from flatmates. A copy counts only from a device on this
    // device's trusted list: senders seal with their own device key, so the
    // envelope's key names the sender. A device that asked and isn't linked
    // yet has no list to go by. It offers the copy from the flatmate who
    // answered (a device the server lists, whose copy trusts both) and
    // takes it once the person here confirms the sender's name.
    // Anything else (a code holder slipping in a list with their own device
    // on it) stays unopened and expires on the server.
    final asked = requests.any(
      (r) =>
          r.deviceId == me.deviceId && r.status != VaultRequestStatus.declined,
    );
    InfoMerge? received;
    var echo = false;
    var invite = await _local.readInvite();
    final keys = [?invite?.flatKey];
    List<VaultDevice>? listed;
    final held = <String, _Held>{};
    var pending = envelopes;
    var progress = true, gotCopy = false;
    // Again while something came in: it may vouch for a sender skipped
    // before, or bring the code another copy was sealed with.
    while (progress && pending.isNotEmpty) {
      progress = false;
      final later = <VaultEnvelope>[];
      for (final env in pending) {
        final known = await _local.read();
        final trusted = known.trusts(env.ephemeral);
        if (!trusted && (!asked || _linked(known, me))) {
          later.add(env);
          continue;
        }
        final payload = await _openInfo(ctx, me, env, keys);
        if (payload == null) {
          later.add(env); // maybe a newer K; it expires on its own
          continue;
        }
        if (!trusted) {
          listed ??= await _repo.devices();
          final sender = listed
              .where((d) => d.pubkey == env.ephemeral)
              .firstOrNull;
          final answer =
              sender != null &&
              payload.info.trusts(env.ephemeral) &&
              payload.info.trusts(me.key.pubkey);
          if (!answer) {
            later.add(env);
            continue;
          }
          // Waits on the server until the person here says yes or no.
          held[env.id] = (
            env: env,
            payload: payload,
            offer: VaultOffer(
              id: env.id,
              memberId: sender.memberId,
              entries: payload.info.visible.length,
              fingerprint: await fingerprint(b64uDecode(env.ephemeral)),
            ),
          );
          continue;
        }
        progress = gotCopy = true;
        final took = await _take(env, payload, invite);
        if (!took.merge.isEmpty) {
          received = InfoMerge(
            took.merge.info,
            added: (received?.added ?? 0) + took.merge.added,
            changed: (received?.changed ?? 0) + took.merge.changed,
            removed: (received?.removed ?? 0) + took.merge.removed,
          );
        }
        echo |= took.echo;
        if (took.invite != invite) {
          invite = took.invite;
          keys.insert(0, invite!.flatKey);
        }
      }
      pending = later;
    }
    _held = held;

    // 2. Requests.
    var info = await _local.read();
    final asks = <VaultAsk>[];
    VaultRequest? mine;
    for (final r in requests) {
      if (r.deviceId == me.deviceId) {
        mine = r;
        continue;
      }
      if (r.status != VaultRequestStatus.open) continue;
      if (info.trusts(r.pubkey)) {
        // "Get latest" from a device a flatmate approved: no tap needed.
        if (info.hasContent && _fresh(ctx, invite)) {
          await _sendTo(ctx, me, info, invite!, [
            VaultDevice(
              deviceId: r.deviceId,
              memberId: r.memberId,
              pubkey: r.pubkey,
            ),
          ], requestId: r.id);
        }
        continue;
      }
      // A removed device stays out; nobody can approve it again.
      if (info.devices.any((d) => d.pubkey == r.pubkey)) continue;
      final ask = await _openAsk(ctx, me, r, keys);
      if (ask != null) asks.add(ask);
    }

    // Answered: the copy came with the envelopes above. Kept while a copy
    // waits for an OK, so the copy still counts as asked for.
    if (mine != null &&
        mine.status == VaultRequestStatus.answered &&
        held.isEmpty) {
      final id = mine.id;
      await _ignoreGone(() => _repo.cancelRequest(id));
      mine = null;
    }

    if (echo || _pushPending) {
      info = await _ensureMe(ctx, me);
      await _push(ctx, sealKey: _pendingSealKey);
    }

    // Linked: this device and a flatmate's are on the trusted list, so they
    // swap changes on their own. Now and then a linked device also asks for
    // anything it missed; trusted devices answer without a tap.
    final trusted = info.trusts(me.key.pubkey);
    final linked = _linked(info, me);
    final now = _clock();
    // A copy just came in: no need to ask for one.
    if (gotCopy) _askedLatest = now;
    if (linked &&
        mine == null &&
        (_askedLatest == null ||
            now.difference(_askedLatest!) >= latestEvery)) {
      try {
        await _withDevice(me, () => _repo.createRequest(const []));
        _askedLatest = now;
      } on Object {
        // Offline: asked again on the next refresh.
      }
    }

    return VaultView(
      asks: asks,
      offers: [for (final h in held.values) h.offer],
      mine: mine,
      myFingerprint: await fingerprint(me.key.publicKey),
      received: received,
      trusted: trusted,
      linked: linked,
      syncedWith: linked
          ? {
              for (final d in info.devices)
                if (!d.removed && d.pubkey != me.key.pubkey) d.memberId,
            }.toList()
          : const [],
    );
  });

  /// A new flatmate (or a new device) asks for the flat info with the
  /// address they typed. Returns how many devices were asked; 0 means no
  /// flatmate has the app yet, and nothing was sent.
  Future<int> request(String address) => _serial(() async {
    final ctx = _context();
    final invite = await _local.readInvite();
    if (ctx == null || !_fresh(ctx, invite)) {
      throw const VaultCodeMissing();
    }
    final me = await _device();
    final devices = await _repo.devices();
    if (devices.isEmpty) return 0;
    final boxes = [
      for (final d in devices)
        _box(
          d.deviceId,
          await seal(
            flatKey: invite!.flatKey,
            to: b64uDecode(d.pubkey),
            info: SealFor.address(
              flatId: ctx.flatId,
              requesterId: ctx.meId,
              holderDeviceId: d.deviceId,
            ),
            plaintext: utf8.encode(address.trim()),
            // The device's own key, so the box can't be moved to another
            // device's request.
            sender: me.key,
          ),
        ),
    ];
    await _withDevice(me, () => _repo.createRequest(boxes));
    return boxes.length;
  });

  /// Asks for missed updates now: a request without an address. Devices
  /// that already trust this one answer on their own. [refresh] does it
  /// every [latestEvery] too.
  Future<void> getLatest() => _serial(() async {
    final me = await _device();
    await _withDevice(me, () => _repo.createRequest(const []));
    _askedLatest = _clock();
  });

  /// Sends the flat info to the device that asks in [ask] (after a person
  /// compared the address and the fingerprint), and trusts it from now on.
  Future<void> approve(VaultAsk ask) => _serial(() async {
    final ctx = _context();
    if (ctx == null) return;
    final me = await _device();
    await _local.update(
      (i) => i.withDevice(
        TrustedDevice(
          pubkey: ask.request.pubkey,
          memberId: ask.request.memberId,
        ),
      ),
    );
    await _ensureMe(ctx, me);
    await _push(ctx, requestId: ask.request.id, rethrowErrors: true);
    // Just sent the newest copy; the new device echoes anything it has.
    _askedLatest = _clock();
  });

  /// The person here confirmed that [offer] comes from a flatmate: takes
  /// the copy and trusts the devices it lists. Returns what changed; null if
  /// the copy is gone (refresh to see what's there).
  Future<InfoMerge?> takeOffer(VaultOffer offer) => _serial(() async {
    final h = _held.remove(offer.id);
    if (h == null) return null;
    final took = await _take(h.env, h.payload, await _local.readInvite());
    if (took.echo) _pushPending = true;
    _askedLatest = _clock();
    return took.merge;
  });

  /// [offer] isn't from a flatmate: drops the copy. Once no other copy
  /// waits, closes this device's request, so the person can ask again.
  Future<void> refuseOffer(VaultOffer offer) => _serial(() async {
    _held.remove(offer.id);
    await _ignoreGone(() => _repo.deleteEnvelope(offer.id));
    if (_held.isNotEmpty) return;
    final me = await _device();
    for (final r in await _repo.requests()) {
      if (r.deviceId == me.deviceId) {
        await _ignoreGone(() => _repo.cancelRequest(r.id));
      }
    }
  });

  Future<void> decline(VaultAsk ask) =>
      _serial(() => _ignoreGone(() => _repo.declineRequest(ask.request.id)));

  /// Withdraws this device's request, or dismisses a declined one.
  Future<void> cancelMine(String requestId) =>
      _serial(() => _ignoreGone(() => _repo.cancelRequest(requestId)));

  /// The flat info changed on this device: send it to every trusted device.
  /// Pushes asked for while one is waiting share it.
  Future<void> changed() => _queuedPush ??= _serial(() async {
    _queuedPush = null;
    _pushPending = true; // until it went out
    final ctx = _context();
    if (ctx == null) return;
    final me = await _device();
    await _ensureMe(ctx, me);
    await _push(ctx);
  });

  /// Right after this device made a new invitation code: sends the info with
  /// the new code once more, sealed with the [old] K the others still have.
  Future<void> afterRotation(StoredInvite? old) => _serial(() async {
    final ctx = _context();
    if (ctx == null || old == null) return;
    _pushPending = true;
    _pendingSealKey = old.flatKey;
    final me = await _device();
    await _ensureMe(ctx, me);
    await _push(ctx, sealKey: old.flatKey);
  });

  /// [memberId] left the flat: their devices get no more updates.
  Future<void> memberRemoved(String memberId) => _serial(() async {
    final ctx = _context();
    if (ctx == null) return;
    _pushPending = true;
    await _local.update((i) => i.withoutMember(memberId));
    await _push(ctx);
  });

  /// The invitation code this device knows, before it makes a new one.
  Future<StoredInvite?> currentInvite() => _local.readInvite();

  // ------------------------------------------------------------------ steps

  /// Seals the info to every trusted device (except this one) and sends it.
  /// Without [rethrowErrors], a failure is remembered and retried on the
  /// next refresh.
  Future<void> _push(
    VaultContext ctx, {
    List<int>? sealKey,
    String? requestId,
    bool rethrowErrors = false,
  }) async {
    final invite = await _local.readInvite();
    // A stale code: K is no longer the flat's. Wait for the new one.
    if (invite == null || (sealKey == null && !_fresh(ctx, invite))) return;
    try {
      final me = await _device();
      final info = await _local.read();
      final targets = [
        for (final d in await _repo.devices())
          if (info.trusts(d.pubkey)) d,
      ];
      _pushPending = false;
      _pendingSealKey = null;
      // An answer to a request goes out even empty, so the request closes.
      if (targets.isEmpty || (!info.hasContent && requestId == null)) return;
      await _sendTo(
        ctx,
        me,
        info,
        invite,
        targets,
        sealKey: sealKey,
        requestId: requestId,
      );
    } on ApiException catch (e) {
      if (e.kind == ApiErrorKind.unauthorized || rethrowErrors) rethrow;
      _pushPending = true;
      _pendingSealKey = sealKey ?? _pendingSealKey;
    }
  }

  /// Seals [info] to each of [targets] with this device's own key, so the
  /// receivers know who sent it.
  Future<void> _sendTo(
    VaultContext ctx,
    VaultDeviceState me,
    FlatInfo info,
    StoredInvite invite,
    List<VaultDevice> targets, {
    List<int>? sealKey,
    String? requestId,
  }) async {
    final payload = InfoPayload.encode(
      info,
      code: invite.code,
      codeRev: invite.codeRev,
    );
    final envelopes = [
      for (final d in targets)
        _box(
          d.deviceId,
          await seal(
            flatKey: sealKey ?? invite.flatKey,
            to: b64uDecode(d.pubkey),
            info: SealFor.info(flatId: ctx.flatId, deviceId: d.deviceId),
            plaintext: payload,
            sender: me.key,
          ),
        ),
    ];
    await _repo.send(envelopes, requestId: requestId);
  }

  /// Merges an opened copy, takes a newer invitation code from it, and
  /// drops the envelope. [echo]: the sender lacks something this device
  /// has, so everyone should get the union.
  Future<({InfoMerge merge, bool echo, StoredInvite? invite})> _take(
    VaultEnvelope env,
    _Payload payload,
    StoredInvite? invite,
  ) async {
    final known = await _local.read();
    final merge = known.mergeCopy(payload.info);
    final after = await _local.update((i) => i.mergeCopy(payload.info).info);
    if (invite == null || payload.codeRev > invite.codeRev) {
      invite = StoredInvite(
        code: payload.code,
        codeRev: payload.codeRev,
        flatKey: await _flatKeyOf(payload.code),
      );
      await _local.saveInvite(invite);
    }
    await _ignoreGone(() => _repo.deleteEnvelope(env.id));
    return (
      merge: InfoMerge(
        after,
        added: merge.added,
        changed: merge.changed,
        removed: merge.removed,
      ),
      echo: !payload.info.covers(after),
      invite: invite,
    );
  }

  Future<_Payload?> _openInfo(
    VaultContext ctx,
    VaultDeviceState me,
    VaultEnvelope env,
    List<List<int>> keys,
  ) async {
    for (final k in keys) {
      final bytes = await open(
        flatKey: k,
        me: me.key,
        ephemeral: b64uDecode(env.ephemeral),
        box: b64uDecode(env.box),
        info: SealFor.info(flatId: ctx.flatId, deviceId: me.deviceId!),
      );
      if (bytes == null) continue;
      try {
        return InfoPayload.decode(bytes, ctx.flatId);
      } on Object {
        return null; // sealed with K, but not a payload: ignore it
      }
    }
    return null;
  }

  Future<VaultAsk?> _openAsk(
    VaultContext ctx,
    VaultDeviceState me,
    VaultRequest r,
    List<List<int>> keys,
  ) async {
    final ephemeral = r.ephemeral, box = r.box;
    // Sealed with the requesting device's own key, or it isn't theirs.
    if (ephemeral == null || box == null || ephemeral != r.pubkey) return null;
    for (final k in keys) {
      final bytes = await open(
        flatKey: k,
        me: me.key,
        ephemeral: b64uDecode(ephemeral),
        box: b64uDecode(box),
        info: SealFor.address(
          flatId: ctx.flatId,
          requesterId: r.memberId,
          holderDeviceId: me.deviceId!,
        ),
      );
      if (bytes == null) continue;
      return VaultAsk(
        request: r,
        address: utf8.decode(bytes, allowMalformed: true),
        fingerprint: await fingerprint(b64uDecode(r.pubkey)),
      );
    }
    return null;
  }

  /// Adds this device to the trusted ones, so flatmates send it changes.
  Future<FlatInfo> _ensureMe(VaultContext ctx, VaultDeviceState me) {
    final pubkey = me.key.pubkey;
    return _local.update(
      (i) => i.devices.any((d) => d.pubkey == pubkey)
          ? i
          : i.withDevice(TrustedDevice(pubkey: pubkey, memberId: ctx.meId)),
    );
  }

  /// This device's key, made and registered on first use. Registering again
  /// once per run is cheap and notices a server that forgot the device.
  Future<VaultDeviceState> _device() async {
    var device = await _local.readDevice();
    if (device == null) {
      device = VaultDeviceState(key: await DeviceKey.generate());
      await _local.saveDevice(device);
    }
    if (device.deviceId == null || !_registered) {
      String id;
      try {
        id = await _repo.register(device.key.pubkey);
      } on ApiException catch (e) {
        // Another device has this key (a copied backup?): make a new one.
        if (e.code != 'key_taken') rethrow;
        device = VaultDeviceState(key: await DeviceKey.generate());
        id = await _repo.register(device.key.pubkey);
      }
      device = VaultDeviceState(key: device.key, deviceId: id);
      await _local.saveDevice(device);
      _registered = true;
    }
    return device;
  }

  /// Runs [call]; if the server forgot this device, registers it and tries
  /// once more.
  Future<void> _withDevice(
    VaultDeviceState me,
    Future<void> Function() call,
  ) async {
    try {
      await call();
    } on ApiException catch (e) {
      if (e.code != 'no_device') rethrow;
      _registered = false;
      await _device();
      await call();
    }
  }

  /// Whether this device and a flatmate's are both on [info]'s trusted list.
  static bool _linked(FlatInfo info, VaultDeviceState me) =>
      info.trusts(me.key.pubkey) &&
      info.devices.any((d) => !d.removed && d.pubkey != me.key.pubkey);

  static bool _fresh(VaultContext ctx, StoredInvite? invite) =>
      invite != null && invite.codeRev >= ctx.codeRev;

  static SealedBox _box(String deviceId, Sealed s) => SealedBox(
    deviceId: deviceId,
    ephemeral: b64u(s.ephemeral),
    box: b64u(s.box),
  );

  static Future<void> _ignoreGone(Future<void> Function() call) async {
    try {
      await call();
    } on ApiException catch (e) {
      if (e.kind != ApiErrorKind.notFound && e.kind != ApiErrorKind.conflict) {
        rethrow;
      }
    }
  }
}

typedef _Payload = ({FlatInfo info, String code, int codeRev});

typedef _Held = ({VaultEnvelope env, _Payload payload, VaultOffer offer});

/// This device doesn't know the flat's current invitation code, so it can't
/// seal or open anything yet.
class VaultCodeMissing implements Exception {
  const VaultCodeMissing();
}
