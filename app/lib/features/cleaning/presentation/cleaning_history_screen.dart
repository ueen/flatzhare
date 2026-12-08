import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/ui/errors.dart';
import '../../../core/ui/member_colors.dart';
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

  /// The guess, or null when skipped with the X.
  Future<void> _answer(FairShare? guess) async {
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
      // The list would give the answer away, so it waits for the guess too.
      if (ask) entries = const [];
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
        _ShareCard(
          history: h,
          names: names,
          onGuess: ask ? _answer : null,
          guess: result,
        ),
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
                slot: names.slot(e.memberId),
                showPlan: manyPlans,
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Marks a task someone did for the flatmate it was assigned to.
const helpedIcon = Icons.volunteer_activism;

extension on CleaningNames {
  /// The member's colour slot: their place among the current members.
  int slot(String id) => memberSlot(currentIds, id);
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
    if (slot >= memberHueCount && slices.isNotEmpty) {
      final last = slices.last;
      if (last.slot >= memberHueCount) {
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
    this.onGuess,
    this.guess,
  });

  final CleaningHistory history;
  final CleaningNames names;

  /// Set while asking for the member's guess: the card is blurred, so it
  /// doesn't give the answer away, and the question sits on top of it.
  final ValueChanged<FairShare?>? onGuess;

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
    final onGuess = this.onGuess;
    if (onGuess == null) return card;
    return Stack(
      alignment: Alignment.center,
      children: [
        IgnorePointer(
          child: ExcludeSemantics(
            child: ImageFiltered(
              key: const ValueKey('share-hidden'),
              imageFilter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
              child: card,
            ),
          ),
        ),
        _GuessPanel(onGuess: onGuess),
      ],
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

/// Asks how much of the cleaning the member thinks they did, on top of the
/// blurred pie. The X skips it; either way it asks again in about a month.
class _GuessPanel extends StatelessWidget {
  const _GuessPanel({required this.onGuess});

  final ValueChanged<FairShare?> onGuess;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      key: const ValueKey('guess-panel'),
      elevation: 6,
      margin: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 8, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.fairGuessTitle,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: l.fairGuessSkip,
                  icon: const Icon(Icons.close),
                  onPressed: () => onGuess(null),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Column(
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
                        onPressed: () => onGuess(share),
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    l.fairGuessNote,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
    required this.slot,
    required this.showPlan,
  });

  final CleaningHistoryEntry entry;
  final CleaningNames names;
  final String today;
  final int slot;
  final bool showPlan;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final name = names.of(entry.memberId);
    final forId = entry.forMemberId;
    final avatar = MemberAvatar(name: name, slot: slot);
    final title = showPlan
        ? '${entry.taskName} ${entry.planName}'
        : entry.taskName;
    return ListTile(
      leading: avatar,
      title: forId == null
          ? Text(title)
          : Row(
              children: [
                Flexible(child: Text(title)),
                const SizedBox(width: 6),
                Tooltip(
                  message: l.cleaningHistoryFor(names.of(forId)),
                  child: Icon(
                    helpedIcon,
                    key: const ValueKey('helped-badge'),
                    size: 16,
                    color: theme.colorScheme.primary,
                    semanticLabel: l.cleaningHistoryFor(names.of(forId)),
                  ),
                ),
              ],
            ),
      // Only names: "You" reads oddly next to them, in German even more.
      subtitle: Text(
        [
          names.of(entry.memberId),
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
