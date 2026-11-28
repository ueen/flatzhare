<?php

declare(strict_types=1);

namespace Flatzhare\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;

use function Flatzhare\away_expired;
use function Flatzhare\equal_split;
use function Flatzhare\new_code;
use function Flatzhare\new_token;
use function Flatzhare\next_period;
use function Flatzhare\normalize_code;
use function Flatzhare\period_keys;
use function Flatzhare\settle_up;
use function Flatzhare\ulid;

use const Flatzhare\WORDS;

final class UnitTest extends TestCase
{
    public function testWordListIsFrozen(): void
    {
        self::assertCount(1295, WORDS);
        self::assertCount(1295, array_unique(WORDS));
        foreach (WORDS as $word) {
            self::assertMatchesRegularExpression('/^[a-z]{3,5}$/', $word);
        }
        // Changing the list breaks every existing flat code. Never update this hash.
        self::assertSame(
            'd2ee5adec14a5e9a63ab145e169bbb052091c4d8b5fae9d36a55099f76cf3072',
            hash('sha256', implode("\n", WORDS)),
        );
    }

    public function testNewCodeIsFourKnownWords(): void
    {
        for ($i = 0; $i < 200; $i++) {
            $code = new_code();
            self::assertMatchesRegularExpression('/^[a-z]+(-[a-z]+){3}$/', $code);
            self::assertSame($code, normalize_code($code));
        }
    }

    /** @return iterable<string, array{string, string|null}> */
    public static function codes(): iterable
    {
        yield 'canonical' => ['acid-zoom-yoyo-acid', 'acid-zoom-yoyo-acid'];
        yield 'upper + spaces' => ['  ACID Zoom  yoyo ACID ', 'acid-zoom-yoyo-acid'];
        yield 'dots and commas' => ['acid.zoom,yoyo;acid', 'acid-zoom-yoyo-acid'];
        yield 'three words' => ['acid-zoom-yoyo', null];
        yield 'five words' => ['acid-zoom-yoyo-acid-zoom', null];
        yield 'unknown word' => ['acid-zoom-yoyo-flatzhare', null];
        yield 'yo-yo splits' => ['acid-zoom-yo-yo', null];
        yield 'empty' => ['', null];
    }

    #[DataProvider('codes')]
    public function testNormalizeCode(string $input, ?string $expected): void
    {
        self::assertSame($expected, normalize_code($input));
    }

    public function testUlidAndToken(): void
    {
        self::assertMatchesRegularExpression('/^[0-9A-HJKMNP-TV-Z]{26}$/', ulid());
        self::assertNotSame(ulid(), ulid());
        self::assertMatchesRegularExpression('/^[A-Za-z0-9_-]{43}$/', new_token());
    }

    public function testAwayEndsAfterUntilDay(): void
    {
        self::assertFalse(away_expired(null, '2026-11-27'));
        self::assertFalse(away_expired('2026-11-27', '2026-11-27'));
        self::assertTrue(away_expired('2026-11-26', '2026-11-27'));
    }

    public function testEqualSplit(): void
    {
        self::assertSame(['a' => 334, 'b' => 333, 'c' => 333], equal_split(1000, ['c', 'a', 'b']));
        self::assertSame(['a' => 1, 'b' => 0], equal_split(1, ['b', 'a']));
        self::assertSame(['x' => 500], equal_split(500, ['x', 'x']));
        self::assertSame([], equal_split(500, []));
        for ($n = 1; $n <= 7; ++$n) {
            $ids = array_map(static fn(int $i): string => "m$i", range(1, $n));
            $shares = equal_split(100_003, $ids);
            self::assertSame(100_003, array_sum($shares));
            self::assertCount($n, $shares);
            $sorted = array_values($shares);
            sort($sorted);
            self::assertLessThanOrEqual(1, $sorted[$n - 1] - $sorted[0]);
        }
    }

    public function testSettleUp(): void
    {
        self::assertSame([], settle_up(['a' => 0, 'b' => 0]));
        self::assertSame(
            [['from_id' => 'b', 'to_id' => 'a', 'amount_cents' => 500]],
            settle_up(['a' => 500, 'b' => -500]),
        );
        // Largest debtor pays largest creditor first; ties go to the smaller id.
        self::assertSame([
            ['from_id' => 'c', 'to_id' => 'a', 'amount_cents' => 700],
            ['from_id' => 'b', 'to_id' => 'a', 'amount_cents' => 300],
            ['from_id' => 'b', 'to_id' => 'd', 'amount_cents' => 100],
            ['from_id' => 'e', 'to_id' => 'd', 'amount_cents' => 100],
        ], settle_up(['a' => 1000, 'b' => -400, 'c' => -700, 'd' => 200, 'e' => -100]));

        // Random flats: everyone ends at zero with at most n-1 transfers.
        mt_srand(42);
        for ($run = 0; $run < 200; ++$run) {
            $n = mt_rand(2, 8);
            $balances = [];
            $sum = 0;
            for ($i = 1; $i < $n; ++$i) {
                $balances["m$i"] = mt_rand(-50_000, 50_000);
                $sum += $balances["m$i"];
            }
            $balances["m$n"] = -$sum;
            $transfers = settle_up($balances);
            self::assertLessThanOrEqual($n - 1, count($transfers));
            foreach ($transfers as $t) {
                self::assertGreaterThan(0, $t['amount_cents']);
                $balances[$t['from_id']] += $t['amount_cents'];
                $balances[$t['to_id']] -= $t['amount_cents'];
            }
            self::assertSame(array_fill_keys(array_keys($balances), 0), $balances);
        }
    }

    public function testPeriodKeys(): void
    {
        self::assertSame(['2026-01', '2026-02', '2026-03'], period_keys('2026-01', 1, '2026-03'));
        self::assertSame(['2025-11', '2026-02'], period_keys('2025-11', 3, '2026-04'));
        self::assertSame(['2024-06', '2025-06', '2026-06'], period_keys('2024-06', 12, '2026-11'));
        self::assertSame([], period_keys('2026-12', 1, '2026-11'));
        self::assertSame(['2026-11'], period_keys('2026-11', 1, '2026-11'));
        // Only the latest periods are back-filled.
        $keys = period_keys('2020-01', 1, '2026-11', 24);
        self::assertCount(24, $keys);
        self::assertSame('2024-12', $keys[0]);
        self::assertSame('2026-11', $keys[23]);
    }

    public function testNextPeriod(): void
    {
        self::assertSame('2026-12', next_period('2026-01', 1, '2026-11'));
        self::assertSame('2027-01', next_period('2025-10', 3, '2026-11'));
        self::assertSame('2027-06', next_period('2024-06', 12, '2026-11'));
        self::assertSame('2027-03', next_period('2027-03', 1, '2026-11'));
        self::assertSame('2027-01', next_period('2026-12', 1, '2026-12'));
    }
}
