import 'package:web/web.dart' as web;

/// The address the web app is served from (its `<base href>`).
String? pageBaseUrl() => web.document.baseURI;
