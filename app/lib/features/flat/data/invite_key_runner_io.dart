import 'dart:isolate';

import '../domain/invite_keys.dart';

/// Phones and desktop: Argon2id in a background isolate.
Future<InviteKeys> deriveOffThread(String code) =>
    Isolate.run(() => deriveInviteKeys(code));
