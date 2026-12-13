<?php

/**
 * Flatzhare API v1, in a single file on purpose (see docs/adr/0001-single-file-php-api.md):
 * deploy = upload index.php + .htaccess + config.php.
 *
 * Contract: contract/openapi.yaml (the single source of truth; tests validate responses against it).
 * CLI:      php index.php check     (is this server set up right? exit 1 if not)
 *           php index.php migrate   (apply schema migrations; also done on requests by default)
 * Local:    php -S localhost:8080 index.php   (SQLite in ./data unless configured otherwise)
 * Hosting:  docs/HOSTING.md
 */

declare(strict_types=1);

namespace Flatzhare;

use Closure;
use DateTimeImmutable;
use DateTimeZone;
use PDO;
use PDOException;
use RuntimeException;
use Throwable;

const API_VERSION = '1.0.0';

// ============================================================================ config

final readonly class Config
{
    public function __construct(
        public string $dbDsn,
        public ?string $dbUser,
        public ?string $dbPass,
        public string $minAppVersion,
        public string $timezone,
        /** @var list<string> browser origins allowed to call the API, or ['*'] for any */
        public array $corsOrigins,
        public bool $autoMigrate,
        public bool $trustProxy,
        public int $joinLimitIp,
        public int $joinLimitFlat,
        public int $createLimitIp,
        public int $todoDoneDays,
        /** 32 raw bytes: keys the join lookup (see join_lookup). */
        public string $codeKey,
        public int $maxBodyBytes,
        /** Where the config came from, for `php index.php check`. */
        public ?string $configFile = null,
    ) {}

    /**
     * Defaults, overridden by config.php (returns an array), overridden by FLATZHARE_* env vars.
     */
    public static function load(string $dir): self
    {
        $file = [];
        $configFile = null;
        if (is_file($dir . '/config.php')) {
            $loaded = require $dir . '/config.php';
            if (is_array($loaded)) {
                $file = $loaded;
                $configFile = $dir . '/config.php';
            }
        }
        $get = static function (string $key, mixed $default) use ($file): mixed {
            $env = getenv('FLATZHARE_' . strtoupper($key));
            if ($env !== false && $env !== '') {
                return $env;
            }

            return $file[$key] ?? $default;
        };

        $user = $get('db_user', null);
        $pass = $get('db_pass', null);

        return new self(
            dbDsn: as_string($get('db_dsn', 'sqlite:' . $dir . '/data/flatzhare.sqlite')),
            dbUser: $user === null ? null : as_string($user),
            dbPass: $pass === null ? null : as_string($pass),
            minAppVersion: as_string($get('min_app_version', '0.1.0')),
            timezone: as_string($get('timezone', 'Europe/Zurich')),
            corsOrigins: self::origins(as_string($get('cors_origin', '*'))),
            autoMigrate: as_bool($get('auto_migrate', true)),
            trustProxy: as_bool($get('trust_proxy', false)),
            joinLimitIp: as_int($get('join_limit_ip', 20)),
            joinLimitFlat: as_int($get('join_limit_flat', 10)),
            createLimitIp: as_int($get('create_limit_ip', 10)),
            todoDoneDays: max(1, as_int($get('todo_done_days', 7))),
            codeKey: self::codeKey(as_string($get('code_key', '')), $dir . '/data/code.key'),
            maxBodyBytes: max(1024, as_int($get('max_body_bytes', 4 * 1024 * 1024))),
            configFile: $configFile,
        );
    }

    /**
     * 'https://a.example, https://b.example' → ['https://a.example', 'https://b.example'].
     * Anything with a '*' allows every origin.
     *
     * @return list<string>
     */
    private static function origins(string $setting): array
    {
        $origins = [];
        foreach (preg_split('/[\s,]+/', strtolower($setting), -1, PREG_SPLIT_NO_EMPTY) ?: [] as $origin) {
            if (str_contains($origin, '*')) {
                return ['*'];
            }
            $origins[] = rtrim($origin, '/');
        }

        return $origins === [] ? ['*'] : array_values(array_unique($origins));
    }

    /**
     * The code key from config (64 hex chars), or else from $file, which is created on first use.
     * It lives outside the database on purpose: a database dump alone can't be used to test
     * guessed invitation codes.
     */
    private static function codeKey(string $configured, string $file): string
    {
        $hex = $configured !== '' ? $configured : (is_file($file) ? trim((string) file_get_contents($file)) : '');
        if ($hex === '') {
            ensure_private_dir(dirname($file));
            $hex = bin2hex(random_bytes(32));
            $old = umask(0o077);
            $written = @file_put_contents($file, $hex . "\n", LOCK_EX);
            umask($old);
            if ($written === false) {
                throw new RuntimeException("Could not create the code key in $file; set code_key in config.php.");
            }
        }
        $key = preg_match('/^[0-9a-f]{64}$/i', $hex) === 1 ? hex2bin($hex) : false;
        if ($key === false) {
            throw new RuntimeException('code_key must be 64 hex characters (32 bytes).');
        }

        return $key;
    }
}

/**
 * Creates [$dir] for the server's own files (SQLite database, code key) and makes sure a web
 * server never serves it, even where the root .htaccess is missing or mod_rewrite is off.
 */
function ensure_private_dir(string $dir): void
{
    if (!is_dir($dir) && !@mkdir($dir, 0o770, true) && !is_dir($dir)) {
        throw new RuntimeException("Could not create $dir; create it and make it writable for PHP.");
    }
    if (!is_file($dir . '/.htaccess')) {
        @file_put_contents($dir . '/.htaccess', "Require all denied\n");
    }
    if (!is_file($dir . '/index.html')) {
        @file_put_contents($dir . '/index.html', '');
    }
}

function as_string(mixed $v): string
{
    return is_scalar($v) ? (string) $v : '';
}

function as_int(mixed $v): int
{
    return is_numeric($v) ? (int) $v : 0;
}

function as_bool(mixed $v): bool
{
    return is_bool($v) ? $v : filter_var($v, FILTER_VALIDATE_BOOL);
}

// ============================================================================ http

final class ApiError extends RuntimeException
{
    /** @param array<string, string> $extra */
    public function __construct(
        public readonly int $status,
        public readonly string $errorCode,
        string $message,
        public readonly array $extra = [],
    ) {
        parent::__construct($message);
    }
}

final readonly class Response
{
    /** @param array<string, string> $headers */
    public function __construct(
        public int $status,
        public mixed $body = null,
        public array $headers = [],
    ) {}
}

final readonly class Request
{
    /**
     * @param array<string, string> $headers lower-case names
     * @param array<array-key, mixed> $query
     */
    public function __construct(
        public string $method,
        public string $path,
        public array $headers,
        public string $rawBody,
        public string $ip,
        public array $query = [],
    ) {}

    public static function fromGlobals(bool $trustProxy, int $maxBodyBytes = PHP_INT_MAX): self
    {
        $headers = [];
        foreach ($_SERVER as $key => $value) {
            if (is_string($key) && str_starts_with($key, 'HTTP_') && is_string($value)) {
                $headers[strtolower(str_replace('_', '-', substr($key, 5)))] = $value;
            }
        }
        foreach (['CONTENT_TYPE' => 'content-type', 'REDIRECT_HTTP_AUTHORIZATION' => 'authorization'] as $key => $name) {
            if (!isset($headers[$name]) && isset($_SERVER[$key]) && is_string($_SERVER[$key])) {
                $headers[$name] = $_SERVER[$key];
            }
        }

        $uri = as_string($_SERVER['REQUEST_URI'] ?? '/');
        $path = parse_url($uri, PHP_URL_PATH);
        $path = is_string($path) ? rawurldecode($path) : '/';
        // Strip the folder the API lives in (e.g. /flatzhare-api) and an explicit /index.php.
        $base = rtrim(str_replace('\\', '/', dirname(as_string($_SERVER['SCRIPT_NAME'] ?? '/'))), '/');
        if ($base !== '' && str_starts_with($path, $base . '/')) {
            $path = substr($path, strlen($base));
        }
        if (str_starts_with($path, '/index.php')) {
            $path = substr($path, strlen('/index.php'));
        }
        $path = '/' . trim($path, '/');

        $ip = as_string($_SERVER['REMOTE_ADDR'] ?? '');
        if ($trustProxy && isset($headers['x-forwarded-for'])) {
            $ip = trim(explode(',', $headers['x-forwarded-for'])[0]);
        }

        // Refuse oversized bodies before reading them (the Content-Length can be missing or wrong,
        // so the read itself is capped too).
        if (as_int($_SERVER['CONTENT_LENGTH'] ?? 0) > $maxBodyBytes) {
            throw new ApiError(413, 'payload_too_large', 'The request body is too large.');
        }
        $raw = file_get_contents('php://input', false, null, 0, $maxBodyBytes >= PHP_INT_MAX - 1 ? null : max(0, $maxBodyBytes + 1));
        if ($raw !== false && strlen($raw) > $maxBodyBytes) {
            throw new ApiError(413, 'payload_too_large', 'The request body is too large.');
        }
        parse_str(as_string(parse_url($uri, PHP_URL_QUERY)), $query);

        return new self(
            method: strtoupper(as_string($_SERVER['REQUEST_METHOD'] ?? 'GET')),
            path: $path,
            headers: $headers,
            rawBody: $raw === false ? '' : $raw,
            ip: $ip,
            query: $query,
        );
    }

    public function header(string $name): ?string
    {
        return $this->headers[strtolower($name)] ?? null;
    }

    /** @return array<string, mixed> */
    public function json(): array
    {
        if (trim($this->rawBody) === '') {
            return [];
        }
        $data = json_decode($this->rawBody, true);
        if (!is_array($data) || array_is_list($data) && $data !== []) {
            throw new ApiError(400, 'invalid_json', 'The request body must be a JSON object.');
        }

        /** @var array<string, mixed> $data */
        return $data;
    }
}

/**
 * The Access-Control-Allow-Origin value for a request from [$origin], or null when that origin
 * is not allowed (the browser then blocks the response; apps outside a browser don't care).
 *
 * @param list<string> $allowed
 */
function cors_origin(array $allowed, ?string $origin): ?string
{
    if ($allowed === ['*']) {
        return '*';
    }
    $origin = $origin === null ? '' : rtrim(strtolower(trim($origin)), '/');

    return $origin !== '' && in_array($origin, $allowed, true) ? $origin : null;
}

/** @param list<string> $corsOrigins */
function emit(Response $res, array $corsOrigins, ?string $origin): void
{
    http_response_code($res->status);
    $allow = cors_origin($corsOrigins, $origin);
    if ($allow !== null) {
        header('Access-Control-Allow-Origin: ' . $allow);
        header('Access-Control-Allow-Headers: Authorization, Content-Type, If-Match, X-Flatzhare-App-Version');
        header('Access-Control-Allow-Methods: GET, POST, PATCH, PUT, DELETE, OPTIONS');
        header('Access-Control-Max-Age: 86400');
    }
    if ($corsOrigins !== ['*']) {
        header('Vary: Origin');
    }
    header('Cache-Control: no-store');
    header('X-Content-Type-Options: nosniff');
    // Only JSON comes from here: nothing may be framed, run or leak a referrer.
    header("Content-Security-Policy: default-src 'none'; frame-ancestors 'none'");
    header('X-Frame-Options: DENY');
    header('Referrer-Policy: no-referrer');
    foreach ($res->headers as $name => $value) {
        header($name . ': ' . $value);
    }
    if ($res->body !== null) {
        header('Content-Type: application/json; charset=utf-8');
        echo json_encode(
            $res->body,
            JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_INVALID_UTF8_SUBSTITUTE | JSON_THROW_ON_ERROR,
        );
    }
}

/**
 * @param array<string, string> $extra
 * @return array{error: array<string, string>}
 */
function error_body(string $code, string $message, array $extra = []): array
{
    return ['error' => ['code' => $code, 'message' => $message] + $extra];
}

// ============================================================================ database

final class Db
{
    private function __construct(
        public readonly PDO $pdo,
        public readonly string $driver,
    ) {}

    public static function connect(Config $config): self
    {
        if (str_starts_with($config->dbDsn, 'sqlite:')) {
            ensure_private_dir(dirname(substr($config->dbDsn, strlen('sqlite:'))));
        }
        $pdo = new PDO($config->dbDsn, $config->dbUser, $config->dbPass, [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
        ]);
        $driver = as_string($pdo->getAttribute(PDO::ATTR_DRIVER_NAME));
        if ($driver === 'sqlite') {
            $pdo->exec('PRAGMA foreign_keys = ON');
            $pdo->exec('PRAGMA busy_timeout = 5000');
            $pdo->exec('PRAGMA journal_mode = WAL');
        }

        return new self($pdo, $driver);
    }

    /**
     * @param list<scalar|null> $params
     * @return list<array<string, mixed>>
     */
    public function all(string $sql, array $params = []): array
    {
        $stmt = $this->pdo->prepare($sql);
        $stmt->execute($params);

        /** @var list<array<string, mixed>> */
        return $stmt->fetchAll();
    }

    /**
     * @param list<scalar|null> $params
     * @return array<string, mixed>|null
     */
    public function one(string $sql, array $params = []): ?array
    {
        return $this->all($sql, $params)[0] ?? null;
    }

    /** @param list<scalar|null> $params */
    public function run(string $sql, array $params = []): int
    {
        $stmt = $this->pdo->prepare($sql);
        $stmt->execute($params);

        return $stmt->rowCount();
    }

    /**
     * @template T
     * @param Closure(): T $fn
     * @return T
     */
    public function tx(Closure $fn): mixed
    {
        // Nested calls join the outer transaction.
        if ($this->pdo->inTransaction()) {
            return $fn();
        }
        $this->pdo->beginTransaction();
        try {
            $result = $fn();
            $this->pdo->commit();

            return $result;
        } catch (Throwable $e) {
            if ($this->pdo->inTransaction()) {
                $this->pdo->rollBack();
            }
            throw $e;
        }
    }
}

/**
 * Schema migrations, applied in order and recorded in schema_migrations. Never edit a released
 * migration; add a new one. SQL is the portable subset of MySQL/MariaDB and SQLite;
 * {opts} becomes the MySQL table options (empty on SQLite). A step can also be a function, for
 * data that needs PHP (e.g. the code key) or SQL that differs between MySQL and SQLite.
 *
 * @return array<int, list<string|Closure(Db): void>>
 */
function migrations(Config $config): array
{
    return [
        1 => [
            'CREATE TABLE flats (
                id VARCHAR(26) NOT NULL PRIMARY KEY,
                code VARCHAR(40) NOT NULL,
                created_at VARCHAR(20) NOT NULL,
                updated_at VARCHAR(20) NOT NULL,
                version INTEGER NOT NULL DEFAULT 1
            ) {opts}',
            'CREATE UNIQUE INDEX flats_code ON flats (code)',
            'CREATE TABLE members (
                id VARCHAR(26) NOT NULL PRIMARY KEY,
                flat_id VARCHAR(26) NOT NULL,
                name VARCHAR(40) NOT NULL,
                token_hash CHAR(64) NOT NULL,
                status VARCHAR(10) NOT NULL DEFAULT \'present\',
                away_from VARCHAR(10) NULL,
                away_until VARCHAR(10) NULL,
                joined_at VARCHAR(20) NOT NULL,
                updated_at VARCHAR(20) NOT NULL,
                removed_at VARCHAR(20) NULL,
                version INTEGER NOT NULL DEFAULT 1,
                FOREIGN KEY (flat_id) REFERENCES flats (id)
            ) {opts}',
            'CREATE UNIQUE INDEX members_token ON members (token_hash)',
            'CREATE INDEX members_flat ON members (flat_id)',
            'CREATE TABLE rate_limits (
                bucket VARCHAR(120) NOT NULL PRIMARY KEY,
                window_start INTEGER NOT NULL,
                hits INTEGER NOT NULL
            ) {opts}',
            'CREATE TABLE audit_log (
                id VARCHAR(26) NOT NULL PRIMARY KEY,
                flat_id VARCHAR(26) NOT NULL,
                member_id VARCHAR(26) NULL,
                action VARCHAR(40) NOT NULL,
                entity VARCHAR(40) NOT NULL,
                entity_id VARCHAR(26) NULL,
                data TEXT NULL,
                created_at VARCHAR(20) NOT NULL
            ) {opts}',
            'CREATE INDEX audit_flat ON audit_log (flat_id, created_at)',
        ],
        2 => [
            // Codes the server picked for flats that are being created (shown before the flat exists).
            'CREATE TABLE code_reservations (
                code VARCHAR(40) NOT NULL PRIMARY KEY,
                expires_at INTEGER NOT NULL
            ) {opts}',
        ],
        3 => [
            // Sync: flats.rev counts every write; flat_scopes remembers the rev of each scope's last write.
            'ALTER TABLE flats ADD COLUMN rev INTEGER NOT NULL DEFAULT 0',
            'CREATE TABLE flat_scopes (
                flat_id VARCHAR(26) NOT NULL,
                scope VARCHAR(20) NOT NULL,
                rev INTEGER NOT NULL,
                PRIMARY KEY (flat_id, scope),
                FOREIGN KEY (flat_id) REFERENCES flats (id)
            ) {opts}',
            'CREATE TABLE todos (
                id VARCHAR(26) NOT NULL PRIMARY KEY,
                flat_id VARCHAR(26) NOT NULL,
                text VARCHAR(500) NOT NULL,
                priority INTEGER NOT NULL DEFAULT 0,
                created_by VARCHAR(26) NULL,
                done_at VARCHAR(20) NULL,
                done_by VARCHAR(26) NULL,
                created_at VARCHAR(20) NOT NULL,
                updated_at VARCHAR(20) NOT NULL,
                version INTEGER NOT NULL DEFAULT 1,
                FOREIGN KEY (flat_id) REFERENCES flats (id)
            ) {opts}',
            'CREATE INDEX todos_flat ON todos (flat_id, done_at)',
        ],
        4 => [
            // Flats get a free-text display name; the 4-word code is only the invite.
            "ALTER TABLE flats ADD COLUMN name VARCHAR(40) NOT NULL DEFAULT 'Our flat'",
            // Money: nothing is ever deleted (deleted_at), so the history stays complete.
            'CREATE TABLE expenses (
                id VARCHAR(26) NOT NULL PRIMARY KEY,
                flat_id VARCHAR(26) NOT NULL,
                title VARCHAR(120) NOT NULL,
                amount_cents INTEGER NOT NULL,
                paid_by VARCHAR(26) NOT NULL,
                spent_on VARCHAR(10) NOT NULL,
                fixed_cost_id VARCHAR(26) NULL,
                period VARCHAR(7) NULL,
                created_by VARCHAR(26) NULL,
                created_at VARCHAR(20) NOT NULL,
                updated_at VARCHAR(20) NOT NULL,
                deleted_at VARCHAR(20) NULL,
                version INTEGER NOT NULL DEFAULT 1,
                FOREIGN KEY (flat_id) REFERENCES flats (id)
            ) {opts}',
            'CREATE INDEX expenses_flat ON expenses (flat_id, deleted_at)',
            // One booking per fixed cost and period, even if two requests book at the same time.
            'CREATE UNIQUE INDEX expenses_period ON expenses (fixed_cost_id, period)',
            'CREATE TABLE expense_shares (
                expense_id VARCHAR(26) NOT NULL,
                member_id VARCHAR(26) NOT NULL,
                share_cents INTEGER NOT NULL,
                PRIMARY KEY (expense_id, member_id),
                FOREIGN KEY (expense_id) REFERENCES expenses (id)
            ) {opts}',
            'CREATE TABLE fixed_costs (
                id VARCHAR(26) NOT NULL PRIMARY KEY,
                flat_id VARCHAR(26) NOT NULL,
                title VARCHAR(120) NOT NULL,
                amount_cents INTEGER NOT NULL,
                paid_by VARCHAR(26) NOT NULL,
                split_between TEXT NULL,
                interval_months INTEGER NOT NULL,
                start_month VARCHAR(7) NOT NULL,
                active INTEGER NOT NULL DEFAULT 1,
                resume_from VARCHAR(7) NULL,
                created_by VARCHAR(26) NULL,
                created_at VARCHAR(20) NOT NULL,
                updated_at VARCHAR(20) NOT NULL,
                deleted_at VARCHAR(20) NULL,
                version INTEGER NOT NULL DEFAULT 1,
                FOREIGN KEY (flat_id) REFERENCES flats (id)
            ) {opts}',
            'CREATE INDEX fixed_costs_flat ON fixed_costs (flat_id)',
            'CREATE TABLE settlements (
                id VARCHAR(26) NOT NULL PRIMARY KEY,
                flat_id VARCHAR(26) NOT NULL,
                from_id VARCHAR(26) NOT NULL,
                to_id VARCHAR(26) NOT NULL,
                amount_cents INTEGER NOT NULL,
                created_by VARCHAR(26) NULL,
                created_at VARCHAR(20) NOT NULL,
                updated_at VARCHAR(20) NOT NULL,
                deleted_at VARCHAR(20) NULL,
                version INTEGER NOT NULL DEFAULT 1,
                FOREIGN KEY (flat_id) REFERENCES flats (id)
            ) {opts}',
            'CREATE INDEX settlements_flat ON settlements (flat_id)',
        ],
        5 => [
            'CREATE TABLE cleaning_plans (
                id VARCHAR(26) NOT NULL PRIMARY KEY,
                flat_id VARCHAR(26) NOT NULL,
                name VARCHAR(60) NOT NULL,
                mode VARCHAR(10) NOT NULL,
                round INTEGER NOT NULL DEFAULT 1,
                created_by VARCHAR(26) NULL,
                created_at VARCHAR(20) NOT NULL,
                updated_at VARCHAR(20) NOT NULL,
                deleted_at VARCHAR(20) NULL,
                version INTEGER NOT NULL DEFAULT 1,
                FOREIGN KEY (flat_id) REFERENCES flats (id)
            ) {opts}',
            'CREATE INDEX cleaning_plans_flat ON cleaning_plans (flat_id, deleted_at)',
            'CREATE TABLE cleaning_tasks (
                id VARCHAR(26) NOT NULL PRIMARY KEY,
                plan_id VARCHAR(26) NOT NULL,
                flat_id VARCHAR(26) NOT NULL,
                name VARCHAR(60) NOT NULL,
                weight INTEGER NOT NULL DEFAULT 1,
                schedule VARCHAR(10) NOT NULL,
                interval_days INTEGER NULL,
                weekdays VARCHAR(20) NULL,
                every_weeks INTEGER NULL,
                anchor_on VARCHAR(10) NOT NULL,
                due_on VARCHAR(10) NOT NULL,
                position INTEGER NOT NULL DEFAULT 0,
                assignee_id VARCHAR(26) NULL,
                last_done_on VARCHAR(10) NULL,
                last_done_by VARCHAR(26) NULL,
                last_done_round INTEGER NULL,
                last_completion_id VARCHAR(26) NULL,
                created_at VARCHAR(20) NOT NULL,
                updated_at VARCHAR(20) NOT NULL,
                deleted_at VARCHAR(20) NULL,
                version INTEGER NOT NULL DEFAULT 1,
                FOREIGN KEY (plan_id) REFERENCES cleaning_plans (id)
            ) {opts}',
            'CREATE INDEX cleaning_tasks_flat ON cleaning_tasks (flat_id, deleted_at)',
            'CREATE INDEX cleaning_tasks_plan ON cleaning_tasks (plan_id)',
            // One row per "done"; the fairness balance is computed from these (see cleaning_balances).
            'CREATE TABLE cleaning_completions (
                id VARCHAR(26) NOT NULL PRIMARY KEY,
                flat_id VARCHAR(26) NOT NULL,
                plan_id VARCHAR(26) NOT NULL,
                task_id VARCHAR(26) NOT NULL,
                member_id VARCHAR(26) NOT NULL,
                weight INTEGER NOT NULL,
                present_ids TEXT NOT NULL,
                round INTEGER NOT NULL,
                done_on VARCHAR(10) NOT NULL,
                prev_state TEXT NOT NULL,
                created_by VARCHAR(26) NULL,
                created_at VARCHAR(20) NOT NULL,
                undone_at VARCHAR(20) NULL,
                FOREIGN KEY (flat_id) REFERENCES flats (id)
            ) {opts}',
            'CREATE INDEX cleaning_completions_flat ON cleaning_completions (flat_id, undone_at)',
            'CREATE INDEX cleaning_completions_task ON cleaning_completions (task_id)',
            'CREATE TABLE tallies (
                id VARCHAR(26) NOT NULL PRIMARY KEY,
                flat_id VARCHAR(26) NOT NULL,
                name VARCHAR(60) NOT NULL,
                period VARCHAR(10) NOT NULL,
                created_by VARCHAR(26) NULL,
                created_at VARCHAR(20) NOT NULL,
                updated_at VARCHAR(20) NOT NULL,
                deleted_at VARCHAR(20) NULL,
                version INTEGER NOT NULL DEFAULT 1,
                FOREIGN KEY (flat_id) REFERENCES flats (id)
            ) {opts}',
            'CREATE INDEX tallies_flat ON tallies (flat_id, deleted_at)',
            'CREATE TABLE tally_marks (
                id VARCHAR(26) NOT NULL PRIMARY KEY,
                flat_id VARCHAR(26) NOT NULL,
                tally_id VARCHAR(26) NOT NULL,
                member_id VARCHAR(26) NOT NULL,
                done_on VARCHAR(10) NOT NULL,
                created_by VARCHAR(26) NULL,
                created_at VARCHAR(20) NOT NULL,
                undone_at VARCHAR(20) NULL,
                FOREIGN KEY (tally_id) REFERENCES tallies (id)
            ) {opts}',
            'CREATE INDEX tally_marks_tally ON tally_marks (tally_id, done_on)',
            // The day the cleaning scope was last marked changed, so due states roll over once a day.
            'ALTER TABLE flats ADD COLUMN cleaning_day VARCHAR(10) NULL',
        ],
        6 => [
            // To-dos moved by hand keep their place (ISO date-time with milliseconds); others bump weekly.
            'ALTER TABLE todos ADD COLUMN sort_at VARCHAR(24) NULL',
        ],
        7 => [
            // Flatmates can be added by name before they have the app. Until someone claims such a
            // member (joins as them), claimed_at is NULL and token_hash is the hash of a token
            // nobody was given, so it can't sign in.
            'ALTER TABLE members ADD COLUMN claimed_at VARCHAR(20) NULL',
            'UPDATE members SET claimed_at = joined_at',
        ],
        8 => [
            // A fixed cost can list its parts (rent, utilities …; display only) and be split by
            // room size, fixed percentages or net income instead of equally. Both are JSON, NULL =
            // no parts / equal split.
            'ALTER TABLE fixed_costs ADD COLUMN parts TEXT NULL',
            'ALTER TABLE fixed_costs ADD COLUMN split TEXT NULL',
        ],
        9 => [
            // A buffer added to everyone's share of a fixed cost each period (e.g. towards a
            // utilities top-up later); the booked expense is the amount plus all buffers.
            'ALTER TABLE fixed_costs ADD COLUMN buffer_cents INTEGER NOT NULL DEFAULT 0',
        ],
        10 => [
            // Fixed costs are no longer booked as expenses: the money page only settles one-off
            // expenses, and the fixed costs screen shows what everyone pays per month and to whom.
            // One split per flat divides all fixed costs that aren't shared equally. The latest
            // cost's split and buffer become the flat's, costs without one are shared equally, and
            // the bookings made so far are deleted (soft, they stay in the history).
            // fixed_costs.split_between, start_month, resume_from, parts, split and buffer_cents
            // are no longer used.
            'CREATE TABLE fixed_splits (
                flat_id VARCHAR(26) NOT NULL PRIMARY KEY,
                split TEXT NULL,
                buffer_cents INTEGER NOT NULL DEFAULT 0,
                updated_at VARCHAR(20) NOT NULL,
                version INTEGER NOT NULL DEFAULT 1,
                FOREIGN KEY (flat_id) REFERENCES flats (id)
            ) {opts}',
            'ALTER TABLE fixed_costs ADD COLUMN split_equally INTEGER NOT NULL DEFAULT 0',
            'INSERT INTO fixed_splits (flat_id, split, buffer_cents, updated_at)
             SELECT f.flat_id, f.split, f.buffer_cents, f.updated_at FROM fixed_costs f
             WHERE f.id = (SELECT MAX(g.id) FROM fixed_costs g
                 WHERE g.flat_id = f.flat_id AND g.deleted_at IS NULL AND (g.split IS NOT NULL OR g.buffer_cents > 0))',
            'UPDATE fixed_costs SET split_equally = 1
             WHERE split IS NULL AND flat_id IN (SELECT flat_id FROM fixed_splits)',
            'UPDATE expenses SET deleted_at = updated_at, version = version + 1
             WHERE fixed_cost_id IS NOT NULL AND deleted_at IS NULL',
        ],
        11 => [
            // Putzplan v2: a task is due on a weekday, every N days, or both (start on that
            // weekday, then every N days). Weekday tasks keep their first weekday; "every N weeks"
            // becomes N × 7 days. Effort is now only normal (3) or small (1, a third), so all
            // tasks and past completions count as normal. cleaning_tasks.schedule is still
            // written for older rows; weekdays and every_weeks are no longer used.
            'ALTER TABLE cleaning_tasks ADD COLUMN weekday INTEGER NULL',
            "UPDATE cleaning_tasks SET weekday = SUBSTR(weekdays, 1, 1) + 0,
                interval_days = CASE WHEN every_weeks > 1 THEN every_weeks * 7 ELSE NULL END
             WHERE schedule = 'weekdays'",
            'UPDATE cleaning_tasks SET weight = 3',
            'UPDATE cleaning_completions SET weight = 3',
        ],
        12 => [
            // Invite codes are no longer stored readable: code_hash (HMAC with the server's code
            // key) finds a flat, code_sealed (encrypted with the same key) shows members their code.
            'ALTER TABLE flats ADD COLUMN code_hash CHAR(64) NULL',
            'ALTER TABLE flats ADD COLUMN code_sealed VARCHAR(200) NULL',
            // (It filled both from the old code; migration 13 drops them again, so it no longer does.)
            static function (Db $db): void {
                $db->pdo->exec($db->driver === 'mysql' ? 'DROP INDEX flats_code ON flats' : 'DROP INDEX flats_code');
            },
            'ALTER TABLE flats DROP COLUMN code',
            'CREATE UNIQUE INDEX flats_code_hash ON flats (code_hash)',
            // Reservations last an hour; open ones are dropped and the app simply asks again.
            'DROP TABLE code_reservations',
            'CREATE TABLE code_reservations (
                code_hash CHAR(64) NOT NULL PRIMARY KEY,
                expires_at INTEGER NOT NULL
            ) {opts}',
        ],
        13 => [
            // The invitation code is made on the phone and never reaches the server
            // (docs/PROTOCOL-vault.md). The server gets a join value derived from it and stores
            // join_lookup = HMAC(code key, join); code_rev counts new codes (0 = none yet).
            // Old codes can't be converted (that would need the code), so flats from before
            // keep working but need a new invitation code from a member (Settings).
            'ALTER TABLE flats ADD COLUMN join_lookup CHAR(64) NULL',
            'ALTER TABLE flats ADD COLUMN code_rev INTEGER NOT NULL DEFAULT 0',
            static function (Db $db): void {
                $db->pdo->exec($db->driver === 'mysql' ? 'DROP INDEX flats_code_hash ON flats' : 'DROP INDEX flats_code_hash');
            },
            'ALTER TABLE flats DROP COLUMN code_hash',
            'ALTER TABLE flats DROP COLUMN code_sealed',
            'CREATE UNIQUE INDEX flats_join_lookup ON flats (join_lookup)',
            'DROP TABLE code_reservations',
        ],
        14 => [
            // Flat info transfer (docs/PROTOCOL-vault.md). The server only relays ciphertext: a
            // device's public key, address boxes of a request, and info envelopes. Requests and
            // envelopes last 24 h at most; boxes go as soon as a request is answered or declined.
            // Keys, boxes and envelopes are base64url without padding.
            'CREATE TABLE vault_devices (
                id VARCHAR(26) NOT NULL PRIMARY KEY,
                flat_id VARCHAR(26) NOT NULL,
                member_id VARCHAR(26) NOT NULL,
                token_hash CHAR(64) NOT NULL,
                pubkey VARCHAR(43) NOT NULL,
                created_at VARCHAR(20) NOT NULL,
                FOREIGN KEY (flat_id) REFERENCES flats (id),
                FOREIGN KEY (member_id) REFERENCES members (id)
            ) {opts}',
            'CREATE UNIQUE INDEX vault_devices_token ON vault_devices (token_hash)',
            'CREATE INDEX vault_devices_flat ON vault_devices (flat_id)',
            'CREATE TABLE vault_requests (
                id VARCHAR(26) NOT NULL PRIMARY KEY,
                flat_id VARCHAR(26) NOT NULL,
                device_id VARCHAR(26) NOT NULL,
                status VARCHAR(10) NOT NULL,
                closed_by VARCHAR(26) NULL,
                created_at VARCHAR(20) NOT NULL,
                expires_at VARCHAR(20) NOT NULL,
                FOREIGN KEY (flat_id) REFERENCES flats (id),
                FOREIGN KEY (device_id) REFERENCES vault_devices (id)
            ) {opts}',
            'CREATE INDEX vault_requests_flat ON vault_requests (flat_id, status)',
            'CREATE TABLE vault_request_boxes (
                request_id VARCHAR(26) NOT NULL,
                device_id VARCHAR(26) NOT NULL,
                ephemeral VARCHAR(43) NOT NULL,
                box TEXT NOT NULL,
                PRIMARY KEY (request_id, device_id),
                FOREIGN KEY (request_id) REFERENCES vault_requests (id),
                FOREIGN KEY (device_id) REFERENCES vault_devices (id)
            ) {opts}',
            // MEDIUMTEXT on MySQL: an info box may be up to 256 KB (about 350 KB as base64).
            static function (Db $db): void {
                $opts = $db->driver === 'mysql' ? 'ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci' : '';
                $db->pdo->exec('CREATE TABLE vault_envelopes (
                    id VARCHAR(26) NOT NULL PRIMARY KEY,
                    device_id VARCHAR(26) NOT NULL,
                    from_member_id VARCHAR(26) NOT NULL,
                    ephemeral VARCHAR(43) NOT NULL,
                    box ' . ($db->driver === 'mysql' ? 'MEDIUMTEXT' : 'TEXT') . ' NOT NULL,
                    created_at VARCHAR(20) NOT NULL,
                    expires_at VARCHAR(20) NOT NULL,
                    FOREIGN KEY (device_id) REFERENCES vault_devices (id),
                    FOREIGN KEY (from_member_id) REFERENCES members (id)
                ) ' . $opts);
            },
            'CREATE INDEX vault_envelopes_device ON vault_envelopes (device_id)',
        ],
        15 => [
            // Deleting a flat: with flatmates it takes a request that another member confirms
            // (it lapses after 7 days). A deleted flat leaves only the hashes of its members'
            // tokens behind for 30 days, so their other devices hear "deleted", not "removed".
            'ALTER TABLE flats ADD COLUMN deletion_requested_by VARCHAR(26) NULL',
            'ALTER TABLE flats ADD COLUMN deletion_expires_at VARCHAR(20) NULL',
            'CREATE TABLE flat_tombstones (
                token_hash CHAR(64) NOT NULL PRIMARY KEY,
                deleted_at VARCHAR(20) NOT NULL
            ) {opts}',
        ],
        16 => [
            // A member can be signed in on several devices (phone, laptop, web): each device has
            // its own token. members.token_hash is no longer used for signing in; it keeps a hash
            // nobody holds (the column and its unique index stay so older rows needn't change).
            'CREATE TABLE member_tokens (
                token_hash CHAR(64) NOT NULL PRIMARY KEY,
                member_id VARCHAR(26) NOT NULL,
                flat_id VARCHAR(26) NOT NULL,
                created_at VARCHAR(20) NOT NULL,
                FOREIGN KEY (member_id) REFERENCES members (id),
                FOREIGN KEY (flat_id) REFERENCES flats (id)
            ) {opts}',
            'CREATE INDEX member_tokens_member ON member_tokens (member_id)',
            'CREATE INDEX member_tokens_flat ON member_tokens (flat_id)',
            'INSERT INTO member_tokens (token_hash, member_id, flat_id, created_at)
             SELECT token_hash, id, flat_id, claimed_at FROM members
             WHERE claimed_at IS NOT NULL AND removed_at IS NULL',
        ],
        17 => [
            // Tallies count a rolling window by default (the last 7 days, or the last 4 weeks),
            // and can be reset by hand: strokes with an id up to reset_after (a ULID made at the
            // reset, so the cut is to the millisecond) no longer count.
            'ALTER TABLE tallies ADD COLUMN rolling SMALLINT NOT NULL DEFAULT 1',
            'ALTER TABLE tallies ADD COLUMN reset_after VARCHAR(26) NULL',
            'ALTER TABLE tallies ADD COLUMN reset_on VARCHAR(10) NULL',
        ],
    ];
}

