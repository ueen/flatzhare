/// When the background check runs, local time: early, so the 9 o'clock
/// reminder is up to date, and once more in the late morning. The OS may
/// start it a bit later (iOS decides by how often the app is used).
const checkTimes = [(hour: 7, minute: 30), (hour: 10, minute: 30)];

/// The next of [checkTimes] after [now], at least [margin] away (a run
/// that starts a little early doesn't plan itself again for the same slot).
DateTime nextCheckAt(
  DateTime now, {
  Duration margin = const Duration(minutes: 30),
}) {
  for (var day = 0; day < 2; day++) {
    for (final t in checkTimes) {
      final at = DateTime(now.year, now.month, now.day + day, t.hour, t.minute);
      if (at.isAfter(now.add(margin))) return at;
    }
  }
  final first = checkTimes.first;
  return DateTime(now.year, now.month, now.day + 1, first.hour, first.minute);
}

/// No thank-yous or to-do alerts at night; they wait for the morning.
bool isQuietTime(DateTime now) => now.hour >= 21 || now.hour < 7;

/// What a check does with news (thank-yous, new important to-dos).
enum AlertMode {
  /// Shows it.
  show,

  /// The app is in front and its screen shows it: remembers it quietly.
  remember,

  /// Night: neither shows nor remembers it, so the next check shows it.
  hold,
}

AlertMode alertMode({required bool inFront, required DateTime now}) => inFront
    ? AlertMode.remember
    : isQuietTime(now)
    ? AlertMode.hold
    : AlertMode.show;
