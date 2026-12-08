import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/ui/errors.dart';
import '../../../core/widgets/content_width.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import '../application/fair_guesses.dart';
import '../data/cleaning_repository.dart';
import '../domain/fair_guess.dart';
import 'cleaning_format.dart';

/// Who did which task, and a pie of the effort per member next to their fair
/// share, so everyone can see that it is fair (and who helps out).
class CleaningHistoryScreen extends ConsumerStatefulWidget {
  const CleaningHistoryScreen({super.key});

  @override
  ConsumerState<CleaningHistoryScreen> createState() =>
      _CleaningHistoryScreenState();
}

class _CleaningHistoryScreenState extends ConsumerState<CleaningHistoryScreen> {
  int _days = 28;

  /// The guess question was shown (or is showing) on this visit.
  bool _prompted = false;

  /// It was answered or skipped; the pie shows even if saving that failed.
  bool _answered = false;

  /// The period the guess question is about.
  static const _guessDays = 28;

  /// Asks for the member's guess first, at most once in [askEvery]. Only when
  /// there is something to guess: a few tasks done and a fair share of theirs.
  bool _shouldAsk(CleaningHistory h, CleaningShare? mine, List<FairGuess>? g) =>
      !_answered &&
      g != null &&
      _days == _guessDays &&
      mine != null &&
      mine.fairEffort > 0 &&
      h.entries.length >= 3 &&
      guessDue(g, DateTime.now());

