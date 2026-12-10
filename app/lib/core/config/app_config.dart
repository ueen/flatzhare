import 'web_base_io.dart' if (dart.library.js_interop) 'web_base_web.dart';

/// Build-time configuration, set per flavor with
/// `--dart-define-from-file=config/dev.json` (or `prod.json`).
abstract final class AppConfig {
  static const flavor = String.fromEnvironment('FLAVOR', defaultValue: 'dev');

  /// Base URL of the API including the version prefix, e.g. `https://host/api/v1`.
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8080/v1',
  );

  /// Where the web app lives, for invite links, e.g. `https://ueen.github.io/flatzhare`.
  /// Empty: in the browser the page's own address, elsewhere no link.
  static const webBaseUrl = String.fromEnvironment('WEB_BASE_URL');

  static bool get isDev => flavor == 'dev';

  /// The invite link for [code]: `<web app>/join#<code>`. The code sits after
  /// the `#`, which browsers never send to a server. Null without a web app.
  /// A flat on a self-hosted [server] adds `?server=<its API>`, so whoever
  /// joins lands on the right one.
  static String? inviteLink(String code, {String? server}) {
    final base = webBaseUrl.isNotEmpty ? webBaseUrl : pageBaseUrl();
    if (base == null || base.isEmpty) return null;
    return joinLink(base, code, server: server);
  }

  /// The invite link for [code] on the web app at [base].
  static String joinLink(String base, String code, {String? server}) {
    final trimmed = base.endsWith('/')
        ? base.substring(0, base.length - 1)
        : base;
    final query = server == null || server == apiBaseUrl
        ? ''
        : '?server=${Uri.encodeQueryComponent(server)}';
    return '$trimmed/join$query#$code';
  }
}
