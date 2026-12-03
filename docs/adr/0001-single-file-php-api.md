# ADR 0001: Single-file PHP API for v1

- **Status:** accepted (2026-11-27)
- **Supersedes:** the brief's choice of Slim 4 + PHP-DI + Phinx

## Context

The brief proposed Slim 4, PHP-DI and Phinx. The owner asked to start with a single PHP file so the API is as easy as possible to get onto the shared host (PHP 8.3+, MySQL/MariaDB, SSH).

## Decision

The whole API is `api/index.php`: config, a small router, request handlers, the database layer and an ordered list of migrations. Deploying means uploading `index.php`, `.htaccess` and `config.php`. It has **no runtime Composer dependencies**; Composer only installs dev tools (PHPUnit, PHPStan, PHP-CS-Fixer, and the OpenAPI response validator used in tests).

To keep the "don't reinvent wheels" rule in spirit:

- The contract (`contract/openapi.yaml`) stays the source of truth, and the tests check every response against it.
- Migrations are numbered, run once each and recorded in a `migrations` table (`php index.php migrate`, or automatically on the first request).
- PHPStan (level 8+), PHP-CS-Fixer (PER) and PHPUnit run in CI against SQLite and MariaDB.
- The code is split into clearly named sections (config, db, http, handlers, domain) so it can move into classes and files later without changing behaviour.

## Consequences

- One file grows with each phase. **Revisit after Phase 4 (Cleaning)** or once the file passes about 3,000 lines: moving to Slim 4 + Composer autoloading is then a mechanical split, protected by the contract tests.
- The router and migration runner are home-made and kept deliberately minimal. Anything more involved (middleware stacks, complex routing) is a signal to migrate rather than to grow them.

## Review (2026-12-03)

Revisited after Phase 4 (about 3,600 lines). The owner chose to **keep the single file** because it keeps hosting simple. Instead of a split, we make low-cost improvements inside the file: clear section headers, small shared helpers, and no duplicated validation. The contract tests still guard the behaviour. Revisit if hosting changes or the file becomes hard to work in.
