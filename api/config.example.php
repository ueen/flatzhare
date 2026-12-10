<?php

// Copy to config.php (never commit it) and fill in. Every key can also be set as an
// environment variable FLATZHARE_<KEY> (e.g. FLATZHARE_DB_DSN), which wins over this file.

return [
    // MySQL/MariaDB on the host. Leave db_dsn out for a local SQLite file in ./data.
    'db_dsn' => 'mysql:host=localhost;dbname=flatzhare;charset=utf8mb4',
    'db_user' => 'flatzhare',
    'db_pass' => 'change-me',

    // Apps older than this get "please update" (HTTP 426).
    'min_app_version' => '0.1.0',

    // The flat's calendar (away dates, due dates).
    'timezone' => 'Europe/Zurich',

    // Web app origin(s) allowed to call the API from a browser, comma separated, e.g.
    // 'https://ueen.github.io, https://flat.example.org'. Phone apps don't need this.
    // '*' works too (auth is a bearer token, not cookies), but a list is tidier.
    'cors_origin' => '*',

    // Largest request body in bytes (a whole-flat backup import is the biggest request).
    'max_body_bytes' => 4 * 1024 * 1024,

    // Apply pending migrations on the first request after an upload. Set false and run
    // `php index.php migrate` over SSH if you prefer to migrate by hand.
    'auto_migrate' => true,

    // Only true behind a reverse proxy you control (uses X-Forwarded-For for rate limits).
    'trust_proxy' => false,

    // Rate limits per hour.
    'join_limit_ip' => 20,
    'join_limit_flat' => 10,
    'create_limit_ip' => 10,

    // Key for join lookups (64 hex characters). The server never sees invitation codes, only a
    // value phones derive from them, and stores an HMAC of that keyed with this key, so a
    // database dump alone can't be used to test guessed codes. Leave it out and the server
    // creates data/code.key on first start. Back it up together with the database: without
    // it, members must make a new invitation code in Settings.
    // 'code_key' => '<64 hex characters, e.g. from: php -r "echo bin2hex(random_bytes(32));">',

    // Done to-dos are deleted this many days after they were ticked off.
    'todo_done_days' => 7,
];
