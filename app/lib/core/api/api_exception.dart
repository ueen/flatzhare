import 'package:dio/dio.dart';

/// What can go wrong when talking to the API, in terms the UI cares about.
enum ApiErrorKind {
  network,
  unauthorized,
  notFound,
  conflict,
  validation,
  rateLimited,
  updateRequired,
  server,

  /// Not from the API at all: a bug or a platform error in the app.
  unknown,
}

class ApiException implements Exception {
  const ApiException(
    this.kind, {
    this.code,
    this.message,
    this.field,
    this.status,
  });

  /// Maps any error thrown by the generated client into an [ApiException].
  factory ApiException.from(Object error) {
    if (error is ApiException) return error;
    if (error is! DioException) {
      return ApiException(ApiErrorKind.unknown, message: error.toString());
    }
    final response = error.response;
    if (response == null) {
      return ApiException(ApiErrorKind.network, message: error.message);
    }
    final status = response.statusCode ?? 0;
    final data = response.data;
    final detail = data is Map && data['error'] is Map
        ? (data['error'] as Map).cast<String, Object?>()
        : const <String, Object?>{};
    final kind = switch (status) {
      // 410: the whole flat was deleted; for the app that ends the session too.
      401 || 410 => ApiErrorKind.unauthorized,
      404 => ApiErrorKind.notFound,
      409 => ApiErrorKind.conflict,
      400 || 422 => ApiErrorKind.validation,
      426 => ApiErrorKind.updateRequired,
      429 => ApiErrorKind.rateLimited,
      _ => ApiErrorKind.server,
    };
    return ApiException(
      kind,
      status: status,
      code: detail['code'] as String?,
      message: detail['message'] as String?,
      field: detail['field'] as String?,
    );
  }

  final ApiErrorKind kind;

  /// Machine-readable code from the API (`error.code`), if any.
  final String? code;

  /// The API's English message, for logs; the UI shows localized text instead.
  final String? message;

  /// For validation errors, the offending field.
  final String? field;

  final int? status;

  /// Another flat already has this invitation code: make new words.
  bool get isCodeTaken => code == 'code_taken';

  /// Another current flatmate already has this name.
  bool get isNameTaken => code == 'name_taken';

  /// A flatmate who hasn't joined yet has this name (probably the caller).
  bool get isNameUnclaimed => code == 'name_unclaimed';

  /// The flat this device belonged to was deleted.
  bool get isFlatDeleted => code == 'flat_deleted';

  @override
  String toString() => 'ApiException($kind, $status, $code: $message)';
}

/// Runs an API call and turns whatever it throws into an [ApiException].
Future<T> guardApi<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on Object catch (e) {
    throw ApiException.from(e);
  }
}
