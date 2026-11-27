<?php

declare(strict_types=1);

namespace Flatzhare\Tests;

use Opis\JsonSchema\Validator;
use PDO;
use PHPUnit\Framework\TestCase;
use RuntimeException;
use Symfony\Component\Yaml\Yaml;

/**
 * End-to-end tests: starts `php -S` with index.php and checks every response body against
 * contract/openapi.yaml. Uses a temporary SQLite file, or FLATZHARE_DB_DSN (MariaDB in CI).
 */
final class ApiTest extends TestCase
{
    private const CONTRACT_ID = 'https://flatzhare.test/openapi.json';

    /** @var resource|null */
    private static $server = null;
    private static string $baseUrl = '';
    private static ?string $sqliteFile = null;
    private static Validator $validator;

    public static function setUpBeforeClass(): void
    {
        $port = 18000 + random_int(0, 999);
        self::$baseUrl = "http://127.0.0.1:$port";

        $env = getenv();
        if (($env['FLATZHARE_DB_DSN'] ?? '') === '') {
            self::$sqliteFile = sys_get_temp_dir() . '/flatzhare-test-' . bin2hex(random_bytes(4)) . '.sqlite';
            $env['FLATZHARE_DB_DSN'] = 'sqlite:' . self::$sqliteFile;
        }
        $env += [
            'FLATZHARE_JOIN_BASE_URL' => 'https://flatzhare.test',
            'FLATZHARE_MIN_APP_VERSION' => '1.0.0',
            'FLATZHARE_JOIN_LIMIT_IP' => '1000',
            'FLATZHARE_CREATE_LIMIT_IP' => '1000',
            'FLATZHARE_RESERVE_LIMIT_IP' => '1000',
            'FLATZHARE_JOIN_LIMIT_FLAT' => '5',
        ];
        foreach ($env as $key => $value) {
            putenv("$key=$value");
        }

        $root = dirname(__DIR__);
        $server = proc_open(
            [PHP_BINARY, '-S', "127.0.0.1:$port", $root . '/index.php'],
            [0 => ['pipe', 'r'], 1 => ['file', '/dev/null', 'w'], 2 => ['file', '/dev/null', 'w']],
            $pipes,
            $root,
            $env,
        );
        if ($server === false) {
            throw new RuntimeException('Could not start php -S.');
        }
        self::$server = $server;
        for ($i = 0; $i < 100; $i++) {
            if (@fsockopen('127.0.0.1', $port) !== false) {
                break;
            }
            usleep(50_000);
        }

        $contract = Yaml::parseFile($root . '/../contract/openapi.yaml');
        self::$validator = new Validator();
        self::$validator->resolver()?->registerRaw(
            json_decode((string) json_encode($contract), false),
            self::CONTRACT_ID,
        );
    }

    public static function tearDownAfterClass(): void
    {
        if (self::$server !== null) {
            proc_terminate(self::$server);
            proc_close(self::$server);
        }
        if (self::$sqliteFile !== null) {
            foreach (['', '-wal', '-shm'] as $suffix) {
                @unlink(self::$sqliteFile . $suffix);
            }
        }
    }

    // ------------------------------------------------------------------ helpers

    /**
     * @param non-empty-string $method
     * @param array<string, mixed>|null $body
     * @param array<string, string> $headers
     * @return array{status: int, body: mixed, raw: string}
     */
    private static function call(string $method, string $path, ?array $body = null, ?string $token = null, array $headers = []): array
    {
        $headers += ['X-Flatzhare-App-Version' => '1.0.0'];
        if ($token !== null) {
            $headers['Authorization'] = 'Bearer ' . $token;
        }
        if ($body !== null) {
            $headers['Content-Type'] = 'application/json';
        }
        $lines = [];
        foreach ($headers as $name => $value) {
            $lines[] = "$name: $value";
        }
        $curl = curl_init(self::$baseUrl . $path);
        curl_setopt_array($curl, [
            CURLOPT_CUSTOMREQUEST => $method,
            CURLOPT_HTTPHEADER => $lines,
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_TIMEOUT => 10,
        ]);
        if ($body !== null) {
            curl_setopt($curl, CURLOPT_POSTFIELDS, json_encode($body, JSON_THROW_ON_ERROR));
        }
        $raw = curl_exec($curl);
        $raw = is_string($raw) ? $raw : '';
        $status = (int) curl_getinfo($curl, CURLINFO_RESPONSE_CODE);

        return [
            'status' => $status,
            'body' => $raw === '' ? null : json_decode($raw, true),
            'raw' => $raw,
        ];
    }

