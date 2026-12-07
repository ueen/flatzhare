<?php

declare(strict_types=1);

namespace Flatzhare\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use Flatzhare\Schedule;

use function Flatzhare\add_days;
use function Flatzhare\away_expired;
use function Flatzhare\cleaning_balances;
use function Flatzhare\code_hash;
use function Flatzhare\code_open;
use function Flatzhare\code_seal;
use function Flatzhare\equal_split;
use function Flatzhare\first_due_on;
use function Flatzhare\fixed_cost_plan;
use function Flatzhare\new_code;
use function Flatzhare\new_token;
use function Flatzhare\next_due_on;
use function Flatzhare\monthly_cents;
use function Flatzhare\normalize_code;
use function Flatzhare\pick_assignee;
use function Flatzhare\settle_up;
use function Flatzhare\split_shares;
use function Flatzhare\tally_period;
use function Flatzhare\task_state;
use function Flatzhare\todo_sort_ms;
use function Flatzhare\ms_iso;
use function Flatzhare\ulid;
use function Flatzhare\weighted_split;
use function Flatzhare\grid_start;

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

    public function testCodeHashAndSeal(): void
    {
        $key = str_repeat("\x01", 32);
        $other = str_repeat("\x02", 32);
        $code = 'tulip-otter-maple-crane';

        self::assertSame(code_hash($code, $key), code_hash($code, $key));
        self::assertMatchesRegularExpression('/^[0-9a-f]{64}$/', code_hash($code, $key));
        self::assertNotSame(code_hash($code, $key), code_hash($code, $other));
        self::assertNotSame(code_hash($code, $key), hash('sha256', $code));

        $sealed = code_seal($code, $key);
        self::assertStringNotContainsString('tulip', $sealed);
        self::assertNotSame($sealed, code_seal($code, $key));
        self::assertSame($code, code_open($sealed, $key));
        self::assertNull(code_open($sealed, $other));
        self::assertNull(code_open('not base64!', $key));
    }

    public function testUlidAndToken(): void
    {
        self::assertMatchesRegularExpression('/^[0-9A-HJKMNP-TV-Z]{26}$/', ulid());
        self::assertNotSame(ulid(), ulid());
        // Ids made one after the other sort in that order, also within one millisecond.
        $ids = array_map(static fn(): string => ulid(), range(1, 2000));
        $sorted = $ids;
        sort($sorted, SORT_STRING);
        self::assertSame($ids, $sorted);
        self::assertCount(2000, array_unique($ids));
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

    public function testWeightedSplit(): void
    {
        self::assertSame(['a' => 34, 'b' => 33, 'c' => 33], weighted_split(100, ['c' => 1, 'a' => 1, 'b' => 1]));
        // 75.75 / 25.25: the leftover cent goes to the larger remainder.
        self::assertSame(['a' => 76, 'b' => 25], weighted_split(101, ['b' => 1, 'a' => 3]));
        // Equal remainders: the smaller id gets it.
        self::assertSame(['a' => 2, 'b' => 1], weighted_split(3, ['b' => 1, 'a' => 1]));
        // All zero: equal.
        self::assertSame(['a' => 500, 'b' => 500], weighted_split(1000, ['a' => 0, 'b' => 0]));
        self::assertSame(['a' => 0, 'b' => 1000], weighted_split(1000, ['a' => 0, 'b' => 7]));
        // The largest amount by the largest weights stays exact.
        $shares = weighted_split(100_000_000, ['a' => 9_999_000, 'b' => 1, 'c' => 7_777_777]);
        self::assertSame(100_000_000, array_sum($shares));
    }

    public function testSplitSharesByRoomSize(): void
    {
        $split = ['mode' => 'area', 'equal_share_pct' => 50, 'total_area_m2' => null, 'members' => [
            ['member_id' => 'a', 'room_m2' => 20.0],
            ['member_id' => 'b', 'room_m2' => 15],
            ['member_id' => 'c', 'room_m2' => 10.0],
        ]];
        // 1500.00: 750.00 equally (250.00 each), 750.00 as 20:15:10.
        self::assertSame(['a' => 58333, 'b' => 50000, 'c' => 41667], split_shares(150000, $split, ['a', 'b', 'c']));
        // All by size.
        $split['equal_share_pct'] = 0;
        self::assertSame(['a' => 66667, 'b' => 50000, 'c' => 33333], split_shares(150000, $split, ['a', 'b', 'c']));
        // Cleo left: Anna and Ben share it all; a new member not in the split pays nothing.
        self::assertSame(['a' => 85714, 'b' => 64286], split_shares(150000, $split, ['a', 'b', 'd']));
        // Nobody listed is left: equal between whoever is.
        self::assertSame(['d' => 75000, 'e' => 75000], split_shares(150000, $split, ['d', 'e']));
    }

    public function testSplitSharesByTotalArea(): void
    {
        // An 80 m² flat with rooms of 45 m²: 35/80 of the rent is common space, shared equally
        // (218.75 each), the rest (843.75) as 20:15:10. The percentage is then ignored.
        $split = ['mode' => 'area', 'equal_share_pct' => 0, 'total_area_m2' => 80.0, 'members' => [
            ['member_id' => 'a', 'room_m2' => 20.0],
            ['member_id' => 'b', 'room_m2' => 15],
            ['member_id' => 'c', 'room_m2' => 10.0],
        ]];
        self::assertSame(['a' => 59375, 'b' => 50000, 'c' => 40625], split_shares(150000, $split, ['a', 'b', 'c']));
        // Cleo left: her room is still not common space; it goes by room size.
        self::assertSame(['a' => 81027, 'b' => 68973], split_shares(150000, $split, ['a', 'b']));
        // No common space at all: by room size only.
        $split['total_area_m2'] = 45.0;
        self::assertSame(['a' => 66667, 'b' => 50000, 'c' => 33333], split_shares(150000, $split, ['a', 'b', 'c']));
    }

    public function testSplitSharesSetByHand(): void
    {
        $split = ['mode' => 'area', 'equal_share_pct' => 50, 'members' => [
            ['member_id' => 'a', 'room_m2' => 20, 'amount_cents' => 70000],
            ['member_id' => 'b', 'room_m2' => 15],
            ['member_id' => 'c', 'room_m2' => 10],
        ]];
        // Anna pays 700.00; of the 800.00 left, 400.00 equally and 400.00 as 15 : 10.
        self::assertSame(['a' => 70000, 'b' => 44000, 'c' => 36000], split_shares(150000, $split, ['a', 'b', 'c']));
        // 40 % of the whole amount; of the 900.00 left, 450.00 equally and 450.00 as 15 : 10.
        unset($split['members'][0]['amount_cents']);
        $split['members'][0]['percent'] = 40;
        self::assertSame(['a' => 60000, 'b' => 49500, 'c' => 40500], split_shares(150000, $split, ['a', 'b', 'c']));
        // Everyone set by hand, and it adds up.
        $all = ['mode' => 'area', 'equal_share_pct' => 50, 'members' => [
            ['member_id' => 'a', 'amount_cents' => 90000], ['member_id' => 'b', 'percent' => 40],
        ]];
        self::assertSame(['a' => 90000, 'b' => 60000], split_shares(150000, $all, ['a', 'b']));
        // Ben left: Anna, the only one listed who is still here, pays it all.
        self::assertSame(['a' => 150000], split_shares(150000, $all, ['a', 'c']));
        // The costs went down below the amount set by hand: in proportion.
        self::assertSame(['a' => 50000], split_shares(50000, $all, ['a']));
    }

    public function testSplitSharesByPercentAndIncome(): void
    {
        $percent = ['mode' => 'percent', 'equal_share_pct' => 50, 'members' => [
            ['member_id' => 'a', 'percent' => 33.33], ['member_id' => 'b', 'percent' => 33.33], ['member_id' => 'c', 'percent' => 33.34],
        ]];
        self::assertSame(['a' => 3333, 'b' => 3333, 'c' => 3334], split_shares(10000, $percent, ['a', 'b', 'c']));
        $income = ['mode' => 'income', 'equal_share_pct' => 50, 'members' => [
            ['member_id' => 'a', 'net_income_cents' => 300000], ['member_id' => 'b', 'net_income_cents' => 100000],
            ['member_id' => 'c', 'net_income_cents' => 0],
        ]];
        self::assertSame(['a' => 750, 'b' => 250, 'c' => 0], split_shares(1000, $income, ['a', 'b', 'c']));
        // Equal (or no split): everyone.
        self::assertSame(['a' => 334, 'b' => 333, 'c' => 333], split_shares(1000, null, ['a', 'b', 'c']));
    }

    public function testMonthlyCents(): void
    {
        self::assertSame(150000, monthly_cents(150000, 1));
        self::assertSame(3333, monthly_cents(10000, 3));
        self::assertSame(10000, monthly_cents(120000, 12));
        self::assertSame(8, monthly_cents(100, 12));
        self::assertSame(1, monthly_cents(2, 3));
    }

    public function testFixedCostPlan(): void
    {
        $costs = [
            ['id' => 'r1', 'amount_cents' => 150000, 'interval_months' => 1, 'paid_by' => 'a', 'split_equally' => 0],
            ['id' => 'r2', 'amount_cents' => 6000, 'interval_months' => 1, 'paid_by' => 'b', 'split_equally' => 1],
            ['id' => 'r3', 'amount_cents' => 120000, 'interval_months' => 12, 'paid_by' => 'a', 'split_equally' => 0],
        ];
        $split = ['mode' => 'area', 'equal_share_pct' => 50, 'members' => [
            ['member_id' => 'a', 'room_m2' => 20], ['member_id' => 'b', 'room_m2' => 15], ['member_id' => 'c', 'room_m2' => 10],
        ]];
        $plan = fixed_cost_plan($costs, $split, 1000, ['a', 'b', 'c']);
        // Internet is split equally; rent and heating (100.00 a month) together by room size:
        // 1600.00 → 622.22 / 533.34 / 444.44, spread over both costs.
        self::assertSame(['a' => 2000, 'b' => 2000, 'c' => 2000], $plan['shares']['r2']);
        self::assertSame(['a' => 58333, 'b' => 50001, 'c' => 41666], $plan['shares']['r1']);
        self::assertSame(['a' => 3889, 'b' => 3333, 'c' => 2778], $plan['shares']['r3']);
        // Everyone pays their share plus the 10.00 buffer, to whoever pays the costs.
        self::assertSame([
            ['member_id' => 'a', 'total_cents' => 65222, 'buffer_cents' => 1000, 'pay_to' => [['member_id' => 'b', 'amount_cents' => 2031]]],
            ['member_id' => 'b', 'total_cents' => 56334, 'buffer_cents' => 1000, 'pay_to' => [['member_id' => 'a', 'amount_cents' => 54298]]],
            ['member_id' => 'c', 'total_cents' => 47444, 'buffer_cents' => 1000, 'pay_to' => [
                ['member_id' => 'a', 'amount_cents' => 45401], ['member_id' => 'b', 'amount_cents' => 2043],
            ]],
        ], $plan['totals']);

        // Random plans: every cost adds up to its monthly amount, everyone to their quota.
        mt_srand(7);
        for ($run = 0; $run < 200; ++$run) {
            $people = array_map(static fn(int $i): string => "m$i", range(1, mt_rand(1, 6)));
            $costs = [];
            for ($i = 0, $n = mt_rand(1, 6); $i < $n; ++$i) {
                $costs[] = [
                    'id' => "c$i", 'amount_cents' => mt_rand(1, 300_000), 'interval_months' => [1, 3, 12][mt_rand(0, 2)],
                    'paid_by' => $people[mt_rand(0, count($people) - 1)], 'split_equally' => mt_rand(0, 3) === 0 ? 1 : 0,
                ];
            }
            $split = ['mode' => 'income', 'members' => array_map(
                static fn(string $id): array => ['member_id' => $id, 'net_income_cents' => mt_rand(0, 500_000)],
                $people,
            )];
            $plan = fixed_cost_plan($costs, $split, 0, $people);
            $pool = 0;
            foreach ($costs as $c) {
                $monthly = monthly_cents($c['amount_cents'], $c['interval_months']);
                self::assertSame($monthly, array_sum($plan['shares'][$c['id']]));
                self::assertSame([], array_filter($plan['shares'][$c['id']], static fn(int $v): bool => $v < 0));
                $pool += $c['split_equally'] === 1 ? 0 : $monthly;
            }
            $quota = split_shares($pool, $split, $people);
            foreach ($people as $m) {
                $mine = 0;
                foreach ($costs as $c) {
                    $mine += $c['split_equally'] === 1 ? 0 : $plan['shares'][$c['id']][$m];
                }
                self::assertSame($quota[$m], $mine);
            }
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

    // ------------------------------------------------------------------ cleaning

    public function testIntervalSchedule(): void
    {
        $s = new Schedule(null, 7, '2026-12-01');
        self::assertSame('2026-12-03', first_due_on($s, '2026-12-03'));
        // Counted from the day it was done, early or late.
        self::assertSame('2026-12-09', next_due_on($s, '2026-12-02', '2026-12-05'));
        self::assertSame('2026-12-17', next_due_on($s, '2026-12-10', '2026-12-05'));
    }

    public function testWeekdaySchedule(): void
    {
        // Thursdays (2026-11-30 is a Monday), weekly when no interval is set.
        $s = new Schedule(4, null, '2026-11-30');
        self::assertSame('2026-12-03', grid_start($s));
        self::assertSame('2026-12-03', first_due_on($s, '2026-11-30'));
        self::assertSame('2026-12-03', first_due_on($s, '2026-12-03'));
        self::assertSame('2026-12-10', first_due_on($s, '2026-12-04'));
        // Done early (Tuesday) counts for that Thursday; done on Thursday → the next one.
        self::assertSame('2026-12-10', next_due_on($s, '2026-12-01', '2026-12-03'));
        self::assertSame('2026-12-10', next_due_on($s, '2026-12-03', '2026-12-03'));
        // Done late (Friday for Thursday) → the next Thursday, not the missed one.
        self::assertSame('2026-12-10', next_due_on($s, '2026-12-04', '2026-12-03'));
        // An anchor on the weekday itself starts there.
        self::assertSame('2026-12-03', grid_start(new Schedule(4, null, '2026-12-03')));
    }

    public function testWeekdayAndInterval(): void
    {
        // Start on a Sunday, then every 14 days (anchored mid-week).
        $s = new Schedule(7, 14, '2026-12-02');
        self::assertSame('2026-12-06', first_due_on($s, '2026-12-02'));
        self::assertSame('2026-12-20', next_due_on($s, '2026-12-06', '2026-12-06'));
        self::assertSame('2026-12-20', first_due_on($s, '2026-12-07'));
        // Over a year boundary.
        self::assertSame('2027-01-03', first_due_on($s, '2026-12-21'));
        // Every 3 days from a Monday: the grid drifts off the weekday, as asked.
        $t = new Schedule(1, 3, '2026-11-30');
        self::assertSame('2026-12-03', next_due_on($t, '2026-11-30', '2026-11-30'));
        self::assertSame('2026-12-06', next_due_on($t, '2026-12-05', '2026-12-03'));
        self::assertTrue($s->sameRule(new Schedule(7, 14, '2027-01-01')));
        self::assertFalse($s->sameRule(new Schedule(7, null, '2026-12-02')));
    }

    public function testTaskState(): void
    {
        self::assertSame('upcoming', task_state('rotation', 0, null, '2026-11-26', '2026-12-05', '2026-12-03'));
        self::assertSame('due', task_state('rotation', 0, null, null, '2026-12-03', '2026-12-03'));
        self::assertSame('overdue', task_state('rotation', 0, null, '2026-11-20', '2026-12-01', '2026-12-03'));
        // Done today: stays ticked until tomorrow, in both modes.
        self::assertSame('done', task_state('rotation', 0, null, '2026-12-03', '2026-12-10', '2026-12-03'));
        self::assertSame('done', task_state('pool', 3, 2, '2026-12-03', '2026-12-10', '2026-12-03'));
        self::assertSame('done', task_state('pool', 2, 2, '2026-12-01', '2026-12-10', '2026-12-03'));
        // Done in this round, but its own interval ran out: due again.
        self::assertSame('due', task_state('pool', 2, 2, '2026-11-26', '2026-12-03', '2026-12-03'));
        self::assertSame('upcoming', task_state('pool', 3, 2, '2026-12-01', '2026-12-10', '2026-12-03'));
    }

    public function testBalancesShareEffortAmongThoseAtHome(): void
    {
        $b = cleaning_balances([
            ['member_id' => 'a', 'weight' => 3, 'present_ids' => ['a', 'b', 'c']],
            // c was away: only a and b share this one.
            ['member_id' => 'b', 'weight' => 2, 'present_ids' => ['a', 'b']],
        ]);
        self::assertEqualsWithDelta(['a' => 1.0, 'b' => 0.0, 'c' => -1.0], $b, 1e-9);
        self::assertEqualsWithDelta(0.0, array_sum($b), 1e-9);
    }

    public function testPickAssignee(): void
    {
        self::assertSame('c', pick_assignee(['a', 'b', 'c'], ['a' => 1.0, 'b' => 0.0, 'c' => -1.0], [], [], 't'));
        // Already has a task waiting → counts as done.
        self::assertSame('b', pick_assignee(['a', 'b', 'c'], ['a' => 1.0, 'b' => 0.0, 'c' => -1.0], ['c' => 2.0], [], 't'));
        // Tie → who did this task longest ago (never first).
        self::assertSame('a', pick_assignee(['a', 'b'], [], [], ['b' => '2026-11-01'], 't'));
        self::assertSame('b', pick_assignee(['a', 'b'], [], [], ['a' => '2026-11-20', 'b' => '2026-11-01'], 't'));
        self::assertNull(pick_assignee([], [], [], [], 't'));
    }

    public function testTallyPeriods(): void
    {
        self::assertSame(['2026-11-30', '2026-12-06'], tally_period('week', '2026-12-03'));
        self::assertSame(['2026-11-30', '2026-12-06'], tally_period('week', '2026-12-06'));
        self::assertSame(['2026-12-01', '2026-12-31'], tally_period('month', '2026-12-03'));
        self::assertSame(['2028-02-01', '2028-02-29'], tally_period('month', '2028-02-10'));
    }

    /**
     * 4 people, 5 tasks (one small, a mix of intervals and weekdays), 8 weeks; D is away for days 14–27. Runs the same
     * rules as the API: assign ahead to whoever is home on the due date, done on the due date.
     */
    public function testRotationSimulationIsFair(): void
    {
        $members = ['A', 'B', 'C', 'D'];
        $home = static fn(string $m, int $day): bool => $m !== 'D' || $day < 14 || $day > 27;
        $start = '2026-01-05';
        $tasks = [];
        foreach ([['bath', 3, null, 7], ['kitchen', 3, 1, null], ['trash', 1, 4, 3], ['vacuum', 3, null, 7], ['floors', 3, 6, 14]] as [$id, $w, $wd, $n]) {
            $s = new Schedule($wd, $n, $start);
            $tasks[$id] = ['w' => $w, 's' => $s, 'due' => first_due_on($s, $start), 'who' => null];
        }
        $completions = [];
        /** @var array<string, array<string, string>> $lastDone task => member => last day done */
        $lastDone = [];
        $doneBy = array_fill_keys($members, 0);
        $dayOf = static fn(string $date): int => (int) ((strtotime($date . ' UTC') - strtotime($start . ' UTC')) / 86400);

        $assign = static function (int $today) use (&$tasks, &$completions, &$lastDone, $members, $home, $dayOf): void {
            uasort($tasks, static fn(array $x, array $y): int => $x['due'] <=> $y['due']);
            $pending = [];
            foreach ($tasks as $t) {
                if ($t['who'] !== null && $home($t['who'], max($today, $dayOf($t['due'])))) {
                    $pending[$t['who']] = ($pending[$t['who']] ?? 0.0) + $t['w'];
                }
            }
            $balances = cleaning_balances($completions);
            foreach ($tasks as $id => $t) {
                $on = max($today, $dayOf($t['due']));
                if ($t['who'] !== null && $home($t['who'], $on)) {
                    continue;
                }
                $candidates = array_values(array_filter($members, static fn(string $m): bool => $home($m, $on)));
                $pick = pick_assignee($candidates, $balances, $pending, $lastDone[$id] ?? [], $id);
                self::assertNotNull($pick);
                $tasks[$id]['who'] = $pick;
                $pending[$pick] = ($pending[$pick] ?? 0.0) + $t['w'];
            }
        };

        for ($day = 0; $day < 56; $day++) {
            $date = add_days($start, $day);
            $assign($day);
            foreach ($tasks as $id => $t) {
                if ($t['due'] > $date) {
                    continue;
                }
                $who = (string) $t['who'];
                self::assertTrue($home($who, $day), "$who got $id on day $day while away");
                $completions[] = [
                    'member_id' => $who,
                    'weight' => $t['w'],
                    'present_ids' => array_values(array_filter($members, static fn(string $m): bool => $home($m, $day))),
                ];
                $doneBy[$who] += $t['w'];
                $lastDone[$id][$who] = $date;
                $tasks[$id]['due'] = next_due_on($t['s'], $date, $t['due']);
                $tasks[$id]['who'] = null;
                $assign($day);
            }
        }

        // Everyone's balance (effort done minus fair share of days at home) ends close to 0.
        foreach (cleaning_balances($completions) as $m => $balance) {
            self::assertLessThanOrEqual(3.0, abs($balance), "$m is off by $balance");
        }
        // D did less in total (two weeks away), the others about the same.
        self::assertLessThan(min($doneBy['A'], $doneBy['B'], $doneBy['C']), $doneBy['D']);
        self::assertLessThanOrEqual(4, max($doneBy['A'], $doneBy['B'], $doneBy['C']) - min($doneBy['A'], $doneBy['B'], $doneBy['C']));
    }

    public function testTodoSortTimeBumpsWeekly(): void
    {
        $created = '2026-11-01T12:00:00Z';
        $ms = static fn(string $iso): int => (int) (new \DateTimeImmutable($iso))->format('Uv');
        $at = static fn(string $now): int => todo_sort_ms(['created_at' => $created, 'sort_at' => null], $ms($now));
        self::assertSame($ms($created), $at('2026-11-08T11:59:59Z'));
        self::assertSame($ms('2026-11-08T12:00:00Z'), $at('2026-11-08T12:00:00Z'));
        self::assertSame($ms('2026-11-29T12:00:00Z'), $at('2026-12-03T09:00:00Z'));
        // Moved by hand: fixed, whatever the time.
        $moved = ['created_at' => $created, 'sort_at' => '2026-11-02T00:00:00.500Z'];
        self::assertSame($ms('2026-11-02T00:00:00.500Z'), todo_sort_ms($moved, $ms('2026-12-30T00:00:00Z')));
        self::assertSame('2026-11-02T00:00:00.500Z', ms_iso($ms('2026-11-02T00:00:00.500Z')));
    }
}
