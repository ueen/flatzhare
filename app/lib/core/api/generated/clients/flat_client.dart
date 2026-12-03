// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/code_reservation.dart';
import '../models/create_flat_request.dart';
import '../models/flat.dart';
import '../models/flat_code.dart';
import '../models/flat_state.dart';
import '../models/join_flat_request.dart';
import '../models/join_preview.dart';
import '../models/join_preview_request.dart';
import '../models/session.dart';
import '../models/update_flat_request.dart';

part 'flat_client.g.dart';

@RestApi()
abstract class FlatClient {
  factory FlatClient(Dio dio, {String? baseUrl}) = _FlatClient;

  /// Reserve a flat code for a new flat.
  ///
  /// The server picks a free 4-word code and holds it for one hour, so the app can show it.
  /// before the flat exists. Codes are never chosen by the client: createFlat only accepts a.
  /// code reserved here. Rate-limited per IP.
  @POST('/flats/code')
  Future<CodeReservation> reserveFlatCode();

  /// Create a flat.
  ///
  /// Creates a flat with a code from reserveFlatCode and makes the caller its first member.
  /// `flatmates` adds the other flatmates by name; they count as members right away and can.
  /// pick themselves when they open the invite (see previewJoin).
  /// The reservation is used up. An expired or unknown reservation answers 409 `code_expired`;.
  /// reserve a new code and show it before retrying.
  @POST('/flats')
  Future<Session> createFlat({@Body() required CreateFlatRequest body});

  /// The flat behind a code, before joining.
  ///
  /// The flat's name and the flatmates who were added by name but haven't joined yet, so the.
  /// newcomer can pick themselves. Rate-limited per IP.
  @POST('/flats/join/preview')
  Future<JoinPreview> previewJoin({@Body() required JoinPreviewRequest body});

  /// Join a flat with its flat code.
  ///
  /// Joins the flat that owns `code` (4 words, case-insensitive, any separator), either as a new.
  /// member (`member_name`) or as a flatmate who was added by name and hasn't joined yet.
  /// (`member_id` from previewJoin; `member_name` then optionally renames them). Claiming a.
  /// member that already joined answers 409 `already_joined`. Rate-limited per IP and per flat.
  @POST('/flats/join')
  Future<Session> joinFlat({@Body() required JoinFlatRequest body});

  /// The caller's flat and its members.
  ///
  /// Returns the flat the token belongs to, all active members, and the caller's member id.
  @GET('/flat')
  Future<FlatState> getFlat();

  /// Rename the flat.
  ///
  /// Changes the flat's display name. Any member may do this; it is logged.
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
