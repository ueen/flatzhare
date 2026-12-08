import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/generated/export.dart';
import '../../../core/router/app_router.dart';
import '../../../core/ui/errors.dart';
import '../../../core/ui/member_colors.dart';
import '../../../core/ui/message_view.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import '../../sync/application/sync_controller.dart';
import '../data/money_repository.dart';
import 'expense_sheet.dart';
import 'money_format.dart';

/// Tab 3: who owes whom, the fewest transfers to settle up, and the list of
/// expenses and payments. Fixed costs sit on top, one tap away; the change
/// history is a small button by the balances.
class MoneyScreen extends ConsumerStatefulWidget {
  const MoneyScreen({super.key});

  @override
  ConsumerState<MoneyScreen> createState() => _MoneyScreenState();
}

class _MoneyScreenState extends ConsumerState<MoneyScreen> {
  /// Swiped away and waiting for the overview to catch up.
  final _dismissed = <String>{};

  /// Whether the settle-up transfers are shown.
  bool _settleOpen = false;

  MoneyRepository get _repo => ref.read(moneyRepositoryProvider);

  Future<void> _act(Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (e) {
      if (ApiException.from(e).kind == ApiErrorKind.unauthorized) {
        await ref.read(sessionControllerProvider.notifier).expire(e);
        return;
      }
      if (mounted) showError(context, e);
    }
  }

  Future<void> _refresh() =>
      _act(() => ref.read(syncControllerProvider).syncAll());

  Future<void> _settle(Transfer t, MoneyNames names) async {
    final l = AppLocalizations.of(context);
    final amount = amountText(context, t.amountCents);
    final ok = await confirm(
      context,
      title: l.settleConfirmTitle,
      body: l.settleConfirmBody(names.of(t.fromId), names.of(t.toId), amount),
      action: l.settleMarkPaid,
    );
    if (!ok || !mounted) return;
    await _act(() => _repo.settle(t));
  }

  /// Swiped away: gone from the list straight away, back if it fails.
  void _delete(String id, Future<void> Function() delete) {
    setState(() => _dismissed.add(id));
    _act(() async {
      try {
        await delete();
      } on Object {
        if (mounted) setState(() => _dismissed.remove(id));
        rethrow;
      }
    });
  }

  Future<bool> _confirmDeleteExpense(Expense e) {
    final l = AppLocalizations.of(context);
    return confirm(
      context,
      title: l.expenseDeleteTitle(e.title),
      body: l.expenseDeleteBody,
      action: l.delete,
      destructive: true,
    );
  }

