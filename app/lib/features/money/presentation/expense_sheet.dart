import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/ui/errors.dart';
import '../../../core/widgets/content_width.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import '../data/money_repository.dart';
import '../domain/cents.dart';
import '../domain/cost_split.dart';
import 'money_format.dart';

/// Adds an expense, or edits [expense]: what, how much, who paid, who shares
/// it (default: everyone who is home, or amounts or percentages set by hand)
/// and when. An
/// expense is deleted from here, not by swiping the list.
Future<void> showExpenseSheet(BuildContext context, {Expense? expense}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: ContentWidth.phone),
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

  /// Amounts (or with [_percent] percentages) set by hand per member, an
  /// unequal split; null while the amount is split equally.
  Map<String, TextEditingController>? _custom;

  /// The hand-set fields hold percentages of the amount, not amounts.
  bool _percent = false;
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

  /// Shares that differ by more than a cent were set by hand.
  static bool _isUnequal(List<ExpenseShare> shares) {
    if (shares.length < 2) return false;
    final cents = shares.map((s) => s.shareCents);
    return cents.reduce((a, b) => a > b ? a : b) -
            cents.reduce((a, b) => a < b ? a : b) >
        1;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final e = widget.expense;
    if (e != null && _amount.text.isEmpty) {
      _amount.text = amountText(context, e.amountCents);
      if (_isUnequal(e.shares)) {
        _custom = {
          for (final s in e.shares)
            s.memberId: TextEditingController(
              text: amountText(context, s.shareCents),
            ),
        };
      }
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    for (final c in _custom?.values ?? const <TextEditingController>[]) {
      c.dispose();
    }
    super.dispose();
  }

  int? get _cents => parseCents(_amount.text);

  /// What [id]'s field holds: cents, or with [_percent] basis points
  /// (10000 = 100 %). An empty field counts as zero; null if it isn't a
  /// number.
  int? _fieldOf(String id) {
    final text = _custom?[id]?.text.trim() ?? '';
    if (text.isEmpty) return 0;
    if (!_percent) return parseCents(text);
    final pct = parseDecimal(text, decimals: 2);
    return pct == null || pct > 100 ? null : decimalUnits(pct, 100);
  }

  /// The fields together, or null if one of them isn't a number.
  int? get _customSum {
    var sum = 0;
    for (final id in _split) {
      final c = _fieldOf(id);
      if (c == null) return null;
      sum += c;
    }
    return sum;
  }

  /// What the fields must add up to: the amount, or 100 %.
  int? get _customTarget => _percent ? 10000 : _cents;

  /// The hand-set shares in cents, or null while they don't add up.
  /// Percentages are turned into cents that add up to the amount exactly.
  Map<String, int>? get _customCents {
    final cents = _cents;
    if (_custom == null || cents == null || _customSum != _customTarget) {
      return null;
    }
    final fields = {for (final id in _split) id: _fieldOf(id)!};
    return _percent ? weightedShares(cents, fields) : fields;
  }

  bool get _sharesValid => _custom == null || _customCents != null;

  bool get _valid =>
      _title.text.trim().isNotEmpty &&
      _cents != null &&
      _split.isNotEmpty &&
      _sharesValid;

  /// Splits by hand, starting from the equal split; or back to equal.
  void _toggleCustom() {
    setState(() {
      final custom = _custom;
      if (custom != null) {
        // The fields still hold them until the next frame.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          for (final c in custom.values) {
            c.dispose();
          }
        });
        _custom = null;
        return;
      }
      _custom = {for (final id in _split) id: TextEditingController()};
      _fill(_equalFields());
    });
  }

  /// The equal split in the current unit (in the order of [_split]).
  Map<String, int>? _equalFields() {
    final total = _customTarget;
    if (total == null) return null;
    final ids = _split.toList();
    final equal = equalSplit(total, ids.length);
    return {for (final (i, id) in ids.indexed) id: equal[i]};
  }

  /// Writes [values] (cents, or basis points with [_percent]) into the
  /// fields; null empties them.
  void _fill(Map<String, int>? values) {
    for (final id in _split) {
      final v = values?[id];
      _custom![id]!.text = v == null
          ? ''
          : _percent
          ? percentText(context, v)
          : amountText(context, v);
    }
  }

  /// Switches the fields between amounts and percentages, carrying over
  /// what's typed when it adds up, else starting from the equal split.
  void _setPercent(bool percent) {
    if (percent == _percent) return;
    setState(() {
      final cents = _cents;
      final fields = _customSum == _customTarget && cents != null
          ? {for (final id in _split) id: _fieldOf(id)!}
          : null;
      _percent = percent;
      if (fields == null) {
        _fill(_equalFields());
      } else if (percent) {
        _fill(weightedShares(10000, fields));
      } else {
        _fill(weightedShares(cents!, fields));
      }
    });
  }

  void _toggleMember(String id, bool on) {
    setState(() {
      if (on) {
        _split.add(id);
        _custom?.putIfAbsent(id, TextEditingController.new);
      } else {
        _split.remove(id);
      }
    });
  }

  /// Long press: only this person. Again on the only one: everyone at home.
  void _onlyMember(String id, List<Member> members) {
    setState(() {
      if (_split.length == 1 && _split.contains(id)) {
        _split = {
          for (final m in members)
            if (m.status != MemberStatus.away) m.id,
        };
      } else {
        _split = {id};
      }
      for (final m in _split) {
        _custom?.putIfAbsent(m, TextEditingController.new);
      }
    });
  }

  Future<void> _delete(Expense e) async {
    final l = AppLocalizations.of(context);
    final ok = await confirm(
      context,
      title: l.expenseDeleteTitle(e.title),
      body: l.expenseDeleteBody,
      action: l.delete,
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(moneyRepositoryProvider).deleteExpense(e);
      if (mounted) Navigator.pop(context);
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = error;
        });
      }
    }
  }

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
    final byHand = _customCents;
    final shares = byHand == null
        ? null
        : [
            for (final id in _split)
              if (byHand[id]! > 0)
                ExpenseShare(memberId: id, shareCents: byHand[id]!),
          ];
    final split = shares == null
        ? (_split.toList()..sort())
        : ([for (final s in shares) s.memberId]..sort());
    try {
      final e = widget.expense;
      if (e == null) {
        await repo.addExpense(
          title: title,
          amountCents: _cents!,
          paidBy: _paidBy,
          splitBetween: split,
          shares: shares,
          spentOn: ymd(_day),
        );
      } else {
        await repo.updateExpense(
          e,
          title: title,
          amountCents: _cents!,
          paidBy: _paidBy,
          splitBetween: split,
          shares: shares,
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
    final custom = _custom;
    final customSum = _customSum;
    final customTarget = _customTarget;
    final customCents = _customCents;
    // Sums and differences in the unit of the fields.
    String unitText(int v) =>
        _percent ? '${percentText(context, v)} %' : amountText(context, v);
    final away = {
      for (final m in flat.members)
        if (m.status == MemberStatus.away) m.id,
    };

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
                  DropdownMenuItem(value: key, child: Text(value)),
              ],
              onChanged: (v) => setState(() => _paidBy = v ?? _paidBy),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.expenseSplitBetween,
                    style: theme.textTheme.labelLarge,
                  ),
                ),
                TextButton.icon(
                  key: const ValueKey('split-custom'),
                  onPressed: _toggleCustom,
                  icon: Icon(
                    custom == null ? Icons.tune : Icons.drag_handle_rounded,
                    size: 18,
                  ),
                  label: Text(
                    custom == null ? l.expenseSplitCustom : l.expenseSplitEqual,
                  ),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final MapEntry(:key, :value) in people.entries)
                  if (flat.members.any((m) => m.id == key) ||
                      _split.contains(key))
                    GestureDetector(
                      key: ValueKey('split-chip-$key'),
                      onLongPress: () => _onlyMember(key, flat.members),
                      child: FilterChip(
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(value),
                            if (away.contains(key)) ...[
                              const SizedBox(width: 6),
                              Icon(
                                Icons.luggage_outlined,
                                size: 16,
                                semanticLabel: l.memberAway,
                              ),
                            ],
                          ],
                        ),
                        selected: _split.contains(key),
                        onSelected: (on) => _toggleMember(key, on),
                      ),
                    ),
              ],
            ),
            const SizedBox(height: 8),
            if (custom != null && _split.isNotEmpty) ...[
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: SegmentedButton<bool>(
                  key: const ValueKey('split-unit'),
                  segments: [
                    ButtonSegment(
                      value: false,
                      label: Text(l.expenseSplitByAmount),
                    ),
                    const ButtonSegment(value: true, label: Text('%')),
                  ],
                  selected: {_percent},
                  showSelectedIcon: false,
                  onSelectionChanged: (v) => _setPercent(v.first),
                ),
              ),
              const SizedBox(height: 8),
              for (final MapEntry(:key, :value) in people.entries)
                if (_split.contains(key))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(child: Text(value)),
                        // What a percentage comes to, once they add up.
                        if (_percent && customCents != null)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 12),
                            child: Text(
                              amountText(context, customCents[key] ?? 0),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.outline,
                              ),
                            ),
                          ),
                        SizedBox(
                          width: 128,
                          child: TextField(
                            key: ValueKey('share-$key'),
                            controller: custom[key],
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: [amountInput],
                            textAlign: TextAlign.end,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              isDense: true,
                              hintText: _percent ? '0' : amountText(context, 0),
                              suffixText: _percent ? '%' : null,
                              errorText: _fieldOf(key) == null
                                  ? (_percent
                                        ? l.splitPercentInvalid
                                        : l.amountInvalid)
                                  : null,
                              errorMaxLines: 2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              Text(
                key: const ValueKey('split-custom-sum'),
                [
                  l.expenseSplitTogether(
                    unitText(customSum ?? 0),
                    unitText(customTarget ?? 0),
                  ),
                  if (customTarget != null &&
                      customSum != null &&
                      customSum < customTarget)
                    l.expenseSplitMissing(unitText(customTarget - customSum)),
                  if (customTarget != null &&
                      customSum != null &&
                      customSum > customTarget)
                    l.expenseSplitOver(unitText(customSum - customTarget)),
                ].join(', '),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: !_sharesValid && (_tried || (customSum ?? 0) > 0)
                      ? theme.colorScheme.error
                      : theme.colorScheme.outline,
                ),
              ),
            ] else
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
            Row(
              children: [
                if (widget.expense case final e?) ...[
                  OutlinedButton.icon(
                    key: const ValueKey('expense-delete'),
                    onPressed: _busy ? null : () => _delete(e),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                      // The theme stretches buttons to full width.
                      minimumSize: const Size(0, 52),
                    ),
                    icon: const Icon(Icons.delete_outline),
                    label: Text(l.delete),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: FilledButton(
                    onPressed: _busy ? null : _save,
                    child: _busy
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l.save),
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
