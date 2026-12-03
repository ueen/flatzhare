# ADR 0002: Cleaning rotation fairness

- **Status:** accepted (2026-12-03)
- **Refines:** brief §5 (load score = effort ÷ days present)

## Context

A rotation plan hands each due task to one person. Over time, everyone who lives in the flat should do an equal share of the effort. Someone who is away (holiday, trip home) should neither build up debt nor earn credit. When they come back, they should not get a backlog dumped on them.

The owner decided that **nobody sees scores or credits** in the normal view. Tasks are assumed to be about the same amount of work. The only knob is a **small task** flag in the plan editor (e.g. taking out the trash): a normal task weighs 3, a small one 1, so a small task counts a third. The weights drive the assignment and nothing else.

The brief proposed a load score of *effort done ÷ days present*. A ratio behaves badly early on, when a member has just joined and has few days, and also after long absences.

## Decision

All rules live in pure functions in `api/index.php`. The app never computes assignments.

**Balance per member** (`cleaning_balances`). It is built from every "done" that has not been undone:

- the person who did the task gets **+weight**;
- the weight is split equally among everyone who was **home that day**, the doer included, and each of them gets **−weight ÷ n**.

So the balances always sum to 0. Above 0 means a member did more than their share of the days they were home. Days away don't count either way, because an away member is not in `present_ids`.

**Who gets a task** (`pick_assignee`). When a rotation task needs an assignee, the candidates are the members who are still in the flat and home on its due date. The task goes to the candidate with the lowest key:

1. balance **plus** the weight of the tasks they already hold (so one person doesn't get three tasks at once);
2. then whoever did *this* task longest ago (never comes first);
3. then a stable pseudo-random order (`crc32(taskId ‖ memberId)`).

`reassign_rotation` runs after every change. It keeps assignments that are still valid and re-picks only the open ones, in due order.

**Overdue:** the task stays with its assignee and shows a red badge. Anyone can do it, or take it over. Ticking someone else's task asks "Did you do it?" (yes, or pick who did, with the assignee highlighted). "Take over" asks "Who does it?", which also covers handing it to someone else. The effort counts for **whoever did it**. A take-over is logged in the audit log.

**Schedule** (`Schedule`, `first_due_on`, `next_due_on`). A task has a weekday, an interval of N days, or both:

- *interval only:* due N days after it was last done;
- *weekday only:* every week on that weekday;
- *both:* on a fixed grid that starts on the first such weekday and repeats every N days (every 2 weeks on Monday, or every 10 days starting on a Monday). Doing it late doesn't shift the grid; the next due date is the first grid date after both the due date and the day it was done.

**Pool plans** have no assignment. A round ends when every task is done, and each task also becomes due again on its own when its interval runs out. Completions in pool plans feed the same balance. That balance is not shown yet; it is meant as a gentle nudge later.

**Undo** marks the completion as undone (`undone_at`). It never deletes it, and the balance then simply ignores it.

## Consequences

- The rules are easy to explain: "the next task goes to whoever has done the least for the time they were home".
- New members start at 0 and get tasks at the normal rate. Nobody gets a backlog when they come back or join.
- `UnitTest::testRotationSimulationIsFair` runs the same rules for 4 people and 5 tasks (one small, a mix of weekday and interval schedules) over 8 weeks, with one person away for 2 weeks. Every balance ends within ±3 effort points of 0. The person who was away did less in total, and the others are within 4 points of each other.
- The balance is recomputed from all completions on each change. That is fine for a flat (a few hundred rows a year). If it ever matters, it can be cached per member.
