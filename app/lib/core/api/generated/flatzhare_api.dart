// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';

import 'clients/system_client.dart';
import 'clients/flat_client.dart';
import 'clients/members_client.dart';
import 'clients/sync_client.dart';
import 'clients/todos_client.dart';
import 'clients/money_client.dart';
import 'clients/cleaning_client.dart';
import 'clients/vault_client.dart';

/// Flatzhare API `v1.0.1`.
///
/// To-dos, cleaning plan, money and shared flat info for a flat share.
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
/// **Sync:** poll `GET /flat/changes?since=<cursor>` (every ~30 s in the foreground). It lists the.
/// scopes that changed since the cursor; fetch only those, then keep the new cursor.
///
/// **Dates:** timestamps are UTC ISO-8601 (`2026-11-27T13:45:00Z`); calendar dates are `YYYY-MM-DD`.
/// in the flat's time zone.
///
class FlatzhareApi {
  FlatzhareApi(Dio dio, {String? baseUrl}) : _dio = dio, _baseUrl = baseUrl;

  final Dio _dio;
  final String? _baseUrl;

  static String get version => '1.0.1';

  SystemClient? _system;
  FlatClient? _flat;
  MembersClient? _members;
  SyncClient? _sync;
  TodosClient? _todos;
  MoneyClient? _money;
  CleaningClient? _cleaning;
  VaultClient? _vault;

  SystemClient get system => _system ??= SystemClient(_dio, baseUrl: _baseUrl);

  FlatClient get flat => _flat ??= FlatClient(_dio, baseUrl: _baseUrl);

  MembersClient get members =>
      _members ??= MembersClient(_dio, baseUrl: _baseUrl);

  SyncClient get sync => _sync ??= SyncClient(_dio, baseUrl: _baseUrl);

  TodosClient get todos => _todos ??= TodosClient(_dio, baseUrl: _baseUrl);

  MoneyClient get money => _money ??= MoneyClient(_dio, baseUrl: _baseUrl);

  CleaningClient get cleaning =>
      _cleaning ??= CleaningClient(_dio, baseUrl: _baseUrl);

  VaultClient get vault => _vault ??= VaultClient(_dio, baseUrl: _baseUrl);
}