/** @param array<int, mixed> $migrations */
function latest_migration(array $migrations): int
{
    return $migrations === [] ? 0 : max(array_keys($migrations));
}

/** The schema version the database is at (0 for a fresh one). */
function schema_version(Db $db): int
{
    try {
        return as_int($db->one('SELECT MAX(version) AS v FROM schema_migrations')['v'] ?? 0);
    } catch (PDOException) {
        return 0;
    }
}

/** @return list<int> the versions applied now */
function migrate(Db $db, Config $config): array
{
    $migrations = migrations($config);
    $latest = latest_migration($migrations);
    // The common case on every request: one cheap query, no DDL, no lock.
    if (schema_version($db) >= $latest) {
        return [];
    }

    // Two requests right after an update must not both run the same migration.
    $release = migration_lock($db, $config);
    try {
        return migrate_locked($db, $migrations);
    } finally {
        $release();
    }
}

/** @return Closure(): void releases the lock */
function migration_lock(Db $db, Config $config): Closure
{
    if ($db->driver === 'mysql') {
        $got = as_int($db->one("SELECT GET_LOCK('flatzhare_migrate', 60) AS l")['l'] ?? 0);
        if ($got !== 1) {
            throw new RuntimeException('Timed out waiting for another migration to finish.');
        }

        return static function () use ($db): void {
            $db->one("SELECT RELEASE_LOCK('flatzhare_migrate') AS l");
        };
    }
    if ($db->driver === 'sqlite' && str_starts_with($config->dbDsn, 'sqlite:') && !str_contains($config->dbDsn, ':memory:')) {
        $handle = fopen(substr($config->dbDsn, strlen('sqlite:')) . '.migrate.lock', 'c');
        if ($handle !== false && flock($handle, LOCK_EX)) {
            return static function () use ($handle): void {
                flock($handle, LOCK_UN);
                fclose($handle);
            };
        }
    }

    return static function (): void {};
}

/**
 * @param array<int, list<string|Closure(Db): void>> $migrations
 * @return list<int>
 */
function migrate_locked(Db $db, array $migrations): array
{
    $opts = $db->driver === 'mysql' ? 'ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci' : '';
    $db->pdo->exec('CREATE TABLE IF NOT EXISTS schema_migrations (
        version INTEGER NOT NULL PRIMARY KEY,
        applied_at VARCHAR(20) NOT NULL
    ) ' . $opts);
    // Read again under the lock: another request may have just finished.
    $current = schema_version($db);

    $applied = [];
    foreach ($migrations as $version => $statements) {
        if ($version <= $current) {
            continue;
        }
        // MySQL commits DDL implicitly, so a failed migration can be partial there; keep each one small.
        foreach ($statements as $step) {
            if ($step instanceof Closure) {
                $step($db);
            } else {
                $db->pdo->exec(str_replace('{opts}', $opts, $step));
            }
        }
        $db->run('INSERT INTO schema_migrations (version, applied_at) VALUES (?, ?)', [$version, now_iso()]);
        $applied[] = $version;
    }

    return $applied;
}

// ============================================================================ ids, tokens, codes, time

function now_iso(): string
{
    return gmdate('Y-m-d\TH:i:s\Z');
}

function today(string $timezone): string
{
    return (new DateTimeImmutable('now', new DateTimeZone($timezone)))->format('Y-m-d');
}

/**
 * A ULID: 26 chars Crockford Base32, sortable by creation time. Monotonic within a request: ids
 * made in the same millisecond count up from the last one, so rows written one after the other
 * (e.g. audit entries) sort in that order.
 */
function ulid(): string
{
    static $lastTime = -1;
    /** @var list<int> $random */
    static $random = [];
    $alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';
    $time = max((int) floor(microtime(true) * 1000), $lastTime);
    if ($time === $lastTime) {
        for ($i = 15; $i >= 0 && ++$random[$i] === 32; $i--) {
            $random[$i] = 0;
        }
    } else {
        $random = [];
        for ($i = 0; $i < 16; $i++) {
            // The top bit stays clear, so counting up never runs out.
            $random[] = random_int(0, $i === 0 ? 15 : 31);
        }
    }
    $lastTime = $time;
    $out = '';
    for ($i = 0; $i < 10; $i++) {
        $out = $alphabet[$time % 32] . $out;
        $time = intdiv($time, 32);
    }
    foreach ($random as $digit) {
        $out .= $alphabet[$digit];
    }

    return $out;
}

/** A 256-bit member token, base64url. Only its SHA-256 is stored. */
function new_token(): string
{
    return rtrim(strtr(base64_encode(random_bytes(32)), '+/', '-_'), '=');
}

function token_hash(string $token): string
{
    return hash('sha256', $token);
}

/**
 * The `join` value of a request body: 32 bytes as base64url without padding. Phones derive it
 * from the invitation code (Argon2id, then HKDF); the code itself never reaches the server.
 *
 * @param array<string, mixed> $body
 * @return string the raw bytes
 */
function body_join(array $body): string
{
    $raw = $body['join'] ?? null;
    $bytes = is_string($raw) && preg_match('/^[A-Za-z0-9_-]{43}$/', $raw) === 1
        ? base64_decode(strtr($raw, '-_', '+/') . '=', true)
        : false;
    if ($bytes === false || strlen($bytes) !== 32) {
        throw invalid('join', 'join must be 32 bytes as base64url, derived from the invitation code.');
    }

    return $bytes;
}

/**
 * How a flat is found by its join value. Keyed with the code key (kept outside the database),
 * so a database dump alone can't be used to test guessed codes.
 */
function join_lookup(string $join, string $key): string
{
    return hash_hmac('sha256', $join, $key);
}

/** An away status ends after its until date (the member is away through that day). */
function away_expired(?string $awayUntil, string $today): bool
{
    return $awayUntil !== null && $awayUntil < $today;
}

// ============================================================================ sync

/** The parts of a flat's data that GET /v1/flat/changes reports (ChangeScope in the contract). */
const SCOPES = ['flat', 'todos', 'money', 'cleaning', 'vault'];

/** Records a write to $scope, so other devices see it in GET /v1/flat/changes. */
function touch(Db $db, string $flatId, string $scope): void
{
    $db->tx(static function () use ($db, $flatId, $scope): void {
        // The UPDATE locks the flat row, so concurrent writers get distinct revs.
        $db->run('UPDATE flats SET rev = rev + 1 WHERE id = ?', [$flatId]);
        $rev = as_int($db->one('SELECT rev FROM flats WHERE id = ?', [$flatId])['rev'] ?? 0);
        if ($db->run('UPDATE flat_scopes SET rev = ? WHERE flat_id = ? AND scope = ?', [$rev, $flatId, $scope]) === 0) {
            $db->run('INSERT INTO flat_scopes (flat_id, scope, rev) VALUES (?, ?, ?)', [$flatId, $scope, $rev]);
        }
    });
}

// ============================================================================ rate limiting

/**
 * Fixed-window counter. Returns false when the bucket is over its limit. Every step is a single
 * conditional statement, so requests sent in parallel can't all read "room left" and slip past it.
 */
function rate_limit(Db $db, string $bucket, int $limit, int $windowSeconds): bool
{
    if ($limit < 1) {
        return false;
    }
    $now = time();
    if (random_int(1, 100) === 1) {
        $db->run('DELETE FROM rate_limits WHERE window_start < ?', [$now - 86400]);
    }
    $expired = $now - $windowSeconds;
    $count = static fn(): bool => $db->run(
        'UPDATE rate_limits SET hits = hits + 1 WHERE bucket = ? AND window_start > ? AND hits < ?',
        [$bucket, $expired, $limit],
    ) === 1;
    if ($count()) {
        return true;
    }
    // The window ran out: a new one starts with this hit.
    if ($db->run('UPDATE rate_limits SET window_start = ?, hits = 1 WHERE bucket = ? AND window_start <= ?', [$now, $bucket, $expired]) === 1) {
        return true;
    }
    try {
        $db->run('INSERT INTO rate_limits (bucket, window_start, hits) VALUES (?, ?, 1)', [$bucket, $now]);

        return true;
    } catch (PDOException) {
        // The bucket is full, or a parallel request just made it: count there if there is room.
        return $count();
    }
}

function too_many(): ApiError
{
    return new ApiError(429, 'rate_limited', 'Too many attempts. Please wait a while and try again.');
}

// ============================================================================ request context + validation

final class Ctx
{
    /** @var array<string, mixed>|null */
    private ?array $member = null;

    public function __construct(
        public readonly Config $config,
        public readonly Db $db,
        public readonly Request $req,
    ) {}

    /**
     * The authenticated member's row, or 401.
     *
     * @return array<string, mixed>
     */
    public function member(): array
    {
        if ($this->member !== null) {
            return $this->member;
        }
        $auth = $this->req->header('authorization') ?? '';
        if (preg_match('/^Bearer\s+(\S+)$/i', $auth, $m) !== 1) {
            throw new ApiError(401, 'unauthorized', 'Missing member token.');
        }
        $row = $this->db->one(
            'SELECT m.* FROM member_tokens t JOIN members m ON m.id = t.member_id
             WHERE t.token_hash = ? AND m.removed_at IS NULL',
            [token_hash($m[1])],
        );
        if ($row === null) {
            if ($this->db->one('SELECT token_hash FROM flat_tombstones WHERE token_hash = ?', [token_hash($m[1])]) !== null) {
                throw new ApiError(410, 'flat_deleted', 'This flat was deleted.');
            }
            throw new ApiError(401, 'unauthorized', 'Unknown or revoked member token.');
        }

        return $this->member = $row;
    }

    public function flatId(): string
    {
        return as_string($this->member()['flat_id']);
    }

    public function memberId(): string
    {
        return as_string($this->member()['id']);
    }

    public function today(): string
    {
        return today($this->config->timezone);
    }
}

function invalid(string $field, string $message): ApiError
{
    return new ApiError(422, 'validation_failed', $message, ['field' => $field]);
}

/**
 * A display name: trimmed, inner whitespace collapsed, 1..$max characters, no control characters.
 *
 * @param array<string, mixed> $body
 */
function body_name(array $body, string $field, int $max, bool $required): ?string
{
    $value = $body[$field] ?? null;
    if ($value === null) {
        if ($required) {
            throw invalid($field, "$field is required.");
        }

        return null;
    }
    if (!is_string($value)) {
        throw invalid($field, "$field must be a string.");
    }
    $clean = preg_replace('/\s+/u', ' ', trim($value));
    if ($clean === null || preg_match('/\p{Cc}/u', $clean) === 1) {
        throw invalid($field, "$field contains invalid characters.");
    }
    $length = mb_strlen($clean);
    if ($length < 1 || $length > $max) {
        throw invalid($field, "$field must be 1 to $max characters.");
    }

    return $clean;
}

/** @param array<string, mixed> $body */
function body_date(array $body, string $field): ?string
{
    $value = $body[$field] ?? null;
    if ($value === null) {
        return null;
    }
    if (
        !is_string($value)
        || preg_match('/^(\d{4})-(\d{2})-(\d{2})$/', $value, $m) !== 1
        || !checkdate((int) $m[2], (int) $m[3], (int) $m[1])
    ) {
        throw invalid($field, "$field must be a date (YYYY-MM-DD).");
    }

    return $value;
}

/** Optimistic concurrency: a given If-Match must equal the current version. */
function check_if_match(Request $req, mixed $currentVersion): void
{
    $header = $req->header('if-match');
    if ($header === null || trim($header) === '' || trim($header) === '*') {
        return;
    }
    $given = trim(preg_replace('/^W\//', '', trim($header)) ?? '', '"');
    if ($given !== as_string($currentVersion)) {
        throw conflict();
    }
}

function conflict(): ApiError
{
    return new ApiError(409, 'conflict', 'This was changed by someone else. Refresh and try again.');
}

/** @param array<string, mixed>|null $data */
function audit(Db $db, string $flatId, ?string $memberId, string $action, string $entity, ?string $entityId, ?array $data = null): void
{
    $db->run(
        'INSERT INTO audit_log (id, flat_id, member_id, action, entity, entity_id, data, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
        [ulid(), $flatId, $memberId, $action, $entity, $entityId, $data === null ? null : json_encode($data, JSON_THROW_ON_ERROR), now_iso()],
    );
}

// ============================================================================ serialisation

/**
 * @param array<string, mixed> $row
 * @return array<string, mixed>
 */
function flat_json(array $row, Config $config): array
{
    return [
        'id' => as_string($row['id']),
        'name' => as_string($row['name']),
        // The server never knows the code; members' phones do. 0 = no code yet.
        'code_rev' => $row['join_lookup'] === null ? 0 : as_int($row['code_rev']),
        'deletion' => pending_deletion($row) === null ? null : [
            'requested_by' => as_string($row['deletion_requested_by']),
            'expires_at' => as_string($row['deletion_expires_at']),
        ],
        'created_at' => as_string($row['created_at']),
        'updated_at' => as_string($row['updated_at']),
        'version' => as_int($row['version']),
    ];
}

/**
 * @param array<string, mixed> $row
 * @return array<string, mixed>
 */
function member_json(array $row): array
{
    return [
        'id' => as_string($row['id']),
        'name' => as_string($row['name']),
        'status' => as_string($row['status']),
        'away_from' => $row['away_from'] === null ? null : as_string($row['away_from']),
        'away_until' => $row['away_until'] === null ? null : as_string($row['away_until']),
        'joined' => ($row['claimed_at'] ?? null) !== null,
        'logins' => as_int($row['logins'] ?? 0),
        'joined_at' => as_string($row['joined_at']),
        'updated_at' => as_string($row['updated_at']),
        'version' => as_int($row['version']),
    ];
}

/** Selects members with `logins`, the number of devices signed in as each. */
const MEMBER_SELECT = 'SELECT m.*, (SELECT COUNT(*) FROM member_tokens t WHERE t.member_id = m.id) AS logins FROM members m';

/** Active members a flat may have; keeps a leaked code from filling a flat with junk. */
const MAX_MEMBERS = 30;

/** Throws when $adding more members would go over MAX_MEMBERS. */
function check_member_room(Db $db, string $flatId, int $adding = 1): void
{
    $count = as_int($db->one('SELECT COUNT(*) AS n FROM members WHERE flat_id = ? AND removed_at IS NULL', [$flatId])['n'] ?? 0);
    if ($count + $adding > MAX_MEMBERS) {
        throw new ApiError(409, 'flat_full', 'A flat can have at most ' . MAX_MEMBERS . ' members.');
    }
}

/**
 * Adds a flatmate by name who hasn't joined yet. They get a token hash nobody holds, so they
 * can't sign in until they claim the member through the invite.
 */
function insert_unclaimed_member(Db $db, string $flatId, string $name, string $now): string
{
    $id = ulid();
    $db->run(
        'INSERT INTO members (id, flat_id, name, token_hash, joined_at, updated_at) VALUES (?, ?, ?, ?, ?, ?)',
        [$id, $flatId, $name, token_hash(new_token()), $now, $now],
    );

    return $id;
}

/** Signs a member in on one more device: [token] becomes one of their logins. */
function add_member_token(Db $db, string $flatId, string $memberId, string $token, string $now): void
{
    $db->run(
        'INSERT INTO member_tokens (token_hash, member_id, flat_id, created_at) VALUES (?, ?, ?, ?)',
        [token_hash($token), $memberId, $flatId, $now],
    );
}

/**
 * How two names compare: case and spacing don't matter, so "anna  b" is "Anna B".
 */
function name_key(string $name): string
{
    return mb_strtolower(preg_replace('/\s+/u', ' ', trim($name)) ?? $name);
}

/** Two flatmates with the same name: one of them picks another, e.g. with an initial. */
function name_taken(string $field, string $name): ApiError
{
    return new ApiError(
        409,
        'name_taken',
        "Someone in the flat is already called $name. Pick a different name, e.g. with an initial.",
        ['field' => $field],
    );
}

/**
 * Current flatmates can't share a name ($exceptId: the member being renamed or claimed). When
 * someone new joins under the name of a flatmate who was added by name and hasn't joined yet,
 * it's probably them: `name_unclaimed` tells the app to offer picking that name instead.
 */
function check_name_free(Db $db, string $flatId, string $name, string $field, ?string $exceptId = null, bool $joining = false): void
{
    $key = name_key($name);
    $members = $db->all('SELECT id, name, claimed_at FROM members WHERE flat_id = ? AND removed_at IS NULL', [$flatId]);
    foreach ($members as $m) {
        if ($m['id'] === $exceptId || name_key(as_string($m['name'])) !== $key) {
            continue;
        }
        if ($joining && $m['claimed_at'] === null) {
            throw new ApiError(
                409,
                'name_unclaimed',
                "$name is already on the list. If that's you, pick your name; otherwise choose a different one.",
                ['field' => $field],
            );
        }
        throw name_taken($field, $name);
    }
}

/**
 * Optional list of flatmate names, e.g. from the create form. A name that comes twice, or is
 * $except (the creator's own name), is `name_taken`.
 *
 * @param array<string, mixed> $body
 * @return list<string>
 */
function body_names(array $body, string $field, ?string $except = null): array
{
    $raw = $body[$field] ?? null;
    if ($raw === null) {
        return [];
    }
    if (!is_array($raw) || !array_is_list($raw) || count($raw) >= MAX_MEMBERS) {
        throw invalid($field, "$field must be a list of fewer than " . MAX_MEMBERS . ' names.');
    }
    $seen = $except === null ? [] : [name_key($except) => true];
    $names = [];
    foreach ($raw as $value) {
        $name = (string) body_name(['name' => $value], 'name', 40, true);
        $key = name_key($name);
        if (isset($seen[$key])) {
            throw name_taken($field, $name);
        }
        $seen[$key] = true;
        $names[] = $name;
    }

    return $names;
}

/**
 * Ends expired away statuses, then returns the FlatState for $meId.
 *
 * @return array<string, mixed>
 */
function flat_state(Ctx $ctx, string $flatId, string $meId): array
{
    $db = $ctx->db;
    expire_away($ctx, $flatId);
    $members = $db->all(MEMBER_SELECT . ' WHERE m.flat_id = ? AND m.removed_at IS NULL ORDER BY m.joined_at, m.id', [$flatId]);
    $flat = $db->one('SELECT * FROM flats WHERE id = ?', [$flatId]);
    if ($flat === null) {
        throw new ApiError(404, 'not_found', 'Flat not found.');
    }

    return [
        'me_id' => $meId,
        'flat' => flat_json($flat, $ctx->config),
        'members' => array_map(member_json(...), $members),
    ];
}

/** Ends away statuses whose until date has passed. */
function expire_away(Ctx $ctx, string $flatId): void
{
    $db = $ctx->db;
    $db->tx(static function () use ($ctx, $db, $flatId): void {
        $ended = $db->run(
            "UPDATE members SET status = 'present', away_from = NULL, away_until = NULL, updated_at = ?, version = version + 1
             WHERE flat_id = ? AND removed_at IS NULL AND status = 'away' AND away_until IS NOT NULL AND away_until < ?",
            [now_iso(), $flatId, $ctx->today()],
        );
        if ($ended > 0) {
            touch($db, $flatId, 'flat');
        }
    });
}

/**
 * @param array<string, mixed> $row
 * @return array<string, mixed>
 */
function todo_json(array $row): array
{
    $str = static fn(mixed $v): ?string => $v === null ? null : as_string($v);

    return [
        'id' => as_string($row['id']),
        'text' => as_string($row['text']),
        'priority' => as_int($row['priority']) === 1,
        'created_by' => $str($row['created_by']),
        'created_at' => as_string($row['created_at']),
        'updated_at' => as_string($row['updated_at']),
        'done_at' => $str($row['done_at']),
        'done_by' => $str($row['done_by']),
        'sort_at' => $str($row['sort_at'] ?? null),
        'version' => as_int($row['version']),
    ];
}

// ============================================================================ handlers

function health(Ctx $ctx): Response
{
    $ctx->db->one('SELECT 1 AS ok');

    return new Response(200, ['status' => 'ok', 'api_version' => API_VERSION, 'min_app_version' => $ctx->config->minAppVersion]);
}

function create_flat(Ctx $ctx): Response
{
    $body = $ctx->req->json();
    $lookup = join_lookup(body_join($body), $ctx->config->codeKey);
    $flatName = (string) body_name($body, 'name', 40, true);
    $memberName = (string) body_name($body, 'member_name', 40, true);
    $flatmates = body_names($body, 'flatmates', $memberName);
    if (!rate_limit($ctx->db, 'create-ip:' . $ctx->req->ip, $ctx->config->createLimitIp, 3600)) {
        throw too_many();
    }

    $token = new_token();
    [$flatId, $memberId] = $ctx->db->tx(static function () use ($ctx, $lookup, $flatName, $memberName, $flatmates, $token): array {
        $db = $ctx->db;
        check_code_free($db, $lookup);
        $now = now_iso();
        $flatId = ulid();
        $memberId = ulid();
        $db->run(
            'INSERT INTO flats (id, name, join_lookup, code_rev, created_at, updated_at) VALUES (?, ?, ?, 1, ?, ?)',
            [$flatId, $flatName, $lookup, $now, $now],
        );
        $db->run(
            'INSERT INTO members (id, flat_id, name, token_hash, joined_at, claimed_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?)',
            [$memberId, $flatId, $memberName, token_hash(new_token()), $now, $now, $now],
        );
        add_member_token($db, $flatId, $memberId, $token, $now);
        audit($db, $flatId, $memberId, 'flat.create', 'flat', $flatId, ['name' => $flatName]);
        foreach ($flatmates as $name) {
            $id = insert_unclaimed_member($db, $flatId, $name, $now);
            audit($db, $flatId, $memberId, 'member.add', 'member', $id, ['name' => $name]);
        }

        return [$flatId, $memberId];
    });

    return new Response(201, ['token' => $token, 'state' => flat_state($ctx, $flatId, $memberId)]);
}

/**
 * Another flat already has this code (1 in 2^41 per flat by chance): the phone picks new words.
 */
function check_code_free(Db $db, string $lookup): void
{
    if ($db->one('SELECT 1 AS x FROM flats WHERE join_lookup = ?', [$lookup]) !== null) {
        throw new ApiError(409, 'code_taken', 'This invitation code is taken. Pick new words.');
    }
}

/**
 * The flat behind a join value, for the join endpoints. Rate-limited per IP under $limitKey.
 *
 * @param array<string, mixed> $body
 * @return array<string, mixed> the flat row
 */
function flat_for_join(Ctx $ctx, array $body, string $limitKey): array
{
    if (!rate_limit($ctx->db, $limitKey . ':' . $ctx->req->ip, $ctx->config->joinLimitIp, 3600)) {
        throw too_many();
    }
    $lookup = join_lookup(body_join($body), $ctx->config->codeKey);
    $flat = $ctx->db->one('SELECT * FROM flats WHERE join_lookup = ?', [$lookup]);
    if ($flat === null) {
        throw new ApiError(404, 'not_found', 'No flat has this code. Check the words or ask for a new invite.');
    }

    return $flat;
}

/**
 * What a new device sees before joining: the flat's name and its flatmates, so the newcomer can
 * pick themselves (also someone who already uses the app on another device). The code alone
 * lets anyone join, so these names are no more exposed than the flat itself.
 */
function join_preview(Ctx $ctx): Response
{
    $flat = flat_for_join($ctx, $ctx->req->json(), 'preview-ip');
    $members = $ctx->db->all(
        'SELECT id, name, claimed_at FROM members WHERE flat_id = ? AND removed_at IS NULL ORDER BY name, id',
        [$flat['id']],
    );

    return new Response(200, [
        'flat_name' => as_string($flat['name']),
        'members' => array_map(static fn(array $m): array => [
            'id' => as_string($m['id']),
            'name' => as_string($m['name']),
            'joined' => $m['claimed_at'] !== null,
        ], $members),
    ]);
}

/**
 * Joins under a new name (`member_name`) or as a flatmate from join_preview (`member_id`).
 * Picking a flatmate keeps their history, shares and cleaning tasks; one who already joined is
 * then signed in on this device too (their other devices stay signed in).
 */
