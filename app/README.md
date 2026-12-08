# Flatzhare app

Flutter client for Android, iOS and web. See the [architecture notes](../docs/ARCHITECTURE.md).

```sh
flutter pub get
flutter run -d web-server --web-port 5080 --dart-define-from-file=config/dev.json   # then open http://127.0.0.1:5080
flutter run --flavor dev --dart-define-from-file=config/dev-android.json   # Android emulator
flutter test
```

Open the web app in your own browser at a fixed address (`web-server`, port 5080): the browser keeps the flat in its storage, so a reload or the next `flutter run` finds it again. `-d chrome` starts a throwaway Chrome profile on a random port each time, which forgets the flat.

| Flavor | Config | Android app id |
|---|---|---|
| dev | `config/dev.json` (`dev-android.json` on the emulator: `10.0.2.2` is the host) | `de.ueen.flatzhare.dev` |
| prod | `config/prod.json` | `de.ueen.flatzhare` |

iOS has no flavor schemes yet: it always uses the `de.ueen.flatzhare` bundle id, and the API URL comes from the `--dart-define-from-file` you pass.

Generated code (committed, CI checks it is current):

- `lib/core/api/generated/`: from `../contract/openapi.yaml` via `rm -rf lib/core/api/generated && dart run swagger_parser && dart run build_runner build -d`
- `lib/l10n/app_localizations*.dart`: from the ARB files via `flutter gen-l10n`
