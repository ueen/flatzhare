import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/api/generated/export.dart';
import '../../../l10n/app_localizations.dart';
import '../application/session_controller.dart';

/// "Away", "Away until 3 Dec 2026", "Away 1 Dec – 3 Dec 2026", …
String awayLabel(BuildContext context, Member m) {
  final l = AppLocalizations.of(context);
  final fmt = DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag());
  String f(String ymd) => fmt.format(DateTime.parse(ymd));
  final from = m.awayFrom;
  final until = m.awayUntil;
  if (from != null && until != null) {
    return l.memberAwayRange(f(from), f(until));
  }
  if (until != null) return l.memberAwayUntil(f(until));
  if (from != null) return l.memberAwayFrom(f(from));
  return l.memberAway;
}

enum _AwayChoice { open, dates }

String _ymd(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

/// Asks how long [member] is away (until they're back, or between two days)
/// and returns the call to make, or null if the user cancelled. Any member may
/// pause any member, so the dialog always names who it is about.
Future<Future<void> Function()?> askAway(
  BuildContext context,
  SessionController session, {
  required Member member,
}) async {
  final l = AppLocalizations.of(context);
  const compact = ButtonStyle(
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12)),
    // The theme stretches filled buttons; in this row they size to fit.
    minimumSize: WidgetStatePropertyAll(Size(0, 40)),
    visualDensity: VisualDensity.compact,
  );
  final choice = await showDialog<_AwayChoice>(
    context: context,
    builder: (context) => AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      title: Text(l.awayDialogTitleOther(member.name)),
      content: Text(l.awayDialogBodyOther(member.name)),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        // One line, always: shrinks a little on narrow phones before wrapping.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            spacing: 4,
            children: [
              TextButton(
                style: compact,
                onPressed: () => Navigator.pop(context),
                child: Text(l.cancel),
              ),
              TextButton(
                style: compact,
                onPressed: () => Navigator.pop(context, _AwayChoice.dates),
                child: Text(l.awayPickDates),
              ),
              FilledButton.tonal(
                style: compact,
                onPressed: () => Navigator.pop(context, _AwayChoice.open),
                child: Text(l.awayNoDates),
              ),
            ],
          ),
        ),
      ],
    ),
  );
  if (!context.mounted || choice == null) return null;
  if (choice == _AwayChoice.open) return () => session.setAway(member.id);

  final dates = await showDialog<(DateTime?, DateTime)>(
    context: context,
    builder: (_) => const AwayCalendar(),
  );
  if (dates == null) return null;
  final (from, until) = dates;
  return () => session.setAway(
    member.id,
    from: from == null ? null : _ymd(from),
    until: _ymd(until),
  );
}

/// A month calendar for the days away. Leaving is today unless changed, so
/// usually one tap (the day back) is all it takes. Leaving can be up to four
/// weeks back, for whoever forgot to say so: the server then moves their open
/// tasks and drops them from the fairness share of the days already away.
/// Pops `(from, until)`, with `from` null for today.
class AwayCalendar extends StatefulWidget {
  const AwayCalendar({super.key, this.today});

  /// For tests; defaults to the real today.
  final DateTime? today;

  @override
  State<AwayCalendar> createState() => _AwayCalendarState();
}

class _AwayCalendarState extends State<AwayCalendar> {
  late final DateTime _today = DateUtils.dateOnly(
    widget.today ?? DateTime.now(),
  );
  late DateTime _from = _today;
  DateTime? _until;

  /// The next tap sets the day back (usual) or, after tapping "Leaves", the
  /// day leaving.
  bool _settingFrom = false;
  late DateTime _month = DateTime(_today.year, _today.month);

  DateTime get _last => DateTime(_today.year + 2, _today.month, _today.day);

  /// The earliest day leaving can be: the fairness window (4 weeks) back.
  DateTime get _first => DateTime(_today.year, _today.month, _today.day - 27);

  void _tap(DateTime day) => setState(() {
    // A day before today can only be the day leaving; back is today or later.
    if (_settingFrom || day.isBefore(_from) || day.isBefore(_today)) {
      _from = day;
      if (_until != null && _until!.isBefore(day)) _until = null;
      _settingFrom = false;
    } else {
      _until = day;
    }
  });

