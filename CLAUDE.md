# Flatzhare — Project Brief & Plan

> **For Claude Code:** You are the lead engineer, and the user is the product owner.
> **Before writing code, ask the open questions in §11** (AskUserQuestion, max 4 per round, recommended option first).
> The **data vault sharing protocol (§7) is a proposal to workshop with the owner.** Walk them through it and get explicit
> approval before implementing it. Build in the phases in §10, commit and open a PR per phase, and show a running build at
> the end of each phase.

---

## 0. Kickoff prompt (paste into a new Claude Code session on the MacBook)

```
mkdir -p ~/Projects/flatzhare && cd ~/Projects/flatzhare
# then start Claude Code there and paste:
Read ~/Downloads/flatzhare-PLAN.md completely. It is the brief for a new Flutter app + PHP API.
Copy it into this folder as CLAUDE.md. Check that the Flutter SDK, PHP 8.3+, Composer,
Docker (for a local MySQL/MariaDB) and `gh auth status` work, and tell me what is missing.
Then ask me the open questions in section 11 before you scaffold anything.
```

---

## 1. Product in one line
Organise a shared flat: **to-dos, cleaning plan, money and a shared vault**, for everyone in the flat, with no accounts and no fuss.

- **Name:** Flatzhare (flat share, with a Z).
- **Platforms:** Flutter for **Android, iOS and web** (the web app is **mobile-first**).
- **Backend:** a small **versioned PHP REST API** that the owner hosts, with a simple SQL database.
- **Four tabs** (bottom navigation): **To-dos · Cleaning · Money · Vault**.

---

## 2. Engineering standards

**Owner's rules: don't reinvent wheels, use modern best practices, build the architecture to scale and keep improving.**

- **Monorepo** on GitHub, **private** repo `flatzhare`:
  ```
  /app        Flutter client
  /api        PHP API
  /contract   openapi.yaml  ← single source of truth for the API
  /docs       ARCHITECTURE.md, adr/, PROTOCOL-vault.md
  ```
- **Contract-first:** write `contract/openapi.yaml` (OpenAPI 3.1) first. **Generate the Dart client** from it (`openapi-generator` dart-dio, or `swagger_parser`) instead of writing HTTP code by hand. Validate the API against the contract in tests.
- **API (PHP):** PHP 8.3+, Composer, **Slim 4** (PSR-7/15 micro framework; small enough for shared hosting, structured enough to grow), PHP-DI, PDO, **Phinx or Doctrine Migrations** for schema migrations, PHPUnit, PHPStan (level 8+), PHP-CS-Fixer (PER coding style). Docker Compose for local dev (PHP + MariaDB). No hand-made router, ORM or migration system.
- **Versioning:** everything under `/v1/...`. Breaking changes go to `/v2` while `/v1` keeps running for a while. The app sends its version in a header, and the API can answer "please update".
- **Flutter:** follow Flutter's official app architecture guide (views + view models, repositories + services), feature-first folders, Riverpod, go_router, `freezed`/`json_serializable`, **Drift** as a local cache (offline reading, fast start), strict lints, unit + widget tests, flavors dev/prod (API base URL per flavor).
- **CI (GitHub Actions):** API — composer validate, PHPStan, PHPUnit against MariaDB service. App — analyze, format check, test, build web + Android. Contract — lint the spec (Spectral) and check that the generated client is up to date. Dependabot for composer, pub and Actions.
- `main` protected, one PR per phase, Conventional Commits, tags `vX.Y.Z` (app and API versioned separately: `app-v1.0.0`, `api-v1.0.0`).

---

## 3. Flats, members and access (no accounts)

- **Create a flat** → the server creates a **flat code**: non-guessable, but short enough to read out or type. Default: **10 characters Crockford Base32** (no I/L/O/U, case-insensitive, about 50 bits), shown in groups like `7KQF-M2XD-9P`, and shared as a link + QR code (`https://<host>/join/7KQFM2XD9P`).
- **Join** with the flat code + a display name → the server returns a **member token** (random 256-bit). The device keeps it in secure storage, and the server **stores only its hash**. Every API call uses `Authorization: Bearer <member token>`.
- **Brute-force protection:** rate limit the join endpoint per IP and per flat. Any member can **rotate the flat code** (old invite links stop working, existing members are not affected) and **remove members** (their token is revoked).
- Member status: **present** / **away** (with an optional date range), see §5.

---

