<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="app/branding/logo-dark.svg">
    <img src="app/branding/logo.svg" alt="Flatzhare logo: a house whose roof turns into a Z" width="140">
  </picture>
</p>

# Flatzhare

Organise a shared flat: **to-dos, a cleaning plan (Putzplan), money and shared flat info**, for
everyone in the flat. No accounts, no email, no phone number: you share a 4-word invitation code,
and everyone who has it is in.

> **Beta (0.8).** It works and is used day to day, but expect rough edges. Back up your flat in
> Settings → Backup now and then.

- **Use it:** [ueen.github.io/flatzhare](https://ueen.github.io/flatzhare) (web app, works on any
  phone). Android and iOS builds come later.
- **Host your own server:** the API is a single PHP file. See [docs/HOSTING.md](docs/HOSTING.md).
- **Privacy:** the server never sees your invitation code, and the flat info (Wi-Fi password,
  door codes, …) is end-to-end encrypted between flatmates' devices. How, and how far that
  goes: [docs/PROTOCOL-vault.md](docs/PROTOCOL-vault.md) and
  [docs/SECURITY-vault-audit.md](docs/SECURITY-vault-audit.md).

## What's in it

- **To-dos** for the whole flat, priority items on top, done ones fade out after 7 days.
- **Putzplan:** several plans, each either *rotation* (the app picks who's next, fairly, skipping
  people who are away) or *pool* (whoever does it ticks it), plus tally lists.
- **Money:** expenses split between flatmates, balances and the fewest transfers to settle up;
  fixed costs (rent, internet, …) split equally, by room size, percent or income.
- **Flat info:** shared notes and the Wi-Fi QR code, kept only on flatmates' devices.
- English and German.

## Code

| Folder | What |
|---|---|
| [`app/`](app) | Flutter client (Android, iOS, mobile-first web) |
| [`api/`](api) | PHP 8.3+ API, a single `index.php` ([ADR 0001](docs/adr/0001-single-file-php-api.md)) |
| [`contract/`](contract) | `openapi.yaml`: the single source of truth for the API |
| [`docs/`](docs) | [Architecture](docs/ARCHITECTURE.md), ADRs, [vault protocol](docs/PROTOCOL-vault.md), [hosting](docs/HOSTING.md) |

## Run it locally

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

## Self-hosting

There are three ways to run Flatzhare yourself. Mix them as you like.

**1. Your own server, the public web app.** Upload the API to any PHP 8.3+ host with HTTPS
(step by step in [docs/HOSTING.md](docs/HOSTING.md)). Open its address in a browser. A status
page tells you whether it runs and whether the database is fine. Then in the app:

- **Create a flat:** tap the faint **Server: …** link under the form and enter your address,
  e.g. `example.org/flatzhare`. The app checks it before it uses it.
- **Invite:** the invite link carries your server along
  (`…/join?server=https%3A%2F%2Fexample.org%2Fflatzhare%2Fv1#tulip-otter-mango-crane`), so whoever
  opens it joins on your server. Someone who types the code by hand taps **Server: …** on the join
  screen first. Pasting the whole link into the code field also works.
- **CORS:** a browser only lets the web app talk to your server if the server allows it. Put the
  web app's origin into `cors_origin` in `config.php` (`https://ueen.github.io` for the public one).
  If the app says "No Flatzhare server answers" for a server that works in the browser, this is
  why. Phone apps don't need it.

**2. Your own web app too.** Build it with your server as the default and serve the folder from any
static host:

```sh
cd app
cat > config/mine.json <<'EOF'
{ "FLAVOR": "prod", "API_BASE_URL": "https://example.org/flatzhare/v1", "WEB_BASE_URL": "https://flat.example.org" }
EOF
flutter build web --release --no-web-resources-cdn --base-href / --dart-define-from-file=config/mine.json
cp build/web/index.html build/web/404.html   # so /join/... links open the app
```

Upload `build/web/`. In a subfolder, use `--base-href /subfolder/`. The host must send every
unknown path to `index.html` (or `404.html`), as GitHub Pages does. Add the web app's origin to
`cors_origin`. Invite links from the web app point at the site you opened it from.

**3. Everything stays as it is.** The public web app with the default server needs no setup.

A flat lives on one server. Moving it: [docs/HOSTING.md](docs/HOSTING.md#moving-a-flat-to-another-server).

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
