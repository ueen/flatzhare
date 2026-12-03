# Splitting fixed costs

How flats commonly share rent and other fixed costs, and how Flatzhare does it.
One-off expenses (shopping, toilet paper, a new pan) are always split equally between
the people picked in the expense sheet. Only **fixed costs** have the options below.

## Common practices

### 1. Per head (equal)
Everyone pays the same. This is the most common choice when the rooms are about the same size,
and the usual choice for utilities and internet, which depend on people more than on floor area.

*Pros:* simple and easy to check. *Cons:* feels unfair when one room is twice the size of another.

### 2. By room size, with the common areas shared equally (the "Flächenformel")
This is the classic German WG formula. Each person pays for their own room plus an equal part of the
shared rooms (kitchen, bathroom, hall, living room):

```
share = rent × (own room + common area ÷ people) ÷ total living area
```

Example: an 80 m² flat with rooms of 20, 15 and 10 m² has 35 m² of common area. Anna pays for
20 + 35/3 ≈ 31.7 m², so 31.7/80 ≈ 40 % of the rent.

This is the same as splitting **common area ÷ total area** of the rent equally and the rest by
room size. In the example that is 35/80 ≈ 44 % equally, then 56 % by 20 : 15 : 10.

### 3. By room size only
Each person pays rent × own room ÷ sum of rooms. The common areas are effectively paid in proportion
to room size too. This is less common, because the person with the small room subsidises
nobody and uses the kitchen just as much.

### 4. Adjusted for the room itself
Flats often add or subtract for features: a balcony, an own bathroom, a walk-through room, a dark
north room, a sloped ceiling. In practice people rarely agree on a factor; they look at what the
formula gives and then agree on a number for that one room ("you pay 650 because of the balcony").

### 5. Hybrid: rent by room, utilities per head
Base rent goes by one of the room formulas, while utilities, heating and internet are shared per head.
In Flatzhare this means the flat's split is *By room size*, and "Utilities" and "Internet" have the
*Split equally* switch on.

### 6. Agreed percentages
The flat simply agrees on numbers, for example after a negotiation, or when one person also uses
a room as an office.

### 7. By income
This is more common among couples and close friends than in classic WGs. Everyone pays in
proportion to their net income, so someone who earns twice as much pays twice as much. It needs
everyone to share their income, which not everyone wants.

> Rules on subletting differ by country. In some places a main tenant may not charge flatmates
> more than their fair part of the rent. Flatzhare only does the maths.

## What Flatzhare does

Fixed costs are kept apart from the balances: they are **not booked** as expenses and never show up in
settle-up. The fixed costs screen shows what each person pays per month and to whom, and that's it.
One-off expenses (shopping, toilet paper) stay in the balances and are always split equally.

- **One split for the whole flat.** A header on the fixed costs screen sets how the flat divides its
  fixed costs: one of four **split modes**, plus an optional **buffer**. Every cost uses it.
- **Split equally (per cost).** A switch on a cost (for utilities or internet) takes it out of the
  flat's split: everyone pays the same part of it.
- **The pool.** All active costs without that switch are turned into a monthly amount (quarterly ÷ 3,
  yearly ÷ 12, rounded to the cent) and added up. The flat's split divides that sum. Each person's
  part is then spread over the pool's costs one at a time, so it's clear whom they pay.
- **Paused costs** count for nobody.

| Mode | Entered per person | How the pool is split |
|---|---|---|
| Equally | nothing | equal parts among everyone in the flat |
| By room size | room in m² (one decimal); or a share set by hand, as % of the pool (two decimals) or as an amount | hand-set shares first; of what's left, the common space is split equally among the others, the rest by m² |
| By percent | share in % (two decimals), must total 100 | by the percentages |
| By income | net income per month | proportional to income; 0 is allowed and pays nothing |

- **Common space (room size mode)** is given one of two ways:
  - *As a percent* (default 50 %): that part of the pool is shared equally.
  - *From flat size*: enter the whole flat in m² (one decimal, up to 9,999.9). The common space is the
    flat minus everyone's rooms, and its share of the flat is shared equally. With 30 m² of rooms in a
    60 m² flat, half is shared equally. This is the Flächenformel without working out the percent.
    Rooms bigger than the flat give 0 % common space.
- **Set by hand (room size mode):** each person's row shows the computed share as % and as an amount.
  Typing into either fixes that person's share (typing one clears the other); the others share the
  rest by the room formula. Shares set by hand can't be more than the pool, and if everyone is set by
  hand they must add up to it. If someone set by hand leaves while everyone is set by hand, the rest
  goes to the others in proportion to their shares.
- **Buffer:** an amount per person and month (default 0, at most 10,000.00), added for everyone who
  pays something, for example to put money aside for the yearly utilities bill. It goes to the people
  they pay, in proportion.
- **Pay to:** each person's monthly total is listed by whom they pay (the person who pays each bill).
  What you'd pay yourself is left out of the list.
- **Leaving a field empty** leaves that person out of the split (in room size mode: all three fields).
- **Who has left:** only current members share. If someone in the split has left, the others share
  their part in the same proportions. If nobody listed is left, everyone current shares equally.
- **Who joins later** is not in a room/percent/income split until someone adds them. In *Equally*,
  they are included automatically.
- **Away members** still share fixed costs.
- **Rounding:** shares are whole cents. The largest-remainder method gives the leftover cents to the
  people with the largest remainders (ties go to the smaller member id), so the shares always add up
  to the amount exactly.
- **Privacy:** income amounts are visible to everyone in the flat and stored on the server. The sheet
  says so, and rounded numbers are fine.

The rules live in `split_shares` and `fixed_cost_plan` in `api/index.php`. They are mirrored in
`splitShares` and `fixedCostPlan` in `app/lib/features/money/domain/cost_split.dart` for the live
preview, and both test suites use the same cases.