  Future<bool> _confirmDeleteSettlement(Settlement s, MoneyNames names) {
    final l = AppLocalizations.of(context);
    return confirm(
      context,
      title: l.paymentDeleteTitle,
      body: l.paymentDeleteBody(
        names.of(s.fromId),
        names.of(s.toId),
        amountText(context, s.amountCents),
      ),
      action: l.delete,
      destructive: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final flat = ref.watch(sessionControllerProvider).value;
    final overview = ref.watch(moneyOverviewProvider);
    if (flat == null) return const SizedBox.shrink();

    final cached = overview.value;
    final Widget body;
    if (cached == null) {
      body = overview.hasError
          ? MessageView(
              icon: Icons.cloud_off_outlined,
              title: errorText(l, overview.error!),
            )
          // The first fetch runs with the sync; until then, a spinner.
          : const Center(child: CircularProgressIndicator());
    } else {
      body = _buildList(context, flat, cached);
    }

    return Scaffold(
      body: RefreshIndicator(onRefresh: _refresh, child: body),
      floatingActionButton: FloatingActionButton(
        // The tabs stay alive side by side; default hero tags would clash
        // whenever a route is pushed on top.
        heroTag: null,
        tooltip: l.expenseNew,
        onPressed: () => showExpenseSheet(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildList(BuildContext context, FlatState flat, MoneyOverview o) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final names = MoneyNames(l, flat.meId, o.people);
    final rows = _Row.merge(
      o.expenses.where((e) => !_dismissed.contains(e.id)),
      o.settlements.where((s) => !_dismissed.contains(s.id)),
    );
    final hasAny =
        rows.isNotEmpty || o.balances.any((b) => b.balanceCents != 0);

    Widget header(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );

    final myFixed =
        o.fixedTotals
            .where((t) => t.memberId == flat.meId)
            .firstOrNull
            ?.totalCents ??
        0;
    final fixedTogether = o.fixedCosts
        .where((c) => c.active)
        .fold(0, (sum, c) => sum + c.monthlyCents);

    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.max(0.0, (constraints.maxWidth - 560) / 2);
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(side, 0, side, 96),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: Card(
                margin: EdgeInsets.zero,
                child: ListTile(
                  leading: const Icon(Icons.event_repeat_outlined),
                  title: Text(l.fixedCostsTitle),
                  subtitle: Text(
                    myFixed > 0
                        ? l.fixedCostsYouPay(amountText(context, myFixed))
                        : o.fixedCosts.isEmpty
                        ? l.fixedCostsNone
                        : l.fixedCostsTogether(
                            amountText(context, fixedTogether),
                          ),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(Routes.fixedCosts),
                ),
              ),
            ),
            if (!hasAny)
              _EmptyHint(title: l.moneyEmptyTitle, body: l.moneyEmptyBody)
            else ...[
              header(l.moneyBalances),
              for (final b in _sortedBalances(o.balances, flat.meId))
                _BalanceTile(balance: b, names: names),
              // Settling up stays folded away so the balances and the list
              // below get the attention.
              if (o.transfers.isNotEmpty) ...[
                ListTile(
                  leading: const Icon(Icons.swap_horiz),
                  title: Text(
                    l.moneySettleUp,
                    style: TextStyle(color: theme.colorScheme.primary),
                  ),
                  trailing: AnimatedRotation(
                    turns: _settleOpen ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(Icons.expand_more),
                  ),
                  onTap: () => setState(() => _settleOpen = !_settleOpen),
                ),
                if (_settleOpen)
                  for (final t in o.transfers)
                    _TransferTile(
                      transfer: t,
                      names: names,
                      meId: flat.meId,
                      onPaid: () => _settle(t, names),
                    ),
              ],
            ],
            if (rows.isNotEmpty) header(l.moneyExpensesAndPayments),
            for (final row in rows)
              switch (row) {
                _ExpenseRow(:final expense) => _ExpenseTile(
                  key: ValueKey(expense.id),
                  expense: expense,
                  names: names,
                  meId: flat.meId,
                  onTap: () => showExpenseSheet(context, expense: expense),
                  confirmDelete: () => _confirmDeleteExpense(expense),
                  onDelete: () =>
                      _delete(expense.id, () => _repo.deleteExpense(expense)),
                ),
                _PaymentRow(:final settlement) => _PaymentTile(
                  key: ValueKey(settlement.id),
                  settlement: settlement,
                  names: names,
                  confirmDelete: () =>
                      _confirmDeleteSettlement(settlement, names),
                  onDelete: () => _delete(
                    settlement.id,
                    () => _repo.deleteSettlement(settlement),
                  ),
                ),
              },
          ],
        );
      },
    );
  }

  /// You first, then whoever is owed most down to whoever owes most.
  static List<Balance> _sortedBalances(List<Balance> balances, String meId) =>
      [...balances]..sort((a, b) {
        if (a.memberId == meId) return -1;
        if (b.memberId == meId) return 1;
        return b.balanceCents.compareTo(a.balanceCents);
      });
}

/// One line of the expenses-and-payments list.
sealed class _Row {
  const _Row();

  String get day;
  DateTime get createdAt;

  /// Newest first: by the day it happened, then by when it was entered.
  static List<_Row> merge(
    Iterable<Expense> expenses,
    Iterable<Settlement> settlements,
  ) =>
      [
        for (final e in expenses) _ExpenseRow(e),
        for (final s in settlements) _PaymentRow(s),
      ]..sort((a, b) {
        final byDay = b.day.compareTo(a.day);
        return byDay != 0 ? byDay : b.createdAt.compareTo(a.createdAt);
      });
}

class _ExpenseRow extends _Row {
  const _ExpenseRow(this.expense);

  final Expense expense;

  @override
  String get day => expense.spentOn;

  @override
  DateTime get createdAt => expense.createdAt;
}

class _PaymentRow extends _Row {
  const _PaymentRow(this.settlement);

  final Settlement settlement;

  @override
  String get day => ymd(settlement.createdAt.toLocal());

