import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/ui/errors.dart';
import '../../../core/widgets/content_width.dart';
import '../../../l10n/app_localizations.dart';
import '../data/cleaning_repository.dart';
import 'cleaning_format.dart';

/// One tally list (Strichliste): a stroke per person each time they do it,
/// counted over the last 7 days or 4 weeks (rolling), or per calendar week or
/// month.
class TallyCard extends StatelessWidget {
  const TallyCard({
    super.key,
    required this.tally,
    required this.names,
    required this.today,
    required this.memberIds,
    required this.busy,
    required this.onMark,
    required this.onUnmark,
    required this.onEdit,
  });

  final Tally tally;
  final CleaningNames names;
  final String today;

  /// Current members, me first: everyone gets a row, also with 0.
  final List<String> memberIds;

  /// Keys `tallyId:memberId` with a request in flight.
  final Set<String> busy;
  final ValueChanged<String> onMark;
  final ValueChanged<String> onUnmark;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final counts = {for (final c in tally.counts) c.memberId: c.count};
    final ids = [
      ...memberIds,
      for (final c in tally.counts)
        if (!memberIds.contains(c.memberId) && c.count > 0) c.memberId,
    ];
    final top = counts.values.fold(0, math.max);
    final week = tally.period == TallyPeriod.week;
    final start = dateShort(context, today, tally.periodStart);
    final String span;
    if (tally.resetOn != null && tally.resetOn == tally.periodStart) {
      span = l.tallySinceReset(start);
    } else if (tally.rolling) {
      span = week ? l.tallyRollingWeek(start) : l.tallyRollingMonth(start);
    } else {
      span = week
          ? l.tallyThisWeek(start, dateShort(context, today, tally.periodEnd))
          : l.tallyThisMonth(dateShort(context, today, tally.periodEnd));
    }
    final previous = [...tally.previousCounts]
      ..sort((a, b) => b.count.compareTo(a.count));

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tally.name, style: theme.textTheme.titleMedium),
                        Text(
                          span,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l.edit,
                    icon: const Icon(Icons.more_horiz),
                    onPressed: onEdit,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            for (final (i, id) in ids.indexed) ...[
              if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
              _TallyRow(
                name: names.labelled(id),
                count: counts[id] ?? 0,
                leading: top > 0 && counts[id] == top,
                busy: busy.contains('${tally.id}:$id'),
                onAdd: () => onMark(id),
                onRemove: () => onUnmark(id),
                addLabel: l.tallyAddFor(names.of(id)),
                removeTooltip: l.tallyRemoveFor(names.of(id)),
              ),
            ],
            if (previous.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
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
        ),
      ),
    );
  }
}

/// One person: tap the row for one more, the minus takes the last one back.
class _TallyRow extends StatelessWidget {
  const _TallyRow({
    required this.name,
    required this.count,
    required this.leading,
    required this.busy,
    required this.onAdd,
    required this.onRemove,
    required this.addLabel,
    required this.removeTooltip,
  });

  final String name;
  final int count;
  final bool leading;
  final bool busy;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final String addLabel;
  final String removeTooltip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: addLabel,
      value: '$count',
      child: InkWell(
        onTap: busy ? null : onAdd,
        child: Padding(
          padding: const EdgeInsets.only(left: 16, right: 4),
          child: SizedBox(
            height: 52,
            child: Row(
              children: [
                SizedBox(
                  width: 112,
                  child: Text(
                    name,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: leading ? FontWeight.w600 : null,
                    ),
                  ),
                ),
                Expanded(
                  child: ExcludeSemantics(
                    child: SizedBox(
                      height: 22,
                      child: CustomPaint(
                        painter: TallyMarksPainter(
                          count: count,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 32,
                  child: ExcludeSemantics(
                    child: Text(
                      '$count',
                      textAlign: TextAlign.end,
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: removeTooltip,
                  icon: const Icon(Icons.remove_circle_outline),
                  color: theme.colorScheme.outline,
                  onPressed: count == 0 || busy ? null : onRemove,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Classic tally marks: four strokes and a fifth across. When they don't fit,
/// the row ends with "…" and the number next to it says the rest.
class TallyMarksPainter extends CustomPainter {
  TallyMarksPainter({required this.count, required this.color});

  final int count;
  final Color color;

  static const _stroke = 5.0;
  static const _groupGap = 9.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    const groupWidth = 4 * _stroke + _groupGap;
    final fit = math.max(0, ((size.width - 12) / groupWidth).floor());
    final groups = (count / 5).ceil();
    final shown = math.min(groups, fit);
    final top = size.height * 0.15;
    final bottom = size.height * 0.85;
    var x = 2.0;
    for (var g = 0; g < shown; g++) {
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
      x += groupWidth;
    }
    if (groups > shown) {
      final dot = Paint()..color = color;
      for (var i = 0; i < 3; i++) {
        canvas.drawCircle(Offset(x + i * 4, bottom - 1), 1.2, dot);
      }
    }
  }

  @override
  bool shouldRepaint(TallyMarksPainter old) =>
      old.count != count || old.color != color;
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
