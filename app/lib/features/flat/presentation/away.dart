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

/// Asks how long [member] is away (open-ended or a date range) and returns
/// the call to make, or null if the user cancelled. Any member may pause any
/// member, so the wording switches between "you" and the member's name.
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
          onPressed: () => Navigator.pop(context, _AwayChoice.open),
          child: Text(l.awayNoDates),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _AwayChoice.dates),
          child: Text(l.awayPickDates),
        ),
      ],
    ),
  );
  if (!context.mounted || choice == null) return null;
  if (choice == _AwayChoice.open) return () => session.setAway(member.id);

  final today = DateUtils.dateOnly(DateTime.now());
  final range = await showDateRangePicker(
    context: context,
    firstDate: today,
    lastDate: today.add(const Duration(days: 365 * 2)),
  );
  if (range == null) return null;
  return () => session.setAway(
    member.id,
    from: _ymd(range.start),
    until: _ymd(range.end),
  );
}
