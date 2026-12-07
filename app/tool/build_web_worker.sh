#!/bin/sh
# Compiles the invitation-code worker to web/derive_worker.js. Run it before
# `flutter build web` (CI does). Without it, the web app derives on the main
# thread: it still works, but the progress indicator stands still.
set -e
cd "$(dirname "$0")/.."
dart compile js -O2 --no-source-maps -o web/derive_worker.js web_worker/derive_worker.dart
rm -f web/derive_worker.js.deps