function join_flat(Ctx $ctx): Response
{
    $body = $ctx->req->json();
    $flat = flat_for_join($ctx, $body, 'join-ip');
    $flatId = as_string($flat['id']);
    $claimId = $body['member_id'] ?? null;
    if ($claimId !== null && !is_string($claimId)) {
        throw invalid('member_id', 'member_id must be a string.');
    }
    $memberName = body_name($body, 'member_name', 40, $claimId === null);
    if (!rate_limit($ctx->db, 'join-flat:' . $flatId, $ctx->config->joinLimitFlat, 3600)) {
        throw too_many();
    }

    $token = new_token();
    $memberId = $ctx->db->tx(static function () use ($ctx, $flatId, $claimId, $memberName, $token): string {
        $db = $ctx->db;
        $now = now_iso();
        if ($claimId !== null) {
            $target = $db->one(
                'SELECT * FROM members WHERE id = ? AND flat_id = ? AND removed_at IS NULL',
                [$claimId, $flatId],
            );
            if ($target === null) {
                throw new ApiError(404, 'not_found', 'This flatmate is no longer in the flat.');
            }
            $name = $memberName ?? as_string($target['name']);
            if ($memberName !== null) {
                check_name_free($db, $flatId, $memberName, 'member_name', $claimId);
            }
            $first = $target['claimed_at'] === null;
            if ($first || $name !== $target['name']) {
                $db->run(
                    'UPDATE members SET name = ?, claimed_at = COALESCE(claimed_at, ?), updated_at = ?, version = version + 1
                     WHERE id = ?',
                    [$name, $now, $now, $claimId],
                );
                touch($db, $flatId, 'flat');
            }
            add_member_token($db, $flatId, $claimId, $token, $now);
            audit($db, $flatId, $claimId, $first ? 'member.claim' : 'member.sign_in', 'member', $claimId, ['name' => $name]);

            return $claimId;
        }
        check_member_room($db, $flatId);
        check_name_free($db, $flatId, (string) $memberName, 'member_name', null, true);
        $id = ulid();
        $db->run(
            'INSERT INTO members (id, flat_id, name, token_hash, joined_at, claimed_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?)',
            [$id, $flatId, $memberName, token_hash(new_token()), $now, $now, $now],
        );
        add_member_token($db, $flatId, $id, $token, $now);
        audit($db, $flatId, $id, 'member.join', 'member', $id, ['name' => $memberName]);
        touch($db, $flatId, 'flat');

        return $id;
    });
    if ($claimId === null) {
        // A new flatmate who is home joins the rotation.
        refresh_cleaning($ctx, $flatId);
    }

    return new Response(200, ['token' => $token, 'state' => flat_state($ctx, $flatId, $memberId)]);
}

/** Adds a flatmate by name; they can claim it later through the invite. */
function add_member(Ctx $ctx): Response
{
    $flatId = $ctx->flatId();
    $name = (string) body_name($ctx->req->json(), 'name', 40, true);
    $id = $ctx->db->tx(static function () use ($ctx, $flatId, $name): string {
        check_member_room($ctx->db, $flatId);
        check_name_free($ctx->db, $flatId, $name, 'name');
        $id = insert_unclaimed_member($ctx->db, $flatId, $name, now_iso());
        audit($ctx->db, $flatId, $ctx->memberId(), 'member.add', 'member', $id, ['name' => $name]);
        touch($ctx->db, $flatId, 'flat');

        return $id;
    });
    refresh_cleaning($ctx, $flatId);
    $row = $ctx->db->one(MEMBER_SELECT . ' WHERE m.id = ?', [$id]);
    if ($row === null) {
        throw new ApiError(404, 'not_found', 'Member not found.');
    }

    return new Response(201, member_json($row));
}

function get_flat(Ctx $ctx): Response
{
    return new Response(200, flat_state($ctx, $ctx->flatId(), $ctx->memberId()));
}

/** Renames the flat. The name is only for display; the 4-word code stays the invite. */
function update_flat(Ctx $ctx): Response
{
    $flatId = $ctx->flatId();
    $flat = $ctx->db->one('SELECT * FROM flats WHERE id = ?', [$flatId]);
    if ($flat === null) {
        throw new ApiError(404, 'not_found', 'Flat not found.');
    }
    check_if_match($ctx->req, $flat['version']);
    $name = (string) body_name($ctx->req->json(), 'name', 40, true);
    $ctx->db->tx(static function () use ($ctx, $flatId, $flat, $name): void {
        $changed = $ctx->db->run(
            'UPDATE flats SET name = ?, updated_at = ?, version = version + 1 WHERE id = ? AND version = ?',
            [$name, now_iso(), $flatId, as_int($flat['version'])],
        );
        if ($changed === 0) {
            throw conflict();
        }
        audit($ctx->db, $flatId, $ctx->memberId(), 'flat.rename', 'flat', $flatId, ['name' => $name, 'previous' => $flat['name']]);
        touch($ctx->db, $flatId, 'flat');
    });
    $row = $ctx->db->one('SELECT * FROM flats WHERE id = ?', [$flatId]) ?? $flat;

    return new Response(200, flat_json($row, $ctx->config));
}

/**
 * A new invitation code: the phone picked new words and sends their join value. Old links stop
 * working; members stay. Other phones see code_rev change and need the new code from a flatmate.
 */
function rotate_code(Ctx $ctx): Response
{
    $flatId = $ctx->flatId();
    $lookup = join_lookup(body_join($ctx->req->json()), $ctx->config->codeKey);
    $rev = $ctx->db->tx(static function () use ($ctx, $flatId, $lookup): int {
        check_code_free($ctx->db, $lookup);
        $ctx->db->run(
            'UPDATE flats SET join_lookup = ?, code_rev = code_rev + 1, updated_at = ?, version = version + 1 WHERE id = ?',
            [$lookup, now_iso(), $flatId],
        );
        audit($ctx->db, $flatId, $ctx->memberId(), 'flat.rotate_code', 'flat', $flatId);
        touch($ctx->db, $flatId, 'flat');

        return as_int($ctx->db->one('SELECT code_rev FROM flats WHERE id = ?', [$flatId])['code_rev'] ?? 0);
    });

    return new Response(200, ['code_rev' => $rev]);
}

/** How long a request to delete the flat waits for a flatmate. */
const DELETION_TTL_SECONDS = 7 * 86400;

/** How long a deleted flat's token hashes are kept, so its devices learn it is gone. */
const TOMBSTONE_TTL_SECONDS = 30 * 86400;

/**
 * Who asked to delete the flat, while that request is open.
 *
 * @param array<string, mixed> $flat
 */
function pending_deletion(array $flat): ?string
{
    $by = $flat['deletion_requested_by'] ?? null;
    $until = $flat['deletion_expires_at'] ?? null;
    if ($by === null || $until === null || as_string($until) <= now_iso()) {
        return null;
    }

    return as_string($by);
}

/** @return array<string, mixed> */
function load_flat(Ctx $ctx, string $flatId): array
{
    $flat = $ctx->db->one('SELECT * FROM flats WHERE id = ?', [$flatId]);
    if ($flat === null) {
        throw new ApiError(404, 'not_found', 'Flat not found.');
    }

    return $flat;
}

/** Members other than $memberId who joined on a device (named flatmates don't count). */
function other_joined_members(Db $db, string $flatId, string $memberId): int
{
    return as_int($db->one(
        'SELECT COUNT(*) AS n FROM members WHERE flat_id = ? AND id <> ? AND removed_at IS NULL AND claimed_at IS NOT NULL',
        [$flatId, $memberId],
    )['n'] ?? 0);
}

/** Sets or clears the deletion request; bumps the flat so everyone's app sees it. */
function set_deletion(Ctx $ctx, string $flatId, ?string $by, ?string $until): void
{
    $ctx->db->run(
        'UPDATE flats SET deletion_requested_by = ?, deletion_expires_at = ?, updated_at = ?, version = version + 1 WHERE id = ?',
        [$by, $until, now_iso(), $flatId],
    );
    touch($ctx->db, $flatId, 'flat');
}

/**
 * Asks the flatmates to delete the flat; the first one to confirm deletes it. Asking again
 * renews your own request; someone else's open request has to be answered instead.
 */
function request_flat_deletion(Ctx $ctx): Response
{
    $flatId = $ctx->flatId();
    $me = $ctx->memberId();
    $ctx->db->tx(static function () use ($ctx, $flatId, $me): void {
        $by = pending_deletion(load_flat($ctx, $flatId));
        if ($by !== null && $by !== $me) {
            throw new ApiError(409, 'deletion_pending', 'A flatmate already asked to delete the flat.');
        }
        set_deletion($ctx, $flatId, $me, gmdate('Y-m-d\TH:i:s\Z', time() + DELETION_TTL_SECONDS));
        audit($ctx->db, $flatId, $me, 'flat.deletion_request', 'flat', $flatId);
    });

    return new Response(200, flat_json(load_flat($ctx, $flatId), $ctx->config));
}

/** Withdraws the request (the one who asked) or turns it down (anyone else): the flat stays. */
function cancel_flat_deletion(Ctx $ctx): Response
{
    $flatId = $ctx->flatId();
    $me = $ctx->memberId();
    $ctx->db->tx(static function () use ($ctx, $flatId, $me): void {
        $by = pending_deletion(load_flat($ctx, $flatId));
        if ($by === null) {
            return;
        }
        set_deletion($ctx, $flatId, null, null);
        audit($ctx->db, $flatId, $me, $by === $me ? 'flat.deletion_cancel' : 'flat.deletion_decline', 'flat', $flatId);
    });

    return new Response(200, flat_json(load_flat($ctx, $flatId), $ctx->config));
}

/**
 * Deletes the flat and everything in it, for good. Allowed for the only member who joined on a
 * device, or to confirm a flatmate's open request. Members' devices then get 410 flat_deleted.
 */
function delete_flat(Ctx $ctx): Response
{
    $flatId = $ctx->flatId();
    $me = $ctx->memberId();
    $ctx->db->tx(static function () use ($ctx, $flatId, $me): void {
        $db = $ctx->db;
        $by = pending_deletion(load_flat($ctx, $flatId));
        if (($by === null || $by === $me) && other_joined_members($db, $flatId, $me) > 0) {
            throw new ApiError(409, 'deletion_needs_approval', 'A flatmate has to confirm deleting the flat.');
        }
        $now = now_iso();
        $db->run('DELETE FROM flat_tombstones WHERE deleted_at < ?', [gmdate('Y-m-d\TH:i:s\Z', time() - TOMBSTONE_TTL_SECONDS)]);
        foreach ($db->all(
            'SELECT t.token_hash FROM member_tokens t JOIN members m ON m.id = t.member_id
             WHERE t.flat_id = ? AND m.removed_at IS NULL',
            [$flatId],
        ) as $t) {
            $db->run('INSERT INTO flat_tombstones (token_hash, deleted_at) VALUES (?, ?)', [$t['token_hash'], $now]);
        }
        foreach ($db->all('SELECT id FROM vault_devices WHERE flat_id = ?', [$flatId]) as $d) {
            delete_vault_device($db, as_string($d['id']));
        }
        foreach ($db->all('SELECT id FROM vault_requests WHERE flat_id = ?', [$flatId]) as $r) {
            delete_vault_request($db, as_string($r['id']));
        }
        $db->run('DELETE FROM expense_shares WHERE expense_id IN (SELECT id FROM expenses WHERE flat_id = ?)', [$flatId]);
        // Children before parents (foreign keys); the flat's audit log goes too.
        foreach ([
            'tally_marks', 'tallies', 'cleaning_completions', 'cleaning_tasks', 'cleaning_plans',
            'settlements', 'expenses', 'fixed_costs', 'fixed_splits', 'todos', 'flat_scopes',
            'audit_log', 'member_tokens', 'members',
        ] as $table) {
            $db->run("DELETE FROM $table WHERE flat_id = ?", [$flatId]);
        }
        $db->run('DELETE FROM flats WHERE id = ?', [$flatId]);
    });

    return new Response(204);
}

/**
 * Any member may edit any member of the flat (name, away status): flatmates trust each other,
 * and every change is in the audit log.
 *
 * @param array<string, string> $params
 */
function update_member(Ctx $ctx, array $params): Response
{
    $target = $ctx->db->one(
        'SELECT * FROM members WHERE id = ? AND flat_id = ? AND removed_at IS NULL',
        [$params['memberId'] ?? '', $ctx->flatId()],
    );
    if ($target === null) {
        throw new ApiError(404, 'not_found', 'Member not found.');
    }
    $targetId = as_string($target['id']);
    check_if_match($ctx->req, $target['version']);
    $body = $ctx->req->json();

    $name = body_name($body, 'name', 40, false) ?? as_string($target['name']);
    $status = as_string($target['status']);
    $awayFrom = $target['away_from'] === null ? null : as_string($target['away_from']);
    $awayUntil = $target['away_until'] === null ? null : as_string($target['away_until']);

    $newStatus = $body['status'] ?? null;
    if ($newStatus !== null) {
        if ($newStatus !== 'present' && $newStatus !== 'away') {
            throw invalid('status', 'status must be present or away.');
        }
        $status = $newStatus;
        $awayFrom = $status === 'away' ? body_date($body, 'away_from') : null;
        $awayUntil = $status === 'away' ? body_date($body, 'away_until') : null;
        if ($awayFrom !== null && $awayUntil !== null && $awayFrom > $awayUntil) {
            throw invalid('away_until', 'away_until must not be before away_from.');
        }
        if ($awayUntil !== null && $awayUntil < $ctx->today()) {
            throw invalid('away_until', 'away_until must not be in the past.');
        }
    }

    $ctx->db->tx(static function () use ($ctx, $target, $targetId, $name, $status, $awayFrom, $awayUntil): void {
        if (name_key($name) !== name_key(as_string($target['name']))) {
            check_name_free($ctx->db, $ctx->flatId(), $name, 'name', $targetId);
        }
        $changed = $ctx->db->run(
            'UPDATE members SET name = ?, status = ?, away_from = ?, away_until = ?, updated_at = ?, version = version + 1 WHERE id = ? AND version = ?',
            [$name, $status, $awayFrom, $awayUntil, now_iso(), $targetId, as_int($target['version'])],
        );
        if ($changed === 0) {
            throw conflict();
        }
        if ($status === 'away') {
            forgive_away_days($ctx, $targetId, $awayFrom ?? $ctx->today(), $awayUntil);
        }
        audit($ctx->db, $ctx->flatId(), $ctx->memberId(), 'member.update', 'member', $targetId, [
            'name' => $name, 'status' => $status, 'away_from' => $awayFrom, 'away_until' => $awayUntil,
        ]);
        touch($ctx->db, $ctx->flatId(), 'flat');
    });
    // Away now or on a due date: their rotation tasks go to someone who is home.
    refresh_cleaning($ctx, $ctx->flatId());
    $row = $ctx->db->one(MEMBER_SELECT . ' WHERE m.id = ?', [$targetId]) ?? $target;

    return new Response(200, member_json($row));
}

/**
 * Away set late ("I left on Monday", entered on Thursday): tasks the others did since then still
 * counted the member as home and gave them a share. Takes them out of those completions (not of
 * the ones they did themselves: then they were home), so the days away cost nothing either way.
 */
function forgive_away_days(Ctx $ctx, string $memberId, string $from, ?string $until): void
{
    $today = $ctx->today();
    $to = $until === null ? $today : min($until, $today);
    if ($from > $to) {
        return;
    }
    $rows = $ctx->db->all(
        'SELECT id, present_ids FROM cleaning_completions
         WHERE flat_id = ? AND member_id <> ? AND undone_at IS NULL AND done_on >= ? AND done_on <= ?',
        [$ctx->flatId(), $memberId, max($from, add_days($today, -366)), $to],
    );
    foreach ($rows as $r) {
        $ids = decode_ids($r['present_ids']) ?? [];
        if (!in_array($memberId, $ids, true)) {
            continue;
        }
        $ctx->db->run('UPDATE cleaning_completions SET present_ids = ? WHERE id = ?', [
            json_encode(array_values(array_diff($ids, [$memberId])), JSON_THROW_ON_ERROR),
            as_string($r['id']),
        ]);
    }
}

/** @param array<string, string> $params */
function remove_member(Ctx $ctx, array $params): Response
{
    $flatId = $ctx->flatId();
    $target = $ctx->db->one(
        'SELECT * FROM members WHERE id = ? AND flat_id = ? AND removed_at IS NULL',
        [$params['memberId'] ?? '', $flatId],
    );
    if ($target === null) {
        throw new ApiError(404, 'not_found', 'Member not found.');
    }
    $targetId = as_string($target['id']);
    $ctx->db->tx(static function () use ($ctx, $flatId, $target, $targetId): void {
        $db = $ctx->db;
        $now = now_iso();
        $db->run('UPDATE members SET removed_at = ?, updated_at = ?, version = version + 1 WHERE id = ?', [$now, $now, $targetId]);
        // Signed out on all their devices.
        $db->run('DELETE FROM member_tokens WHERE member_id = ?', [$targetId]);
        // Their to-dos stay, without the link to them.
        $todos = 0;
        foreach (['created_by', 'done_by'] as $column) {
            $todos += $db->run(
                "UPDATE todos SET $column = NULL, updated_at = ?, version = version + 1 WHERE flat_id = ? AND $column = ?",
                [$now, $flatId, $targetId],
            );
        }
        $self = $targetId === $ctx->memberId();
        audit($db, $flatId, $ctx->memberId(), $self ? 'member.leave' : 'member.remove', 'member', $targetId, ['name' => $target['name']]);
        // A request to delete the flat leaves with the one who asked.
        $db->run(
            'UPDATE flats SET deletion_requested_by = NULL, deletion_expires_at = NULL, version = version + 1 WHERE id = ? AND deletion_requested_by = ?',
            [$flatId, $targetId],
        );
        touch($db, $flatId, 'flat');
        if ($todos > 0) {
            touch($db, $flatId, 'todos');
        }
        // Their expenses and open balance stay (see MoneyOverview.people).
        touch($db, $flatId, 'money');
        // Their device keys go; flatmates' apps mark them removed in the flat info.
        if (delete_member_devices($db, $targetId)) {
            touch($db, $flatId, 'vault');
        }
    });
    // Their rotation tasks go to someone else; what they did stays in the history.
    refresh_cleaning($ctx, $flatId);

    return new Response(204);
}

/** Signs this device out: its token and its flat info key go, the member stays in the flat. */
function sign_out(Ctx $ctx): Response
{
    $flatId = $ctx->flatId();
    $memberId = $ctx->memberId();
    $hash = caller_token_hash($ctx);
    $ctx->db->tx(static function () use ($ctx, $flatId, $memberId, $hash): void {
        $db = $ctx->db;
        $own = own_device($ctx);
        if ($own !== null) {
            delete_vault_device($db, as_string($own['id']));
            touch($db, $flatId, 'vault');
        }
        $db->run('DELETE FROM member_tokens WHERE token_hash = ?', [$hash]);
        audit($db, $flatId, $memberId, 'member.sign_out', 'member', $memberId);
    });

    return new Response(204);
}

function get_changes(Ctx $ctx): Response
{
    $flatId = $ctx->flatId();
    $since = $ctx->req->query['since'] ?? null;
    if ($since !== null && (!is_string($since) || preg_match('/^\d{1,18}$/', $since) !== 1)) {
        throw invalid('since', 'since must be a cursor from an earlier response.');
    }
    expire_away($ctx, $flatId);
    purge_done_todos($ctx, $flatId);
    refresh_cleaning($ctx, $flatId);
    purge_vault($ctx->db, $flatId);

    $cursor = as_int($ctx->db->one('SELECT rev FROM flats WHERE id = ?', [$flatId])['rev'] ?? 0);
    // No cursor, or one from the future (e.g. the server was restored from a backup): everything.
    if ($since === null || (int) $since > $cursor) {
        $changed = SCOPES;
    } else {
        $rows = $ctx->db->all('SELECT scope FROM flat_scopes WHERE flat_id = ? AND rev > ?', [$flatId, (int) $since]);
        $names = array_map(static fn(array $r): string => as_string($r['scope']), $rows);
        $changed = array_values(array_intersect(SCOPES, $names));
    }

    return new Response(200, ['cursor' => $cursor, 'changed' => $changed]);
}

// ---------------------------------------------------------------------------- to-dos

/** Deletes to-dos that were ticked off more than todoDoneDays ago. */
function purge_done_todos(Ctx $ctx, string $flatId): void
{
    $cutoff = gmdate('Y-m-d\TH:i:s\Z', time() - $ctx->config->todoDoneDays * 86400);
    $ctx->db->tx(static function () use ($ctx, $flatId, $cutoff): void {
        $deleted = $ctx->db->run('DELETE FROM todos WHERE flat_id = ? AND done_at IS NOT NULL AND done_at < ?', [$flatId, $cutoff]);
        if ($deleted > 0) {
            touch($ctx->db, $flatId, 'todos');
        }
    });
}

/** @return array<string, mixed> */
function find_todo(Ctx $ctx, string $id): array
{
    $row = $ctx->db->one('SELECT * FROM todos WHERE id = ? AND flat_id = ?', [$id, $ctx->flatId()]);
    if ($row === null) {
        throw new ApiError(404, 'not_found', 'To-do not found.');
    }

    return $row;
}

/** @param array<string, mixed> $body */
function body_bool(array $body, string $field, ?bool $default): bool
{
    $value = $body[$field] ?? null;
    if ($value === null && $default !== null) {
        return $default;
    }
    if (!is_bool($value)) {
        throw invalid($field, "$field must be true or false.");
    }

    return $value;
}

/**
 * A member of this flat (or null). With $required the field must be present, even if null.
 *
 * @param array<string, mixed> $body
 */
function body_member(Ctx $ctx, array $body, string $field, bool $required): ?string
{
    if ($required && !array_key_exists($field, $body)) {
        throw invalid($field, "$field is required (null for nobody).");
    }
    $value = $body[$field] ?? null;
    if ($value === null) {
        return null;
    }
    if (
        !is_string($value)
        || $ctx->db->one('SELECT id FROM members WHERE id = ? AND flat_id = ? AND removed_at IS NULL', [$value, $ctx->flatId()]) === null
    ) {
        throw invalid($field, "$field must be a member of this flat.");
    }

    return $value;
}

const WEEK_MS = 7 * 86_400_000;

/** Milliseconds since the epoch of an ISO 8601 date-time. */
function iso_ms(string $iso): int
{
    return (int) (new \DateTimeImmutable($iso))->format('Uv');
}

/** An ISO 8601 UTC date-time with milliseconds, e.g. 2026-12-03T10:15:00.500Z. */
function ms_iso(int $ms): string
{
    $dt = \DateTimeImmutable::createFromFormat('U.v', sprintf('%d.%03d', intdiv($ms, 1000), $ms % 1000));
    \assert($dt !== false);

    return $dt->setTimezone(new \DateTimeZone('UTC'))->format('Y-m-d\\TH:i:s.v\\Z');
}

/**
 * Where an open to-do sorts (latest first): where someone moved it by hand, or else its creation
 * time moved forward by whole weeks of its age, so it comes back to the top once a week.
 *
 * @param array<string, mixed> $row
 */
function todo_sort_ms(array $row, int $nowMs): int
{
    if (($row['sort_at'] ?? null) !== null) {
        return iso_ms(as_string($row['sort_at']));
    }
    $created = iso_ms(as_string($row['created_at']));

    return $created + intdiv(max(0, $nowMs - $created), WEEK_MS) * WEEK_MS;
}

/**
 * Open first (priority, then by sort time, latest first), then done (most recently ticked off first).
 *
 * @param list<array<string, mixed>> $rows
 * @return list<array<string, mixed>>
 */
function sort_todos(array $rows, int $nowMs): array
{
    usort($rows, static function (array $a, array $b) use ($nowMs): int {
        $aDone = $a['done_at'] !== null;
        $bDone = $b['done_at'] !== null;
        if ($aDone !== $bDone) {
            return $aDone <=> $bDone;
        }
        if ($aDone) {
            return [as_string($b['done_at']), as_string($b['id'])] <=> [as_string($a['done_at']), as_string($a['id'])];
        }

        return [as_int($b['priority']), todo_sort_ms($b, $nowMs), as_string($b['id'])]
            <=> [as_int($a['priority']), todo_sort_ms($a, $nowMs), as_string($a['id'])];
    });

    return $rows;
}

function list_todos(Ctx $ctx): Response
{
    $flatId = $ctx->flatId();
    purge_done_todos($ctx, $flatId);
    $rows = $ctx->db->all('SELECT * FROM todos WHERE flat_id = ?', [$flatId]);

    return new Response(200, [
        'items' => array_map(todo_json(...), sort_todos($rows, (int) floor(microtime(true) * 1000))),
        'done_retention_days' => $ctx->config->todoDoneDays,
    ]);
}

function create_todo(Ctx $ctx): Response
{
    $body = $ctx->req->json();
    $text = (string) body_name($body, 'text', 500, true);
    $priority = body_bool($body, 'priority', false);

    $id = ulid();
    $ctx->db->tx(static function () use ($ctx, $id, $text, $priority): void {
        $now = now_iso();
        $ctx->db->run(
            'INSERT INTO todos (id, flat_id, text, priority, created_by, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?)',
            [$id, $ctx->flatId(), $text, $priority ? 1 : 0, $ctx->memberId(), $now, $now],
        );
        audit($ctx->db, $ctx->flatId(), $ctx->memberId(), 'todo.create', 'todo', $id, ['text' => $text, 'priority' => $priority]);
        touch($ctx->db, $ctx->flatId(), 'todos');
    });

    return new Response(201, todo_json(find_todo($ctx, $id)));
}

/** @param array<string, string> $params */
function update_todo(Ctx $ctx, array $params): Response
{
    $todo = find_todo($ctx, $params['todoId'] ?? '');
    check_if_match($ctx->req, $todo['version']);
    $body = $ctx->req->json();
    $text = (string) body_name($body, 'text', 500, true);
    $priority = body_bool($body, 'priority', null);
    $done = body_bool($body, 'done', null);

    $wasDone = $todo['done_at'] !== null;
    $doneAt = $done ? ($wasDone ? as_string($todo['done_at']) : now_iso()) : null;
    $doneBy = $done ? ($wasDone ? $todo['done_by'] : $ctx->memberId()) : null;

    $id = as_string($todo['id']);
    $ctx->db->tx(static function () use ($ctx, $todo, $id, $text, $priority, $doneAt, $doneBy, $done): void {
        $changed = $ctx->db->run(
            'UPDATE todos SET text = ?, priority = ?, done_at = ?, done_by = ?, updated_at = ?, version = version + 1
             WHERE id = ? AND version = ?',
            [$text, $priority ? 1 : 0, $doneAt, $doneBy === null ? null : as_string($doneBy), now_iso(), $id, as_int($todo['version'])],
        );
        if ($changed === 0) {
            throw conflict();
        }
        audit($ctx->db, $ctx->flatId(), $ctx->memberId(), 'todo.update', 'todo', $id, [
            'text' => $text, 'priority' => $priority, 'done' => $done,
        ]);
        touch($ctx->db, $ctx->flatId(), 'todos');
    });

    return new Response(200, todo_json(find_todo($ctx, $id)));
}

/** @param array<string, string> $params */
function move_todo(Ctx $ctx, array $params): Response
{
    $todo = find_todo($ctx, $params['todoId'] ?? '');
    check_if_match($ctx->req, $todo['version']);
    $value = $ctx->req->json()['sort_at'] ?? null;
    $ms = null;
    if (is_string($value) && preg_match('/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d+)?(Z|[+-]\d{2}:\d{2})$/', $value) === 1) {
        try {
            $ms = iso_ms($value);
        } catch (\Exception) {
        }
    }
    $tenYears = 3653 * 86_400_000;
    if ($ms === null || abs($ms - (int) floor(microtime(true) * 1000)) > $tenYears) {
        throw invalid('sort_at', 'sort_at must be a date-time within ten years of today.');
    }
    $sortAt = ms_iso($ms);

    $id = as_string($todo['id']);
    $ctx->db->tx(static function () use ($ctx, $todo, $id, $sortAt): void {
        $changed = $ctx->db->run(
            'UPDATE todos SET sort_at = ?, updated_at = ?, version = version + 1 WHERE id = ? AND version = ?',
            [$sortAt, now_iso(), $id, as_int($todo['version'])],
        );
        if ($changed === 0) {
            throw conflict();
        }
        audit($ctx->db, $ctx->flatId(), $ctx->memberId(), 'todo.move', 'todo', $id, ['sort_at' => $sortAt]);
        touch($ctx->db, $ctx->flatId(), 'todos');
    });

    return new Response(200, todo_json(find_todo($ctx, $id)));
}

/** @param array<string, string> $params */
function delete_todo(Ctx $ctx, array $params): Response
{
    $todo = find_todo($ctx, $params['todoId'] ?? '');
    check_if_match($ctx->req, $todo['version']);
    $ctx->db->tx(static function () use ($ctx, $todo): void {
        $id = as_string($todo['id']);
        if ($ctx->db->run('DELETE FROM todos WHERE id = ? AND version = ?', [$id, as_int($todo['version'])]) === 0) {
            throw conflict();
        }
        audit($ctx->db, $ctx->flatId(), $ctx->memberId(), 'todo.delete', 'todo', $id, ['text' => $todo['text']]);
        touch($ctx->db, $ctx->flatId(), 'todos');
    });

    return new Response(204);
}

// ---------------------------------------------------------------------------- money: pure rules

const MAX_CENTS = 100_000_000;
const MONEY_ACTIVITY = 100;
/** @var array<string, int> */
const INTERVAL_MONTHS = ['monthly' => 1, 'quarterly' => 3, 'yearly' => 12];

/**
 * Splits $amount equally between $ids. Leftover cents go to the first ids (sorted), so the
 * shares always add up to $amount and the result does not depend on the order given.
 *
 * @param list<string> $ids
 * @return array<string, int>
 */
function equal_split(int $amount, array $ids): array
{
    $ids = array_values(array_unique($ids));
    sort($ids, SORT_STRING);
    $count = count($ids);
    if ($count === 0) {
        return [];
    }
    $base = intdiv($amount, $count);
    $rest = $amount - $base * $count;
    $shares = [];
    foreach ($ids as $i => $id) {
        $shares[(string) $id] = $base + ($i < $rest ? 1 : 0);
    }

    return $shares;
}

/** How a fixed cost can be split. */
const SPLIT_MODES = ['equal', 'area', 'percent', 'income'];
const MAX_ROOM_M2 = 999.9;
const MAX_FLAT_AREA_M2 = 9999.9;
/** Net income per member, in cents. Bounded so amount × weight stays exact in JavaScript too. */
const MAX_INCOME_CENTS = 50_000_000;
/** The largest buffer per person and period (10,000.00). */
const MAX_BUFFER_CENTS = 1_000_000;

/**
 * Splits $amount in proportion to $weights (largest remainder): everyone gets the rounded-down
 * share, and the leftover cents go to the largest remainders, ties to the smaller id. The shares
 * always add up to $amount. All weights zero means an equal split.
 *
 * @param array<string, int> $weights non-negative
 * @return array<string, int>
 */
function weighted_split(int $amount, array $weights): array
{
    $ids = array_map(strval(...), array_keys($weights));
    sort($ids, SORT_STRING);
    $total = array_sum($weights);
    if ($total <= 0) {
        return equal_split($amount, $ids);
    }
    $shares = [];
    $rests = [];
    $given = 0;
    foreach ($ids as $id) {
        $exact = $amount * $weights[$id];
        $shares[$id] = intdiv($exact, $total);
        $rests[$id] = $exact % $total;
        $given += $shares[$id];
    }
    $order = $ids;
    usort($order, static fn(string $x, string $y): int => [$rests[$y], $x] <=> [$rests[$x], $y]);
    for ($i = 0; $i < $amount - $given; ++$i) {
        ++$shares[$order[$i]];
    }

    return $shares;
}

/** A decimal number in whole $scale units (14.5 m² → 145 tenths). */
function decimal_units(mixed $value, int $scale): int
{
    return is_numeric($value) ? (int) round((float) $value * $scale) : 0;
}

