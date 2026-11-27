/// Build-time configuration, set per flavor with
/// `--dart-define-from-file=config/dev.json` (or `prod.json`).
abstract final class AppConfig {
  static const flavor = String.fromEnvironment('FLAVOR', defaultValue: 'dev');

  /// Base URL of the API including the version prefix, e.g. `https://host/api/v1`.
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8080/v1',
  );

  static bool get isDev => flavor == 'dev';
}
