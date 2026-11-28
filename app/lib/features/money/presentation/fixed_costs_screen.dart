import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/generated/export.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import '../data/money_repository.dart';
import 'fixed_cost_sheet.dart';
import 'money_format.dart';

/// Rent, internet, electricity …: booked as an expense every period by the
/// server, shared by everyone (also while away) unless set otherwise.
class FixedCostsScreen extends ConsumerWidget {
  const FixedCostsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final flat = ref.watch(sessionControllerProvider).value;
    final overview = ref.watch(moneyOverviewProvider).value;
    final costs = overview?.fixedCosts ?? const <FixedCost>[];
    final names = MoneyNames(l, flat?.meId ?? '', overview?.people ?? const []);

    return Scaffold(
      appBar: AppBar(title: Text(l.fixedCostsTitle)),
      floatingActionButton: FloatingActionButton(
        tooltip: l.fixedCostNew,
        onPressed: () => showFixedCostSheet(context),
        child: const Icon(Icons.add),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final side = math.max(0.0, (constraints.maxWidth - 560) / 2);
          return ListView(
            padding: EdgeInsets.fromLTRB(side, 8, side, 96),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Text(
                  l.fixedCostsIntro,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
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
                      c.active
                          ? Icons.event_repeat_outlined
                          : Icons.pause_circle_outline,
                    ),
                    title: Text(c.title),
                    subtitle: Text(
                      [
                        intervalText(l, c.interval),
                        l.expensePaidByName(
                          c.paidBy == flat?.meId
                              ? l.memberYou
                              : names.of(c.paidBy),
                        ),
                        if (c.active)
                          l.fixedCostNext(monthText(context, c.nextPeriod))
                        else
                          l.fixedCostPaused,
                      ].join(' · '),
                    ),
                    trailing: Text(
                      amountText(context, c.amountCents),
                      style: theme.textTheme.bodyLarge,
                    ),
                    onTap: () => showFixedCostSheet(context, cost: c),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
