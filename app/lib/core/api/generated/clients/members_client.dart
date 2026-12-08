// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/add_member_request.dart';
import '../models/member.dart';
import '../models/update_member_request.dart';

part 'members_client.g.dart';

@RestApi()
abstract class MembersClient {
  factory MembersClient(Dio dio, {String? baseUrl}) = _MembersClient;

  /// Add a flatmate by name.
  ///
  /// Adds a flatmate who doesn't have the app yet. They count as a present member right away.
  /// (splits, cleaning) and can claim this member when they join. A flat has at most 30.
  /// members (409 `flat_full`).
  @POST('/members')
  Future<Member> addMember({@Body() required AddMemberRequest body});

  /// Update a member's name or status.
  ///
  /// Changes a member's display name and/or presence. Any member may edit any member (flatmates.
  /// trust each other; every change is logged). Omitted or null fields stay unchanged.
  /// `away_from`/`away_until` are only read together with `status: away` (both optional); the.
  /// server sets the member back to `present` after `away_until`. `status: present` clears both dates.
  ///
  /// [ifMatch] - The `version` the client last saw. A mismatch answers 409.
  @PATCH('/members/{memberId}')
  Future<Member> updateMember({
    @Path('memberId') required String memberId,
    @Body() required UpdateMemberRequest body,
    @Header('If-Match') String? ifMatch,
  });

  /// Remove a member (or leave).
  ///
  /// Removes a member from the flat and signs them out on all their devices. Any member may.
  /// remove any other; removing yourself means leaving the flat. History (expenses, logs) keeps.
  /// the member's name.
  @DELETE('/members/{memberId}')
  Future<void> removeMember({@Path('memberId') required String memberId});

  /// Sign out this device.
  ///
  /// Revokes the caller's token and removes this device's flat info key. The member stays in.
  /// the flat and their other devices stay signed in; they can sign in again with the.
  /// invitation code by picking their name.
  @DELETE('/session')
  Future<void> signOut();
}
