import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/session_storage.dart';
import '../domain/fair_guess.dart';

/// Where this device keeps the member's guesses.
abstract interface class FairGuessStore {
  Future<List<FairGuess>> read();
  Future<void> save(List<FairGuess> guesses);
}

class _SessionFairGuessStore implements FairGuessStore {
  _SessionFairGuessStore(this._storage);

  final SessionStorage _storage;

  @override
  Future<List<FairGuess>> read() async {
    final json = await _storage.readFairGuesses();
    final guesses = <FairGuess>[];
    for (final e in json) {
      try {
        guesses.add(FairGuess.fromJson(e));
      } on Object {
        // An unreadable record is dropped.
      }
    }
    return guesses;
  }

  @override
  Future<void> save(List<FairGuess> guesses) =>
      _storage.saveFairGuesses([for (final g in guesses) g.toJson()]);
}

final fairGuessStoreProvider = Provider<FairGuessStore>(
  (ref) => _SessionFairGuessStore(ref.watch(sessionStorageProvider)),
);

/// The guesses made on this device, oldest first; the last [keep] are kept.
class FairGuesses extends AsyncNotifier<List<FairGuess>> {
  static const keep = 24;

  @override
  Future<List<FairGuess>> build() => ref.watch(fairGuessStoreProvider).read();

  /// Records an answer, or a skip when [FairGuess.guess] is null.
  Future<void> add(FairGuess guess) async {
    final all = [...(state.value ?? const <FairGuess>[]), guess];
    final kept = all.length > keep ? all.sublist(all.length - keep) : all;
    state = AsyncData(kept);
    await ref.read(fairGuessStoreProvider).save(kept);
  }
}

final fairGuessesProvider = AsyncNotifierProvider<FairGuesses, List<FairGuess>>(
  FairGuesses.new,
);
