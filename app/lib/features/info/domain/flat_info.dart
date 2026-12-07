import 'dart:convert';
import 'dart:math';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'flat_info.freezed.dart';
part 'flat_info.g.dart';

/// What an entry is. New entries are always notes (one text); `wifi` is
/// only read from older copies.
enum InfoKind { note, wifi }

/// Wi-Fi security as the QR code format names it (`T:` field).
enum WifiSecurity {
  @JsonValue('WPA')
  wpa,
  @JsonValue('WEP')
  wep,
  @JsonValue('nopass')
  none,
}

/// One flat info entry (Wi-Fi, door code, landlord's number …).
///
/// Lives only on members' devices. [updatedAt] (ms since epoch) and the
/// [deleted] tombstone let two copies merge entry by entry: the newer one
/// wins. On a tie both devices pick the same copy (compared as JSON), so
/// they still agree.
@freezed
abstract class InfoEntry with _$InfoEntry {
  const factory InfoEntry({
    required String id,
    @Default(InfoKind.note) InfoKind kind,
    @Default('') String title,
    @Default('') String text,
    @Default('') String ssid,
    @Default('') String password,
    @Default(WifiSecurity.wpa) WifiSecurity security,
    required int updatedAt,
    String? updatedBy,
    @Default(false) bool deleted,
  }) = _InfoEntry;

  const InfoEntry._();

  factory InfoEntry.fromJson(Map<String, Object?> json) =>
      _$InfoEntryFromJson(json);

  /// True when this copy should replace [other] (same id).
  bool isNewerThan(InfoEntry other) => updatedAt != other.updatedAt
      ? updatedAt > other.updatedAt
      : jsonEncode(toJson()).compareTo(jsonEncode(other.toJson())) > 0;

  /// The entry as one text; its first line is the title. Older entries kept
  /// a separate title (and Wi-Fi fields); they read as one text too and are
  /// saved that way when edited.
  String get content => switch (kind) {
    InfoKind.note => [title, text].where((s) => s.isNotEmpty).join('\n'),
    InfoKind.wifi => [
      if (title.isNotEmpty) title,
      if (title != ssid) ssid,
      if (security != WifiSecurity.none) password,
    ].where((s) => s.isNotEmpty).join('\n'),
  }.trim();

  /// The first line of [content]: the bold title when there are more lines.
  String get headline => content.split('\n').first.trim();

  /// Everything after the first line.
  String get details {
    final c = content;
    final i = c.indexOf('\n');
    return i < 0 ? '' : c.substring(i + 1).trim();
  }
}

/// The whole flat info as this device keeps it, tombstones included.
@freezed
abstract class FlatInfo with _$FlatInfo {
  const factory FlatInfo({
    /// The flat it belongs to; a copy from another flat is ignored.
    required String flatId,

    /// The flat's address. New flatmates type it when they ask for the flat
    /// info, and members compare it before sending (see PROTOCOL-vault.md).
    @Default('') String address,
    @Default(0) int addressUpdatedAt,
    @Default(<InfoEntry>[]) List<InfoEntry> entries,

    /// The devices flatmates approved: they get every change without anyone
    /// tapping. Travels only inside the encrypted info, so the server can't
    /// add to it.
    @Default(<TrustedDevice>[]) List<TrustedDevice> devices,
  }) = _FlatInfo;

  const FlatInfo._();

  factory FlatInfo.fromJson(Map<String, Object?> json) =>
      _$FlatInfoFromJson(json);

  /// The entries to show, sorted by their first line.
  List<InfoEntry> get visible => entries.where((e) => !e.deleted).toList()
    ..sort(
      (a, b) => a.headline.toLowerCase().compareTo(b.headline.toLowerCase()),
    );

  FlatInfo put(InfoEntry entry) => copyWith(
    entries: [
      for (final e in entries)
        if (e.id != entry.id) e,
      entry,
    ],
  );

  /// Whether [pubkey] is an approved device that wasn't removed since.
  bool trusts(String pubkey) =>
      devices.any((d) => d.pubkey == pubkey && !d.removed);

  /// Whether this copy is worth anything to a flatmate.
  bool get hasContent => address.isNotEmpty || entries.isNotEmpty;

  /// Adds [device] (or marks it removed); `removed` always wins.
  FlatInfo withDevice(TrustedDevice device) =>
      copyWith(devices: TrustedDevice.mergeAll(devices, [device]));

  /// Marks every device of [memberId] removed: they get no more updates.
  FlatInfo withoutMember(String memberId) => copyWith(
    devices: [
      for (final d in devices)
        d.memberId == memberId ? d.copyWith(removed: true) : d,
    ],
  );

  /// Whether merging [other] into this copy would change nothing: this copy
  /// already has every entry, the address and every device of [other].
  bool covers(FlatInfo other) {
    final merge = mergeCopy(other);
    Set<(String, bool)> keys(FlatInfo i) => {
      for (final d in i.devices) (d.pubkey, d.removed),
    };
    return merge.isEmpty &&
        merge.info.address == address &&
        keys(merge.info).containsAll(keys(this)) &&
        keys(this).containsAll(keys(merge.info));
  }

  /// Merges a flatmate's whole copy: entries and the address by time
  /// (newest wins), devices by public key.
  InfoMerge mergeCopy(FlatInfo other) {
    final merge = this.merge(other.entries);
    final newerAddress =
        other.addressUpdatedAt > addressUpdatedAt ||
        (other.addressUpdatedAt == addressUpdatedAt &&
            other.address.compareTo(address) > 0);
    final info = merge.info.copyWith(
      address: newerAddress ? other.address : address,
      addressUpdatedAt: newerAddress
          ? other.addressUpdatedAt
          : addressUpdatedAt,
      devices: TrustedDevice.mergeAll(devices, other.devices),
    );
    return InfoMerge(
      info,
      added: merge.added,
      changed: merge.changed + (info.address != address ? 1 : 0),
      removed: merge.removed,
    );
  }

