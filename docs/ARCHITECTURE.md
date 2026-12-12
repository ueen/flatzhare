# Architecture

## Overview

```
Flutter app  ──HTTPS, Bearer member token──▶  PHP API (/v1)  ──PDO──▶  MySQL/MariaDB (SQLite in dev)
   │ generated Dart client                       │ responses validated against
   └──────────── contract/openapi.yaml ◀─────────┘ the contract in tests
```

## Contract first

`contract/openapi.yaml` (OpenAPI 3.1) defines every endpoint and schema. The Dart client (`app/lib/core/api/generated`) is generated from it with `swagger_parser` (retrofit + freezed), and the API tests validate responses against it. CI lints the contract with Spectral and fails if the generated client is stale.

Cross-cutting rules (all in the contract's description):

- **Auth:** no accounts. Creating or joining a flat returns a random 256-bit member token. The server stores only its SHA-256 hash; the device keeps it in secure storage. A member can be signed in on several devices, each with its own token (`member_tokens`): picking your own name in the invite signs another device in. `DELETE /v1/session` signs one device out; removing a member signs out all of theirs.
- **Versioning:** everything is under `/v1`. Breaking changes go to `/v2`. The app sends `X-Flatzhare-App-Version`; below the server's minimum it gets `426 app_update_required`.
- **Concurrency:** mutable rows have a `version`. Updates send `If-Match`; a stale version returns `409`, and the app refreshes.
- **Errors:** `{ "error": { "code", "message", "field"? } }`.

## Flat codes

Four words from the EFF short word list (1,295 words after dropping `yo-yo`, about 41 bits), e.g. `tulip-otter-mango-crane`. Input is case-insensitive and tolerant of spaces, dashes and other separators. The code alone is enough to join; joining is rate-limited per IP and per flat. Any member can rotate the code (old links stop working, members stay) and remove members (their token is revoked). **The word list is frozen once launched.**

A flat also has a **display name** chosen by the members (e.g. "Sunny Side"), shown in the app bar of every screen and editable by anyone in Settings. The name is just a label; the 4-word code stays the only way in. The server stores the name in plain text, so the app asks people not to use the street address: the address is the flat secret that protects the Flat info tab and stays on devices.

The app makes the code on the device (a secure random generator picks the 4 words) and the server never sees it, see [PROTOCOL-vault.md](PROTOCOL-vault.md). The app derives `seed = Argon2id(code)` and from it `join` (sent to the server) and the flat key K (kept on the device). The server stores only `join_lookup = HMAC-SHA256(code key, join)`, with the key outside the database (`code_key` in the config, or `data/code.key`), so a leaked database alone can't be brute-forced. `POST /v1/flats`, `POST /v1/flats/join/preview`, `POST /v1/flats/join` and `POST /v1/flat/code` all take `join`; a `join` that another flat already uses answers 409 `code_taken`, and the app picks new words. `code_rev` counts new codes, so a phone can tell whether the code it stored is still the current one; if not, the invite screen offers a new one.

Argon2id is slow on purpose (64 MiB, about 0.5 s on a phone). Phones run it in an isolate; the web app runs it in a Web Worker (`web/derive_worker.js`, compiled from `web_worker/derive_worker.dart` by `tool/build_web_worker.sh`, not checked in; it falls back to the main thread if the worker is missing). In the worker, Argon2id runs in WebAssembly ([hash-wasm](https://github.com/Daninet/hash-wasm) 4.12.0, MIT, vendored in `web/vendor/hash-wasm`, checked against the test vector in CI by `tool/check_hash_wasm.cjs`): about 0.2 s instead of 4 s for the Dart version compiled to JavaScript, which stays as the fallback. HKDF stays in Dart. The create screen starts deriving while the user types the other fields, and both create and join show a short progress text.

Invite links are `<web base>/join#<code>`: the code is after the `#`, so it never reaches GitHub Pages or the API, not even on a reload. Older `/join/<code>` links still open.

Flats from before this change have no `join_lookup` (PHP can't derive Argon2id from the old code), so a member makes a new code in Settings.

## API (`api/`)

A single `index.php`, see [ADR 0001](adr/0001-single-file-php-api.md). It passed 3,000 lines with Phase 4, the point at which ADR 0001 says to revisit the move to Slim 4. Config comes from `config.php` or `FLATZHARE_<KEY>` environment variables. Migrations run once each, automatically on the first request or via `php index.php migrate`.

## App (`app/`)

Follows Flutter's app architecture guide, with feature-first folders:

```
lib/
  core/        api client + errors, Drift database, router, theme, shared widgets, config (flavor)
  features/
    flat/        data (repository) · application (SessionController) · domain · presentation
    onboarding/  splash, welcome, create, join
    shell/       bottom navigation with the four tabs
    sync/        SyncController (polls GET /v1/flat/changes)
    todos/       data (TodoRepository + Drift cache) · domain (sort order) · presentation
    money/       data (MoneyRepository, cached overview) · domain (cents) · presentation
    cleaning/    data (CleaningRepository, cached overview) · presentation (tab, plan editor, task sheet, tally)
  l10n/        ARB files (en, de) + generated localizations
```

- **State:** Riverpod. `SessionController` (`AsyncNotifier<FlatState?>`) is the source of truth for "which flat am I in". It starts from the cached state, so the app opens offline, and drops the session on `401` (this member was removed).
- **Routing:** go_router. A pure, unit-tested `redirectFor()` sends users to onboarding or the tabs and keeps deep links such as `/join/<code>` through the splash screen.
- **Sync (v1):** online-first. The app syncs on open, on resume and every 30 s in the foreground. `SyncController` asks `GET /v1/flat/changes?since=<cursor>` which parts changed (`flat`, `todos`, …) and refetches only those. Every write bumps a per-flat revision on the server; the cursor is that revision. The cursor only moves on once every refetch has succeeded, so a failed fetch is retried on the next poll. Pull-to-refresh drops the cursor and refetches everything. Push notifications are out of scope but not blocked: a push would just trigger the same sync.
- **Local cache (Drift):** `AppDatabase` holds a copy of what the API returned (to-dos for now). The screens read only from the cache (`TodoRepository.watch()`), so a tab opens instantly and stays readable offline. Edits are optimistic: the cache changes at once, then the API call runs with `If-Match`; on any error the old row comes back and the list is refetched. The cache is cleared when the device leaves or joins a flat. On the web, Drift needs `web/sqlite3.wasm` and `web/drift_worker.js` (checked in; update them together with the `drift` / `sqlite3` packages).
- **To-dos:** shared by everyone (no assignee). The sheet has only the text, a priority toggle (a fire icon, `PriorityIcon`) and Save; delete is a swipe or the Delete button in the sheet, and it happens right away. Order: priority first, then newest first (`TodoSections`, the same order as the API). Done items stay visible, greyed out below a separator, so everyone sees they are done; the server deletes them after `done_retention_days` (default 7).
- **Money:** amounts are integer cents with no currency, shown with two decimals in the device's locale (`parseCents` accepts `12,50`, `1'234.50`, `1.234,50` …). The server owns all the numbers: `GET /v1/money` returns one overview (people incl. former members, balances, the settle-up suggestion, expenses, fixed costs, settlements and the latest 100 history events), and the app caches it as one JSON blob and refetches it after every change instead of computing anything itself. Expenses are split equally (whole cents; the first members carry the remainder) between the members ticked, by default everyone who is home. Settle up suggests the fewest transfers (largest debtor pays largest creditor); "Mark as paid" records a settlement. Nothing is hard-deleted: deleting an expense or settlement is a soft delete, confirmed in a dialog and logged in the history. **Fixed costs** (rent, internet …; monthly, quarterly or yearly) are kept apart from the balances: they are not booked as expenses. The overview carries the flat-wide split and, per person, what they pay each month and to whom (`fixed_totals`), computed by the server; see [MONEY-split.md](MONEY-split.md). Away members still share them. Removed members keep their balances, shown as "left the flat", so the money stays right. Spending dates are plain `YYYY-MM-DD` dates (no time zone).
- **Cleaning (Putzplan):** a flat can have several plans, each in one of two modes. In **Rotation** the server assigns each task to one person. In **Pool** everyone sees all tasks and ticks off what they did; the round resets when everything is done, and each task also comes back on its own when its interval runs out. Each task has its own **schedule**: a weekday, an interval of N days (counted from when it was last done), or both (starts on the weekday, then every N days). Tasks count the same, except those flagged **small** in the plan editor, which count a third; this drives the fairness rule, see [ADR 0002](adr/0002-cleaning-fairness.md). An overdue rotation task stays with its assignee, with a red badge. Anyone can do it or take it over ("Who does it?" also hands it to someone else), and the effort counts for whoever did it. Away members get no new assignments. The first setup offers ticked, editable suggestions. Like Money, `GET /v1/cleaning` returns one overview (plans with tasks and their state, tally lists, today's date on the server), and the app caches it as JSON and refetches after every change. "Done" is quiet; the task menu can undo it.
- **Feedback:** no toasts or snackbars. Destructive actions confirm in a dialog, errors show in a dialog, and everything else just updates in place.
- **Tally (Strichliste):** a list such as "Empty the dishwasher" where anyone adds a stroke by tapping a name (their own or someone else's), and the minus next to a name takes the last stroke back (`POST /v1/cleaning/tallies/{id}/marks/remove`). The counts run per calendar week (Mon–Sun) or month and then start at zero. The last period is shown in one line, for comparison. Marks are kept and never deleted (the minus marks the latest one undone).
- **Members:** no roles, so any member can edit anything, including any other member (`PATCH /v1/members/{id}`, logged in the audit log). The away/pause switch lives in the Cleaning tab, where anyone can pause or un-pause anyone.
- **Flavors:** `config/dev.json` / `prod.json` via `--dart-define-from-file`, plus Android product flavors `dev` (`de.ueen.flatzhare.dev`) and `prod`. iOS flavor schemes are still to do.
- **Languages:** English and German (gen-l10n).

## Security notes

- Member tokens live in `flutter_secure_storage`. **On web** that storage is browser storage with weaker protection than the iOS Keychain or Android Keystore; the Flat info tab will say so.
- **Flat info** (the fourth tab, internally the *vault*: Wi-Fi, door codes, landlord contact …, Phase 5) never stores readable contents on the server. The protocol is specified in `PROTOCOL-vault.md` (to be written and approved before Phase 5).

## CI

| Workflow | Checks |
|---|---|
| API | composer validate, PHPStan, PHP-CS-Fixer, PHPUnit on PHP 8.3/8.4 × SQLite/MariaDB |
| App | generated code up to date, format, analyze, tests, then web + Android (prod) builds |
| Contract | Spectral lint |

Dependencies are updated by hand (no Dependabot for now). GitHub still sends security alerts.
