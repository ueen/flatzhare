// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/backup_restore_result.dart';
import '../models/code_revision.dart';
import '../models/create_flat_request.dart';
import '../models/flat.dart';
import '../models/flat_backup.dart';
import '../models/flat_state.dart';
import '../models/join_flat_request.dart';
import '../models/join_preview.dart';
import '../models/join_preview_request.dart';
import '../models/join_value.dart';
import '../models/session.dart';
import '../models/update_flat_request.dart';

part 'flat_client.g.dart';

@RestApi()
abstract class FlatClient {
  factory FlatClient(Dio dio, {String? baseUrl}) = _FlatClient;

  /// Create a flat.
  ///
  /// Creates a flat and makes the caller its first member. The app picks the 4-word invitation.
  /// code on the device and sends only `join`, a value derived from it (docs/PROTOCOL-vault.md),.
  /// so the server never sees the code. If another flat already has this code, the answer is.
  /// 409 `code_taken`: pick new words and retry.
  /// `flatmates` adds the other flatmates by name; they count as members right away and can.
  /// pick themselves when they open the invite (see previewJoin).
  @POST('/flats')
  Future<Session> createFlat({@Body() required CreateFlatRequest body});

  /// The flat behind a code, before joining.
  ///
  /// The flat's name and its flatmates, so the newcomer can pick themselves (also someone who.
  /// already uses the app on another device and signs in here too). Rate-limited per IP.
  @POST('/flats/join/preview')
  Future<JoinPreview> previewJoin({@Body() required JoinPreviewRequest body});

  /// Join a flat with its invitation code.
  ///
  /// Joins the flat whose invitation code gives `join` (derived on the device), either as a new.
  /// member (`member_name`) or as a flatmate from previewJoin (`member_id`; `member_name` then.
  /// optionally renames them). Picking a flatmate who already joined signs them in on this.
  /// device too: a member can use several devices, each with its own token. Rate-limited per IP.
  /// and per flat.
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

  /// Delete the flat for everyone.
  ///
  /// Deletes the flat and everything in it: members, to-dos, money, cleaning plans, flat info.
  /// envelopes and the audit log. Allowed when the caller is the only member who has joined, or.
  /// when another member has asked to delete it (`POST /flat/deletion`) and the request has not.
  /// expired: the first other member who confirms deletes the flat. Afterwards every former.
  /// member's token gets `410 flat_deleted` for 30 days, then the usual 401.
  @DELETE('/flat')
  Future<void> deleteFlat();

  /// Ask the flatmates to delete the flat.
  ///
  /// Starts (or renews) the caller's request to delete the flat. It shows up as `deletion` on the.
  /// flat for everyone and lapses after 7 days. Another member deletes the flat by confirming.
  /// (`DELETE /flat`) or declines (`DELETE /flat/deletion`). Logged.
  @POST('/flat/deletion')
  Future<Flat> requestFlatDeletion();

  /// Withdraw or decline the request to delete the flat.
  ///
  /// Clears the open request: the requester withdraws it, anyone else declines it. Does nothing.
  /// when no request is open. Logged.
  @DELETE('/flat/deletion')
  Future<Flat> cancelFlatDeletion();

  /// Set a new invitation code.
  ///
  /// Replaces the invitation code with one the app picked (only `join` is sent). Old invites stop.
  /// working; existing members are not affected. `code_rev` counts up, so other devices can tell.
  /// that the code they remember is out of date.
  @PUT('/flat/code')
  Future<CodeRevision> rotateFlatCode({@Body() required JoinValue body});

  /// Export the flat as a backup file.
  ///
  /// Everything members typed in: the flat's name, its members, open to-dos, cleaning plans and.
  /// tallies, expenses, settlements, fixed costs and their split. No histories (done to-dos,.
  /// cleaning completions, tally marks, the change log) and no flat info, which only phones hold.
  /// Former members appear only when something still refers to them.
  @GET('/flat/backup')
  Future<FlatBackup> getFlatBackup();

  /// Load a backup into this flat.
  ///
  /// Replaces the flat's name (when the backup has one), to-dos, cleaning plans, tallies and.
  /// money with the backup's. Members are matched by name; a name nobody here has becomes a.
  /// flatmate who hasn't joined yet (or a former member). Nobody is removed or signed out.
  /// Expenses and settlements keep their dates. The whole backup is checked before anything.
  /// changes (422 names the field).
  @POST('/flat/backup')
  Future<BackupRestoreResult> restoreFlatBackup({
    @Body() required FlatBackup body,
  });
}
