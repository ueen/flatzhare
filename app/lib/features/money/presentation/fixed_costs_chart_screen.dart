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

/// How someone's part of a cost came about, shown under it. Null: nothing
/// to explain (the flat splits everything equally, or the buffer).
enum PartBasis {
  /// The cost is marked "split equally", or nobody is listed in the split.
  equally,

  /// By room size: [ChartPart.common] for the common space, the rest for
  /// the room.
  rooms,

  /// By the percentages the flat agreed on.
  percent,

  /// By net income.
  income,

  /// A share set by hand in a room-size split.
  byHand,
}

/// One cost in someone's bar. [cents] is 0 when they don't share it; the
/// part keeps its place so the same cost has the same tone in every bar.
/// [common] is the part of [cents] shared equally as common space (room-size
/// split only).
typedef ChartPart = ({String label, int cents, int common, PartBasis? basis});

/// One person's month: [parts] add up to [total]. [poolPct] is their share,
/// in percent, of the costs the flat's split divides.
typedef ChartRow = ({
  String memberId,
  int total,
  List<ChartPart> parts,
  num? roomM2,
  double? poolPct,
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
  final mode = split.split.mode;
  final plan = fixedCostPlan(costs, split.split, split.bufferCents, current);
  final pool = splitPoolCents(costs);
  final area = areaParts(pool, split.split, current);
  final listed = {
    for (final m in split.split.members)
      if (current.contains(m.memberId)) m.memberId: m,
  };
  final withBuffer = plan.totals.any((t) => t.bufferCents > 0);

  /// How [memberId]'s part of the costs the split divides came about.
  PartBasis? poolBasis(String memberId) {
    if (mode == CostSplitMode.equal) return null;
    if (listed.isEmpty) return PartBasis.equally;
    final m = listed[memberId];
    if (m == null) return null;
    return switch (mode) {
      CostSplitMode.area when m.amountCents != null || m.percent != null =>
        PartBasis.byHand,
      CostSplitMode.area => PartBasis.rooms,
      CostSplitMode.percent => PartBasis.percent,
      CostSplitMode.income => PartBasis.income,
      _ => null,
    };
  }

  final rows = <ChartRow>[];
  for (final t in plan.totals) {
    if (t.totalCents <= 0) continue;
    final id = t.memberId;
    final pooled = {
      for (final c in costs)
        if (!c.splitEqually) c.id: plan.shares[c.id]?[id] ?? 0,
    };
    // Their common-space part, spread over the costs like their share.
    final common = switch (area[id]) {
      final a? => weightedShares(a.common, pooled),
      null => const <String, int>{},
    };
    final basis = poolBasis(id);
    final pooledSum = pooled.values.fold(0, (a, b) => a + b);
    rows.add((
      memberId: id,
      total: t.totalCents,
      parts: [
        for (final c in costs)
          (
            label: c.title,
            cents: plan.shares[c.id]?[id] ?? 0,
            common: common[c.id] ?? 0,
            basis: c.splitEqually
                ? (mode == CostSplitMode.equal ? null : PartBasis.equally)
                : basis,
          ),
        if (withBuffer)
          (
            label: l.fixedChartBuffer,
            cents: t.bufferCents,
            common: 0,
            basis: null,
          ),
      ],
      roomM2: listed[id]?.roomM2,
      poolPct: pool > 0 ? 100 * pooledSum / pool : null,
    ));
  }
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
        roomM2: r.roomM2,
        poolPct: r.poolPct,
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
    final drawn = [
      for (final (i, p) in row.parts.indexed)
        if (p.cents > 0) (i, p),
    ];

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
                        for (final (n, (i, p)) in drawn.indexed)
                          Expanded(
                            flex: p.cents,
                            child: Tooltip(
                              message: l.fixedChartSegment(
                                p.label,
                                amountText(context, p.cents),
                              ),
                              triggerMode: TooltipTriggerMode.tap,
                              child: Padding(
                                // A 2px gap of card surface between costs.
                                padding: EdgeInsetsDirectional.only(
                                  end: n == drawn.length - 1 ? 0 : 2,
                                ),
                                child: _Segment(
                                  part: p,
                                  color: tone(i),
                                  gap: surface,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            for (final (i, p) in drawn)
              _LegendEntry(
                part: p,
                color: tone(i),
                gap: surface,
                roomM2: row.roomM2,
                poolPct: row.poolPct,
              ),
          ],
        ),
      ),
    );
  }
}

/// Whether [part] is divided by the flat's own split (room size, percent,
/// income or set by hand) rather than equally: that part is striped.
bool _byOwnSplit(ChartPart part) => switch (part.basis) {
  PartBasis.rooms ||
  PartBasis.percent ||
  PartBasis.income ||
  PartBasis.byHand => true,
  PartBasis.equally || null => false,
};

