# Changelog

App and API are versioned separately; the API is at `/v1` (API version 1.0.1).

## 0.9.0 (unreleased, on the web app)

- **Fixed costs:** who pays the landlord or provider is optional. Without anyone (a flat
  account) everyone pays their part in and nobody pays anybody. When different flatmates pay
  different costs, the payments are netted into as few as possible. The total heads the
  per-person section ("Per month" once). In the diagram, what's split equally is solid and what
  the flat's split divides (room size, percent, income) is striped.
- **Expenses** can be split by percent; the shares add up to the amount exactly. Away
  flatmates show the suitcase.
- **Putzplan:** Take over on your own tasks too, for when someone else did one.
- The app opens on the data it has and refreshes in the background, instead of waiting for a
  slow server.
- API 1.0.1 (compatible, older apps keep working): `paid_by` of fixed costs is nullable (apps
  before 0.9.0 get `""`); `pay_to` is netted into the fewest payments. The web app 0.9.0 needs
  it to save a fixed cost without a payer.
- Self-hosting: the server is two files (`index.php`, `.htaccess`); the README links them.

## 0.8.0 beta 3 (2026-12)

- The phone app asks once for permission to send notifications.
- Fixed costs: the diagram shows how each share came about (shared equally, by room size,
  percent, income or set by hand), and each cost's icon says whether it follows the split
  or is split equally.
- Putzplan: a thin line between tasks, brighter check circles on the light theme, and the
  plan editor opens like the other pages. The tally chart is hidden for now.

## 0.8.0 beta 2 (2026-12)

- **Notifications:** a Putzplan reminder at 9:00 (with what's due tomorrow), late tasks
  repeated every morning until done, a thank-you when a flatmate does a task, and one alert
  for new important to-dos. Phones check twice each morning (7:30 and 10:30), nothing
  between 21:00 and 7:00; the web app only while a tab is open.
- The app follows the device language.
- Due today in bold amber, late in bold red.
- Data shows at once from the device, then updates from the server; empty tabs fetch again.
- **Take over** asks who did the task.
- API: the join rate limit counts atomically; undoing a task that was done again since
  answers 409 instead of restoring the wrong state.

## 0.8.0 beta (2026-12)

The first public release.

- **Flats without accounts:** create a flat, share the 4-word invitation code (link or QR),
  join on several devices as the same flatmate. The code is made on the device; the server
  only sees a value derived from it.
- **To-dos:** shared list, priority on top, weekly bump, drag to reorder, done items stay
  greyed out for 7 days. Changes from flatmates show up within seconds.
- **Putzplan:** several plans, rotation or pool, schedules every N days or on fixed weekdays,
  small tasks, away status for any flatmate, fair-share history with a pie chart, reminders.
  Tally lists (Strichlisten) share one box with a column per list, rolling counts, a manual
  reset and a chart of who did how much.
- **Money:** expenses split equally or by custom amounts, balances, settle-up with the fewest
  transfers, undo and full history; fixed costs split equally, by room size, percent or
  income, with a buffer per person.
- **Flat info:** notes and Wi-Fi QR, end-to-end encrypted between flatmates' devices
  (X25519 + AES-256-GCM, keys tied to the invitation code), export and import. A new device
  asks before it takes its first copy ("Is Jonas one of your flatmates?") and afterwards only
  takes copies from devices it trusts. Each device shows a short code to compare, and the
  tab shows which flatmates' devices are in sync.
- **Backup:** export and import a whole flat (to-dos, Putzplan, money, flat info), also to
  move it to another server.
- **Self-hosting:** single-file PHP API (`php index.php check`, auto migrations). Whoever
  creates a flat picks the server (default `www.u4n.de/flatzhare`); invite links carry it,
  and the join screen shows it read-only.
- New mint house logo and app icons. English and German, light and dark, colour per device.
