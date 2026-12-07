import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../domain/invite_keys.dart';

/// The browser: Argon2id in a Web Worker (`web/derive_worker.js`, built by
/// `tool/build_web_worker.sh`), so the page doesn't freeze. Without the
/// worker it runs here, slower and with a stuck progress indicator.
Future<InviteKeys> deriveOffThread(String code) async {
  try {
    return await _inWorker(code);
  } on Object {
    return deriveInviteKeys(code);
  }
}

Future<InviteKeys> _inWorker(String code) {
  final done = Completer<InviteKeys>();
  // Resolved against the page's <base href>, so it works under a subpath.
  final worker = web.Worker('derive_worker.js'.toJS);
  worker
    ..onmessage = (web.MessageEvent e) {
      final line = e.data.dartify();
      if (line is String && !line.startsWith('!')) {
        done.complete(InviteKeys.decode(line));
      } else {
        done.completeError(StateError('derive worker: $line'));
      }
    }.toJS
    ..onerror = (web.Event _) {
      if (!done.isCompleted) {
        done.completeError(StateError('derive worker did not load'));
      }
    }.toJS
    ..postMessage(code.toJS);
  // dart2js disallows tear-offs of JS interop members.
  // ignore: unnecessary_lambdas
  return done.future.whenComplete(() => worker.terminate());
}
