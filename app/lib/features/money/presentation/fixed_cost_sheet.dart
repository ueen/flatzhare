import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/ui/errors.dart';
import '../../../core/widgets/content_width.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import '../data/money_repository.dart';
import '../domain/cents.dart';
import '../domain/cost_split.dart';
import 'expense_sheet.dart' show amountInput;
import 'money_format.dart';

/// Adds a fixed cost (rent, internet, …), or edits [cost]. How it's shared
/// comes from the flat's split (the header on the fixed costs screen), unless
/// it is split equally. Who pays the provider is optional: without anyone
/// (a flat account) nobody pays anybody for it.
Future<void> showFixedCostSheet(BuildContext context, {FixedCost? cost}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: ContentWidth.phone),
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

  /// Who pays the landlord or provider; null for nobody in particular.
  String? _paidBy;
  late FixedCostInterval _interval;
  late bool _splitEqually;
  bool _busy = false;
  bool _tried = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    final c = widget.cost;
    // Apps before 0.9.0 got '' for nobody.
    _paidBy = c?.paidBy == '' ? null : c?.paidBy;
    _interval = c?.interval ?? FixedCostInterval.monthly;
    if (_interval == FixedCostInterval.$unknown) {
      _interval = FixedCostInterval.monthly;
    }
    _splitEqually = c?.splitEqually ?? false;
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

  bool get _valid => _title.text.trim().isNotEmpty && _cents != null;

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
              splitEqually: _splitEqually,
              interval: _interval,
              // No pausing: a cost that changes is edited or deleted.
              active: true,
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
    final paidBy = _paidBy;
    final people = <String, String>{
      for (final m in flat.members) m.id: m.name,
      if (paidBy != null && !flat.members.any((m) => m.id == paidBy))
        paidBy: names.labelled(paidBy),
    };
    final error = _error;
    final cents = _cents;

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
                helperText:
                    cents == null || _interval == FixedCostInterval.monthly
                    ? null
                    : l.fixedCostsPerMonth(
                        amountText(context, monthlyCents(cents, _interval)),
                      ),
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
            DropdownButtonFormField<String?>(
              key: const ValueKey('fixed-cost-payer'),
              initialValue: paidBy,
              decoration: InputDecoration(
                labelText: l.fixedCostPaidBy,
                helperText: paidBy == null
                    ? l.fixedCostNoPayerHint
                    : l.fixedCostPaidByHint,
                helperMaxLines: 2,
              ),
              items: [
                DropdownMenuItem(child: Text(l.fixedCostNoPayer)),
                for (final MapEntry(:key, :value) in people.entries)
                  DropdownMenuItem(value: key, child: Text(value)),
              ],
              onChanged: (v) => setState(() => _paidBy = v),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              // The same icon as an equally split cost in the list.
              secondary: const Icon(Icons.view_week_outlined),
              title: Text(l.fixedCostSplitEqually),
              subtitle: Text(l.fixedCostSplitEquallyHint),
              value: _splitEqually,
              onChanged: (v) => setState(() => _splitEqually = v),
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
