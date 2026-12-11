import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/ui/errors.dart';
import '../../../core/widgets/content_width.dart';
import '../../../l10n/app_localizations.dart';
import '../../flat/application/session_controller.dart';
import '../../flat/presentation/add_flatmate_link.dart';
import '../../sync/application/sync_controller.dart';
import '../data/money_repository.dart';
import '../domain/cents.dart';
import '../domain/cost_split.dart';
import 'cost_split_editor.dart';
import 'expense_sheet.dart' show amountInput;
import 'money_format.dart';

/// How the flat divides the fixed costs that aren't split equally: equally,
/// by room size, by percent or by net income, plus a buffer per person.
Future<void> showFixedSplitSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: ContentWidth.phone),
      builder: (_) => const FixedSplitSheet(),
    );

class FixedSplitSheet extends ConsumerStatefulWidget {
  const FixedSplitSheet({super.key});

  @override
  ConsumerState<FixedSplitSheet> createState() => _FixedSplitSheetState();
}

class _FixedSplitSheetState extends ConsumerState<FixedSplitSheet> {
  /// The split as it was when the sheet opened; its version guards the save.
  late final FixedSplit _before = ref
      .read(moneyOverviewProvider)
      .value!
      .fixedSplit;
  late final _draft = CostSplitDraft(_before.split)..addListener(_changed);
  final _buffer = TextEditingController();
  bool _busy = false;
  bool _tried = false;
  Object? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _draft.fill(context);
    if (_before.bufferCents > 0 && _buffer.text.isEmpty) {
      _buffer.text = amountText(context, _before.bufferCents);
    }
  }

  @override
  void dispose() {
    _draft.dispose();
    _buffer.dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  /// The buffer per person: empty is 0, null when it isn't a valid amount.
  int? get _bufferCents {
    final text = _buffer.text.trim();
    if (text.isEmpty || RegExp(r'^0+([.,]0{1,2})?$').hasMatch(text)) return 0;
    final cents = parseCents(text);
    return cents == null || cents > maxBufferCents ? null : cents;
  }

  Future<void> _save(SplitCheck check) async {
    setState(() => _tried = true);
    final split = check.split;
    final buffer = _bufferCents;
    if (split == null || buffer == null || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(moneyRepositoryProvider)
          .saveFixedSplit(_before, split, buffer);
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
    if (flat == null || overview == null) return const SizedBox.shrink();
    final current = [for (final m in flat.members) m.id];
    final pool = overview.fixedCosts
        .where((c) => c.active && !c.splitEqually)
        .fold(0, (sum, c) => sum + monthlyCents(c.amountCents, c.interval));
    final check = _draft.check(l, current, amountCents: pool > 0 ? pool : null);
    final shares = check.split == null
        ? null
        : splitShares(pool, check.split, current);
    final buffer = _bufferCents ?? 0;
    final each = shares?.values.toSet();
    final error = _error;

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
            Text(l.splitTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              l.fixedSplitIntro(amountText(context, pool)),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            CostSplitEditor(
              draft: _draft,
              check: check,
              names: {for (final m in flat.members) m.id: m.name},
              shares: shares,
              amountCents: pool > 0 ? pool : null,
              bufferCents: buffer,
              showErrors: _tried,
              equalPicker: each == null || each.isEmpty || pool == 0
                  ? null
                  : Text(
                      l.fixedSplitEqualPreview(
                        amountText(context, each.first + buffer),
                      ),
                      style: theme.textTheme.bodyMedium,
                    ),
            ),
            // Someone missing from the list: add them here and fill in their
            // room, percent or income right away.
            AddFlatmateLink(
              onAdded: () => ref.read(syncControllerProvider).syncAll(),
            ),
            const SizedBox(height: 16),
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
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(
                errorText(l, error),
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(112, 48)),
                onPressed: _busy ? null : () => _save(check),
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
      ),
    );
  }
}
