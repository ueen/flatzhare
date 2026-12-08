/// Before the Putzplan history shows the pie, it now and then asks the member
/// how much of the cleaning they think they did. The guess stays on this
/// device and is shown next to the real share.
library;

/// How a member's effort compares with their fair share.
enum FairShare { more, fair, less }

/// Within this part of the fair share (either way) counts as "about fair".
const fairMargin = 0.2;

/// Ask again after this long; a skipped question counts as asked.
const askEvery = Duration(days: 30);

/// [effort] compared with [fair], with a margin of [fairMargin].
FairShare fairShareOf(num effort, num fair) {
  if (fair <= 0) return effort > 0 ? FairShare.more : FairShare.fair;
  final tolerance = fair * fairMargin;
  final diff = effort - fair;
  if (diff > tolerance) return FairShare.more;
  if (diff < -tolerance) return FairShare.less;
  return FairShare.fair;
}

/// One time the question was shown: the answer, or null when it was skipped.
class FairGuess {
  const FairGuess({required this.at, required this.guess, required this.days});

  factory FairGuess.fromJson(Map<String, Object?> json) => FairGuess(
    at: DateTime.parse(json['at']! as String),
    guess: switch (json['guess']) {
      final String name => FairShare.values.asNameMap()[name],
      _ => null,
    },
    days: json['days']! as int,
  );

  final DateTime at;
  final FairShare? guess;

  /// The history period the guess was about.
  final int days;

  Map<String, Object?> toJson() => {
    'at': at.toUtc().toIso8601String(),
    'guess': guess?.name,
    'days': days,
  };

  /// Still worth showing next to the pie.
  bool isRecent(DateTime now) => now.difference(at) < askEvery;
}

/// True when the question hasn't been shown for [askEvery] (or ever).
/// [guesses] are oldest first.
bool guessDue(List<FairGuess> guesses, DateTime now) =>
    guesses.isEmpty || !guesses.last.isRecent(now);