/**
 * Shares of $amount among the $current members by a flat's split (as stored, see body_split).
 * Members the split lists who have left drop out and the rest share their part; if nobody listed is
 * left, everyone shares equally. Shares always add up to $amount exactly.
 *
 * - equal (or null): everyone equally.
 * - area: members set by hand keep their share: a fixed amount_cents, or a percent of the whole
 *   amount. Of what's left, the common space share goes equally to the others and the rest by
 *   room m². The common space share is (total_area_m2 − all listed rooms) ÷ total_area_m2 when the
 *   flat's total area is given, else equal_share_pct %. If everyone is set by hand, a leftover
 *   (someone listed has left) is shared in proportion to their shares.
 * - percent: by the agreed percentages.
 * - income: by net income.
 *
 * @param array<string, mixed>|null $split
 * @param list<string> $current
 * @return array<string, int>
 */
function split_shares(int $amount, ?array $split, array $current): array
{
    $mode = $split === null ? 'equal' : as_string($split['mode'] ?? 'equal');
    if ($mode === 'equal' || $split === null) {
        return equal_split($amount, $current);
    }
    $listed = [];
    $allRooms = 0;
    $members = $split['members'] ?? [];
    foreach (is_array($members) ? $members : [] as $m) {
        if (!is_array($m)) {
            continue;
        }
        $id = as_string($m['member_id'] ?? '');
        $allRooms += decimal_units($m['room_m2'] ?? 0, 10);
        if (in_array($id, $current, true)) {
            $listed[$id] = $m;
        }
    }
    if ($listed === []) {
        return equal_split($amount, $current);
    }
    if ($mode === 'area') {
        $total = decimal_units($split['total_area_m2'] ?? null, 10);
        [$common, $of] = $total > 0 ? [max(0, $total - $allRooms), $total] : [as_int($split['equal_share_pct'] ?? 50), 100];

        return area_shares($amount, $listed, $common, $of);
    }

    return weighted_split($amount, array_map(
        static fn(array $m): int => $mode === 'percent' ? decimal_units($m['percent'] ?? 0, 100) : as_int($m['net_income_cents'] ?? 0),
        $listed,
    ));
}

/**
 * The area split (see split_shares) of the listed current members, keyed by id. $common ÷ $of of
 * what's left after the shares set by hand is the common space, shared equally.
 *
 * @param array<string, array<string, mixed>> $listed
 * @return array<string, int>
 */
function area_shares(int $amount, array $listed, int $common, int $of): array
{
    $fixed = [];
    $percent = [];
    $rooms = [];
    foreach ($listed as $id => $m) {
        $id = (string) $id;
        if (isset($m['amount_cents'])) {
            $fixed[$id] = as_int($m['amount_cents']);
        } elseif (isset($m['percent'])) {
            $percent[$id] = decimal_units($m['percent'], 100);
        } else {
            $rooms[$id] = decimal_units($m['room_m2'] ?? 0, 10);
        }
    }
    $left = $amount - array_sum($fixed);
    if ($left < 0) {
        // The shares set by hand are more than the costs (they went down since): in proportion.
        return weighted_split($amount, $fixed) + array_fill_keys(array_map(strval(...), array_keys($percent + $rooms)), 0);
    }
    $shares = $fixed;
    if ($percent !== []) {
        $byPercent = min($left, intdiv($amount * array_sum($percent) + 5_000, 10_000));
        $shares += weighted_split($byPercent, $percent);
        $left -= $byPercent;
    }
    if ($rooms === []) {
        if ($left > 0) {
            foreach (weighted_split($left, $shares) as $id => $cents) {
                $shares[$id] += $cents;
            }
        }
        ksort($shares, SORT_STRING);

        return $shares;
    }
    // Rounded half up: $left × $common ÷ $of.
    $equalPart = $of > 0 ? intdiv(2 * $left * $common + $of, 2 * $of) : 0;
    $shares += equal_split($equalPart, array_map(strval(...), array_keys($rooms)));
    foreach (weighted_split($left - $equalPart, $rooms) as $id => $cents) {
        $shares[$id] += $cents;
    }
    ksort($shares, SORT_STRING);

    return $shares;
}

/** A fixed cost per month: a quarterly or yearly amount divided, rounded half up to the cent. */
function monthly_cents(int $amount, int $intervalMonths): int
{
    return intdiv(2 * $amount + $intervalMonths, 2 * max(1, $intervalMonths));
}

/**
 * What everyone pays per month for the fixed costs, and to whom. Fixed costs are not booked as
 * expenses; this is the standing arrangement.
 *
 * Every active cost counts with its monthly amount. Costs marked split_equally (utilities, internet)
 * are shared equally by all current members. The others add up to one pool that the flat's split
 * divides. Each person's pool share is then spread over the pool costs one cost at a time, so every
 * cost's shares add up to its monthly amount and every person's to their pool share. The buffer is
 * per person on top and goes to the people they pay, in proportion.
 *
 * @param list<array<string, mixed>> $costs fixed_costs rows, active and not deleted
 * @param array<string, mixed>|null $split
 * @param list<string> $current in display order
 * @return array{shares: array<string, array<string, int>>, totals: list<array{member_id: string, total_cents: int, buffer_cents: int, pay_to: list<array{member_id: string, amount_cents: int}>}>}
 */
function fixed_cost_plan(array $costs, ?array $split, int $bufferCents, array $current): array
{
    $shares = [];
    $pool = [];
    foreach ($costs as $cost) {
        $id = as_string($cost['id']);
        $monthly = monthly_cents(as_int($cost['amount_cents']), as_int($cost['interval_months']));
        if (as_bool($cost['split_equally'])) {
            $shares[$id] = equal_split($monthly, $current);
        } else {
            $pool[$id] = $monthly;
        }
    }
    ksort($pool, SORT_STRING);
    $quota = split_shares(array_sum($pool), $split, $current);
    foreach ($pool as $id => $monthly) {
        // Never more than anyone's remaining quota, and the last cost takes exactly what's left.
        $part = weighted_split($monthly, $quota);
        foreach ($part as $member => $cents) {
            $quota[$member] -= $cents;
        }
        $shares[(string) $id] = $part;
    }

    // What each member owes each payer ('' = no payer, e.g. a flat account: nobody to pay).
    $owed = [];
    foreach ($costs as $cost) {
        $payer = as_string($cost['paid_by']);
        foreach ($shares[as_string($cost['id'])] ?? [] as $member => $cents) {
            $owed[$member][$payer] = ($owed[$member][$payer] ?? 0) + $cents;
        }
    }
    $totals = [];
    $balances = [];
    foreach ($current as $member) {
        $toPayers = $owed[$member] ?? [];
        $buffer = array_sum($toPayers) > 0 ? $bufferCents : 0;
        if ($buffer > 0) {
            foreach (weighted_split($buffer, $toPayers) as $payer => $cents) {
                $toPayers[$payer] += $cents;
            }
        }
        foreach ($toPayers as $payer => $cents) {
            $payer = (string) $payer;
            if ($payer !== '' && $payer !== $member && $cents > 0) {
                $balances[$member] = ($balances[$member] ?? 0) - $cents;
                $balances[$payer] = ($balances[$payer] ?? 0) + $cents;
            }
        }
        $totals[$member] = ['member_id' => $member, 'total_cents' => array_sum($toPayers), 'buffer_cents' => $buffer, 'pay_to' => []];
    }
    // Who pays whom: netted, so nobody pays someone who also pays them, in as few payments as possible.
    $transfers = fewest_transfers($balances);
    usort($transfers, static fn(array $a, array $b): int => strcmp($a['to_id'], $b['to_id']));
    foreach ($transfers as $t) {
        if (isset($totals[$t['from_id']])) {
            $totals[$t['from_id']]['pay_to'][] = ['member_id' => $t['to_id'], 'amount_cents' => $t['amount_cents']];
        }
    }

    return ['shares' => $shares, 'totals' => array_values($totals)];
}

/**
 * The fewest payments that bring every balance to zero. The members split into as many groups as
 * possible whose balances add up to zero, and each group settles on its own (a group of n needs
 * n − 1 payments), which is the minimum. Beyond 10 members with a balance that search gets slow,
 * so it falls back to settle_up().
 *
 * @param array<string, int> $balances positive = gets money, negative = pays
 * @return list<array{from_id: string, to_id: string, amount_cents: int}>
 */
function fewest_transfers(array $balances): array
{
    ksort($balances, SORT_STRING);
    $ids = [];
    $values = [];
    foreach ($balances as $id => $cents) {
        if ($cents !== 0) {
            $ids[] = (string) $id;
            $values[] = $cents;
        }
    }
    $n = count($ids);
    if ($n > 10 || array_sum($values) !== 0) {
        return settle_up($balances);
    }
    $full = (1 << $n) - 1;
    $bit = [];
    for ($i = 0; $i < $n; $i++) {
        $bit[1 << $i] = $i;
    }
    $sum = [0];
    for ($mask = 1; $mask <= $full; $mask++) {
        $low = $mask & -$mask;
        $sum[$mask] = $sum[$mask ^ $low] + $values[$bit[$low]];
    }
    // groups[mask]: the most zero-sum groups mask splits into; pick[mask]: the group with its lowest member.
    $groups = [0 => 0];
    $pick = [];
    for ($mask = 1; $mask <= $full; $mask++) {
        if ($sum[$mask] !== 0) {
            continue;
        }
        $low = $mask & -$mask;
        $rest = $mask ^ $low;
        $best = -1;
        // Every subset of the rest, with the lowest member added, from the smallest group up.
        for ($sub = 0; ; $sub = ($sub - $rest) & $rest) {
            $group = $sub | $low;
            if ($sum[$group] === 0 && isset($groups[$mask ^ $group]) && $groups[$mask ^ $group] + 1 > $best) {
                $best = $groups[$mask ^ $group] + 1;
                $pick[$mask] = $group;
            }
            if ($sub === $rest) {
                break;
            }
        }
        $groups[$mask] = $best;
    }
    $transfers = [];
    $mask = $full;
    while ($mask !== 0) {
        $chosen = $pick[$mask] ?? $mask;
        $group = [];
        foreach ($ids as $i => $id) {
            if ((($chosen >> $i) & 1) === 1) {
                $group[$id] = $values[$i];
            }
        }
        array_push($transfers, ...settle_up($group));
        $mask ^= $chosen;
    }

    return $transfers;
}
/**
 * The fewest-transfers suggestion: the largest debtor pays the largest creditor, repeat.
 * Ties go to the smaller id, so the answer is stable.
 *
 * @param array<string, int> $balances positive = gets money back, negative = owes
 * @return list<array{from_id: string, to_id: string, amount_cents: int}>
 */
function settle_up(array $balances): array
{
    $debtors = [];
    $creditors = [];
    foreach ($balances as $id => $cents) {
        if ($cents < 0) {
            $debtors[(string) $id] = -$cents;
        } elseif ($cents > 0) {
            $creditors[(string) $id] = $cents;
        }
    }
    $largest = static function (array $side): string {
        $best = null;
        foreach ($side as $id => $cents) {
            if ($best === null || $cents > $side[$best] || ($cents === $side[$best] && strcmp((string) $id, $best) < 0)) {
                $best = (string) $id;
            }
        }

        return (string) $best;
    };
    $transfers = [];
    while ($debtors !== [] && $creditors !== []) {
        $from = $largest($debtors);
        $to = $largest($creditors);
        $amount = min($debtors[$from], $creditors[$to]);
        $transfers[] = ['from_id' => $from, 'to_id' => $to, 'amount_cents' => $amount];
        $debtors[$from] -= $amount;
        $creditors[$to] -= $amount;
        if ($debtors[$from] === 0) {
            unset($debtors[$from]);
        }
        if ($creditors[$to] === 0) {
            unset($creditors[$to]);
        }
    }

    return $transfers;
}

// ---------------------------------------------------------------------------- money: validation

/** @param array<string, mixed> $body */
function body_cents(array $body, string $field): int
{
    $value = $body[$field] ?? null;
    if (!is_int($value) || $value < 1 || $value > MAX_CENTS) {
        throw invalid($field, "$field must be a whole number of cents from 1 to " . MAX_CENTS . '.');
    }

    return $value;
}

/** @param array<string, mixed> $body */
function body_interval(array $body, string $field): string
{
    $value = $body[$field] ?? 'monthly';
    if (!is_string($value) || !isset(INTERVAL_MONTHS[$value])) {
        throw invalid($field, "$field must be one of " . implode(', ', array_keys(INTERVAL_MONTHS)) . '.');
    }

    return $value;
}

/**
 * Ids of the flat's members. Without $removedToo only current members, plus $alsoAllowed
 * (e.g. those already on the record being edited).
 *
 * @param list<string> $alsoAllowed
 * @return array<string, true>
 */
function flat_member_ids(Ctx $ctx, bool $removedToo = false, array $alsoAllowed = []): array
{
    $sql = 'SELECT id FROM members WHERE flat_id = ?' . ($removedToo ? '' : ' AND removed_at IS NULL');
    $ids = [];
    foreach ($ctx->db->all($sql, [$ctx->flatId()]) as $row) {
        $ids[as_string($row['id'])] = true;
    }
    if ($alsoAllowed !== []) {
        $known = $removedToo ? $ids : flat_member_ids($ctx, true);
        foreach ($alsoAllowed as $id) {
            if (isset($known[$id])) {
                $ids[$id] = true;
            }
        }
    }

    return $ids;
}

/**
 * @param array<string, mixed> $body
 * @param list<string> $alsoAllowed
 */
function body_payer(Ctx $ctx, array $body, string $field, array $alsoAllowed = [], bool $removedToo = false): string
{
    $value = $body[$field] ?? null;
    if (!is_string($value) || !isset(flat_member_ids($ctx, $removedToo, $alsoAllowed)[$value])) {
        throw invalid($field, "$field must be a member of this flat.");
    }

    return $value;
}

/**
 * A non-empty list of distinct members, or null when the field is missing or null.
 *
 * @param array<string, mixed> $body
 * @param list<string> $alsoAllowed
 * @return list<string>|null
 */
function body_members(Ctx $ctx, array $body, string $field, array $alsoAllowed = []): ?array
{
    $value = $body[$field] ?? null;
    if ($value === null) {
        return null;
    }
    if (!is_array($value) || !array_is_list($value) || $value === []) {
        throw invalid($field, "$field must be a non-empty list of member ids.");
    }
    $allowed = flat_member_ids($ctx, false, $alsoAllowed);
    $ids = [];
    foreach ($value as $id) {
        if (!is_string($id) || !isset($allowed[$id])) {
            throw invalid($field, "$field must only contain members of this flat.");
        }
        if (in_array($id, $ids, true)) {
            throw invalid($field, "$field must not contain a member twice.");
        }
        $ids[] = $id;
    }

    return $ids;
}

/**
 * Shares set by hand (`[{member_id, share_cents}]`), or null when the field is missing or null.
 * Distinct members of this flat (or $alsoAllowed), each from 0 to $amount, adding up to $amount.
 * Zero shares are dropped: that person doesn't share it.
 *
 * @param array<string, mixed> $body
 * @param list<string> $alsoAllowed
 * @return array<string, int>|null
 */
function body_shares(Ctx $ctx, array $body, string $field, int $amount, array $alsoAllowed = []): ?array
{
    $value = $body[$field] ?? null;
    if ($value === null) {
        return null;
    }
    if (!is_array($value) || !array_is_list($value) || $value === []) {
        throw invalid($field, "$field must be a non-empty list of shares.");
    }
    $allowed = flat_member_ids($ctx, false, $alsoAllowed);
    $shares = [];
    $sum = 0;
    foreach ($value as $share) {
        $id = is_array($share) ? ($share['member_id'] ?? null) : null;
        $cents = is_array($share) ? ($share['share_cents'] ?? null) : null;
        if (!is_string($id) || !isset($allowed[$id])) {
            throw invalid($field, "$field must only contain members of this flat.");
        }
        if (array_key_exists($id, $shares)) {
            throw invalid($field, "$field must not contain a member twice.");
        }
        if (!is_int($cents) || $cents < 0 || $cents > $amount) {
            throw invalid($field, "Each share must be a whole number of cents from 0 to amount_cents.");
        }
        $shares[$id] = $cents;
        $sum += $cents;
    }
    if ($sum !== $amount) {
        throw invalid($field, "The shares must add up to amount_cents ($sum ≠ $amount).");
    }

    return array_filter($shares, static fn(int $c): bool => $c > 0);
}

/**
 * A decimal number from $min to $max with at most log10($scale) decimals, as a float.
 */
function body_decimal(mixed $value, string $field, float $min, float $max, int $scale): float
{
    if (!is_int($value) && !is_float($value)) {
        throw invalid($field, "$field must be a number.");
    }
    $units = round($value * $scale);
    if ($value < $min || $value > $max || abs($value * $scale - $units) > 1e-6) {
        $decimals = (int) round(log10($scale));
        throw invalid($field, "$field must be from $min to $max with at most $decimals decimals.");
    }

    return $units / $scale;
}

/**
 * How the flat splits its fixed costs, normalised for storage, or null for an equal split. Members must be
 * current members (or $alsoAllowed); only the numbers the mode needs are kept.
 *
 * @param array<string, mixed> $body
 * @param list<string> $alsoAllowed
 * @return array{mode: string, equal_share_pct: int, total_area_m2: float|null, members: list<array<string, mixed>>}|null
 */
function body_split(Ctx $ctx, array $body, string $field, array $alsoAllowed = []): ?array
{
    $value = $body[$field] ?? null;
    if ($value === null) {
        return null;
    }
    if (!is_array($value) || !in_array($value['mode'] ?? null, SPLIT_MODES, true)) {
        throw invalid($field, "$field.mode must be one of " . implode(', ', SPLIT_MODES) . '.');
    }
    $mode = as_string($value['mode']);
    if ($mode === 'equal') {
        return null;
    }
    $pct = 50;
    $total = null;
    if ($mode === 'area') {
        $pct = body_int($value, 'equal_share_pct', 0, 100, 50);
        if (($value['total_area_m2'] ?? null) !== null) {
            $total = body_decimal($value['total_area_m2'], 'total_area_m2', 0, MAX_FLAT_AREA_M2, 10);
        }
    }
    $raw = $value['members'] ?? null;
    if (!is_array($raw) || !array_is_list($raw) || $raw === []) {
        throw invalid($field, "$field.members must be a non-empty list.");
    }
    $allowed = flat_member_ids($ctx, false, $alsoAllowed);
    $members = [];
    $seen = [];
    $basisPoints = 0;
    foreach ($raw as $m) {
        $id = is_array($m) ? ($m['member_id'] ?? null) : null;
        if (!is_array($m) || !is_string($id) || !isset($allowed[$id]) || isset($seen[$id])) {
            throw invalid($field, "$field.members must list distinct members of this flat.");
        }
        $seen[$id] = true;
        if ($mode === 'area') {
            $member = ['member_id' => $id, 'room_m2' => body_decimal($m['room_m2'] ?? 0, 'room_m2', 0, MAX_ROOM_M2, 10)];
            if (($m['amount_cents'] ?? null) !== null && ($m['percent'] ?? null) !== null) {
                throw invalid($field, 'Set a member by amount or by percent, not both.');
            }
            if (($m['amount_cents'] ?? null) !== null) {
                $member['amount_cents'] = body_int($m, 'amount_cents', 0, MAX_CENTS, null);
            } elseif (($m['percent'] ?? null) !== null) {
                $member['percent'] = body_decimal($m['percent'], 'percent', 0, 100, 100);
            }
            $members[] = $member;
        } elseif ($mode === 'percent') {
            $percent = body_decimal($m['percent'] ?? null, 'percent', 0, 100, 100);
            $basisPoints += decimal_units($percent, 100);
            $members[] = ['member_id' => $id, 'percent' => $percent];
        } else {
            $members[] = ['member_id' => $id, 'net_income_cents' => body_int($m, 'net_income_cents', 0, MAX_INCOME_CENTS, null)];
        }
    }
    if ($mode === 'percent' && $basisPoints !== 10_000) {
        throw invalid($field, 'The percentages must add up to 100.');
    }
    if ($total !== null && decimal_units($total, 10) < array_sum(array_map(static fn(array $m): int => decimal_units($m['room_m2'] ?? 0, 10), $members))) {
        throw invalid($field, "The flat can't be smaller than the rooms together.");
    }

    return ['mode' => $mode, 'equal_share_pct' => $pct, 'total_area_m2' => $total, 'members' => $members];
}

/**
 * Whether a member (a members row) is away on $date: status away and $date within the optional
 * from/until range.
 *
 * @param array<string, mixed> $member
 */
function is_away_on(array $member, string $date): bool
{
    return $member['status'] === 'away'
        && ($member['away_from'] === null || as_string($member['away_from']) <= $date)
        && ($member['away_until'] === null || as_string($member['away_until']) >= $date);
}

/**
 * Members who are in the flat today (not away): the default split of a new expense.
 *
 * @return list<string>
 */
function present_member_ids(Ctx $ctx): array
{
    $today = $ctx->today();
    $ids = [];
    foreach ($ctx->db->all('SELECT * FROM members WHERE flat_id = ? AND removed_at IS NULL', [$ctx->flatId()]) as $m) {
        if (!is_away_on($m, $today)) {
            $ids[] = as_string($m['id']);
        }
    }

    return $ids;
}

// ---------------------------------------------------------------------------- money: serialisation

/**
 * @param array<string, mixed> $row
 * @param list<array<string, mixed>> $shares
 * @return array<string, mixed>
 */
function expense_json(array $row, array $shares): array
{
    usort($shares, static fn(array $a, array $b): int => strcmp(as_string($a['member_id']), as_string($b['member_id'])));

    return [
        'id' => as_string($row['id']),
        'title' => as_string($row['title']),
        'amount_cents' => as_int($row['amount_cents']),
        'paid_by' => as_string($row['paid_by']),
        'shares' => array_map(static fn(array $s): array => [
            'member_id' => as_string($s['member_id']),
            'share_cents' => as_int($s['share_cents']),
        ], $shares),
        'spent_on' => as_string($row['spent_on']),
        'fixed_cost_id' => $row['fixed_cost_id'] === null ? null : as_string($row['fixed_cost_id']),
        'period' => $row['period'] === null ? null : as_string($row['period']),
        'created_by' => $row['created_by'] === null ? null : as_string($row['created_by']),
        'created_at' => as_string($row['created_at']),
        'updated_at' => as_string($row['updated_at']),
        'version' => as_int($row['version']),
    ];
}

/** @return list<string>|null */
function decode_ids(mixed $json): ?array
{
    if ($json === null) {
        return null;
    }
    $ids = json_decode(as_string($json), true);
    if (!is_array($ids)) {
        return null;
    }

    return array_values(array_map(as_string(...), $ids));
}

/** @return array<string, mixed>|null */
function decode_json_object(mixed $json): ?array
{
    $value = $json === null ? null : json_decode(as_string($json), true);

    return is_array($value) ? $value : null;
}

/**
 * @param array<string, mixed> $row
 * @param array<string, int> $shares this cost's monthly shares (none while paused)
 * @return array<string, mixed>
 */
function fixed_cost_json(array $row, array $shares, bool $emptyPayer = false): array
{
    $interval = as_int($row['interval_months']);
    $payer = as_string($row['paid_by']);

    return [
        'id' => as_string($row['id']),
        'title' => as_string($row['title']),
        'amount_cents' => as_int($row['amount_cents']),
        'interval' => (string) array_search($interval, INTERVAL_MONTHS, true),
        'monthly_cents' => monthly_cents(as_int($row['amount_cents']), $interval),
        // No payer is '' in the database; apps before 0.9.0 can't read null.
        'paid_by' => $payer === '' && !$emptyPayer ? null : $payer,
        'split_equally' => as_bool($row['split_equally']),
        'active' => as_bool($row['active']),
        'shares' => array_map(
            static fn(string $id): array => ['member_id' => $id, 'share_cents' => $shares[$id]],
            array_map(strval(...), array_keys($shares)),
        ),
        'created_at' => as_string($row['created_at']),
        'updated_at' => as_string($row['updated_at']),
        'version' => as_int($row['version']),
    ];
}

/**
 * The flat's split of its fixed costs; version 0 while nobody has set one (equal, no buffer).
 *
 * @param array<string, mixed>|null $row a fixed_splits row
 * @return array<string, mixed>
 */
function fixed_split_json(?array $row): array
{
    $split = $row === null ? null : decode_json_object($row['split']);

    return [
        'split' => $split ?? ['mode' => 'equal', 'equal_share_pct' => 50, 'total_area_m2' => null, 'members' => []],
        'buffer_cents' => $row === null ? 0 : as_int($row['buffer_cents']),
        'updated_at' => $row === null ? null : as_string($row['updated_at']),
        'version' => $row === null ? 0 : as_int($row['version']),
    ];
}
/**
 * @param array<string, mixed> $row
 * @return array<string, mixed>
 */
function settlement_json(array $row): array
{
    return [
        'id' => as_string($row['id']),
        'from_id' => as_string($row['from_id']),
        'to_id' => as_string($row['to_id']),
        'amount_cents' => as_int($row['amount_cents']),
        'created_by' => $row['created_by'] === null ? null : as_string($row['created_by']),
        'created_at' => as_string($row['created_at']),
        'version' => as_int($row['version']),
    ];
}

/**
 * @param array<string, mixed> $row an audit_log row
 * @return array<string, mixed>
 */
function money_event_json(array $row): array
{
    $data = $row['data'] === null ? [] : json_decode(as_string($row['data']), true);
    $data = is_array($data) ? $data : [];
    $int = static fn(string $k): ?int => is_int($data[$k] ?? null) ? $data[$k] : null;
    $str = static fn(string $k): ?string => is_string($data[$k] ?? null) ? $data[$k] : null;
    [$entity, $verb] = explode('.', as_string($row['action']), 2) + [1 => ''];

    return [
        'id' => as_string($row['id']),
        'at' => as_string($row['created_at']),
        'by' => $row['member_id'] === null ? null : as_string($row['member_id']),
        'action' => $entity . '_' . $verb . ($verb === 'book' ? 'ed' : 'd'),
        'title' => $str('title'),
        'amount_cents' => $int('amount_cents'),
        'previous_amount_cents' => $int('previous_amount_cents'),
        'from_id' => $str('from_id'),
        'to_id' => $str('to_id'),
    ];
}

// ---------------------------------------------------------------------------- money: storage

/**
 * @param array<string, int> $shares
 */
function insert_shares(Db $db, string $expenseId, array $shares): void
{
    foreach ($shares as $memberId => $cents) {
        $db->run('INSERT INTO expense_shares (expense_id, member_id, share_cents) VALUES (?, ?, ?)', [$expenseId, (string) $memberId, $cents]);
    }
}

/**
 * A money row of this flat that is not deleted, or 404.
 *
 * @param 'expenses'|'fixed_costs'|'settlements' $table
 * @return array<string, mixed>
 */
function find_money_row(Ctx $ctx, string $table, string $id, string $label): array
{
    $row = $ctx->db->one("SELECT * FROM $table WHERE id = ? AND flat_id = ? AND deleted_at IS NULL", [$id, $ctx->flatId()]);
    if ($row === null) {
        throw new ApiError(404, 'not_found', "$label not found.");
    }

    return $row;
}

/** @return array<string, mixed> */
function load_expense(Ctx $ctx, string $id): array
{
    $row = find_money_row($ctx, 'expenses', $id, 'Expense');

    return expense_json($row, $ctx->db->all('SELECT * FROM expense_shares WHERE expense_id = ?', [$id]));
}

/**
 * Soft-deletes a money row (it stays for the history) with optimistic concurrency.
 *
 * @param 'expenses'|'fixed_costs'|'settlements' $table
 * @param array<string, mixed> $row
 * @param array<string, mixed> $auditData
 */
function soft_delete(Ctx $ctx, string $table, array $row, string $action, string $entity, array $auditData): void
{
    check_if_match($ctx->req, $row['version']);
    $ctx->db->tx(static function () use ($ctx, $table, $row, $action, $entity, $auditData): void {
        $now = now_iso();
        $changed = $ctx->db->run(
            "UPDATE $table SET deleted_at = ?, updated_at = ?, version = version + 1 WHERE id = ? AND version = ? AND deleted_at IS NULL",
            [$now, $now, as_string($row['id']), as_int($row['version'])],
        );
        if ($changed === 0) {
            throw conflict();
        }
        audit($ctx->db, $ctx->flatId(), $ctx->memberId(), $action, $entity, as_string($row['id']), $auditData);
        touch($ctx->db, $ctx->flatId(), 'money');
    });
}

// ---------------------------------------------------------------------------- money: handlers

function get_money(Ctx $ctx): Response
{
    $flatId = $ctx->flatId();
    $db = $ctx->db;

    $members = $db->all('SELECT * FROM members WHERE flat_id = ? ORDER BY joined_at, id', [$flatId]);
    $expenses = $db->all('SELECT * FROM expenses WHERE flat_id = ? AND deleted_at IS NULL ORDER BY spent_on DESC, created_at DESC, id DESC', [$flatId]);
    $shareRows = $db->all(
        'SELECT s.* FROM expense_shares s JOIN expenses e ON e.id = s.expense_id WHERE e.flat_id = ? AND e.deleted_at IS NULL',
        [$flatId],
    );
    $settlements = $db->all('SELECT * FROM settlements WHERE flat_id = ? AND deleted_at IS NULL ORDER BY created_at DESC, id DESC', [$flatId]);
    $fixed = fixed_cost_state($ctx);
    $activity = $db->all(
        "SELECT * FROM audit_log WHERE flat_id = ? AND entity IN ('expense', 'fixed_cost', 'fixed_split', 'settlement') ORDER BY created_at DESC, id DESC LIMIT " . MONEY_ACTIVITY,
        [$flatId],
    );

    $sharesByExpense = [];
    $balances = [];
    foreach ($members as $m) {
        if ($m['removed_at'] === null) {
            $balances[as_string($m['id'])] = 0;
        }
    }
    foreach ($shareRows as $s) {
        $sharesByExpense[as_string($s['expense_id'])][] = $s;
        $memberId = as_string($s['member_id']);
        $balances[$memberId] = ($balances[$memberId] ?? 0) - as_int($s['share_cents']);
    }
    foreach ($expenses as $e) {
        $payer = as_string($e['paid_by']);
        $balances[$payer] = ($balances[$payer] ?? 0) + as_int($e['amount_cents']);
    }
    foreach ($settlements as $s) {
        $from = as_string($s['from_id']);
        $to = as_string($s['to_id']);
        $balances[$from] = ($balances[$from] ?? 0) + as_int($s['amount_cents']);
        $balances[$to] = ($balances[$to] ?? 0) - as_int($s['amount_cents']);
    }
    $current = [];
    foreach ($members as $m) {
        if ($m['removed_at'] === null) {
            $current[as_string($m['id'])] = true;
        }
    }
    $balanceList = [];
    foreach ($members as $m) {
        $id = as_string($m['id']);
        if (isset($current[$id]) || ($balances[$id] ?? 0) !== 0) {
            $balanceList[] = ['member_id' => $id, 'balance_cents' => $balances[$id] ?? 0];
        }
    }

    return new Response(200, [
        'people' => array_map(static fn(array $m): array => [
            'id' => as_string($m['id']),
            'name' => as_string($m['name']),
            'removed' => $m['removed_at'] !== null,
        ], $members),
        'balances' => $balanceList,
        'transfers' => settle_up($balances),
        'expenses' => array_map(
            static fn(array $e): array => expense_json($e, $sharesByExpense[as_string($e['id'])] ?? []),
            $expenses,
        ),
        'fixed_costs' => array_map(
            static fn(array $f): array => fixed_cost_json($f, $fixed['plan']['shares'][as_string($f['id'])] ?? [], app_before($ctx->req, '0.9.0')),
            $fixed['costs'],
        ),
        'fixed_split' => fixed_split_json($fixed['split']),
        'fixed_totals' => $fixed['plan']['totals'],
        'settlements' => array_map(settlement_json(...), $settlements),
        'activity' => array_map(money_event_json(...), $activity),
    ]);
}

