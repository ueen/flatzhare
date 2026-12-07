// The Web Worker that derives the invitation keys in the browser. Build it
// with tool/build_web_worker.sh (it writes web/derive_worker.js, which is not
// checked in). Message in: the normalised code. Message out:
// InviteKeys.encode(), or "!error".
import 'dart:js_interop';

import 'package:flatzhare/features/flat/domain/invite_keys.dart';
import 'package:web/web.dart' as web;

@JS('self')
external web.DedicatedWorkerGlobalScope get _self;

void main() {
  _self.onmessage = (web.MessageEvent e) {
    final code = e.data.dartify();
    if (code is! String) {
      _self.postMessage('!expected a code'.toJS);
      return;
    }
    deriveInviteKeys(code).then(
      (keys) => _self.postMessage(keys.encode().toJS),
      onError: (Object error) => _self.postMessage('!$error'.toJS),
    );
  }.toJS;
}