    /** @param array{status: int, body: mixed, raw: string} $res */
    private static function assertMatches(string $schema, array $res, int $status): void
    {
        self::assertSame($status, $res['status'], $res['raw']);
        $result = self::$validator->validate(
            json_decode($res['raw'], false),
            (object) ['$ref' => self::CONTRACT_ID . '#/components/schemas/' . $schema],
        );
        $error = $result->error();
        self::assertNull($error, $error === null ? '' : "Response does not match $schema: " . json_encode(
            (new \Opis\JsonSchema\Errors\ErrorFormatter())->format($error),
        ) . "\n" . $res['raw']);
    }

    /** @param array{status: int, body: mixed, raw: string} $res */
    private static function assertError(array $res, int $status, string $code): void
    {
        self::assertMatches('ErrorBody', $res, $status);
        self::assertIsArray($res['body']);
        self::assertSame($code, $res['body']['error']['code']);
    }

    /** @return array{token: string, state: array<string, mixed>} */
    private static function createFlat(string $member = 'Anna'): array
    {
        $res = self::call('POST', '/v1/flats', ['code' => self::reserveCode(), 'member_name' => $member]);
        self::assertMatches('Session', $res, 201);
        /** @var array{token: string, state: array<string, mixed>} */
        return $res['body'];
    }

    private static function reserveCode(): string
    {
        $res = self::call('POST', '/v1/flats/code');
        self::assertMatches('CodeReservation', $res, 201);
        self::assertIsArray($res['body']);
        self::assertIsString($res['body']['code']);

        return $res['body']['code'];
    }

    /** @return array{token: string, state: array<string, mixed>} */
    private static function join(string $code, string $member): array
    {
        $res = self::call('POST', '/v1/flats/join', ['code' => $code, 'member_name' => $member]);
        self::assertMatches('Session', $res, 200);
        /** @var array{token: string, state: array<string, mixed>} */
        return $res['body'];
    }

