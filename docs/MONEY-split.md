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
In Flatzhare this means two fixed costs ("Rent" by room size, "Utilities" equally), or one cost with
parts if you only want the breakdown for information.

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

A fixed cost has an amount per period, an optional **breakdown into parts**, an optional
**buffer per person**, and one of four **split modes**. The parts (e.g. base rent 1,300 + heating 200)
are only shown for information, and the whole amount is split the same way.

| Mode | Entered per person | How the amount is split |
|---|---|---|
| Equally | who shares it (or "everyone", which includes people who join later) | equal parts |
| By room size | room in m² (one decimal); or a share set by hand, as % of the whole amount (two decimals) or as an amount | hand-set shares first; of what's left, *equal share %* (default 50) split equally among the others, the rest by m² |
| By percent | share in % (two decimals), must total 100 | by the percentages |
| By income | net income per month | proportional to income; 0 is allowed and pays nothing |

- **Flächenformel in the app:** choose *By room size* and set *Shared equally* to common area ÷ total
  area (44 % in the example above). *0 %* gives "by room size only".
- **Set by hand (room size mode):** each person's row shows the computed share as % and as an amount.
  Typing into either fixes that person's share (typing one clears the other); the others share the
  rest by the room formula. Shares set by hand can't be more than the amount, and if everyone is set by
  hand they must add up to it. If someone set by hand leaves while everyone is set by hand, the rest
  goes to the others in proportion to their shares.
- **Buffer:** an amount per person and period (default 0, at most 10,000.00), added on top of every
  share in every mode. The booked expense is the amount plus everyone's buffer, paid by the same person,
  for example to put money aside for the yearly utilities bill.
- **Leaving a field empty** leaves that person out of the split (in room size mode: all three fields).
- **Who has left:** only current members share. If someone in the split has left, the others share
  their part in the same proportions. If nobody listed is left, everyone current shares equally.
- **Who joins later** is not in a room/percent/income split until someone adds them. In *Equally* with
  "everyone", they are included automatically.
- **Away members** still share fixed costs.
- **Rounding:** shares are whole cents. The largest-remainder method gives the leftover cents to the
  people with the largest remainders (ties go to the smaller member id), so the shares always add up
  to the amount exactly.
- **Privacy:** income amounts are visible to everyone in the flat and stored on the server. The sheet
  says so, and rounded numbers are fine.

The rules live in `fixed_cost_shares` in `api/index.php` (what gets booked). They are mirrored in
`app/lib/features/money/domain/cost_split.dart` for the live preview, and both test suites use the
same cases.
