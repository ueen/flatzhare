# Flatzhare app

Flutter client for Android, iOS and web. See the [architecture notes](../docs/ARCHITECTURE.md).

```sh
flutter pub get
flutter run -d chrome --dart-define-from-file=config/dev.json
flutter run --flavor dev --dart-define-from-file=config/dev-android.json   # Android emulator
flutter test
```

| Flavor | Config | Android app id |
|---|---|---|
| dev | `config/dev.json` (`dev-android.json` on the emulator: `10.0.2.2` is the host) | `de.ueen.flatzhare.dev` |
| prod | `config/prod.json` | `de.ueen.flatzhare` |

iOS has no flavor schemes yet: it always uses the `de.ueen.flatzhare` bundle id, and the API URL comes from the `--dart-define-from-file` you pass.

Generated code (committed, CI checks it is current):

- `lib/core/api/generated/`: from `../contract/openapi.yaml` via `rm -rf lib/core/api/generated && dart run swagger_parser && dart run build_runner build -d`
- `lib/l10n/app_localizations*.dart`: from the ARB files via `flutter gen-l10n`
