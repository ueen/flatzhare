import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/ui/errors.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import '../data/money_repository.dart';
import '../domain/cents.dart';
import '../domain/cost_split.dart';
import 'cost_split_editor.dart';
import 'expense_sheet.dart' show amountInput;
import 'money_format.dart';

/// Adds a fixed cost (rent, internet, …), or edits [cost]. The server books it
/// as an expense every period; away members still share it. The cost can be
/// broken down into parts (display only) and split equally, by room size, by
/// percentages or by net income.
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
  final _buffer = TextEditingController();
  late String _paidBy;

  /// null = everyone in the flat, also members who join later.
  late Set<String>? _split;
  late FixedCostInterval _interval;
  late String _startMonth;
  late bool _active;
  late final _draft = CostSplitDraft(widget.cost?.split)..addListener(_changed);

  /// The breakdown: label and amount fields. While there are parts, the
  /// amount is their sum.
  final _parts = <(TextEditingController, TextEditingController)>[];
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
    _draft.fill(context);
    if (c != null && _amount.text.isEmpty) {
      _amount.text = amountText(context, c.amountCents);
      if (c.bufferCents > 0) _buffer.text = amountText(context, c.bufferCents);
      for (final part in c.parts) {
        _addPart(part.label, amountText(context, part.amountCents));
      }
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _buffer.dispose();
    _draft.dispose();
    for (final (label, amount) in _parts) {
      label.dispose();
      amount.dispose();
    }
    super.dispose();
  }

  void _changed() => setState(() {});

  void _addPart([String label = '', String? amount]) {
    _parts.add((
      TextEditingController(text: label),
      TextEditingController(text: amount),
    ));
  }

  void _removePart(int i) {
    final (label, amount) = _parts.removeAt(i);
    label.dispose();
    amount.dispose();
    _partsChanged();
  }

  /// Keeps the amount field showing the parts' sum.
  void _partsChanged() {
    final sum = _partsSum;
    if (_parts.isNotEmpty && sum != null) {
      _amount.text = amountText(context, sum);
    }
    setState(() {});
  }

  /// The parts' total, or null while one isn't a valid amount.
  int? get _partsSum {
    var sum = 0;
    for (final (_, amount) in _parts) {
      final cents = parseCents(amount.text);
      if (cents == null) return null;
      sum += cents;
    }
    return sum;
  }

  int? get _cents {
    if (_parts.isEmpty) return parseCents(_amount.text);
    final sum = _partsSum;
    return sum == null || sum > maxCents ? null : sum;
  }

  bool get _partsValid => _parts.every(
    (p) => p.$1.text.trim().isNotEmpty && parseCents(p.$2.text) != null,
  );

  List<String> get _memberIds => [
    for (final m in ref.read(sessionControllerProvider).value!.members) m.id,
  ];

  SplitCheck _check(AppLocalizations l) =>
      _draft.check(l, _memberIds, amountCents: _cents);

  /// The buffer per person: empty is 0, null when it isn't a valid amount.
  int? get _bufferCents {
    final text = _buffer.text.trim();
    if (text.isEmpty || RegExp(r'^0+([.,]0{1,2})?$').hasMatch(text)) return 0;
    final cents = parseCents(text);
    return cents == null || cents > maxBufferCents ? null : cents;
  }

  bool _valid(AppLocalizations l) =>
      _title.text.trim().isNotEmpty &&
      _cents != null &&
      _bufferCents != null &&
      _partsValid &&
      _check(l).split != null &&
      (_draft.mode != CostSplitMode.equal ||
          _split == null ||
          _split!.isNotEmpty);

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
    final l = AppLocalizations.of(context);
    if (!_valid(l) || _busy) return;
    final split = _check(l).split!;
    final equal = split.mode == CostSplitMode.equal;
    await _run(() async {
      await ref
          .read(moneyRepositoryProvider)
          .saveFixedCost(
            widget.cost,
            FixedCostRequest(
              title: _title.text.trim(),
              amountCents: _cents!,
              bufferCents: _bufferCents!,
              paidBy: _paidBy,
              active: _active,
              splitBetween: !equal || _split == null
                  ? null
                  : (_split!.toList()..sort()),
              interval: _interval,
              startMonth: _startMonth,
              parts: [
                for (final (label, amount) in _parts)
                  FixedCostPart(
                    label: label.text.trim(),
                    amountCents: parseCents(amount.text)!,
                  ),
              ],
              split: split,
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
    final check = _check(l);
    final current = [for (final m in flat.members) m.id];
    final cents = _cents;
    // Without the buffer: the editor adds it where a total shows. No preview
    // while the split has a mistake.
    final shares =
        cents == null ||
            (check.split == null && _draft.mode != CostSplitMode.equal)
        ? null
        : fixedCostShares(
            cents,
            current: current,
            splitBetween: split?.toList(),
            split: check.split,
          );

    String? amountError() {
      if (_parts.isNotEmpty) {
        final sum = _partsSum;
        return sum != null && sum > maxCents ? l.amountInvalid : null;
      }
      if (!_tried && _amount.text.isEmpty) return null;
      if (_amount.text.trim().isEmpty) return l.fieldRequired;
      return _cents == null ? l.amountInvalid : null;
    }

    String? partError(String text, {required bool amount}) {
      if (!_tried && text.isEmpty) return null;
      if (text.trim().isEmpty) return l.fieldRequired;
      return amount && parseCents(text) == null ? l.amountInvalid : null;
    }

    final equalShares = shares == null || shares.isEmpty
        ? null
        : shares.values.toSet();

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
              readOnly: _parts.isNotEmpty,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [amountInput],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l.fixedCostAmountLabel,
                hintText: amountText(context, 0),
                helperText: _parts.isEmpty ? null : l.fixedCostPartsSum,
                errorText: amountError(),
              ),
            ),
            for (final (i, (label, amount)) in _parts.indexed)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        controller: label,
                        maxLength: 60,
                        textCapitalization: TextCapitalization.sentences,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          isDense: true,
                          counterText: '',
                          labelText: l.fixedCostPartLabel,
                          hintText: i == 0
                              ? l.fixedCostPartHintFirst
                              : l.fixedCostPartHint,
                          errorText: partError(label.text, amount: false),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 112,
                      child: TextField(
                        controller: amount,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [amountInput],
                        onChanged: (_) => _partsChanged(),
                        decoration: InputDecoration(
                          isDense: true,
                          labelText: l.fixedCostPartAmount,
                          errorText: partError(amount.text, amount: true),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l.fixedCostPartRemove,
                      onPressed: () => _removePart(i),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
            if (_parts.length < 12)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => setState(() {
                    // The first part starts with the whole amount, so a
                    // breakdown is only a matter of splitting it up.
                    final first = _parts.isEmpty ? _cents : null;
                    _addPart(
                      '',
                      first == null ? null : amountText(context, first),
                    );
                  }),
                  icon: const Icon(Icons.add),
                  label: Text(
                    _parts.isEmpty ? l.fixedCostPartsAdd : l.fixedCostPartAdd,
                  ),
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
            const SizedBox(height: 24),
            TextField(
              controller: _buffer,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [amountInput],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l.fixedCostBufferLabel,
                hintText: amountText(context, 0),
                helperText: l.fixedCostBufferHint,
                helperMaxLines: 3,
                errorText: _bufferCents == null ? l.amountInvalid : null,
              ),
            ),
            const SizedBox(height: 24),
            CostSplitEditor(
              draft: _draft,
              check: check,
              names: {for (final m in flat.members) m.id: m.name},
              shares: shares,
              amountCents: cents,
              bufferCents: _bufferCents ?? 0,
              showErrors: _tried,
              equalPicker: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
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
                  if (equalShares != null && split?.isEmpty != true)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        equalShares.length == 1
                            ? l.expenseSplitEach(
                                amountText(
                                  context,
                                  equalShares.first + (_bufferCents ?? 0),
                                ),
                              )
                            : l.expenseSplitAbout(
                                amountText(
                                  context,
                                  shares!.values.first + (_bufferCents ?? 0),
                                ),
                              ),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                ],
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