  Future<void> _ask() async {
    if (!mounted) return;
    final guess = await showDialog<FairShare>(
      context: context,
      builder: (_) => const _GuessDialog(),
    );
    if (!mounted) return;
    setState(() => _answered = true);
    try {
      await ref
          .read(fairGuessesProvider.notifier)
          .add(FairGuess(at: DateTime.now(), guess: guess, days: _guessDays));
    } on Object {
      // Not saved: it simply asks again next time.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final history = ref.watch(cleaningHistoryProvider(_days));
    final meId = ref.watch(sessionControllerProvider).value?.meId ?? '';
    final guesses = ref.watch(fairGuessesProvider).value;

    final periods = SegmentedButton<int>(
      segments: [
        ButtonSegment(value: 28, label: Text(l.cleaningHistory4Weeks)),
        ButtonSegment(value: 91, label: Text(l.cleaningHistory3Months)),
        ButtonSegment(value: 365, label: Text(l.cleaningHistoryYear)),
      ],
      selected: {_days},
      showSelectedIcon: false,
      onSelectionChanged: (s) => setState(() => _days = s.first),
    );

    final List<Widget> top;
    var entries = const <CleaningHistoryEntry>[];
    CleaningNames? names;
    String? today;
    var manyPlans = false;
    if (history.value case final h?) {
      names = CleaningNames(l, meId, h.people);
      today = h.to;
      entries = h.entries;
      manyPlans = entries.map((e) => e.planName).toSet().length > 1;
      final mine = h.shares.where((s) => s.memberId == meId).firstOrNull;
      final ask = _shouldAsk(h, mine, guesses);
      if (ask && !_prompted) {
        _prompted = true;
        WidgetsBinding.instance.addPostFrameCallback((_) => _ask());
      }
      // The latest answer, next to the share it was about.
      final last = guesses?.lastOrNull;
      final guess = last?.guess;
      final result =
          !ask &&
              guess != null &&
              mine != null &&
              last!.days == _days &&
              last.isRecent(DateTime.now())
          ? (guess: guess, actual: fairShareOf(mine.effort, mine.fairEffort))
          : null;
      top = [
        _ShareCard(history: h, names: names, hidden: ask, guess: result),
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.all(32),
            child: Center(child: Text(l.cleaningHistoryEmpty)),
          ),
      ];
    } else if (history.hasError) {
      top = [
        Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              Text(errorText(l, history.error!), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => ref.invalidate(cleaningHistoryProvider(_days)),
                child: Text(l.retry),
              ),
            ],
          ),
        ),
      ];
    } else {
      top = const [
        Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    final header = [
      Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 8), child: periods),
      ...top,
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l.cleaningHistoryTitle)),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(cleaningHistoryProvider(_days).future),
        child: ContentWidth(
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 32),
            itemCount: header.length + entries.length,
            itemBuilder: (context, i) {
              if (i < header.length) return header[i];
              final e = entries[i - header.length];
              return _EntryTile(
                entry: e,
                names: names!,
                today: today!,
                color: memberColor(context, names.slot(e.memberId)),
                showPlan: manyPlans,
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The eight categorical hues (validated for neighbouring slices, light and
/// dark), one per member in the order they joined. A member keeps their colour
/// whatever the ranking; from the ninth member on they share a grey.
const _lightHues = [
  Color(0xFF257DE0),
  Color(0xFFF47230),
  Color(0xFF00B894),
  Color(0xFFF2A600),
  Color(0xFFEE7FAC),
  Color(0xFF008A17),
  Color(0xFF6A4CE2),
  Color(0xFFEC4647),
];
const _darkHues = [
  Color(0xFF338CED),
  Color(0xFFE76624),
  Color(0xFF00A888),
  Color(0xFFD28E05),
  Color(0xFFE24D8B),
  Color(0xFF0AAC23),
  Color(0xFF9887EF),
  Color(0xFFEB6263),
];

@visibleForTesting
Color memberColor(BuildContext context, int slot) {
  final theme = Theme.of(context);
  final hues = theme.brightness == Brightness.dark ? _darkHues : _lightHues;
  return slot < hues.length ? hues[slot] : theme.colorScheme.outline;
}

/// [color] as text: a little darker on light surfaces (lighter on dark ones),
/// so a yellow or pink initial stays readable.
@visibleForTesting
Color memberInk(BuildContext context, Color color) =>
    Theme.of(context).brightness == Brightness.dark
    ? Color.lerp(color, Colors.white, 0.15)!
    : Color.lerp(color, Colors.black, 0.25)!;

/// Marks a task someone did for the flatmate it was assigned to.
const helpedIcon = Icons.volunteer_activism;

extension on CleaningNames {
  /// The member's colour slot: their place in the flat's join order.
  int slot(String id) {
    final i = ids.indexOf(id);
    return i < 0 ? ids.length : i;
  }
}

/// One pie slice (or legend row).
@visibleForTesting
class Slice {
  const Slice({
    required this.slot,
    required this.label,
    required this.done,
    required this.effort,
    required this.fair,
    required this.helped,
  });

  final int slot;
  final String label;
  final int done;
  final int effort;
  final double fair;
  final int helped;
}

/// The members' slices in join order. Members without a single task done
/// still get a legend row, since their fair share is what matters. From the
/// ninth colour on, members are folded into one "Others" slice.
@visibleForTesting
List<Slice> slicesOf(
  CleaningHistory h,
  CleaningNames names,
  AppLocalizations l,
) {
  final helped = <String, int>{};
  for (final e in h.entries) {
    if (e.forMemberId != null) {
      helped[e.memberId] = (helped[e.memberId] ?? 0) + 1;
    }
  }
  final shares = [...h.shares]
    ..sort((a, b) => names.slot(a.memberId).compareTo(names.slot(b.memberId)));
  final slices = <Slice>[];
  for (final s in shares) {
    final slot = names.slot(s.memberId);
    if (slot >= _lightHues.length && slices.isNotEmpty) {
      final last = slices.last;
      if (last.slot >= _lightHues.length) {
        slices[slices.length - 1] = Slice(
          slot: last.slot,
          label: l.cleaningHistoryOthers,
          done: last.done + s.done,
          effort: last.effort + s.effort,
          fair: last.fair + s.fairEffort,
          helped: last.helped + (helped[s.memberId] ?? 0),
        );
        continue;
      }
    }
    slices.add(
      Slice(
        slot: slot,
        label: names.labelled(s.memberId),
        done: s.done,
        effort: s.effort,
        fair: s.fairEffort.toDouble(),
        helped: helped[s.memberId] ?? 0,
      ),
    );
  }
  return slices;
}

class _ShareCard extends StatelessWidget {
  const _ShareCard({
    required this.history,
    required this.names,
    this.hidden = false,
    this.guess,
  });

  final CleaningHistory history;
  final CleaningNames names;

  /// Blurred while the guess question is open, so it doesn't give it away.
  final bool hidden;

  /// The member's guess and how they really did.
  final ({FairShare guess, FairShare actual})? guess;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final slices = slicesOf(history, names, l);
    final total = slices.fold(0, (sum, s) => sum + s.effort);
    final tasks = slices.fold(0, (sum, s) => sum + s.done);
    final percent = NumberFormat.percentPattern(
      Localizations.localeOf(context).toLanguageTag(),
    );
    String pct(num part) => percent.format(total == 0 ? 0 : part / total);

    final card = Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                tooltip: l.cleaningHistoryInfo,
                icon: const Icon(Icons.info_outline),
                onPressed: () => showFairnessInfo(context),
              ),
            ),
            Center(
              child: SizedBox.square(
                dimension: 168,
                child: CustomPaint(
                  painter: DonutPainter(
                    values: [for (final s in slices) s.effort.toDouble()],
                    colors: [
                      for (final s in slices) memberColor(context, s.slot),
                    ],
                    gapColor:
                        theme.cardTheme.color ?? scheme.surfaceContainerLow,
                    emptyColor: scheme.surfaceContainerHighest,
                  ),
                  child: Center(
                    child: Text(
                      l.cleaningHistoryTasks(tasks),
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            for (final s in slices)
              Padding(
                padding: const EdgeInsets.only(right: 8, top: 6),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: memberColor(context, s.slot),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.label, overflow: TextOverflow.ellipsis),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(text: l.cleaningHistoryTasks(s.done)),
                                if (s.helped > 0) ...[
                                  const TextSpan(text: ' '),
                                  WidgetSpan(
                                    alignment: PlaceholderAlignment.middle,
                                    child: Padding(
                                      padding: const EdgeInsets.only(right: 3),
                                      child: Icon(
                                        helpedIcon,
                                        size: 14,
                                        color: scheme.primary,
                                      ),
                                    ),
                                  ),
                                  TextSpan(
                                    text: l.cleaningHistoryHelped(s.helped),
                                  ),
                                ],
                              ],
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      l.cleaningHistoryShare(pct(s.effort), pct(s.fair)),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            if (guess case (:final guess, :final actual)) ...[
              const Divider(height: 28),
              _GuessResult(guess: guess, actual: actual),
            ],
          ],
        ),
      ),
    );
    if (!hidden) return card;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: ImageFiltered(
          key: const ValueKey('share-hidden'),
          imageFilter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: card,
        ),
      ),
    );
  }
}

