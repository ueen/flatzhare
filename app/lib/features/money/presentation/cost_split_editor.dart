import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../core/api/generated/export.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/cents.dart';
import '../domain/cost_split.dart';
import 'expense_sheet.dart' show amountInput;
import 'money_format.dart';

/// The numbers a split mode asks for, one per member. In area mode a share
/// can also be set by hand, as a percent of the whole amount or as an amount.
enum SplitField { room, areaPercent, areaAmount, percent, income }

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
      };

  final CostSplit? _initial;
  final equalShare = TextEditingController();

  /// The whole flat in m², when the common space comes from the flat size.
  final totalArea = TextEditingController();
  final _fields = <(SplitField, String), TextEditingController>{};
  bool _filled = false;

  /// Area mode: whether the common space comes from the flat's total area
  /// rather than a percent.
  bool get useTotalArea => _useTotalArea;
  late bool _useTotalArea = _initial?.totalAreaM2 != null;
  set useTotalArea(bool value) {
    _useTotalArea = value;
    notifyListeners();
  }

  CostSplitMode get mode => _mode;
  CostSplitMode _mode;
  set mode(CostSplitMode value) {
    _mode = value;
    notifyListeners();
  }

  TextEditingController field(SplitField f, String memberId) =>
      _fields.putIfAbsent((f, memberId), () {
        final c = TextEditingController();
        c.addListener(() {
          // One field decides someone's share in area mode: the room, a
          // percent or an amount. Typing one clears the others, which then
          // show what it works out to. With the flat's total area the room
          // also sizes the common space, so it stays.
          if (c.text.trim().isNotEmpty) {
            final others = switch (f) {
              SplitField.room when !_useTotalArea => [
                SplitField.areaPercent,
                SplitField.areaAmount,
              ],
              SplitField.areaPercent => [
                SplitField.areaAmount,
                if (!_useTotalArea) SplitField.room,
              ],
              SplitField.areaAmount => [
                SplitField.areaPercent,
                if (!_useTotalArea) SplitField.room,
              ],
              _ => const <SplitField>[],
            };
            for (final o in others) {
              _fields[(o, memberId)]?.clear();
            }
          }
          notifyListeners();
        });
        return c;
      });

  /// Whether [memberId]'s share is set by hand (area mode).
  bool handSet(String memberId) => driver(memberId) != SplitField.room;

  /// Area mode: the field that decides [memberId]'s share. The room size,
  /// unless a percent or an amount is typed in.
  SplitField driver(String memberId) {
    bool typed(SplitField f) =>
        (_fields[(f, memberId)]?.text.trim() ?? '').isNotEmpty;
    if (typed(SplitField.areaPercent)) return SplitField.areaPercent;
    if (typed(SplitField.areaAmount)) return SplitField.areaAmount;
    return SplitField.room;
  }

  /// Fills the fields from the saved split, in the reader's number format.
  /// Needs a context for the locale, so the sheet calls it once it has one.
  void fill(BuildContext context) {
    if (_filled) return;
    _filled = true;
    final split = _initial;
    equalShare.text = '${split?.equalSharePct ?? 50}';
    equalShare.addListener(notifyListeners);
    totalArea.addListener(notifyListeners);
    if (split == null) return;
    final locale = Localizations.localeOf(context).toString();
    String decimal(num v) =>
        NumberFormat.decimalPatternDigits(locale: locale, decimalDigits: 2)
            .format(v)
            .replaceAll(RegExp(r'[^\d.,]'), '')
            .replaceFirst(RegExp(r'[.,]?0+$'), '');
    if (split.totalAreaM2 case final v?) totalArea.text = decimal(v);
    final area = split.mode == CostSplitMode.area;
    for (final m in split.members) {
      final id = m.memberId;
      if (m.roomM2 case final v? when !area || v != 0 || !_pinned(m)) {
        field(SplitField.room, id).text = decimal(v);
      }
      if (m.percent case final v?) {
        field(area ? SplitField.areaPercent : SplitField.percent, id).text =
            decimal(v);
      }
      if (m.amountCents case final v? when area) {
        field(SplitField.areaAmount, id).text = v == 0
            ? '0'
            : amountText(context, v);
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
    totalArea.dispose();
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  static bool _pinned(CostSplitMember m) =>
      m.percent != null || m.amountCents != null;

  /// Reads the fields for [memberIds] (the flat's current members, in display
  /// order). Empty fields leave that person out. [amountCents] is the cost's
  /// amount, to check shares set by hand against (skipped while unknown).
  SplitCheck check(
    AppLocalizations l,
    List<String> memberIds, {
    int? amountCents,
  }) {
    final errors = <(SplitField, String), String>{};
    if (_mode == CostSplitMode.equal) {
      return const SplitCheck(
        split: CostSplit(
          mode: CostSplitMode.equal,
          totalAreaM2: null,
          members: [],
        ),
      );
    }
    var equalPct = _initial?.equalSharePct ?? 50;
    num? total;
    String? equalShareError;
    String? totalAreaError;
    if (_mode == CostSplitMode.area) {
      final pct = parseDecimal(equalShare.text, decimals: 0);
      if (pct != null && pct <= 100) {
        equalPct = pct.toInt();
      } else if (!_useTotalArea) {
        equalShareError = l.splitEqualShareInvalid;
      }
      if (_useTotalArea) {
        total = parseDecimal(totalArea.text, decimals: 1);
        if (total == null || total <= 0 || total > maxFlatAreaM2) {
          totalAreaError = l.splitTotalAreaInvalid;
          total = null;
        }
      }
    }

    final members = <CostSplitMember>[];
    var basisPoints = 0;
    for (final id in memberIds) {
      String text(SplitField f) => _fields[(f, id)]?.text.trim() ?? '';
      switch (_mode) {
        case CostSplitMode.area:
          final roomText = text(SplitField.room);
          final percentText = text(SplitField.areaPercent);
          final amountRaw = text(SplitField.areaAmount);
          if (roomText.isEmpty && percentText.isEmpty && amountRaw.isEmpty) {
            continue;
          }
          final room = roomText.isEmpty
              ? 0
              : parseDecimal(roomText, decimals: 1);
          if (room == null || room > maxRoomM2) {
            errors[(SplitField.room, id)] = l.splitRoomInvalid;
          }
          num? percent;
          if (percentText.isNotEmpty) {
            percent = parseDecimal(percentText, decimals: 2);
            if (percent == null || percent > 100) {
              errors[(SplitField.areaPercent, id)] = l.splitPercentInvalid;
            }
          }
          int? cents;
          if (amountRaw.isNotEmpty) {
            cents = _zero.hasMatch(amountRaw) ? 0 : parseCents(amountRaw);
            if (cents == null || cents > maxCents) {
              errors[(SplitField.areaAmount, id)] = l.amountInvalid;
            }
          }
          if (room == null ||
              (percentText.isNotEmpty && percent == null) ||
              (amountRaw.isNotEmpty && cents == null)) {
            continue;
          }
          if (roomText.isEmpty && percent == null && cents == null) continue;
          members.add(
            CostSplitMember(
              memberId: id,
              roomM2: room,
              percent: cents == null ? percent : null,
              amountCents: cents,
            ),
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
          final cents = _zero.hasMatch(raw) ? 0 : parseCents(raw);
          if (cents == null || cents > maxIncomeCents) {
            errors[(SplitField.income, id)] = l.splitIncomeInvalid;
            continue;
          }
          members.add(CostSplitMember(memberId: id, netIncomeCents: cents));
      }
    }

    String? error;
    String? handSetError;
    if (errors.isEmpty && members.isEmpty) {
      error = l.splitNobody;
    } else if (_mode == CostSplitMode.percent &&
        errors.isEmpty &&
        basisPoints != 10000) {
      error = l.splitPercentTotal;
    } else if (_mode == CostSplitMode.area &&
        errors.isEmpty &&
        amountCents != null) {
      handSetError = _checkHandSet(l, amountCents, members);
    }
    final ok =
        errors.isEmpty &&
        error == null &&
        handSetError == null &&
        equalShareError == null &&
        totalAreaError == null;
    return SplitCheck(
      split: ok
          ? CostSplit(
              mode: _mode,
              equalSharePct: equalPct,
              totalAreaM2: total,
              members: members,
            )
          : null,
      // A sum that's still off is only an error on save; before that the
      // running total says enough.
      fieldErrors: errors,
      equalShareError: equalShareError,
      totalAreaError: totalAreaError,
      error: error ?? handSetError,
      errorNow: handSetError != null,
      percentTotal: basisPoints,
    );
  }

  static final _zero = RegExp(r'^0+([.,]0{1,2})?$');

  /// The API's `check_hand_set_shares`: what's set by hand can't be more than
  /// the amount, and if everyone is set by hand it has to add up.
  static String? _checkHandSet(
    AppLocalizations l,
    int amount,
    List<CostSplitMember> members,
  ) {
    var fixed = 0;
    var basisPoints = 0;
    var byRoom = false;
    for (final m in members) {
      if (m.amountCents case final cents?) {
        fixed += cents;
      } else if (m.percent case final p?) {
        basisPoints += decimalUnits(p, 100);
      } else {
        byRoom = true;
      }
    }
    final handSet = fixed + handSetPercentCents(amount, basisPoints);
    if (handSet > amount) return l.splitHandSetTooMuch;
    if (!byRoom && handSet != amount) return l.splitHandSetAll;
    return null;
  }
}

/// The outcome of [CostSplitDraft.check]: the split when everything is in
/// order, else what's wrong.
class SplitCheck {
  const SplitCheck({
    this.split,
    this.fieldErrors = const {},
    this.equalShareError,
    this.totalAreaError,
    this.error,
    this.errorNow = false,
    this.percentTotal = 0,
  });

  final CostSplit? split;
  final Map<(SplitField, String), String> fieldErrors;
  final String? equalShareError;
  final String? totalAreaError;
  final String? error;

  /// Whether [error] shows right away rather than only after a save attempt.
  final bool errorNow;

  /// Percent mode: the entered percentages in basis points (10000 = 100 %).
  final int percentTotal;
}

/// Picks the mode and asks for each member's number. [names] maps the flat's
/// current members (in display order) to their names. [shares] is the
/// preview without the buffer; [bufferCents] is added where a total shows,
/// for those who pay something. [amountCents] lets area mode show each share
/// as a percent.
class CostSplitEditor extends StatelessWidget {
  const CostSplitEditor({
    super.key,
    required this.draft,
    required this.check,
    required this.names,
    required this.shares,
    required this.showErrors,
    this.equalPicker,
    this.amountCents,
    this.bufferCents = 0,
  });

  final CostSplitDraft draft;
  final SplitCheck check;
  final Map<String, String> names;
  final Map<String, int>? shares;
  final bool showErrors;
  final int? amountCents;
  final int bufferCents;

  /// Shown under the hint in equal mode, e.g. what everyone pays.
  final Widget? equalPicker;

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
    final percentFormat = NumberFormat.decimalPatternDigits(
      locale: Localizations.localeOf(context).toString(),
      decimalDigits: 2,
    );

    Widget input(
      String id,
      SplitField f, {
      required String label,
      String? suffix,
      String? hint,
      bool decides = false,
    }) {
      final money = f == SplitField.income || f == SplitField.areaAmount;
      final scheme = theme.colorScheme;
      final edge = OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.primary, width: 1.5),
      );
      return TextField(
        key: ValueKey('split-${f.name}-$id'),
        controller: draft.field(f, id),
        style: decides ? const TextStyle(fontWeight: FontWeight.w600) : null,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          if (money)
            amountInput
          else
            FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
        ],
        decoration: InputDecoration(
          isDense: true,
          labelText: label,
          // The computed value shows as a hint, so the label stays up.
          floatingLabelBehavior: hint == null
              ? null
              : FloatingLabelBehavior.always,
          hintText: hint,
          suffixText: suffix,
          errorText: check.fieldErrors[(f, id)],
          errorMaxLines: 2,
          // The field that decides the share stands out, so it's clear
          // what to type and what follows from it.
          filled: true,
          fillColor: decides
              ? scheme.primaryContainer.withValues(alpha: 0.7)
              : null,
          enabledBorder: decides ? edge : null,
          labelStyle: decides
              ? TextStyle(color: scheme.primary, fontWeight: FontWeight.w600)
              : null,
        ),
      );
    }

    Widget name(String id) => Text(
      names[id] ?? id,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodyLarge,
    );

    Widget shareText(int? share) => Text(
      share == null
          ? ''
          : amountText(context, share + (share > 0 ? bufferCents : 0)),
      textAlign: TextAlign.end,
      style: theme.textTheme.bodyLarge?.copyWith(
        color: share == 0 ? theme.colorScheme.onSurfaceVariant : null,
      ),
    );

    /// Area mode: name and share on one line, then room, % and amount. The
    /// % and amount fields are empty unless set by hand and show the
    /// computed share as a hint.
    Widget areaRow(String id) {
      final share = shares?[id];
      final amount = amountCents;
      final decides = draft.driver(id);
      final handSet = decides != SplitField.room;
      return Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: name(id)),
                if (handSet)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(l.splitSetByHand, style: muted),
                  ),
                if (bufferCents > 0)
                  SizedBox(width: 96, child: shareText(share)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: input(
                    id,
                    SplitField.room,
                    label: l.splitRoomLabel,
                    suffix: 'm²',
                    decides: decides == SplitField.room,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: input(
                    id,
                    SplitField.areaPercent,
                    label: l.splitPercentLabel,
                    suffix: '%',
                    decides: decides == SplitField.areaPercent,
                    hint: share == null || amount == null || amount == 0
                        ? null
                        : percentFormat.format(share * 100 / amount),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: input(
                    id,
                    SplitField.areaAmount,
                    label: l.splitAmountLabel,
                    decides: decides == SplitField.areaAmount,
                    hint: share == null ? null : amountText(context, share),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    Widget row(String id) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: name(id),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: mode == CostSplitMode.percent
                ? input(
                    id,
                    SplitField.percent,
                    label: l.splitPercentLabel,
                    suffix: '%',
                  )
                : input(id, SplitField.income, label: l.splitIncomeLabel),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 80,
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: shareText(shares?[id]),
            ),
          ),
        ],
      ),
    );

    /// Equal mode: just the name and what they pay.
    Widget equalRow(String id) => Padding(
      key: ValueKey('equal-row-$id'),
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          Expanded(child: name(id)),
          const SizedBox(width: 12),
          SizedBox(width: 96, child: shareText(shares?[id])),
        ],
      ),
    );

    final showError = check.error != null && (showErrors || check.errorNow);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
          if (equalPicker case final picker?) ...[
            const SizedBox(height: 8),
            picker,
          ],
          // Everyone who shares, so a missing flatmate stands out.
          const SizedBox(height: 4),
          for (final id in names.keys) equalRow(id),
        ] else ...[
          if (mode == CostSplitMode.area) ...[
            const SizedBox(height: 16),
            _CommonSpace(draft: draft, check: check),
            const SizedBox(height: 20),
            Text(l.splitRoomsTitle, style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(l.splitHandSetHint, style: muted),
          ],
          for (final id in names.keys)
            mode == CostSplitMode.area ? areaRow(id) : row(id),
          const SizedBox(height: 12),
          if (mode == CostSplitMode.percent)
            Text(
              [
                l.splitPercentSum(
                  percentFormat.format(check.percentTotal / 100),
                ),
                if (percentOff && check.percentTotal < 10000)
                  l.splitPercentLeft(
                    percentFormat.format((10000 - check.percentTotal) / 100),
                  )
                else if (percentOff)
                  l.splitPercentOver(
                    percentFormat.format((check.percentTotal - 10000) / 100),
                  ),
              ].join(', '),
              key: const ValueKey('split-percent-sum'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: percentOff && (showErrors || check.percentTotal > 0)
                    ? theme.colorScheme.error
                    : null,
              ),
            ),
          Text(
            mode == CostSplitMode.area
                ? l.splitAreaLeaveEmpty
                : l.splitLeaveEmpty,
            style: muted,
          ),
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
          if (showError) ...[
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

/// Area mode: the common space shared equally, as a percent or worked out
/// from the size of the whole flat.
class _CommonSpace extends StatelessWidget {
  const _CommonSpace({required this.draft, required this.check});

  final CostSplitDraft draft;
  final SplitCheck check;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final locale = Localizations.localeOf(context).toString();
    final byArea = draft.useTotalArea;
    final split = check.split;
    String? computed;
    if (byArea && split != null && split.totalAreaM2 != null) {
      final (common, of) = commonSpace(split);
      computed = l.splitCommonFromArea(
        NumberFormat.decimalPatternDigits(
          locale: locale,
          decimalDigits: 1,
        ).format(common / 10).replaceFirst(RegExp(r'[.,]0$'), ''),
        NumberFormat.decimalPatternDigits(
          locale: locale,
          decimalDigits: 0,
        ).format(common * 100 / of),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.splitCommonTitle, style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(l.splitCommonHint, style: muted),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(l.splitCommonByPercent)),
              ButtonSegment(value: true, label: Text(l.splitCommonByArea)),
            ],
            selected: {byArea},
            showSelectedIcon: false,
            onSelectionChanged: (s) => draft.useTotalArea = s.first,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 140,
              child: byArea
                  ? TextField(
                      key: const ValueKey('totalArea'),
                      controller: draft.totalArea,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                      ],
                      decoration: InputDecoration(
                        isDense: true,
                        labelText: l.splitTotalAreaLabel,
                        suffixText: 'm²',
                        errorText: check.totalAreaError,
                        errorMaxLines: 2,
                      ),
                    )
                  : TextField(
                      key: const ValueKey('equalShare'),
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
                child: Text(
                  byArea ? computed ?? '' : l.splitEqualShareHint,
                  style: muted,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
