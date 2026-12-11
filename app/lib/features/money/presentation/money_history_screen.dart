import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/widgets/content_width.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import '../data/money_repository.dart';
import 'money_format.dart';

/// Who changed what: every money change is logged, because this is about
/// money between flatmates. Newest first.
class MoneyHistoryScreen extends ConsumerWidget {
  const MoneyHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final flat = ref.watch(sessionControllerProvider).value;
    final overview = ref.watch(moneyOverviewProvider).value;
    final events = overview?.activity ?? const <MoneyEvent>[];
    final names = MoneyNames(l, flat?.meId ?? '', overview?.people ?? const []);
    final when = DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).add_Hm();

    return Scaffold(
      appBar: AppBar(title: Text(l.moneyHistoryTitle)),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final side = math.max(
            0.0,
            (constraints.maxWidth - ContentWidth.phone) / 2,
          );
          if (events.isEmpty) {
            return Center(child: Text(l.moneyHistoryEmpty));
          }
          return ListView.builder(
            padding: EdgeInsets.fromLTRB(side, 8, side, 32),
            itemCount: events.length,
            itemBuilder: (context, i) {
              final e = events[i];
              return ListTile(
                leading: Icon(_icon(e.action)),
                title: Text(eventText(context, l, names, flat?.meId, e)),
                subtitle: Text(when.format(e.at.toLocal())),
              );
            },
          );
        },
      ),
    );
  }

  static IconData _icon(MoneyAction action) => switch (action) {
    MoneyAction.expenseCreated => Icons.add_circle_outline,
    MoneyAction.expenseUpdated ||
    MoneyAction.fixedCostUpdated ||
    MoneyAction.fixedSplitUpdated => Icons.edit_outlined,
    MoneyAction.expenseDeleted ||
    MoneyAction.fixedCostDeleted ||
    MoneyAction.settlementDeleted => Icons.delete_outline,
    MoneyAction.expenseBooked ||
    MoneyAction.fixedCostCreated => Icons.event_repeat_outlined,
    MoneyAction.settlementCreated => Icons.payments_outlined,
    MoneyAction.$unknown => Icons.info_outline,
  };
}

/// One history line, e.g. `Anna added "Groceries" (42.10)`.
@visibleForTesting
String eventText(
  BuildContext context,
  AppLocalizations l,
  MoneyNames names,
  String? meId,
  MoneyEvent e,
) {
  final who = e.by == null ? l.historyServer : names.of(e.by);
  final title = e.title ?? '';
  String amount(int? cents) => cents == null ? '' : amountText(context, cents);
  final now = amount(e.amountCents);
  return switch (e.action) {
    MoneyAction.expenseCreated => l.historyExpenseCreated(who, title, now),
    MoneyAction.expenseUpdated
        when e.previousAmountCents != null &&
            e.previousAmountCents != e.amountCents =>
      l.historyExpenseAmountChanged(
        who,
        title,
        amount(e.previousAmountCents),
        now,
      ),
    MoneyAction.expenseUpdated => l.historyExpenseUpdated(who, title),
    MoneyAction.expenseDeleted => l.historyExpenseDeleted(who, title, now),
    MoneyAction.expenseBooked => l.historyExpenseBooked(title, now),
    MoneyAction.fixedCostCreated => l.historyFixedCostCreated(who, title, now),
    MoneyAction.fixedCostUpdated => l.historyFixedCostUpdated(who, title),
    MoneyAction.fixedCostDeleted => l.historyFixedCostDeleted(who, title),
    MoneyAction.fixedSplitUpdated => l.historyFixedSplitUpdated(who),
    MoneyAction.settlementCreated => l.historySettlementCreated(
      who,
      names.of(e.fromId),
      names.of(e.toId),
      now,
    ),
    MoneyAction.settlementDeleted => l.historySettlementDeleted(
      who,
      names.of(e.fromId),
      names.of(e.toId),
      now,
    ),
    MoneyAction.$unknown => l.historyUnknown(who),
  };
}
