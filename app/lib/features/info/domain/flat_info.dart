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