extension on FairShare {
  IconData get icon => switch (this) {
    FairShare.more => Icons.trending_up,
    FairShare.fair => Icons.balance,
    FairShare.less => Icons.trending_down,
  };

  String guessText(AppLocalizations l) => switch (this) {
    FairShare.more => l.fairGuessMore,
    FairShare.fair => l.fairGuessFair,
    FairShare.less => l.fairGuessLess,
  };

  String actualText(AppLocalizations l) => switch (this) {
    FairShare.more => l.fairActualMore,
    FairShare.fair => l.fairActualFair,
    FairShare.less => l.fairActualLess,
  };
}

/// "Your guess: ..." with a tick when it matches the real share (within
/// [fairMargin]), otherwise a cross and how it really was.
class _GuessResult extends StatelessWidget {
  const _GuessResult({required this.guess, required this.actual});

  final FairShare guess;
  final FairShare actual;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final right = guess == actual;
    return Padding(
      key: const ValueKey('fair-guess'),
      padding: const EdgeInsets.only(right: 8),
      child: Row(
        children: [
          Icon(
            right ? Icons.check_circle : Icons.cancel,
            color: right ? scheme.primary : scheme.error,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.fairGuessYours(guess.guessText(l))),
                Text(
                  right
                      ? l.fairGuessRight
                      : l.fairGuessWrong(actual.actualText(l)),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Icon(guess.icon, size: 20, color: scheme.onSurfaceVariant),
        ],
      ),
    );
  }
}

