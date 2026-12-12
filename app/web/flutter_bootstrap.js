{{flutter_js}}
{{flutter_build_config}}

// No service worker: Flutter's own is deprecated and now only a clean-up
// worker that reloads the page once it activates. On a first visit (an
// invite link) that reload hit the app while it was starting and could
// leave it spinning. The build still ships the clean-up worker, so browsers
// that registered it earlier drop it.
_flutter.loader.load();
