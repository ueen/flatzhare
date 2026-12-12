import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../core/api/generated/export.dart';
import '../../../core/ui/errors.dart';
import '../../../core/ui/member_colors.dart';
import '../../../core/widgets/content_width.dart';
import '../../../l10n/app_localizations.dart';
import '../data/cleaning_repository.dart';
import 'cleaning_format.dart';
import 'share_chart.dart';

/// Everyone who gets a row: the current members (me first), then anyone who
/// left but still has marks in one of [tallies].
List<String> _rowIds(List<String> memberIds, Iterable<Tally> tallies) => [
  ...memberIds,
  for (final t in tallies)
    for (final c in t.counts)
      if (!memberIds.contains(c.memberId) && c.count > 0) c.memberId,
].fold(<String>[], (ids, id) => ids.contains(id) ? ids : (ids..add(id)));

/// "This week", "Last 7 days", "Since 4 Dec": what a column counts, short.
String tallySpanShort(BuildContext context, String today, Tally tally) {
  final l = AppLocalizations.of(context);
  final week = tally.period == TallyPeriod.week;
  if (tally.resetOn != null && tally.resetOn == tally.periodStart) {
    return l.tallyShortSinceReset(dateShort(context, today, tally.periodStart));
  }
  if (tally.rolling) {
    return week ? l.tallyShortRollingWeek : l.tallyShortRollingMonth;
  }
  return week ? l.tallyShortWeek : l.tallyShortMonth;
}

/// "Last 7 days, since Thursday", "This week, 23 Nov to 29 Nov", …
String tallySpan(BuildContext context, String today, Tally tally) {
  final l = AppLocalizations.of(context);
  final week = tally.period == TallyPeriod.week;
  final start = dateShort(context, today, tally.periodStart);
  if (tally.resetOn != null && tally.resetOn == tally.periodStart) {
    return l.tallySinceReset(start);
  }
  if (tally.rolling) {
    return week ? l.tallyRollingWeek(start) : l.tallyRollingMonth(start);
  }
  return week
      ? l.tallyThisWeek(start, dateShort(context, today, tally.periodEnd))
      : l.tallyThisMonth(dateShort(context, today, tally.periodEnd));
}

/// The tally lists (Strichlisten) side by side: one column per list, one row
/// per person, up to [maxColumns] lists to a box (fewer on narrow screens).
/// Tap a box for a mark, hold it to take one back.
class TallyBoard extends StatelessWidget {
  const TallyBoard({
    super.key,
    required this.tallies,
    required this.names,
    required this.today,
    required this.memberIds,
    required this.busy,
    required this.onMark,
    required this.onUnmark,
    required this.onEdit,
  });

  final List<Tally> tallies;
  final CleaningNames names;
  final String today;

  /// Current members, me first: everyone gets a row, also with 0.
  final List<String> memberIds;

  /// Keys `tallyId:memberId` with a request in flight.
  final Set<String> busy;
  final void Function(Tally tally, String memberId) onMark;
  final void Function(Tally tally, String memberId) onUnmark;
  final ValueChanged<Tally> onEdit;

  static const maxColumns = 4;
  static const nameWidth = 84.0;
  static const minColumnWidth = 64.0;

  /// How many lists fit side by side in [width] (the card's inner width).
  static int columnsFor(double width) =>
      ((width - nameWidth) / minColumnWidth).floor().clamp(1, maxColumns);

