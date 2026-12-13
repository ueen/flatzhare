<?php

declare(strict_types=1);

namespace Flatzhare\Tests;

use Opis\JsonSchema\Validator;
use PDO;
use PHPUnit\Framework\TestCase;
use RuntimeException;
use Symfony\Component\Yaml\Yaml;

use function Flatzhare\join_lookup;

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
            'FLATZHARE_MIN_APP_VERSION' => '1.0.0',
            'FLATZHARE_JOIN_LIMIT_IP' => '1000',
            'FLATZHARE_CREATE_LIMIT_IP' => '1000',
            'FLATZHARE_JOIN_LIMIT_FLAT' => '5',
            'FLATZHARE_CODE_KEY' => self::CODE_KEY,
            'FLATZHARE_CORS_ORIGIN' => 'https://app.example, HTTP://localhost:5080/',
            'FLATZHARE_MAX_BODY_BYTES' => (string) self::MAX_BODY,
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
     * Status and response headers (lower-case names) of a request without a body.
     *
     * @param non-empty-string $method
     * @param array<string, string> $headers
     * @return array{int, array<string, string>}
     */
    private static function headersOf(string $method, string $path, array $headers = []): array
    {
        $headers += ['X-Flatzhare-App-Version' => '1.0.0'];
        $lines = [];
        foreach ($headers as $name => $value) {
            $lines[] = "$name: $value";
        }
        $received = [];
        $curl = curl_init(self::$baseUrl . $path);
        curl_setopt_array($curl, [
            CURLOPT_CUSTOMREQUEST => $method,
            CURLOPT_HTTPHEADER => $lines,
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_TIMEOUT => 10,
            CURLOPT_HEADERFUNCTION => static function ($curl, string $line) use (&$received): int {
                $parts = explode(':', $line, 2);
                if (count($parts) === 2) {
                    $received[strtolower(trim($parts[0]))] = trim($parts[1]);
                }

                return strlen($line);
            },
        ]);
        curl_exec($curl);

        return [(int) curl_getinfo($curl, CURLINFO_RESPONSE_CODE), $received];
    }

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

    /** @return array{token: string, state: array<string, mixed>, join: string} */
    private static function createFlat(string $member = 'Anna', string $name = 'Sunny Side'): array
    {
        $join = self::newJoin();
        $res = self::call('POST', '/v1/flats', ['join' => $join, 'name' => $name, 'member_name' => $member]);
        self::assertMatches('Session', $res, 201);
        /** @var array{token: string, state: array<string, mixed>} $session */
        $session = $res['body'];

        return $session + ['join' => $join];
    }

    /** A join value as the app sends it (base64url of 32 bytes); the app derives it from the 4 words. */
    private static function newJoin(): string
    {
        return rtrim(strtr(base64_encode(random_bytes(32)), '+/', '-_'), '=');
    }

    /** @return array{token: string, state: array<string, mixed>} */
    private static function join(string $join, string $member): array
    {
        $res = self::call('POST', '/v1/flats/join', ['join' => $join, 'member_name' => $member]);
        self::assertMatches('Session', $res, 200);
        /** @var array{token: string, state: array<string, mixed>} */
        return $res['body'];
    }

    private const CODE_KEY = '00112233445566778899aabbccddeeff00112233445566778899aabbccddeeff';

    private const MAX_BODY = 256 * 1024;

    private static function lookup(string $join): string
    {
        return join_lookup((string) base64_decode(strtr($join, '-_', '+/'), true), (string) hex2bin(self::CODE_KEY));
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
        [$status, $headers] = self::headersOf('OPTIONS', '/v1/flat', ['Origin' => 'http://localhost:5080']);
        self::assertSame(204, $status);
        self::assertSame('http://localhost:5080', $headers['access-control-allow-origin'] ?? null);
        self::assertStringContainsString('If-Match', $headers['access-control-allow-headers'] ?? '');
    }

    public function testCorsAllowsOnlyListedOrigins(): void
    {
        [, $allowed] = self::headersOf('GET', '/v1/health', ['Origin' => 'https://app.example']);
        self::assertSame('https://app.example', $allowed['access-control-allow-origin'] ?? null);
        self::assertSame('Origin', $allowed['vary'] ?? null);

        [$status, $other] = self::headersOf('GET', '/v1/health', ['Origin' => 'https://evil.example']);
        self::assertSame(200, $status);
        self::assertArrayNotHasKey('access-control-allow-origin', $other);
        self::assertSame('Origin', $other['vary'] ?? null);

        [, $none] = self::headersOf('GET', '/v1/health');
        self::assertArrayNotHasKey('access-control-allow-origin', $none);
    }

    public function testStatusPageForBrowsers(): void
    {
        foreach (['/', '/v1', '/v1/'] as $path) {
            $res = self::call('GET', $path);
            self::assertSame(200, $res['status'], $path);
            self::assertStringContainsString('The server is running.', $res['raw']);
            self::assertStringContainsString('Address for the app', $res['raw']);
        }
        [, $headers] = self::headersOf('GET', '/');
        self::assertStringStartsWith('text/html', $headers['content-type'] ?? '');
        self::assertSame("default-src 'none'; style-src 'unsafe-inline'; frame-ancestors 'none'", $headers['content-security-policy'] ?? null);
        // A host header is shown on the page, escaped.
        $res = self::call('GET', '/', null, null, ['Host' => 'evil.example"><script>']);
        self::assertStringNotContainsString('<script>', $res['raw']);
    }

    public function testSecurityHeaders(): void
    {
        [, $headers] = self::headersOf('GET', '/v1/nope');
        self::assertSame("default-src 'none'; frame-ancestors 'none'", $headers['content-security-policy'] ?? null);
        self::assertSame('DENY', $headers['x-frame-options'] ?? null);
        self::assertSame('no-referrer', $headers['referrer-policy'] ?? null);
        self::assertSame('nosniff', $headers['x-content-type-options'] ?? null);
        self::assertSame('no-store', $headers['cache-control'] ?? null);
    }

    public function testOversizedBodyIsRefused(): void
    {
        $res = self::call('POST', '/v1/flats', ['join' => self::newJoin(), 'name' => str_repeat('x', self::MAX_BODY), 'member_name' => 'Anna']);
        self::assertError($res, 413, 'payload_too_large');
    }

    public function testCreateFlat(): void
    {
        $res = self::call('POST', '/v1/flats', ['join' => self::newJoin(), 'name' => 'Home', 'member_name' => '  Anna   B. ']);
        self::assertMatches('Session', $res, 201);
        self::assertIsArray($res['body']);
        $state = $res['body']['state'];
        // The name is only for display; the 4-word code stays the invite.
        self::assertSame('Home', $state['flat']['name']);
        self::assertSame(1, $state['flat']['code_rev']);
        self::assertArrayNotHasKey('code', $state['flat']);
        self::assertSame('Anna B.', $state['members'][0]['name']);
        self::assertCount(1, $state['members']);
        self::assertSame($state['me_id'], $state['members'][0]['id']);
        self::assertSame('present', $state['members'][0]['status']);
    }

    public function testCreateFlatValidation(): void
    {
        $join = self::newJoin();
        self::assertError(self::call('POST', '/v1/flats', []), 422, 'validation_failed');
        self::assertError(self::call('POST', '/v1/flats', ['member_name' => 'Anna', 'name' => 'Home']), 422, 'validation_failed');
        // The code itself is never accepted, only the value derived from it.
        self::assertError(self::call('POST', '/v1/flats', ['join' => 'tulip-otter-maple-crane', 'name' => 'Home', 'member_name' => 'Anna']), 422, 'validation_failed');
        self::assertError(self::call('POST', '/v1/flats', ['join' => substr($join, 1), 'name' => 'Home', 'member_name' => 'Anna']), 422, 'validation_failed');
        self::assertError(self::call('POST', '/v1/flats', ['join' => $join . 'A', 'name' => 'Home', 'member_name' => 'Anna']), 422, 'validation_failed');
        self::assertError(self::call('POST', '/v1/flats', ['join' => $join, 'name' => 'Home', 'member_name' => str_repeat('x', 41)]), 422, 'validation_failed');
        self::assertError(self::call('POST', '/v1/flats', ['join' => $join, 'name' => 'Home', 'member_name' => '   ']), 422, 'validation_failed');
        self::assertError(self::call('POST', '/v1/flats', ['join' => $join, 'name' => 'Home', 'member_name' => 42]), 422, 'validation_failed');
        self::assertError(self::call('POST', '/v1/flats', ['join' => $join, 'member_name' => 'Anna']), 422, 'validation_failed');
        self::assertError(self::call('POST', '/v1/flats', ['join' => $join, 'name' => ' ', 'member_name' => 'Anna']), 422, 'validation_failed');
        self::assertError(self::call('POST', '/v1/flats', ['join' => $join, 'name' => str_repeat('x', 41), 'member_name' => 'Anna']), 422, 'validation_failed');
        $res = self::call('POST', '/v1/flats', null, null, ['Content-Type' => 'application/json']);
        self::assertError($res, 422, 'validation_failed');
    }

    public function testCodesAreUnique(): void
    {
        $owner = self::createFlat();
        // Two flats can't share a code: the app picks new words and tries again.
        self::assertError(self::call('POST', '/v1/flats', ['join' => $owner['join'], 'name' => 'Home', 'member_name' => 'Ben']), 409, 'code_taken');
        $other = self::createFlat('Cleo');
        self::assertError(self::call('PUT', '/v1/flat/code', ['join' => $owner['join']], $other['token']), 409, 'code_taken');
        // A code can't be "rotated" to itself either.
        self::assertError(self::call('PUT', '/v1/flat/code', ['join' => $other['join']], $other['token']), 409, 'code_taken');
    }

    public function testOnlyTheKeyedLookupIsStored(): void
    {
        $owner = self::createFlat();
        $flat = self::pdo()->prepare('SELECT * FROM flats WHERE id = ?');
        $flat->execute([$owner['state']['flat']['id']]);
        $row = $flat->fetch(PDO::FETCH_ASSOC);
        self::assertIsArray($row);
        self::assertArrayNotHasKey('code', $row);
        self::assertArrayNotHasKey('code_hash', $row);
        self::assertArrayNotHasKey('code_sealed', $row);
        self::assertSame(self::lookup($owner['join']), $row['join_lookup']);
        self::assertStringNotContainsString($owner['join'], (string) json_encode($row));
    }

    public function testJoin(): void
    {
        $owner = self::createFlat();
        $jonas = self::join($owner['join'], 'Jonas');

        self::assertSame($owner['state']['flat']['id'], $jonas['state']['flat']['id']);
        self::assertSame(1, $jonas['state']['flat']['code_rev']);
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
        self::assertError(self::call('POST', '/v1/flats/join', ['join' => 'not a join', 'member_name' => 'X']), 422, 'validation_failed');
        self::assertError(self::call('POST', '/v1/flats/join', ['code' => 'tulip-otter-maple-crane', 'member_name' => 'X']), 422, 'validation_failed');
        // Well-formed, but no flat has this code.
        self::assertError(self::call('POST', '/v1/flats/join', ['join' => self::newJoin(), 'member_name' => 'X']), 404, 'not_found');
    }

    public function testJoinIsRateLimitedPerFlat(): void
    {
        $flat = self::createFlat();
        $join = $flat['join'];
        $bucket = 'join-flat:' . $flat['state']['flat']['id'];
        for ($i = 1; $i <= 5; $i++) {
            self::join($join, "Guest $i");
        }
        self::assertError(self::call('POST', '/v1/flats/join', ['join' => $join, 'member_name' => 'Guest 6']), 429, 'rate_limited');
        // Still full: refused tries don't count up.
        $hits = self::pdo()->prepare('SELECT hits FROM rate_limits WHERE bucket = ?');
        $hits->execute([$bucket]);
        self::assertSame(5, (int) $hits->fetchColumn());

        // An hour later a new window starts.
        self::pdo()->prepare('UPDATE rate_limits SET window_start = window_start - 3600 WHERE bucket = ?')->execute([$bucket]);
        self::join($join, 'Guest 6');
    }

    /**
     * Name => joined, sorted by name (members added in the same second have no fixed order).
     *
     * @param list<array<string, mixed>> $members
     * @return array<string, bool>
     */
    private static function joinedByName(array $members): array
    {
        $out = array_column($members, 'joined', 'name');
        ksort($out);

        return $out;
    }

    public function testFlatmatesAddedAtCreationCanBeClaimed(): void
    {
        $code = self::newJoin();
        $res = self::call('POST', '/v1/flats', [
            'join' => $code,
            'name' => 'Sunny Side',
            'member_name' => 'Anna',
            'flatmates' => ['Jonas', ' Mia '],
        ]);
        self::assertMatches('Session', $res, 201);
        self::assertIsArray($res['body']);
        $members = $res['body']['state']['members'];
        // Names are trimmed; everyone counts as present.
        self::assertSame(['Anna' => true, 'Jonas' => false, 'Mia' => false], self::joinedByName($members));
        self::assertSame(['present', 'present', 'present'], array_column($members, 'status'));

        $preview = self::call('POST', '/v1/flats/join/preview', ['join' => $code]);
        self::assertMatches('JoinPreview', $preview, 200);
        self::assertIsArray($preview['body']);
        self::assertSame('Sunny Side', $preview['body']['flat_name']);
        // Everyone, by name, with who already uses the app.
        self::assertSame(['Anna' => true, 'Jonas' => false, 'Mia' => false], self::joinedByName($preview['body']['members']));
        $ids = array_column($preview['body']['members'], 'id', 'name');
        $jonasId = $ids['Jonas'];

        // Jonas claims his member: same id, now joined, signed in with the new token.
        $joined = self::call('POST', '/v1/flats/join', ['join' => $code, 'member_id' => $jonasId]);
        self::assertMatches('Session', $joined, 200);
        self::assertIsArray($joined['body']);
        self::assertSame($jonasId, $joined['body']['state']['me_id']);
        self::assertCount(3, $joined['body']['state']['members']);
        $me = self::call('GET', '/v1/flat', null, $joined['body']['token']);
        self::assertIsArray($me['body']);
        self::assertSame($jonasId, $me['body']['me_id']);

        // He's joined now; picking him again signs him in on a second device, and both stay signed in.
        $preview = self::call('POST', '/v1/flats/join/preview', ['join' => $code]);
        self::assertIsArray($preview['body']);
        self::assertSame(['Anna' => true, 'Jonas' => true, 'Mia' => false], self::joinedByName($preview['body']['members']));
        $laptop = self::call('POST', '/v1/flats/join', ['join' => $code, 'member_id' => $jonasId]);
        self::assertMatches('Session', $laptop, 200);
        self::assertIsArray($laptop['body']);
        self::assertNotSame($joined['body']['token'], $laptop['body']['token']);
        self::assertCount(3, $laptop['body']['state']['members']);
        self::assertSame(
            ['Anna' => 1, 'Jonas' => 2, 'Mia' => 0],
            array_column($laptop['body']['state']['members'], 'logins', 'name'),
        );
        foreach ([$joined['body']['token'], $laptop['body']['token']] as $token) {
            $flat = self::call('GET', '/v1/flat', null, $token);
            self::assertSame(200, $flat['status']);
            self::assertIsArray($flat['body']);
            self::assertSame($jonasId, $flat['body']['me_id']);
        }

        // Claiming can fix the name at the same time.
        $mia = self::call('POST', '/v1/flats/join', ['join' => $code, 'member_id' => $ids['Mia'], 'member_name' => 'Mia R.']);
        self::assertMatches('Session', $mia, 200);
        self::assertIsArray($mia['body']);
        self::assertSame(['Anna' => true, 'Jonas' => true, 'Mia R.' => true], self::joinedByName($mia['body']['state']['members']));
    }

    public function testTwoFlatmatesCantShareAName(): void
    {
        // At creation: the creator twice, or the same flatmate twice (case and spaces don't matter).
        foreach ([['Jonas', 'anna'], ['Jonas', ' jonas ']] as $flatmates) {
            $res = self::call('POST', '/v1/flats', ['join' => self::newJoin(), 'name' => 'Home', 'member_name' => 'Anna', 'flatmates' => $flatmates]);
            self::assertError($res, 409, 'name_taken');
            self::assertIsArray($res['body']);
            self::assertSame('flatmates', $res['body']['error']['field']);
        }

        $anna = self::createFlat();
        $lea = self::call('POST', '/v1/members', ['name' => 'Lea'], $anna['token']);
        self::assertIsArray($lea['body']);
        // Adding someone who is already there.
        self::assertError(self::call('POST', '/v1/members', ['name' => 'ANNA'], $anna['token']), 409, 'name_taken');
        self::assertError(self::call('POST', '/v1/members', ['name' => 'lea'], $anna['token']), 409, 'name_taken');

        // Joining under a joined member's name: pick another one.
        $res = self::call('POST', '/v1/flats/join', ['join' => $anna['join'], 'member_name' => ' anna ']);
        self::assertError($res, 409, 'name_taken');
        self::assertIsArray($res['body']);
        self::assertSame('member_name', $res['body']['error']['field']);
        // Joining under an open member's name: probably that person, so they're told to pick it.
        self::assertError(self::call('POST', '/v1/flats/join', ['join' => $anna['join'], 'member_name' => 'Lea']), 409, 'name_unclaimed');
        $tom = self::join($anna['join'], 'Anna B.');
        // Claiming with a new name that someone else has.
        self::assertError(self::call('POST', '/v1/flats/join', ['join' => $anna['join'], 'member_id' => $lea['body']['id'], 'member_name' => 'anna b.']), 409, 'name_taken');
        // Claiming under its own name, in another spelling, is fine.
        $claimed = self::call('POST', '/v1/flats/join', ['join' => $anna['join'], 'member_id' => $lea['body']['id'], 'member_name' => 'LEA']);
        self::assertMatches('Session', $claimed, 200);

        // Renaming onto someone else's name.
        self::assertError(self::call('PATCH', self::mePath($tom), ['name' => 'Anna'], $anna['token']), 409, 'name_taken');
        // Changing the case of one's own name, or only the status, still works.
        $res = self::call('PATCH', self::mePath($tom), ['name' => 'ANNA B.'], $tom['token']);
        self::assertMatches('Member', $res, 200);
        $res = self::call('PATCH', self::mePath($tom), ['status' => 'away'], $tom['token']);
        self::assertMatches('Member', $res, 200);

        // A removed member's name is free again.
        self::assertSame(204, self::call('DELETE', self::mePath($tom), null, $anna['token'])['status']);
        self::assertSame(201, self::call('POST', '/v1/members', ['name' => 'Anna B.'], $anna['token'])['status']);
    }

    public function testAnyMemberCanAddAFlatmate(): void
    {
        $anna = self::createFlat();
        $res = self::call('POST', '/v1/members', ['name' => 'Lea'], $anna['token']);
        self::assertMatches('Member', $res, 201);
        self::assertIsArray($res['body']);
        self::assertSame('Lea', $res['body']['name']);
        self::assertFalse($res['body']['joined']);
        self::assertError(self::call('POST', '/v1/members', ['name' => ' '], $anna['token']), 422, 'validation_failed');
        self::assertError(self::call('POST', '/v1/members', ['name' => 'Lea']), 401, 'unauthorized');

        $flat = self::call('GET', '/v1/flat', null, $anna['token']);
        self::assertIsArray($flat['body']);
        self::assertSame(['Anna' => true, 'Lea' => false], self::joinedByName($flat['body']['members']));

        // Someone new can still join under their own name.
        $guest = self::join($anna['join'], 'Tom');
        self::assertSame(['Anna' => true, 'Lea' => false, 'Tom' => true], self::joinedByName($guest['state']['members']));
    }

    public function testFlatmatesCantSignInBeforeTheyJoin(): void
    {
        $anna = self::createFlat();
        $lea = self::call('POST', '/v1/members', ['name' => 'Lea'], $anna['token']);
        self::assertIsArray($lea['body']);
        $stmt = self::pdo()->prepare('SELECT token_hash, claimed_at FROM members WHERE id = ?');
        $stmt->execute([$lea['body']['id']]);
        $row = $stmt->fetch(PDO::FETCH_ASSOC);
        self::assertIsArray($row);
        self::assertNull($row['claimed_at']);
        self::assertSame(64, strlen((string) $row['token_hash']));
    }

    public function testJoinPreviewErrors(): void
    {
        self::assertError(self::call('POST', '/v1/flats/join/preview', ['join' => 'nope']), 422, 'validation_failed');
        self::assertError(self::call('POST', '/v1/flats/join/preview', ['join' => self::newJoin()]), 404, 'not_found');
        $other = self::createFlat();
        $foreign = self::call('POST', '/v1/members', ['name' => 'Lea'], $other['token']);
        self::assertIsArray($foreign['body']);
        // A member id from another flat can't be claimed with this flat's code.
        $code = self::createFlat()['join'];
        self::assertError(self::call('POST', '/v1/flats/join', ['join' => $code, 'member_id' => $foreign['body']['id']]), 404, 'not_found');
        self::assertError(self::call('POST', '/v1/flats/join', ['join' => $code]), 422, 'validation_failed');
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
        $jonas = self::join($owner['join'], 'Jonas');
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
        $old = $owner['join'];
        $new = self::newJoin();

        $res = self::call('PUT', '/v1/flat/code', ['join' => $new], $owner['token']);
        self::assertMatches('CodeRevision', $res, 200);
        self::assertIsArray($res['body']);
        self::assertSame(2, $res['body']['code_rev']);
        self::assertError(self::call('PUT', '/v1/flat/code', ['join' => 'short'], $owner['token']), 422, 'validation_failed');
        self::assertError(self::call('PUT', '/v1/flat/code', ['join' => self::newJoin()]), 401, 'unauthorized');

        self::assertError(self::call('POST', '/v1/flats/join', ['join' => $old, 'member_name' => 'Late']), 404, 'not_found');
        $row = self::pdo()->prepare('SELECT join_lookup FROM flats WHERE id = ?');
        $row->execute([$owner['state']['flat']['id']]);
        self::assertSame(self::lookup($new), $row->fetchColumn());
        self::join($new, 'On time');
        // The existing member keeps working and sees the new revision.
        $state = self::call('GET', '/v1/flat', null, $owner['token']);
        self::assertIsArray($state['body']);
        self::assertSame(2, $state['body']['flat']['code_rev']);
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
        $jonas = self::join($owner['join'], 'Jonas');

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

    public function testSignOutKeepsTheMemberAndTheirOtherDevices(): void
    {
        $owner = self::createFlat();
        $meId = (string) $owner['state']['me_id'];
        // The same member on a laptop.
        $laptop = self::call('POST', '/v1/flats/join', ['join' => $owner['join'], 'member_id' => $meId]);
        self::assertMatches('Session', $laptop, 200);
        self::assertIsArray($laptop['body']);
        $laptopToken = (string) $laptop['body']['token'];

        self::assertSame(204, self::call('DELETE', '/v1/session', null, $laptopToken)['status']);
        self::assertError(self::call('GET', '/v1/flat', null, $laptopToken), 401, 'unauthorized');
        $flat = self::call('GET', '/v1/flat', null, $owner['token']);
        self::assertMatches('FlatState', $flat, 200);
        self::assertIsArray($flat['body']);
        self::assertSame([true], array_column($flat['body']['members'], 'joined'));
        self::assertSame([1], array_column($flat['body']['members'], 'logins'));

        // Removing a member signs out every device of theirs.
        $jonas = self::join($owner['join'], 'Jonas');
        $jonasPhone = self::call('POST', '/v1/flats/join', ['join' => $owner['join'], 'member_id' => $jonas['state']['me_id']]);
        self::assertIsArray($jonasPhone['body']);
        self::assertSame(204, self::call('DELETE', '/v1/members/' . $jonas['state']['me_id'], null, $owner['token'])['status']);
        self::assertError(self::call('GET', '/v1/flat', null, $jonas['token']), 401, 'unauthorized');
        self::assertError(self::call('GET', '/v1/flat', null, (string) $jonasPhone['body']['token']), 401, 'unauthorized');
    }

    // ------------------------------------------------------------------ delete flat

    private static function rowsOf(string $table, string $flatId): int
    {
        $stmt = self::pdo()->prepare("SELECT COUNT(*) FROM {$table} WHERE flat_id = ?");
        $stmt->execute([$flatId]);

        return (int) $stmt->fetchColumn();
    }

    public function testDeleteFlatAloneRemovesEverything(): void
    {
        $owner = self::createFlat();
        $flatId = (string) $owner['state']['flat']['id'];
        self::addTodo($owner['token'], 'Buy milk');
        self::assertSame(201, self::call('POST', '/v1/members', ['name' => 'Placeholder'], $owner['token'])['status']);
        $flat = self::call('GET', '/v1/flat', null, $owner['token']);
        self::assertMatches('FlatState', $flat, 200);
        self::assertIsArray($flat['body']);
        self::assertNull($flat['body']['flat']['deletion']);

        self::assertSame(204, self::call('DELETE', '/v1/flat', null, $owner['token'])['status']);

        self::assertError(self::call('GET', '/v1/flat', null, $owner['token']), 410, 'flat_deleted');
        foreach (['members', 'todos', 'audit_log'] as $table) {
            self::assertSame(0, self::rowsOf($table, $flatId), $table);
        }
        $stmt = self::pdo()->prepare('SELECT COUNT(*) FROM flats WHERE id = ?');
        $stmt->execute([$flatId]);
        self::assertSame(0, (int) $stmt->fetchColumn());
        // The invitation code is free again.
        self::assertError(self::call('POST', '/v1/flats/join', ['join' => $owner['join'], 'member_name' => 'Jonas']), 404, 'not_found');
    }

    public function testDeleteFlatWithFlatmatesNeedsApproval(): void
    {
        $owner = self::createFlat();
        $jonas = self::join($owner['join'], 'Jonas');
        $mia = self::join($owner['join'], 'Mia');
        self::assertError(self::call('DELETE', '/v1/flat', null, $owner['token']), 409, 'deletion_needs_approval');

        $req = self::call('POST', '/v1/flat/deletion', null, $owner['token']);
        self::assertMatches('Flat', $req, 200);
        self::assertIsArray($req['body']);
        self::assertSame($owner['state']['me_id'], $req['body']['deletion']['requested_by']);
        // Renewing your own request is fine; others can't start a second one.
        self::assertSame(200, self::call('POST', '/v1/flat/deletion', null, $owner['token'])['status']);
        self::assertError(self::call('POST', '/v1/flat/deletion', null, $jonas['token']), 409, 'deletion_pending');
        // The requester can't confirm their own request.
        self::assertError(self::call('DELETE', '/v1/flat', null, $owner['token']), 409, 'deletion_needs_approval');

        // Jonas declines; the request is gone.
        $declined = self::call('DELETE', '/v1/flat/deletion', null, $jonas['token']);
        self::assertMatches('Flat', $declined, 200);
        self::assertIsArray($declined['body']);
        self::assertNull($declined['body']['deletion']);
        self::assertError(self::call('DELETE', '/v1/flat', null, $mia['token']), 409, 'deletion_needs_approval');

        // Asked again, Mia confirms: the flat is gone for everyone.
        self::assertSame(200, self::call('POST', '/v1/flat/deletion', null, $owner['token'])['status']);
        self::assertSame(204, self::call('DELETE', '/v1/flat', null, $mia['token'])['status']);
        foreach ([$owner, $jonas, $mia] as $m) {
            self::assertError(self::call('GET', '/v1/flat', null, $m['token']), 410, 'flat_deleted');
        }
    }

    public function testDeletionRequestLapses(): void
    {
        $owner = self::createFlat();
        $jonas = self::join($owner['join'], 'Jonas');
        self::assertSame(200, self::call('POST', '/v1/flat/deletion', null, $owner['token'])['status']);
        self::pdo()->prepare('UPDATE flats SET deletion_expires_at = ? WHERE id = ?')
            ->execute(['2020-01-01T00:00:00Z', $owner['state']['flat']['id']]);

        $flat = self::call('GET', '/v1/flat', null, $jonas['token']);
        self::assertIsArray($flat['body']);
        self::assertNull($flat['body']['flat']['deletion']);
        self::assertError(self::call('DELETE', '/v1/flat', null, $jonas['token']), 409, 'deletion_needs_approval');
        // Jonas may start his own request now.
        self::assertSame(200, self::call('POST', '/v1/flat/deletion', null, $jonas['token'])['status']);
    }

    public function testRemovingTheRequesterClearsTheRequest(): void
    {
        $owner = self::createFlat();
        $jonas = self::join($owner['join'], 'Jonas');
        self::assertSame(200, self::call('POST', '/v1/flat/deletion', null, $jonas['token'])['status']);
        self::assertSame(204, self::call('DELETE', '/v1/members/' . $jonas['state']['me_id'], null, $owner['token'])['status']);

        $flat = self::call('GET', '/v1/flat', null, $owner['token']);
        self::assertIsArray($flat['body']);
        self::assertNull($flat['body']['flat']['deletion']);
        // Alone again, the owner may delete straight away.
        self::assertSame(204, self::call('DELETE', '/v1/flat', null, $owner['token'])['status']);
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
        $stmt = self::pdo()->prepare('SELECT token_hash FROM member_tokens WHERE member_id = ?');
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

    public function testOldTodosComeBackToTheTopWeeklyUnlessMoved(): void
    {
        $owner = self::createFlat();
        $token = $owner['token'];
        $old = self::addTodo($token, 'Old');
        $mid = self::addTodo($token, 'Mid');
        $new = self::addTodo($token, 'New');
        $set = self::pdo()->prepare('UPDATE todos SET created_at = ? WHERE id = ?');
        // 15 days old → sorts like 1 day old; 3 days old stays 3 days old.
        $set->execute([gmdate('Y-m-d\TH:i:s\Z', strtotime('-15 days')), $old['id']]);
        $set->execute([gmdate('Y-m-d\TH:i:s\Z', strtotime('-3 days')), $mid['id']]);
        self::assertSame([$new['id'], $old['id'], $mid['id']], array_column(self::todos($token), 'id'));

        // Moved by hand below "Mid": it stays there and no longer bumps.
        $sortAt = gmdate('Y-m-d\TH:i:s', strtotime('-4 days')) . '.250Z';
        $res = self::call('PUT', '/v1/todos/' . $new['id'] . '/position', ['sort_at' => $sortAt], $token, ['If-Match' => (string) $new['version']]);
        self::assertMatches('Todo', $res, 200);
        self::assertIsArray($res['body']);
        self::assertSame($sortAt, $res['body']['sort_at']);
        self::assertSame($new['version'] + 1, $res['body']['version']);
        self::assertSame([$old['id'], $mid['id'], $new['id']], array_column(self::todos($token), 'id'));

        // Stale version, bad values.
        self::assertError(
            self::call('PUT', '/v1/todos/' . $new['id'] . '/position', ['sort_at' => $sortAt], $token, ['If-Match' => (string) $new['version']]),
            409,
            'conflict',
        );
        foreach (['yesterday', '2026-12-03', '1990-01-01T00:00:00Z', null, 5] as $bad) {
            self::assertError(
                self::call('PUT', '/v1/todos/' . $new['id'] . '/position', ['sort_at' => $bad], $token),
                422,
                'validation_failed',
            );
        }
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
        $jonas = self::join($owner['join'], 'Jonas');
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
        self::assertSame(['flat', 'todos', 'money', 'cleaning', 'vault'], $all['changed']);
        $cursor = $all['cursor'];
        self::assertSame([], self::changes($token, $cursor)['changed']);

        $todo = self::addTodo($token, 'Plants');
        $next = self::changes($token, $cursor);
        self::assertSame(['todos'], $next['changed']);
        self::assertGreaterThan($cursor, $next['cursor']);
        $cursor = $next['cursor'];

        self::join($owner['join'], 'Jonas');
        self::putTodo($token, $todo, ['done' => true]);
        $next = self::changes($token, $cursor);
        self::assertSame(['flat', 'todos'], $next['changed']);
        $cursor = $next['cursor'];

        self::assertSame(200, self::call('PATCH', self::mePath($owner), ['name' => 'Anna B'], $token)['status']);
        self::assertSame(['flat'], self::changes($token, $cursor)['changed']);

        // A cursor from the future (e.g. after a restore) gets everything.
        self::assertSame(['flat', 'todos', 'money', 'cleaning', 'vault'], self::changes($token, $cursor + 1000)['changed']);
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

    // ------------------------------------------------------------------ flat name

    public function testRenameFlat(): void
    {
        $owner = self::createFlat();
        $token = $owner['token'];
        $flat = $owner['state']['flat'];
        self::assertSame('Sunny Side', $flat['name']);

        $res = self::call('PATCH', '/v1/flat', ['name' => '  Top   floor '], $token, ['If-Match' => (string) $flat['version']]);
        self::assertMatches('Flat', $res, 200);
        self::assertIsArray($res['body']);
        self::assertSame('Top floor', $res['body']['name']);
        // Renaming never changes the invite.
        self::assertSame($flat['code_rev'], $res['body']['code_rev']);
        self::assertSame($flat['version'] + 1, $res['body']['version']);

        // Stale version → 409; bad names → 422.
        self::assertError(self::call('PATCH', '/v1/flat', ['name' => 'X'], $token, ['If-Match' => (string) $flat['version']]), 409, 'conflict');
        self::assertError(self::call('PATCH', '/v1/flat', ['name' => ''], $token), 422, 'validation_failed');
        self::assertError(self::call('PATCH', '/v1/flat', [], $token), 422, 'validation_failed');
        self::assertError(self::call('PATCH', '/v1/flat', ['name' => 'X']), 401, 'unauthorized');

        // Another member sees it, and joining still works with the code.
        $jonas = self::join($owner['join'], 'Jonas');
        self::assertSame('Top floor', $jonas['state']['flat']['name']);
    }

    // ------------------------------------------------------------------ money

    /** @return array<string, mixed> */
    private static function money(string $token): array
    {
        $res = self::call('GET', '/v1/money', null, $token);
        self::assertMatches('MoneyOverview', $res, 200);
        self::assertIsArray($res['body']);

        return $res['body'];
    }

    /**
     * @param array<string, mixed> $body
     * @return array<string, mixed>
     */
    private static function addExpense(string $token, array $body): array
    {
        $res = self::call('POST', '/v1/expenses', $body, $token);
        self::assertMatches('Expense', $res, 201);
        self::assertIsArray($res['body']);

        return $res['body'];
    }

    /**
     * @param array<string, mixed> $overview
     * @return array<string, int>
     */
    private static function balances(array $overview): array
    {
        $out = [];
        foreach ($overview['balances'] as $b) {
            $out[$b['member_id']] = $b['balance_cents'];
        }

        return $out;
    }

    /** @return array{0: array{token: string, state: array<string, mixed>, join: string}, 1: string, 2: string, 3: string} */
    private static function flatOfThree(): array
    {
        $anna = self::createFlat('Anna');
        $code = $anna['join'];
        $ben = self::join($code, 'Ben');
        $cleo = self::join($code, 'Cleo');

        return [$anna, $anna['state']['me_id'], $ben['state']['me_id'], $cleo['state']['me_id']];
    }

    public function testExpensesAndBalances(): void
    {
        [$anna, $a, $b, $c] = self::flatOfThree();
        $token = $anna['token'];

        $empty = self::money($token);
        self::assertSame([], $empty['expenses']);
        self::assertSame([], $empty['transfers']);
        self::assertSame([$a => 0, $b => 0, $c => 0], self::balances($empty));
        self::assertCount(3, $empty['people']);

        // 100.00 paid by Anna, split equally between all three (default: everyone present).
        $e = self::addExpense($token, ['title' => 'Groceries', 'amount_cents' => 10000, 'paid_by' => $a]);
        self::assertSame($a, $e['created_by']);
        self::assertNull($e['fixed_cost_id']);
        self::assertSame(date('Y-m-d'), $e['spent_on']);
        self::assertSame(10000, array_sum(array_column($e['shares'], 'share_cents')));
        self::assertCount(3, $e['shares']);

        // 30.00 paid by Ben, only Ben and Cleo.
        self::addExpense($token, ['title' => 'Wine', 'amount_cents' => 3000, 'paid_by' => $b, 'split_between' => [$b, $c], 'spent_on' => '2026-01-15']);

        $m = self::money($token);
        $bal = self::balances($m);
        self::assertSame(0, array_sum($bal));
        // Anna: +10000 - 3334 (she gets the leftover cent only if her id sorts first; check the sum).
        $annaShare = 0;
        foreach ($e['shares'] as $s) {
            if ($s['member_id'] === $a) {
                $annaShare = $s['share_cents'];
            }
        }
        self::assertSame(10000 - $annaShare, $bal[$a]);
        // Newest first by spent_on.
        self::assertSame('Groceries', $m['expenses'][0]['title']);
        self::assertSame('Wine', $m['expenses'][1]['title']);

        // Transfers bring everyone to zero, at most n-1 of them.
        self::assertLessThanOrEqual(2, count($m['transfers']));
        foreach ($m['transfers'] as $t) {
            $bal[$t['from_id']] += $t['amount_cents'];
            $bal[$t['to_id']] -= $t['amount_cents'];
        }
        self::assertSame([0, 0, 0], array_values($bal));
        self::assertSame('expense_created', $m['activity'][0]['action']);
        self::assertSame('Wine', $m['activity'][0]['title']);
    }

    public function testAwayMembersAreLeftOutOfTheDefaultSplit(): void
    {
        [$anna, $a, $b, $c] = self::flatOfThree();
        $token = $anna['token'];
        self::assertSame(200, self::call('PATCH', "/v1/members/$c", ['status' => 'away'], $token)['status']);
        // Away from next week counts as present today.
        self::assertSame(200, self::call('PATCH', "/v1/members/$b", [
            'status' => 'away', 'away_from' => date('Y-m-d', strtotime('+7 days')),
        ], $token)['status']);

        $e = self::addExpense($token, ['title' => 'Bread', 'amount_cents' => 500, 'paid_by' => $a]);
        self::assertEqualsCanonicalizing([$a, $b], array_column($e['shares'], 'member_id'));
        self::assertSame(500, array_sum(array_column($e['shares'], 'share_cents')));
    }

    public function testEditAndDeleteExpense(): void
    {
        [$anna, $a, $b] = self::flatOfThree();
        $token = $anna['token'];
        $e = self::addExpense($token, ['title' => 'Pizza', 'amount_cents' => 2000, 'paid_by' => $a, 'split_between' => [$a, $b]]);
        $put = ['title' => 'Pizza night', 'amount_cents' => 2500, 'paid_by' => $b, 'split_between' => [$a, $b], 'spent_on' => '2026-02-01'];

        $res = self::call('PUT', '/v1/expenses/' . $e['id'], $put, $token, ['If-Match' => (string) $e['version']]);
        self::assertMatches('Expense', $res, 200);
        self::assertIsArray($res['body']);
        self::assertSame(2500, $res['body']['amount_cents']);
        self::assertSame($b, $res['body']['paid_by']);
        self::assertSame([1250, 1250], array_column($res['body']['shares'], 'share_cents'));
        self::assertError(self::call('PUT', '/v1/expenses/' . $e['id'], $put, $token, ['If-Match' => (string) $e['version']]), 409, 'conflict');

        $m = self::money($token);
        self::assertSame('expense_updated', $m['activity'][0]['action']);
        self::assertSame(2000, $m['activity'][0]['previous_amount_cents']);
        self::assertSame(2500, $m['activity'][0]['amount_cents']);
        self::assertSame($a, $m['activity'][0]['by']);

        self::assertError(self::call('DELETE', '/v1/expenses/' . $e['id'], null, $token, ['If-Match' => '1']), 409, 'conflict');
        self::assertSame(204, self::call('DELETE', '/v1/expenses/' . $e['id'], null, $token)['status']);
        self::assertError(self::call('DELETE', '/v1/expenses/' . $e['id'], null, $token), 404, 'not_found');
        $m = self::money($token);
        self::assertSame([], $m['expenses']);
        self::assertSame([0, 0, 0], array_values(self::balances($m)));
        // Kept for the history.
        self::assertSame('expense_deleted', $m['activity'][0]['action']);
        self::assertSame('Pizza night', $m['activity'][0]['title']);
    }

    public function testExpenseWithSharesSetByHand(): void
    {
        [$anna, $a, $b, $c] = self::flatOfThree();
        $token = $anna['token'];
        $shares = [['member_id' => $a, 'share_cents' => 700], ['member_id' => $b, 'share_cents' => 300], ['member_id' => $c, 'share_cents' => 0]];
        // split_between is ignored when shares are given; a zero share leaves that person out.
        $e = self::addExpense($token, ['title' => 'Taxi', 'amount_cents' => 1000, 'paid_by' => $c, 'split_between' => [$c], 'shares' => $shares]);
        $got = array_column($e['shares'], 'share_cents', 'member_id');
        ksort($got);
        $want = [$a => 700, $b => 300];
        ksort($want);
        self::assertSame($want, $got);
        self::assertSame([$a => -700, $b => -300, $c => 1000], self::balances(self::money($token)));

        $put = ['title' => 'Taxi', 'amount_cents' => 1200, 'paid_by' => $c, 'split_between' => [$a, $b], 'spent_on' => '2026-02-01',
            'shares' => [['member_id' => $a, 'share_cents' => 200], ['member_id' => $c, 'share_cents' => 1000]]];
        $res = self::call('PUT', '/v1/expenses/' . $e['id'], $put, $token, ['If-Match' => (string) $e['version']]);
        self::assertMatches('Expense', $res, 200);
        self::assertSame([$a => -200, $b => 0, $c => 200], self::balances(self::money($token)));

        $ok = ['title' => 'Milk', 'amount_cents' => 1000, 'paid_by' => $a];
        $bad = [
            [],
            [['member_id' => $a, 'share_cents' => 999]],
            [['member_id' => $a, 'share_cents' => 1001], ['member_id' => $b, 'share_cents' => -1]],
            [['member_id' => $a, 'share_cents' => 500], ['member_id' => $a, 'share_cents' => 500]],
            [['member_id' => 'nobody', 'share_cents' => 1000]],
            [['member_id' => $a]],
            'all',
        ];
        foreach ($bad as $shares) {
            self::assertError(self::call('POST', '/v1/expenses', $ok + ['shares' => $shares], $token), 422, 'validation_failed');
        }
    }

    public function testExpenseValidation(): void
    {
        [$anna, $a, $b] = self::flatOfThree();
        $token = $anna['token'];
        $other = self::createFlat('Zoe');
        $ok = ['title' => 'Milk', 'amount_cents' => 199, 'paid_by' => $a];
        $bad = [
            ['title' => ''],
            ['amount_cents' => 0],
            ['amount_cents' => 1.5],
            ['amount_cents' => '100'],
            ['amount_cents' => 100_000_001],
            ['paid_by' => 'nobody'],
            ['paid_by' => $other['state']['me_id']],
            ['split_between' => []],
            ['split_between' => [$a, $a]],
            ['split_between' => [$other['state']['me_id']]],
            ['split_between' => 'all'],
            ['spent_on' => '2026-13-01'],
        ];
        foreach ($bad as $change) {
            self::assertError(self::call('POST', '/v1/expenses', array_merge($ok, $change), $token), 422, 'validation_failed');
        }
        self::addExpense($token, $ok);
        $e = self::addExpense($token, $ok + ['split_between' => [$b]]);
        // PUT needs every field.
        self::assertError(self::call('PUT', '/v1/expenses/' . $e['id'], $ok, $token), 422, 'validation_failed');
        self::assertError(self::call('GET', '/v1/money'), 401, 'unauthorized');
    }

    public function testMoneyIsIsolatedPerFlat(): void
    {
        [$anna, $a] = self::flatOfThree();
        $e = self::addExpense($anna['token'], ['title' => 'Secret', 'amount_cents' => 100, 'paid_by' => $a]);
        $zoe = self::createFlat('Zoe');
        self::assertSame([], self::money($zoe['token'])['expenses']);
        $put = ['title' => 'x', 'amount_cents' => 1, 'paid_by' => $zoe['state']['me_id'], 'split_between' => [$zoe['state']['me_id']], 'spent_on' => '2026-01-01'];
        self::assertError(self::call('PUT', '/v1/expenses/' . $e['id'], $put, $zoe['token']), 404, 'not_found');
        self::assertError(self::call('DELETE', '/v1/expenses/' . $e['id'], null, $zoe['token']), 404, 'not_found');
    }

    public function testSettleUp(): void
    {
        [$anna, $a, $b, $c] = self::flatOfThree();
        $token = $anna['token'];
        self::addExpense($token, ['title' => 'Rent deposit', 'amount_cents' => 9000, 'paid_by' => $a]);
        $m = self::money($token);
        self::assertCount(2, $m['transfers']);
        foreach ($m['transfers'] as $t) {
            self::assertSame($a, $t['to_id']);
            self::assertSame(3000, $t['amount_cents']);
        }

        // Ben marks his transfer as paid.
        $res = self::call('POST', '/v1/settlements', ['from_id' => $b, 'to_id' => $a, 'amount_cents' => 3000], $token);
        self::assertMatches('Settlement', $res, 201);
        self::assertIsArray($res['body']);
        $settlement = $res['body'];
        $m = self::money($token);
        self::assertSame([$a => 3000, $b => 0, $c => -3000], self::balances($m));
        self::assertSame([['from_id' => $c, 'to_id' => $a, 'amount_cents' => 3000]], $m['transfers']);
        self::assertSame('settlement_created', $m['activity'][0]['action']);
        self::assertSame($b, $m['activity'][0]['from_id']);
        self::assertCount(1, $m['settlements']);

        // Undo.
        self::assertSame(204, self::call('DELETE', '/v1/settlements/' . $settlement['id'], null, $token)['status']);
        self::assertSame(-3000, self::balances(self::money($token))[$b]);

        self::assertError(self::call('POST', '/v1/settlements', ['from_id' => $b, 'to_id' => $b, 'amount_cents' => 1], $token), 422, 'validation_failed');
        self::assertError(self::call('POST', '/v1/settlements', ['from_id' => $b, 'to_id' => $a, 'amount_cents' => -5], $token), 422, 'validation_failed');
    }

    public function testRemovedMemberKeepsOpenBalance(): void
    {
        [$anna, $a, $b, $c] = self::flatOfThree();
        $token = $anna['token'];
        self::addExpense($token, ['title' => 'Couch', 'amount_cents' => 6000, 'paid_by' => $a]);
        self::assertSame(204, self::call('DELETE', "/v1/members/$c", null, $token)['status']);

        $m = self::money($token);
        self::assertSame(-2000, self::balances($m)[$c]);
        $people = array_column($m['people'], 'removed', 'id');
        self::assertTrue($people[$c]);
        self::assertFalse($people[$a]);

        // A member who left can still settle; after that they drop out of the balances.
        self::assertSame(201, self::call('POST', '/v1/settlements', ['from_id' => $c, 'to_id' => $a, 'amount_cents' => 2000], $token)['status']);
        self::assertArrayNotHasKey($c, self::balances(self::money($token)));
        // But they can't be in new expenses.
        self::assertError(self::call('POST', '/v1/expenses', ['title' => 'x', 'amount_cents' => 1, 'paid_by' => $c], $token), 422, 'validation_failed');
        self::assertError(self::call('POST', '/v1/expenses', ['title' => 'x', 'amount_cents' => 1, 'paid_by' => $a, 'split_between' => [$c]], $token), 422, 'validation_failed');
        unset($b);
    }

    /**
     * @param array<string, mixed> $body
     * @return array<string, mixed>
     */
    private static function putSplit(string $token, array $body, int|string $version, int $status = 200): array
    {
        $res = self::call('PUT', '/v1/fixed-split', $body, $token, ['If-Match' => (string) $version]);
        if ($status !== 200) {
            self::assertError($res, $status, $status === 409 ? 'conflict' : 'validation_failed');

            return [];
        }
        self::assertMatches('FixedSplit', $res, 200);
        self::assertIsArray($res['body']);

        return $res['body'];
    }

    /**
     * @param array<string, mixed> $overview
     * @return array<string, array<string, int>> fixed cost title → member → monthly share
     */
    private static function fixedShares(array $overview): array
    {
        $out = [];
        foreach ($overview['fixed_costs'] as $f) {
            $out[$f['title']] = array_column($f['shares'], 'share_cents', 'member_id');
        }

        return $out;
    }

    public function testFixedCostsAreNotBooked(): void
    {
        [$anna, $a, $b, $c] = self::flatOfThree();
        $token = $anna['token'];

        $res = self::call('POST', '/v1/fixed-costs', ['title' => 'Rent', 'amount_cents' => 150000, 'paid_by' => $a], $token);
        self::assertMatches('FixedCost', $res, 201);
        self::assertIsArray($res['body']);
        $rent = $res['body'];
        self::assertSame('monthly', $rent['interval']);
        self::assertTrue($rent['active']);
        self::assertFalse($rent['split_equally']);
        self::assertSame(150000, $rent['monthly_cents']);
        // No split set yet: equally.
        self::assertSame([50000, 50000, 50000], array_column($rent['shares'], 'share_cents'));

        // Internet for everyone, quarterly: 30.00 a month.
        $res = self::call('POST', '/v1/fixed-costs', [
            'title' => 'Internet', 'amount_cents' => 9000, 'paid_by' => $b, 'interval' => 'quarterly', 'split_equally' => true,
        ], $token);
        self::assertMatches('FixedCost', $res, 201);
        self::assertIsArray($res['body']);
        self::assertSame(3000, $res['body']['monthly_cents']);

        // Nothing is booked: balances and settle-up are for one-off expenses only.
        $m = self::money($token);
        self::assertSame([], $m['expenses']);
        self::assertSame([], $m['transfers']);
        self::assertSame([0, 0, 0], array_column($m['balances'], 'balance_cents'));
        self::assertSame(0, $m['fixed_split']['version']);
        self::assertSame('equal', $m['fixed_split']['split']['mode']);
        self::assertSame('fixed_cost_created', $m['activity'][0]['action']);
        // Everyone's month, and whom they pay: netted, in as few payments as possible. A doesn't
        // pay B 10.00 for the internet while B pays A 500.00 rent; B pays A 480.00.
        $totals = array_column($m['fixed_totals'], null, 'member_id');
        self::assertSame(51000, $totals[$a]['total_cents']);
        self::assertSame([], $totals[$a]['pay_to']);
        self::assertSame([['member_id' => $a, 'amount_cents' => 48000]], $totals[$b]['pay_to']);
        self::assertSame([['member_id' => $a, 'amount_cents' => 51000]], $totals[$c]['pay_to']);

        // Paid from a flat account: no payer, nobody pays anybody for it.
        $res = self::call('POST', '/v1/fixed-costs', ['title' => 'Electricity', 'amount_cents' => 6000, 'split_equally' => true], $token);
        self::assertMatches('FixedCost', $res, 201);
        self::assertIsArray($res['body']);
        self::assertNull($res['body']['paid_by']);
        $power = $res['body'];
        $totals = array_column(self::money($token)['fixed_totals'], null, 'member_id');
        self::assertSame(53000, $totals[$a]['total_cents']);
        self::assertSame([['member_id' => $a, 'amount_cents' => 51000]], $totals[$c]['pay_to']);
        // Older apps send '' for no payer.
        $res = self::call('PUT', '/v1/fixed-costs/' . $power['id'], [
            'title' => 'Power', 'amount_cents' => 6000, 'paid_by' => '', 'split_equally' => true,
        ], $token, ['If-Match' => (string) $power['version']]);
        self::assertMatches('FixedCost', $res, 200);
        self::assertIsArray($res['body']);
        self::assertNull($res['body']['paid_by']);
        $res = self::call('DELETE', '/v1/fixed-costs/' . $power['id'], null, $token);
        self::assertSame(204, $res['status']);

        // Paused costs count for nobody.
        $put = ['title' => 'Rent', 'amount_cents' => 160000, 'paid_by' => $a, 'active' => false];
        $res = self::call('PUT', '/v1/fixed-costs/' . $rent['id'], $put, $token, ['If-Match' => (string) $rent['version']]);
        self::assertMatches('FixedCost', $res, 200);
        self::assertIsArray($res['body']);
        self::assertFalse($res['body']['active']);
        self::assertSame(160000, $res['body']['amount_cents']);
        self::assertSame([], $res['body']['shares']);
        self::assertError(self::call('PUT', '/v1/fixed-costs/' . $rent['id'], $put, $token, ['If-Match' => (string) $rent['version']]), 409, 'conflict');
        self::assertSame(1000, array_column(self::money($token)['fixed_totals'], 'total_cents', 'member_id')[$a]);

        self::assertSame(204, self::call('DELETE', '/v1/fixed-costs/' . $rent['id'], null, $token)['status']);
        $m = self::money($token);
        self::assertCount(1, $m['fixed_costs']);
        self::assertSame('fixed_cost_deleted', $m['activity'][0]['action']);
    }

    public function testFixedCostValidation(): void
    {
        [$anna, $a] = self::flatOfThree();
        $token = $anna['token'];
        $ok = ['title' => 'Power', 'amount_cents' => 5000, 'paid_by' => $a];
        foreach ([['interval' => 'weekly'], ['active' => 'yes'], ['split_equally' => 1], ['amount_cents' => 0], ['paid_by' => 'nobody'], ['title' => '']] as $change) {
            self::assertError(self::call('POST', '/v1/fixed-costs', array_merge($ok, $change), $token), 422, 'validation_failed');
        }
    }

    public function testFixedSplitByRoomSize(): void
    {
        [$anna, $a, $b, $c] = self::flatOfThree();
        $token = $anna['token'];
        self::call('POST', '/v1/fixed-costs', ['title' => 'Rent', 'amount_cents' => 140000, 'paid_by' => $a], $token);
        self::call('POST', '/v1/fixed-costs', ['title' => 'Heating', 'amount_cents' => 120000, 'paid_by' => $a, 'interval' => 'yearly'], $token);
        self::call('POST', '/v1/fixed-costs', ['title' => 'Internet', 'amount_cents' => 6000, 'paid_by' => $b, 'split_equally' => true], $token);

        $rooms = [
            ['member_id' => $a, 'room_m2' => 20],
            ['member_id' => $b, 'room_m2' => 15.0],
            ['member_id' => $c, 'room_m2' => 10.0],
        ];
        $split = self::putSplit($token, ['split' => ['mode' => 'area', 'equal_share_pct' => 50, 'members' => $rooms]], 0);
        self::assertSame(1, $split['version']);
        self::assertSame('area', $split['split']['mode']);
        self::assertNull($split['split']['total_area_m2']);
        self::assertEquals(15, $split['split']['members'][1]['room_m2']);
        // Creating it twice is a conflict.
        self::putSplit($token, ['split' => ['mode' => 'equal']], 0, 409);

        // Rent and heating together (1500.00 a month): 750.00 equally, 750.00 as 20 : 15 : 10.
        $m = self::money($token);
        $shares = self::fixedShares($m);
        $pool = static fn(array $shares): array => array_map(
            static fn(string $id): int => ($shares['Rent'][$id] ?? 0) + ($shares['Heating'][$id] ?? 0),
            [$a, $b, $c],
        );
        self::assertSame([58333, 50000, 41667], $pool($shares));
        self::assertSame(140000, array_sum($shares['Rent']));
        self::assertSame(10000, array_sum($shares['Heating']));
        self::assertSame([2000, 2000, 2000], array_values($shares['Internet']));
        self::assertSame('fixed_split_updated', $m['activity'][0]['action']);

        // The flat is 80 m², so 35/80 of it is common space.
        $split = self::putSplit($token, ['split' => ['mode' => 'area', 'total_area_m2' => 80, 'members' => $rooms]], 1);
        self::assertEquals(80, $split['split']['total_area_m2']);
        $shares = self::fixedShares(self::money($token));
        self::assertSame([59375, 50000, 40625], $pool($shares));

        // By income, Cleo left out.
        self::putSplit($token, ['split' => ['mode' => 'income', 'members' => [
            ['member_id' => $a, 'net_income_cents' => 300000], ['member_id' => $b, 'net_income_cents' => 100000],
        ]]], 2);
        $shares = self::fixedShares(self::money($token));
        self::assertSame([112500, 37500, 0], $pool($shares));

        // And back to equal, with a stale version first.
        self::putSplit($token, ['split' => ['mode' => 'equal']], 2, 409);
        $split = self::putSplit($token, ['split' => ['mode' => 'equal'], 'buffer_cents' => 500], 3);
        self::assertSame(['mode' => 'equal', 'equal_share_pct' => 50, 'total_area_m2' => null, 'members' => []], $split['split']);
        self::assertSame(500, $split['buffer_cents']);
    }

    public function testFixedSplitSetByHandWithBuffer(): void
    {
        [$anna, $a, $b, $c] = self::flatOfThree();
        $token = $anna['token'];
        self::call('POST', '/v1/fixed-costs', ['title' => 'Rent', 'amount_cents' => 150000, 'paid_by' => $a], $token);
        $split = self::putSplit($token, ['buffer_cents' => 1000, 'split' => ['mode' => 'area', 'equal_share_pct' => 50, 'members' => [
            ['member_id' => $a, 'room_m2' => 20, 'amount_cents' => 70000],
            ['member_id' => $b, 'room_m2' => 15],
            ['member_id' => $c, 'percent' => 20],
        ]]], '*');
        self::assertSame(1000, $split['buffer_cents']);
        self::assertSame(70000, $split['split']['members'][0]['amount_cents']);
        // Anna 700.00, Cleo 20 % = 300.00, Ben the remaining 500.00; plus 10.00 buffer each,
        // except Anna, who pays the rent herself.
        $m = self::money($token);
        self::assertSame([$a => 70000, $b => 50000, $c => 30000], self::fixedShares($m)['Rent']);
        $totals = array_column($m['fixed_totals'], null, 'member_id');
        self::assertSame([71000, 1000], [$totals[$a]['total_cents'], $totals[$a]['buffer_cents']]);
        self::assertSame([], $totals[$a]['pay_to']);
        self::assertSame([['member_id' => $a, 'amount_cents' => 51000]], $totals[$b]['pay_to']);
        self::assertSame([['member_id' => $a, 'amount_cents' => 31000]], $totals[$c]['pay_to']);
    }

    public function testFixedSplitValidation(): void
    {
        [$anna, $a, $b] = self::flatOfThree();
        $token = $anna['token'];
        self::call('POST', '/v1/fixed-costs', ['title' => 'Rent', 'amount_cents' => 1000, 'paid_by' => $a], $token);
        $percent = static fn(float|int $x, float|int $y): array => ['mode' => 'percent', 'members' => [
            ['member_id' => $a, 'percent' => $x], ['member_id' => $b, 'percent' => $y],
        ]];
        $area = static fn(array $members, array $more = []): array => ['mode' => 'area', 'members' => $members] + $more;
        $bad = [
            [],
            ['split' => ['mode' => 'shares']],
            ['split' => $percent(60, 30)],
            ['split' => $percent(60.555, 39.445)],
            ['split' => ['mode' => 'income', 'members' => []]],
            ['split' => ['mode' => 'income', 'members' => [['member_id' => $a, 'net_income_cents' => -1]]]],
            ['split' => ['mode' => 'income', 'members' => [['member_id' => 'nobody', 'net_income_cents' => 1]]]],
            ['split' => $area([['member_id' => $a, 'room_m2' => 12.25]])],
            ['split' => $area([['member_id' => $a, 'room_m2' => 12, 'amount_cents' => 100, 'percent' => 10]])],
            ['split' => $area([['member_id' => $a, 'amount_cents' => 1001], ['member_id' => $b, 'room_m2' => 3]])],
            ['split' => $area([['member_id' => $a, 'percent' => 60], ['member_id' => $b, 'amount_cents' => 500]])],
            ['split' => $area([['member_id' => $a, 'percent' => 40], ['member_id' => $b, 'amount_cents' => 500]])],
            ['split' => $area([['member_id' => $a, 'room_m2' => 12]], ['equal_share_pct' => 101])],
            ['split' => $area([['member_id' => $a, 'room_m2' => 12], ['member_id' => $a, 'room_m2' => 3]])],
            ['split' => $area([['member_id' => $a, 'room_m2' => 12], ['member_id' => $b, 'room_m2' => 9]], ['total_area_m2' => 20])],
            ['split' => $area([['member_id' => $a, 'room_m2' => 12]], ['total_area_m2' => 10_000])],
            ['split' => ['mode' => 'equal'], 'buffer_cents' => -1],
            ['split' => ['mode' => 'equal'], 'buffer_cents' => 1_000_001],
        ];
        foreach ($bad as $body) {
            self::putSplit($token, $body, 0, 422);
        }
        self::assertSame(0, self::money($token)['fixed_split']['version']);
        self::putSplit($token, ['split' => $percent(60.5, 39.5)], 0);
    }

    public function testMoneyChangesScope(): void
    {
        [$anna, $a] = self::flatOfThree();
        $token = $anna['token'];
        $cursor = self::changes($token, null)['cursor'];
        self::addExpense($token, ['title' => 'Soap', 'amount_cents' => 300, 'paid_by' => $a]);
        self::assertSame(['money'], self::changes($token, $cursor)['changed']);
    }

    // ------------------------------------------------------------------ cleaning

    /** @return array<string, mixed> */
    private static function cleaning(string $token): array
    {
        $res = self::call('GET', '/v1/cleaning', null, $token);
        self::assertMatches('CleaningOverview', $res, 200);
        self::assertIsArray($res['body']);

        return $res['body'];
    }

    /**
     * @param array<string, mixed> $body
     * @return array<string, mixed>
     */
    private static function addPlan(string $token, array $body): array
    {
        $res = self::call('POST', '/v1/cleaning/plans', $body, $token);
        self::assertMatches('CleaningPlan', $res, 201);
        self::assertIsArray($res['body']);

        return $res['body'];
    }

    /**
     * @param array<string, mixed> $plan
     * @return array<string, array<string, mixed>> tasks by name
     */
    private static function tasksByName(array $plan): array
    {
        return array_column($plan['tasks'], null, 'name');
    }

    /**
     * @param array<string, mixed> $task
     * @param array<string, mixed>|null $body
     * @return array<string, mixed> the plan
     */
    private static function done(string $token, array $task, ?array $body = null): array
    {
        $res = self::call('POST', '/v1/cleaning/tasks/' . $task['id'] . '/done', $body, $token, ['If-Match' => (string) $task['version']]);
        self::assertMatches('CleaningPlan', $res, 200);
        self::assertIsArray($res['body']);

        return $res['body'];
    }

    public function testCleaningPlanCrud(): void
    {
        [$anna, $a, $b, $c] = self::flatOfThree();
        $token = $anna['token'];
        $empty = self::cleaning($token);
        self::assertSame(date('Y-m-d'), $empty['today']);
        self::assertSame([[], []], [$empty['plans'], $empty['tallies']]);
        self::assertCount(3, $empty['people']);

        $plan = self::addPlan($token, ['name' => 'Weekly', 'mode' => 'rotation', 'tasks' => [
            ['name' => 'Bathroom', 'interval_days' => 7],
            ['name' => 'Trash', 'small' => true, 'weekday' => 4],
            ['name' => 'Floors', 'weekday' => 7, 'interval_days' => 14, 'next_due' => date('Y-m-d', strtotime('+3 days'))],
        ]]);
        $tasks = self::tasksByName($plan);
        self::assertSame(['rotation', 1], [$plan['mode'], $plan['version']]);
        self::assertSame([false, null, 7, date('Y-m-d'), 'due'], [
            $tasks['Bathroom']['small'], $tasks['Bathroom']['weekday'], $tasks['Bathroom']['interval_days'],
            $tasks['Bathroom']['due_on'], $tasks['Bathroom']['state'],
        ]);
        self::assertSame([true, 4, null], [$tasks['Trash']['small'], $tasks['Trash']['weekday'], $tasks['Trash']['interval_days']]);
        self::assertSame(4, (int) date('N', (int) strtotime($tasks['Trash']['due_on'])));
        // Floors starts on the next Sunday on or after the chosen day.
        $floorsFrom = new \DateTimeImmutable('+3 days');
        $floorsDue = $floorsFrom->modify('+' . ((7 - (int) $floorsFrom->format('N')) % 7) . ' days')->format('Y-m-d');
        self::assertSame([7, 14, $floorsDue], [$tasks['Floors']['weekday'], $tasks['Floors']['interval_days'], $tasks['Floors']['due_on']]);
        self::assertSame('upcoming', $tasks['Floors']['state']);
        // Every rotation task has someone, and the work is spread out.
        $assignees = array_column($plan['tasks'], 'assignee_id');
        self::assertNotContains(null, $assignees);
        self::assertCount(3, array_unique($assignees));
        foreach ($assignees as $id) {
            self::assertContains($id, [$a, $b, $c]);
        }

        // Edit: rename, drop Trash, add Kitchen, switch Bathroom to weekly on Saturday.
        $put = ['name' => 'Our plan', 'mode' => 'rotation', 'tasks' => [
            ['id' => $tasks['Bathroom']['id'], 'name' => 'Bath', 'weekday' => 6],
            ['id' => $tasks['Floors']['id'], 'name' => 'Floors', 'weekday' => 7, 'interval_days' => 14],
            ['name' => 'Kitchen', 'interval_days' => 3, 'small' => true],
        ]];
        $path = '/v1/cleaning/plans/' . $plan['id'];
        $res = self::call('PUT', $path, $put, $token, ['If-Match' => '1']);
        self::assertMatches('CleaningPlan', $res, 200);
        self::assertIsArray($res['body']);
        $edited = self::tasksByName($res['body']);
        $names = array_keys($edited);
        sort($names);
        self::assertSame(['Bath', 'Floors', 'Kitchen'], $names);
        self::assertSame(['Our plan', 2], [$res['body']['name'], $res['body']['version']]);
        self::assertSame($tasks['Bathroom']['id'], $edited['Bath']['id']);
        self::assertSame(6, (int) date('N', (int) strtotime($edited['Bath']['due_on'])));
        // Unchanged schedule keeps its due date.
        self::assertSame($tasks['Floors']['due_on'], $edited['Floors']['due_on']);
        self::assertArrayNotHasKey('Trash', $edited);

        self::assertError(self::call('PUT', $path, $put, $token, ['If-Match' => '1']), 409, 'conflict');
        self::assertCount(1, self::cleaning($token)['plans']);

        self::assertError(self::call('DELETE', $path, null, $token, ['If-Match' => '1']), 409, 'conflict');
        self::assertSame(204, self::call('DELETE', $path, null, $token, ['If-Match' => '2'])['status']);
        self::assertSame([], self::cleaning($token)['plans']);
        self::assertError(self::call('DELETE', $path, null, $token), 404, 'not_found');

        // Other flats see nothing of it.
        $stranger = self::createFlat();
        self::assertError(self::call('PUT', $path, $put, $stranger['token']), 404, 'not_found');
    }

    public function testCleaningValidation(): void
    {
        [$anna] = self::flatOfThree();
        $token = $anna['token'];
        $task = ['name' => 'Bath', 'interval_days' => 7];
        $cases = [
            'name' => ['name' => ' ', 'mode' => 'rotation', 'tasks' => [$task]],
            'mode' => ['name' => 'P', 'mode' => 'chaos', 'tasks' => [$task]],
            'tasks' => ['name' => 'P', 'mode' => 'pool', 'tasks' => []],
            'tasks[1].name' => ['name' => 'P', 'mode' => 'pool', 'tasks' => [$task, ['name' => '', 'interval_days' => 7]]],
            'tasks[0].interval_days' => ['name' => 'P', 'mode' => 'pool', 'tasks' => [['name' => 'X', 'interval_days' => 0]]],
            'tasks[0].weekday' => ['name' => 'P', 'mode' => 'pool', 'tasks' => [['name' => 'X', 'weekday' => 8]]],
            'tasks[1].interval_days' => ['name' => 'P', 'mode' => 'pool', 'tasks' => [$task, ['name' => 'X']]],
            'tasks[0].small' => ['name' => 'P', 'mode' => 'pool', 'tasks' => [$task + ['small' => 'yes']]],
            'tasks[0].next_due' => ['name' => 'P', 'mode' => 'pool', 'tasks' => [$task + ['next_due' => date('Y-m-d', strtotime('-1 day'))]]],
            'tasks[0].id' => ['name' => 'P', 'mode' => 'pool', 'tasks' => [$task + ['id' => '01ARZ3NDEKTSV4RRFFQ69G5FAV']]],
        ];
        foreach ($cases as $field => $body) {
            $res = self::call('POST', '/v1/cleaning/plans', $body, $token);
            self::assertError($res, 422, 'validation_failed');
            self::assertIsArray($res['body']);
            self::assertSame($field, $res['body']['error']['field'] ?? null, $res['raw']);
        }
    }

    public function testRotationDoneTakeOverAndUndo(): void
    {
        [$anna, $a, $b] = self::flatOfThree();
        $token = $anna['token'];
        $plan = self::addPlan($token, ['name' => 'Weekly', 'mode' => 'rotation', 'tasks' => [
            ['name' => 'Bathroom', 'interval_days' => 7],
        ]]);
        $task = $plan['tasks'][0];
        $assignee = $task['assignee_id'];

        // Anyone can do it, also for someone else; the effort counts for the doer.
        $after = self::done($token, $task, ['member_id' => $b]);
        $t = $after['tasks'][0];
        // It stays ticked (and in its place) until tomorrow.
        self::assertSame([date('Y-m-d', strtotime('+7 days')), 'done', $b, date('Y-m-d')], [$t['due_on'], $t['state'], $t['last_done_by'], $t['last_done_on']]);
        self::assertNotNull($t['last_completion_id']);
        // Ben did it, so it goes to someone else next time.
        self::assertNotSame($b, $t['assignee_id']);
        self::assertError(self::call('POST', '/v1/cleaning/tasks/' . $task['id'] . '/done', null, $token, ['If-Match' => (string) $task['version']]), 409, 'conflict');
        // Nobody does a task twice in a day.
        self::assertError(self::call('POST', '/v1/cleaning/tasks/' . $t['id'] . '/done', null, $token, ['If-Match' => (string) $t['version']]), 409, 'already_done');

        // Hand over to Anna.
        $res = self::call('POST', '/v1/cleaning/tasks/' . $t['id'] . '/assign', ['member_id' => $a], $token, ['If-Match' => (string) $t['version']]);
        self::assertMatches('CleaningPlan', $res, 200);
        self::assertIsArray($res['body']);
        self::assertSame($a, $res['body']['tasks'][0]['assignee_id']);
        self::assertError(self::call('POST', '/v1/cleaning/tasks/' . $t['id'] . '/assign', [], $token), 422, 'validation_failed');

        // Undo puts it back as it was before "done".
        $res = self::call('DELETE', '/v1/cleaning/completions/' . $t['last_completion_id'], null, $token);
        self::assertMatches('CleaningPlan', $res, 200);
        self::assertIsArray($res['body']);
        $u = $res['body']['tasks'][0];
        self::assertSame([date('Y-m-d'), 'due', $assignee, null, null], [$u['due_on'], $u['state'], $u['assignee_id'], $u['last_done_by'], $u['last_completion_id']]);
        self::assertError(self::call('DELETE', '/v1/cleaning/completions/' . $t['last_completion_id'], null, $token), 404, 'not_found');
    }

    public function testOnlyTheLatestDoneCanBeUndone(): void
    {
        [$anna] = self::flatOfThree();
        $token = $anna['token'];
        $plan = self::addPlan($token, ['name' => 'P', 'mode' => 'rotation', 'tasks' => [['name' => 'Trash', 'interval_days' => 1]]]);
        $first = self::done($token, $plan['tasks'][0])['tasks'][0];
        // Pretend that was yesterday: a task can only be done once a day.
        self::pdo()->prepare('UPDATE cleaning_tasks SET last_done_on = ? WHERE id = ?')
            ->execute([date('Y-m-d', strtotime('-1 day')), $first['id']]);
        $second = self::done($token, $first)['tasks'][0];
        self::assertError(self::call('DELETE', '/v1/cleaning/completions/' . $first['last_completion_id'], null, $token), 409, 'conflict');
        self::assertSame(200, self::call('DELETE', '/v1/cleaning/completions/' . $second['last_completion_id'], null, $token)['status']);
    }

    public function testPoolRoundResetsWhenAllAreDone(): void
    {
        [$anna, , $b] = self::flatOfThree();
        $token = $anna['token'];
        $plan = self::addPlan($token, ['name' => 'Pool', 'mode' => 'pool', 'tasks' => [
            ['name' => 'Kitchen', 'interval_days' => 7],
            ['name' => 'Bath', 'interval_days' => 7],
        ]]);
        self::assertSame([null, null], array_column($plan['tasks'], 'assignee_id'));
        $tasks = self::tasksByName($plan);

        $after = self::tasksByName(self::done($token, $tasks['Kitchen']));
        self::assertSame(['done', 'due'], [$after['Kitchen']['state'], $after['Bath']['state']]);
        self::assertSame($anna['state']['me_id'], $after['Kitchen']['last_done_by']);

        // Last one done → new round. Both stay ticked today (and are due in a week).
        $after = self::tasksByName(self::done($token, $after['Bath'], ['member_id' => $b]));
        self::assertSame(['done', 'done'], [$after['Kitchen']['state'], $after['Bath']['state']]);

        // Undo the last one → back in the old round.
        $res = self::call('DELETE', '/v1/cleaning/completions/' . $after['Bath']['last_completion_id'], null, $token);
        self::assertIsArray($res['body']);
        $undone = self::tasksByName($res['body']);
        self::assertSame(['done', 'due'], [$undone['Kitchen']['state'], $undone['Bath']['state']]);

        // Pool tasks have nobody assigned.
        self::assertError(self::call('POST', '/v1/cleaning/tasks/' . $undone['Bath']['id'] . '/assign', ['member_id' => $b], $token), 422, 'validation_failed');
    }

    public function testAwayMembersGetNoRotationTasks(): void
    {
        [$anna, $a, $b, $c] = self::flatOfThree();
        $token = $anna['token'];
        $plan = self::addPlan($token, ['name' => 'P', 'mode' => 'rotation', 'tasks' => [
            ['name' => 'One', 'interval_days' => 7],
            ['name' => 'Two', 'interval_days' => 7],
            ['name' => 'Three', 'interval_days' => 7],
        ]]);
        self::assertContains($b, array_column($plan['tasks'], 'assignee_id'));
        $until = date('Y-m-d', strtotime('+10 days'));
        self::assertSame(200, self::call('PATCH', '/v1/members/' . $b, ['status' => 'away', 'away_until' => $until], $token)['status']);

        $assignees = array_column(self::cleaning($token)['plans'][0]['tasks'], 'assignee_id');
        self::assertNotContains($b, $assignees);
        foreach ($assignees as $id) {
            self::assertContains($id, [$a, $c]);
        }
        $task = self::cleaning($token)['plans'][0]['tasks'][0];
        self::assertError(self::call('POST', '/v1/cleaning/tasks/' . $task['id'] . '/assign', ['member_id' => $b], $token), 422, 'validation_failed');

        // Removed members' tasks move on too.
        self::assertSame(204, self::call('DELETE', '/v1/members/' . $c, null, $token)['status']);
        self::assertSame([$a, $a, $a], array_column(self::cleaning($token)['plans'][0]['tasks'], 'assignee_id'));
    }

    public function testAwaySetLateForgivesTheDaysAndMovesTheirTasks(): void
    {
        [$anna, $a, $b, $c] = self::flatOfThree();
        $token = $anna['token'];
        $plan = self::addPlan($token, ['name' => 'P', 'mode' => 'rotation', 'tasks' => [['name' => 'T', 'interval_days' => 7]]]);
        $task = $plan['tasks'][0];
        $pdo = self::pdo();
        $find = $pdo->prepare('SELECT flat_id FROM cleaning_tasks WHERE id = ?');
        $find->execute([$task['id']]);
        $flatId = $find->fetchColumn();
        // Ben's task has been overdue since he left 3 days ago.
        $pdo->prepare('UPDATE cleaning_tasks SET assignee_id = ?, due_on = ? WHERE id = ?')
            ->execute([$b, date('Y-m-d', strtotime('-2 days')), $task['id']]);
        $insert = $pdo->prepare(
            "INSERT INTO cleaning_completions (id, flat_id, plan_id, task_id, member_id, weight, present_ids, round, done_on, prev_state, created_by, created_at)
             VALUES (?, ?, ?, ?, ?, 3, ?, 0, ?, '{}', NULL, '2026-01-01T00:00:00Z')",
        );
        $all = (string) json_encode([$a, $b, $c]);
        // Anna cleaned 5 days ago (Ben home), Cleo 2 days ago (Ben already gone, but still counted).
        foreach ([[$a, 5], [$c, 2]] as $i => [$who, $daysAgo]) {
            $insert->execute([sprintf('01TESTLATEAWAY%012d', $i), $flatId, $plan['id'], $task['id'], $who, $all, date('Y-m-d', strtotime("-$daysAgo days"))]);
        }

        self::assertSame(200, self::call('PATCH', '/v1/members/' . $b, [
            'status' => 'away', 'away_from' => date('Y-m-d', strtotime('-3 days')), 'away_until' => date('Y-m-d', strtotime('+4 days')),
        ], $token)['status']);

        // His overdue task went to someone at home.
        self::assertContains(self::cleaning($token)['plans'][0]['tasks'][0]['assignee_id'], [$a, $c]);
        // Before he left he owes his share of Anna's task (1); Cleo's after that is between her and Anna.
        $shares = array_column(self::call('GET', '/v1/cleaning/history', null, $token)['body']['shares'], null, 'member_id');
        self::assertEqualsWithDelta(1.0, $shares[$b]['fair_effort'], 0.01);
        self::assertEqualsWithDelta(2.5, $shares[$a]['fair_effort'], 0.01);
        self::assertEqualsWithDelta(2.5, $shares[$c]['fair_effort'], 0.01);
    }

    public function testFairnessOnlyCountsTheLastFourWeeks(): void
    {
        [$anna, $a, $b, $c] = self::flatOfThree();
        $token = $anna['token'];
        $plan = self::addPlan($token, ['name' => 'P', 'mode' => 'rotation', 'tasks' => [['name' => 'T', 'interval_days' => 7]]]);
        $task = $plan['tasks'][0];
        $find = self::pdo()->prepare('SELECT flat_id FROM cleaning_tasks WHERE id = ?');
        $find->execute([$task['id']]);
        $flatId = $find->fetchColumn();
        $insert = self::pdo()->prepare(
            "INSERT INTO cleaning_completions (id, flat_id, plan_id, task_id, member_id, weight, present_ids, round, done_on, prev_state, created_by, created_at)
             VALUES (?, ?, ?, ?, ?, ?, ?, 0, ?, '{}', NULL, '2026-01-01T00:00:00Z')",
        );
        $all = (string) json_encode([$a, $b, $c]);
        // Anna did a lot 29 days ago (forgotten), Chris a normal and Ben a small task this week.
        foreach ([[$a, 30, 29], [$c, 3, 3], [$b, 1, 2]] as $i => [$who, $weight, $daysAgo]) {
            $insert->execute([sprintf('01TESTCOMPLETION%010d', $i), $flatId, $plan['id'], 'other-task', $who, $weight, $all, date('Y-m-d', strtotime("-$daysAgo days"))]);
        }
        self::pdo()->prepare('UPDATE cleaning_tasks SET assignee_id = NULL WHERE id = ?')->execute([$task['id']]);

        // Counting all time, Ben (least done) would be next; within 4 weeks it's Anna.
        self::assertSame($a, self::cleaning($token)['plans'][0]['tasks'][0]['assignee_id']);
    }

    public function testCleaningHistory(): void
    {
        [$anna, $a, $b, $c] = self::flatOfThree();
        $token = $anna['token'];
        $plan = self::addPlan($token, ['name' => 'Flat', 'mode' => 'rotation', 'tasks' => [
            ['name' => 'Bathroom', 'interval_days' => 7],
            ['name' => 'Trash', 'interval_days' => 3, 'small' => true],
            ['name' => 'Kitchen', 'interval_days' => 7],
        ]]);
        $set = self::pdo()->prepare('UPDATE cleaning_tasks SET assignee_id = ? WHERE id = ?');
        foreach ([[$b, 0], [$c, 1], [$a, 2]] as [$who, $i]) {
            $set->execute([$who, $plan['tasks'][$i]['id']]);
        }
        $tasks = self::tasksByName(self::cleaning($token)['plans'][0]);
        self::done($token, $tasks['Bathroom']); // Anna does Ben's bathroom
        self::done($token, $tasks['Trash'], ['member_id' => $c]); // Cleo her own trash
        $kitchen = self::tasksByName(self::done($token, $tasks['Kitchen']))['Kitchen'];
        self::assertSame(200, self::call('DELETE', '/v1/cleaning/completions/' . $kitchen['last_completion_id'], null, $token)['status']);

        $res = self::call('GET', '/v1/cleaning/history', null, $token);
        self::assertMatches('CleaningHistory', $res, 200);
        self::assertIsArray($res['body']);
        $history = $res['body'];
        self::assertSame([date('Y-m-d', strtotime('-27 days')), date('Y-m-d')], [$history['from'], $history['to']]);
        $entries = $history['entries'];
        usort($entries, static fn(array $x, array $y): int => strcmp($x['task_name'], $y['task_name']));
        self::assertSame(
            [['Flat', 'Bathroom', $a, false, $b], ['Flat', 'Trash', $c, true, null]],
            array_map(static fn(array $e): array => [$e['plan_name'], $e['task_name'], $e['member_id'], $e['small'], $e['for_member_id'] ?? null], $entries),
        );
        $shares = array_column($history['shares'], null, 'member_id');
        self::assertSame([$a => [1, 3], $b => [0, 0], $c => [1, 1]], array_map(static fn(array $s): array => [$s['done'], $s['effort']], $shares));
        foreach ($shares as $share) {
            self::assertEqualsWithDelta(4 / 3, $share['fair_effort'], 0.01);
        }
        self::assertCount(3, $history['people']);

        self::assertMatches('CleaningHistory', self::call('GET', '/v1/cleaning/history?days=366', null, $token), 200);
        foreach (['6', '367', 'week', '-1'] as $days) {
            self::assertError(self::call('GET', '/v1/cleaning/history?days=' . $days, null, $token), 422, 'validation_failed');
        }
    }

    public function testTallies(): void
    {
        [$anna, $a, $b, $c] = self::flatOfThree();
        $token = $anna['token'];
        $res = self::call('POST', '/v1/cleaning/tallies', ['name' => 'Dishwasher', 'period' => 'week', 'rolling' => false], $token);
        self::assertMatches('Tally', $res, 201);
        self::assertIsArray($res['body']);
        $tally = $res['body'];
        self::assertFalse($tally['rolling']);
        self::assertNull($tally['reset_on']);
        self::assertSame(date('Y-m-d', strtotime('monday this week')), $tally['period_start']);
        self::assertSame([[$a, 0], [$b, 0], [$c, 0]], array_map(static fn(array $x): array => [$x['member_id'], $x['count']], $tally['counts']));
        self::assertSame([], $tally['previous_counts']);

        $mark = static function (?array $body) use ($token, $tally): array {
            $res = self::call('POST', '/v1/cleaning/tallies/' . $tally['id'] . '/marks', $body, $token);
            self::assertMatches('TallyMarkResult', $res, 201);
            self::assertIsArray($res['body']);

            return $res['body'];
        };
        $mark(null);
        $mark(['member_id' => $b]);
        $last = $mark(null);
        self::assertSame([2, 1, 0], array_column($last['tally']['counts'], 'count'));

        $remove = '/v1/cleaning/tallies/' . $tally['id'] . '/marks/remove';
        $res = self::call('POST', $remove, null, $token);
        self::assertMatches('Tally', $res, 200);
        self::assertIsArray($res['body']);
        self::assertSame([1, 1, 0], array_column($res['body']['counts'], 'count'));
        $res = self::call('POST', $remove, ['member_id' => $b], $token);
        self::assertMatches('Tally', $res, 200);
        self::assertIsArray($res['body']);
        self::assertSame([1, 0, 0], array_column($res['body']['counts'], 'count'));
        self::assertError(self::call('POST', $remove, ['member_id' => $b], $token), 404, 'not_found');

        $mark(['member_id' => $b]);

        // Strokes from last week show as the previous period.
        self::pdo()->prepare('UPDATE tally_marks SET done_on = ? WHERE member_id = ?')
            ->execute([date('Y-m-d', strtotime('monday this week -2 days')), $b]);
        $listed = self::cleaning($token)['tallies'][0];
        self::assertSame([1, 0, 0], array_column($listed['counts'], 'count'));
        self::assertSame([['member_id' => $b, 'count' => 1]], $listed['previous_counts']);

        // Monthly, renamed.
        $res = self::call('PUT', '/v1/cleaning/tallies/' . $tally['id'], ['name' => 'Dishes', 'period' => 'month'], $token, ['If-Match' => (string) $tally['version']]);
        self::assertMatches('Tally', $res, 200);
        self::assertIsArray($res['body']);
        self::assertSame(['Dishes', 'month', date('Y-m-01')], [$res['body']['name'], $res['body']['period'], $res['body']['period_start']]);
        // Left out, rolling stays as it was (older apps).
        self::assertFalse($res['body']['rolling']);
        self::assertError(self::call('PUT', '/v1/cleaning/tallies/' . $tally['id'], ['name' => 'X', 'period' => 'week'], $token, ['If-Match' => (string) $tally['version']]), 409, 'conflict');

        foreach ([['name' => '', 'period' => 'week'], ['name' => 'X', 'period' => 'day'], ['name' => 'X']] as $body) {
            self::assertError(self::call('POST', '/v1/cleaning/tallies', $body, $token), 422, 'validation_failed');
        }
        $stranger = self::createFlat();
        self::assertError(self::call('POST', '/v1/cleaning/tallies/' . $tally['id'] . '/marks', null, $stranger['token']), 404, 'not_found');

        self::assertSame(204, self::call('DELETE', '/v1/cleaning/tallies/' . $tally['id'], null, $token)['status']);
        self::assertSame([], self::cleaning($token)['tallies']);
    }

    public function testRollingTallies(): void
    {
        [$anna, $a, $b] = self::flatOfThree();
        $token = $anna['token'];
        $res = self::call('POST', '/v1/cleaning/tallies', ['name' => 'Dishwasher', 'period' => 'week'], $token);
        self::assertMatches('Tally', $res, 201);
        self::assertIsArray($res['body']);
        $tally = $res['body'];
        // Rolling by default: the last 7 days, today included.
        self::assertTrue($tally['rolling']);
        self::assertSame([date('Y-m-d', strtotime('-6 days')), date('Y-m-d')], [$tally['period_start'], $tally['period_end']]);

        $url = '/v1/cleaning/tallies/' . $tally['id'];
        foreach ([[$a, '-6 days'], [$a, '-7 days'], [$b, '-13 days'], [$b, '-14 days']] as [$member, $when]) {
            self::call('POST', $url . '/marks', ['member_id' => $member], $token);
            self::pdo()->prepare('UPDATE tally_marks SET done_on = ? WHERE id = (SELECT id FROM (SELECT id FROM tally_marks ORDER BY id DESC LIMIT 1) AS t)')
                ->execute([date('Y-m-d', strtotime($when))]);
        }
        $listed = self::cleaning($token)['tallies'][0];
        // A week ago today has dropped out; the 7 days before count as "last week".
        self::assertSame([1, 0, 0], array_column($listed['counts'], 'count'));
        self::assertSame([['member_id' => $a, 'count' => 1], ['member_id' => $b, 'count' => 1]], $listed['previous_counts']);

        // Monthly: this week and the 3 before, from Monday.
        $res = self::call('PUT', $url, ['name' => 'Dishwasher', 'period' => 'month', 'rolling' => true], $token, ['If-Match' => (string) $tally['version']]);
        self::assertMatches('Tally', $res, 200);
        self::assertIsArray($res['body']);
        $monday = date('Y-m-d', strtotime('monday this week'));
        self::assertSame((new \DateTimeImmutable($monday))->modify('-21 days')->format('Y-m-d'), $res['body']['period_start']);
        self::assertSame([2, 2, 0], array_column($res['body']['counts'], 'count'));
        $version = (string) $res['body']['version'];

        // Reset by hand: nothing counts from before, also not as the period before.
        self::assertError(self::call('POST', $url . '/reset', null, $token, ['If-Match' => '1']), 409, 'conflict');
        $res = self::call('POST', $url . '/reset', null, $token, ['If-Match' => $version]);
        self::assertMatches('Tally', $res, 200);
        self::assertIsArray($res['body']);
        self::assertSame([date('Y-m-d'), date('Y-m-d')], [$res['body']['reset_on'], $res['body']['period_start']]);
        self::assertSame([0, 0, 0], array_column($res['body']['counts'], 'count'));
        self::assertSame([], $res['body']['previous_counts']);
        self::assertError(self::call('POST', $url . '/marks/remove', ['member_id' => $a], $token), 404, 'not_found');
        $res = self::call('POST', $url . '/marks', null, $token);
        self::assertIsArray($res['body']);
        self::assertSame([1, 0, 0], array_column($res['body']['tally']['counts'], 'count'));
    }

    public function testCleaningChangesScope(): void
    {
        [$anna] = self::flatOfThree();
        $token = $anna['token'];
        $cursor = self::changes($token, null)['cursor'];
        $plan = self::addPlan($token, ['name' => 'P', 'mode' => 'pool', 'tasks' => [['name' => 'Bath', 'interval_days' => 7]]]);
        $next = self::changes($token, $cursor);
        self::assertSame(['cleaning'], $next['changed']);
        self::done($token, $plan['tasks'][0]);
        self::assertSame(['cleaning'], self::changes($token, $next['cursor'])['changed']);

        // A new day marks the scope changed once (due states move on).
        $cursor = self::changes($token, null)['cursor'];
        self::pdo()->prepare('UPDATE flats SET cleaning_day = ? WHERE id = ?')->execute(['2000-01-01', $anna['state']['flat']['id']]);
        $next = self::changes($token, $cursor);
        self::assertSame(['cleaning'], $next['changed']);
        self::assertSame([], self::changes($token, $next['cursor'])['changed']);
    }

    // ------------------------------------------------------------------ flat info transfer (vault)

    private static function b64(string $bytes): string
    {
        return rtrim(strtr(base64_encode($bytes), '+/', '-_'), '=');
    }

    private static function key(): string
    {
        return self::b64(random_bytes(32));
    }

    /** Registers a key for the token's device (a new one by default); returns the device id. */
    private static function device(string $token, ?string $pubkey = null): string
    {
        $res = self::call('PUT', '/v1/vault/device', ['pubkey' => $pubkey ?? self::key()], $token);
        self::assertMatches('VaultDeviceId', $res, 200);

        return (string) $res['body']['device_id'];
    }

    /**
     * @param int<1, max> $bytes
     * @return array{device_id: string, ephemeral: string, box: string}
     */
    private static function box(string $deviceId, int $bytes = 64): array
    {
        return ['device_id' => $deviceId, 'ephemeral' => self::key(), 'box' => self::b64(random_bytes($bytes))];
    }

    /** @return list<array<string, mixed>> */
    private static function requests(string $token): array
    {
        $res = self::call('GET', '/v1/vault/requests', null, $token);
        self::assertMatches('VaultRequests', $res, 200);

        return $res['body']['requests'];
    }

    /** @return list<array<string, mixed>> */
    private static function envelopes(string $token): array
    {
        $res = self::call('GET', '/v1/vault/envelopes', null, $token);
        self::assertMatches('VaultEnvelopes', $res, 200);

        return $res['body']['envelopes'];
    }

    public function testVaultDeviceRegistration(): void
    {
        $anna = self::createFlat();
        $jonas = self::join($anna['join'], 'Jonas');
        $annaKey = self::key();
        $jonasKey = self::key();
        $annaDevice = self::device($anna['token'], $annaKey);
        // The same key again is the same device.
        self::assertSame($annaDevice, self::device($anna['token'], $annaKey));
        // Another device can't take that key.
        self::assertError(self::call('PUT', '/v1/vault/device', ['pubkey' => $annaKey], $jonas['token']), 409, 'key_taken');
        $jonasDevice = self::device($jonas['token'], $jonasKey);

        // Each device sees the others, not itself.
        $res = self::call('GET', '/v1/vault/devices', null, $anna['token']);
        self::assertMatches('VaultDevices', $res, 200);
        self::assertSame([['device_id' => $jonasDevice, 'member_id' => $jonas['state']['me_id'], 'pubkey' => $jonasKey]], $res['body']['devices']);
        self::assertSame([$annaDevice], array_column(self::call('GET', '/v1/vault/devices', null, $jonas['token'])['body']['devices'], 'device_id'));

        // A new key is a new device; the old one is gone.
        $newDevice = self::device($anna['token']);
        self::assertNotSame($annaDevice, $newDevice);
        self::assertSame([$newDevice], array_column(self::call('GET', '/v1/vault/devices', null, $jonas['token'])['body']['devices'], 'device_id'));

        foreach (['', 'abc', self::b64(random_bytes(31)), self::b64(random_bytes(33)), $jonasKey . '=', str_repeat('+', 43), 42] as $bad) {
            self::assertError(self::call('PUT', '/v1/vault/device', ['pubkey' => $bad], $anna['token']), 422, 'validation_failed');
        }
        self::assertSame(401, self::call('GET', '/v1/vault/devices')['status']);
        // Another flat's devices are not visible.
        self::assertSame([], self::call('GET', '/v1/vault/devices', null, self::createFlat()['token'])['body']['devices']);
    }

    public function testVaultRequestDeclineAndCancel(): void
    {
        $anna = self::createFlat();
        $jonas = self::join($anna['join'], 'Jonas');
        $mia = self::join($anna['join'], 'Mia');
        self::assertError(self::call('POST', '/v1/vault/requests', ['boxes' => []], $mia['token']), 409, 'no_device');

        $annaDevice = self::device($anna['token']);
        $jonasDevice = self::device($jonas['token']);
        $miaDevice = self::device($mia['token']);
        $toAnna = self::box($annaDevice);
        $toJonas = self::box($jonasDevice);
        $res = self::call('POST', '/v1/vault/requests', ['boxes' => [$toAnna, $toJonas]], $mia['token']);
        self::assertMatches('VaultRequestCreated', $res, 201);
        $requestId = $res['body']['id'];

        // Each device sees only the box sealed to it.
        [$seen] = self::requests($anna['token']);
        self::assertSame($requestId, $seen['id']);
        self::assertSame($mia['state']['me_id'], $seen['member_id']);
        self::assertSame($miaDevice, $seen['device_id']);
        self::assertSame('open', $seen['status']);
        self::assertSame([$toAnna['ephemeral'], $toAnna['box']], [$seen['ephemeral'], $seen['box']]);
        [$seen] = self::requests($jonas['token']);
        self::assertSame([$toJonas['ephemeral'], $toJonas['box']], [$seen['ephemeral'], $seen['box']]);
        // The requester sees its own request, without boxes.
        [$own] = self::requests($mia['token']);
        self::assertSame([$requestId, null, null], [$own['id'], $own['ephemeral'], $own['box']]);

        self::assertError(self::call('POST', "/v1/vault/requests/$requestId/decline", null, $mia['token']), 409, 'own_request');
        self::assertSame(204, self::call('POST', "/v1/vault/requests/$requestId/decline", null, $jonas['token'])['status']);
        self::assertError(self::call('POST', "/v1/vault/requests/$requestId/decline", null, $anna['token']), 409, 'request_closed');
        // Closed requests leave the flatmates' lists; the requester sees who declined.
        self::assertSame([], self::requests($anna['token']));
        [$own] = self::requests($mia['token']);
        self::assertSame(['declined', $jonas['state']['me_id']], [$own['status'], $own['closed_by']]);
        $boxes = self::pdo()->prepare('SELECT COUNT(*) FROM vault_request_boxes WHERE request_id = ?');
        $boxes->execute([$requestId]);
        self::assertSame(0, (int) $boxes->fetchColumn());

        // Only the requester can clear it.
        self::assertError(self::call('DELETE', "/v1/vault/requests/$requestId", null, $anna['token']), 404, 'not_found');
        self::assertSame(204, self::call('DELETE', "/v1/vault/requests/$requestId", null, $mia['token'])['status']);
        self::assertSame([], self::requests($mia['token']));
        self::assertError(self::call('DELETE', "/v1/vault/requests/$requestId", null, $mia['token']), 404, 'not_found');

        // A new request replaces the last; "Get latest" has no boxes.
        $first = self::call('POST', '/v1/vault/requests', ['boxes' => [self::box($annaDevice)]], $mia['token'])['body']['id'];
        $second = self::call('POST', '/v1/vault/requests', null, $mia['token']);
        self::assertMatches('VaultRequestCreated', $second, 201);
        [$seen] = self::requests($anna['token']);
        self::assertSame([$second['body']['id'], null, null], [$seen['id'], $seen['ephemeral'], $seen['box']]);
        self::assertError(self::call('POST', "/v1/vault/requests/$first/decline", null, $anna['token']), 404, 'not_found');

        // Another flat can't see or touch it.
        $other = self::createFlat();
        self::device($other['token']);
        self::assertSame([], self::requests($other['token']));
        self::assertError(self::call('POST', '/v1/vault/requests/' . $second['body']['id'] . '/decline', null, $other['token']), 404, 'not_found');
    }

    public function testVaultBoxesAreValidated(): void
    {
        $anna = self::createFlat();
        $jonas = self::join($anna['join'], 'Jonas');
        $annaDevice = self::device($anna['token']);
        $jonasDevice = self::device($jonas['token']);
        $other = self::createFlat();
        $otherDevice = self::device($other['token']);

        $bad = [
            'not a list' => ['x' => self::box($annaDevice)],
            'own device' => [self::box($jonasDevice)],
            'twice' => [self::box($annaDevice), self::box($annaDevice)],
            'other flat' => [self::box($otherDevice)],
            'unknown device' => [self::box('nope')],
            'too big' => [self::box($annaDevice, 1025)],
            'too small' => [self::box($annaDevice, 28)],
            'bad ephemeral' => [['ephemeral' => 'abc'] + self::box($annaDevice)],
            'bad box' => [['box' => 'not base64!'] + self::box($annaDevice)],
            'too many' => array_fill(0, 51, self::box($annaDevice)),
        ];
        foreach ($bad as $why => $boxes) {
            $res = self::call('POST', '/v1/vault/requests', ['boxes' => $boxes], $jonas['token']);
            self::assertSame(422, $res['status'], $why . ': ' . $res['raw']);
        }
        self::assertSame(201, self::call('POST', '/v1/vault/requests', ['boxes' => [self::box($annaDevice, 1024)]], $jonas['token'])['status']);

        // Envelopes may be larger, but not empty.
        self::assertError(self::call('POST', '/v1/vault/envelopes', ['envelopes' => []], $anna['token']), 422, 'validation_failed');
        self::assertError(self::call('POST', '/v1/vault/envelopes', [], $anna['token']), 422, 'validation_failed');
        self::assertSame(204, self::call('POST', '/v1/vault/envelopes', ['envelopes' => [self::box($jonasDevice, 4096)]], $anna['token'])['status']);
        self::assertError(self::call('POST', '/v1/vault/envelopes', ['envelopes' => [self::box($jonasDevice)], 'request_id' => 7], $anna['token']), 422, 'validation_failed');
        self::assertError(self::call('POST', '/v1/vault/envelopes', ['envelopes' => [self::box($jonasDevice)], 'request_id' => 'nope'], $anna['token']), 404, 'not_found');
    }

    public function testVaultRequestsAreRateLimited(): void
    {
        $anna = self::createFlat();
        self::device($anna['token']);
        for ($i = 0; $i < 10; $i++) {
            self::assertSame(201, self::call('POST', '/v1/vault/requests', null, $anna['token'])['status']);
        }
        self::assertError(self::call('POST', '/v1/vault/requests', null, $anna['token']), 429, 'rate_limited');
    }

    public function testVaultEnvelopesAnswerAndAreDeleted(): void
    {
        $anna = self::createFlat();
        $jonas = self::join($anna['join'], 'Jonas');
        $mia = self::join($anna['join'], 'Mia');
        self::device($anna['token']);
        $jonasDevice = self::device($jonas['token']);
        $miaDevice = self::device($mia['token']);
        // Without a device there is nothing to fetch.
        self::assertSame([], self::envelopes(self::join($anna['join'], 'Lea')['token']));

        $requestId = self::call('POST', '/v1/vault/requests', null, $mia['token'])['body']['id'];
        $cursor = self::changes($anna['token'], null)['cursor'];
        $toMia = self::box($miaDevice, 2048);
        $toJonas = self::box($jonasDevice);
        $res = self::call('POST', '/v1/vault/envelopes', ['request_id' => $requestId, 'envelopes' => [$toMia, $toJonas]], $anna['token']);
        self::assertSame(204, $res['status'], $res['raw']);
        self::assertSame(['vault'], self::changes($anna['token'], $cursor)['changed']);

        // The request is answered; a second answer still delivers but doesn't reopen it.
        [$own] = self::requests($mia['token']);
        self::assertSame(['answered', $anna['state']['me_id']], [$own['status'], $own['closed_by']]);
        self::assertSame([], self::requests($jonas['token']));
        self::assertSame(204, self::call('POST', '/v1/vault/envelopes', ['request_id' => $requestId, 'envelopes' => [self::box($miaDevice)]], $jonas['token'])['status']);
        self::assertSame($anna['state']['me_id'], self::requests($mia['token'])[0]['closed_by']);

        $got = self::envelopes($mia['token']);
        self::assertCount(2, $got);
        self::assertSame([$anna['state']['me_id'], $toMia['ephemeral'], $toMia['box']], [$got[0]['from_member_id'], $got[0]['ephemeral'], $got[0]['box']]);
        self::assertSame($jonas['state']['me_id'], $got[1]['from_member_id']);
        self::assertSame([$toJonas['box']], array_column(self::envelopes($jonas['token']), 'box'));

        // Only the recipient can delete one.
        self::assertError(self::call('DELETE', '/v1/vault/envelopes/' . $got[0]['id'], null, $jonas['token']), 404, 'not_found');
        self::assertSame(204, self::call('DELETE', '/v1/vault/envelopes/' . $got[0]['id'], null, $mia['token'])['status']);
        self::assertError(self::call('DELETE', '/v1/vault/envelopes/' . $got[0]['id'], null, $mia['token']), 404, 'not_found');
        self::assertCount(1, self::envelopes($mia['token']));

        // A new key drops what was sealed to the old one.
        self::device($mia['token']);
        self::assertSame([], self::envelopes($mia['token']));
    }

    public function testVaultKeepsAFewEnvelopesPerSender(): void
    {
        $anna = self::createFlat();
        $jonas = self::join($anna['join'], 'Jonas');
        $mia = self::join($anna['join'], 'Mia');
        self::device($anna['token']);
        self::device($jonas['token']);
        $miaDevice = self::device($mia['token']);

        $fromJonas = self::box($miaDevice);
        self::call('POST', '/v1/vault/envelopes', ['envelopes' => [$fromJonas]], $jonas['token']);
        $boxes = [];
        for ($i = 0; $i < 7; $i++) {
            $boxes[] = $box = self::box($miaDevice);
            self::assertSame(204, self::call('POST', '/v1/vault/envelopes', ['envelopes' => [$box]], $anna['token'])['status']);
        }

        // Anna's five newest, and Jonas's one: her pile doesn't push his out.
        $got = self::envelopes($mia['token']);
        self::assertSame(
            [$fromJonas['box'], ...array_column(array_slice($boxes, 2), 'box')],
            array_column($got, 'box'),
        );
    }

    public function testVaultDataExpiresAfterADay(): void
    {
        $anna = self::createFlat();
        $jonas = self::join($anna['join'], 'Jonas');
        $annaDevice = self::device($anna['token']);
        $jonasDevice = self::device($jonas['token']);
        $requestId = self::call('POST', '/v1/vault/requests', ['boxes' => [self::box($annaDevice)]], $jonas['token'])['body']['id'];
        self::call('POST', '/v1/vault/envelopes', ['envelopes' => [self::box($jonasDevice)]], $anna['token']);
        self::assertCount(1, self::requests($anna['token']));
        self::assertCount(1, self::envelopes($jonas['token']));

        $past = gmdate('Y-m-d\TH:i:s\Z', time() - 1);
        $pdo = self::pdo();
        $pdo->prepare('UPDATE vault_requests SET expires_at = ? WHERE id = ?')->execute([$past, $requestId]);
        $pdo->prepare('UPDATE vault_envelopes SET expires_at = ? WHERE device_id = ?')->execute([$past, $jonasDevice]);
        self::assertError(self::call('POST', "/v1/vault/requests/$requestId/decline", null, $anna['token']), 404, 'not_found');

        // The changes poll purges, too.
        self::changes($anna['token'], null);
        foreach (['vault_requests WHERE id = ?' => $requestId, 'vault_request_boxes WHERE request_id = ?' => $requestId, 'vault_envelopes WHERE device_id = ?' => $jonasDevice] as $where => $id) {
            $count = $pdo->prepare("SELECT COUNT(*) FROM $where");
            $count->execute([$id]);
            self::assertSame(0, (int) $count->fetchColumn(), $where);
        }
    }

    public function testRemovingAMemberDropsTheirDevices(): void
    {
        $anna = self::createFlat();
        $jonas = self::join($anna['join'], 'Jonas');
        $annaDevice = self::device($anna['token']);
        $jonasDevice = self::device($jonas['token']);
        self::call('POST', '/v1/vault/requests', ['boxes' => [self::box($annaDevice)]], $jonas['token']);
        self::call('POST', '/v1/vault/envelopes', ['envelopes' => [self::box($jonasDevice)]], $anna['token']);
        // Anna's envelope to Jonas, and Jonas's own request, go with his device.
        self::call('POST', '/v1/vault/requests', ['boxes' => [self::box($jonasDevice)]], $anna['token']);

        $cursor = self::changes($anna['token'], null)['cursor'];
        self::assertSame(204, self::call('DELETE', '/v1/members/' . $jonas['state']['me_id'], null, $anna['token'])['status']);
        self::assertContains('vault', self::changes($anna['token'], $cursor)['changed']);
        self::assertSame([], self::call('GET', '/v1/vault/devices', null, $anna['token'])['body']['devices']);
        // Anna's own request stays, without the box for Jonas.
        $requests = self::requests($anna['token']);
        self::assertCount(1, $requests);
        self::assertSame($annaDevice, $requests[0]['device_id']);
        $pdo = self::pdo();
        $count = $pdo->prepare('SELECT COUNT(*) FROM vault_devices WHERE id = ?');
        $count->execute([$jonasDevice]);
        self::assertSame(0, (int) $count->fetchColumn());
        $count = $pdo->prepare('SELECT COUNT(*) FROM vault_envelopes WHERE device_id = ?');
        $count->execute([$jonasDevice]);
        self::assertSame(0, (int) $count->fetchColumn());
    }

    // ------------------------------------------------------------------ backup

    public function testBackupRoundTrip(): void
    {
        [$anna, $a, $b, $c] = self::flatOfThree();
        $token = $anna['token'];
        self::addTodo($token, 'Milk');
        $done = self::addTodo($token, 'Done already');
        self::putTodo($token, $done, ['done' => true]);
        self::addTodo($token, 'Call landlord', true);
        $plan = self::addPlan($token, ['name' => 'Weekly', 'mode' => 'rotation', 'tasks' => [
            ['name' => 'Bathroom', 'interval_days' => 7],
            ['name' => 'Trash', 'small' => true, 'weekday' => 4],
        ]]);
        $bath = self::tasksByName($plan)['Bathroom'];
        self::call('POST', '/v1/cleaning/tasks/' . $bath['id'] . '/done', null, $token, ['If-Match' => (string) $bath['version']]);
        $tally = self::call('POST', '/v1/cleaning/tallies', ['name' => 'Dishwasher', 'period' => 'month', 'rolling' => false], $token)['body'];
        self::call('POST', '/v1/cleaning/tallies/' . $tally['id'] . '/marks', ['member_id' => $b], $token);
        self::addExpense($token, ['title' => 'Groceries', 'amount_cents' => 10000, 'paid_by' => $a]);
        self::addExpense($token, ['title' => 'Wine', 'amount_cents' => 3001, 'paid_by' => $b, 'split_between' => [$b, $c], 'spent_on' => '2026-01-15']);
        self::call('POST', '/v1/settlements', ['from_id' => $c, 'to_id' => $a, 'amount_cents' => 2000], $token);
        self::call('POST', '/v1/fixed-costs', ['title' => 'Rent', 'amount_cents' => 150000, 'paid_by' => $a], $token);
        self::call('POST', '/v1/fixed-costs', ['title' => 'Internet', 'amount_cents' => 6000, 'paid_by' => $b, 'split_equally' => true], $token);
        $rooms = [['member_id' => $a, 'room_m2' => 20], ['member_id' => $b, 'room_m2' => 15.5], ['member_id' => $c, 'room_m2' => 10]];
        self::putSplit($token, ['split' => ['mode' => 'area', 'equal_share_pct' => 40, 'members' => $rooms], 'buffer_cents' => 500], 0);
        // Cleo leaves; her expense and settlement keep her in the backup as a former member.
        self::assertSame(204, self::call('DELETE', '/v1/members/' . $c, null, $token)['status']);
        $before = self::money($token);

        $res = self::call('GET', '/v1/flat/backup', null, $token);
        self::assertMatches('FlatBackup', $res, 200);
        $backup = $res['body'];
        self::assertSame(['flatzhare-backup', 1], [$backup['format'], $backup['version']]);
        self::assertSame([['Anna', false], ['Ben', false], ['Cleo', true]], array_map(
            static fn(array $m): array => [$m['name'], $m['left']],
            $backup['members'],
        ));
        // Open to-dos only, in display order; no histories anywhere.
        self::assertSame(['Call landlord', 'Milk'], array_column($backup['todos'], 'text'));
        self::assertSame([['Bathroom', false, null, 7], ['Trash', true, 4, null]], array_map(
            static fn(array $t): array => [$t['name'], $t['small'], $t['weekday'], $t['interval_days']],
            $backup['cleaning']['plans'][0]['tasks'],
        ));
        self::assertSame([['name' => 'Dishwasher', 'period' => 'month', 'rolling' => false]], $backup['cleaning']['tallies']);
        self::assertStringNotContainsString('marks', (string) $res['raw']);
        self::assertStringNotContainsString('done_at', (string) $res['raw']);
        self::assertCount(2, $backup['money']['expenses']);
        self::assertSame('area', $backup['money']['fixed_split']['split']['mode']);
        self::assertSame(500, $backup['money']['fixed_split']['buffer_cents']);

        // Into a new flat where Ben is already a member (by name) and someone else lives too.
        $ben = self::createFlat('ben', 'Somewhere');
        $dora = self::join($ben['join'], 'Dora');
        self::addTodo($ben['token'], 'Will be replaced');
        $res = self::call('POST', '/v1/flat/backup', $backup, $ben['token']);
        self::assertMatches('BackupRestoreResult', $res, 200);
        self::assertSame([
            'members_added' => 2, 'todos' => 2, 'cleaning_plans' => 1, 'tallies' => 1,
            'expenses' => 2, 'settlements' => 1, 'fixed_costs' => 2,
        ], $res['body']);

        $state = self::call('GET', '/v1/flat', null, $ben['token'])['body'];
        self::assertSame($anna['state']['flat']['name'], $state['flat']['name']);
        $names = array_column($state['members'], 'name');
        sort($names);
        self::assertSame(['Anna', 'Dora', 'ben'], $names, 'Ben is matched by name, Dora stays, Cleo is a former member');
        self::assertSame($dora['state']['me_id'], array_column($state['members'], 'id', 'name')['Dora']);

        $todos = self::todos($ben['token']);
        self::assertSame(['Call landlord', 'Milk'], array_column($todos, 'text'));

        $after = self::money($ben['token']);
        $byName = static function (array $m): array {
            $names = array_column($m['people'], 'name', 'id');
            $out = [];
            foreach (self::balances($m) as $id => $cents) {
                $out[strtolower($names[$id])] = $cents;
            }
            ksort($out);

            return $out;
        };
        $expected = $byName($before);
        $expected['dora'] = 0;
        ksort($expected);
        self::assertSame($expected, $byName($after));
        $days = array_column($after['expenses'], 'spent_on');
        sort($days);
        self::assertSame(['2026-01-15', date('Y-m-d')], $days);
        self::assertSame('area', $after['fixed_split']['split']['mode']);
        self::assertSame(40, $after['fixed_split']['split']['equal_share_pct']);
        self::assertSame(500, $after['fixed_split']['buffer_cents']);
        self::assertSame(['Rent', 'Internet'], array_column($after['fixed_costs'], 'title'));

        $cleaning = self::cleaning($ben['token']);
        self::assertSame(['Weekly'], array_column($cleaning['plans'], 'name'));
        self::assertSame(0, $cleaning['tallies'][0]['count'] ?? 0);

        // The backup of the restored flat is the same, apart from member ids and times.
        $again = self::call('GET', '/v1/flat/backup', null, $ben['token'])['body'];
        self::assertSame(array_column($backup['todos'], 'text'), array_column($again['todos'], 'text'));
        self::assertSame($backup['cleaning'], $again['cleaning']);
        self::assertSame(array_column($backup['money']['expenses'], 'amount_cents'), array_column($again['money']['expenses'], 'amount_cents'));
        self::assertSame(array_column($backup['money']['expenses'], 'created_at'), array_column($again['money']['expenses'], 'created_at'));
    }

    public function testBackupRestoreIsCheckedFirst(): void
    {
        [$anna, $a, $b] = self::flatOfThree();
        $token = $anna['token'];
        self::addTodo($token, 'Keep me');
        $backup = self::call('GET', '/v1/flat/backup', null, $token)['body'];
        $expense = ['title' => 'X', 'amount_cents' => 100, 'paid_by' => $a, 'spent_on' => '2026-01-01', 'shares' => [['member_id' => $a, 'share_cents' => 100]]];

        $bad = [
            'format' => ['format' => 'something-else'] + $backup,
            'version' => ['version' => 99] + $backup,
            'members' => ['members' => [['id' => 'x', 'name' => 'Anna'], ['id' => 'y', 'name' => 'anna ']]] + $backup,
            'todos[0].created_by' => ['todos' => [['text' => 'Hi', 'created_by' => 'nobody']]] + $backup,
            'money.expenses[0].shares' => ['money' => ['expenses' => [['shares' => [['member_id' => $a, 'share_cents' => 99]]] + $expense]]] + $backup,
            'money.expenses[0].paid_by' => ['money' => ['expenses' => [['paid_by' => 'ghost'] + $expense]]] + $backup,
            'cleaning.plans[0].tasks' => ['cleaning' => ['plans' => [['name' => 'P', 'mode' => 'pool', 'tasks' => []]]]] + $backup,
            'money.settlements[0].to_id' => ['money' => ['settlements' => [['from_id' => $a, 'to_id' => $a, 'amount_cents' => 5]]]] + $backup,
        ];
        foreach ($bad as $field => $body) {
            $res = self::call('POST', '/v1/flat/backup', $body, $token);
            self::assertError($res, 422, 'validation_failed');
            self::assertStringStartsWith($field, (string) $res['body']['error']['field'], "field for $field");
        }
        // Nothing changed.
        $todos = self::todos($token);
        self::assertSame(['Keep me'], array_column($todos, 'text'));
        self::assertError(self::call('GET', '/v1/flat/backup'), 401, 'unauthorized');
    }
}