function create_expense(Ctx $ctx): Response
{
    $body = $ctx->req->json();
    $title = (string) body_name($body, 'title', 120, true);
    $amount = body_cents($body, 'amount_cents');
    $paidBy = body_payer($ctx, $body, 'paid_by');
    $shares = body_shares($ctx, $body, 'shares', $amount);
    if ($shares === null) {
        $split = body_members($ctx, $body, 'split_between') ?? present_member_ids($ctx);
        if ($split === []) {
            throw invalid('split_between', 'Nobody is present; choose who shares this expense.');
        }
        $shares = equal_split($amount, $split);
    }
    $spentOn = body_date($body, 'spent_on') ?? $ctx->today();

    $id = ulid();
    $ctx->db->tx(static function () use ($ctx, $id, $title, $amount, $paidBy, $shares, $spentOn): void {
        $now = now_iso();
        $ctx->db->run(
            'INSERT INTO expenses (id, flat_id, title, amount_cents, paid_by, spent_on, created_by, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
            [$id, $ctx->flatId(), $title, $amount, $paidBy, $spentOn, $ctx->memberId(), $now, $now],
        );
        insert_shares($ctx->db, $id, $shares);
        audit($ctx->db, $ctx->flatId(), $ctx->memberId(), 'expense.create', 'expense', $id, ['title' => $title, 'amount_cents' => $amount]);
        touch($ctx->db, $ctx->flatId(), 'money');
    });

    return new Response(201, load_expense($ctx, $id));
}

/** @param array<string, string> $params */
function update_expense(Ctx $ctx, array $params): Response
{
    $expense = find_money_row($ctx, 'expenses', $params['expenseId'] ?? '', 'Expense');
    check_if_match($ctx->req, $expense['version']);
    $id = as_string($expense['id']);
    $onRecord = array_map(
        static fn(array $r): string => as_string($r['member_id']),
        $ctx->db->all('SELECT member_id FROM expense_shares WHERE expense_id = ?', [$id]),
    );
    $body = $ctx->req->json();
    $title = (string) body_name($body, 'title', 120, true);
    $amount = body_cents($body, 'amount_cents');
    $paidBy = body_payer($ctx, $body, 'paid_by', [as_string($expense['paid_by'])]);
    $shares = body_shares($ctx, $body, 'shares', $amount, $onRecord);
    if ($shares === null) {
        $split = body_members($ctx, $body, 'split_between', $onRecord);
        if ($split === null) {
            throw invalid('split_between', 'split_between is required.');
        }
        $shares = equal_split($amount, $split);
    }
    $spentOn = body_date($body, 'spent_on');
    if ($spentOn === null) {
        throw invalid('spent_on', 'spent_on is required.');
    }

    $ctx->db->tx(static function () use ($ctx, $expense, $id, $title, $amount, $paidBy, $shares, $spentOn): void {
        $changed = $ctx->db->run(
            'UPDATE expenses SET title = ?, amount_cents = ?, paid_by = ?, spent_on = ?, updated_at = ?, version = version + 1
             WHERE id = ? AND version = ? AND deleted_at IS NULL',
            [$title, $amount, $paidBy, $spentOn, now_iso(), $id, as_int($expense['version'])],
        );
        if ($changed === 0) {
            throw conflict();
        }
        $ctx->db->run('DELETE FROM expense_shares WHERE expense_id = ?', [$id]);
        insert_shares($ctx->db, $id, $shares);
        audit($ctx->db, $ctx->flatId(), $ctx->memberId(), 'expense.update', 'expense', $id, [
            'title' => $title, 'amount_cents' => $amount, 'previous_amount_cents' => as_int($expense['amount_cents']),
        ]);
        touch($ctx->db, $ctx->flatId(), 'money');
    });

    return new Response(200, load_expense($ctx, $id));
}

/** @param array<string, string> $params */
function delete_expense(Ctx $ctx, array $params): Response
{
    $expense = find_money_row($ctx, 'expenses', $params['expenseId'] ?? '', 'Expense');
    soft_delete($ctx, 'expenses', $expense, 'expense.delete', 'expense', [
        'title' => $expense['title'], 'amount_cents' => as_int($expense['amount_cents']),
    ]);

    return new Response(204);
}

/**
 * The validated fields of a FixedCostRequest.
 *
 * @param array<string, mixed>|null $existing
 * @return array{title: string, amount: int, paid_by: string, equally: bool, interval: int, active: bool}
 */
function fixed_cost_input(Ctx $ctx, ?array $existing): array
{
    $body = $ctx->req->json();
    // No payer (a flat account) is stored as ''. Older apps send '' for it too.
    $noPayer = ($body['paid_by'] ?? null) === null || $body['paid_by'] === '';

    return [
        'title' => (string) body_name($body, 'title', 120, true),
        'amount' => body_cents($body, 'amount_cents'),
        'paid_by' => $noPayer ? '' : body_payer($ctx, $body, 'paid_by', $existing === null ? [] : [as_string($existing['paid_by'])]),
        'equally' => body_bool($body, 'split_equally', false),
        'interval' => INTERVAL_MONTHS[body_interval($body, 'interval')],
        'active' => body_bool($body, 'active', true),
    ];
}

/**
 * Area split: the shares set by hand may not be more than the amount, and when everyone is set by
 * hand they must add up to it.
 *
 * @param list<array<string, mixed>> $members
 */
function check_hand_set_shares(int $amount, array $members): void
{
    $fixed = 0;
    $basisPoints = 0;
    $byRoom = false;
    foreach ($members as $m) {
        if (isset($m['amount_cents'])) {
            $fixed += as_int($m['amount_cents']);
        } elseif (isset($m['percent'])) {
            $basisPoints += decimal_units($m['percent'], 100);
        } else {
            $byRoom = true;
        }
    }
    $handSet = $fixed + intdiv($amount * $basisPoints + 5_000, 10_000);
    if ($handSet > $amount) {
        throw invalid('split', 'The shares set by hand are more than the fixed costs.');
    }
    if (!$byRoom && $handSet !== $amount) {
        throw invalid('split', 'When everyone is set by hand, the shares must add up to the fixed costs.');
    }
}

/**
 * The fixed costs of the flat (not deleted), its split row and the monthly plan.
 *
 * @return array{costs: list<array<string, mixed>>, split: array<string, mixed>|null, plan: array{shares: array<string, array<string, int>>, totals: list<array<string, mixed>>}}
 */
function fixed_cost_state(Ctx $ctx): array
{
    $flatId = $ctx->flatId();
    $costs = $ctx->db->all('SELECT * FROM fixed_costs WHERE flat_id = ? AND deleted_at IS NULL ORDER BY created_at, id', [$flatId]);
    $split = $ctx->db->one('SELECT * FROM fixed_splits WHERE flat_id = ?', [$flatId]);
    $current = array_map(
        static fn(array $m): string => as_string($m['id']),
        $ctx->db->all('SELECT id FROM members WHERE flat_id = ? AND removed_at IS NULL ORDER BY joined_at, id', [$flatId]),
    );
    $active = array_values(array_filter($costs, static fn(array $c): bool => as_bool($c['active'])));
    $plan = fixed_cost_plan(
        $active,
        $split === null ? null : decode_json_object($split['split']),
        $split === null ? 0 : as_int($split['buffer_cents']),
        $current,
    );

    return ['costs' => $costs, 'split' => $split, 'plan' => $plan];
}

/** @return array<string, mixed> */
function load_fixed_cost(Ctx $ctx, string $id): array
{
    $row = find_money_row($ctx, 'fixed_costs', $id, 'Fixed cost');

    return fixed_cost_json($row, fixed_cost_state($ctx)['plan']['shares'][$id] ?? [], app_before($ctx->req, '0.9.0'));
}

function create_fixed_cost(Ctx $ctx): Response
{
    $in = fixed_cost_input($ctx, null);
    $id = ulid();
    $ctx->db->tx(static function () use ($ctx, $id, $in): void {
        $now = now_iso();
        $ctx->db->run(
            'INSERT INTO fixed_costs (id, flat_id, title, amount_cents, paid_by, split_equally, interval_months, start_month, active, created_by, created_at, updated_at)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
            [
                $id, $ctx->flatId(), $in['title'], $in['amount'], $in['paid_by'], $in['equally'] ? 1 : 0,
                $in['interval'], substr($ctx->today(), 0, 7), $in['active'] ? 1 : 0, $ctx->memberId(), $now, $now,
            ],
        );
        audit($ctx->db, $ctx->flatId(), $ctx->memberId(), 'fixed_cost.create', 'fixed_cost', $id, [
            'title' => $in['title'], 'amount_cents' => $in['amount'],
        ]);
        touch($ctx->db, $ctx->flatId(), 'money');
    });

    return new Response(201, load_fixed_cost($ctx, $id));
}

/** @param array<string, string> $params */
function update_fixed_cost(Ctx $ctx, array $params): Response
{
    $cost = find_money_row($ctx, 'fixed_costs', $params['fixedCostId'] ?? '', 'Fixed cost');
    check_if_match($ctx->req, $cost['version']);
    $in = fixed_cost_input($ctx, $cost);
    $id = as_string($cost['id']);

    $ctx->db->tx(static function () use ($ctx, $cost, $id, $in): void {
        $changed = $ctx->db->run(
            'UPDATE fixed_costs SET title = ?, amount_cents = ?, paid_by = ?, split_equally = ?, interval_months = ?, active = ?, updated_at = ?, version = version + 1
             WHERE id = ? AND version = ? AND deleted_at IS NULL',
            [
                $in['title'], $in['amount'], $in['paid_by'], $in['equally'] ? 1 : 0, $in['interval'], $in['active'] ? 1 : 0,
                now_iso(), $id, as_int($cost['version']),
            ],
        );
        if ($changed === 0) {
            throw conflict();
        }
        audit($ctx->db, $ctx->flatId(), $ctx->memberId(), 'fixed_cost.update', 'fixed_cost', $id, [
            'title' => $in['title'], 'amount_cents' => $in['amount'], 'previous_amount_cents' => as_int($cost['amount_cents']),
        ]);
        touch($ctx->db, $ctx->flatId(), 'money');
    });

    return new Response(200, load_fixed_cost($ctx, $id));
}

/** @param array<string, string> $params */
function delete_fixed_cost(Ctx $ctx, array $params): Response
{
    $cost = find_money_row($ctx, 'fixed_costs', $params['fixedCostId'] ?? '', 'Fixed cost');
    soft_delete($ctx, 'fixed_costs', $cost, 'fixed_cost.delete', 'fixed_cost', [
        'title' => $cost['title'], 'amount_cents' => as_int($cost['amount_cents']),
    ]);

    return new Response(204);
}

/** Sets how the flat splits its fixed costs (all but those split equally), and the buffer. */
function put_fixed_split(Ctx $ctx): Response
{
    $state = fixed_cost_state($ctx);
    $row = $state['split'];
    check_if_match($ctx->req, $row['version'] ?? 0);
    $body = $ctx->req->json();
    $onRecord = [];
    foreach ((decode_json_object($row['split'] ?? null) ?? [])['members'] ?? [] as $m) {
        if (is_array($m)) {
            $onRecord[] = as_string($m['member_id'] ?? '');
        }
    }
    if (!is_array($body['split'] ?? null)) {
        throw invalid('split', 'split is required.');
    }
    $split = body_split($ctx, $body, 'split', $onRecord);
    $pool = 0;
    foreach ($state['costs'] as $cost) {
        if (as_bool($cost['active']) && !as_bool($cost['split_equally'])) {
            $pool += monthly_cents(as_int($cost['amount_cents']), as_int($cost['interval_months']));
        }
    }
    // Amounts set by hand are checked against the costs there are now; without any, they can't be.
    if ($split !== null && $split['mode'] === 'area' && $pool > 0) {
        check_hand_set_shares($pool, $split['members']);
    }
    $buffer = body_int($body, 'buffer_cents', 0, MAX_BUFFER_CENTS, 0);
    $json = $split === null ? null : json_encode($split, JSON_THROW_ON_ERROR | JSON_PRESERVE_ZERO_FRACTION);

    $ctx->db->tx(static function () use ($ctx, $row, $json, $buffer, $split): void {
        $now = now_iso();
        if ($row === null) {
            try {
                $ctx->db->run(
                    'INSERT INTO fixed_splits (flat_id, split, buffer_cents, updated_at) VALUES (?, ?, ?, ?)',
                    [$ctx->flatId(), $json, $buffer, $now],
                );
            } catch (PDOException $e) {
                throw (string) $e->getCode() === '23000' ? conflict() : $e;
            }
        } else {
            $changed = $ctx->db->run(
                'UPDATE fixed_splits SET split = ?, buffer_cents = ?, updated_at = ?, version = version + 1 WHERE flat_id = ? AND version = ?',
                [$json, $buffer, $now, $ctx->flatId(), as_int($row['version'])],
            );
            if ($changed === 0) {
                throw conflict();
            }
        }
        audit($ctx->db, $ctx->flatId(), $ctx->memberId(), 'fixed_split.update', 'fixed_split', null, [
            'split' => $split['mode'] ?? 'equal', 'buffer_cents' => $buffer,
        ]);
        touch($ctx->db, $ctx->flatId(), 'money');
    });

    return new Response(200, fixed_split_json($ctx->db->one('SELECT * FROM fixed_splits WHERE flat_id = ?', [$ctx->flatId()])));
}
function create_settlement(Ctx $ctx): Response
{
    $body = $ctx->req->json();
    // Members who have left can still pay or be paid, so old debts can be settled.
    $from = body_payer($ctx, $body, 'from_id', [], true);
    $to = body_payer($ctx, $body, 'to_id', [], true);
    if ($from === $to) {
        throw invalid('to_id', 'A member cannot pay themselves.');
    }
    $amount = body_cents($body, 'amount_cents');

    $id = ulid();
    $ctx->db->tx(static function () use ($ctx, $id, $from, $to, $amount): void {
        $now = now_iso();
        $ctx->db->run(
            'INSERT INTO settlements (id, flat_id, from_id, to_id, amount_cents, created_by, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
            [$id, $ctx->flatId(), $from, $to, $amount, $ctx->memberId(), $now, $now],
        );
        audit($ctx->db, $ctx->flatId(), $ctx->memberId(), 'settlement.create', 'settlement', $id, [
            'amount_cents' => $amount, 'from_id' => $from, 'to_id' => $to,
        ]);
        touch($ctx->db, $ctx->flatId(), 'money');
    });

    return new Response(201, settlement_json(find_money_row($ctx, 'settlements', $id, 'Settlement')));
}

/** @param array<string, string> $params */
function delete_settlement(Ctx $ctx, array $params): Response
{
    $s = find_money_row($ctx, 'settlements', $params['settlementId'] ?? '', 'Settlement');
    soft_delete($ctx, 'settlements', $s, 'settlement.delete', 'settlement', [
        'amount_cents' => as_int($s['amount_cents']), 'from_id' => $s['from_id'], 'to_id' => $s['to_id'],
    ]);

    return new Response(204);
}

// ---------------------------------------------------------------------------- cleaning (Putzplan)

const CLEANING_MODES = ['rotation', 'pool'];
/** Fairness weight of a normal task; a small one counts a third. */
const TASK_WEIGHT = 3;
const TASK_WEIGHT_SMALL = 1;
/**
 * The fairness rule only remembers the last 4 weeks: a missed or covered month evens out over the
 * next weeks and is then forgotten, so nobody pays back for ever. The history shows the long view.
 */
const BALANCE_WINDOW_DAYS = 28;
const CLEANING_MAX_PLANS = 10;
const CLEANING_MAX_TASKS = 30;
const TALLY_PERIODS = ['week', 'month'];
const TALLY_MAX = 20;

/**
 * When a task is due. Interval only: N days after it was last done. Weekday only: every week on
 * that day. Both: on a fixed grid that starts on that weekday (on or after the anchor) and
 * steps N days.
 */
final readonly class Schedule
{
    public function __construct(
        public ?int $weekday,
        public ?int $intervalDays,
        public string $anchorOn,
    ) {}

    public function withAnchor(string $anchorOn): self
    {
        return new self($this->weekday, $this->intervalDays, $anchorOn);
    }

    public function sameRule(self $other): bool
    {
        return $this->weekday === $other->weekday && $this->intervalDays === $other->intervalDays;
    }

    /** Days between due dates on the grid (weekday tasks only). */
    public function step(): int
    {
        return $this->intervalDays ?? 7;
    }
}

function day(string $date): DateTimeImmutable
{
    $d = DateTimeImmutable::createFromFormat('!Y-m-d', $date, new DateTimeZone('UTC'));
    if ($d === false) {
        throw new RuntimeException("Not a date: $date");
    }

    return $d;
}

function add_days(string $date, int $days): string
{
    return day($date)->modify(sprintf('%+d days', $days))->format('Y-m-d');
}

function days_between(string $from, string $to): int
{
    return intdiv(day($to)->getTimestamp() - day($from)->getTimestamp(), 86400);
}

function iso_weekday(string $date): int
{
    return (int) day($date)->format('N');
}

function week_monday(string $date): string
{
    return add_days($date, 1 - iso_weekday($date));
}

/** The first day of a weekday task's grid: its weekday, on or after the anchor. */
function grid_start(Schedule $s): string
{
    $weekday = $s->weekday ?? iso_weekday($s->anchorOn);

    return add_days($s->anchorOn, ($weekday - iso_weekday($s->anchorOn) + 7) % 7);
}

/** The first due date on or after $from: $from itself for interval tasks, else the next grid day. */
function first_due_on(Schedule $s, string $from): string
{
    if ($s->weekday === null) {
        return $from;
    }
    $start = grid_start($s);
    if ($from <= $start) {
        return $start;
    }
    $step = $s->step();
    $steps = intdiv(days_between($start, $from) + $step - 1, $step);

    return add_days($start, $steps * $step);
}

/**
 * The next due date after a task was done on $doneOn while it was due on $dueOn. Interval tasks
 * count from the day they were done; weekday tasks go to the next grid day after both.
 */
function next_due_on(Schedule $s, string $doneOn, string $dueOn): string
{
    if ($s->weekday === null) {
        return add_days($doneOn, $s->intervalDays ?? 7);
    }

    return first_due_on($s, add_days(max($doneOn, $dueOn), 1));
}

/**
 * Fairness balance per member from the done tasks: whoever did a task gets its weight, and the
 * weight is shared equally among everyone who was home that day (the doer included). Above 0 =
 * did more than their share. Away days don't count either way.
 *
 * @param iterable<array{member_id: string, weight: int, present_ids: list<string>}> $completions
 * @return array<string, float>
 */
function cleaning_balances(iterable $completions): array
{
    $balances = [];
    foreach ($completions as $c) {
        $present = $c['present_ids'];
        if (!in_array($c['member_id'], $present, true)) {
            $present[] = $c['member_id'];
        }
        $share = $c['weight'] / count($present);
        foreach ($present as $id) {
            $balances[$id] = ($balances[$id] ?? 0.0) - $share;
        }
        $balances[$c['member_id']] = ($balances[$c['member_id']] ?? 0.0) + $c['weight'];
    }

    return $balances;
}

/**
 * Who gets the task next: the candidate with the lowest balance plus the weight of the tasks
 * they already have; ties go to who did this task longest ago (never = first), then a stable
 * pseudo-random order per task.
 *
 * @param list<string> $candidates
 * @param array<string, float> $balances
 * @param array<string, float> $pending weight of tasks already assigned
 * @param array<string, string> $lastDone member id => when they last did this task
 */
function pick_assignee(array $candidates, array $balances, array $pending, array $lastDone, string $taskId): ?string
{
    $best = null;
    $bestKey = null;
    foreach ($candidates as $id) {
        $key = [round(($balances[$id] ?? 0.0) + ($pending[$id] ?? 0.0), 6), $lastDone[$id] ?? '', hash('crc32b', $taskId . $id)];
        if ($bestKey === null || $key < $bestKey) {
            $best = $id;
            $bestKey = $key;
        }
    }

    return $best;
}

/**
 * upcoming | due | overdue | done. Done: done today (it stays ticked until tomorrow), or in a pool
 * plan, done in this round and not due again yet.
 */
function task_state(string $mode, int $round, ?int $doneRound, ?string $lastDoneOn, string $dueOn, string $today): string
{
    if ($lastDoneOn === $today || ($mode === 'pool' && $doneRound === $round && $today < $dueOn)) {
        return 'done';
    }

    return $today < $dueOn ? 'upcoming' : ($today === $dueOn ? 'due' : 'overdue');
}

/** @param array<string, mixed> $row a cleaning_tasks row */
function task_schedule(array $row): Schedule
{
    return new Schedule(
        $row['weekday'] === null ? null : as_int($row['weekday']),
        $row['interval_days'] === null ? null : as_int($row['interval_days']),
        as_string($row['anchor_on']),
    );
}

/**
 * Tasks done in the balance window: the last BALANCE_WINDOW_DAYS days, today included.
 *
 * @return list<array{member_id: string, weight: int, present_ids: list<string>}>
 */
function load_completions(Ctx $ctx, string $flatId): array
{
    $rows = $ctx->db->all(
        'SELECT member_id, weight, present_ids FROM cleaning_completions WHERE flat_id = ? AND undone_at IS NULL AND done_on > ?',
        [$flatId, add_days($ctx->today(), -BALANCE_WINDOW_DAYS)],
    );

    return array_map(static fn(array $r): array => [
        'member_id' => as_string($r['member_id']),
        'weight' => as_int($r['weight']),
        'present_ids' => decode_ids($r['present_ids']) ?? [],
    ], $rows);
}

/**
 * Gives every rotation task an assignee who is still in the flat and home on the due date.
 * Assignments that are fine stay; the others are picked in due order by the fairness rule.
 * Returns whether anything changed.
 */
function reassign_rotation(Ctx $ctx, string $flatId): bool
{
    $db = $ctx->db;
    $today = $ctx->today();
    $tasks = $db->all(
        "SELECT t.* FROM cleaning_tasks t JOIN cleaning_plans p ON p.id = t.plan_id
         WHERE t.flat_id = ? AND t.deleted_at IS NULL AND p.deleted_at IS NULL AND p.mode = 'rotation'
         ORDER BY t.due_on, t.position, t.id",
        [$flatId],
    );
    if ($tasks === []) {
        return false;
    }
    $members = [];
    foreach ($db->all('SELECT * FROM members WHERE flat_id = ? AND removed_at IS NULL ORDER BY joined_at, id', [$flatId]) as $m) {
        $members[as_string($m['id'])] = $m;
    }
    $homeOn = static fn(string $id, string $date): bool => isset($members[$id]) && !is_away_on($members[$id], $date);

    $pending = [];
    $open = [];
    foreach ($tasks as $t) {
        $assignee = $t['assignee_id'] === null ? null : as_string($t['assignee_id']);
        $on = max($today, as_string($t['due_on']));
        if ($assignee !== null && $homeOn($assignee, $on)) {
            $pending[$assignee] = ($pending[$assignee] ?? 0.0) + as_int($t['weight']);
        } else {
            $open[] = $t;
        }
    }
    if ($open === []) {
        return false;
    }

    $balances = cleaning_balances(load_completions($ctx, $flatId));
    $lastDone = [];
    foreach (
        $db->all(
            'SELECT task_id, member_id, MAX(done_on) AS last_on FROM cleaning_completions WHERE flat_id = ? AND undone_at IS NULL GROUP BY task_id, member_id',
            [$flatId],
        ) as $r
    ) {
        $lastDone[as_string($r['task_id'])][as_string($r['member_id'])] = as_string($r['last_on']);
    }

    $changed = false;
    foreach ($open as $t) {
        $taskId = as_string($t['id']);
        $on = max($today, as_string($t['due_on']));
        $candidates = array_values(array_filter(array_map(strval(...), array_keys($members)), static fn(string $id): bool => $homeOn($id, $on)));
        $pick = pick_assignee($candidates, $balances, $pending, $lastDone[$taskId] ?? [], $taskId);
        if ($pick !== null) {
            $pending[$pick] = ($pending[$pick] ?? 0.0) + as_int($t['weight']);
        }
        $previous = $t['assignee_id'] === null ? null : as_string($t['assignee_id']);
        if ($pick === $previous) {
            continue;
        }
        $updated = $db->run(
            'UPDATE cleaning_tasks SET assignee_id = ?, updated_at = ?, version = version + 1 WHERE id = ? AND version = ?',
            [$pick, now_iso(), $taskId, as_int($t['version'])],
        );
        if ($updated > 0) {
            $changed = true;
            if ($previous !== null) {
                audit($db, $flatId, null, 'cleaning_task.reassign', 'cleaning_task', $taskId, ['from' => $previous, 'to' => $pick]);
            }
        }
    }

    return $changed;
}

/**
 * Keeps the cleaning scope fresh: fixes rotation assignees, and marks the scope changed once a
 * day so cached due states ("due", "overdue") and tally periods roll over.
 */
function refresh_cleaning(Ctx $ctx, string $flatId): void
{
    $db = $ctx->db;
    $db->tx(static function () use ($ctx, $db, $flatId): void {
        $changed = reassign_rotation($ctx, $flatId);
        $today = $ctx->today();
        $flat = $db->one('SELECT cleaning_day FROM flats WHERE id = ?', [$flatId]);
        if ($flat !== null && $flat['cleaning_day'] !== $today) {
            $db->run('UPDATE flats SET cleaning_day = ? WHERE id = ?', [$today, $flatId]);
            $changed = $changed
                || $db->one('SELECT id FROM cleaning_plans WHERE flat_id = ? AND deleted_at IS NULL', [$flatId]) !== null
                || $db->one('SELECT id FROM tallies WHERE flat_id = ? AND deleted_at IS NULL', [$flatId]) !== null;
        }
        if ($changed) {
            touch($db, $flatId, 'cleaning');
        }
    });
}

/**
 * @param array<string, mixed> $row a cleaning_tasks row
 * @param array<string, mixed> $plan its plan
 * @return array<string, mixed>
 */
function cleaning_task_json(array $row, array $plan, string $today): array
{
    $str = static fn(mixed $v): ?string => $v === null ? null : as_string($v);
    $s = task_schedule($row);
    $dueOn = as_string($row['due_on']);

    return [
        'id' => as_string($row['id']),
        'name' => as_string($row['name']),
        'small' => as_int($row['weight']) < TASK_WEIGHT,
        'weekday' => $s->weekday,
        'interval_days' => $s->intervalDays,
        'due_on' => $dueOn,
        'state' => task_state(
            as_string($plan['mode']),
            as_int($plan['round']),
            $row['last_done_round'] === null ? null : as_int($row['last_done_round']),
            $str($row['last_done_on']),
            $dueOn,
            $today,
        ),
        'assignee_id' => $plan['mode'] === 'rotation' ? $str($row['assignee_id']) : null,
        'last_done_on' => $str($row['last_done_on']),
        'last_done_by' => $str($row['last_done_by']),
        'last_completion_id' => $str($row['last_completion_id']),
        'version' => as_int($row['version']),
    ];
}

/**
 * @param array<string, mixed> $plan
 * @param list<array<string, mixed>> $tasks its tasks, in plan order
 * @return array<string, mixed>
 */
function cleaning_plan_json(array $plan, array $tasks, string $today): array
{
    return [
        'id' => as_string($plan['id']),
        'name' => as_string($plan['name']),
        'mode' => as_string($plan['mode']),
        'tasks' => array_map(static fn(array $t): array => cleaning_task_json($t, $plan, $today), $tasks),
        'created_at' => as_string($plan['created_at']),
        'updated_at' => as_string($plan['updated_at']),
        'version' => as_int($plan['version']),
    ];
}

/** @return list<array<string, mixed>> */
function plan_tasks(Ctx $ctx, string $planId): array
{
    return $ctx->db->all('SELECT * FROM cleaning_tasks WHERE plan_id = ? AND deleted_at IS NULL ORDER BY position, id', [$planId]);
}

function plan_response(Ctx $ctx, string $planId, int $status = 200): Response
{
    $plan = load_plan($ctx, $planId);

    return new Response($status, cleaning_plan_json($plan, plan_tasks($ctx, $planId), $ctx->today()));
}

/** @return array<string, mixed> */
function load_plan(Ctx $ctx, string $id): array
{
    $plan = $ctx->db->one('SELECT * FROM cleaning_plans WHERE id = ? AND flat_id = ? AND deleted_at IS NULL', [$id, $ctx->flatId()]);
    if ($plan === null) {
        throw new ApiError(404, 'not_found', 'Cleaning plan not found.');
    }

    return $plan;
}

/** @return array{0: array<string, mixed>, 1: array<string, mixed>} the task and its plan */
function load_cleaning_task(Ctx $ctx, string $id): array
{
    $task = $ctx->db->one('SELECT * FROM cleaning_tasks WHERE id = ? AND flat_id = ? AND deleted_at IS NULL', [$id, $ctx->flatId()]);
    if ($task === null) {
        throw new ApiError(404, 'not_found', 'Task not found.');
    }

    return [$task, load_plan($ctx, as_string($task['plan_id']))];
}

/**
 * Everyone who was ever in the flat, for names of past doers.
 *
 * @return list<array{id: string, name: string, removed: bool}>
 */
function people_json(Ctx $ctx, string $flatId): array
{
    return array_map(static fn(array $m): array => [
        'id' => as_string($m['id']),
        'name' => as_string($m['name']),
        'removed' => $m['removed_at'] !== null,
    ], $ctx->db->all('SELECT * FROM members WHERE flat_id = ? ORDER BY joined_at, id', [$flatId]));
}

function get_cleaning(Ctx $ctx): Response
{
    $flatId = $ctx->flatId();
    expire_away($ctx, $flatId);
    refresh_cleaning($ctx, $flatId);
    $today = $ctx->today();
    $db = $ctx->db;

    $byPlan = [];
    foreach ($db->all('SELECT * FROM cleaning_tasks WHERE flat_id = ? AND deleted_at IS NULL ORDER BY position, id', [$flatId]) as $t) {
        $byPlan[as_string($t['plan_id'])][] = $t;
    }
    $plans = array_map(
        static fn(array $p): array => cleaning_plan_json($p, $byPlan[as_string($p['id'])] ?? [], $today),
        $db->all('SELECT * FROM cleaning_plans WHERE flat_id = ? AND deleted_at IS NULL ORDER BY created_at, id', [$flatId]),
    );
    $tallies = array_map(
        static fn(array $t): array => tally_json($ctx, $t),
        $db->all('SELECT * FROM tallies WHERE flat_id = ? AND deleted_at IS NULL ORDER BY created_at, id', [$flatId]),
    );

    return new Response(200, ['today' => $today, 'plans' => $plans, 'tallies' => $tallies, 'people' => people_json($ctx, $flatId)]);
}

