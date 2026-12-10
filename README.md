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
cd api && php -S 127.0.0.1:8080 index.php

# App (another terminal)
cd app && flutter run -d web-server --web-port 5080 --dart-define-from-file=config/dev.json   # open http://127.0.0.1:5080
# Android emulator: --flavor dev --dart-define-from-file=config/dev-android.json
```

Use `127.0.0.1`, not `localhost`: `php -S localhost` may listen on IPv6 only, and if another
program holds the IPv4 port, the browser reaches that one instead (seen as a CORS error or
"server not running"). Port 8080 taken? Run the API on another port and point the app at it
with `--dart-define=API_BASE_URL=http://127.0.0.1:<port>/v1`.

API tests and tools: `cd api && composer install && composer test && composer analyse`.
App tests: `cd app && flutter test`.

## Changing the API

1. Edit `contract/openapi.yaml`.
2. Implement it in `api/index.php`; the API tests validate every response against the contract.
3. Regenerate the Dart client: `cd app && rm -rf lib/core/api/generated && dart run swagger_parser && dart run build_runner build -d`.

CI fails if the generated client is out of date with the contract.

## License

Copyright (C) 2026 the Flatzhare contributors.

Flatzhare is free software: you can redistribute it and/or modify it under the terms of the
[GNU Affero General Public License](LICENSE) as published by the Free Software Foundation, either
version 3 of the License, or (at your option) any later version (`AGPL-3.0-or-later`).

In short: you may use, change and share it, and if you share a changed version, or run one as a
service that others use over a network (for example your own copy of the API), you must make its
source available under the same license.
