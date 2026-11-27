<?php

declare(strict_types=1);

namespace Flatzhare\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;

use function Flatzhare\away_expired;
use function Flatzhare\new_code;
use function Flatzhare\new_token;
use function Flatzhare\normalize_code;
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
}
