import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../api/api_exception.dart';

/// A localized, user-facing message for any error from a repository.
String errorText(AppLocalizations l, Object error) {
  final e = ApiException.from(error);
  return switch (e.kind) {
    ApiErrorKind.network => l.errorNetwork,
    ApiErrorKind.unauthorized => l.errorUnauthorized,
    ApiErrorKind.notFound => l.errorNotFound,
    ApiErrorKind.conflict when e.isCodeExpired => l.createCodeExpired,
    ApiErrorKind.conflict => l.errorConflict,
    ApiErrorKind.validation when e.field == 'code' => l.flatCodeInvalid,
    ApiErrorKind.validation => l.errorValidation,
    ApiErrorKind.rateLimited => l.errorRateLimited,
    ApiErrorKind.updateRequired => l.errorUpdateRequired,
    ApiErrorKind.server => l.errorServer,
  };
}

void showSnack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

void showError(BuildContext context, Object error) =>
    showSnack(context, errorText(AppLocalizations.of(context), error));

/// A yes/no dialog. Returns true only when the user confirms.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
  bool destructive = false,
}) async {
  final l = AppLocalizations.of(context);
  final scheme = Theme.of(context).colorScheme;
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: destructive
              ? TextButton.styleFrom(foregroundColor: scheme.error)
              : null,
          child: Text(action),
        ),
      ],
    ),
  );
  return result ?? false;
}
