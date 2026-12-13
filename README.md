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

> **Beta.** It works and is used day to day, but expect rough edges. Back up your flat in
> Settings → Backup now and then.

- **Use it:** [ueen.github.io/flatzhare](https://ueen.github.io/flatzhare) (web app, works on any
  phone). Android: the APK under [Releases](https://github.com/ueen/flatzhare/releases). iOS comes
  later.
- **Host your own server:** two files on any PHP host, see [Self-hosting](#self-hosting).
- **Privacy:** the server never sees your invitation code, and the flat info (Wi-Fi password,
  door codes, …) is end-to-end encrypted between flatmates' devices. How, and how far that
  goes: [docs/PROTOCOL-vault.md](docs/PROTOCOL-vault.md) and
  [docs/SECURITY-vault-audit.md](docs/SECURITY-vault-audit.md).

## What's in it

- **To-dos** for the whole flat, priority items on top, done ones fade out after 7 days.
- **Putzplan:** several plans, each either *rotation* (the app picks who's next, fairly, skipping
  people who are away) or *pool* (whoever does it ticks it), plus tally lists. Reminders when
  something is due.
- **Money:** expenses split equally, by amounts or by percent; balances and the fewest transfers
  to settle up. Fixed costs (rent, internet, …) split equally, by room size, percent or income,
  paid to whoever pays the bill (in as few payments as possible) or into a flat account.
- **Flat info:** shared notes (Wi-Fi, door codes, contacts, house rules), end-to-end encrypted and
  kept only on flatmates' devices.
- English and German.

An example flat, on a phone:

| To-dos | Putzplan | Money |
|:---:|:---:|:---:|
| <img src="docs/screenshots/todos.png" alt="To-dos: two priority items on top, then the others, a done one greyed out below a line" width="240"> | <img src="docs/screenshots/cleaning.png" alt="Putzplan: a weekly rotation with whose turn it is and what's due today, and a pool plan" width="240"> | <img src="docs/screenshots/money.png" alt="Money: fixed costs, everyone's balance, settle up, and the expenses" width="240"> |
| **Fixed costs** | **How it adds up** | **Flat info** |
| <img src="docs/screenshots/fixed-costs.png" alt="Fixed costs: rent split by room size, utilities split equally, and what everyone pays to whom per month" width="240"> | <img src="docs/screenshots/fixed-costs-chart.png" alt="Each flatmate's month as a bar: the part shared equally solid, the part for their room striped" width="240"> | <img src="docs/screenshots/info.png" alt="Flat info: notes with the Wi-Fi, the door code, the landlord and the recycling days" width="240"> |

## Code

| Folder | What |
|---|---|
| [`app/`](app) | Flutter client (Android, iOS, mobile-first web) |
| [`api/`](api) | PHP 8.3+ API, a single `index.php` ([ADR 0001](docs/adr/0001-single-file-php-api.md)) |
| [`contract/`](contract) | `openapi.yaml`: the single source of truth for the API |
| [`docs/`](docs) | [Architecture](docs/ARCHITECTURE.md), ADRs, [vault protocol](docs/PROTOCOL-vault.md), [hosting](docs/HOSTING.md) |

## Self-hosting

### The server: two files

All you need is a web host with **PHP 8.3+** and **HTTPS**: any ordinary shared host with Apache
will do. No database to set up (it uses a SQLite file unless you configure MySQL), no Composer, no
build step.

1. **Download** these two files:
   - [`index.php`](https://raw.githubusercontent.com/ueen/flatzhare/main/api/index.php) (the whole
     API)
   - [`.htaccess`](https://raw.githubusercontent.com/ueen/flatzhare/main/api/.htaccess) (keep the
     name exactly `.htaccess`; some browsers save it as `htaccess.txt`)

   Or on the server's shell:

   ```sh
   mkdir flatzhare && cd flatzhare
   curl -fLO https://raw.githubusercontent.com/ueen/flatzhare/main/api/index.php
   curl -fLO https://raw.githubusercontent.com/ueen/flatzhare/main/api/.htaccess
   ```

2. **Upload** both into a folder on your host, e.g. `public_html/flatzhare/`. PHP must be allowed
   to write in that folder: it creates `data/` for the database and locks it away.
3. **Open** `https://example.org/flatzhare/` in a browser. The page says *The server is running*,
   or what's missing.
4. **In the app:** on *Create a flat*, tap the faint **Server: …** link under the form and enter
   `example.org/flatzhare`. The invite links of that flat carry your server along, so whoever
   opens one joins there.

That's all. **Updating** means uploading the new `index.php`; the database updates itself.
**Back up** the `data/` folder.

Optional, in a `config.php` next to `index.php` (start from
[`config.example.php`](api/config.example.php)): MySQL/MariaDB instead of SQLite, which web apps
may call the server (`cors_origin`, all by default), the time zone. The details, nginx, and what
to do when something doesn't work: [docs/HOSTING.md](docs/HOSTING.md).

### The web app (optional)

The public web app works with your server, so you don't need your own. If you want one anyway,
build it with your server as the default and put the folder on any static host. This needs the
[Flutter SDK](https://docs.flutter.dev/get-started/install); there's no ready-made download or
Docker image yet.

```sh
cd app
cat > config/mine.json <<'EOF'
{ "FLAVOR": "prod", "API_BASE_URL": "https://example.org/flatzhare/v1", "WEB_BASE_URL": "https://flat.example.org" }
EOF
flutter build web --release --no-web-resources-cdn --base-href / --dart-define-from-file=config/mine.json
cp build/web/index.html build/web/404.html   # so /join/... links open the app
```

Upload `build/web/`. In a subfolder, use `--base-href /subfolder/`. The host must send every
unknown path to `index.html` (or `404.html`), as GitHub Pages does. If your server has a
`cors_origin` list, add the web app's origin to it.

A flat lives on one server. Moving it: [docs/HOSTING.md](docs/HOSTING.md#moving-a-flat-to-another-server).

## How it was made

Most of the code and docs were written by AI (Claude Code), under human guidance. A person
set the direction and made the decisions that shaped the design: what the app does, how it
looks and works, and how far the security goes. Those decisions are recorded in
[CLAUDE.md](CLAUDE.md).

## License

Copyright (C) 2026 the Flatzhare contributors.

Flatzhare is free software: you can redistribute it and/or modify it under the terms of the
[GNU Affero General Public License](LICENSE) as published by the Free Software Foundation, either
version 3 of the License, or (at your option) any later version (`AGPL-3.0-or-later`).

In short: you may use, change and share it, and if you share a changed version, or run one as a
service that others use over a network (for example your own copy of the API), you must make its
source available under the same license.
