import 'package:web/web.dart' as web;

/// The address the web app is served from (its `<base href>`).
String? pageBaseUrl() => web.document.baseURI;

/// Loads the page again, as the browser's reload button would.
bool reloadPage() {
  web.window.location.reload();
  return true;
}