  void _shift(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ml = MaterialLocalizations.of(context);
    final fmt = DateFormat.MMMEd(
      Localizations.localeOf(context).toLanguageTag(),
    );
    final until = _until;
    final canBack = _month.isAfter(DateTime(_first.year, _first.month));
    final canNext = DateTime(_month.year, _month.month + 1).isBefore(_last);

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      contentPadding: const EdgeInsets.fromLTRB(12, 20, 12, 0),
      content: SizedBox(
        width: 340,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: _End(
                    icon: Icons.luggage_outlined,
                    label: l.awayLeaves,
                    value: _from == _today ? l.awayToday : fmt.format(_from),
                    active: _settingFrom,
                    onTap: () => setState(() => _settingFrom = true),
                  ),
                ),
                Expanded(
                  child: _End(
                    icon: Icons.home_outlined,
                    label: l.awayBackOn,
                    value: until == null ? l.awayPickDay : fmt.format(until),
                    active: !_settingFrom,
                    onTap: () => setState(() => _settingFrom = false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                IconButton(
                  tooltip: ml.previousMonthTooltip,
                  onPressed: canBack ? () => _shift(-1) : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    ml.formatMonthYear(_month),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                IconButton(
                  tooltip: ml.nextMonthTooltip,
                  onPressed: canNext ? () => _shift(1) : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            _MonthGrid(
              month: _month,
              first: _first,
              today: _today,
              last: _last,
              from: _from,
              until: until,
              onTap: _tap,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(88, 40)),
          onPressed: until == null
              ? null
              : () => Navigator.pop<(DateTime?, DateTime)>(context, (
                  _from == _today ? null : _from,
                  until,
                )),
          child: Text(l.save),
        ),
      ],
    );
  }
}

/// "Leaves: Today" / "Back on: Pick a day"; the active one takes the next tap.
class _End extends StatelessWidget {
  const _End({
    required this.icon,
    required this.label,
    required this.value,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: active ? scheme.secondaryContainer : scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          child: Row(
            spacing: 8,
            children: [
              Icon(icon, size: 20, color: active ? scheme.primary : null),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: theme.textTheme.labelSmall),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One month, weeks starting on the locale's first weekday, the days away
/// shaded between two filled ends.
class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.first,
    required this.today,
    required this.last,
    required this.from,
    required this.until,
    required this.onTap,
  });

  final DateTime month;
  final DateTime first;
  final DateTime today;
  final DateTime last;
  final DateTime from;
  final DateTime? until;
  final ValueChanged<DateTime> onTap;

  static const _cell = 40.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ml = MaterialLocalizations.of(context);
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    final offset = DateUtils.firstDayOffset(month.year, month.month, ml);
    final weekdays = [
      for (var i = 0; i < 7; i++)
        ml.narrowWeekdays[(ml.firstDayOfWeekIndex + i) % 7],
    ];
    final cells = <Widget>[
      for (final w in weekdays)
        SizedBox(
          height: 32,
          child: Center(
            child: Text(
              w,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.outline,
              ),
            ),
          ),
        ),
      for (var i = 0; i < offset; i++) const SizedBox(height: _cell),
      for (var d = 1; d <= days; d++)
        _day(context, DateTime(month.year, month.month, d)),
    ];
    while (cells.length % 7 != 0) {
      cells.add(const SizedBox(height: _cell));
    }
    return Column(
      children: [
        for (var r = 0; r < cells.length; r += 7)
          Row(
            children: [
              for (final c in cells.sublist(r, r + 7)) Expanded(child: c),
            ],
          ),
      ],
    );
  }

  Widget _day(BuildContext context, DateTime day) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final end = until;
    final enabled = !day.isBefore(first) && !day.isAfter(last);
    final isEnd = day == from || day == end;
    final inRange =
        end != null && !day.isBefore(from) && !day.isAfter(end) && from != end;
    final band = scheme.secondaryContainer;
    return SizedBox(
      height: _cell,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (inRange)
            Positioned.fill(
              top: 4,
              bottom: 4,
              child: Row(
                children: [
                  Expanded(
                    child: ColoredBox(
                      color: day == from ? Colors.transparent : band,
                    ),
                  ),
                  Expanded(
                    child: ColoredBox(
                      color: day == end ? Colors.transparent : band,
                    ),
                  ),
                ],
              ),
            ),
          SizedBox.square(
            dimension: _cell - 8,
            child: Material(
              shape: const CircleBorder(),
              color: isEnd ? scheme.primary : Colors.transparent,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: enabled ? () => onTap(day) : null,
                child: Center(
                  child: Text(
                    '${day.day}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isEnd
                          ? scheme.onPrimary
                          : enabled
                          ? null
                          : scheme.outline.withValues(alpha: 0.5),
                      fontWeight: day == today ? FontWeight.w700 : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