## 4. Tab 1 — To-dos
- A simple shared list: add, edit, tick off, delete.
- A **priority** toggle (normal/priority). **Priority items are always on top**, then sorted by creation date (newest first, confirm).
- Optional: assign to a member, show "added by". Done items fold into a "Done" section that is cleared after N days.

---

## 5. Tab 2 — Cleaning plan

A plan is a set of **tasks** (e.g. bathroom, kitchen, trash, vacuum). Each task has a name, an optional **effort weight** (default 1), and a **reset interval** (e.g. every 7 days). Each plan (or each task, confirm in §11) runs in one of **two modes**:

### Mode A — Rotation (the app assigns)
The app assigns each due task to an active member so that **every present member does an equal share over time**:
- Each member has a **load score** = sum of the effort of tasks they completed, ÷ the number of days they were **present** (away days don't count, so a trip neither builds up debt nor earns credit).
- When a task becomes due, it goes to the **present** member with the **lowest load score**. Ties go to the member who did *this* task longest ago, then a stable random order. Members can swap or hand over a task (this is logged).
- When a member returns from being away, they join the rotation from their current normalised score. Nobody gets a backlog dumped on them.
- Members can see their load next to the others' ("fair share" bar), so the system is easy to check.
- Put the algorithm in pure, tested code in the API (one place for the rules). Include simulation tests: 4 members, one away for 2 weeks, 8 weeks of tasks → shares within a set tolerance.

### Mode B — Pool / claim (members pick)
- All tasks are shown. A member **claims or ticks** a task → everyone sees "done by Anna", so nobody does it twice.
- When **all** tasks in the round are done, the round **resets**. In addition, each task can reset on its own after its interval, even if the round isn't finished (confirm the exact rule in §11).
- The same fair-share bar is shown, as a gentle nudge rather than enforcement.

### Away / pause
"I'm out of the flat" toggle, with optional from/until dates. Away members get no assignments, and the rotation goes on without them. The status resets automatically on the "until" date.

---

## 6. Tab 3 — Money (Splitwise-style, very simple)
- **No currencies**, just amounts (stored as **integer cents**, shown with 2 decimals).
- **Expense:** what, amount, **paid by**, **split between** (default: all present members, equal split). Optional later: unequal shares.
- **Fixed costs:** several recurring items (rent, internet, electricity …), each with amount, period (monthly default), who pays the outside party, and who shares it. The server generates the expense for each period automatically. (Away members still share fixed costs by default; confirm.)
- **Balances:** per member, net owed / owing.
- **Settle up:** suggest the **fewest transfers** that bring everyone to zero (standard greedy: largest debtor pays largest creditor, repeat). "Mark as paid" records a settlement, so the history is kept and nothing is deleted.
- Edits and deletions are logged (who changed what), because this is about money between flatmates.

---

## 7. Tab 4 — Vault (shared secrets) — PROPOSAL, workshop with owner

**What it is:** a list of short text entries (Wi-Fi password, router login, landlord contact, door codes …). Easy to add/remove. Export/import as JSON.

**Key rule:** vault contents are **never stored on the server in readable form**. They live **only on members' devices**, encrypted at rest (key in the OS keystore via `flutter_secure_storage`; note that on web this protection is weaker, so mention it in the UI).

**Getting the vault onto a new member's device (proposed protocol):**
1. When the flat is set up, the members agree on a **flat secret** that is not stored anywhere in the app, for example the flat's street address and door number as the owner suggested ("medium security").
2. **Request:** the new member's device creates a temporary key pair (X25519). It sends a *vault request* to the server with its public key and a **proof** = HMAC(key derived from the flat secret, public key). The flat secret is typed in by the requester and never sent.
3. **Approve:** members who hold the vault get a "Jonas asks for the vault" card. The approver's device recomputes the proof using the flat secret it knows. **If it doesn't match, the request is rejected automatically.** If it matches, the approver confirms by hand (seeing the name and a short fingerprint of the key), and the device:
   - derives a shared key = HKDF( X25519(approver ephemeral, requester public) ‖ Argon2id(flat secret, salt = flat id) ),
   - encrypts the vault JSON with **AES-256-GCM** (or XChaCha20-Poly1305), and uploads the ciphertext + the approver's ephemeral public key.
4. **Receive:** the requester downloads and decrypts. The server **deletes the ciphertext** after it is fetched, or after 24 h.

**Why this design:** the server operator only ever sees ciphertext. Because the shared key mixes in the flat secret, a server that swaps keys (man-in-the-middle) still can't read it. An outsider who only has the flat code can't pass the proof check.
**Honest limits** (tell the owner): a street address has low entropy, so someone who controls the server and knows the flat could guess it offline. Argon2id slows this down but does not prevent it. That matches "medium security", and the docs should say so.
**Libraries (don't roll your own crypto):** Dart `cryptography` package (X25519, HKDF, AES-GCM, Argon2id) or `sodium`/libsodium bindings. Write the protocol up in `docs/PROTOCOL-vault.md` with test vectors before coding.

**Sync of later changes:** v1 = the person who edits re-shares on request ("pull" via a new request). Later = an optional "send update to members" using the same envelope. Confirm scope.

---

## 8. Data model (first draft; Claude Code refines it into migrations)
`flats(id, code_hash/code, name, created_at)` · `members(id, flat_id, name, token_hash, status, away_from, away_until, removed_at)` ·
`todos(id, flat_id, text, priority, done_at, assignee_id, created_by, created_at, updated_at)` ·
`cleaning_plans(id, flat_id, name, mode)` · `cleaning_tasks(id, plan_id, name, weight, interval_days, …)` ·
`cleaning_assignments(id, task_id, member_id, due_at, done_at, done_by)` ·
`expenses(id, flat_id, title, amount_cents, paid_by, created_by, fixed_cost_id?, period?, created_at, deleted_at)` · `expense_shares(expense_id, member_id, share_cents)` ·
`fixed_costs(id, flat_id, title, amount_cents, period, payer_id, active)` · `settlements(id, flat_id, from_id, to_id, amount_cents, created_at)` ·
`vault_requests(id, flat_id, requester_id, pubkey, proof, status, envelope?, approver_pubkey?, expires_at)` · `audit_log(…)`.
Every row has `updated_at` and a version for **optimistic concurrency**: the client sends `If-Match`, and a conflict returns 409 → refresh.

## 9. Sync model (v1, keep it simple)
Online-first with a local Drift cache. The app refreshes on open, on pull-to-refresh and every ~30 s while it is in the foreground, using a cheap `GET /v1/flat/changes?since=<cursor>` endpoint. Push notifications (FCM/APNs) are out of scope for v1, but the design must not block them.

---

## 10. Phases
1. **Foundation:** monorepo, OpenAPI skeleton, Slim API with Docker, migrations, CI, Flutter scaffold with theme + 4 tabs + routing, create/join flat flow, member tokens.
2. **To-dos** end to end (contract → API → generated client → UI → tests).
3. **Money:** expenses, fixed costs, balances, settle-up.
4. **Cleaning:** both modes, away status, fairness algorithm + simulation tests.
5. **Vault:** local encrypted store, JSON export/import → then (after the owner approves §7) the request/approve protocol.
6. **Polish & deploy:** mobile-first web build, PWA manifest, deploy guide for the owner's PHP host (`.htaccess`/nginx config, env file, migrations, backups), store listing + privacy policy drafts.

---

## 11. Open questions — ask before Phase 1 (recommended option first)
1. **Hosting:** what does the PHP host support (PHP version, MySQL/MariaDB or only SQLite, Composer/SSH access, HTTPS domain)? This decides DB + deploy.
2. **Flat code format:** 10-char Crockford Base32 `7KQF-M2XD-9P` (recommended), or 4 words like `tulip-otter-maple-crane` (easier to say aloud, slightly longer)?
3. **Cleaning:** mode per **plan** or per **task**? In Pool mode, does a task's own interval reset it even if the round isn't finished? Do away members also skip fixed-cost sharing?
4. **Vault protocol:** go through §7 together. Is the street address the right flat secret, or a flat passphrase chosen at setup?
5. **Languages:** English + German at launch?
6. **App IDs:** `de.ueen.flatzhare` for Android/iOS?

---

## 12. Decisions (answers to §11, 2026-11-27)
These override the proposals above where they differ.

| # | Topic | Decision |
|---|---|---|
| 1 | Hosting | Shared host with **PHP 8.3+, MySQL/MariaDB, SSH (Composer + migrations run on the server), HTTPS**. Local dev: MariaDB in Docker. |
| 2 | Flat code | **4 words from the EFF short word list** (1,296 words, ≈41 bits), e.g. `tulip-otter-maple-crane`. Case-insensitive, `-`/space tolerant. Join link: `https://<host>/join/tulip-otter-maple-crane`. Rate-limited join (per IP + per flat). The **flat code alone is enough to join a flat**: no QR or second factor required (QR is only a convenient way to share the link). The word list is frozen once launched. |
| 3a | Cleaning mode | Rotation vs Pool chosen **per plan**. |
| 3b | Pool reset | **Both rules:** the round resets when all tasks are done, **and** each task becomes due again on its own when its interval runs out. |
| 3c | Away + money | Away members **still share fixed costs**. Away only affects cleaning and the default split of new one-off expenses. |
| 4a | Vault flat secret | **Street address + door number**, a light check that the requester really lives in the flat (flatmates know their address), not strong security. Stored **only on members' devices, as an entry inside the encrypted vault**; the server never sees it in plain text, and only handles short-lived ciphertext and proofs derived from it. Normalise before the KDF (lowercase, trim, collapse whitespace, strip punctuation). **It can be changed** (e.g. after a move): a member edits it in the vault, the update goes out once under the old key, then every device derives the new K and re-registers its public key with a fresh proof. A member who missed it just types the new address. The approval card shows "address matches ✓". Docs state honestly that it's a low-entropy, medium-security check. |
| 4b | Vault pairing | Joining the flat needs only the 4-word flat code. Getting the vault = the remote request/approve flow (address proof + a member approves by hand). No in-person QR pairing. |
| 4c | Vault crypto + sync | **Keep it simple, we're not rebuilding Signal.** Proposal (finalise in `docs/PROTOCOL-vault.md` with test vectors, owner OK before Phase 5). **Keys:** `K = Argon2id(normalised address, salt = flat id)`, derived on the device and kept in secure storage. Each device also has **one X25519 key pair** (made on first launch, private key in secure storage, can simply be regenerated, e.g. after a reinstall) and registers its public key with `proof = HMAC(K, pubkey)`; other devices only accept keys with a valid proof, so the server can't swap them. No signatures, ratchets or key history. **One envelope format for everything:** the sender makes a fresh ephemeral X25519 key per envelope, `key = HKDF(X25519(ephemeral, recipient pubkey) ‖ K)`, and encrypts the vault JSON with AES-256-GCM (`cryptography` package). One envelope per recipient (flats are small). **Join:** the new member's device registers its key (proof from the typed address); an approver's device checks the proof (mismatch → auto-reject), the approver confirms by hand (name + key fingerprint), and the device sends an envelope. **Push:** when a member changes the vault, their device sends an envelope to every other member. **Server storage is short:** an envelope is deleted when it's fetched, or **after 1 day at most**. A member who missed it taps **"Request vault"**, and any online member's device re-sends automatically (the key is already verified, no manual approval; only new members need it). **Versioning:** each entry has a stable id, a hybrid logical clock, its author and a tombstone on delete; merge per entry (last-writer-wins on HLC, tie-break by member id); the UI shows a basic diff ("2 changed, 1 removed"). |
| 5 | Languages | **English + German** at launch (gen-l10n / ARB). |
| 6 | App IDs | **`de.ueen.flatzhare`** (prod), `de.ueen.flatzhare.dev` (dev flavor). |
| — | To-do order | Priority on top, then **newest first** within each group. |
| — | Tab 4 name | The *Vault* tab is called **Flat info** (DE **WG-Infos**), framed as the flat's shared wiki/notes (Wi-Fi, codes, contacts, house rules). It is still end-to-end encrypted as in §7/4c; code and protocol keep the internal term *vault*. |
| — | To-dos (2026-11-27) | To-dos are **for everyone** (no assignee). The sheet has just text, a **priority** toggle (circled exclamation mark) and **Save**. Done items stay **visible, greyed out below a separator**, for 7 days, then the server purges them. |
| — | Permissions | **All members can edit everything**, including other members (name, away status). Every change goes to the audit log. |
| — | Pause/away | The away switch lives in the **Cleaning (Putzplan)** tab and can be set **for any member**. |
| — | Flat name (2026-11-28) | A flat has a free-text **display name** (shown in the app bar, editable by any member). The 4-word code remains the **only invite**. The name is stored on the server in plain text, so it **must not be the address**. The app says so. |
| — | Money (2026-11-28) | Integer cents, no currency. The server computes shares, balances and settle-up; the app caches the overview. Soft delete with undo and a full history. Fixed costs are monthly, quarterly or yearly from a start month, with a backfill of up to 24 periods; paused periods are skipped and not booked later. Removed members keep their balances ("left the flat"). Spending dates are `YYYY-MM-DD`. |
| — | Putzplan (2026-11-28) | **Several plans** per flat, each Rotation or Pool. The first setup offers ticked, editable suggestions (Bathroom, Kitchen, Trash, Vacuum, Floors). **Schedule per task:** either *every N days counted from when it was last done*, or *fixed weekday(s) every N weeks*. **Rotation overdue:** the task stays with its assignee with a red overdue badge; anyone can do it or take it over, and the effort counts for whoever did it. **No credits or load scores in the normal view:** effort weights appear only in the plan editor, and they drive the fairness algorithm (lowest normalised load gets the next task; away days don't count). |
| — | API layout (2026-12-03) | **Keep the single-file PHP API** (`api/index.php`, ADR 0001) because it keeps hosting simple. No Slim split for now; low-hanging improvements are made inside the file. |
| — | Invite wording (2026-12-03) | The 4-word code is called **invitation code** (DE **Einladungscode**) in the UI. |
| — | Fixed costs v2 (2026-12-03) | Fixed costs are **not booked** into balances; settle-up covers one-off expenses only. The fixed costs screen shows each person's monthly total and whom they pay. **One flat-wide split** (equal / room size / percent / income) set in a header, with common space as a percent or from the whole flat's m², and a buffer per person and month for those who pay. A per-cost **Split equally** switch (utilities) exempts a cost from that split. No breakdown into parts. On the Money tab, fixed costs are one compact row that opens their own screen. |
| — | Vault protocol (2026-12-07) | **Approved:** the invitation code is the key (`docs/PROTOCOL-vault.md`). The app picks the 4 words on the device and sends only the derived `join` value, so the server never sees the code. Deriving shows a progress indicator (on the web in a Web Worker so it doesn't freeze). |
| — | Vault device keys (2026-12-10) | **Approved:** a sender seals envelopes with its own device key instead of a fresh one, and a device takes copies of the flat info only from devices on its trusted list (audit finding H1, `docs/SECURITY-vault-audit.md`). Envelope format and test vectors unchanged. A reinstalled device gets a new key and asks again like a new member. |
| — | Open source + hosting (2026-12-07) | When v1 is done the repo goes **public**, licensed **AGPL-3.0-or-later** (LICENSE, PR #18; also covers hosted copies of the API). The web app is served from **GitHub Pages** (static build from the repo, `404.html` fallback for `/join/…`); the single-file PHP API is hosted on **u4n.de** with CORS set to the Pages origin. |
| — | Privacy before going public (2026-12-07) | The owner's personal email must **never** become public. Commits in this repo use `5067479+ueen@users.noreply.github.com` (repo-local `git config user.email`). Older commits still carry the personal address, and GitHub keeps PR commits even after a force push, so **don't flip this repo to public**: publish a **fresh public repo** whose history is rewritten with `git filter-repo --mailmap` (personal → noreply), then check `git log --format='%ae %ce' \| sort -u`. Keep this private repo (rename it, e.g. `flatzhare-dev`). The owner enables "Keep my email addresses private" + "Block command line pushes that expose my email" in GitHub settings. |
| — | Web hosting now (2026-12-07) | **GitHub Pages** for the web app (`WEB_BASE_URL=https://ueen.github.io/flatzhare`, `app/config/prod.json`). Pages needs the public repo (or GitHub Pro for a private one). |
| — | GitHub tooling | **No gh CLI.** `git push` uses the macOS keychain credential (classic token of user `ueen`, scopes repo + workflow). Use the GitHub REST API with that token (read via `git credential-osxkeychain get`, never printed or committed) to create the repo, open PRs and set branch protection. |
| — | Public repo live (2026-12-12) | Development continues on the **public** `ueen/flatzhare` (remote `origin`; history rewritten with `git filter-repo`, only noreply emails). The private `ueen/flatzhare-dev` (remote `dev`) is **archived and stays private**; never push its branches anywhere, since older commits carry the personal address. A local `.git/hooks/pre-push` refuses commits with a non-noreply email. New branches start from `origin/main`. `main` is protected (linear history, no force push). Pages deploys the web app on every push to `main`. |
| — | Dependabot (2026-12-12) | **Off for now** (`.github/dependabot.yml` removed); dependencies are updated by hand. Overrides the Dependabot line in §2. |