    private static function pdo(): PDO
    {
        $dsn = (string) getenv('FLATZHARE_DB_DSN');
        $user = getenv('FLATZHARE_DB_USER');
        $pass = getenv('FLATZHARE_DB_PASS');

        return new PDO($dsn, $user === false ? null : $user, $pass === false ? null : $pass, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
    }

    // ------------------------------------------------------------------ tests

    public function testHealth(): void
    {
        $res = self::call('GET', '/v1/health');
        self::assertMatches('Health', $res, 200);
    }

    public function testUnknownEndpointAndMethod(): void
    {
        self::assertError(self::call('GET', '/v1/nope'), 404, 'not_found');
        self::assertError(self::call('PUT', '/v1/flat'), 405, 'method_not_allowed');
        self::assertError(self::call('GET', '/config.php'), 404, 'not_found');
    }

    public function testPreflight(): void
    {
        self::assertSame(204, self::call('OPTIONS', '/v1/flat')['status']);
    }

    public function testCreateFlat(): void
    {
        $code = self::reserveCode();
        $res = self::call('POST', '/v1/flats', ['code' => strtoupper(str_replace('-', ' ', $code)), 'member_name' => '  Anna   B. ']);
        self::assertMatches('Session', $res, 201);
        self::assertIsArray($res['body']);
        $state = $res['body']['state'];
        // The flat gets exactly the code the app showed.
        self::assertSame($code, $state['flat']['code']);
        // A flat has no free-text name (it could leak the address); the code is its name.
        self::assertArrayNotHasKey('name', $state['flat']);
        self::assertSame('Anna B.', $state['members'][0]['name']);
        self::assertMatchesRegularExpression('/^[a-z]+(-[a-z]+){3}$/', $state['flat']['code']);
        self::assertSame('https://flatzhare.test/join/' . $state['flat']['code'], $state['flat']['join_url']);
        self::assertCount(1, $state['members']);
        self::assertSame($state['me_id'], $state['members'][0]['id']);
        self::assertSame('present', $state['members'][0]['status']);
    }

    public function testCreateFlatValidation(): void
    {
        $code = self::reserveCode();
        self::assertError(self::call('POST', '/v1/flats', []), 422, 'validation_failed');
        self::assertError(self::call('POST', '/v1/flats', ['member_name' => 'Anna']), 422, 'validation_failed');
        self::assertError(self::call('POST', '/v1/flats', ['code' => 'not a code', 'member_name' => 'Anna']), 422, 'validation_failed');
        self::assertError(self::call('POST', '/v1/flats', ['code' => $code, 'member_name' => str_repeat('x', 41)]), 422, 'validation_failed');
        self::assertError(self::call('POST', '/v1/flats', ['code' => $code, 'member_name' => '   ']), 422, 'validation_failed');
        self::assertError(self::call('POST', '/v1/flats', ['code' => $code, 'member_name' => 42]), 422, 'validation_failed');
        $res = self::call('POST', '/v1/flats', null, null, ['Content-Type' => 'application/json']);
        self::assertError($res, 422, 'validation_failed');
    }

    public function testOnlyReservedCodesCreateFlats(): void
    {
        // A client can't pick its own code: unreserved codes are refused.
        self::assertError(self::call('POST', '/v1/flats', ['code' => 'acid-acid-acid-acid', 'member_name' => 'Anna']), 409, 'code_expired');

        $code = self::reserveCode();
        self::assertMatches('Session', self::call('POST', '/v1/flats', ['code' => $code, 'member_name' => 'Anna']), 201);
        // Each reservation works once.
        self::assertError(self::call('POST', '/v1/flats', ['code' => $code, 'member_name' => 'Ben']), 409, 'code_expired');

        $expired = self::reserveCode();
        self::pdo()->prepare('UPDATE code_reservations SET expires_at = ? WHERE code = ?')->execute([time() - 1, $expired]);
        $res = self::call('POST', '/v1/flats', ['code' => $expired, 'member_name' => 'Anna']);
        self::assertMatches('ErrorBody', $res, 409);
        self::assertError($res, 409, 'code_expired');
    }

    public function testReservedCodesAreNotHandedOutTwice(): void
    {
        $codes = [];
        for ($i = 0; $i < 20; $i++) {
            $codes[] = self::reserveCode();
        }
        self::assertCount(20, array_unique($codes));
        $held = self::pdo()->prepare('SELECT COUNT(*) FROM code_reservations WHERE code IN (' . implode(',', array_fill(0, 20, '?')) . ') AND expires_at > ?');
        $held->execute([...$codes, time()]);
        self::assertSame(20, (int) $held->fetchColumn());
    }

    public function testJoinIsCaseAndSeparatorInsensitive(): void
    {
        $owner = self::createFlat();
        $code = $owner['state']['flat']['code'];
        $messy = '  ' . strtoupper(str_replace('-', ' . ', $code)) . ' ';
        $jonas = self::join($messy, 'Jonas');

        self::assertSame($owner['state']['flat']['id'], $jonas['state']['flat']['id']);
        self::assertCount(2, $jonas['state']['members']);
        self::assertNotSame($owner['token'], $jonas['token']);

        $res = self::call('GET', '/v1/flat', null, $owner['token']);
        self::assertMatches('FlatState', $res, 200);
        self::assertIsArray($res['body']);
        self::assertSame($owner['state']['me_id'], $res['body']['me_id']);
        self::assertCount(2, $res['body']['members']);
    }

    public function testJoinErrors(): void
    {
        self::assertError(self::call('POST', '/v1/flats/join', ['code' => 'not a code', 'member_name' => 'X']), 422, 'validation_failed');
        // Valid words, but (almost certainly) no flat has this code.
        self::assertError(self::call('POST', '/v1/flats/join', ['code' => 'acid-acid-acid-acid', 'member_name' => 'X']), 404, 'not_found');
    }

    public function testJoinIsRateLimitedPerFlat(): void
    {
        $code = self::createFlat()['state']['flat']['code'];
        for ($i = 1; $i <= 5; $i++) {
            self::join($code, "Guest $i");
        }
        self::assertError(self::call('POST', '/v1/flats/join', ['code' => $code, 'member_name' => 'Guest 6']), 429, 'rate_limited');
    }

    public function testTokenIsRequired(): void
    {
        self::assertError(self::call('GET', '/v1/flat'), 401, 'unauthorized');
        self::assertError(self::call('GET', '/v1/flat', null, 'bogus'), 401, 'unauthorized');
    }

    public function testOldAppMustUpdate(): void
    {
        $res = self::call('GET', '/v1/flat', null, null, ['X-Flatzhare-App-Version' => '0.9.0']);
        self::assertError($res, 426, 'app_update_required');
        self::assertIsArray($res['body']);
        self::assertSame('1.0.0', $res['body']['error']['min_app_version']);
        // Health stays reachable so old apps can learn the minimum version.
        self::assertSame(200, self::call('GET', '/v1/health', null, null, ['X-Flatzhare-App-Version' => '0.9.0'])['status']);
    }

    /** @param array{token: string, state: array<string, mixed>} $member */
    private static function mePath(array $member): string
    {
        $id = $member['state']['me_id'];
        self::assertIsString($id);

        return '/v1/members/' . $id;
    }

    public function testUpdateMemberWithOptimisticConcurrency(): void
    {
        $owner = self::createFlat();
        $version = $owner['state']['members'][0]['version'];

        $res = self::call('PATCH', self::mePath($owner), ['name' => 'Anna M.'], $owner['token'], ['If-Match' => (string) $version]);
        self::assertMatches('Member', $res, 200);
        self::assertIsArray($res['body']);
        self::assertSame($version + 1, $res['body']['version']);

        $stale = self::call('PATCH', self::mePath($owner), ['name' => 'Anna X.'], $owner['token'], ['If-Match' => (string) $version]);
        self::assertError($stale, 409, 'conflict');
    }

    public function testAnyMemberCanEditAnother(): void
    {
        $owner = self::createFlat();
        $jonas = self::join($owner['state']['flat']['code'], 'Jonas');
        $until = date('Y-m-d', strtotime('+7 days'));

        // Anna pauses Jonas (e.g. he forgot before leaving on holiday).
        $res = self::call('PATCH', self::mePath($jonas), ['status' => 'away', 'away_until' => $until], $owner['token']);
        self::assertMatches('Member', $res, 200);
        self::assertIsArray($res['body']);
        self::assertSame([$jonas['state']['me_id'], 'away', $until], [$res['body']['id'], $res['body']['status'], $res['body']['away_until']]);
        $res = self::call('PATCH', self::mePath($jonas), ['name' => 'Jonas K.'], $owner['token']);
        self::assertIsArray($res['body']);
        self::assertSame('Jonas K.', $res['body']['name']);

        // Members of other flats (and removed members) are not found.
        $stranger = self::createFlat();
        self::assertError(self::call('PATCH', self::mePath($jonas), ['name' => 'Hacked'], $stranger['token']), 404, 'not_found');
        self::assertSame(204, self::call('DELETE', self::mePath($jonas), null, $owner['token'])['status']);
        self::assertError(self::call('PATCH', self::mePath($jonas), ['name' => 'Ghost'], $owner['token']), 404, 'not_found');
    }

    public function testRotateCode(): void
    {
        $owner = self::createFlat();
        $old = $owner['state']['flat']['code'];

        $res = self::call('POST', '/v1/flat/code', null, $owner['token']);
        self::assertMatches('FlatCode', $res, 200);
        self::assertIsArray($res['body']);
        $new = $res['body']['code'];
        self::assertNotSame($old, $new);

        self::assertError(self::call('POST', '/v1/flats/join', ['code' => $old, 'member_name' => 'Late']), 404, 'not_found');
        self::join($new, 'On time');
        // The existing member keeps working.
        self::assertSame(200, self::call('GET', '/v1/flat', null, $owner['token'])['status']);
    }

    public function testAwayAndBack(): void
    {
        $owner = self::createFlat();
        $me = $owner['state']['members'][0];
        $from = date('Y-m-d');
        $until = date('Y-m-d', strtotime('+14 days'));

        $res = self::call('PATCH', self::mePath($owner), ['status' => 'away', 'away_from' => $from, 'away_until' => $until], $owner['token'], ['If-Match' => (string) $me['version']]);
        self::assertMatches('Member', $res, 200);
        self::assertIsArray($res['body']);
        self::assertSame(['away', $from, $until], [$res['body']['status'], $res['body']['away_from'], $res['body']['away_until']]);

        // Renaming alone leaves the status alone.
        $res = self::call('PATCH', self::mePath($owner), ['name' => 'Anna B.'], $owner['token']);
        self::assertMatches('Member', $res, 200);
        self::assertIsArray($res['body']);
        self::assertSame(['Anna B.', 'away'], [$res['body']['name'], $res['body']['status']]);

        $res = self::call('PATCH', self::mePath($owner), ['status' => 'present'], $owner['token']);
        self::assertMatches('Member', $res, 200);
        self::assertIsArray($res['body']);
        self::assertSame(['present', null, null], [$res['body']['status'], $res['body']['away_from'], $res['body']['away_until']]);
    }

    public function testAwayValidation(): void
    {
        $owner = self::createFlat();
        $token = $owner['token'];
        $path = self::mePath($owner);
        $yesterday = date('Y-m-d', strtotime('-2 days'));
        self::assertError(self::call('PATCH', $path, ['status' => 'gone'], $token), 422, 'validation_failed');
        self::assertError(self::call('PATCH', $path, ['status' => 'away', 'away_until' => '2026-02-30'], $token), 422, 'validation_failed');
        self::assertError(self::call('PATCH', $path, ['status' => 'away', 'away_until' => $yesterday], $token), 422, 'validation_failed');
        self::assertError(self::call('PATCH', $path, ['status' => 'away', 'away_from' => '2030-01-10', 'away_until' => '2030-01-01'], $token), 422, 'validation_failed');
    }

    public function testAwayEndsAutomatically(): void
    {
        $owner = self::createFlat();
        $res = self::call('PATCH', self::mePath($owner), ['status' => 'away', 'away_until' => date('Y-m-d', strtotime('+1 day'))], $owner['token']);
        self::assertSame(200, $res['status']);
        // Pretend the trip ended a few days ago.
        self::pdo()->prepare('UPDATE members SET away_until = ? WHERE id = ?')
            ->execute([date('Y-m-d', strtotime('-3 days')), $owner['state']['me_id']]);

        $res = self::call('GET', '/v1/flat', null, $owner['token']);
        self::assertMatches('FlatState', $res, 200);
        self::assertIsArray($res['body']);
        self::assertSame('present', $res['body']['members'][0]['status']);
        self::assertNull($res['body']['members'][0]['away_until']);
    }

    public function testRemoveMemberRevokesToken(): void
    {
        $owner = self::createFlat();
        $jonas = self::join($owner['state']['flat']['code'], 'Jonas');

        $res = self::call('DELETE', '/v1/members/' . $jonas['state']['me_id'], null, $owner['token']);
        self::assertSame(204, $res['status']);
        self::assertSame('', $res['raw']);
        self::assertError(self::call('GET', '/v1/flat', null, $jonas['token']), 401, 'unauthorized');
        self::assertError(self::call('DELETE', '/v1/members/' . $jonas['state']['me_id'], null, $owner['token']), 404, 'not_found');

        $state = self::call('GET', '/v1/flat', null, $owner['token']);
        self::assertIsArray($state['body']);
        self::assertCount(1, $state['body']['members']);
    }

    public function testLeaveFlat(): void
    {
        $owner = self::createFlat();
        self::assertSame(204, self::call('DELETE', '/v1/members/' . $owner['state']['me_id'], null, $owner['token'])['status']);
        self::assertError(self::call('GET', '/v1/flat', null, $owner['token']), 401, 'unauthorized');
    }

    public function testCannotRemoveMemberOfAnotherFlat(): void
    {
        $a = self::createFlat();
        $b = self::createFlat();
        self::assertError(self::call('DELETE', '/v1/members/' . $b['state']['me_id'], null, $a['token']), 404, 'not_found');
    }

    public function testServerStoresOnlyTokenHashes(): void
    {
        $owner = self::createFlat();
        $stmt = self::pdo()->prepare('SELECT token_hash FROM members WHERE id = ?');
        $stmt->execute([$owner['state']['me_id']]);
        $row = $stmt->fetch(PDO::FETCH_ASSOC);
        self::assertIsArray($row);
        self::assertSame(hash('sha256', $owner['token']), $row['token_hash']);
    }

    // ------------------------------------------------------------------ to-dos

    /** @return array<string, mixed> */
    private static function addTodo(string $token, string $text, bool $priority = false): array
    {
        $res = self::call('POST', '/v1/todos', ['text' => $text, 'priority' => $priority], $token);
        self::assertMatches('Todo', $res, 201);
        self::assertIsArray($res['body']);

        return $res['body'];
    }

    /** @return list<array<string, mixed>> */
    private static function todos(string $token): array
    {
        $res = self::call('GET', '/v1/todos', null, $token);
        self::assertMatches('TodoList', $res, 200);
        self::assertIsArray($res['body']);

        return $res['body']['items'];
    }

    /**
     * @param array<string, mixed> $todo
     * @param array<string, mixed> $changes
     * @return array{status: int, body: mixed, raw: string}
     */
    private static function putTodo(string $token, array $todo, array $changes): array
    {
        $body = $changes + [
            'text' => $todo['text'],
            'priority' => $todo['priority'],
            'done' => $todo['done_at'] !== null,
        ];

        return self::call('PUT', '/v1/todos/' . $todo['id'], $body, $token, ['If-Match' => (string) $todo['version']]);
    }

    public function testTodosCrud(): void
    {
        $owner = self::createFlat();
        $token = $owner['token'];
        $me = $owner['state']['me_id'];
        self::assertSame([], self::todos($token));

        $milk = self::addTodo($token, '  Buy   milk ');
        self::assertSame('Buy milk', $milk['text']);
        self::assertFalse($milk['priority']);
        self::assertSame($me, $milk['created_by']);
        self::assertNull($milk['done_at']);

        $res = self::putTodo($token, $milk, ['text' => 'Buy oat milk', 'priority' => true]);
        self::assertMatches('Todo', $res, 200);
        self::assertIsArray($res['body']);
        self::assertSame('Buy oat milk', $res['body']['text']);
        self::assertTrue($res['body']['priority']);
        self::assertSame($milk['version'] + 1, $res['body']['version']);

        $res = self::putTodo($token, $res['body'], ['done' => true]);
        self::assertMatches('Todo', $res, 200);
        self::assertIsArray($res['body']);
        self::assertNotNull($res['body']['done_at']);
        self::assertSame($me, $res['body']['done_by']);
        $doneAt = $res['body']['done_at'];

        // Ticking an already done to-do keeps when it was done.
        $res = self::putTodo($token, $res['body'], ['done' => true, 'text' => 'Oat milk']);
        self::assertIsArray($res['body']);
        self::assertSame($doneAt, $res['body']['done_at']);

        $res = self::putTodo($token, $res['body'], ['done' => false]);
        self::assertIsArray($res['body']);
        self::assertNull($res['body']['done_at']);
        self::assertNull($res['body']['done_by']);

        $res = self::call('DELETE', '/v1/todos/' . $milk['id'], null, $token, ['If-Match' => (string) $res['body']['version']]);
        self::assertSame(204, $res['status']);
        self::assertSame([], self::todos($token));
        self::assertError(self::call('DELETE', '/v1/todos/' . $milk['id'], null, $token), 404, 'not_found');
    }

    public function testTodoOrder(): void
    {
        $owner = self::createFlat();
        $token = $owner['token'];
        $a = self::addTodo($token, 'A');
        $b = self::addTodo($token, 'B (priority)', true);
        $c = self::addTodo($token, 'C');
        $d = self::addTodo($token, 'D (priority)', true);
        $e = self::addTodo($token, 'E (done first)');
        $f = self::addTodo($token, 'F (done second)');
        self::putTodo($token, $e, ['done' => true]);
        sleep(1); // done_at has second precision
        self::putTodo($token, $f, ['done' => true]);

        $ids = array_column(self::todos($token), 'id');
        self::assertSame([$d['id'], $b['id'], $c['id'], $a['id'], $f['id'], $e['id']], $ids);
    }

    public function testTodoValidation(): void
    {
        $owner = self::createFlat();
        $token = $owner['token'];
        self::assertError(self::call('POST', '/v1/todos', ['text' => '   '], $token), 422, 'validation_failed');
        self::assertError(self::call('POST', '/v1/todos', ['text' => str_repeat('x', 501)], $token), 422, 'validation_failed');
        self::assertError(self::call('POST', '/v1/todos', ['text' => 'x', 'priority' => 'yes'], $token), 422, 'validation_failed');

        $todo = self::addTodo($token, 'x');
        // PUT replaces everything, so every field is required.
        $res = self::call('PUT', '/v1/todos/' . $todo['id'], ['text' => 'y', 'priority' => false], $token);
        self::assertError($res, 422, 'validation_failed');
    }

    public function testTodoOptimisticConcurrency(): void
    {
        $owner = self::createFlat();
        $todo = self::addTodo($owner['token'], 'Trash');
        self::assertSame(200, self::putTodo($owner['token'], $todo, ['text' => 'Trash out'])['status']);
        // $todo still has the old version.
        self::assertError(self::putTodo($owner['token'], $todo, ['done' => true]), 409, 'conflict');
        self::assertError(
            self::call('DELETE', '/v1/todos/' . $todo['id'], null, $owner['token'], ['If-Match' => (string) $todo['version']]),
            409,
            'conflict',
        );
    }

    public function testTodosAreIsolatedPerFlat(): void
    {
        $a = self::createFlat();
        $b = self::createFlat();
        $todo = self::addTodo($a['token'], 'Secret plan');
        self::assertSame([], self::todos($b['token']));
        self::assertError(self::putTodo($b['token'], $todo, ['done' => true]), 404, 'not_found');
        self::assertError(self::call('DELETE', '/v1/todos/' . $todo['id'], null, $b['token']), 404, 'not_found');
        self::assertError(self::call('GET', '/v1/todos'), 401, 'unauthorized');
    }

    public function testDoneTodosArePurged(): void
    {
        $owner = self::createFlat();
        $token = $owner['token'];
        $old = self::addTodo($token, 'Old');
        $recent = self::addTodo($token, 'Recent');
        self::putTodo($token, $old, ['done' => true]);
        self::putTodo($token, $recent, ['done' => true]);
        self::pdo()->prepare('UPDATE todos SET done_at = ? WHERE id = ?')
            ->execute([gmdate('Y-m-d\TH:i:s\Z', strtotime('-8 days')), $old['id']]);

        $res = self::call('GET', '/v1/todos', null, $token);
        self::assertMatches('TodoList', $res, 200);
        self::assertIsArray($res['body']);
        self::assertSame(7, $res['body']['done_retention_days']);
        self::assertSame([$recent['id']], array_column($res['body']['items'], 'id'));
    }

    public function testRemovedMemberIsUnlinkedFromTodos(): void
    {
        $owner = self::createFlat();
        $jonas = self::join($owner['state']['flat']['code'], 'Jonas');
        $todo = self::addTodo($jonas['token'], 'Fix the lamp');
        self::assertSame(204, self::call('DELETE', '/v1/members/' . $jonas['state']['me_id'], null, $owner['token'])['status']);

        $items = self::todos($owner['token']);
        self::assertCount(1, $items);
        self::assertSame($todo['id'], $items[0]['id']);
        self::assertNull($items[0]['created_by']);
    }

    // ------------------------------------------------------------------ sync

    /** @return array{cursor: int, changed: list<string>} */
    private static function changes(string $token, ?int $since): array
    {
        $res = self::call('GET', '/v1/flat/changes' . ($since === null ? '' : "?since=$since"), null, $token);
        self::assertMatches('Changes', $res, 200);
        /** @var array{cursor: int, changed: list<string>} */
        return $res['body'];
    }

    public function testChanges(): void
    {
        $owner = self::createFlat();
        $token = $owner['token'];

        $all = self::changes($token, null);
        self::assertSame(['flat', 'todos'], $all['changed']);
        $cursor = $all['cursor'];
        self::assertSame([], self::changes($token, $cursor)['changed']);

        $todo = self::addTodo($token, 'Plants');
        $next = self::changes($token, $cursor);
        self::assertSame(['todos'], $next['changed']);
        self::assertGreaterThan($cursor, $next['cursor']);
        $cursor = $next['cursor'];

        self::join($owner['state']['flat']['code'], 'Jonas');
        self::putTodo($token, $todo, ['done' => true]);
        $next = self::changes($token, $cursor);
        self::assertSame(['flat', 'todos'], $next['changed']);
        $cursor = $next['cursor'];

        self::assertSame(200, self::call('PATCH', self::mePath($owner), ['name' => 'Anna B'], $token)['status']);
        self::assertSame(['flat'], self::changes($token, $cursor)['changed']);

        // A cursor from the future (e.g. after a restore) gets everything.
        self::assertSame(['flat', 'todos'], self::changes($token, $cursor + 1000)['changed']);
        self::assertError(self::call('GET', '/v1/flat/changes?since=abc', null, $token), 422, 'validation_failed');
    }

    public function testChangesSeeExpiredAwayAndPurge(): void
    {
        $owner = self::createFlat();
        $token = $owner['token'];
        $todo = self::addTodo($token, 'Old');
        self::putTodo($token, $todo, ['done' => true]);
        self::call('PATCH', self::mePath($owner), ['status' => 'away', 'away_until' => date('Y-m-d', strtotime('+1 day'))], $token);
        $cursor = self::changes($token, null)['cursor'];

        $pdo = self::pdo();
        $pdo->prepare('UPDATE members SET away_until = ? WHERE id = ?')->execute([date('Y-m-d', strtotime('-2 days')), $owner['state']['me_id']]);
        $pdo->prepare('UPDATE todos SET done_at = ? WHERE id = ?')->execute([gmdate('Y-m-d\TH:i:s\Z', strtotime('-30 days')), $todo['id']]);

        self::assertSame(['flat', 'todos'], self::changes($token, $cursor)['changed']);
    }
}
