# Flatzhare

To-dos, cleaning plan, money and a shared vault for a flat share. No accounts: a 4-word flat code to join, a member token per device.

| Folder | What |
|---|---|
| [`app/`](app) | Flutter client (Android, iOS, mobile-first web) |
| [`api/`](api) | PHP 8.3+ API, a single `index.php` ([ADR 0001](docs/adr/0001-single-file-php-api.md)) |
| [`contract/`](contract) | `openapi.yaml`: the single source of truth for the API |
| [`docs/`](docs) | [Architecture](docs/ARCHITECTURE.md), ADRs, vault protocol |

## Quick start

```sh
# API (SQLite in api/data, migrates itself on the first request)
cd api && php -S localhost:8080 index.php

# App (another terminal)
cd app && flutter run -d chrome --dart-define-from-file=config/dev.json
# Android emulator: --flavor dev --dart-define-from-file=config/dev-android.json
```

API tests and tools: `cd api && composer install && composer test && composer analyse`.
App tests: `cd app && flutter test`.

## Changing the API

1. Edit `contract/openapi.yaml`.
2. Implement it in `api/index.php`; the API tests validate every response against the contract.
3. Regenerate the Dart client: `cd app && rm -rf lib/core/api/generated && dart run swagger_parser && dart run build_runner build -d`.

CI fails if the generated client is out of date with the contract.