const HISTORY_MAX_ENTRIES = 500;

/**
 * Who did what in the last `days` days (default 28, today included), newest first, and per member
 * the effort they did next to their fair share (the effort split among everyone home each day).
 * A task done for its assignee says so ("for X"), so helping out shows.
 */
function get_cleaning_history(Ctx $ctx): Response
{
    $flatId = $ctx->flatId();
    $raw = $ctx->req->query['days'] ?? null;
    if ($raw !== null && (!is_string($raw) || preg_match('/^\d{1,3}$/', $raw) !== 1 || (int) $raw < 7 || (int) $raw > 366)) {
        throw invalid('days', 'days must be a whole number from 7 to 366.');
    }
    $days = $raw === null ? BALANCE_WINDOW_DAYS : (int) $raw;
    $today = $ctx->today();
    $from = add_days($today, 1 - $days);

    $rows = $ctx->db->all(
        'SELECT c.id, c.member_id, c.weight, c.present_ids, c.done_on, c.prev_state, p.name AS plan_name, t.name AS task_name
         FROM cleaning_completions c
         JOIN cleaning_plans p ON p.id = c.plan_id
         JOIN cleaning_tasks t ON t.id = c.task_id
         WHERE c.flat_id = ? AND c.undone_at IS NULL AND c.done_on >= ?
         ORDER BY c.done_on DESC, c.created_at DESC, c.id DESC',
        [$flatId, $from],
    );

    $entries = [];
    $done = [];
    $effort = [];
    $completions = [];
    foreach ($rows as $r) {
        $member = as_string($r['member_id']);
        $weight = as_int($r['weight']);
        $assignee = decode_json_object($r['prev_state'])['assignee_id'] ?? null;
        if (count($entries) < HISTORY_MAX_ENTRIES) {
            $entries[] = [
                'id' => as_string($r['id']),
                'plan_name' => as_string($r['plan_name']),
                'task_name' => as_string($r['task_name']),
                'member_id' => $member,
                'done_on' => as_string($r['done_on']),
                'small' => $weight < TASK_WEIGHT,
                'for_member_id' => is_string($assignee) && $assignee !== $member ? $assignee : null,
            ];
        }
        $done[$member] = ($done[$member] ?? 0) + 1;
        $effort[$member] = ($effort[$member] ?? 0) + $weight;
        $completions[] = ['member_id' => $member, 'weight' => $weight, 'present_ids' => decode_ids($r['present_ids']) ?? []];
    }

    $shares = [];
    foreach (cleaning_balances($completions) as $member => $balance) {
        $shares[] = [
            'member_id' => $member,
            'done' => $done[$member] ?? 0,
            'effort' => $effort[$member] ?? 0,
            'fair_effort' => round(($effort[$member] ?? 0) - $balance, 2),
        ];
    }

    return new Response(200, [
        'from' => $from,
        'to' => $today,
        'entries' => $entries,
        'shares' => $shares,
        'people' => people_json($ctx, $flatId),
    ]);
}

/** @param array<string, mixed> $body */
function body_int(array $body, string $field, int $min, int $max, ?int $default): int
{
    $value = $body[$field] ?? null;
    if ($value === null && $default !== null) {
        return $default;
    }
    if (!is_int($value) || $value < $min || $value > $max) {
        throw invalid($field, "$field must be a whole number from $min to $max.");
    }

    return $value;
}

/**
 * @param array<string, mixed> $body
 * @param list<string> $allowed
 */
function body_enum(array $body, string $field, array $allowed): string
{
    $value = $body[$field] ?? null;
    if (!is_string($value) || !in_array($value, $allowed, true)) {
        throw invalid($field, "$field must be one of: " . implode(', ', $allowed) . '.');
    }

    return $value;
}

/**
 * Runs $read and reports its validation errors under "$prefix.<field>".
 *
 * @template T
 * @param Closure(): T $read
 * @return T
 */
function within(string $prefix, Closure $read): mixed
{
    try {
        return $read();
    } catch (ApiError $e) {
        if ($e->errorCode !== 'validation_failed') {
            throw $e;
        }
        $field = $e->extra['field'] ?? '';
        throw invalid($field === '' ? $prefix : "$prefix.$field", $e->getMessage());
    }
}

/**
 * @param array<string, mixed> $body a CleaningPlanRequest
 * @param list<string> $existingTaskIds the plan's current tasks (empty for a new plan)
 * @return array{name: string, mode: string, tasks: list<array{id: ?string, name: string, small: bool, schedule: Schedule, next_due: ?string}>}
 */
function cleaning_plan_input(Ctx $ctx, array $body, array $existingTaskIds): array
{
    $name = (string) body_name($body, 'name', 60, true);
    $mode = body_enum($body, 'mode', CLEANING_MODES);
    $list = $body['tasks'] ?? null;
    if (!is_array($list) || !array_is_list($list) || $list === []) {
        throw invalid('tasks', 'A plan needs at least one task.');
    }
    if (count($list) > CLEANING_MAX_TASKS) {
        throw invalid('tasks', 'A plan can have at most ' . CLEANING_MAX_TASKS . ' tasks.');
    }
    $today = $ctx->today();
    $seen = [];
    $tasks = [];
    foreach ($list as $i => $item) {
        $tasks[] = within("tasks[$i]", static function () use ($item, $existingTaskIds, &$seen, $today): array {
            if (!is_array($item) || ($item !== [] && array_is_list($item))) {
                throw invalid('', 'Each task must be an object.');
            }
            /** @var array<string, mixed> $item */
            $id = $item['id'] ?? null;
            if ($id !== null) {
                if (!is_string($id) || !in_array($id, $existingTaskIds, true)) {
                    throw invalid('id', 'id must be a task of this plan.');
                }
                if (isset($seen[$id])) {
                    throw invalid('id', 'This task is listed twice.');
                }
                $seen[$id] = true;
            }
            $weekday = ($item['weekday'] ?? null) === null ? null : body_int($item, 'weekday', 1, 7, null);
            $interval = ($item['interval_days'] ?? null) === null ? null : body_int($item, 'interval_days', 1, 365, null);
            if ($weekday === null && $interval === null) {
                throw invalid('interval_days', 'Set a weekday, an interval, or both.');
            }
            $small = $item['small'] ?? false;
            if (!is_bool($small)) {
                throw invalid('small', 'small must be true or false.');
            }
            $nextDue = body_date($item, 'next_due');
            if ($nextDue !== null && $nextDue < $today) {
                throw invalid('next_due', 'next_due must not be in the past.');
            }

            return [
                'id' => $id,
                'name' => (string) body_name($item, 'name', 60, true),
                'small' => $small,
                'schedule' => new Schedule($weekday, $interval, $today),
                'next_due' => $nextDue,
            ];
        });
    }

    return ['name' => $name, 'mode' => $mode, 'tasks' => $tasks];
}

/**
 * Inserts or updates the tasks of a plan in the given order and removes the ones left out.
 *
 * @param list<array{id: ?string, name: string, small: bool, schedule: Schedule, next_due: ?string}> $tasks
 */
function save_plan_tasks(Ctx $ctx, string $planId, string $mode, array $tasks): void
{
    $db = $ctx->db;
    $flatId = $ctx->flatId();
    $today = $ctx->today();
    $now = now_iso();
    $existing = [];
    foreach ($db->all('SELECT * FROM cleaning_tasks WHERE plan_id = ? AND deleted_at IS NULL', [$planId]) as $row) {
        $existing[as_string($row['id'])] = $row;
    }
    $kept = [];
    foreach ($tasks as $position => $t) {
        $s = $t['schedule'];
        $columns = [
            'name' => $t['name'],
            'weight' => $t['small'] ? TASK_WEIGHT_SMALL : TASK_WEIGHT,
            'schedule' => $s->weekday === null ? 'interval' : 'weekdays',
            'weekday' => $s->weekday,
            'interval_days' => $s->intervalDays,
            'weekdays' => null,
            'every_weeks' => null,
            'position' => $position,
        ];
        $row = $t['id'] === null ? null : ($existing[$t['id']] ?? null);
        if ($row === null) {
            $anchor = $t['next_due'] ?? $today;
            $columns += ['anchor_on' => $anchor, 'due_on' => first_due_on($s->withAnchor($anchor), $anchor)];
            $columns += ['id' => ulid(), 'plan_id' => $planId, 'flat_id' => $flatId, 'created_at' => $now, 'updated_at' => $now];
            $names = array_keys($columns);
            $db->run(
                'INSERT INTO cleaning_tasks (' . implode(', ', $names) . ') VALUES (' . implode(', ', array_fill(0, count($names), '?')) . ')',
                array_values($columns),
            );
            continue;
        }
        $id = as_string($row['id']);
        $kept[$id] = true;
        $old = task_schedule($row);
        if ($t['next_due'] !== null) {
            $anchor = $t['next_due'];
            $columns += ['anchor_on' => $anchor, 'due_on' => first_due_on($s->withAnchor($anchor), $anchor)];
        } elseif (!$old->sameRule($s)) {
            $lastDone = $row['last_done_on'] === null ? null : as_string($row['last_done_on']);
            $due = $s->weekday === null
                ? ($lastDone === null ? $today : max($today, add_days($lastDone, $s->intervalDays ?? 7)))
                : first_due_on($s->withAnchor($today), $today);
            $columns += ['anchor_on' => $today, 'due_on' => $due];
        }
        if ($mode === 'pool') {
            $columns['assignee_id'] = null;
        }
        $sets = implode(', ', array_map(static fn(string $c): string => "$c = ?", array_keys($columns)));
        $db->run(
            "UPDATE cleaning_tasks SET $sets, updated_at = ?, version = version + 1 WHERE id = ?",
            [...array_values($columns), $now, $id],
        );
    }
    foreach (array_keys($existing) as $id) {
        if (!isset($kept[$id])) {
            $db->run('UPDATE cleaning_tasks SET deleted_at = ?, updated_at = ?, version = version + 1 WHERE id = ?', [$now, $now, $id]);
        }
    }
}

/**
 * @param list<array{id: ?string, name: string, small: bool, schedule: Schedule, next_due: ?string}> $tasks
 * @return list<array{name: string, small: bool, weekday: ?int, interval_days: ?int}>
 */
function plan_audit(array $tasks): array
{
    return array_map(static fn(array $t): array => [
        'name' => $t['name'],
        'small' => $t['small'],
        'weekday' => $t['schedule']->weekday,
        'interval_days' => $t['schedule']->intervalDays,
    ], $tasks);
}

function create_cleaning_plan(Ctx $ctx): Response
{
    $flatId = $ctx->flatId();
    $input = cleaning_plan_input($ctx, $ctx->req->json(), []);
    $id = ulid();
    $ctx->db->tx(static function () use ($ctx, $flatId, $input, $id): void {
        $db = $ctx->db;
        $count = as_int($db->one('SELECT COUNT(*) AS n FROM cleaning_plans WHERE flat_id = ? AND deleted_at IS NULL', [$flatId])['n'] ?? 0);
        if ($count >= CLEANING_MAX_PLANS) {
            throw invalid('name', 'A flat can have at most ' . CLEANING_MAX_PLANS . ' cleaning plans.');
        }
        $now = now_iso();
        $db->run(
            'INSERT INTO cleaning_plans (id, flat_id, name, mode, created_by, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?)',
            [$id, $flatId, $input['name'], $input['mode'], $ctx->memberId(), $now, $now],
        );
        save_plan_tasks($ctx, $id, $input['mode'], $input['tasks']);
        reassign_rotation($ctx, $flatId);
        audit($db, $flatId, $ctx->memberId(), 'cleaning_plan.create', 'cleaning_plan', $id, [
            'name' => $input['name'], 'mode' => $input['mode'], 'tasks' => plan_audit($input['tasks']),
        ]);
        touch($db, $flatId, 'cleaning');
    });

    return plan_response($ctx, $id, 201);
}

/** @param array<string, string> $params */
function update_cleaning_plan(Ctx $ctx, array $params): Response
{
    $flatId = $ctx->flatId();
    $plan = load_plan($ctx, $params['planId'] ?? '');
    $id = as_string($plan['id']);
    check_if_match($ctx->req, $plan['version']);
    $taskIds = array_map(
        static fn(array $r): string => as_string($r['id']),
        $ctx->db->all('SELECT id FROM cleaning_tasks WHERE plan_id = ? AND deleted_at IS NULL', [$id]),
    );
    $input = cleaning_plan_input($ctx, $ctx->req->json(), $taskIds);
    $ctx->db->tx(static function () use ($ctx, $flatId, $plan, $id, $input): void {
        $db = $ctx->db;
        $updated = $db->run(
            'UPDATE cleaning_plans SET name = ?, mode = ?, updated_at = ?, version = version + 1 WHERE id = ? AND version = ?',
            [$input['name'], $input['mode'], now_iso(), $id, as_int($plan['version'])],
        );
        if ($updated === 0) {
            throw conflict();
        }
        save_plan_tasks($ctx, $id, $input['mode'], $input['tasks']);
        reassign_rotation($ctx, $flatId);
        audit($db, $flatId, $ctx->memberId(), 'cleaning_plan.update', 'cleaning_plan', $id, [
            'name' => $input['name'], 'mode' => $input['mode'], 'tasks' => plan_audit($input['tasks']),
        ]);
        touch($db, $flatId, 'cleaning');
    });

    return plan_response($ctx, $id);
}

/** @param array<string, string> $params */
function delete_cleaning_plan(Ctx $ctx, array $params): Response
{
    $flatId = $ctx->flatId();
    $plan = load_plan($ctx, $params['planId'] ?? '');
    $id = as_string($plan['id']);
    check_if_match($ctx->req, $plan['version']);
    $ctx->db->tx(static function () use ($ctx, $flatId, $plan, $id): void {
        $db = $ctx->db;
        $now = now_iso();
        $updated = $db->run(
            'UPDATE cleaning_plans SET deleted_at = ?, updated_at = ?, version = version + 1 WHERE id = ? AND version = ?',
            [$now, $now, $id, as_int($plan['version'])],
        );
        if ($updated === 0) {
            throw conflict();
        }
        $db->run('UPDATE cleaning_tasks SET deleted_at = ?, updated_at = ?, version = version + 1 WHERE plan_id = ? AND deleted_at IS NULL', [$now, $now, $id]);
        audit($db, $flatId, $ctx->memberId(), 'cleaning_plan.delete', 'cleaning_plan', $id, ['name' => $plan['name']]);
        touch($db, $flatId, 'cleaning');
    });

    return new Response(204);
}

/**
 * Members who are home on $date (current members only).
 *
 * @return list<string>
 */
function home_member_ids(Ctx $ctx, string $flatId, string $date): array
{
    $ids = [];
    foreach ($ctx->db->all('SELECT * FROM members WHERE flat_id = ? AND removed_at IS NULL ORDER BY joined_at, id', [$flatId]) as $m) {
        if (!is_away_on($m, $date)) {
            $ids[] = as_string($m['id']);
        }
    }

    return $ids;
}

/** @param array<string, string> $params */
function complete_cleaning_task(Ctx $ctx, array $params): Response
{
    $flatId = $ctx->flatId();
    [$task, $plan] = load_cleaning_task($ctx, $params['taskId'] ?? '');
    check_if_match($ctx->req, $task['version']);
    $doer = body_member($ctx, $ctx->req->json(), 'member_id', false) ?? $ctx->memberId();
    $today = $ctx->today();
    if ($task['last_done_on'] === $today) {
        throw new ApiError(409, 'already_done', 'This task was already done today.');
    }
    $taskId = as_string($task['id']);
    $planId = as_string($plan['id']);

    $ctx->db->tx(static function () use ($ctx, $flatId, $task, $plan, $doer, $today, $taskId, $planId): void {
        $db = $ctx->db;
        $round = as_int($db->one('SELECT round FROM cleaning_plans WHERE id = ?', [$planId])['round'] ?? $plan['round']);
        $present = home_member_ids($ctx, $flatId, $today);
        if (!in_array($doer, $present, true)) {
            $present[] = $doer;
        }
        $completionId = ulid();
        $prev = [
            'due_on' => $task['due_on'],
            'assignee_id' => $task['assignee_id'],
            'last_done_on' => $task['last_done_on'],
            'last_done_by' => $task['last_done_by'],
            'last_done_round' => $task['last_done_round'],
            'last_completion_id' => $task['last_completion_id'],
            'plan_round' => $round,
        ];
        $now = now_iso();
        $db->run(
            'INSERT INTO cleaning_completions (id, flat_id, plan_id, task_id, member_id, weight, present_ids, round, done_on, prev_state, created_by, created_at)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
            [
                $completionId, $flatId, $planId, $taskId, $doer, as_int($task['weight']),
                json_encode($present, JSON_THROW_ON_ERROR), $round, $today,
                json_encode($prev, JSON_THROW_ON_ERROR), $ctx->memberId(), $now,
            ],
        );
        $nextDue = next_due_on(task_schedule($task), $today, as_string($task['due_on']));
        $updated = $db->run(
            'UPDATE cleaning_tasks SET due_on = ?, assignee_id = NULL, last_done_on = ?, last_done_by = ?, last_done_round = ?, last_completion_id = ?,
                updated_at = ?, version = version + 1
             WHERE id = ? AND version = ?',
            [$nextDue, $today, $doer, $round, $completionId, $now, $taskId, as_int($task['version'])],
        );
        if ($updated === 0) {
            throw conflict();
        }
        if ($plan['mode'] === 'pool') {
            $open = $db->one(
                'SELECT id FROM cleaning_tasks WHERE plan_id = ? AND deleted_at IS NULL AND (last_done_round IS NULL OR last_done_round <> ?)',
                [$planId, $round],
            );
            if ($open === null) {
                $db->run('UPDATE cleaning_plans SET round = round + 1 WHERE id = ?', [$planId]);
            }
        }
        reassign_rotation($ctx, $flatId);
        audit($db, $flatId, $ctx->memberId(), 'cleaning_task.done', 'cleaning_task', $taskId, [
            'name' => $task['name'], 'by' => $doer, 'completion_id' => $completionId,
        ]);
        touch($db, $flatId, 'cleaning');
    });

    return plan_response($ctx, $planId);
}

/** @param array<string, string> $params */
function assign_cleaning_task(Ctx $ctx, array $params): Response
{
    $flatId = $ctx->flatId();
    [$task, $plan] = load_cleaning_task($ctx, $params['taskId'] ?? '');
    if ($plan['mode'] !== 'rotation') {
        throw invalid('member_id', 'Only tasks of rotation plans have someone assigned.');
    }
    check_if_match($ctx->req, $task['version']);
    $memberId = body_member($ctx, $ctx->req->json(), 'member_id', true);
    if ($memberId === null) {
        throw invalid('member_id', 'Choose who does it.');
    }
    $member = $ctx->db->one('SELECT * FROM members WHERE id = ?', [$memberId]) ?? [];
    if (is_away_on($member, max($ctx->today(), as_string($task['due_on'])))) {
        throw invalid('member_id', 'This person is away on the due date.');
    }
    $taskId = as_string($task['id']);
    $ctx->db->tx(static function () use ($ctx, $flatId, $task, $taskId, $memberId): void {
        $updated = $ctx->db->run(
            'UPDATE cleaning_tasks SET assignee_id = ?, updated_at = ?, version = version + 1 WHERE id = ? AND version = ?',
            [$memberId, now_iso(), $taskId, as_int($task['version'])],
        );
        if ($updated === 0) {
            throw conflict();
        }
        audit($ctx->db, $flatId, $ctx->memberId(), 'cleaning_task.assign', 'cleaning_task', $taskId, [
            'name' => $task['name'], 'from' => $task['assignee_id'], 'to' => $memberId,
        ]);
        touch($ctx->db, $flatId, 'cleaning');
    });

    return plan_response($ctx, as_string($plan['id']));
}

/** @param array<string, string> $params */
function undo_cleaning_completion(Ctx $ctx, array $params): Response
{
    $flatId = $ctx->flatId();
    $db = $ctx->db;
    $completion = $db->one(
        'SELECT * FROM cleaning_completions WHERE id = ? AND flat_id = ? AND undone_at IS NULL',
        [$params['completionId'] ?? '', $flatId],
    );
    if ($completion === null) {
        throw new ApiError(404, 'not_found', 'Nothing to undo.');
    }
    $completionId = as_string($completion['id']);
    [$task, $plan] = load_cleaning_task($ctx, as_string($completion['task_id']));
    if ($task['last_completion_id'] !== $completionId) {
        throw new ApiError(409, 'conflict', 'The task was done again since; only the latest can be undone.');
    }
    $prev = json_decode(as_string($completion['prev_state']), true);
    if (!is_array($prev)) {
        throw new RuntimeException('Broken completion state.');
    }
    $taskId = as_string($task['id']);
    $planId = as_string($plan['id']);
    $db->tx(static function () use ($ctx, $db, $flatId, $task, $plan, $prev, $taskId, $planId, $completionId): void {
        $now = now_iso();
        // Only while this is still the latest "done": a parallel tick wins over the undo.
        $restored = $db->run(
            'UPDATE cleaning_tasks SET due_on = ?, assignee_id = ?, last_done_on = ?, last_done_by = ?, last_done_round = ?, last_completion_id = ?,
                updated_at = ?, version = version + 1
             WHERE id = ? AND last_completion_id = ?',
            [
                $prev['due_on'] ?? $task['due_on'], $prev['assignee_id'] ?? null, $prev['last_done_on'] ?? null,
                $prev['last_done_by'] ?? null, $prev['last_done_round'] ?? null, $prev['last_completion_id'] ?? null,
                $now, $taskId, $completionId,
            ],
        );
        if ($restored === 0) {
            throw new ApiError(409, 'conflict', 'The task was done again since; only the latest can be undone.');
        }
        $db->run('UPDATE cleaning_completions SET undone_at = ? WHERE id = ?', [$now, $completionId]);
        // This "done" finished a pool round: go back to it, unless the new round has started.
        $round = as_int($db->one('SELECT round FROM cleaning_plans WHERE id = ?', [$planId])['round'] ?? $plan['round']);
        $prevRound = as_int($prev['plan_round'] ?? $round);
        if ($round > $prevRound && $db->one('SELECT id FROM cleaning_tasks WHERE plan_id = ? AND deleted_at IS NULL AND last_done_round = ?', [$planId, $round]) === null) {
            $db->run('UPDATE cleaning_plans SET round = ? WHERE id = ?', [$prevRound, $planId]);
        }
        reassign_rotation($ctx, $flatId);
        audit($db, $flatId, $ctx->memberId(), 'cleaning_task.undo', 'cleaning_task', $taskId, ['name' => $task['name'], 'completion_id' => $completionId]);
        touch($db, $flatId, 'cleaning');
    });

    return plan_response($ctx, $planId);
}

// ---------------------------------------------------------------------------- tallies (Strichliste)

/**
 * The days a tally counts now and the stretch before it (inclusive dates).
 *
 * Calendar: Monday to Sunday, or the calendar month, starting again at zero. Rolling: the last
 * 7 days (each day the same weekday a week ago drops out), or the last 4 weeks counted from
 * Monday (each Monday the week a month ago drops out).
 *
 * @return array{0: string, 1: string, 2: string, 3: string} start, end, previous start, previous end
 */
function tally_window(string $period, bool $rolling, string $today): array
{
    if ($rolling) {
        $start = $period === 'week' ? add_days($today, -6) : add_days(week_monday($today), -21);
        $length = $period === 'week' ? 7 : 28;

        return [$start, $today, add_days($start, -$length), add_days($start, -1)];
    }
    [$start, $end] = tally_period($period, $today);
    [$prevStart, $prevEnd] = tally_period($period, add_days($start, -1));

    return [$start, $end, $prevStart, $prevEnd];
}

/**
 * A calendar period: Monday to Sunday, or the calendar month.
 *
 * @return array{0: string, 1: string}
 */
function tally_period(string $period, string $date): array
{
    if ($period === 'week') {
        $start = week_monday($date);

        return [$start, add_days($start, 6)];
    }
    $start = substr($date, 0, 7) . '-01';

    return [$start, day($start)->modify('last day of this month')->format('Y-m-d')];
}

/**
 * The marks of a tally that count: not taken back, not from before its last reset.
 *
 * @param array<string, mixed> $tally
 * @return array{0: string, 1: list<string>}
 */
function tally_marks_where(array $tally, string $from, string $to): array
{
    $sql = 'tally_id = ? AND undone_at IS NULL AND done_on >= ? AND done_on <= ?';
    $args = [as_string($tally['id']), $from, $to];
    if (($tally['reset_after'] ?? null) !== null) {
        $sql .= ' AND id > ?';
        $args[] = as_string($tally['reset_after']);
    }

    return [$sql, $args];
}

/**
 * @param array<string, mixed> $tally
 * @return array<string, int> member id => strokes from $from to $to
 */
function tally_counts(Ctx $ctx, array $tally, string $from, string $to): array
{
    [$where, $args] = tally_marks_where($tally, $from, $to);
    $counts = [];
    foreach ($ctx->db->all("SELECT member_id, COUNT(*) AS n FROM tally_marks WHERE $where GROUP BY member_id", $args) as $r) {
        $counts[as_string($r['member_id'])] = as_int($r['n']);
    }

    return $counts;
}

/**
 * @param array<string, mixed> $row
 * @return array<string, mixed>
 */
function tally_json(Ctx $ctx, array $row): array
{
    $id = as_string($row['id']);
    $period = as_string($row['period']);
    $rolling = as_int($row['rolling'] ?? 1) === 1;
    [$start, $end, $prevStart, $prevEnd] = tally_window($period, $rolling, $ctx->today());
    $resetOn = $row['reset_on'] ?? null;
    $counts = tally_counts($ctx, $row, $start, $end);
    $list = [];
    foreach ($ctx->db->all('SELECT id, removed_at FROM members WHERE flat_id = ? ORDER BY joined_at, id', [as_string($row['flat_id'])]) as $m) {
        $memberId = as_string($m['id']);
        if ($m['removed_at'] === null || isset($counts[$memberId])) {
            $list[] = ['member_id' => $memberId, 'count' => $counts[$memberId] ?? 0];
        }
    }
    $previous = [];
    foreach (tally_counts($ctx, $row, $prevStart, $prevEnd) as $memberId => $n) {
        $previous[] = ['member_id' => (string) $memberId, 'count' => $n];
    }

    return [
        'id' => $id,
        'name' => as_string($row['name']),
        'period' => $period,
        'rolling' => $rolling,
        // Counting started later than the window when it was reset in it.
        'period_start' => is_string($resetOn) && $resetOn > $start ? $resetOn : $start,
        'period_end' => $end,
        'counts' => $list,
        'previous_counts' => $previous,
        'reset_on' => is_string($resetOn) ? $resetOn : null,
        'created_at' => as_string($row['created_at']),
        'updated_at' => as_string($row['updated_at']),
        'version' => as_int($row['version']),
    ];
}

/** @return array<string, mixed> */
function load_tally(Ctx $ctx, string $id): array
{
    $row = $ctx->db->one('SELECT * FROM tallies WHERE id = ? AND flat_id = ? AND deleted_at IS NULL', [$id, $ctx->flatId()]);
    if ($row === null) {
        throw new ApiError(404, 'not_found', 'Tally not found.');
    }

    return $row;
}

function create_tally(Ctx $ctx): Response
{
    $flatId = $ctx->flatId();
    $body = $ctx->req->json();
    $name = (string) body_name($body, 'name', 60, true);
    $period = body_enum($body, 'period', TALLY_PERIODS);
    $rolling = body_bool($body, 'rolling', true);
    $id = ulid();
    $ctx->db->tx(static function () use ($ctx, $flatId, $id, $name, $period, $rolling): void {
        $db = $ctx->db;
        $count = as_int($db->one('SELECT COUNT(*) AS n FROM tallies WHERE flat_id = ? AND deleted_at IS NULL', [$flatId])['n'] ?? 0);
        if ($count >= TALLY_MAX) {
            throw invalid('name', 'A flat can have at most ' . TALLY_MAX . ' tally lists.');
        }
        $now = now_iso();
        $db->run(
            'INSERT INTO tallies (id, flat_id, name, period, rolling, created_by, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
            [$id, $flatId, $name, $period, $rolling ? 1 : 0, $ctx->memberId(), $now, $now],
        );
        audit($db, $flatId, $ctx->memberId(), 'tally.create', 'tally', $id, ['name' => $name, 'period' => $period, 'rolling' => $rolling]);
        touch($db, $flatId, 'cleaning');
    });

    return new Response(201, tally_json($ctx, load_tally($ctx, $id)));
}

/** @param array<string, string> $params */
function update_tally(Ctx $ctx, array $params): Response
{
    $flatId = $ctx->flatId();
    $row = load_tally($ctx, $params['tallyId'] ?? '');
    $id = as_string($row['id']);
    check_if_match($ctx->req, $row['version']);
    $body = $ctx->req->json();
    $name = (string) body_name($body, 'name', 60, true);
    $period = body_enum($body, 'period', TALLY_PERIODS);
    // Older apps don't send it: they keep what the tally has.
    $rolling = body_bool($body, 'rolling', as_int($row['rolling']) === 1);
    $ctx->db->tx(static function () use ($ctx, $flatId, $row, $id, $name, $period, $rolling): void {
        $updated = $ctx->db->run(
            'UPDATE tallies SET name = ?, period = ?, rolling = ?, updated_at = ?, version = version + 1 WHERE id = ? AND version = ?',
            [$name, $period, $rolling ? 1 : 0, now_iso(), $id, as_int($row['version'])],
        );
        if ($updated === 0) {
            throw conflict();
        }
        audit($ctx->db, $flatId, $ctx->memberId(), 'tally.update', 'tally', $id, ['name' => $name, 'period' => $period, 'rolling' => $rolling]);
        touch($ctx->db, $flatId, 'cleaning');
    });

    return new Response(200, tally_json($ctx, load_tally($ctx, $id)));
}

/** @param array<string, string> $params */
function delete_tally(Ctx $ctx, array $params): Response
{
    $flatId = $ctx->flatId();
    $row = load_tally($ctx, $params['tallyId'] ?? '');
    $id = as_string($row['id']);
    check_if_match($ctx->req, $row['version']);
    $ctx->db->tx(static function () use ($ctx, $flatId, $row, $id): void {
        $now = now_iso();
        $updated = $ctx->db->run(
            'UPDATE tallies SET deleted_at = ?, updated_at = ?, version = version + 1 WHERE id = ? AND version = ?',
            [$now, $now, $id, as_int($row['version'])],
        );
        if ($updated === 0) {
            throw conflict();
        }
        audit($ctx->db, $flatId, $ctx->memberId(), 'tally.delete', 'tally', $id, ['name' => $row['name']]);
        touch($ctx->db, $flatId, 'cleaning');
    });

    return new Response(204);
}