  /// [count] lists in boxes of at most [columns], as even as possible:
  /// 5 lists in boxes of 4 are 3 + 2, not 4 + 1.
  static List<int> boxSizes(int count, int columns) {
    if (count == 0) return const [];
    final boxes = (count / columns).ceil();
    final small = count ~/ boxes;
    final big = count % boxes;
    return [for (var i = 0; i < boxes; i++) i < big ? small + 1 : small];
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ids = _rowIds(memberIds, tallies);
    return LayoutBuilder(
      builder: (context, constraints) {
        // Card margins 16 + 16, its padding 8 + 8.
        final columns = columnsFor(constraints.maxWidth - 48);
        final boxes = <List<Tally>>[];
        var start = 0;
        for (final n in boxSizes(tallies.length, columns)) {
          boxes.add(tallies.sublist(start, start + n));
          start += n;
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final box in boxes)
              _TallyBox(
                tallies: box,
                ids: ids,
                names: names,
                today: today,
                busy: busy,
                onMark: onMark,
                onUnmark: onUnmark,
                onEdit: onEdit,
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Text(
                l.tallyHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TallyBox extends StatelessWidget {
  const _TallyBox({
    required this.tallies,
    required this.ids,
    required this.names,
    required this.today,
    required this.busy,
    required this.onMark,
    required this.onUnmark,
    required this.onEdit,
  });

  final List<Tally> tallies;
  final List<String> ids;
  final CleaningNames names;
  final String today;
  final Set<String> busy;
  final void Function(Tally tally, String memberId) onMark;
  final void Function(Tally tally, String memberId) onUnmark;
  final ValueChanged<Tally> onEdit;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final counts = [
      for (final t in tallies) {for (final c in t.counts) c.memberId: c.count},
    ];
    final tops = [for (final c in counts) c.values.fold(0, math.max)];
    final line = BorderSide(color: scheme.outlineVariant, width: 0.5);

    return Card(
      key: const ValueKey('tally-box'),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Table(
          columnWidths: const {0: FixedColumnWidth(TallyBoard.nameWidth)},
          defaultColumnWidth: const FlexColumnWidth(),
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          border: TableBorder(horizontalInside: line, verticalInside: line),
          children: [
            TableRow(
              children: [
                const SizedBox.shrink(),
                for (final t in tallies)
                  TableCell(
                    verticalAlignment:
                        TableCellVerticalAlignment.intrinsicHeight,
                    child: Tooltip(
                      message: l.edit,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => onEdit(t),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(6, 4, 6, 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              FitWordsText(
                                t.name,
                                maxLines: 3,
                                style: theme.textTheme.titleSmall,
                              ),
                              Text(
                                tallySpanShort(context, today, t),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.outline,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            for (final id in ids)
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 10, 6, 10),
                    child: Text(
                      names.labelled(id),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  for (final (i, t) in tallies.indexed)
                    TableCell(
                      verticalAlignment:
                          TableCellVerticalAlignment.intrinsicHeight,
                      child: _TallyCell(
                        count: counts[i][id] ?? 0,
                        leading: tops[i] > 0 && counts[i][id] == tops[i],
                        busy: busy.contains('${t.id}:$id'),
                        onAdd: () => onMark(t, id),
                        onRemove: () => onUnmark(t, id),
                        addLabel: '${t.name}: ${l.tallyAddFor(names.of(id))}',
                        removeLabel: l.tallyRemoveFor(names.of(id)),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// One person in one list: the marks, wrapping onto more lines as they grow,
/// and the number. Tap for one more, hold to take the last one back.
class _TallyCell extends StatelessWidget {
  const _TallyCell({
    required this.count,
    required this.leading,
    required this.busy,
    required this.onAdd,
    required this.onRemove,
    required this.addLabel,
    required this.removeLabel,
  });

  final int count;
  final bool leading;
  final bool busy;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final String addLabel;
  final String removeLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final canRemove = count > 0 && !busy;
    return Semantics(
      button: true,
      label: addLabel,
      value: '$count',
      customSemanticsActions: {
        if (canRemove) CustomSemanticsAction(label: removeLabel): onRemove,
      },
      child: InkWell(
        onTap: busy ? null : onAdd,
        onLongPress: canRemove
            ? () {
                HapticFeedback.mediumImpact();
                onRemove();
              }
            : null,
        child: AnimatedOpacity(
          opacity: busy ? 0.4 : 1,
          duration: const Duration(milliseconds: 150),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 10, 6, 10),
            child: ExcludeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, c) => SizedBox(
                        height: TallyMarksPainter.heightFor(count, c.maxWidth),
                        child: CustomPaint(
                          painter: TallyMarksPainter(
                            count: count,
                            color: scheme.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 22,
                    child: Text(
                      '$count',
                      textAlign: TextAlign.end,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: leading ? FontWeight.w800 : null,
                        color: count == 0 ? scheme.outline : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// [text] that wraps between words but never inside one: when the longest
/// word is wider than the room, the whole text gets smaller (down to
/// [minFontSize]) instead.
class FitWordsText extends StatelessWidget {
  const FitWordsText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.minFontSize = 11,
  });

  final String text;
  final TextStyle? style;
  final int? maxLines;
  final double minFontSize;

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style.merge(style);
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, c) {
        final size = fitFontSize(
          text,
          base,
          c.maxWidth,
          scaler: scaler,
          minFontSize: minFontSize,
        );
        return Text(
          text,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
          style: base.copyWith(fontSize: size),
        );
      },
    );
  }

  /// The font size at which the longest word of [text] fits in [width].
  @visibleForTesting
  static double fitFontSize(
    String text,
    TextStyle style,
    double width, {
    TextScaler scaler = TextScaler.noScaling,
    double minFontSize = 11,
  }) {
    final fontSize = style.fontSize ?? 14;
    if (!width.isFinite) return fontSize;
    var widest = 0.0;
    for (final word in text.split(RegExp(r'\s+'))) {
      if (word.isEmpty) continue;
      final painter = TextPainter(
        text: TextSpan(text: word, style: style),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      widest = math.max(widest, painter.width);
      painter.dispose();
    }
    if (widest <= width) return fontSize;
    return math.max(minFontSize, (fontSize * width / widest) - 0.1);
  }
}

/// Classic tally marks: four strokes and a fifth across, wrapping onto up to
/// [maxLines] lines. When even those are full, the last line ends with "…" and
/// the number next to the marks says the rest.
class TallyMarksPainter extends CustomPainter {
  TallyMarksPainter({required this.count, required this.color});

  final int count;
  final Color color;

  static const _stroke = 5.0;
  static const _groupGap = 9.0;
  static const _groupWidth = 4 * _stroke + _groupGap;
  static const _lineHeight = 20.0;
  static const _lineGap = 6.0;
  static const maxLines = 4;

  /// Groups of five that fit on one line of [width].
  static int perLine(double width) =>
      math.max(1, ((width - 22) / _groupWidth).floor() + 1);

  static int _lines(int count, double width) =>
      ((count / 5).ceil() / perLine(width)).ceil().clamp(1, maxLines);

  /// The height the marks need in [width].
  static double heightFor(int count, double width) {
    final lines = _lines(count, width);
    return lines * _lineHeight + (lines - 1) * _lineGap;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final per = perLine(size.width);
    final groups = (count / 5).ceil();
    final room = per * maxLines;
    // When they don't all fit, the last place shows "…" instead.
    final shown = groups > room ? room - 1 : groups;
    for (var g = 0; g < shown; g++) {
      final x = 2.0 + (g % per) * _groupWidth;
      final y = (g ~/ per) * (_lineHeight + _lineGap);
      final top = y + 2;
      final bottom = y + _lineHeight - 2;
      final inGroup = math.min(5, count - g * 5);
      for (var i = 0; i < math.min(4, inGroup); i++) {
        final sx = x + i * _stroke;
        canvas.drawLine(Offset(sx, top), Offset(sx, bottom), paint);
      }
      if (inGroup == 5) {
        canvas.drawLine(
          Offset(x - 2, bottom - 2),
          Offset(x + 3 * _stroke + 2, top + 2),
          paint,
        );
      }
    }
    if (groups > shown) {
      final dot = Paint()..color = color;
      final x = 2.0 + (shown % per) * _groupWidth;
      final y = (shown ~/ per) * (_lineHeight + _lineGap) + _lineHeight - 3;
      for (var i = 0; i < 3; i++) {
        canvas.drawCircle(Offset(x + i * 4, y), 1.2, dot);
      }
    }
  }

  @override
  bool shouldRepaint(TallyMarksPainter old) =>
      old.count != count || old.color != color;
}

/// Each list as a ring: who did how many of the marks, next to a fair
/// (equal) share, and how the period before ended.
Future<void> showTallyShares(
  BuildContext context, {
  required List<Tally> tallies,
  required CleaningNames names,
  required List<String> memberIds,
  required String today,
}) {
  final l = AppLocalizations.of(context);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: ContentWidth.phone),
    builder: (context) {
      final theme = Theme.of(context);
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.tallyShares, style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              l.tallySharesFair,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
            for (final (i, t) in tallies.indexed) ...[
              if (i > 0)
                const Divider(height: 40)
              else
                const SizedBox(height: 20),
              _TallyShare(
                tally: t,
                names: names,
                memberIds: memberIds,
                today: today,
              ),
            ],
          ],
        ),
      );
    },
  );
}

class _TallyShare extends StatelessWidget {
  const _TallyShare({
    required this.tally,
    required this.names,
    required this.memberIds,
    required this.today,
  });

  final Tally tally;
  final CleaningNames names;
  final List<String> memberIds;
  final String today;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final counts = {for (final c in tally.counts) c.memberId: c.count};
    // In join order, so the colours go round the ring the same way as on
    // the Putzplan history.
    final ids = _rowIds(memberIds, [tally])
      ..sort(
        (a, b) => memberSlot(
          names.currentIds,
          a,
        ).compareTo(memberSlot(names.currentIds, b)),
      );
    final total = counts.values.fold(0, (a, b) => a + b);
    final percent = NumberFormat.percentPattern(
      Localizations.localeOf(context).toLanguageTag(),
    );
    String pct(num part) => percent.format(total == 0 ? 0 : part / total);
    final fair = memberIds.isEmpty ? 0 : total / memberIds.length;
    Color color(String id) =>
        memberColor(context, memberSlot(names.currentIds, id));
    final week = tally.period == TallyPeriod.week;
    final previous = [...tally.previousCounts]
      ..sort((a, b) => b.count.compareTo(a.count));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(tally.name, style: theme.textTheme.titleMedium),
        Text(
          tallySpan(context, today, tally),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.outline,
          ),
        ),
        const SizedBox(height: 12),
        ShareDonut(
          dimension: 128,
          values: [for (final id in ids) (counts[id] ?? 0).toDouble()],
          colors: [for (final id in ids) color(id)],
          center: Text(l.tallyMarks(total), style: theme.textTheme.titleSmall),
        ),
        const SizedBox(height: 12),
        for (final id in ids)
          ShareLegendRow(
            color: color(id),
            label: names.labelled(id),
            detail: Text(l.tallyMarks(counts[id] ?? 0)),
            share: l.cleaningHistoryShare(
              pct(counts[id] ?? 0),
              pct(memberIds.contains(id) ? fair : 0),
            ),
          ),
        if (previous.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              (tally.rolling
                  ? l.tallyBefore
                  : week
                  ? l.tallyLastWeek
                  : l.tallyLastMonth)(
                previous
                    .map((c) => '${names.of(c.memberId)} ${c.count}')
                    .join(', '),
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ),
      ],
    );
  }
}

/// Adds a tally list, or edits or deletes [tally].
Future<void> showTallySheet(BuildContext context, {Tally? tally}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: ContentWidth.phone),
      builder: (_) => TallySheet(tally: tally),
    );

class TallySheet extends ConsumerStatefulWidget {
  const TallySheet({super.key, this.tally});

  final Tally? tally;

  @override
  ConsumerState<TallySheet> createState() => _TallySheetState();
}

class _TallySheetState extends ConsumerState<TallySheet> {
  late final _name = TextEditingController(text: widget.tally?.name);
  late TallyPeriod _period = widget.tally?.period == TallyPeriod.month
      ? TallyPeriod.month
      : TallyPeriod.week;
  late bool _rolling = widget.tally?.rolling ?? true;
  bool _tried = false;
  bool _busy = false;
  Object? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _tried = true);
    if (_name.text.trim().isEmpty) return;
    await _run(
      () => ref
          .read(cleaningRepositoryProvider)
          .saveTally(
            widget.tally,
            TallyRequest(
              name: _name.text.trim(),
              period: _period,
              rolling: _rolling,
            ),
          ),
    );
  }

  Future<void> _delete() async {
    final tally = widget.tally!;
    final l = AppLocalizations.of(context);
    final ok = await confirm(
      context,
      title: l.tallyDeleteTitle(tally.name),
      body: l.tallyDeleteBody,
      action: l.delete,
      destructive: true,
    );
    if (!ok || !mounted) return;
    await _run(() => ref.read(cleaningRepositoryProvider).deleteTally(tally));
  }

  Future<void> _reset() async {
    final tally = widget.tally!;
    final l = AppLocalizations.of(context);
    final ok = await confirm(
      context,
      title: l.tallyResetTitle(tally.name),
      body: l.tallyResetBody,
      action: l.tallyReset,
    );
    if (!ok || !mounted) return;
    await _run(() => ref.read(cleaningRepositoryProvider).resetTally(tally));
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      if (mounted) Navigator.pop(context);
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final error = _error;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.tally == null ? l.tallyNew : l.tallyEdit,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              l.tallyHelp,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              autofocus: widget.tally == null,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                labelText: l.tallyName,
                hintText: l.tallyNameHint,
                errorText: _tried && _name.text.trim().isEmpty
                    ? l.tallyNameMissing
                    : null,
              ),
            ),
            const SizedBox(height: 8),
            Text(l.tallyPeriodLabel, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<TallyPeriod>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: TallyPeriod.week,
                  label: Text(l.tallyPeriodWeek),
                ),
                ButtonSegment(
                  value: TallyPeriod.month,
                  label: Text(l.tallyPeriodMonth),
                ),
              ],
              selected: {_period},
              onSelectionChanged: (s) => setState(() => _period = s.first),
            ),
            const SizedBox(height: 4),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.tallyRolling),
              subtitle: Text(switch ((_period, _rolling)) {
                (TallyPeriod.week, true) => l.tallyRollingHintWeek,
                (TallyPeriod.week, false) => l.tallyCalendarHintWeek,
                (_, true) => l.tallyRollingHintMonth,
                (_, false) => l.tallyCalendarHintMonth,
              }),
              value: _rolling,
              onChanged: (v) => setState(() => _rolling = v),
            ),
            if (widget.tally != null) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _busy ? null : _reset,
                icon: const Icon(Icons.restart_alt),
                label: Text(l.tallyReset),
              ),
            ],
            if (error != null) ...[
              const SizedBox(height: 12),
              Text(
                errorText(l, error),
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                if (widget.tally != null)
                  TextButton(
                    onPressed: _busy ? null : _delete,
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                    ),
                    child: Text(l.delete),
                  ),
                const Spacer(),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(112, 48),
                  ),
                  onPressed: _busy ? null : _save,
                  child: Text(l.save),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