  @override
  DateTime get createdAt => settlement.createdAt;
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 48, 32, 24),
      child: Column(
        children: [
          Icon(
            Icons.account_balance_wallet_outlined,
            size: 56,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(body, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

/// Colours for money: green = gets money back, red = owes.
extension on ColorScheme {
  Color get plus => brightness == Brightness.dark
      ? const Color(0xFF7BD88F)
      : const Color(0xFF1B7F3B);
  Color get minus => error;
}

class _BalanceTile extends StatelessWidget {
  const _BalanceTile({required this.balance, required this.names});

  final Balance balance;
  final MoneyNames names;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final cents = balance.balanceCents;
    final name = names.labelled(balance.memberId);
    final (text, color) = switch (cents) {
      > 0 => (l.balanceGetsBack(amountText(context, cents)), scheme.plus),
      < 0 => (l.balanceOwes(amountText(context, -cents)), scheme.minus),
      _ => (l.balanceSettled, scheme.outline),
    };
    return ListTile(
      leading: MemberAvatar(
        name: names.of(balance.memberId),
        slot: memberSlot(names.currentIds, balance.memberId),
      ),
      title: Text(name),
      trailing: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _TransferTile extends StatelessWidget {
  const _TransferTile({
    required this.transfer,
    required this.names,
    required this.meId,
    required this.onPaid,
  });

  final Transfer transfer;
  final MoneyNames names;
  final String meId;
  final VoidCallback onPaid;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = transfer;
    final amount = amountText(context, t.amountCents);
    final text = t.fromId == meId
        ? l.transferYouPay(names.of(t.toId), amount)
        : t.toId == meId
        ? l.transferPaysYou(names.of(t.fromId), amount)
        : l.transferPays(names.of(t.fromId), names.of(t.toId), amount);
    return ListTile(
      leading: const Icon(Icons.swap_horiz),
      title: Text(text),
      trailing: TextButton(onPressed: onPaid, child: Text(l.settleMarkPaid)),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({
    super.key,
    required this.expense,
    required this.names,
    required this.meId,
    required this.onTap,
    required this.confirmDelete,
    required this.onDelete,
  });

  final Expense expense;
  final MoneyNames names;
  final String meId;
  final VoidCallback onTap;
  final Future<bool> Function() confirmDelete;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final e = expense;
    final payer = e.paidBy == meId ? l.memberYou : names.of(e.paidBy);
    final myShare = e.shares
        .where((s) => s.memberId == meId)
        .map((s) => s.shareCents)
        .firstOrNull;
    final meta = [
      l.expensePaidByName(payer),
      dayText(context, e.spentOn),
    ].join(', ');
    return _Swipe(
      id: e.id,
      confirmDelete: confirmDelete,
      onDelete: onDelete,
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          e.fixedCostId != null
              ? Icons.event_repeat_outlined
              : Icons.receipt_long,
        ),
        title: Text(e.title),
        subtitle: Text(meta),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              amountText(context, e.amountCents),
              style: theme.textTheme.bodyLarge,
            ),
            if (myShare != null)
              Text(
                l.expenseYourShare(amountText(context, myShare)),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({
    super.key,
    required this.settlement,
    required this.names,
    required this.confirmDelete,
    required this.onDelete,
  });

  final Settlement settlement;
  final MoneyNames names;
  final Future<bool> Function() confirmDelete;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = settlement;
    return _Swipe(
      id: s.id,
      confirmDelete: confirmDelete,
      onDelete: onDelete,
      child: ListTile(
        leading: const Icon(Icons.payments_outlined),
        title: Text(l.paymentText(names.of(s.fromId), names.of(s.toId))),
        subtitle: Text(dayText(context, ymd(s.createdAt.toLocal()))),
        trailing: Text(
          amountText(context, s.amountCents),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }
}

class _Swipe extends StatelessWidget {
  const _Swipe({
    required this.id,
    required this.confirmDelete,
    required this.onDelete,
    required this.child,
  });

  final String id;
  final Future<bool> Function() confirmDelete;
  final VoidCallback onDelete;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey('dismiss-$id'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => confirmDelete(),
      onDismissed: (_) => onDelete(),
      background: Container(
        color: scheme.errorContainer,
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
      ),
      child: child,
    );
  }
}
