<?php

// Copy to config.php (never commit it) and fill in. Every key can also be set as an
// environment variable FLATZHARE_<KEY> (e.g. FLATZHARE_DB_DSN), which wins over this file.

return [
    // MySQL/MariaDB on the host. Leave db_dsn out for a local SQLite file in ./data.
    'db_dsn' => 'mysql:host=localhost;dbname=flatzhare;charset=utf8mb4',
    'db_user' => 'flatzhare',
    'db_pass' => 'change-me',

    // Public URL of the web app, used for invite links: <join_base_url>/join/<code>.
    'join_base_url' => 'https://flatzhare.example.com',

    // Apps older than this get "please update" (HTTP 426).
    'min_app_version' => '0.1.0',

    // The flat's calendar (away dates, due dates).
    'timezone' => 'Europe/Zurich',

    // Origin allowed to call the API from a browser. '*' is fine: auth is a bearer token, not cookies.
    'cors_origin' => '*',

    // Apply pending migrations on the first request after an upload. Set false and run
    // `php index.php migrate` over SSH if you prefer to migrate by hand.
    'auto_migrate' => true,

    // Only true behind a reverse proxy you control (uses X-Forwarded-For for rate limits).
    'trust_proxy' => false,

    // Rate limits per hour.
    'join_limit_ip' => 20,
    'join_limit_flat' => 10,
    'create_limit_ip' => 10,

    // Key for invite codes (64 hex characters). The server keeps only a keyed hash of each
    // code plus an encrypted copy, so a database dump alone doesn't reveal any code.
    // Leave it out and the server creates data/code.key on first start. Back it up together
    // with the database: without it, members must rotate the code in Settings.
    // 'code_key' => '<64 hex characters, e.g. from: php -r "echo bin2hex(random_bytes(32));">',

    // Done to-dos are deleted this many days after they were ticked off.
    'todo_done_days' => 7,
];
