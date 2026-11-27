// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';

import 'clients/system_client.dart';
import 'clients/flat_client.dart';
import 'clients/members_client.dart';

/// Flatzhare API `v1.0.0`.
///
/// To-dos, cleaning plan, money and a shared vault for a flat share.
///
/// Single source of truth for the Flatzhare API. The Dart client in `app/lib/core/api/generated`.
/// is generated from this file (`swagger_parser`), never edited by hand.
///
/// **Auth:** joining or creating a flat returns a member token. Send it on every call as.
/// `Authorization: Bearer <token>`. There are no accounts.
///
/// **App version:** clients send `X-Flatzhare-App-Version: <semver>`. If it is older than the.
/// server's minimum, every call answers `426` with error code `app_update_required`.
///
/// **Concurrency:** mutable resources carry a `version`. Send it as `If-Match` on updates;.
/// a stale version answers `409 conflict`, and the client refreshes.
///
/// **Dates:** timestamps are UTC ISO-8601 (`2026-11-27T13:45:00Z`); calendar dates are `YYYY-MM-DD`.
/// in the flat's time zone.
///
class FlatzhareApi {
  FlatzhareApi(Dio dio, {String? baseUrl}) : _dio = dio, _baseUrl = baseUrl;

  final Dio _dio;
  final String? _baseUrl;

  static String get version => '1.0.0';

  SystemClient? _system;
  FlatClient? _flat;
  MembersClient? _members;

  SystemClient get system => _system ??= SystemClient(_dio, baseUrl: _baseUrl);

  FlatClient get flat => _flat ??= FlatClient(_dio, baseUrl: _baseUrl);

  MembersClient get members =>
      _members ??= MembersClient(_dio, baseUrl: _baseUrl);
}