/// Asks how much of the cleaning the member thinks they did. Closing it with
/// the X skips it; either way it asks again in about a month.
class _GuessDialog extends StatelessWidget {
  const _GuessDialog();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AlertDialog(
      scrollable: true,
      titlePadding: const EdgeInsets.fromLTRB(24, 12, 12, 0),
      title: Row(
        children: [
          Expanded(child: Text(l.fairGuessTitle)),
          IconButton(
            tooltip: l.fairGuessSkip,
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.fairGuessQuestion, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 16),
          for (final share in FairShare.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
                icon: Icon(share.icon),
                label: Text(share.guessText(l)),
                onPressed: () => Navigator.pop(context, share),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            l.fairGuessNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// A ring of [values] with a thin gap between slices.
@visibleForTesting
class DonutPainter extends CustomPainter {
  DonutPainter({
    required this.values,
    required this.colors,
    required this.gapColor,
    required this.emptyColor,
  });

  final List<double> values;
  final List<Color> colors;
  final Color gapColor;
  final Color emptyColor;

  static const _thickness = 26.0;
  static const _gap = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width, size.height) / 2 - _thickness / 2;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: radius,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _thickness;
    final total = values.fold(0.0, (a, b) => a + b);
    if (total <= 0) {
      canvas.drawArc(rect, 0, 2 * math.pi, false, paint..color = emptyColor);
      return;
    }
    final shown = values.where((v) => v > 0).length;
    final gap = shown > 1 ? _gap / radius : 0.0;
    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      if (values[i] <= 0) continue;
      final sweep = values[i] / total * 2 * math.pi;
      canvas.drawArc(
        rect,
        start + gap / 2,
        math.max(0.0, sweep - gap),
        false,
        paint..color = colors[i],
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(DonutPainter old) =>
      old.values.toString() != values.toString() ||
      old.colors.toString() != colors.toString() ||
      old.gapColor != gapColor;
}

/// The fairness rule in plain words.
Future<void> showFairnessInfo(BuildContext context) {
  final l = AppLocalizations.of(context);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) {
      final theme = Theme.of(context);
      Widget point(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: theme.colorScheme.primary),
            const SizedBox(width: 14),
            Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
          ],
        ),
      );
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: ContentWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.cleaningHistoryInfo, style: theme.textTheme.titleLarge),
                const SizedBox(height: 16),
                point(Icons.balance, l.cleaningHistoryInfoAssign),
                point(Icons.home_outlined, l.cleaningHistoryInfoFair),
                point(Icons.compress, l.cleaningHistoryInfoSmall),
                point(Icons.autorenew, l.cleaningHistoryInfoTie),
                point(Icons.history_toggle_off, l.cleaningHistoryInfoForget),
                point(Icons.pie_chart_outline, l.cleaningHistoryInfoChart),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({
    required this.entry,
    required this.names,
    required this.today,
    required this.color,
    required this.showPlan,
  });

  final CleaningHistoryEntry entry;
  final CleaningNames names;
  final String today;
  final Color color;
  final bool showPlan;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final name = names.of(entry.memberId);
    final forId = entry.forMemberId;
    final avatar = Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.16),
        border: Border.all(color: color, width: 2.5),
      ),
      child: Text(
        name.isEmpty ? '?' : name.characters.first.toUpperCase(),
        style: theme.textTheme.titleMedium?.copyWith(
          color: memberInk(context, color),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    return ListTile(
      leading: forId == null
          ? avatar
          : Stack(
              clipBehavior: Clip.none,
              children: [
                avatar,
                Positioned(
                  right: -6,
                  bottom: -4,
                  child: Tooltip(
                    message: l.cleaningHistoryFor(names.short(forId)),
                    child: Container(
                      key: const ValueKey('helped-badge'),
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: theme.colorScheme.primary,
                        border: Border.all(
                          color: theme.colorScheme.surface,
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        helpedIcon,
                        size: 12,
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
      title: Text(
        showPlan ? '${entry.taskName} ${entry.planName}' : entry.taskName,
      ),
      subtitle: Text(
        [
          names.short(entry.memberId),
          if (forId != null) l.cleaningHistoryFor(names.short(forId)),
          if (entry.small) l.cleaningHistorySmall,
        ].join(' '),
      ),
      trailing: Text(
        pastDayText(context, today, entry.doneOn),
        style: theme.textTheme.bodySmall,
      ),
    );
  }
}
