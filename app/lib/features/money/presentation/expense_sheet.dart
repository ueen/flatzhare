import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/ui/errors.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import '../data/money_repository.dart';
import '../domain/cents.dart';
import 'money_format.dart';

/// Adds an expense, or edits [expense]: what, how much, who paid, who shares
/// it (default: everyone who is home) and when.
Future<void> showExpenseSheet(BuildContext context, {Expense? expense}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => ExpenseSheet(expense: expense),
    );

/// Digits, decimal marks and the usual group separators.
final amountInput = FilteringTextInputFormatter.allow(RegExp(r"[0-9.,' ]"));

class ExpenseSheet extends ConsumerStatefulWidget {
  const ExpenseSheet({super.key, this.expense});

  final Expense? expense;

  @override
  ConsumerState<ExpenseSheet> createState() => _ExpenseSheetState();
}

class _ExpenseSheetState extends ConsumerState<ExpenseSheet> {
  late final _title = TextEditingController(text: widget.expense?.title);
  final _amount = TextEditingController();
  late String _paidBy;
  late Set<String> _split;
  late DateTime _day;
  bool _busy = false;
  bool _tried = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    final flat = ref.read(sessionControllerProvider).value!;
    final e = widget.expense;
    _paidBy = e?.paidBy ?? flat.meId;
    _split = e != null
        ? {for (final s in e.shares) s.memberId}
        : {
            for (final m in flat.members)
              if (m.status != MemberStatus.away) m.id,
          };
    _day = DateTime.tryParse(e?.spentOn ?? '') ?? DateTime.now();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final e = widget.expense;
    if (e != null && _amount.text.isEmpty) {
      _amount.text = amountText(context, e.amountCents);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  int? get _cents => parseCents(_amount.text);

  bool get _valid =>
      _title.text.trim().isNotEmpty && _cents != null && _split.isNotEmpty;

  Future<void> _pickDay() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(today.year - 5),
      lastDate: today.add(const Duration(days: 366)),
    );
    if (picked != null) setState(() => _day = picked);
  }

  Future<void> _save() async {
    setState(() => _tried = true);
    if (!_valid || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final repo = ref.read(moneyRepositoryProvider);
    final title = _title.text.trim();
    final split = _split.toList()..sort();
    try {
      final e = widget.expense;
      if (e == null) {
        await repo.addExpense(
          title: title,
          amountCents: _cents!,
          paidBy: _paidBy,
          splitBetween: split,
          spentOn: ymd(_day),
        );
      } else {
        await repo.updateExpense(
          e,
          title: title,
          amountCents: _cents!,
          paidBy: _paidBy,
          splitBetween: split,
          spentOn: ymd(_day),
        );
      }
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
    final flat = ref.watch(sessionControllerProvider).value;
    final overview = ref.watch(moneyOverviewProvider).value;
    if (flat == null) return const SizedBox.shrink();
    final names = MoneyNames(l, flat.meId, overview?.people ?? const []);

    // Current members, plus anyone who left but is already on this expense.
    final people = <String, String>{
      for (final m in flat.members) m.id: m.name,
      for (final id in {
        _paidBy,
        ...?widget.expense?.shares.map((s) => s.memberId),
      })
        if (!flat.members.any((m) => m.id == id)) id: names.labelled(id),
    };
    final error = _error;
    final cents = _cents;
    final shares = cents == null
        ? const <int>[]
        : equalSplit(cents, _split.length);

    String? amountError() {
      if (!_tried && _amount.text.isEmpty) return null;
      if (_amount.text.trim().isEmpty) return l.fieldRequired;
      return cents == null ? l.amountInvalid : null;
    }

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
              widget.expense == null ? l.expenseNew : l.expenseEdit,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _title,
              autofocus: widget.expense == null,
              maxLength: 120,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l.expenseTitleLabel,
                hintText: l.expenseTitleHint,
                errorText: _tried && _title.text.trim().isEmpty
                    ? l.fieldRequired
                    : null,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [amountInput],
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                labelText: l.amountLabel,
                hintText: amountText(context, 0),
                errorText: amountError(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _paidBy,
              decoration: InputDecoration(labelText: l.expensePaidBy),
              items: [
                for (final MapEntry(:key, :value) in people.entries)
                  DropdownMenuItem(
                    value: key,
                    child: Text(
                      key == flat.meId ? '$value (${l.memberYou})' : value,
                    ),
                  ),
              ],
              onChanged: (v) => setState(() => _paidBy = v ?? _paidBy),
            ),
            const SizedBox(height: 16),
            Text(l.expenseSplitBetween, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final MapEntry(:key, :value) in people.entries)
                  if (flat.members.any((m) => m.id == key) ||
                      _split.contains(key))
                    FilterChip(
                      label: Text(value),
                      selected: _split.contains(key),
                      onSelected: (on) => setState(
                        () => on ? _split.add(key) : _split.remove(key),
                      ),
                    ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _split.isEmpty
                  ? l.expenseSplitNobody
                  : shares.isEmpty
                  ? l.expenseSplitCount(_split.length)
                  : shares.first == shares.last
                  ? l.expenseSplitEach(amountText(context, shares.first))
                  : l.expenseSplitAbout(amountText(context, shares.first)),
              style: theme.textTheme.bodySmall?.copyWith(
                color: _split.isEmpty && _tried
                    ? theme.colorScheme.error
                    : theme.colorScheme.outline,
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: Text(dayText(context, ymd(_day))),
              subtitle: Text(l.expenseDate),
              onTap: _pickDay,
            ),
            if (widget.expense?.fixedCostId != null)
              Text(
                l.expenseBookedHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(
                errorText(l, error),
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy ? null : _save,
              child: _busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l.save),
            ),
          ],
        ),
      ),
    );
  }
}
