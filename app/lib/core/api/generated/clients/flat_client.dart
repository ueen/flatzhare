// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/create_flat_request.dart';
import '../models/flat.dart';
import '../models/flat_code.dart';
import '../models/flat_state.dart';
import '../models/join_flat_request.dart';
import '../models/session.dart';
import '../models/update_flat_request.dart';

part 'flat_client.g.dart';

@RestApi()
abstract class FlatClient {
  factory FlatClient(Dio dio, {String? baseUrl}) = _FlatClient;

  /// Create a flat.
  ///
  /// Creates a flat with a new 4-word flat code and makes the caller its first member.
  @POST('/flats')
  Future<Session> createFlat({@Body() required CreateFlatRequest body});

  /// Join a flat with its flat code.
  ///
  /// Joins the flat that owns `code` (4 words, case-insensitive, any separator) under a display name.
  /// Rate-limited per IP and per flat.
  @POST('/flats/join')
  Future<Session> joinFlat({@Body() required JoinFlatRequest body});

  /// The caller's flat and its members.
  ///
  /// Returns the flat the token belongs to, all active members, and the caller's member id.
  @GET('/flat')
  Future<FlatState> getFlat();

  /// Rename the flat.
  ///
  /// Changes the flat's display name.
  ///
  /// [ifMatch] - The `version` the client last saw. A mismatch answers 409.
  @PATCH('/flat')
  Future<Flat> updateFlat({
    @Body() required UpdateFlatRequest body,
    @Header('If-Match') String? ifMatch,
  });

  /// Rotate the flat code.
  ///
  /// Replaces the flat code. Old invite links stop working; existing members are not affected.
  @POST('/flat/code')
  Future<FlatCode> rotateFlatCode();
}
