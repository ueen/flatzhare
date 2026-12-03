import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../core/api/generated/export.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/cents.dart';
import '../domain/cost_split.dart';
import 'expense_sheet.dart' show amountInput;
import 'money_format.dart';

/// The numbers a split mode asks for, one per member.
enum SplitField { room, factor, percent, income }

/// What the split section of the fixed-cost sheet holds while editing: the
/// mode and one text field per member for the number that mode needs.
/// Fields of other modes keep their text, so switching back and forth loses
/// nothing.
class CostSplitDraft extends ChangeNotifier {
  CostSplitDraft(CostSplit? split)
    : _initial = split,
      _mode = switch (split?.mode) {
        null || CostSplitMode.$unknown => CostSplitMode.equal,
        final mode => mode,
      },
      _factors = split?.members.any((m) => m.factor != 1) ?? false;

  final CostSplit? _initial;
  final equalShare = TextEditingController();
  final _fields = <(SplitField, String), TextEditingController>{};
  bool _filled = false;

  CostSplitMode get mode => _mode;
  CostSplitMode _mode;
  set mode(CostSplitMode value) {
    _mode = value;
    notifyListeners();
  }

  /// Whether the per-room factors show (area mode). Off = every factor is 1.
  bool get factors => _factors;
  bool _factors;
  set factors(bool value) {
    _factors = value;
    notifyListeners();
  }

  TextEditingController field(SplitField f, String memberId) =>
      _fields.putIfAbsent((f, memberId), () {
        final c = TextEditingController();
        c.addListener(notifyListeners);
        return c;
      });

  /// Fills the fields from the saved split, in the reader's number format.
  /// Needs a context for the locale, so the sheet calls it once it has one.
  void fill(BuildContext context) {
    if (_filled) return;
    _filled = true;
    final split = _initial;
    equalShare.text = '${split?.equalSharePct ?? 50}';
    equalShare.addListener(notifyListeners);
    if (split == null) return;
    final locale = Localizations.localeOf(context).toString();
    String decimal(num v) =>
        NumberFormat.decimalPatternDigits(locale: locale, decimalDigits: 2)
            .format(v)
            .replaceAll(RegExp(r'[^\d.,]'), '')
            .replaceFirst(RegExp(r'[.,]?0+$'), '');
    for (final m in split.members) {
      final id = m.memberId;
      if (m.roomM2 case final v?) field(SplitField.room, id).text = decimal(v);
      if (m.factor != 1) field(SplitField.factor, id).text = decimal(m.factor);
      if (m.percent case final v?) {
        field(SplitField.percent, id).text = decimal(v);
      }
      if (m.netIncomeCents case final v?) {
        field(SplitField.income, id).text = v == 0
            ? '0'
            : amountText(context, v);
      }
    }
  }

  @override
  void dispose() {
    equalShare.dispose();
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  /// Reads the fields for [memberIds] (the flat's current members, in display
  /// order). Empty fields leave that person out.
  SplitCheck check(AppLocalizations l, List<String> memberIds) {
    final errors = <(SplitField, String), String>{};
    if (_mode == CostSplitMode.equal) {
      return const SplitCheck(
        split: CostSplit(mode: CostSplitMode.equal, members: []),
      );
    }
    var equalPct = 50;
    String? equalShareError;
    if (_mode == CostSplitMode.area) {
      final pct = parseDecimal(equalShare.text, decimals: 0);
      if (pct == null || pct > 100) {
        equalShareError = l.splitEqualShareInvalid;
      } else {
        equalPct = pct.toInt();
      }
    }

    final members = <CostSplitMember>[];
    var basisPoints = 0;
    for (final id in memberIds) {
      String text(SplitField f) => _fields[(f, id)]?.text.trim() ?? '';
      switch (_mode) {
        case CostSplitMode.area:
          if (text(SplitField.room).isEmpty) continue;
          final room = parseDecimal(text(SplitField.room), decimals: 1);
          if (room == null || room > maxRoomM2) {
            errors[(SplitField.room, id)] = l.splitRoomInvalid;
            continue;
          }
          num factor = 1;
          if (_factors && text(SplitField.factor).isNotEmpty) {
            final f = parseDecimal(text(SplitField.factor), decimals: 2);
            if (f == null || f < 0.01 || f > 10) {
              errors[(SplitField.factor, id)] = l.splitFactorInvalid;
              continue;
            }
            factor = f;
          }
          members.add(
            CostSplitMember(memberId: id, roomM2: room, factor: factor),
          );
        case CostSplitMode.percent:
          if (text(SplitField.percent).isEmpty) continue;
          final p = parseDecimal(text(SplitField.percent), decimals: 2);
          if (p == null || p > 100) {
            errors[(SplitField.percent, id)] = l.splitPercentInvalid;
            continue;
          }
          basisPoints += decimalUnits(p, 100);
          members.add(CostSplitMember(memberId: id, percent: p));
        default:
          final raw = text(SplitField.income);
          if (raw.isEmpty) continue;
          final cents = RegExp(r'^0+([.,]0{1,2})?$').hasMatch(raw)
              ? 0
              : parseCents(raw);
          if (cents == null || cents > maxIncomeCents) {
            errors[(SplitField.income, id)] = l.splitIncomeInvalid;
            continue;
          }
          members.add(CostSplitMember(memberId: id, netIncomeCents: cents));
      }
    }

    String? error;
    if (errors.isEmpty && members.isEmpty) {
      error = l.splitNobody;
    } else if (_mode == CostSplitMode.percent &&
        errors.isEmpty &&
        basisPoints != 10000) {
      error = l.splitPercentTotal;
    }
    final ok = errors.isEmpty && error == null && equalShareError == null;
    return SplitCheck(
      split: ok
          ? CostSplit(mode: _mode, equalSharePct: equalPct, members: members)
          : null,
      // A sum that's still off is only an error on save; before that the
      // running total says enough.
      fieldErrors: errors,
      equalShareError: equalShareError,
      error: error,
      percentTotal: basisPoints,
    );
  }
}

/// The outcome of [CostSplitDraft.check]: the split when everything is in
/// order, else what's wrong.
class SplitCheck {
  const SplitCheck({
    this.split,
    this.fieldErrors = const {},
    this.equalShareError,
    this.error,
    this.percentTotal = 0,
  });