/**
 * Starts the counts again at zero for everyone. The strokes stay in the database (and
 * in the audit trail) but no longer count, also not as the period before.
 *
 * @param array<string, string> $params
 */
function reset_tally(Ctx $ctx, array $params): Response
{
    $flatId = $ctx->flatId();
    $row = load_tally($ctx, $params['tallyId'] ?? '');
    $id = as_string($row['id']);
    check_if_match($ctx->req, $row['version']);
    $ctx->db->tx(static function () use ($ctx, $flatId, $row, $id): void {
        $now = now_iso();
        $updated = $ctx->db->run(
            'UPDATE tallies SET reset_after = ?, reset_on = ?, updated_at = ?, version = version + 1 WHERE id = ? AND version = ?',
            [ulid(), $ctx->today(), $now, $id, as_int($row['version'])],
        );
        if ($updated === 0) {
            throw conflict();
        }
        audit($ctx->db, $flatId, $ctx->memberId(), 'tally.reset', 'tally', $id, ['name' => $row['name']]);
        touch($ctx->db, $flatId, 'cleaning');
    });

    return new Response(200, tally_json($ctx, load_tally($ctx, $id)));
}

/** @param array<string, string> $params */
function add_tally_mark(Ctx $ctx, array $params): Response
{
    $flatId = $ctx->flatId();
    $row = load_tally($ctx, $params['tallyId'] ?? '');
    $id = as_string($row['id']);
    $memberId = body_member($ctx, $ctx->req->json(), 'member_id', false) ?? $ctx->memberId();
    $markId = ulid();
    $ctx->db->tx(static function () use ($ctx, $flatId, $id, $memberId, $markId): void {
        $ctx->db->run(
            'INSERT INTO tally_marks (id, flat_id, tally_id, member_id, done_on, created_by, created_at) VALUES (?, ?, ?, ?, ?, ?, ?)',
            [$markId, $flatId, $id, $memberId, $ctx->today(), $ctx->memberId(), now_iso()],
        );
        touch($ctx->db, $flatId, 'cleaning');
    });

    return new Response(201, ['mark_id' => $markId, 'tally' => tally_json($ctx, $row)]);
}

/**
 * Takes back the latest stroke of `member_id` (default the caller) in the
 * counted window: the minus button, for a tap too many.
 *
 * @param array<string, string> $params
 */
function remove_tally_mark(Ctx $ctx, array $params): Response
{
    $flatId = $ctx->flatId();
    $row = load_tally($ctx, $params['tallyId'] ?? '');
    $memberId = body_member($ctx, $ctx->req->json(), 'member_id', false) ?? $ctx->memberId();
    [$start, $end] = tally_window(as_string($row['period']), as_int($row['rolling']) === 1, $ctx->today());
    [$where, $args] = tally_marks_where($row, $start, $end);
    $mark = $ctx->db->one(
        "SELECT id FROM tally_marks WHERE $where AND member_id = ? ORDER BY created_at DESC, id DESC LIMIT 1",
        [...$args, $memberId],
    );
    if ($mark === null) {
        throw new ApiError(404, 'not_found', 'No stroke to take back this period.');
    }
    $ctx->db->tx(static function () use ($ctx, $flatId, $mark): void {
        $ctx->db->run('UPDATE tally_marks SET undone_at = ? WHERE id = ?', [now_iso(), $mark['id']]);
        touch($ctx->db, $flatId, 'cleaning');
    });

    return new Response(200, tally_json($ctx, $row));
}

// ============================================================================ flat info transfer (vault)

// The server relays ciphertext between members' devices and never sees the flat info
// (docs/PROTOCOL-vault.md). Keys and boxes are base64url without padding.

const VAULT_TTL_SECONDS = 86400;
const VAULT_ADDRESS_BOX_MAX = 1024;
const VAULT_INFO_BOX_MAX = 262144;
/** AES-GCM: a 12-byte nonce and a 16-byte tag around at least one byte. */
const VAULT_BOX_MIN = 29;
const VAULT_MAX_RECIPIENTS = 50;
const VAULT_REQUESTS_PER_HOUR = 10;
/**
 * Envelopes kept per sender (member) and receiving device; older ones go. Each is a whole copy,
 * so the newest matter; a few allow for a rotation (one under the old key, then the new one).
 */
const VAULT_PENDING_PER_SENDER = 5;

/** Decodes canonical base64url without padding; null unless it is $min..$max bytes. */
function b64url_bytes(mixed $raw, int $min, int $max): ?string
{
    if (!is_string($raw) || $raw === '' || strlen($raw) > intdiv($max * 4 + 2, 3) || preg_match('/^[A-Za-z0-9_-]+$/', $raw) !== 1) {
        return null;
    }
    $bytes = base64_decode(strtr($raw, '-_', '+/'), true);
    if ($bytes === false || strlen($bytes) < $min || strlen($bytes) > $max) {
        return null;
    }

    // Only the canonical spelling, so one key has one string.
    return rtrim(strtr(base64_encode($bytes), '+/', '-_'), '=') === $raw ? $bytes : null;
}

/** An X25519 public key: 32 bytes. */
function body_key(mixed $raw, string $field): string
{
    if (b64url_bytes($raw, 32, 32) === null) {
        throw invalid($field, "$field must be a 32-byte key as base64url.");
    }

    return as_string($raw);
}

/**
 * Sealed boxes for other devices of the flat: [{device_id, ephemeral, box}], at most one per device.
 *
 * @return list<array{device_id: string, ephemeral: string, box: string}>
 */
function body_boxes(Ctx $ctx, mixed $raw, string $field, int $maxBytes, ?string $ownDeviceId): array
{
    if (!is_array($raw) || !array_is_list($raw) || count($raw) > VAULT_MAX_RECIPIENTS) {
        throw invalid($field, "$field must be a list of at most " . VAULT_MAX_RECIPIENTS . ' items.');
    }
    $devices = [];
    foreach ($ctx->db->all('SELECT id FROM vault_devices WHERE flat_id = ?', [$ctx->flatId()]) as $row) {
        $devices[as_string($row['id'])] = true;
    }
    $out = [];
    $seen = [];
    foreach ($raw as $item) {
        if (!is_array($item)) {
            throw invalid($field, "Each of $field must be an object.");
        }
        $deviceId = as_string($item['device_id'] ?? null);
        if (!isset($devices[$deviceId]) || $deviceId === $ownDeviceId || isset($seen[$deviceId])) {
            throw invalid($field, "Each of $field must be for another device of this flat, once.");
        }
        $seen[$deviceId] = true;
        $box = $item['box'] ?? null;
        if (b64url_bytes($box, VAULT_BOX_MIN, $maxBytes) === null) {
            throw invalid($field, "A box must be base64url, at most $maxBytes bytes.");
        }
        $out[] = [
            'device_id' => $deviceId,
            'ephemeral' => body_key($item['ephemeral'] ?? null, 'ephemeral'),
            'box' => as_string($box),
        ];
    }

    return $out;
}

/** The hash of the caller's member token (Ctx::member() has checked it). */
function caller_token_hash(Ctx $ctx): string
{
    $ctx->member();
    preg_match('/^Bearer\s+(\S+)$/i', $ctx->req->header('authorization') ?? '', $m);

    return token_hash($m[1] ?? '');
}

/**
 * The device registered with the caller's token, or null.
 *
 * @return array<string, mixed>|null
 */
function own_device(Ctx $ctx): ?array
{
    return $ctx->db->one('SELECT * FROM vault_devices WHERE token_hash = ?', [caller_token_hash($ctx)]);
}

function own_device_id(Ctx $ctx): ?string
{
    $own = own_device($ctx);

    return $own === null ? null : as_string($own['id']);
}

/** Deletes a request with its boxes. */
function delete_vault_request(Db $db, string $requestId): void
{
    $db->run('DELETE FROM vault_request_boxes WHERE request_id = ?', [$requestId]);
    $db->run('DELETE FROM vault_requests WHERE id = ?', [$requestId]);
}

/** Deletes a device with everything addressed to it or asked from it. */
function delete_vault_device(Db $db, string $deviceId): void
{
    foreach ($db->all('SELECT id FROM vault_requests WHERE device_id = ?', [$deviceId]) as $r) {
        delete_vault_request($db, as_string($r['id']));
    }
    $db->run('DELETE FROM vault_request_boxes WHERE device_id = ?', [$deviceId]);
    $db->run('DELETE FROM vault_envelopes WHERE device_id = ?', [$deviceId]);
    $db->run('DELETE FROM vault_devices WHERE id = ?', [$deviceId]);
}

/** Removes a member's device keys (they left or were removed). Returns whether there were any. */
function delete_member_devices(Db $db, string $memberId): bool
{
    $rows = $db->all('SELECT id FROM vault_devices WHERE member_id = ?', [$memberId]);
    foreach ($rows as $row) {
        delete_vault_device($db, as_string($row['id']));
    }

    return $rows !== [];
}

/** Drops the flat's expired requests (with their boxes) and envelopes. */
function purge_vault(Db $db, string $flatId): void
{
    $now = now_iso();
    $db->tx(static function () use ($db, $flatId, $now): void {
        foreach ($db->all('SELECT id FROM vault_requests WHERE flat_id = ? AND expires_at <= ?', [$flatId, $now]) as $r) {
            delete_vault_request($db, as_string($r['id']));
        }
        $db->run(
            'DELETE FROM vault_envelopes WHERE expires_at <= ? AND device_id IN (SELECT id FROM vault_devices WHERE flat_id = ?)',
            [$now, $flatId],
        );
    });
}

function vault_expiry(): string
{
    return gmdate('Y-m-d\TH:i:s\Z', time() + VAULT_TTL_SECONDS);
}

/** Registers or replaces the key of the caller's device (one per member token). */
function put_vault_device(Ctx $ctx): Response
{
    $pubkey = body_key($ctx->req->json()['pubkey'] ?? null, 'pubkey');
    $flatId = $ctx->flatId();
    $id = $ctx->db->tx(static function () use ($ctx, $flatId, $pubkey): string {
        $own = own_device($ctx);
        if ($own !== null && $own['pubkey'] === $pubkey) {
            return as_string($own['id']);
        }
        if ($ctx->db->one('SELECT id FROM vault_devices WHERE flat_id = ? AND pubkey = ?', [$flatId, $pubkey]) !== null) {
            throw new ApiError(409, 'key_taken', 'Another device of this flat has this key. Make a new one.');
        }
        // A new key is a new device: what was sealed to the old key can't be opened any more.
        if ($own !== null) {
            delete_vault_device($ctx->db, as_string($own['id']));
        }
        $id = ulid();
        $ctx->db->run(
            'INSERT INTO vault_devices (id, flat_id, member_id, token_hash, pubkey, created_at) VALUES (?, ?, ?, ?, ?, ?)',
            [$id, $flatId, $ctx->memberId(), caller_token_hash($ctx), $pubkey, now_iso()],
        );
        touch($ctx->db, $flatId, 'vault');

        return $id;
    });

    return new Response(200, ['device_id' => $id]);
}

/** The flatmates' other devices, to seal boxes to. */
function list_vault_devices(Ctx $ctx): Response
{
    $rows = $ctx->db->all(
        'SELECT d.id, d.member_id, d.pubkey FROM vault_devices d JOIN members m ON m.id = d.member_id
         WHERE d.flat_id = ? AND m.removed_at IS NULL AND d.id <> ? ORDER BY d.created_at, d.id',
        [$ctx->flatId(), own_device_id($ctx) ?? ''],
    );

    return new Response(200, ['devices' => array_map(static fn(array $r): array => [
        'device_id' => as_string($r['id']),
        'member_id' => as_string($r['member_id']),
        'pubkey' => as_string($r['pubkey']),
    ], $rows)]);
}

/**
 * Asks the flatmates' devices for the flat info: with address boxes from a new device, or
 * without any ("Get latest", answered by devices that already trust this one).
 */
function create_vault_request(Ctx $ctx): Response
{
    $deviceId = own_device_id($ctx)
        ?? throw new ApiError(409, 'no_device', 'Register this device first (PUT /v1/vault/device).');
    $boxes = body_boxes($ctx, $ctx->req->json()['boxes'] ?? [], 'boxes', VAULT_ADDRESS_BOX_MAX, $deviceId);
    if (!rate_limit($ctx->db, 'vault-request:' . $ctx->memberId(), VAULT_REQUESTS_PER_HOUR, 3600)) {
        throw too_many();
    }
    $flatId = $ctx->flatId();
    $id = ulid();
    $expires = vault_expiry();
    $ctx->db->tx(static function () use ($ctx, $flatId, $deviceId, $boxes, $id, $expires): void {
        // One request per device: a new one replaces the last.
        foreach ($ctx->db->all('SELECT id FROM vault_requests WHERE device_id = ?', [$deviceId]) as $old) {
            delete_vault_request($ctx->db, as_string($old['id']));
        }
        $ctx->db->run(
            "INSERT INTO vault_requests (id, flat_id, device_id, status, created_at, expires_at) VALUES (?, ?, ?, 'open', ?, ?)",
            [$id, $flatId, $deviceId, now_iso(), $expires],
        );
        foreach ($boxes as $b) {
            $ctx->db->run(
                'INSERT INTO vault_request_boxes (request_id, device_id, ephemeral, box) VALUES (?, ?, ?, ?)',
                [$id, $b['device_id'], $b['ephemeral'], $b['box']],
            );
        }
        touch($ctx->db, $flatId, 'vault');
    });

    return new Response(201, ['id' => $id, 'expires_at' => $expires]);
}

/**
 * Open requests of the flatmates' devices (each with the box sealed to this device, if any),
 * and this device's own request with its status.
 */
function list_vault_requests(Ctx $ctx): Response
{
    $flatId = $ctx->flatId();
    purge_vault($ctx->db, $flatId);
    $ownId = own_device_id($ctx) ?? '';
    $rows = $ctx->db->all(
        "SELECT r.*, d.member_id, d.pubkey, b.ephemeral, b.box FROM vault_requests r
         JOIN vault_devices d ON d.id = r.device_id
         LEFT JOIN vault_request_boxes b ON b.request_id = r.id AND b.device_id = ?
         WHERE r.flat_id = ? AND (r.status = 'open' OR r.device_id = ?)
         ORDER BY r.created_at, r.id",
        [$ownId, $flatId, $ownId],
    );

    return new Response(200, ['requests' => array_map(static fn(array $r): array => [
        'id' => as_string($r['id']),
        'member_id' => as_string($r['member_id']),
        'device_id' => as_string($r['device_id']),
        'pubkey' => as_string($r['pubkey']),
        'status' => as_string($r['status']),
        'closed_by' => $r['closed_by'] === null ? null : as_string($r['closed_by']),
        'ephemeral' => $r['ephemeral'] === null ? null : as_string($r['ephemeral']),
        'box' => $r['box'] === null ? null : as_string($r['box']),
        'created_at' => as_string($r['created_at']),
        'expires_at' => as_string($r['expires_at']),
    ], $rows)]);
}

/** @return array<string, mixed> a request of the flat that hasn't expired */
function vault_request_row(Ctx $ctx, string $requestId): array
{
    $row = $ctx->db->one(
        'SELECT * FROM vault_requests WHERE id = ? AND flat_id = ? AND expires_at > ?',
        [$requestId, $ctx->flatId(), now_iso()],
    );

    return $row ?? throw new ApiError(404, 'not_found', 'Request not found.');
}

/** Closes an open request: its address boxes go, the requester sees the status. */
function close_vault_request(Ctx $ctx, string $requestId, string $status): void
{
    $ctx->db->run('DELETE FROM vault_request_boxes WHERE request_id = ?', [$requestId]);
    $ctx->db->run(
        "UPDATE vault_requests SET status = ?, closed_by = ? WHERE id = ? AND status = 'open'",
        [$status, $ctx->memberId(), $requestId],
    );
}

/** @param array<string, string> $params */
function decline_vault_request(Ctx $ctx, array $params): Response
{
    $row = vault_request_row($ctx, $params['requestId'] ?? '');
    if ($row['device_id'] === own_device_id($ctx)) {
        throw new ApiError(409, 'own_request', 'Cancel your own request instead.');
    }
    if ($row['status'] !== 'open') {
        throw new ApiError(409, 'request_closed', 'This request was already answered or declined.');
    }
    $ctx->db->tx(static function () use ($ctx, $row): void {
        close_vault_request($ctx, as_string($row['id']), 'declined');
        touch($ctx->db, $ctx->flatId(), 'vault');
    });

    return new Response(204);
}

/**
 * The requester cancels their request, or clears it once it was answered or declined.
 *
 * @param array<string, string> $params
 */
function cancel_vault_request(Ctx $ctx, array $params): Response
{
    $row = vault_request_row($ctx, $params['requestId'] ?? '');
    if ($row['device_id'] !== own_device_id($ctx)) {
        throw new ApiError(404, 'not_found', 'Request not found.');
    }
    $ctx->db->tx(static function () use ($ctx, $row): void {
        delete_vault_request($ctx->db, as_string($row['id']));
        touch($ctx->db, $ctx->flatId(), 'vault');
    });

    return new Response(204);
}

/** Sends the flat info to devices: a push after a change, or the answer to a request. */
function send_vault_envelopes(Ctx $ctx): Response
{
    $body = $ctx->req->json();
    $envelopes = body_boxes($ctx, $body['envelopes'] ?? null, 'envelopes', VAULT_INFO_BOX_MAX, own_device_id($ctx));
    if ($envelopes === []) {
        throw invalid('envelopes', 'envelopes must not be empty.');
    }
    $requestId = $body['request_id'] ?? null;
    if ($requestId !== null && !is_string($requestId)) {
        throw invalid('request_id', 'request_id must be a string.');
    }
    $request = $requestId === null ? null : vault_request_row($ctx, $requestId);
    $flatId = $ctx->flatId();
    $ctx->db->tx(static function () use ($ctx, $flatId, $envelopes, $request): void {
        $now = now_iso();
        $expires = vault_expiry();
        foreach ($envelopes as $e) {
            $ctx->db->run(
                'INSERT INTO vault_envelopes (id, device_id, from_member_id, ephemeral, box, created_at, expires_at) VALUES (?, ?, ?, ?, ?, ?, ?)',
                [ulid(), $e['device_id'], $ctx->memberId(), $e['ephemeral'], $e['box'], $now, $expires],
            );
            // Bounded storage: one member can't pile up copies for a device.
            $old = $ctx->db->all(
                'SELECT id FROM vault_envelopes WHERE device_id = ? AND from_member_id = ? ORDER BY created_at DESC, id DESC',
                [$e['device_id'], $ctx->memberId()],
            );
            foreach (array_slice($old, VAULT_PENDING_PER_SENDER) as $row) {
                $ctx->db->run('DELETE FROM vault_envelopes WHERE id = ?', [as_string($row['id'])]);
            }
        }
        // Several flatmates may answer the same request; the first one closes it.
        if ($request !== null) {
            close_vault_request($ctx, as_string($request['id']), 'answered');
        }
        touch($ctx->db, $flatId, 'vault');
    });

    return new Response(204);
}

/** Envelopes for the caller's device, oldest first. */
function list_vault_envelopes(Ctx $ctx): Response
{
    purge_vault($ctx->db, $ctx->flatId());
    $ownId = own_device_id($ctx);
    $rows = $ownId === null ? [] : $ctx->db->all(
        'SELECT * FROM vault_envelopes WHERE device_id = ? ORDER BY created_at, id',
        [$ownId],
    );

    return new Response(200, ['envelopes' => array_map(static fn(array $r): array => [
        'id' => as_string($r['id']),
        'from_member_id' => as_string($r['from_member_id']),
        'ephemeral' => as_string($r['ephemeral']),
        'box' => as_string($r['box']),
        'created_at' => as_string($r['created_at']),
    ], $rows)]);
}

/**
 * Deletes an envelope once it was opened.
 *
 * @param array<string, string> $params
 */
function delete_vault_envelope(Ctx $ctx, array $params): Response
{
    $ownId = own_device_id($ctx);
    $deleted = $ownId === null ? 0 : $ctx->db->run(
        'DELETE FROM vault_envelopes WHERE id = ? AND device_id = ?',
        [$params['envelopeId'] ?? '', $ownId],
    );
    if ($deleted === 0) {
        throw new ApiError(404, 'not_found', 'Envelope not found.');
    }

    return new Response(204);
}

// ============================================================================ backup

const BACKUP_FORMAT = 'flatzhare-backup';
const BACKUP_VERSION = 1;
/** Caps on what one backup may hold; well above what a flat ever has. */
const BACKUP_MAX_MEMBERS = 200;
const BACKUP_MAX_TODOS = 2_000;
const BACKUP_MAX_MONEY_ROWS = 20_000;
const BACKUP_MAX_FIXED_COSTS = 200;

/**
 * Everything members typed in, as a file they can keep or load into another flat: the flat's name,
 * who lives there, open to-dos, cleaning plans and tallies, and the money (expenses with their
 * shares, settlements, fixed costs and their split). No histories (done to-dos, cleaning
 * completions, tally marks, the change log) and no flat info, which only phones hold.
 */
function get_backup(Ctx $ctx): Response
{
    $flatId = $ctx->flatId();
    $db = $ctx->db;
    $flat = $db->one('SELECT * FROM flats WHERE id = ?', [$flatId]);
    if ($flat === null) {
        throw new ApiError(404, 'not_found', 'Flat not found.');
    }
    $str = static fn(mixed $v): ?string => $v === null ? null : as_string($v);
    $used = [];
    $ref = static function (mixed $id) use (&$used): string {
        $id = as_string($id);
        $used[$id] = true;

        return $id;
    };

    $todos = [];
    $open = $db->all('SELECT * FROM todos WHERE flat_id = ? AND done_at IS NULL', [$flatId]);
    foreach (sort_todos($open, (int) floor(microtime(true) * 1000)) as $t) {
        $todos[] = [
            'text' => as_string($t['text']),
            'priority' => as_int($t['priority']) === 1,
            'created_by' => $t['created_by'] === null ? null : $ref($t['created_by']),
        ];
    }

    $plans = [];
    foreach ($db->all('SELECT * FROM cleaning_plans WHERE flat_id = ? AND deleted_at IS NULL ORDER BY created_at, id', [$flatId]) as $p) {
        $tasks = [];
        foreach ($db->all('SELECT * FROM cleaning_tasks WHERE plan_id = ? AND deleted_at IS NULL ORDER BY position, id', [$p['id']]) as $t) {
            $s = task_schedule($t);
            $tasks[] = [
                'name' => as_string($t['name']),
                'small' => as_int($t['weight']) === TASK_WEIGHT_SMALL,
                'weekday' => $s->weekday,
                'interval_days' => $s->intervalDays,
            ];
        }
        $plans[] = ['name' => as_string($p['name']), 'mode' => as_string($p['mode']), 'tasks' => $tasks];
    }
    $tallies = array_map(static fn(array $t): array => [
        'name' => as_string($t['name']),
        'period' => as_string($t['period']),
        'rolling' => as_int($t['rolling'] ?? 1) === 1,
    ], $db->all('SELECT * FROM tallies WHERE flat_id = ? AND deleted_at IS NULL ORDER BY created_at, id', [$flatId]));

    $shares = [];
    foreach (
        $db->all(
            'SELECT s.* FROM expense_shares s JOIN expenses e ON e.id = s.expense_id
             WHERE e.flat_id = ? AND e.deleted_at IS NULL ORDER BY s.member_id',
            [$flatId],
        ) as $s
    ) {
        $shares[as_string($s['expense_id'])][] = ['member_id' => $ref($s['member_id']), 'share_cents' => as_int($s['share_cents'])];
    }
    $expenses = [];
    foreach ($db->all('SELECT * FROM expenses WHERE flat_id = ? AND deleted_at IS NULL ORDER BY spent_on, created_at, id', [$flatId]) as $e) {
        $expenses[] = [
            'title' => as_string($e['title']),
            'amount_cents' => as_int($e['amount_cents']),
            'paid_by' => $ref($e['paid_by']),
            'spent_on' => as_string($e['spent_on']),
            'shares' => $shares[as_string($e['id'])] ?? [],
            'created_at' => as_string($e['created_at']),
        ];
    }
    $settlements = [];
    foreach ($db->all('SELECT * FROM settlements WHERE flat_id = ? AND deleted_at IS NULL ORDER BY created_at, id', [$flatId]) as $s) {
        $settlements[] = [
            'from_id' => $ref($s['from_id']),
            'to_id' => $ref($s['to_id']),
            'amount_cents' => as_int($s['amount_cents']),
            'created_at' => as_string($s['created_at']),
        ];
    }
    $fixedCosts = [];
    foreach ($db->all('SELECT * FROM fixed_costs WHERE flat_id = ? AND deleted_at IS NULL ORDER BY created_at, id', [$flatId]) as $c) {
        $fixedCosts[] = [
            'title' => as_string($c['title']),
            'amount_cents' => as_int($c['amount_cents']),
            'interval' => (string) array_search(as_int($c['interval_months']), INTERVAL_MONTHS, true),
            'paid_by' => as_string($c['paid_by']) === '' ? null : $ref($c['paid_by']),
            'split_equally' => as_bool($c['split_equally']),
            'active' => as_bool($c['active']),
            'start_month' => $str($c['start_month']),
        ];
    }
    $splitRow = $db->one('SELECT * FROM fixed_splits WHERE flat_id = ?', [$flatId]);
    $split = $splitRow === null ? null : decode_json_object($splitRow['split']);
    foreach ($split['members'] ?? [] as $m) {
        if (is_array($m) && isset($m['member_id'])) {
            $ref($m['member_id']);
        }
    }

    $members = [];
    foreach ($db->all('SELECT * FROM members WHERE flat_id = ? ORDER BY joined_at, id', [$flatId]) as $m) {
        $id = as_string($m['id']);
        $left = $m['removed_at'] !== null;
        if (!$left || isset($used[$id])) {
            $members[] = ['id' => $id, 'name' => as_string($m['name']), 'left' => $left];
        }
    }

    return new Response(200, [
        'format' => BACKUP_FORMAT,
        'version' => BACKUP_VERSION,
        'exported_at' => now_iso(),
        'flat' => ['name' => as_string($flat['name'])],
        'members' => $members,
        'todos' => $todos,
        'cleaning' => ['plans' => $plans, 'tallies' => $tallies],
        'money' => [
            'expenses' => $expenses,
            'settlements' => $settlements,
            'fixed_costs' => $fixedCosts,
            'fixed_split' => [
                'split' => $split ?? ['mode' => 'equal', 'equal_share_pct' => 50, 'total_area_m2' => null, 'members' => []],
                'buffer_cents' => $splitRow === null ? 0 : as_int($splitRow['buffer_cents']),
            ],
        ],
    ]);
}

/**
 * A list field of the backup ($max items at most), each item an object.
 *
 * @param array<string, mixed> $body
 * @return list<array<string, mixed>>
 */
function backup_list(array $body, string $field, int $max): array
{
    $value = $body[$field] ?? [];
    if (!is_array($value) || !array_is_list($value)) {
        throw invalid($field, "$field must be a list.");
    }
    if (count($value) > $max) {
        throw invalid($field, "$field can have at most $max items.");
    }
    foreach ($value as $i => $item) {
        if (!is_array($item) || ($item !== [] && array_is_list($item))) {
            throw invalid("{$field}[$i]", 'Each item must be an object.');
        }
    }

    /** @var list<array<string, mixed>> $value */
    return $value;
}

/**
 * An object field of the backup, or [] when it is missing.
 *
 * @param array<string, mixed> $body
 * @return array<string, mixed>
 */
function backup_object(array $body, string $field): array
{
    $value = $body[$field] ?? [];
    if (!is_array($value) || ($value !== [] && array_is_list($value))) {
        throw invalid($field, "$field must be an object.");
    }

    /** @var array<string, mixed> $value */
    return $value;
}

/**
 * A member id the backup refers to; it must be one of the backup's members.
 *
 * @param array<string, mixed> $body
 * @param array<string, mixed> $members the backup's members by id
 */
function backup_member(array $body, string $field, array $members): string
{
    $value = $body[$field] ?? null;
    if (!is_string($value) || !isset($members[$value])) {
        throw invalid($field, "$field must be one of the backup's members.");
    }

    return $value;
}

/** A date-time from the backup, in UTC to the second like created_at; $fallback when it is missing or not one. */
function backup_time(mixed $value, string $fallback): string
{
    if (is_string($value) && preg_match('/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d+)?(Z|[+-]\d{2}:\d{2})$/', $value) === 1) {
        try {
            return gmdate('Y-m-d\\TH:i:s\\Z', intdiv(iso_ms($value), 1000));
        } catch (\Exception) {
        }
    }

    return $fallback;
}

/**
 * Checks a whole backup before anything is written; member ids are still the backup's own.
 *
 * @param array<string, mixed> $body
 * @return array<string, mixed> the parts to restore
 */
