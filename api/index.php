<?php

/**
 * Flatzhare API v1, in a single file on purpose (see docs/adr/0001-single-file-php-api.md):
 * deploy = upload index.php + .htaccess + config.php.
 *
 * Contract: contract/openapi.yaml (the single source of truth; tests validate responses against it).
 * CLI:      php index.php migrate
 * Local:    php -S localhost:8080 index.php   (SQLite in ./data unless configured otherwise)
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
        public ?string $joinBaseUrl,
        public string $timezone,
        public string $corsOrigin,
        public bool $autoMigrate,
        public bool $trustProxy,
        public int $joinLimitIp,
        public int $joinLimitFlat,
        public int $createLimitIp,
        public int $reserveLimitIp,
        public int $todoDoneDays,
    ) {}

    /**
     * Defaults, overridden by config.php (returns an array), overridden by FLATZHARE_* env vars.
     */
    public static function load(string $dir): self
    {
        $file = [];
        if (is_file($dir . '/config.php')) {
            $loaded = require $dir . '/config.php';
            if (is_array($loaded)) {
                $file = $loaded;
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
        $joinBase = $get('join_base_url', null);

        return new self(
            dbDsn: as_string($get('db_dsn', 'sqlite:' . $dir . '/data/flatzhare.sqlite')),
            dbUser: $user === null ? null : as_string($user),
            dbPass: $pass === null ? null : as_string($pass),
            minAppVersion: as_string($get('min_app_version', '0.1.0')),
            joinBaseUrl: $joinBase === null || $joinBase === '' ? null : rtrim(as_string($joinBase), '/'),
            timezone: as_string($get('timezone', 'Europe/Zurich')),
            corsOrigin: as_string($get('cors_origin', '*')),
            autoMigrate: as_bool($get('auto_migrate', true)),
            trustProxy: as_bool($get('trust_proxy', false)),
            joinLimitIp: as_int($get('join_limit_ip', 20)),
            joinLimitFlat: as_int($get('join_limit_flat', 10)),
            createLimitIp: as_int($get('create_limit_ip', 10)),
            reserveLimitIp: as_int($get('reserve_limit_ip', 60)),
            todoDoneDays: max(1, as_int($get('todo_done_days', 7))),
        );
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

    public static function fromGlobals(bool $trustProxy): self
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

        $raw = file_get_contents('php://input');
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

function emit(Response $res, string $corsOrigin): void
{
    http_response_code($res->status);
    header('Access-Control-Allow-Origin: ' . $corsOrigin);
    header('Access-Control-Allow-Headers: Authorization, Content-Type, If-Match, X-Flatzhare-App-Version');
    header('Access-Control-Allow-Methods: GET, POST, PATCH, PUT, DELETE, OPTIONS');
    header('Access-Control-Max-Age: 86400');
    header('Cache-Control: no-store');
    header('X-Content-Type-Options: nosniff');
    foreach ($res->headers as $name => $value) {
        header($name . ': ' . $value);
    }
    if ($res->body !== null) {
        header('Content-Type: application/json; charset=utf-8');
        echo json_encode($res->body, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_THROW_ON_ERROR);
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
            $dir = dirname(substr($config->dbDsn, strlen('sqlite:')));
            if (!is_dir($dir)) {
                mkdir($dir, 0o770, true);
            }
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
 * {opts} becomes the MySQL table options (empty on SQLite).
 *
 * @return array<int, list<string>>
 */
function migrations(): array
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
    ];
}

/** @return list<int> the versions applied now */
function migrate(Db $db): array
{
    $opts = $db->driver === 'mysql' ? 'ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci' : '';
    $db->pdo->exec('CREATE TABLE IF NOT EXISTS schema_migrations (
        version INTEGER NOT NULL PRIMARY KEY,
        applied_at VARCHAR(20) NOT NULL
    ) ' . $opts);
    $current = as_int($db->one('SELECT MAX(version) AS v FROM schema_migrations')['v'] ?? 0);

    $applied = [];
    foreach (migrations() as $version => $statements) {
        if ($version <= $current) {
            continue;
        }
        // MySQL commits DDL implicitly, so a failed migration can be partial there; keep each one small.
        foreach ($statements as $sql) {
            $db->pdo->exec(str_replace('{opts}', $opts, $sql));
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

/** ULID: 26 chars Crockford Base32, sortable by creation time. */
function ulid(): string
{
    $alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';
    $time = (int) floor(microtime(true) * 1000);
    $out = '';
    for ($i = 0; $i < 10; $i++) {
        $out = $alphabet[$time % 32] . $out;
        $time = intdiv($time, 32);
    }
    for ($i = 0; $i < 16; $i++) {
        $out .= $alphabet[random_int(0, 31)];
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

/** A new flat code: 4 random words from the EFF short list (≈41 bits). */
function new_code(): string
{
    $words = [];
    for ($i = 0; $i < 4; $i++) {
        $words[] = WORDS[random_int(0, count(WORDS) - 1)];
    }

    return implode('-', $words);
}

/** "Tulip  Otter.maple-CRANE" → "tulip-otter-maple-crane"; null unless it is 4 known words. */
function normalize_code(string $input): ?string
{
    static $known = null;
    $known ??= array_flip(WORDS);
    $parts = preg_split('/[^a-z]+/', strtolower($input), -1, PREG_SPLIT_NO_EMPTY);
    if ($parts === false || count($parts) !== 4) {
        return null;
    }
    foreach ($parts as $word) {
        if (!isset($known[$word])) {
            return null;
        }
    }

    return implode('-', $parts);
}

function unique_code(Db $db): string
{
    for ($i = 0; $i < 10; $i++) {
        $code = new_code();
        $taken = $db->one('SELECT 1 AS x FROM flats WHERE code = ?', [$code]) !== null
            || $db->one('SELECT 1 AS x FROM code_reservations WHERE code = ? AND expires_at >= ?', [$code, time()]) !== null;
        if (!$taken) {
            return $code;
        }
    }
    throw new RuntimeException('Could not find a free flat code.');
}

/** An away status ends after its until date (the member is away through that day). */
function away_expired(?string $awayUntil, string $today): bool
{
    return $awayUntil !== null && $awayUntil < $today;
}

// ============================================================================ sync

/** The parts of a flat's data that GET /v1/flat/changes reports (ChangeScope in the contract). */
const SCOPES = ['flat', 'todos'];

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

/** Fixed-window counter. Returns false when the bucket is over its limit. */
function rate_limit(Db $db, string $bucket, int $limit, int $windowSeconds): bool
{
    $now = time();
    if (random_int(1, 100) === 1) {
        $db->run('DELETE FROM rate_limits WHERE window_start < ?', [$now - 86400]);
    }
    $row = $db->one('SELECT window_start, hits FROM rate_limits WHERE bucket = ?', [$bucket]);
    if ($row === null) {
        try {
            $db->run('INSERT INTO rate_limits (bucket, window_start, hits) VALUES (?, ?, 1)', [$bucket, $now]);
        } catch (PDOException) {
            $db->run('UPDATE rate_limits SET hits = hits + 1 WHERE bucket = ?', [$bucket]);
        }

        return $limit >= 1;
    }
    if ($now - as_int($row['window_start']) >= $windowSeconds) {
        $db->run('UPDATE rate_limits SET window_start = ?, hits = 1 WHERE bucket = ?', [$now, $bucket]);

        return $limit >= 1;
    }
    if (as_int($row['hits']) >= $limit) {
        return false;
    }
    $db->run('UPDATE rate_limits SET hits = hits + 1 WHERE bucket = ?', [$bucket]);

    return true;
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
            'SELECT * FROM members WHERE token_hash = ? AND removed_at IS NULL',
            [token_hash($m[1])],
        );
        if ($row === null) {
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
    $code = as_string($row['code']);

    return [
        'id' => as_string($row['id']),
        'code' => $code,
        'join_url' => join_url($code, $config),
        'created_at' => as_string($row['created_at']),
        'updated_at' => as_string($row['updated_at']),
        'version' => as_int($row['version']),
    ];
}

function join_url(string $code, Config $config): ?string
{
    return $config->joinBaseUrl === null ? null : $config->joinBaseUrl . '/join/' . $code;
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
        'joined_at' => as_string($row['joined_at']),
        'updated_at' => as_string($row['updated_at']),
        'version' => as_int($row['version']),
    ];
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
    $members = $db->all('SELECT * FROM members WHERE flat_id = ? AND removed_at IS NULL ORDER BY joined_at, id', [$flatId]);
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
        'version' => as_int($row['version']),
    ];
}

// ============================================================================ handlers

function health(Ctx $ctx): Response
{
    $ctx->db->one('SELECT 1 AS ok');

    return new Response(200, ['status' => 'ok', 'api_version' => API_VERSION, 'min_app_version' => $ctx->config->minAppVersion]);
}

const CODE_RESERVATION_SECONDS = 3600;

function reserve_code(Ctx $ctx): Response
{
    if (!rate_limit($ctx->db, 'reserve-ip:' . $ctx->req->ip, $ctx->config->reserveLimitIp, 3600)) {
        throw too_many();
    }
    $db = $ctx->db;
    if (random_int(1, 20) === 1) {
        $db->run('DELETE FROM code_reservations WHERE expires_at < ?', [time()]);
    }
    $expires = time() + CODE_RESERVATION_SECONDS;
    $code = $db->tx(static function () use ($db, $expires): string {
        $code = unique_code($db);
        // An expired reservation of the same code may still be in the table.
        $db->run('DELETE FROM code_reservations WHERE code = ?', [$code]);
        $db->run('INSERT INTO code_reservations (code, expires_at) VALUES (?, ?)', [$code, $expires]);

        return $code;
    });

    return new Response(201, ['code' => $code, 'expires_at' => gmdate('Y-m-d\TH:i:s\Z', $expires)]);
}

function create_flat(Ctx $ctx): Response
{
    $body = $ctx->req->json();
    $rawCode = $body['code'] ?? null;
    $code = is_string($rawCode) ? normalize_code($rawCode) : null;
    if ($code === null) {
        throw invalid('code', 'Reserve a flat code first (POST /v1/flats/code).');
    }
    $memberName = (string) body_name($body, 'member_name', 40, true);
    if (!rate_limit($ctx->db, 'create-ip:' . $ctx->req->ip, $ctx->config->createLimitIp, 3600)) {
        throw too_many();
    }

    $token = new_token();
    [$flatId, $memberId] = $ctx->db->tx(static function () use ($ctx, $code, $memberName, $token): array {
        $db = $ctx->db;
        // Only codes the server reserved are accepted, and each reservation works once.
        $used = $db->run('DELETE FROM code_reservations WHERE code = ? AND expires_at >= ?', [$code, time()]);
        if ($used === 0) {
            throw new ApiError(409, 'code_expired', 'This flat code expired. Here is a new one.');
        }
        $now = now_iso();
        $flatId = ulid();
        $memberId = ulid();
        $db->run('INSERT INTO flats (id, code, created_at, updated_at) VALUES (?, ?, ?, ?)', [$flatId, $code, $now, $now]);
        $db->run(
            'INSERT INTO members (id, flat_id, name, token_hash, joined_at, updated_at) VALUES (?, ?, ?, ?, ?, ?)',
            [$memberId, $flatId, $memberName, token_hash($token), $now, $now],
        );
        audit($db, $flatId, $memberId, 'flat.create', 'flat', $flatId);

        return [$flatId, $memberId];
    });

    return new Response(201, ['token' => $token, 'state' => flat_state($ctx, $flatId, $memberId)]);
}

function join_flat(Ctx $ctx): Response
{
    $body = $ctx->req->json();
    if (!rate_limit($ctx->db, 'join-ip:' . $ctx->req->ip, $ctx->config->joinLimitIp, 3600)) {
        throw too_many();
    }
    $rawCode = $body['code'] ?? null;
    $code = is_string($rawCode) ? normalize_code($rawCode) : null;
    if ($code === null) {
        throw invalid('code', 'The flat code is 4 words, e.g. tulip-otter-maple-crane.');
    }
    $memberName = (string) body_name($body, 'member_name', 40, true);

    $flat = $ctx->db->one('SELECT id FROM flats WHERE code = ?', [$code]);
    if ($flat === null) {
        throw new ApiError(404, 'not_found', 'No flat has this code. Check the words or ask for a new invite.');
    }
    $flatId = as_string($flat['id']);
    if (!rate_limit($ctx->db, 'join-flat:' . $flatId, $ctx->config->joinLimitFlat, 3600)) {
        throw too_many();
    }

    $token = new_token();
    $memberId = ulid();
    $ctx->db->tx(static function () use ($ctx, $flatId, $memberId, $memberName, $token): void {
        $now = now_iso();
        $ctx->db->run(
            'INSERT INTO members (id, flat_id, name, token_hash, joined_at, updated_at) VALUES (?, ?, ?, ?, ?, ?)',
            [$memberId, $flatId, $memberName, token_hash($token), $now, $now],
        );
        audit($ctx->db, $flatId, $memberId, 'member.join', 'member', $memberId, ['name' => $memberName]);
        touch($ctx->db, $flatId, 'flat');
    });

    return new Response(200, ['token' => $token, 'state' => flat_state($ctx, $flatId, $memberId)]);
}

function get_flat(Ctx $ctx): Response
{
    return new Response(200, flat_state($ctx, $ctx->flatId(), $ctx->memberId()));
}

function rotate_code(Ctx $ctx): Response
{
    $flatId = $ctx->flatId();
    $code = unique_code($ctx->db);
    $ctx->db->tx(static function () use ($ctx, $flatId, $code): void {
        $ctx->db->run('UPDATE flats SET code = ?, updated_at = ?, version = version + 1 WHERE id = ?', [$code, now_iso(), $flatId]);
        audit($ctx->db, $flatId, $ctx->memberId(), 'flat.rotate_code', 'flat', $flatId);
        touch($ctx->db, $flatId, 'flat');
    });

    return new Response(200, ['code' => $code, 'join_url' => join_url($code, $ctx->config)]);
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
        $changed = $ctx->db->run(
            'UPDATE members SET name = ?, status = ?, away_from = ?, away_until = ?, updated_at = ?, version = version + 1 WHERE id = ? AND version = ?',
            [$name, $status, $awayFrom, $awayUntil, now_iso(), $targetId, as_int($target['version'])],
        );
        if ($changed === 0) {
            throw conflict();
        }
        audit($ctx->db, $ctx->flatId(), $ctx->memberId(), 'member.update', 'member', $targetId, [
            'name' => $name, 'status' => $status, 'away_from' => $awayFrom, 'away_until' => $awayUntil,
        ]);
        touch($ctx->db, $ctx->flatId(), 'flat');
    });
    $row = $ctx->db->one('SELECT * FROM members WHERE id = ?', [$targetId]) ?? $target;

    return new Response(200, member_json($row));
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
        touch($db, $flatId, 'flat');
        if ($todos > 0) {
            touch($db, $flatId, 'todos');
        }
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

/**
 * Open first (priority, then newest), then done (most recently ticked off first).
 *
 * @param list<array<string, mixed>> $rows
 * @return list<array<string, mixed>>
 */
function sort_todos(array $rows): array
{
    usort($rows, static function (array $a, array $b): int {
        $aDone = $a['done_at'] !== null;
        $bDone = $b['done_at'] !== null;
        if ($aDone !== $bDone) {
            return $aDone <=> $bDone;
        }
        if ($aDone) {
            return [as_string($b['done_at']), as_string($b['id'])] <=> [as_string($a['done_at']), as_string($a['id'])];
        }

        return [as_int($b['priority']), as_string($b['created_at']), as_string($b['id'])]
            <=> [as_int($a['priority']), as_string($a['created_at']), as_string($a['id'])];
    });

    return $rows;
}

function list_todos(Ctx $ctx): Response
{
    $flatId = $ctx->flatId();
    purge_done_todos($ctx, $flatId);
    $rows = $ctx->db->all('SELECT * FROM todos WHERE flat_id = ?', [$flatId]);

    return new Response(200, [
        'items' => array_map(todo_json(...), sort_todos($rows)),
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
        ['POST', '#^/v1/flats/code$#', reserve_code(...), true],
        ['POST', '#^/v1/flats$#', create_flat(...), true],
        ['POST', '#^/v1/flats/join$#', join_flat(...), true],
        ['GET', '#^/v1/flat$#', get_flat(...), true],
        ['POST', '#^/v1/flat/code$#', rotate_code(...), true],
        ['PATCH', '#^/v1/members/(?<memberId>[0-9A-Za-z]{26})$#', update_member(...), true],
        ['DELETE', '#^/v1/members/(?<memberId>[0-9A-Za-z]{26})$#', remove_member(...), true],
        ['GET', '#^/v1/flat/changes$#', get_changes(...), true],
        ['GET', '#^/v1/todos$#', list_todos(...), true],
        ['POST', '#^/v1/todos$#', create_todo(...), true],
        ['PUT', '#^/v1/todos/(?<todoId>[0-9A-Za-z]{26})$#', update_todo(...), true],
        ['DELETE', '#^/v1/todos/(?<todoId>[0-9A-Za-z]{26})$#', delete_todo(...), true],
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

function check_app_version(Request $req, Config $config): void
{
    $version = $req->header('x-flatzhare-app-version');
    if ($version !== null && preg_match('/^\d+\.\d+\.\d+/', $version, $m) === 1 && version_compare($m[0], $config->minAppVersion, '<')) {
        throw new ApiError(426, 'app_update_required', 'Please update Flatzhare to keep using it.', ['min_app_version' => $config->minAppVersion]);
    }
}

function main(): void
{
    $config = Config::load(__DIR__);
    try {
        $req = Request::fromGlobals($config->trustProxy);
        if ($req->method === 'OPTIONS') {
            emit(new Response(204), $config->corsOrigin);

            return;
        }
        [$handler, $params, $gated] = match_route($req);
        if ($gated) {
            check_app_version($req, $config);
        }
        $db = Db::connect($config);
        if ($config->autoMigrate) {
            migrate($db);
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
    emit($res, $config->corsOrigin);
}

/** @param list<string> $argv */
function cli(array $argv): int
{
    $command = $argv[1] ?? '';
    if ($command !== 'migrate') {
        fwrite(STDERR, "Usage: php index.php migrate\n");

        return 1;
    }
    $applied = migrate(Db::connect(Config::load(__DIR__)));
    echo $applied === [] ? "Database is up to date.\n" : 'Applied migrations: ' . implode(', ', $applied) . "\n";

    return 0;
}

// ============================================================================ EFF short word list (frozen)

/**
 * EFF short word list 1 (https://www.eff.org/dice), CC BY 3.0 US: 1295 words, because "yo-yo"
 * is left out ("-" separates the words of a code, and the list already has "yoyo").
 * FROZEN: changing this list breaks existing flat codes.
 */
const WORDS = [
    'acid', 'acorn', 'acre', 'acts', 'afar', 'affix', 'aged', 'agent', 'agile', 'aging', 'agony', 'ahead',
    'aide', 'aids', 'aim', 'ajar', 'alarm', 'alias', 'alibi', 'alien', 'alike', 'alive', 'aloe', 'aloft',
    'aloha', 'alone', 'amend', 'amino', 'ample', 'amuse', 'angel', 'anger', 'angle', 'ankle', 'apple', 'april',
    'apron', 'aqua', 'area', 'arena', 'argue', 'arise', 'armed', 'armor', 'army', 'aroma', 'array', 'arson',
    'art', 'ashen', 'ashes', 'atlas', 'atom', 'attic', 'audio', 'avert', 'avoid', 'awake', 'award', 'awoke',
    'axis', 'bacon', 'badge', 'bagel', 'baggy', 'baked', 'baker', 'balmy', 'banjo', 'barge', 'barn', 'bash',
    'basil', 'bask', 'batch', 'bath', 'baton', 'bats', 'blade', 'blank', 'blast', 'blaze', 'bleak', 'blend',
    'bless', 'blimp', 'blink', 'bloat', 'blob', 'blog', 'blot', 'blunt', 'blurt', 'blush', 'boast', 'boat',
    'body', 'boil', 'bok', 'bolt', 'boned', 'boney', 'bonus', 'bony', 'book', 'booth', 'boots', 'boss',
    'botch', 'both', 'boxer', 'breed', 'bribe', 'brick', 'bride', 'brim', 'bring', 'brink', 'brisk', 'broad',
    'broil', 'broke', 'brook', 'broom', 'brush', 'buck', 'bud', 'buggy', 'bulge', 'bulk', 'bully', 'bunch',
    'bunny', 'bunt', 'bush', 'bust', 'busy', 'buzz', 'cable', 'cache', 'cadet', 'cage', 'cake', 'calm',
    'cameo', 'canal', 'candy', 'cane', 'canon', 'cape', 'card', 'cargo', 'carol', 'carry', 'carve', 'case',
    'cash', 'cause', 'cedar', 'chain', 'chair', 'chant', 'chaos', 'charm', 'chase', 'cheek', 'cheer', 'chef',
    'chess', 'chest', 'chew', 'chief', 'chili', 'chill', 'chip', 'chomp', 'chop', 'chow', 'chuck', 'chump',
    'chunk', 'churn', 'chute', 'cider', 'cinch', 'city', 'civic', 'civil', 'clad', 'claim', 'clamp', 'clap',
    'clash', 'clasp', 'class', 'claw', 'clay', 'clean', 'clear', 'cleat', 'cleft', 'clerk', 'click', 'cling',
    'clink', 'clip', 'cloak', 'clock', 'clone', 'cloth', 'cloud', 'clump', 'coach', 'coast', 'coat', 'cod',
    'coil', 'coke', 'cola', 'cold', 'colt', 'coma', 'come', 'comic', 'comma', 'cone', 'cope', 'copy',
    'coral', 'cork', 'cost', 'cot', 'couch', 'cough', 'cover', 'cozy', 'craft', 'cramp', 'crane', 'crank',
    'crate', 'crave', 'crawl', 'crazy', 'creme', 'crepe', 'crept', 'crib', 'cried', 'crisp', 'crook', 'crop',
    'cross', 'crowd', 'crown', 'crumb', 'crush', 'crust', 'cub', 'cult', 'cupid', 'cure', 'curl', 'curry',
    'curse', 'curve', 'curvy', 'cushy', 'cut', 'cycle', 'dab', 'dad', 'daily', 'dairy', 'daisy', 'dance',
    'dandy', 'darn', 'dart', 'dash', 'data', 'date', 'dawn', 'deaf', 'deal', 'dean', 'debit', 'debt',
    'debug', 'decaf', 'decal', 'decay', 'deck', 'decor', 'decoy', 'deed', 'delay', 'denim', 'dense', 'dent',
    'depth', 'derby', 'desk', 'dial', 'diary', 'dice', 'dig', 'dill', 'dime', 'dimly', 'diner', 'dingy',
    'disco', 'dish', 'disk', 'ditch', 'ditzy', 'dizzy', 'dock', 'dodge', 'doing', 'doll', 'dome', 'donor',
    'donut', 'dose', 'dot', 'dove', 'down', 'dowry', 'doze', 'drab', 'drama', 'drank', 'draw', 'dress',
    'dried', 'drift', 'drill', 'drive', 'drone', 'droop', 'drove', 'drown', 'drum', 'dry', 'duck', 'duct',
    'dude', 'dug', 'duke', 'duo', 'dusk', 'dust', 'duty', 'dwarf', 'dwell', 'eagle', 'early', 'earth',
    'easel', 'east', 'eaten', 'eats', 'ebay', 'ebony', 'ebook', 'echo', 'edge', 'eel', 'eject', 'elbow',
    'elder', 'elf', 'elk', 'elm', 'elope', 'elude', 'elves', 'email', 'emit', 'empty', 'emu', 'enter',
    'entry', 'envoy', 'equal', 'erase', 'error', 'erupt', 'essay', 'etch', 'evade', 'even', 'evict', 'evil',
    'evoke', 'exact', 'exit', 'fable', 'faced', 'fact', 'fade', 'fall', 'false', 'fancy', 'fang', 'fax',
    'feast', 'feed', 'femur', 'fence', 'fend', 'ferry', 'fetal', 'fetch', 'fever', 'fiber', 'fifth', 'fifty',
    'film', 'filth', 'final', 'finch', 'fit', 'five', 'flag', 'flaky', 'flame', 'flap', 'flask', 'fled',
    'flick', 'fling', 'flint', 'flip', 'flirt', 'float', 'flock', 'flop', 'floss', 'flyer', 'foam', 'foe',
    'fog', 'foil', 'folic', 'folk', 'food', 'fool', 'found', 'fox', 'foyer', 'frail', 'frame', 'fray',
    'fresh', 'fried', 'frill', 'frisk', 'from', 'front', 'frost', 'froth', 'frown', 'froze', 'fruit', 'gag',
    'gains', 'gala', 'game', 'gap', 'gas', 'gave', 'gear', 'gecko', 'geek', 'gem', 'genre', 'gift',
    'gig', 'gills', 'given', 'giver', 'glad', 'glass', 'glide', 'gloss', 'glove', 'glow', 'glue', 'goal',
    'going', 'golf', 'gong', 'good', 'gooey', 'goofy', 'gore', 'gown', 'grab', 'grain', 'grant', 'grape',
    'graph', 'grasp', 'grass', 'grave', 'gravy', 'gray', 'green', 'greet', 'grew', 'grid', 'grief', 'grill',
    'grip', 'grit', 'groom', 'grope', 'growl', 'grub', 'grunt', 'guide', 'gulf', 'gulp', 'gummy', 'guru',
    'gush', 'gut', 'guy', 'habit', 'half', 'halo', 'halt', 'happy', 'harm', 'hash', 'hasty', 'hatch',
    'hate', 'haven', 'hazel', 'hazy', 'heap', 'heat', 'heave', 'hedge', 'hefty', 'help', 'herbs', 'hers',
    'hub', 'hug', 'hula', 'hull', 'human', 'humid', 'hump', 'hung', 'hunk', 'hunt', 'hurry', 'hurt',
    'hush', 'hut', 'ice', 'icing', 'icon', 'icy', 'igloo', 'image', 'ion', 'iron', 'islam', 'issue',
    'item', 'ivory', 'ivy', 'jab', 'jam', 'jaws', 'jazz', 'jeep', 'jelly', 'jet', 'jiffy', 'job',
    'jog', 'jolly', 'jolt', 'jot', 'joy', 'judge', 'juice', 'juicy', 'july', 'jumbo', 'jump', 'junky',
    'juror', 'jury', 'keep', 'keg', 'kept', 'kick', 'kilt', 'king', 'kite', 'kitty', 'kiwi', 'knee',
    'knelt', 'koala', 'kung', 'ladle', 'lady', 'lair', 'lake', 'lance', 'land', 'lapel', 'large', 'lash',
    'lasso', 'last', 'latch', 'late', 'lazy', 'left', 'legal', 'lemon', 'lend', 'lens', 'lent', 'level',
    'lever', 'lid', 'life', 'lift', 'lilac', 'lily', 'limb', 'limes', 'line', 'lint', 'lion', 'lip',
    'list', 'lived', 'liver', 'lunar', 'lunch', 'lung', 'lurch', 'lure', 'lurk', 'lying', 'lyric', 'mace',
    'maker', 'malt', 'mama', 'mango', 'manor', 'many', 'map', 'march', 'mardi', 'marry', 'mash', 'match',
    'mate', 'math', 'moan', 'mocha', 'moist', 'mold', 'mom', 'moody', 'mop', 'morse', 'most', 'motor',
    'motto', 'mount', 'mouse', 'mousy', 'mouth', 'move', 'movie', 'mower', 'mud', 'mug', 'mulch', 'mule',
    'mull', 'mumbo', 'mummy', 'mural', 'muse', 'music', 'musky', 'mute', 'nacho', 'nag', 'nail', 'name',
    'nanny', 'nap', 'navy', 'near', 'neat', 'neon', 'nerd', 'nest', 'net', 'next', 'niece', 'ninth',
    'nutty', 'oak', 'oasis', 'oat', 'ocean', 'oil', 'old', 'olive', 'omen', 'onion', 'only', 'ooze',
    'opal', 'open', 'opera', 'opt', 'otter', 'ouch', 'ounce', 'outer', 'oval', 'oven', 'owl', 'ozone',
    'pace', 'pagan', 'pager', 'palm', 'panda', 'panic', 'pants', 'panty', 'paper', 'park', 'party', 'pasta',
    'patch', 'path', 'patio', 'payer', 'pecan', 'penny', 'pep', 'perch', 'perky', 'perm', 'pest', 'petal',
    'petri', 'petty', 'photo', 'plank', 'plant', 'plaza', 'plead', 'plot', 'plow', 'pluck', 'plug', 'plus',
    'poach', 'pod', 'poem', 'poet', 'pogo', 'point', 'poise', 'poker', 'polar', 'polio', 'polka', 'polo',
    'pond', 'pony', 'poppy', 'pork', 'poser', 'pouch', 'pound', 'pout', 'power', 'prank', 'press', 'print',
    'prior', 'prism', 'prize', 'probe', 'prong', 'proof', 'props', 'prude', 'prune', 'pry', 'pug', 'pull',
    'pulp', 'pulse', 'puma', 'punch', 'punk', 'pupil', 'puppy', 'purr', 'purse', 'push', 'putt', 'quack',
    'quake', 'query', 'quiet', 'quill', 'quilt', 'quit', 'quota', 'quote', 'rabid', 'race', 'rack', 'radar',
    'radio', 'raft', 'rage', 'raid', 'rail', 'rake', 'rally', 'ramp', 'ranch', 'range', 'rank', 'rant',
    'rash', 'raven', 'reach', 'react', 'ream', 'rebel', 'recap', 'relax', 'relay', 'relic', 'remix', 'repay',
    'repel', 'reply', 'rerun', 'reset', 'rhyme', 'rice', 'rich', 'ride', 'rigid', 'rigor', 'rinse', 'riot',
    'ripen', 'rise', 'risk', 'ritzy', 'rival', 'river', 'roast', 'robe', 'robin', 'rock', 'rogue', 'roman',
    'romp', 'rope', 'rover', 'royal', 'ruby', 'rug', 'ruin', 'rule', 'runny', 'rush', 'rust', 'rut',
    'sadly', 'sage', 'said', 'saint', 'salad', 'salon', 'salsa', 'salt', 'same', 'sandy', 'santa', 'satin',
    'sauna', 'saved', 'savor', 'sax', 'say', 'scale', 'scam', 'scan', 'scare', 'scarf', 'scary', 'scoff',
    'scold', 'scoop', 'scoot', 'scope', 'score', 'scorn', 'scout', 'scowl', 'scrap', 'scrub', 'scuba', 'scuff',
    'sect', 'sedan', 'self', 'send', 'sepia', 'serve', 'set', 'seven', 'shack', 'shade', 'shady', 'shaft',
    'shaky', 'sham', 'shape', 'share', 'sharp', 'shed', 'sheep', 'sheet', 'shelf', 'shell', 'shine', 'shiny',
    'ship', 'shirt', 'shock', 'shop', 'shore', 'shout', 'shove', 'shown', 'showy', 'shred', 'shrug', 'shun',
    'shush', 'shut', 'shy', 'sift', 'silk', 'silly', 'silo', 'sip', 'siren', 'sixth', 'size', 'skate',
    'skew', 'skid', 'skier', 'skies', 'skip', 'skirt', 'skit', 'sky', 'slab', 'slack', 'slain', 'slam',
    'slang', 'slash', 'slate', 'slaw', 'sled', 'sleek', 'sleep', 'sleet', 'slept', 'slice', 'slick', 'slimy',
    'sling', 'slip', 'slit', 'slob', 'slot', 'slug', 'slum', 'slurp', 'slush', 'small', 'smash', 'smell',
    'smile', 'smirk', 'smog', 'snack', 'snap', 'snare', 'snarl', 'sneak', 'sneer', 'sniff', 'snore', 'snort',
    'snout', 'snowy', 'snub', 'snuff', 'speak', 'speed', 'spend', 'spent', 'spew', 'spied', 'spill', 'spiny',
    'spoil', 'spoke', 'spoof', 'spool', 'spoon', 'sport', 'spot', 'spout', 'spray', 'spree', 'spur', 'squad',
    'squat', 'squid', 'stack', 'staff', 'stage', 'stain', 'stall', 'stamp', 'stand', 'stank', 'stark', 'start',
    'stash', 'state', 'stays', 'steam', 'steep', 'stem', 'step', 'stew', 'stick', 'sting', 'stir', 'stock',
    'stole', 'stomp', 'stony', 'stood', 'stool', 'stoop', 'stop', 'storm', 'stout', 'stove', 'straw', 'stray',
    'strut', 'stuck', 'stud', 'stuff', 'stump', 'stung', 'stunt', 'suds', 'sugar', 'sulk', 'surf', 'sushi',
    'swab', 'swan', 'swarm', 'sway', 'swear', 'sweat', 'sweep', 'swell', 'swept', 'swim', 'swing', 'swipe',
    'swirl', 'swoop', 'swore', 'syrup', 'tacky', 'taco', 'tag', 'take', 'tall', 'talon', 'tamer', 'tank',
    'taper', 'taps', 'tarot', 'tart', 'task', 'taste', 'tasty', 'taunt', 'thank', 'thaw', 'theft', 'theme',
    'thigh', 'thing', 'think', 'thong', 'thorn', 'those', 'throb', 'thud', 'thumb', 'thump', 'thus', 'tiara',
    'tidal', 'tidy', 'tiger', 'tile', 'tilt', 'tint', 'tiny', 'trace', 'track', 'trade', 'train', 'trait',
    'trap', 'trash', 'tray', 'treat', 'tree', 'trek', 'trend', 'trial', 'tribe', 'trick', 'trio', 'trout',
    'truce', 'truck', 'trump', 'trunk', 'try', 'tug', 'tulip', 'tummy', 'turf', 'tusk', 'tutor', 'tutu',
    'tux', 'tweak', 'tweet', 'twice', 'twine', 'twins', 'twirl', 'twist', 'uncle', 'uncut', 'undo', 'unify',
    'union', 'unit', 'untie', 'upon', 'upper', 'urban', 'used', 'user', 'usher', 'utter', 'value', 'vapor',
    'vegan', 'venue', 'verse', 'vest', 'veto', 'vice', 'video', 'view', 'viral', 'virus', 'visa', 'visor',
    'vixen', 'vocal', 'voice', 'void', 'volt', 'voter', 'vowel', 'wad', 'wafer', 'wager', 'wages', 'wagon',
    'wake', 'walk', 'wand', 'wasp', 'watch', 'water', 'wavy', 'wheat', 'whiff', 'whole', 'whoop', 'wick',
    'widen', 'widow', 'width', 'wife', 'wifi', 'wilt', 'wimp', 'wind', 'wing', 'wink', 'wipe', 'wired',
    'wiry', 'wise', 'wish', 'wispy', 'wok', 'wolf', 'womb', 'wool', 'woozy', 'word', 'work', 'worry',
    'wound', 'woven', 'wrath', 'wreck', 'wrist', 'xerox', 'yahoo', 'yam', 'yard', 'year', 'yeast', 'yelp',
    'yield', 'yodel', 'yoga', 'yoyo', 'yummy', 'zebra', 'zero', 'zesty', 'zippy', 'zone', 'zoom',
];

// ============================================================================ entry point

if (!defined('FLATZHARE_NO_MAIN')) {
    if (PHP_SAPI === 'cli') {
        /** @var list<string> $cliArgs */
        $cliArgs = $_SERVER['argv'] ?? [];
        exit(cli($cliArgs));
    }
    main();
}