  /// Merges [incoming] entries (from a file or another member): per entry,
  /// the newer copy wins. Returns the result and what changed.
  InfoMerge merge(Iterable<InfoEntry> incoming) {
    final byId = {for (final e in entries) e.id: e};
    var added = 0, changed = 0, removed = 0;
    for (final e in incoming) {
      final mine = byId[e.id];
      if (mine == null) {
        if (e.deleted) continue;
        added++;
      } else if (!e.isNewerThan(mine)) {
        continue;
      } else if (e.deleted) {
        if (!mine.deleted) removed++;
      } else if (mine.deleted) {
        added++;
      } else {
        changed++;
      }
      byId[e.id] = e;
    }
    return InfoMerge(
      copyWith(entries: byId.values.toList()),
      added: added,
      changed: changed,
      removed: removed,
    );
  }
}

/// A device a flatmate approved, by its X25519 public key (base64url).
@freezed
abstract class TrustedDevice with _$TrustedDevice {
  const factory TrustedDevice({
    required String pubkey,
    required String memberId,
    @Default(false) bool removed,
  }) = _TrustedDevice;

  factory TrustedDevice.fromJson(Map<String, Object?> json) =>
      _$TrustedDeviceFromJson(json);

  /// Union by public key; a device removed in either list stays removed.
  static List<TrustedDevice> mergeAll(
    Iterable<TrustedDevice> a,
    Iterable<TrustedDevice> b,
  ) {
    final byKey = <String, TrustedDevice>{};
    for (final d in [...a, ...b]) {
      final known = byKey[d.pubkey];
      byKey[d.pubkey] = known == null
          ? d
          : known.copyWith(removed: known.removed || d.removed);
    }
    return byKey.values.toList();
  }
}

class InfoMerge {
  const InfoMerge(
    this.info, {
    required this.added,
    required this.changed,
    required this.removed,
  });

  final FlatInfo info;
  final int added;
  final int changed;
  final int removed;

  bool get isEmpty => added + changed + removed == 0;
}

/// The export file: readable JSON, so it can be kept as a backup or moved to
/// another flat. It is not encrypted, the app says so before exporting.
abstract final class InfoFile {
  static const format = 'flatzhare-info';

  static String encode(FlatInfo info) =>
      const JsonEncoder.withIndent('  ').convert({
        'format': format,
        'version': 1,
        'entries': [for (final e in info.visible) e.toJson()],
      });

  /// Reads an export. Throws [FormatException] if it isn't one.
  static List<InfoEntry> decode(String text) {
    final json = jsonDecode(text);
    if (json is! Map<String, Object?> || json['format'] != format) {
      throw const FormatException('not a flat info file');
    }
    final list = json['entries'];
    if (list is! List) throw const FormatException('no entries');
    return [
      for (final raw in list)
        if (raw is Map<String, Object?>) InfoEntry.fromJson(raw),
    ];
  }
}

/// The flat info as it travels between devices, sealed
/// (docs/PROTOCOL-vault.md): everything, tombstones included, plus the
/// current invitation code.
abstract final class InfoPayload {
  static List<int> encode(
    FlatInfo info, {
    required String code,
    required int codeRev,
  }) => utf8.encode(
    jsonEncode({
      'format': InfoFile.format,
      'version': 1,
      'address': info.address,
      'address_updated_at': info.addressUpdatedAt,
      'code': code,
      'code_rev': codeRev,
      'devices': [
        for (final d in info.devices)
          {'pubkey': d.pubkey, 'member_id': d.memberId, 'removed': d.removed},
      ],
      'entries': [for (final e in info.entries) e.toJson()],
    }),
  );

  /// Reads a payload for the flat [flatId]. Throws [FormatException] if it
  /// isn't one.
  static ({FlatInfo info, String code, int codeRev}) decode(
    List<int> bytes,
    String flatId,
  ) {
    final json = jsonDecode(utf8.decode(bytes));
    if (json is! Map<String, Object?> ||
        json['format'] != InfoFile.format ||
        json['code'] is! String ||
        json['code_rev'] is! int) {
      throw const FormatException('not a flat info payload');
    }
    final devices = json['devices'];
    final entries = json['entries'];
    return (
      code: json['code']! as String,
      codeRev: json['code_rev']! as int,
      info: FlatInfo(
        flatId: flatId,
        address: json['address'] as String? ?? '',
        addressUpdatedAt: (json['address_updated_at'] as num?)?.toInt() ?? 0,
        devices: [
          if (devices is List)
            for (final d in devices.whereType<Map<String, Object?>>())
              TrustedDevice(
                pubkey: d['pubkey']! as String,
                memberId: d['member_id']! as String,
                removed: d['removed'] == true,
              ),
        ],
        entries: [
          if (entries is List)
            for (final e in entries.whereType<Map<String, Object?>>())
              InfoEntry.fromJson(e),
        ],
      ),
    );
  }
}

/// A random id for a new entry (128 bits, hex).
String newInfoId([Random? random]) {
  final r = random ?? Random.secure();
  return [
    for (var i = 0; i < 16; i++)
      r.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
}

/// The address as devices compare it: lowercase, `ß` as `ss`, punctuation
/// gone, single spaces. "Bahnhofstr. 12a" and "bahnhofstr 12A" match.
String normaliseAddress(String address) => address
    .toLowerCase()
    .replaceAll('ß', 'ss')
    .replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();