  final CostSplit? split;
  final Map<(SplitField, String), String> fieldErrors;
  final String? equalShareError;
  final String? error;

  /// Percent mode: the entered percentages in basis points (10000 = 100 %).
  final int percentTotal;
}

/// Picks the mode and asks for each member's number. [names] maps the flat's
/// current members (in display order) to their names. [shares] is the
/// preview, shown next to each person.
class CostSplitEditor extends StatelessWidget {
  const CostSplitEditor({
    super.key,
    required this.draft,
    required this.check,
    required this.names,
    required this.shares,
    required this.showErrors,
    required this.equalPicker,
  });

  final CostSplitDraft draft;
  final SplitCheck check;
  final Map<String, String> names;
  final Map<String, int>? shares;
  final bool showErrors;

  /// The "Shared by everyone" switch and chips of equal mode.
  final Widget equalPicker;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final mode = draft.mode;
    final percentOff =
        mode == CostSplitMode.percent && check.percentTotal != 10000;

    Widget row(String id) {
      Widget input(SplitField f, {required String label, String? suffix}) {
        final income = f == SplitField.income;
        return TextField(
          controller: draft.field(f, id),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            if (income)
              amountInput
            else
              FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
          ],
          decoration: InputDecoration(
            isDense: true,
            labelText: label,
            suffixText: suffix,
            errorText: check.fieldErrors[(f, id)],
            errorMaxLines: 2,
          ),
        );
      }

      final share = shares?[id];
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  names[id] ?? id,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: switch (mode) {
                CostSplitMode.area => input(
                  SplitField.room,
                  label: l.splitRoomLabel,
                  suffix: 'm²',
                ),
                CostSplitMode.percent => input(
                  SplitField.percent,
                  label: l.splitPercentLabel,
                  suffix: '%',
                ),
                _ => input(SplitField.income, label: l.splitIncomeLabel),
              },
            ),
            if (mode == CostSplitMode.area && draft.factors) ...[
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: input(SplitField.factor, label: l.splitFactorLabel),
              ),
            ],
            const SizedBox(width: 12),
            SizedBox(
              width: 80,
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  share == null ? '' : amountText(context, share),
                  textAlign: TextAlign.end,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: share == 0
                        ? theme.colorScheme.onSurfaceVariant
                        : null,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.splitTitle, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in CostSplitMode.$valuesDefined)
              ChoiceChip(
                label: Text(splitModeText(l, m)),
                selected: mode == m,
                onSelected: (_) => draft.mode = m,
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(switch (mode) {
          CostSplitMode.area => l.splitAreaHint,
          CostSplitMode.percent => l.splitPercentHint,
          CostSplitMode.income => l.splitIncomeHint,
          _ => l.splitEqualHint,
        }, style: muted),
        if (mode == CostSplitMode.equal) ...[
          const SizedBox(height: 4),
          equalPicker,
        ] else ...[
          if (mode == CostSplitMode.area) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 120,
                  child: TextField(
                    controller: draft.equalShare,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      isDense: true,
                      labelText: l.splitEqualShareLabel,
                      suffixText: '%',
                      errorText: check.equalShareError,
                      errorMaxLines: 2,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(l.splitEqualShareHint, style: muted),
                  ),
                ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.splitFactorsSwitch),
              subtitle: Text(l.splitFactorsHint),
              value: draft.factors,
              onChanged: (v) => draft.factors = v,
            ),
          ],
          for (final id in names.keys) row(id),
          const SizedBox(height: 12),
          if (mode == CostSplitMode.percent)
            Text(
              l.splitPercentSum(
                NumberFormat.decimalPatternDigits(
                  locale: Localizations.localeOf(context).toString(),
                  decimalDigits: 2,
                ).format(check.percentTotal / 100),
              ),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: percentOff && showErrors
                    ? theme.colorScheme.error
                    : null,
              ),
            ),
          Text(l.splitLeaveEmpty, style: muted),
          if (mode == CostSplitMode.income) ...[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.visibility_outlined,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(l.splitIncomePrivacy, style: muted)),
              ],
            ),
          ],
          if (showErrors && check.error != null) ...[
            const SizedBox(height: 8),
            Text(
              check.error!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ],
        ],
      ],
    );
  }
}

/// "Equally", "By room size", … for chips and the list.
String splitModeText(AppLocalizations l, CostSplitMode mode) => switch (mode) {
  CostSplitMode.area => l.splitModeArea,
  CostSplitMode.percent => l.splitModePercent,
  CostSplitMode.income => l.splitModeIncome,
  _ => l.splitModeEqual,
};
