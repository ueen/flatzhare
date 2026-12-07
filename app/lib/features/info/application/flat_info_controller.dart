import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../flat/application/session_controller.dart';
import '../data/info_store.dart';
import '../domain/flat_info.dart';
import 'vault_controller.dart';

/// The flat info of the current flat, as kept on this device.
///
/// A copy left over from another flat is ignored (and overwritten on the
/// first change).
class FlatInfoController extends AsyncNotifier<FlatInfo> {
  @override
  Future<FlatInfo> build() async {
    final flatId = ref.watch(
      sessionControllerProvider.select((s) => s.value?.flat.id),
    );
    final empty = FlatInfo(flatId: flatId ?? '');
    if (flatId == null) return empty;
    final stored = await ref.read(infoStoreProvider).read();
    return stored != null && stored.flatId == flatId ? stored : empty;
  }

  String? get _me => ref.read(sessionControllerProvider).value?.meId;

  Future<FlatInfo> get _current async => state.value ?? await future;

  /// Adds or updates [entry]; it gets a fresh timestamp so it wins the merge.
  Future<void> save(InfoEntry entry) async {
    final info = await _current;
    await _write(info.put(_touch(info, entry)));
  }

  /// Deletes an entry. A tombstone stays (without the contents) so other
  /// copies learn about the delete instead of bringing it back.
  Future<void> remove(String id) async {
    final info = await _current;
    final old = info.entries.where((e) => e.id == id).firstOrNull;
    if (old == null) return;
    final tombstone = InfoEntry(
      id: id,
      kind: old.kind,
      deleted: true,
      updatedAt: 0,
    );
    await _write(info.put(_touch(info, tombstone)));
  }

  Future<void> setAddress(String address) async {
    final info = await _current;
    final now = DateTime.now().millisecondsSinceEpoch;
    await _write(
      info.copyWith(
        address: address.trim(),
        addressUpdatedAt: now > info.addressUpdatedAt
            ? now
            : info.addressUpdatedAt + 1,
      ),
    );
  }

  /// What importing [entries] would change, without changing anything.
  Future<InfoMerge> preview(List<InfoEntry> entries) async =>
      (await _current).merge(entries);

  Future<void> apply(InfoMerge merge) => _write(merge.info);

  /// Applies a change that came from the transfer (a flatmate's copy, a
  /// trusted device). Not sent on again: the transfer decides that.
  Future<FlatInfo> receive(FlatInfo Function(FlatInfo) change) async {
    final info = await _current;
    final next = change(info);
    if (next != info) await _write(next, share: false);
    return next;
  }

  /// Newer than now and than the copy it replaces, by this member.
  InfoEntry _touch(FlatInfo info, InfoEntry entry) {
    final before = info.entries.where((e) => e.id == entry.id).firstOrNull;
    final now = DateTime.now().millisecondsSinceEpoch;
    final at = before == null || now > before.updatedAt
        ? now
        : before.updatedAt + 1;
    return entry.copyWith(updatedAt: at, updatedBy: _me);
  }

  /// Keeps [info] and, when [share], sends it to the flatmates' devices.
  Future<void> _write(FlatInfo info, {bool share = true}) async {
    state = AsyncData(info);
    await ref.read(infoStoreProvider).write(info);
    if (share) unawaited(ref.read(vaultControllerProvider.notifier).changed());
  }
}

final flatInfoProvider = AsyncNotifierProvider<FlatInfoController, FlatInfo>(
  FlatInfoController.new,
);
