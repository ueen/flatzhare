import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/ui/errors.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import '../data/money_repository.dart';
import '../domain/cents.dart';
import 'expense_sheet.dart' show amountInput;
import 'money_format.dart';

/// Adds a fixed cost (rent, internet, …), or edits [cost]. The server books it
/// as an expense every period; away members still share it.
Future<void> showFixedCostSheet(BuildContext context, {FixedCost? cost}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => FixedCostSheet(cost: cost),
    );

class FixedCostSheet extends ConsumerStatefulWidget {
  const FixedCostSheet({super.key, this.cost});

  final FixedCost? cost;

  @override
  ConsumerState<FixedCostSheet> createState() => _FixedCostSheetState();
}

class _FixedCostSheetState extends ConsumerState<FixedCostSheet> {
  late final _title = TextEditingController(text: widget.cost?.title);
  final _amount = TextEditingController();
  late String _paidBy;

  /// null = everyone in the flat, also members who join later.
  late Set<String>? _split;
  late FixedCostInterval _interval;
  late String _startMonth;
  late bool _active;
  bool _busy = false;
  bool _tried = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    final flat = ref.read(sessionControllerProvider).value!;
    final c = widget.cost;
    _paidBy = c?.paidBy ?? flat.meId;
    _split = c?.splitBetween?.toSet();
    _interval = c?.interval ?? FixedCostInterval.monthly;
    if (_interval == FixedCostInterval.$unknown) {
      _interval = FixedCostInterval.monthly;
    }
    _startMonth = c?.startMonth ?? ym(DateTime.now());
    _active = c?.active ?? true;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final c = widget.cost;
    if (c != null && _amount.text.isEmpty) {
      _amount.text = amountText(context, c.amountCents);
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
      _title.text.trim().isNotEmpty &&
      _cents != null &&
      (_split == null || _split!.isNotEmpty);

  /// A year back (to catch up on rent already paid) to a year ahead.
  List<String> _months() {
    final now = DateTime.now();
    final months = [
      for (var i = -12; i <= 12; i++) ym(DateTime(now.year, now.month + i)),
    ];
    if (!months.contains(_startMonth)) months.insert(0, _startMonth);
    return months;
  }

  Future<void> _save() async {
    setState(() => _tried = true);
    if (!_valid || _busy) return;
    await _run(() async {
      await ref
          .read(moneyRepositoryProvider)
          .saveFixedCost(
            widget.cost,
            FixedCostRequest(
              title: _title.text.trim(),
              amountCents: _cents!,
              paidBy: _paidBy,
              active: _active,
              splitBetween: _split == null ? null : (_split!.toList()..sort()),
              interval: _interval,
              startMonth: _startMonth,
            ),
          );
    });
  }

  Future<void> _delete() async {
    final cost = widget.cost!;
    final l = AppLocalizations.of(context);
    final ok = await confirm(
      context,
      title: l.fixedCostDeleteTitle(cost.title),
      body: l.fixedCostDeleteBody,
      action: l.delete,
      destructive: true,
    );
    if (!ok || !mounted) return;
    await _run(() => ref.read(moneyRepositoryProvider).deleteFixedCost(cost));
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
    final flat = ref.watch(sessionControllerProvider).value;
    final overview = ref.watch(moneyOverviewProvider).value;
    if (flat == null) return const SizedBox.shrink();
    final names = MoneyNames(l, flat.meId, overview?.people ?? const []);
    final people = <String, String>{
      for (final m in flat.members) m.id: m.name,
      for (final id in {_paidBy, ...?_split})
        if (!flat.members.any((m) => m.id == id)) id: names.labelled(id),
    };
    final error = _error;
    final split = _split;

    String? amountError() {
      if (!_tried && _amount.text.isEmpty) return null;
      if (_amount.text.trim().isEmpty) return l.fieldRequired;
      return _cents == null ? l.amountInvalid : null;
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
              widget.cost == null ? l.fixedCostNew : l.fixedCostEdit,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _title,
              autofocus: widget.cost == null,
              maxLength: 120,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l.expenseTitleLabel,
                hintText: l.fixedCostTitleHint,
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
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l.fixedCostAmountLabel,
                hintText: amountText(context, 0),
                errorText: amountError(),
              ),
            ),
            const SizedBox(height: 16),
            SegmentedButton<FixedCostInterval>(
              segments: [
                for (final i in FixedCostInterval.$valuesDefined)
                  ButtonSegment(value: i, label: Text(intervalText(l, i))),
              ],
              selected: {_interval},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _interval = s.first),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _startMonth,
              decoration: InputDecoration(
                labelText: l.fixedCostStartMonth,
                helperText: l.fixedCostStartMonthHint,
                helperMaxLines: 3,
              ),
              items: [
                for (final m in _months())
                  DropdownMenuItem(
                    value: m,
                    child: Text(monthText(context, m)),
                  ),
              ],
              onChanged: (v) => setState(() => _startMonth = v ?? _startMonth),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _paidBy,
              decoration: InputDecoration(
                labelText: l.fixedCostPaidBy,
                helperText: l.fixedCostPaidByHint,
                helperMaxLines: 2,
              ),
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
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.fixedCostEveryone),
              subtitle: Text(l.fixedCostEveryoneHint),
              value: split == null,
              onChanged: (everyone) => setState(
                () => _split = everyone
                    ? null
                    : {for (final m in flat.members) m.id},
              ),
            ),
            if (split != null)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final MapEntry(:key, :value) in people.entries)
                    if (flat.members.any((m) => m.id == key) ||
                        split.contains(key))
                      FilterChip(
                        label: Text(value),
                        selected: split.contains(key),
                        onSelected: (on) => setState(
                          () => on ? split.add(key) : split.remove(key),
                        ),
                      ),
                ],
              ),
            if (split != null && split.isEmpty && _tried)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l.expenseSplitNobody,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            if (widget.cost != null)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.fixedCostActive),
                subtitle: Text(
                  _active ? l.fixedCostActiveHint : l.fixedCostPausedHint,
                ),
                value: _active,
                onChanged: (v) => setState(() => _active = v),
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
                if (widget.cost != null)
                  TextButton.icon(
                    onPressed: _busy ? null : _delete,
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                    ),
                    icon: const Icon(Icons.delete_outline),
                    label: Text(l.delete),
                  ),
                const Spacer(),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(112, 48),
                  ),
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
          ],
        ),
      ),
    );
  }
}
