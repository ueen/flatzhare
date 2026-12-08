import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../api/api_exception.dart';

/// A localized, user-facing message for any error from a repository.
String errorText(AppLocalizations l, Object error) {
  final e = ApiException.from(error);
  return switch (e.kind) {
    ApiErrorKind.network => l.errorNetwork,
    ApiErrorKind.unauthorized when e.isFlatDeleted => l.errorFlatDeleted,
    ApiErrorKind.unauthorized => l.errorUnauthorized,
    ApiErrorKind.notFound => l.errorNotFound,
    ApiErrorKind.conflict when e.isCodeTaken => l.createCodeTaken,
    ApiErrorKind.conflict when e.isNameTaken || e.isNameUnclaimed =>
      l.errorNameTaken,
    ApiErrorKind.conflict => l.errorConflict,
    ApiErrorKind.validation when e.field == 'join' => l.flatCodeInvalid,
    ApiErrorKind.validation => l.errorValidation,
    ApiErrorKind.rateLimited => l.errorRateLimited,
    ApiErrorKind.updateRequired => l.errorUpdateRequired,
    ApiErrorKind.server => l.errorServer,
  };
}

/// Shows [error] in a small dialog. The app has no toasts: errors are the
/// only thing worth interrupting for, and success is visible on screen.
void showError(BuildContext context, Object error) {
  final l = AppLocalizations.of(context);
  unawaited(
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.error_outline),
        content: Text(errorText(l, error), textAlign: TextAlign.center),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.ok),
          ),
        ],
      ),
    ),
  );
}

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
