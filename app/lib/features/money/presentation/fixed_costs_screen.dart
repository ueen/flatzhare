import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/router/app_router.dart';
import '../../../core/ui/member_colors.dart';
import '../../../core/widgets/content_width.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import '../../flat/presentation/add_flatmate_link.dart';
import '../../sync/application/sync_controller.dart';
import '../data/money_repository.dart';
import '../domain/cost_split.dart';
import 'cost_split_editor.dart';
import 'fixed_cost_sheet.dart';
import 'fixed_split_sheet.dart';
import 'money_format.dart';

/// Rent, internet, electricity …: kept apart from the balances. A header says
/// how the flat splits them, then the costs, then their total per month,
/// split up again into what everyone pays and to whom.
class FixedCostsScreen extends ConsumerWidget {
  const FixedCostsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final flat = ref.watch(sessionControllerProvider).value;
    final overview = ref.watch(moneyOverviewProvider).value;
    final meId = flat?.meId ?? '';
    final costs = overview?.fixedCosts ?? const <FixedCost>[];
    final totals = overview?.fixedTotals ?? const <FixedTotal>[];
    final names = MoneyNames(l, meId, overview?.people ?? const []);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final together = costs
        .where((c) => c.active)
        .fold(0, (sum, c) => sum + monthlyCents(c.amountCents, c.interval));

    Widget header(String text, [String? trailing]) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          if (trailing != null) Text(trailing, style: muted),
        ],
      ),
    );

    // Mine first, then by name.
    final sortedTotals = [...totals]
      ..sort((a, b) {
        if (a.memberId == meId) return -1;
        if (b.memberId == meId) return 1;
        return names.of(a.memberId).compareTo(names.of(b.memberId));
      });

    return Scaffold(
      appBar: AppBar(
        title: Text(l.fixedCostsTitle),
        actions: [
          if (totals.any((t) => t.totalCents > 0))
            IconButton(
              tooltip: l.fixedChartTitle,
              icon: const Icon(Icons.stacked_bar_chart),
              onPressed: () => context.push(Routes.fixedCostsChart),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: l.fixedCostNew,
        onPressed: () => showFixedCostSheet(context),
        child: const Icon(Icons.add),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final side = math.max(
            0.0,
            (constraints.maxWidth - ContentWidth.phone) / 2,
          );
          return ListView(
            padding: EdgeInsets.fromLTRB(side, 8, side, 96),
            children: [
              if (overview != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Card(
                    margin: EdgeInsets.zero,
                    child: ListTile(
                      leading: const Icon(Icons.pie_chart_outline),
                      title: Text(l.splitTitle),
                      subtitle: Text(
                        _splitSummary(context, overview.fixedSplit),
                      ),
                      trailing: const Icon(Icons.edit_outlined),
                      onTap: () => showFixedSplitSheet(context),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Text(l.fixedCostsIntro, style: muted),
              ),
              header(l.fixedCostsCosts),
              if (costs.isEmpty)
                ListTile(
                  leading: const Icon(Icons.event_repeat_outlined),
                  title: Text(l.fixedCostsNone),
                  subtitle: Text(l.fixedCostsNoneHint),
                ),
              for (final c in costs)
                Opacity(
                  opacity: c.active ? 1 : 0.55,
                  child: ListTile(
                    leading: Icon(
                      _costIcon(c, overview?.fixedSplit.split.mode),
                    ),
                    title: Text(c.title),
                    subtitle: Text(
                      [
                        intervalText(l, c.interval),
                        // Apps before 0.9.0 got '' for nobody.
                        if (c.paidBy case final by? when by.isNotEmpty)
                          l.expensePaidByName(names.of(by)),
                        if (c.splitEqually) l.fixedCostSplitEquallyTag,
                        if (!c.active) l.fixedCostPaused,
                      ].join(', '),
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          amountText(context, c.amountCents),
                          style: theme.textTheme.bodyLarge,
                        ),
                        if (c.interval != FixedCostInterval.monthly)
                          Text(
                            l.fixedCostsPerMonth(
                              amountText(context, c.monthlyCents),
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                    onTap: () => showFixedCostSheet(context, cost: c),
                  ),
                ),
              // All costs add up to the month, which then splits up into
              // what everyone pays. Its amount lines up with theirs.
              if (costs.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Divider(height: 1),
                ),
                Padding(
                  key: const ValueKey('fixed-costs-total'),
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.fixedCostsMonthTotal,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      Text(
                        amountText(context, together),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (sortedTotals.any((t) => t.totalCents > 0)) ...[
                for (final t in sortedTotals)
                  _TotalTile(total: t, totals: totals, names: names),
                // A new flatmate shares the fixed costs right away.
                AddFlatmateLink(
                  onAdded: () => ref.read(syncControllerProvider).syncAll(),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  /// The icon of a cost in the list says how it's split: equal columns when it's
  /// split equally (its own switch, or the flat-wide split is equal), the
  /// split header's pie when it follows the flat-wide split, and a pause sign
  /// while it's paused.
  IconData _costIcon(FixedCost cost, CostSplitMode? mode) {
    if (!cost.active) return Icons.pause_circle_outline;
    if (cost.splitEqually || mode == null || mode == CostSplitMode.equal) {
      return Icons.view_week_outlined;
    }
    return Icons.pie_chart_outline;
  }

  String _splitSummary(BuildContext context, FixedSplit fixed) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final split = fixed.split;
    final parts = [splitModeText(l, split.mode)];
    if (split.mode == CostSplitMode.area) {
      if (split.totalAreaM2 case final area? when area > 0) {
        parts.add(
          l.splitSummaryFlatArea(
            NumberFormat.decimalPatternDigits(
              locale: locale,
              decimalDigits: 1,
            ).format(area).replaceFirst(RegExp(r'[.,]0$'), ''),
          ),
        );
      } else {
        parts.add(l.splitSummaryCommonPct('${split.equalSharePct}'));
      }
    }
    if (fixed.bufferCents > 0) {
      parts.add(l.fixedCostBufferEach(amountText(context, fixed.bufferCents)));
    }
    return parts.join(', ');
  }
}

/// One person's month: the total, whom they pay, what they get from others.
class _TotalTile extends StatelessWidget {
  const _TotalTile({
    required this.total,
    required this.totals,
    required this.names,
  });

  final FixedTotal total;
  final List<FixedTotal> totals;
  final MoneyNames names;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final id = total.memberId;
    final gets = totals
        .expand((t) => t.payTo)
        .where((p) => p.memberId == id)
        .fold(0, (sum, p) => sum + p.amountCents);
    final lines = [
      for (final p in total.payTo)
        l.fixedTotalPayTo(
          amountText(context, p.amountCents),
          names.of(p.memberId),
        ),
      if (gets > 0) l.fixedTotalGets(amountText(context, gets)),
      if (total.bufferCents > 0)
        l.fixedTotalBuffer(amountText(context, total.bufferCents)),
    ];
    return ListTile(
      leading: MemberAvatar(
        name: names.of(id),
        slot: memberSlot(names.currentIds, id),
        size: 32,
      ),
      title: Text(names.labelled(id)),
      subtitle: lines.isEmpty ? null : Text(lines.join('\n')),
      isThreeLine: lines.length > 1,
      trailing: Text(
        amountText(context, total.totalCents),
        style: theme.textTheme.bodyLarge,
      ),
    );
  }
}
