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

/// Asks how long [member] is away (until they're back, the default, or until
/// a date) and returns the call to make, or null if the user cancelled. Any
/// member may pause any member, so the wording switches between "you" and the
/// member's name.
Future<Future<void> Function()?> askAway(
  BuildContext context,
  SessionController session, {
  required Member member,
  required bool isMe,
}) async {
  final l = AppLocalizations.of(context);
  final choice = await showDialog<_AwayChoice>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(
        isMe ? l.awayDialogTitle : l.awayDialogTitleOther(member.name),
      ),
      content: Text(
        isMe ? l.awayDialogBody : l.awayDialogBodyOther(member.name),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _AwayChoice.dates),
          child: Text(l.awayPickDates),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _AwayChoice.open),
          child: Text(l.awayNoDates),
        ),
      ],
    ),
  );
  if (!context.mounted || choice == null) return null;
  if (choice == _AwayChoice.open) return () => session.setAway(member.id);

  final dates = await showDialog<(DateTime?, DateTime)>(
    context: context,
    builder: (_) => const AwayDatesDialog(),
  );
  if (dates == null) return null;
  final (from, until) = dates;
  return () => session.setAway(
    member.id,
    from: from == null ? null : _ymd(from),
    until: _ymd(until),
  );
}

/// The way back: usually only the "until" day is picked; leaving is today
/// unless changed. Pops `(from, until)`, with `from` null for today.
class AwayDatesDialog extends StatefulWidget {
  const AwayDatesDialog({super.key});

  @override
  State<AwayDatesDialog> createState() => _AwayDatesDialogState();
}

class _AwayDatesDialogState extends State<AwayDatesDialog> {
  final _today = DateUtils.dateOnly(DateTime.now());
  late DateTime _from = _today;
  DateTime? _until;

  DateTime get _last => _today.add(const Duration(days: 365 * 2));

  Future<void> _pickFrom() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _from,
      firstDate: _today,
      lastDate: _last,
    );
    if (picked == null) return;
    setState(() {
      _from = picked;
      if (_until != null && _until!.isBefore(picked)) _until = null;
    });
  }

  Future<void> _pickUntil() async {
    final start = _from.add(const Duration(days: 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: _until ?? start.add(const Duration(days: 6)),
      firstDate: _from,
      lastDate: _last,
    );
    if (picked != null) setState(() => _until = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final fmt = DateFormat.yMMMEd(
      Localizations.localeOf(context).toLanguageTag(),
    );
    final until = _until;
    return AlertDialog(
      title: Text(l.awayDatesTitle),
      contentPadding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.flight_takeoff),
            title: Text(l.awayLeaves),
            subtitle: Text(_from == _today ? l.awayToday : fmt.format(_from)),
            trailing: const Icon(Icons.edit_calendar_outlined),
            onTap: _pickFrom,
          ),
          ListTile(
            leading: Icon(Icons.flight_land, color: scheme.primary),
            title: Text(l.awayBackOn),
            subtitle: Text(
              until == null ? l.awayPickDay : fmt.format(until),
              style: until == null ? TextStyle(color: scheme.primary) : null,
            ),
            trailing: const Icon(Icons.edit_calendar_outlined),
            onTap: _pickUntil,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        FilledButton(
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