/// One cost in the bar: what's split equally solid (also the common space
/// of a room-size split), what the flat's own split divides striped.
class _Segment extends StatelessWidget {
  const _Segment({required this.part, required this.color, required this.gap});

  final ChartPart part;
  final Color color;
  final Color gap;

  @override
  Widget build(BuildContext context) {
    // A ColoredBox without a child takes no height, so it gets one.
    final solid = ColoredBox(color: color, child: const SizedBox.expand());
    if (!_byOwnSplit(part)) return solid;
    final own = part.cents - part.common;
    final hatched = SizedBox.expand(
      child: CustomPaint(painter: _HatchPainter(color, gap)),
    );
    if (part.common <= 0) return hatched;
    if (own <= 0) return solid;
    return Row(
      children: [
        Expanded(flex: part.common, child: solid),
        Expanded(flex: own, child: hatched),
      ],
    );
  }
}

/// A cost under the bar: swatch, name and amount, and below it how the
/// amount came about (when the flat doesn't split everything equally).
class _LegendEntry extends StatelessWidget {
  const _LegendEntry({
    required this.part,
    required this.color,
    required this.gap,
    required this.roomM2,
    required this.poolPct,
  });

  final ChartPart part;
  final Color color;
  final Color gap;
  final num? roomM2;
  final double? poolPct;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final pct = _pct(context, poolPct);
    final room = part.cents - part.common;

    final Widget? note = switch (part.basis) {
      null => null,
      PartBasis.equally => Text(l.fixedCostSplitEquallyTag, style: muted),
      PartBasis.byHand => Text(l.splitSetByHand, style: muted),
      PartBasis.percent => Text(l.fixedChartPercent(pct), style: muted),
      PartBasis.income => Text(l.fixedChartIncome(pct), style: muted),
      PartBasis.rooms => Wrap(
        spacing: 12,
        runSpacing: 4,
        children: [
          if (part.common > 0)
            _Keyed(
              swatch: _Swatch(color: color, gap: gap),
              text: l.fixedChartCommonPart(amountText(context, part.common)),
              style: muted,
            ),
          if (room > 0)
            _Keyed(
              swatch: _Swatch(color: color, gap: gap, hatched: true),
              text: l.fixedChartRoomPart(
                amountText(context, room),
                _m2(context, roomM2),
              ),
              style: muted,
            ),
        ],
      ),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Striped when all of it comes from the flat's own split.
              _Swatch(
                color: color,
                gap: gap,
                hatched: _byOwnSplit(part) && part.common <= 0,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(part.label, style: theme.textTheme.bodyMedium),
              ),
              Text(
                amountText(context, part.cents),
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
          if (note != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 18, top: 2),
              child: note,
            ),
        ],
      ),
    );
  }
}

/// A small swatch and its text, kept together when the line wraps.
class _Keyed extends StatelessWidget {
  const _Keyed({required this.swatch, required this.text, this.style});

  final Widget swatch;
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      swatch,
      const SizedBox(width: 6),
      Flexible(child: Text(text, style: style)),
    ],
  );
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color, required this.gap, this.hatched = false});

  final Color color;
  final Color gap;
  final bool hatched;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(2),
    child: SizedBox(
      width: 10,
      height: 10,
      child: hatched
          ? CustomPaint(painter: _HatchPainter(color, gap))
          : ColoredBox(color: color),
    ),
  );
}

/// [color] with thin diagonal stripes of [gap]: the part the flat's own
/// split divides (room size, percent, income, set by hand).
class _HatchPainter extends CustomPainter {
  _HatchPainter(this.color, this.gap);

  final Color color;
  final Color gap;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas
      ..save()
      ..clipRect(rect)
      ..drawRect(rect, Paint()..color = color);
    final stripe = Paint()
      ..color = gap
      ..strokeWidth = 1.5;
    for (var x = -size.height; x < size.width; x += 5) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        stripe,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HatchPainter old) => old.color != color || old.gap != gap;
}

/// A share in percent, at most one decimal (`37.5`, `40`).
String _pct(BuildContext context, double? pct) =>
    NumberFormat.decimalPatternDigits(
      locale: Localizations.localeOf(context).toString(),
      decimalDigits: 1,
    ).format(pct ?? 0).replaceFirst(RegExp(r'[.,]0$'), '');

String _m2(BuildContext context, num? m2) => NumberFormat.decimalPatternDigits(
  locale: Localizations.localeOf(context).toString(),
  decimalDigits: 1,
).format(m2 ?? 0).replaceFirst(RegExp(r'[.,]0$'), '');
