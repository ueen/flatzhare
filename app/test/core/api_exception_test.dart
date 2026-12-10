import 'package:dio/dio.dart';
import 'package:flatzhare/core/api/api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _http(int status, [Object? data]) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    response: Response<Object?>(
      requestOptions: options,
      statusCode: status,
      data: data,
    ),
    type: DioExceptionType.badResponse,
  );
}

void main() {
  test('maps HTTP statuses to kinds', () {
    const cases = {
      401: ApiErrorKind.unauthorized,
      404: ApiErrorKind.notFound,
      409: ApiErrorKind.conflict,
      400: ApiErrorKind.validation,
      422: ApiErrorKind.validation,
      426: ApiErrorKind.updateRequired,
      429: ApiErrorKind.rateLimited,
      500: ApiErrorKind.server,
    };
    cases.forEach((status, kind) {
      expect(ApiException.from(_http(status)).kind, kind, reason: '$status');
    });
  });

  test('reads the error body', () {
    final e = ApiException.from(
      _http(422, {
        'error': {
          'code': 'validation_failed',
          'message': 'A flat code is four words.',
          'field': 'code',
        },
      }),
    );
    expect(e.code, 'validation_failed');
    expect(e.field, 'code');
    expect(e.status, 422);
  });

  test('no response means network', () {
    final e = ApiException.from(
      DioException(
        requestOptions: RequestOptions(path: '/x'),
        type: DioExceptionType.connectionError,
      ),
    );
    expect(e.kind, ApiErrorKind.network);
  });

  test('passes ApiException through and wraps anything else', () {
    const original = ApiException(ApiErrorKind.conflict);
    expect(ApiException.from(original), same(original));
    expect(ApiException.from(StateError('x')).kind, ApiErrorKind.unknown);
  });
}