function backup_input(Ctx $ctx, array $body): array
{
    if (($body['format'] ?? null) !== BACKUP_FORMAT) {
        throw invalid('format', 'This is not a Flatzhare backup.');
    }
    $version = $body['version'] ?? null;
    if (!is_int($version) || $version < 1 || $version > BACKUP_VERSION) {
        throw invalid('version', 'This backup is from a newer Flatzhare. Update the server first.');
    }
    $flatName = body_name(backup_object($body, 'flat'), 'name', 40, false);

    $members = [];
    $keys = [];
    foreach (backup_list($body, 'members', BACKUP_MAX_MEMBERS) as $i => $m) {
        $members[] = within("members[$i]", static function () use ($m, &$keys): array {
            $id = $m['id'] ?? null;
            if (!is_string($id) || $id === '' || strlen($id) > 64 || isset($keys[$id])) {
                throw invalid('id', 'Each member needs its own id.');
            }
            $keys[$id] = true;

            return ['id' => $id, 'name' => (string) body_name($m, 'name', 40, true), 'left' => body_bool($m, 'left', false)];
        });
    }
    $byId = array_column($members, null, 'id');
    $current = array_filter($members, static fn(array $m): bool => !$m['left']);
    $names = array_map(static fn(array $m): string => name_key($m['name']), $current);
    if (count(array_unique($names)) !== count($names)) {
        throw invalid('members', 'Two members have the same name.');
    }

    $todos = [];
    foreach (backup_list($body, 'todos', BACKUP_MAX_TODOS) as $i => $t) {
        $todos[] = within("todos[$i]", static fn(): array => [
            'text' => (string) body_name($t, 'text', 500, true),
            'priority' => body_bool($t, 'priority', false),
            'created_by' => ($t['created_by'] ?? null) === null ? null : backup_member($t, 'created_by', $byId),
        ]);
    }

    $cleaning = backup_object($body, 'cleaning');
    $plans = [];
    foreach (backup_list($cleaning, 'plans', CLEANING_MAX_PLANS) as $i => $p) {
        $plans[] = within("cleaning.plans[$i]", static function () use ($ctx, $p): array {
            unset($p['id']);
            if (is_array($p['tasks'] ?? null)) {
                $p['tasks'] = array_map(
                    static fn(mixed $t): mixed => is_array($t) ? array_diff_key($t, ['id' => 0, 'next_due' => 0]) : $t,
                    $p['tasks'],
                );
            }

            return cleaning_plan_input($ctx, $p, []);
        });
    }
    $tallies = [];
    foreach (backup_list($cleaning, 'tallies', TALLY_MAX) as $i => $t) {
        $tallies[] = within("cleaning.tallies[$i]", static fn(): array => [
            'name' => (string) body_name($t, 'name', 60, true),
            'period' => body_enum($t, 'period', TALLY_PERIODS),
            'rolling' => body_bool($t, 'rolling', true),
        ]);
    }

    $money = backup_object($body, 'money');
    $now = now_iso();
    $expenses = [];
    foreach (backup_list($money, 'expenses', BACKUP_MAX_MONEY_ROWS) as $i => $e) {
        $expenses[] = within("money.expenses[$i]", static function () use ($e, $byId, $now): array {
            $amount = body_cents($e, 'amount_cents');
            $spentOn = body_date($e, 'spent_on');
            if ($spentOn === null) {
                throw invalid('spent_on', 'spent_on is required.');
            }
            $shares = [];
            foreach (backup_list($e, 'shares', BACKUP_MAX_MEMBERS) as $j => $s) {
                $id = within("shares[$j]", static fn(): string => backup_member($s, 'member_id', $byId));
                $cents = $s['share_cents'] ?? null;
                if (!is_int($cents) || $cents < 0 || isset($shares[$id])) {
                    throw invalid("shares[$j]", 'Each share needs a member (once) and whole cents, 0 or more.');
                }
                $shares[$id] = $cents;
            }
            if ($shares === [] || array_sum($shares) !== $amount) {
                throw invalid('shares', 'The shares must add up to the amount.');
            }

            return [
                'title' => (string) body_name($e, 'title', 120, true),
                'amount' => $amount,
                'paid_by' => backup_member($e, 'paid_by', $byId),
                'spent_on' => $spentOn,
                'shares' => $shares,
                'created_at' => backup_time($e['created_at'] ?? null, $now),
            ];
        });
    }
    $settlements = [];
    foreach (backup_list($money, 'settlements', BACKUP_MAX_MONEY_ROWS) as $i => $s) {
        $settlements[] = within("money.settlements[$i]", static function () use ($s, $byId, $now): array {
            $from = backup_member($s, 'from_id', $byId);
            $to = backup_member($s, 'to_id', $byId);
            if ($from === $to) {
                throw invalid('to_id', 'A member cannot pay themselves.');
            }

            return [
                'from' => $from,
                'to' => $to,
                'amount' => body_cents($s, 'amount_cents'),
                'created_at' => backup_time($s['created_at'] ?? null, $now),
            ];
        });
    }
    $month = substr($ctx->today(), 0, 7);
    $fixedCosts = [];
    foreach (backup_list($money, 'fixed_costs', BACKUP_MAX_FIXED_COSTS) as $i => $c) {
        $fixedCosts[] = within("money.fixed_costs[$i]", static function () use ($c, $byId, $month): array {
            $start = $c['start_month'] ?? null;

            return [
                'title' => (string) body_name($c, 'title', 120, true),
                'amount' => body_cents($c, 'amount_cents'),
                'interval' => INTERVAL_MONTHS[body_interval($c, 'interval')],
                'paid_by' => in_array($c['paid_by'] ?? null, [null, ''], true) ? '' : backup_member($c, 'paid_by', $byId),
                'equally' => body_bool($c, 'split_equally', false),
                'active' => body_bool($c, 'active', true),
                'start_month' => is_string($start) && preg_match('/^\d{4}-(0[1-9]|1[0-2])$/', $start) === 1 ? $start : $month,
            ];
        });
    }
    $fixedSplit = backup_object($money, 'fixed_split');
    $split = $fixedSplit['split'] ?? null;
    if ($split !== null && (!is_array($split) || !is_array($split['members'] ?? []))) {
        throw invalid('money.fixed_split.split', 'split must be an object.');
    }
    foreach ($split['members'] ?? [] as $j => $m) {
        within("money.fixed_split.split.members[$j]", static fn(): string => backup_member(is_array($m) ? $m : [], 'member_id', $byId));
    }

    return [
        'flat_name' => $flatName,
        'members' => $members,
        'todos' => $todos,
        'plans' => $plans,
        'tallies' => $tallies,
        'expenses' => $expenses,
        'settlements' => $settlements,
        'fixed_costs' => $fixedCosts,
        'split' => $split,
        'buffer' => within('money.fixed_split', static fn(): int => body_int($fixedSplit, 'buffer_cents', 0, MAX_BUFFER_CENTS, 0)),
    ];
}

/**
 * Finds or adds the backup's members in this flat, by name. Current members stay as they are; a
 * name nobody here has becomes a flatmate who hasn't joined yet (or one who left, if they had).
 *
 * @param list<array{id: string, name: string, left: bool}> $members
 * @return array{0: array<string, string>, 1: int} backup id => member id, and how many were added
 */
function backup_map_members(Ctx $ctx, array $members, string $now): array
{
    $db = $ctx->db;
    $flatId = $ctx->flatId();
    $current = [];
    $former = [];
    foreach ($db->all('SELECT * FROM members WHERE flat_id = ? ORDER BY joined_at, id', [$flatId]) as $m) {
        $key = name_key(as_string($m['name']));
        if ($m['removed_at'] === null) {
            $current[$key] = as_string($m['id']);
        } else {
            $former[$key] ??= as_string($m['id']);
        }
    }
    $map = [];
    $taken = [];
    $toAdd = [];
    foreach ($members as $m) {
        $key = name_key($m['name']);
        $found = $current[$key] ?? ($m['left'] ? ($former[$key] ?? null) : null);
        if ($found !== null && !isset($taken[$found])) {
            $map[$m['id']] = $found;
            $taken[$found] = true;
        } else {
            $toAdd[] = $m;
        }
    }
    $joining = count(array_filter($toAdd, static fn(array $m): bool => !$m['left']));
    check_member_room($db, $flatId, $joining);
    foreach ($toAdd as $m) {
        $id = insert_unclaimed_member($db, $flatId, $m['name'], $now);
        if ($m['left']) {
            $db->run('UPDATE members SET removed_at = ? WHERE id = ?', [$now, $id]);
        }
        $map[$m['id']] = $id;
    }

    return [$map, count($toAdd)];
}

/**
 * Loads a backup into this flat. It replaces the flat's name, to-dos, cleaning plans, tallies and
 * money with the backup's; members are matched by name and nobody is removed or signed out.
 */
function restore_backup(Ctx $ctx): Response
{
    $in = backup_input($ctx, $ctx->req->json());
    $flatId = $ctx->flatId();
    $me = $ctx->memberId();
    $result = $ctx->db->tx(static function () use ($ctx, $in, $flatId, $me): array {
        $db = $ctx->db;
        $now = now_iso();
        [$map, $added] = backup_map_members($ctx, $in['members'], $now);

        if ($in['flat_name'] !== null) {
            $db->run('UPDATE flats SET name = ?, updated_at = ?, version = version + 1 WHERE id = ?', [$in['flat_name'], $now, $flatId]);
        }

        $db->run('DELETE FROM todos WHERE flat_id = ?', [$flatId]);
        $nowMs = iso_ms($now);
        foreach ($in['todos'] as $i => $t) {
            // Listed newest first: each one sorts a moment before the one above it.
            $db->run(
                'INSERT INTO todos (id, flat_id, text, priority, created_by, created_at, updated_at, sort_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
                [ulid(), $flatId, $t['text'], $t['priority'] ? 1 : 0, $t['created_by'] === null ? $me : $map[$t['created_by']], $now, $now, ms_iso($nowMs - $i)],
            );
        }

        $db->run('UPDATE cleaning_tasks SET deleted_at = ?, updated_at = ?, version = version + 1 WHERE flat_id = ? AND deleted_at IS NULL', [$now, $now, $flatId]);
        $db->run('UPDATE cleaning_plans SET deleted_at = ?, updated_at = ?, version = version + 1 WHERE flat_id = ? AND deleted_at IS NULL', [$now, $now, $flatId]);
        foreach ($in['plans'] as $p) {
            $planId = ulid();
            $db->run(
                'INSERT INTO cleaning_plans (id, flat_id, name, mode, created_by, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?)',
                [$planId, $flatId, $p['name'], $p['mode'], $me, $now, $now],
            );
            save_plan_tasks($ctx, $planId, $p['mode'], $p['tasks']);
        }
        $db->run('UPDATE tallies SET deleted_at = ?, updated_at = ?, version = version + 1 WHERE flat_id = ? AND deleted_at IS NULL', [$now, $now, $flatId]);
        foreach ($in['tallies'] as $t) {
            $db->run(
                'INSERT INTO tallies (id, flat_id, name, period, rolling, created_by, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
                [ulid(), $flatId, $t['name'], $t['period'], $t['rolling'] ? 1 : 0, $me, $now, $now],
            );
        }

        foreach (['expenses', 'settlements', 'fixed_costs'] as $table) {
            $db->run("UPDATE $table SET deleted_at = ?, updated_at = ?, version = version + 1 WHERE flat_id = ? AND deleted_at IS NULL", [$now, $now, $flatId]);
        }
        foreach ($in['expenses'] as $e) {
            $id = ulid();
            $db->run(
                'INSERT INTO expenses (id, flat_id, title, amount_cents, paid_by, spent_on, created_by, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
                [$id, $flatId, $e['title'], $e['amount'], $map[$e['paid_by']], $e['spent_on'], $me, $e['created_at'], $now],
            );
            $shares = [];
            foreach ($e['shares'] as $memberId => $cents) {
                $shares[$map[(string) $memberId]] = $cents;
            }
            insert_shares($db, $id, $shares);
        }
        foreach ($in['settlements'] as $s) {
            $db->run(
                'INSERT INTO settlements (id, flat_id, from_id, to_id, amount_cents, created_by, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
                [ulid(), $flatId, $map[$s['from']], $map[$s['to']], $s['amount'], $me, $s['created_at'], $now],
            );
        }
        foreach ($in['fixed_costs'] as $c) {
            $db->run(
                'INSERT INTO fixed_costs (id, flat_id, title, amount_cents, paid_by, split_equally, interval_months, start_month, active, created_by, created_at, updated_at)
                 VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
                [ulid(), $flatId, $c['title'], $c['amount'], $c['paid_by'] === '' ? '' : $map[$c['paid_by']], $c['equally'] ? 1 : 0, $c['interval'], $c['start_month'], $c['active'] ? 1 : 0, $me, $now, $now],
            );
        }

        // The split is checked like a PUT /fixed-split, now that its members are this flat's.
        $split = null;
        if (is_array($in['split'])) {
            $raw = $in['split'];
            $raw['members'] = array_map(
                static fn(mixed $m): mixed => is_array($m) ? ['member_id' => $map[as_string($m['member_id'])]] + $m : $m,
                is_array($raw['members'] ?? null) ? $raw['members'] : [],
            );
            $split = within('money.fixed_split', static fn(): ?array => body_split($ctx, ['split' => $raw], 'split', array_values($map)));
            $pool = 0;
            foreach ($in['fixed_costs'] as $c) {
                if ($c['active'] && !$c['equally']) {
                    $pool += monthly_cents($c['amount'], $c['interval']);
                }
            }
            if ($split !== null && $split['mode'] === 'area' && $pool > 0) {
                within('money.fixed_split', static function () use ($pool, $split): void {
                    check_hand_set_shares($pool, $split['members']);
                });
            }
        }
        $json = $split === null ? null : json_encode($split, JSON_THROW_ON_ERROR | JSON_PRESERVE_ZERO_FRACTION);
        $changed = $db->run(
            'UPDATE fixed_splits SET split = ?, buffer_cents = ?, updated_at = ?, version = version + 1 WHERE flat_id = ?',
            [$json, $in['buffer'], $now, $flatId],
        );
        if ($changed === 0 && ($json !== null || $in['buffer'] !== 0)) {
            $db->run('INSERT INTO fixed_splits (flat_id, split, buffer_cents, updated_at) VALUES (?, ?, ?, ?)', [$flatId, $json, $in['buffer'], $now]);
        }

        reassign_rotation($ctx, $flatId);
        $counts = [
            'members_added' => $added,
            'todos' => count($in['todos']),
            'cleaning_plans' => count($in['plans']),
            'tallies' => count($in['tallies']),
            'expenses' => count($in['expenses']),
            'settlements' => count($in['settlements']),
            'fixed_costs' => count($in['fixed_costs']),
        ];
        audit($db, $flatId, $me, 'flat.restore', 'flat', $flatId, $counts);
        foreach (['flat', 'todos', 'cleaning', 'money'] as $scope) {
            touch($db, $flatId, $scope);
        }

        return $counts;
    });

    return new Response(200, $result);
}

// ============================================================================ routing + main

/**
 * [method, path regex, handler, needs current app version]
 *
 * @return list<array{0: string, 1: string, 2: Closure, 3: bool}>
 */
function routes(): array
{
    return [
        ['GET', '#^/v1/health$#', health(...), false],
        ['POST', '#^/v1/flats$#', create_flat(...), true],
        ['POST', '#^/v1/flats/join$#', join_flat(...), true],
        ['POST', '#^/v1/flats/join/preview$#', join_preview(...), true],
        ['GET', '#^/v1/flat$#', get_flat(...), true],
        ['PATCH', '#^/v1/flat$#', update_flat(...), true],
        ['DELETE', '#^/v1/flat$#', delete_flat(...), true],
        ['PUT', '#^/v1/flat/code$#', rotate_code(...), true],
        ['GET', '#^/v1/flat/backup$#', get_backup(...), true],
        ['POST', '#^/v1/flat/backup$#', restore_backup(...), true],
        ['POST', '#^/v1/flat/deletion$#', request_flat_deletion(...), true],
        ['DELETE', '#^/v1/flat/deletion$#', cancel_flat_deletion(...), true],
        ['POST', '#^/v1/members$#', add_member(...), true],
        ['PATCH', '#^/v1/members/(?<memberId>[0-9A-Za-z]{26})$#', update_member(...), true],
        ['DELETE', '#^/v1/members/(?<memberId>[0-9A-Za-z]{26})$#', remove_member(...), true],
        ['DELETE', '#^/v1/session$#', sign_out(...), true],
        ['GET', '#^/v1/flat/changes$#', get_changes(...), true],
        ['GET', '#^/v1/todos$#', list_todos(...), true],
        ['POST', '#^/v1/todos$#', create_todo(...), true],
        ['PUT', '#^/v1/todos/(?<todoId>[0-9A-Za-z]{26})$#', update_todo(...), true],
        ['DELETE', '#^/v1/todos/(?<todoId>[0-9A-Za-z]{26})$#', delete_todo(...), true],
        ['PUT', '#^/v1/todos/(?<todoId>[0-9A-Za-z]{26})/position$#', move_todo(...), true],
        ['GET', '#^/v1/money$#', get_money(...), true],
        ['POST', '#^/v1/expenses$#', create_expense(...), true],
        ['PUT', '#^/v1/expenses/(?<expenseId>[0-9A-Za-z]{26})$#', update_expense(...), true],
        ['DELETE', '#^/v1/expenses/(?<expenseId>[0-9A-Za-z]{26})$#', delete_expense(...), true],
        ['POST', '#^/v1/fixed-costs$#', create_fixed_cost(...), true],
        ['PUT', '#^/v1/fixed-costs/(?<fixedCostId>[0-9A-Za-z]{26})$#', update_fixed_cost(...), true],
        ['DELETE', '#^/v1/fixed-costs/(?<fixedCostId>[0-9A-Za-z]{26})$#', delete_fixed_cost(...), true],
        ['PUT', '#^/v1/fixed-split$#', put_fixed_split(...), true],
        ['POST', '#^/v1/settlements$#', create_settlement(...), true],
        ['DELETE', '#^/v1/settlements/(?<settlementId>[0-9A-Za-z]{26})$#', delete_settlement(...), true],
        ['GET', '#^/v1/cleaning$#', get_cleaning(...), true],
        ['GET', '#^/v1/cleaning/history$#', get_cleaning_history(...), true],
        ['POST', '#^/v1/cleaning/plans$#', create_cleaning_plan(...), true],
        ['PUT', '#^/v1/cleaning/plans/(?<planId>[0-9A-Za-z]{26})$#', update_cleaning_plan(...), true],
        ['DELETE', '#^/v1/cleaning/plans/(?<planId>[0-9A-Za-z]{26})$#', delete_cleaning_plan(...), true],
        ['POST', '#^/v1/cleaning/tasks/(?<taskId>[0-9A-Za-z]{26})/done$#', complete_cleaning_task(...), true],
        ['POST', '#^/v1/cleaning/tasks/(?<taskId>[0-9A-Za-z]{26})/assign$#', assign_cleaning_task(...), true],
        ['DELETE', '#^/v1/cleaning/completions/(?<completionId>[0-9A-Za-z]{26})$#', undo_cleaning_completion(...), true],
        ['POST', '#^/v1/cleaning/tallies$#', create_tally(...), true],
        ['PUT', '#^/v1/cleaning/tallies/(?<tallyId>[0-9A-Za-z]{26})$#', update_tally(...), true],
        ['DELETE', '#^/v1/cleaning/tallies/(?<tallyId>[0-9A-Za-z]{26})$#', delete_tally(...), true],
        ['POST', '#^/v1/cleaning/tallies/(?<tallyId>[0-9A-Za-z]{26})/marks$#', add_tally_mark(...), true],
        ['POST', '#^/v1/cleaning/tallies/(?<tallyId>[0-9A-Za-z]{26})/marks/remove$#', remove_tally_mark(...), true],
        ['POST', '#^/v1/cleaning/tallies/(?<tallyId>[0-9A-Za-z]{26})/reset$#', reset_tally(...), true],
        ['PUT', '#^/v1/vault/device$#', put_vault_device(...), true],
        ['GET', '#^/v1/vault/devices$#', list_vault_devices(...), true],
        ['POST', '#^/v1/vault/requests$#', create_vault_request(...), true],
        ['GET', '#^/v1/vault/requests$#', list_vault_requests(...), true],
        ['DELETE', '#^/v1/vault/requests/(?<requestId>[0-9A-Za-z]{26})$#', cancel_vault_request(...), true],
        ['POST', '#^/v1/vault/requests/(?<requestId>[0-9A-Za-z]{26})/decline$#', decline_vault_request(...), true],
        ['POST', '#^/v1/vault/envelopes$#', send_vault_envelopes(...), true],
        ['GET', '#^/v1/vault/envelopes$#', list_vault_envelopes(...), true],
        ['DELETE', '#^/v1/vault/envelopes/(?<envelopeId>[0-9A-Za-z]{26})$#', delete_vault_envelope(...), true],
    ];
}

/** @return array{0: Closure, 1: array<string, string>, 2: bool} */
function match_route(Request $req): array
{
    $pathMatched = false;
    foreach (routes() as [$method, $pattern, $handler, $gated]) {
        if (preg_match($pattern, $req->path, $m) !== 1) {
            continue;
        }
        $pathMatched = true;
        if ($method === $req->method) {
            return [$handler, array_filter($m, is_string(...), ARRAY_FILTER_USE_KEY), $gated];
        }
    }
    if ($pathMatched) {
        throw new ApiError(405, 'method_not_allowed', 'Method not allowed.');
    }
    throw new ApiError(404, 'not_found', 'Unknown endpoint.');
}

/**
 * What a person sees when they open the server's address in a browser: whether it runs, the
 * address to enter in the app, and which websites may call it. JSON callers use /v1/health.
 *
 * @return array{0: int, 1: string}
 */
function status_page(Config $config): array
{
    $problem = null;
    try {
        $db = Db::connect($config);
        $version = schema_version($db);
        $latest = latest_migration(migrations($config));
        if ($version < $latest && !$config->autoMigrate) {
            $problem = "The database is at version $version of $latest. Run php index.php migrate over SSH.";
        }
    } catch (Throwable $e) {
        // The message can name hosts and users; it goes to the log, not the page.
        error_log('[flatzhare] ' . $e);
        $problem = 'The database does not connect. Run php index.php check over SSH to see why.';
    }

    $httpsVar = strtolower(as_string($_SERVER['HTTPS'] ?? ''));
    $https = ($httpsVar !== '' && $httpsVar !== 'off')
        || ($config->trustProxy && strtolower(as_string($_SERVER['HTTP_X_FORWARDED_PROTO'] ?? '')) === 'https');
    $host = as_string($_SERVER['HTTP_HOST'] ?? 'localhost');
    $base = rtrim(str_replace('\\', '/', dirname(as_string($_SERVER['SCRIPT_NAME'] ?? '/'))), '/');
    $address = ($https ? 'https://' : 'http://') . $host . $base . '/';
    $origins = $config->corsOrigins === ['*'] ? 'any website' : implode(', ', $config->corsOrigins);

    $e = static fn(string $text): string => htmlspecialchars($text, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
    $ok = $problem === null;
    $rows = [
        ['Address for the app', '<code>' . $e($address) . '</code>'],
        ['Web apps allowed', $e($origins) . ' <span class="muted">(cors_origin; the phone apps don\'t need it)</span>'],
        ['API version', $e(API_VERSION) . ' <span class="muted">(apps from ' . $e($config->minAppVersion) . ')</span>'],
    ];
    if (!$https) {
        $rows[] = ['Warning', 'This page came over plain http. The app only accepts https:// servers.'];
    }
    $table = implode('', array_map(
        static fn(array $r): string => "<tr><th>{$r[0]}</th><td>{$r[1]}</td></tr>",
        $rows,
    ));
    $status = $ok
        ? '<p class="status ok"><span class="dot"></span>The server is running.</p>'
        : '<p class="status bad"><span class="dot"></span>The server is not ready. ' . $e((string) $problem) . '</p>';

    $html = <<<HTML
        <!doctype html>
        <html lang="en">
        <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <meta name="robots" content="noindex">
        <title>Flatzhare server</title>
        <style>
        :root { color-scheme: light dark; --bg: #F5FBF7; --card: #FFFFFF; --ink: #171D1B; --muted: #5B6662; --ok: #1F7A5A; --bad: #B3261E; --line: #DCE5E1; }
        @media (prefers-color-scheme: dark) { :root { --bg: #0E1513; --card: #171D1B; --ink: #DEE4E1; --muted: #A3ADA9; --ok: #6FD3A8; --bad: #F2B8B5; --line: #2B3330; } }
        body { margin: 0; background: var(--bg); color: var(--ink); font: 16px/1.5 system-ui, sans-serif; }
        main { max-width: 560px; margin: 0 auto; padding: 48px 16px; }
        h1 { margin: 0 0 16px; font-size: 28px; }
        .card { background: var(--card); border: 1px solid var(--line); border-radius: 20px; padding: 20px; }
        .status { margin: 0 0 16px; font-weight: 600; display: flex; gap: 10px; align-items: baseline; }
        .dot { flex: none; width: 12px; height: 12px; border-radius: 50%; background: currentColor; }
        .ok { color: var(--ok); } .bad { color: var(--bad); }
        table { border-collapse: collapse; width: 100%; }
        th, td { text-align: left; vertical-align: top; padding: 8px 0; border-top: 1px solid var(--line); }
        th { width: 40%; padding-right: 12px; font-weight: 600; }
        code { overflow-wrap: anywhere; }
        .muted, p.small { color: var(--muted); }
        p.small { font-size: 14px; margin: 16px 0 0; }
        a { color: inherit; }
        </style>
        </head>
        <body>
        <main>
        <h1>Flatzhare server</h1>
        <div class="card">
        {$status}
        <table>{$table}</table>
        </div>
        <p class="small">This is the server of a Flatzhare app. To use it, open Flatzhare, tap <em>Create a flat</em> and enter the address above as the server. People you invite get it with the invitation link.</p>
        <p class="small">Flatzhare is open source: <a href="https://github.com/ueen/flatzhare">github.com/ueen/flatzhare</a></p>
        </main>
        </body>
        </html>
        HTML;

    return [$ok ? 200 : 503, $html];
}

/** @param array{0: int, 1: string} $page */
function emit_html(array $page, bool $anyOrigin): void
{
    http_response_code($page[0]);
    if (!$anyOrigin) {
        header('Vary: Origin');
    }
    header('Content-Type: text/html; charset=utf-8');
    header('Cache-Control: no-store');
    header('X-Content-Type-Options: nosniff');
    // Static HTML with one inline style block: nothing else may load or run.
    header("Content-Security-Policy: default-src 'none'; style-src 'unsafe-inline'; frame-ancestors 'none'");
    header('X-Frame-Options: DENY');
    header('Referrer-Policy: no-referrer');
    echo $page[1];
}

/** True when the request comes from an app older than $version (false when it doesn't say). */
function app_before(Request $req, string $version): bool
{
    $sent = $req->header('x-flatzhare-app-version');

    return $sent !== null && preg_match('/^\d+\.\d+\.\d+/', $sent, $m) === 1 && version_compare($m[0], $version, '<');
}

function check_app_version(Request $req, Config $config): void
{
    $version = $req->header('x-flatzhare-app-version');
    if ($version !== null && preg_match('/^\d+\.\d+\.\d+/', $version, $m) === 1 && version_compare($m[0], $config->minAppVersion, '<')) {
        throw new ApiError(426, 'app_update_required', 'Please update Flatzhare to keep using it.', ['min_app_version' => $config->minAppVersion]);
    }
}

function main(): void
{
    $origin = isset($_SERVER['HTTP_ORIGIN']) && is_string($_SERVER['HTTP_ORIGIN']) ? $_SERVER['HTTP_ORIGIN'] : null;
    try {
        $config = Config::load(__DIR__);
    } catch (Throwable $e) {
        error_log('[flatzhare] ' . $e);
        emit(new Response(500, error_body('server_error', 'The server is not set up correctly.')), [], $origin);

        return;
    }
    try {
        $req = Request::fromGlobals($config->trustProxy, $config->maxBodyBytes);
        if ($req->method === 'OPTIONS') {
            emit(new Response(204), $config->corsOrigins, $origin);

            return;
        }
        if ($req->method === 'GET' && ($req->path === '/' || $req->path === '/v1')) {
            emit_html(status_page($config), $config->corsOrigins === ['*']);

            return;
        }
        [$handler, $params, $gated] = match_route($req);
        if ($gated) {
            check_app_version($req, $config);
        }
        $db = Db::connect($config);
        if ($config->autoMigrate) {
            migrate($db, $config);
        }
        $res = $handler(new Ctx($config, $db, $req), $params);
        if (!$res instanceof Response) {
            throw new RuntimeException('Handler did not return a Response.');
        }
    } catch (ApiError $e) {
        $res = new Response($e->status, error_body($e->errorCode, $e->getMessage(), $e->extra));
    } catch (Throwable $e) {
        error_log('[flatzhare] ' . $e);
        $res = new Response(500, error_body('server_error', 'Something went wrong on the server.'));
    }
    emit($res, $config->corsOrigins, $origin);
}

/** @param list<string> $argv */
function cli(array $argv): int
{
    $command = $argv[1] ?? '';
    if ($command === 'check') {
        return check_setup(__DIR__);
    }
    if ($command !== 'migrate') {
        fwrite(STDERR, "Usage: php index.php check|migrate\n"
            . "  check    checks PHP, extensions, config, data folder and database\n"
            . "  migrate  applies pending database migrations\n");

        return 1;
    }
    $config = Config::load(__DIR__);
    $applied = migrate(Db::connect($config), $config);
    echo $applied === [] ? "Database is up to date.\n" : 'Applied migrations: ' . implode(', ', $applied) . "\n";

    return 0;
}

/**
 * `php index.php check`: everything a host needs, as a list of OK / WARN / FAIL lines.
 * Returns 1 if anything failed.
 */
function check_setup(string $dir): int
{
    $failed = false;
    $line = static function (string $status, string $text) use (&$failed): void {
        if ($status === 'FAIL') {
            $failed = true;
        }
        echo str_pad($status, 5) . ' ' . $text . "\n";
    };

    $line(version_compare(PHP_VERSION, '8.3.0', '>=') ? 'OK' : 'FAIL', 'PHP ' . PHP_VERSION . ' (needs 8.3 or newer)');
    foreach (['pdo', 'mbstring', 'json'] as $ext) {
        $line(extension_loaded($ext) ? 'OK' : 'FAIL', "PHP extension $ext");
    }

    try {
        $config = Config::load($dir);
    } catch (Throwable $e) {
        $line('FAIL', 'Config: ' . $e->getMessage());
        echo "\nNot ready.\n";

        return 1;
    }
    $line($config->configFile !== null ? 'OK' : 'WARN', $config->configFile !== null
        ? 'Config file ' . $config->configFile
        : 'No config.php (copy config.example.php); using defaults and FLATZHARE_* variables');

    $driver = strtolower(explode(':', $config->dbDsn, 2)[0]);
    $line(in_array($driver, PDO::getAvailableDrivers(), true) ? 'OK' : 'FAIL', "PDO driver $driver");

    $data = $dir . '/data';
    $line(is_dir($data) && is_writable($data) ? 'OK' : 'FAIL', "Data folder $data is writable");
    $line(is_file($data . '/.htaccess') ? 'OK' : 'WARN', 'Data folder has .htaccess (Require all denied); on nginx deny /data yourself');
    $line(strlen($config->codeKey) === 32 ? 'OK' : 'FAIL', 'Code key (config code_key or data/code.key)');

    try {
        new DateTimeZone($config->timezone);
        $line('OK', "Timezone {$config->timezone}");
    } catch (Throwable) {
        $line('FAIL', "Timezone {$config->timezone} is not valid");
    }

    try {
        $db = Db::connect($config);
        $line('OK', "Database connects ($driver)");
        $latest = latest_migration(migrations($config));
        $version = schema_version($db);
        if ($version >= $latest) {
            $line('OK', "Database schema is up to date (version $version)");
        } else {
            $line($config->autoMigrate ? 'WARN' : 'FAIL', "Database schema is at version $version of $latest; "
                . ($config->autoMigrate ? 'the next request migrates it' : 'run: php index.php migrate'));
        }
    } catch (Throwable $e) {
        $line('FAIL', 'Database: ' . $e->getMessage());
    }

    $line($config->corsOrigins === ['*'] ? 'WARN' : 'OK', $config->corsOrigins === ['*']
        ? "CORS allows every website (cors_origin '*'); set it to your web app's origin"
        : 'CORS allows ' . implode(', ', $config->corsOrigins));
    $line('OK', 'Max request body ' . $config->maxBodyBytes . ' bytes; min app version ' . $config->minAppVersion
        . '; auto migrate ' . ($config->autoMigrate ? 'on' : 'off'));

    echo $failed ? "\nNot ready: fix the FAIL lines above.\n" : "\nReady.\n";

    return $failed ? 1 : 0;
}

// ============================================================================ entry point

if (!defined('FLATZHARE_NO_MAIN')) {
    if (PHP_SAPI === 'cli') {
        /** @var list<string> $cliArgs */
        $cliArgs = $_SERVER['argv'] ?? [];
        exit(cli($cliArgs));
    }
    main();
}
