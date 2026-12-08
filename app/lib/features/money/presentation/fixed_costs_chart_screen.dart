import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/ui/member_colors.dart';
import '../../../core/widgets/content_width.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import '../data/money_repository.dart';
import '../domain/cost_split.dart';
import 'money_format.dart';

/// How each person's monthly fixed costs add up: one bar per person in their
/// colour, one segment per cost (same order in every bar) and the buffer last,
/// each labelled with its amount underneath.
class FixedCostsChartScreen extends ConsumerWidget {
  const FixedCostsChartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final meId = ref.watch(sessionControllerProvider).value?.meId ?? '';
    final overview = ref.watch(moneyOverviewProvider).value;
    final rows = overview == null
        ? const <ChartRow>[]
        : fixedChartRows(overview, meId, l);
    final names = MoneyNames(l, meId, overview?.people ?? const []);
    final widest = rows.fold(0, (m, r) => r.total > m ? r.total : m);
    final segmentCount = rows.isEmpty ? 0 : rows.first.parts.length;

    return Scaffold(
      appBar: AppBar(title: Text(l.fixedChartTitle)),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
              child: Text(
                l.fixedChartIntro,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            for (final row in rows)
              _PersonCard(
                row: row,
                names: names,
                slot: memberSlot(names.currentIds, row.memberId),
                widest: widest,
                segmentCount: segmentCount,
              ),
          ],
        ),
      ),
    );
  }
}

/// One cost in someone's bar. [cents] is 0 when they don't share it; the
/// part keeps its place so the same cost has the same tone in every bar.
typedef ChartPart = ({String label, int cents});

/// One person's month: [parts] add up to [total].
typedef ChartRow = ({
  String memberId,
  int total,
  List<ChartPart> parts,
  AreaPart? area,
  num? roomM2,
});

/// The rows of the chart, me first and then by name, for everyone who pays
/// something. Uses the same plan the server computes (`fixedCostPlan`).
List<ChartRow> fixedChartRows(
  MoneyOverview overview,
  String meId,
  AppLocalizations l,
) {
  final names = MoneyNames(l, meId, overview.people);
  final current = names.currentIds;
  final costs = overview.fixedCosts.where((c) => c.active).toList();
  final split = overview.fixedSplit;
  final plan = fixedCostPlan(costs, split.split, split.bufferCents, current);
  final area = areaParts(splitPoolCents(costs), split.split, current);
  final withBuffer = plan.totals.any((t) => t.bufferCents > 0);
  final rows = <ChartRow>[
    for (final t in plan.totals)
      if (t.totalCents > 0)
        (
          memberId: t.memberId,
          total: t.totalCents,
          parts: [
            for (final c in costs)
              (label: c.title, cents: plan.shares[c.id]?[t.memberId] ?? 0),
            if (withBuffer) (label: l.fixedChartBuffer, cents: t.bufferCents),
          ],
          area: area[t.memberId],
          roomM2: split.split.members
              .where((m) => m.memberId == t.memberId)
              .firstOrNull
              ?.roomM2,
        ),
  ];
  // Drop costs nobody pays anything for (e.g. 0.00), keeping the order.
  final used = [
    for (var i = 0; i < (rows.firstOrNull?.parts.length ?? 0); i++)
      rows.any((r) => r.parts[i].cents > 0),
  ];
  return [
    for (final r in rows)
      (
        memberId: r.memberId,
        total: r.total,
        parts: [
          for (final (i, p) in r.parts.indexed)
            if (used[i]) p,
        ],
        area: r.area,
        roomM2: r.roomM2,
      ),
  ]..sort((a, b) {
    if (a.memberId == meId) return -1;
    if (b.memberId == meId) return 1;
    return names.of(a.memberId).compareTo(names.of(b.memberId));
  });
}

class _PersonCard extends StatelessWidget {
  const _PersonCard({
    required this.row,
    required this.names,
    required this.slot,
    required this.widest,
    required this.segmentCount,
  });

  final ChartRow row;
  final MoneyNames names;
  final int slot;
  final int widest;
  final int segmentCount;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final color = memberColor(context, slot);
    final surface =
        theme.cardTheme.color ?? theme.colorScheme.surfaceContainerLow;
    // The first cost in full colour, the later ones lighter (darker in dark
    // mode), so neighbouring segments stand apart; the labels name them.
    Color tone(int i) => segmentCount <= 1
        ? color
        : Color.lerp(color, surface, 0.55 * i / (segmentCount - 1))!;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final area = row.area;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                MemberAvatar(
                  name: names.of(row.memberId),
                  slot: slot,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    names.labelled(row.memberId),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Text(
                  amountText(context, row.total),
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            ExcludeSemantics(
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: widest > 0 ? row.total / widest : 0,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: SizedBox(
                    height: 20,
                    child: Row(
                      children: [
                        for (final (i, p) in row.parts.indexed)
                          if (p.cents > 0)
                            Expanded(
                              flex: p.cents,
                              child: Tooltip(
                                message: l.fixedChartSegment(
                                  p.label,
                                  amountText(context, p.cents),
                                ),
                                triggerMode: TooltipTriggerMode.tap,
                                child: Container(
                                  // A 2px gap of card surface between segments.
                                  margin: EdgeInsetsDirectional.only(
                                    end: _isLast(i) ? 0 : 2,
                                  ),
                                  color: tone(i),
                                ),
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                for (final (i, p) in row.parts.indexed)
                  if (p.cents > 0)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: tone(i),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${p.label} ${amountText(context, p.cents)}',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
              ],
            ),
            if (area != null && area.room + area.common > 0) ...[
              const SizedBox(height: 8),
              Text(
                l.fixedChartAreaParts(
                  amountText(context, area.room),
                  _m2(context, row.roomM2),
                  amountText(context, area.common),
                ),
                style: muted,
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Whether no later segment of this row is drawn.
  bool _isLast(int i) => row.parts.skip(i + 1).every((p) => p.cents <= 0);
}

String _m2(BuildContext context, num? m2) => NumberFormat.decimalPatternDigits(
  locale: Localizations.localeOf(context).toString(),
  decimalDigits: 1,
).format(m2 ?? 0).replaceFirst(RegExp(r'[.,]0$'), '');
