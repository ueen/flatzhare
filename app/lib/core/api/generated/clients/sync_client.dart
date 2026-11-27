// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/changes.dart';

part 'sync_client.g.dart';

@RestApi()
abstract class SyncClient {
  factory SyncClient(Dio dio, {String? baseUrl}) = _SyncClient;

  /// What changed since a cursor.
  ///
  /// Lists the scopes (`flat` = flat + members, `todos`, …) written since `since`, and the new.
  /// cursor. Without `since`, every scope is listed. Fetch the listed scopes after this call,.
  /// then poll again with the returned cursor; a write that lands in between shows up next time.
  /// Clients ignore scopes they don't know.
  @GET('/flat/changes')
  Future<Changes> getChanges({@Query('since') int? since});
}
