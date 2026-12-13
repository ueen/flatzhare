# Hosting the Flatzhare API

The whole API is one PHP file, `api/index.php`. It has no Composer packages at runtime (Composer
is only for the dev tools), no framework and no build step. A normal shared PHP host is enough.

**In short:** upload [`index.php`](https://raw.githubusercontent.com/ueen/flatzhare/main/api/index.php) and [`.htaccess`](https://raw.githubusercontent.com/ueen/flatzhare/main/api/.htaccess) into a
folder on an HTTPS host, open `https://<host>/<folder>/` in a browser, and the app can use it.
Without a `config.php` it keeps its data in a SQLite file in `data/` and lets every web app call
it; a `config.php` is only needed for MySQL/MariaDB or to change those defaults.

## What the host needs

| | |
|---|---|
| PHP | 8.3 or newer, with `pdo`, `mbstring`, `json` (standard on almost every host) |
| Database | MySQL/MariaDB (`pdo_mysql`), **or** nothing at all: without `db_dsn` it uses a SQLite file in `data/` (`pdo_sqlite`) |
| Web server | Apache with `mod_rewrite` and `.htaccess` (most shared hosts), or nginx (see below) |
| HTTPS | Required. The apps refuse plain http except on `localhost` |
| SSH | Nice to have (for `php index.php check`), not required |

SQLite is fine for a few flats. Use MySQL/MariaDB if the host offers it and you host more than a
handful, or if you want the host's database backups.

## Step by step (Apache shared host)

1. **Make a folder** under the web root, e.g. `public_html/flatzhare/`. The API will answer at
   `https://example.org/flatzhare/v1/...`. A subdomain (`https://flat.example.org/v1/...`) works
   the same way.
2. **Upload** two files from [`api/`](../api) (the latest on `main`):
   - [`index.php`](https://raw.githubusercontent.com/ueen/flatzhare/main/api/index.php)
   - [`.htaccess`](https://raw.githubusercontent.com/ueen/flatzhare/main/api/.htaccess) (sends every request to `index.php`, passes the
     `Authorization` header through, and blocks `config.php`, `data/` and the like). Keep the
     name exactly `.htaccess`; some browsers save it as `htaccess.txt`.

   With SSH, `curl -fLO https://raw.githubusercontent.com/ueen/flatzhare/main/api/index.php` and the same for `.htaccess` fetch them straight onto
   the server. The API creates `data/` with its own `.htaccess` (`Require all denied`) on the
   first request. Nothing else from `api/` is needed: not `vendor/`, `tests/` or `composer.*`.

   With SQLite (no `config.php`) you can skip to step 5.
3. **Create a database** (MySQL/MariaDB) in the host's control panel: database, user, password.
4. **Write `config.php`** next to `index.php`, from [`config.example.php`](../api/config.example.php):

   ```php
   <?php
   return [
       'db_dsn' => 'mysql:host=localhost;dbname=flatzhare;charset=utf8mb4',
       'db_user' => 'flatzhare',
       'db_pass' => '…',
       'cors_origin' => 'https://ueen.github.io',   // the web app; see "CORS" below
       'timezone' => 'Europe/Zurich',
   ];
   ```

   Every key can also come from an environment variable `FLATZHARE_<KEY>` (e.g.
   `FLATZHARE_DB_DSN`), which wins over the file.
5. **`data/`** is created by the API next to `index.php`. It holds `code.key` (see "Backups")
   and, with SQLite, the database. If PHP may not create it, create it yourself and make it
   writable for PHP (`chmod 770 data` or via the file manager).
6. **Check it.** With SSH:

   ```sh
   cd ~/public_html/flatzhare
   php index.php check
   ```

   It prints OK / WARN / FAIL for the PHP version, extensions, config, data folder, database,
   schema and CORS, and ends with `Ready.` Without SSH, open `https://example.org/flatzhare/` in
   a browser: a status page says *The server is running* and shows the address to enter in the
   app, or what's wrong. (`/v1/health` answers `{"status":"ok", …}` for scripts.)

   Note: the PHP on the command line is sometimes older than the one serving the website. If
   `check` complains about the PHP version, look for `php8.3` or ask the host.
7. **Migrations run by themselves** on the first request after an upload (`auto_migrate`, on by
   default; a lock keeps two requests from doing it at once). If you prefer to do it by hand, set
   `'auto_migrate' => false` and run `php index.php migrate` after each upload.

That's it: drop the two files on the server and it works, as long as the host has PHP 8.3, lets
PHP write in the folder and honours `.htaccess`.

## nginx

nginx ignores `.htaccess`, so its two jobs go into the server block:

```nginx
location /flatzhare/ {
    # Never serve the config, the key or the SQLite file.
    location ~ ^/flatzhare/(data/|config\.php|config\.example\.php|.*\.(sqlite|key|json|lock|md)$) {
        deny all;
    }
    try_files $uri /flatzhare/index.php$is_args$args;
}

location = /flatzhare/index.php {
    include fastcgi_params;
    fastcgi_param SCRIPT_FILENAME $document_root/flatzhare/index.php;
    fastcgi_param HTTP_AUTHORIZATION $http_authorization;
    fastcgi_pass unix:/run/php/php8.3-fpm.sock;
}
```

`php index.php check` warns while `data/` has no `.htaccess`; on nginx that warning means "make
sure the `deny` rule above is in place". Test it: `https://…/flatzhare/data/code.key` must give
403 or 404.

## HTTPS and headers

- Use the host's free certificate (Let's Encrypt). The apps only talk https.
- The API sends its own security headers (`nosniff`, a `default-src 'none'` CSP,
  `X-Frame-Options: DENY`, `Referrer-Policy: no-referrer`, `Cache-Control: no-store`).
- HSTS belongs to the domain, not the API: turn it on in the host's panel, or in `.htaccess`:
  `Header always set Strict-Transport-Security "max-age=31536000"`.

## CORS: which web apps may call it

The phone apps don't care about CORS. The **web app** does: a browser only lets the page at
`https://ueen.github.io/flatzhare` call your API if the API allows that origin.

- Without `cors_origin` (and without a `config.php`) every website may call it, including the
  official web app.
- `'cors_origin' => 'https://ueen.github.io'` allows only the official web app.
- Several: `'https://ueen.github.io, https://flat.example.org'` (e.g. if you also host the web
  app yourself).
- `'*'` allows every website. That is not dangerous here (members authenticate with a bearer
  token, not cookies), but `check` nudges you to list origins.

If the app says "No Flatzhare server answers at this address" for a server that works in the
browser, CORS is the usual reason.

## Using your own server from the app

- **Create a flat:** under the form there is a faint **Server: …** link. Tap it and enter the
  API address, e.g. `example.org/flatzhare` (https and `/v1` are added). The app checks
  `/v1/health` before it accepts it.
- **Invite links** from a flat on your server carry it along:
  `https://ueen.github.io/flatzhare/join?server=https%3A%2F%2Fexample.org%2Fflatzhare%2Fv1#tulip-otter-mango-crane`.
  Whoever opens it joins on your server; the join screen shows the server prominently so that
  isn't a surprise. Someone typing the code by hand taps the same **Server: …** link on the join
  screen first, or pastes the whole invite link into the code field.
- **Your own web app:** build it with your server as `API_BASE_URL` (see the README, *Self-hosting*).
  Its invite links point at the site they were made on, and a link without `?server=` uses
  that build's default server.
- The server is kept with the flat on that device. Leaving the flat goes back to the default.

## Backups

Back up two things, together:

1. **The database** (the host's MySQL backup, or `data/flatzhare.sqlite`; copy SQLite while no
   one writes, or use `sqlite3 flatzhare.sqlite ".backup copy.sqlite"`).
2. **`data/code.key`** (or `code_key` in `config.php`). Invitation codes are looked up through
   an HMAC keyed with it. Without it the flats and their data are fine, but every invitation
   code stops working, and members must make a new one in Settings.

There is nothing else to keep: the flat info (vault) is end-to-end encrypted on members'
devices and never stored on the server in readable form. The server only holds short-lived
ciphertext for at most a day.

## Moving a flat to another server

Every member can export the whole flat in **Settings → Backup** (to-dos, cleaning plans and
tallies, expenses, fixed costs and their split, members and the flat info, not the histories).
To move:

1. Export on a device that's in the flat.
2. Create a new flat on the new server (Server link on the create screen).
3. Import the file there in Settings → Backup, then send the new invitation link to the others.

## Updating

Upload the new [`index.php`](https://raw.githubusercontent.com/ueen/flatzhare/main/api/index.php) (and `.htaccess` if it changed). The schema
migrates on the next request (or run `php index.php migrate`). Older app versions keep working on
`/v1`; if a change ever needs a newer app, `min_app_version` makes the API answer "please update".
The web app at ueen.github.io always runs the latest version, so keep the API up to date when you
use it with your server.

## Is self-hosting this easy?

Yes, mostly. The parts that can trip you up:

- **The host's PHP is older than 8.3.** Many panels let you pick the version per folder.
- **PHP can't write in the folder**, so `data/` isn't created. Create `data/` yourself and make it
  writable for PHP (`chmod 770 data`, or in the file manager).
- **`.htaccess` is ignored** (nginx, or `AllowOverride None`). Then every URL except
  `index.php` gives 404, and `data/` might be readable. Use the nginx rules above.
- **The `Authorization` header gets dropped** by some CGI setups. The `.htaccess` passes it
  through; if requests still fail with 401, ask the host about `CGIPassAuth On`.
- **CORS** for the web app, see above.
