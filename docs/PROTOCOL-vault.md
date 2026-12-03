# Flat info transfer protocol (vault v1)

Status: **proposal, waiting for the owner's OK.** Nothing here is built yet beyond the local store (PR #12).

The *Flat info* tab (internally: the vault) holds the Wi-Fi, door codes, contacts and the flat's address. It lives only on members' devices. This document covers the one thing the server is needed for: **getting a copy to another flatmate without the server ever being able to read it.**

## Goals and non-goals

- The server only ever handles ciphertext and public keys. It never sees the address or an entry.
- Only the device that asked can read the answer.
- A flatmate checks by eye that the requester knows the flat's address before anything is sent.
- **Keep it simple.** No long-term device keys, signatures, ratchets or key history. Each transfer uses fresh one-time keys and is thrown away afterwards.

## Threat model (agreed with the owner, 2026-12-03)

| Who | What they have | What they get |
|---|---|---|
| Someone with the invitation code only | Can join the flat and send a request | Nothing. Their address doesn't decrypt on members' devices, so the request is declined automatically. |
| Someone with the code **and** the address | A request that looks right | Only if a flatmate taps *Send* on a card that shows their name. **This is the accepted risk.** |
| A database dump | Hashed or sealed invite codes (PR #13), public keys, ciphertext | Nothing readable. Open boxes are deleted within a day. |
| The server operator, acting maliciously | Everything in transit | Could guess the address offline (it has low entropy). Argon2id makes each guess cost about 20 MB of memory and some 100 ms, which slows guessing down but doesn't stop it. This is **medium security** and the app says so. |

The address is the shared secret because flatmates know it and outsiders usually don't. It is **not** strong security, and the docs and the UI don't claim it is.

## Building blocks

All of these come from well-tested libraries: the Dart `cryptography` package in the app (none in PHP, because the server never decrypts). Nothing is home-made.

| Name | Definition |
|---|---|
| `normalise(a)` | lowercase, `ß`→`ss`, every character that isn't a letter, digit or space becomes a space, whitespace collapsed, trimmed. `Bahnhofstr. 12a` → `bahnhofstr 12a`. Already in `flat_info.dart`. |
| `K` | `Argon2id(password = utf8(normalise(address)), salt = utf8("flatzhare/" + flat_id), m = 19456 KiB, t = 2, p = 1, 32 bytes)` (OWASP minimum parameters). Computed once per device and address, then kept in secure storage. |
| `Ka` | `HKDF-SHA256(ikm = K, salt = "", info = "flatzhare/v1/address", 32 bytes)` |
| box | `AES-256-GCM`, a random 12-byte nonce, serialised as `nonce ‖ ciphertext ‖ tag` and base64 in JSON |
| `‖` | byte concatenation; ids are their UTF-8 bytes, public keys are their 32 raw bytes |

## The flow

```
New flatmate (R)                     Server                       Any flatmate with the info (M)
────────────────                     ──────                       ──────────────────────────────
types the address
one-time X25519 pair (r, R)
address_box = box(Ka, typed address,
   aad = "flatzhare/v1/request"
         ‖ flat_id ‖ member_id ‖ R)
POST /vault/requests ───────────────▶ stores it (24 h),
  {pubkey: R, address_box}            bumps scope "vault" ──────▶ sees it on the next poll
                                                                  opens address_box with its own Ka
                                                                   ✗ fails → auto-decline
                                                                     (reason: address_mismatch)
                                                                   ✓ card: "Jonas asks for the
                                                                     flat info · «Bahnhofstr. 12a» ✓"
                                                                     [Decline]  [Send]
                                                                  on Send: one-time pair (e, E)
                                                                  key = HKDF(X25519(e, R), salt = K,
                                                                     info = "flatzhare/v1/envelope"
                                                                            ‖ request_id)
                                                                  box(key, info JSON, aad = E ‖ R)
                                     stores the envelope ◀─────── POST /vault/requests/{id}/envelope
sees "sent" on the next poll ◀────── (first one wins, 409 after)
GET the envelope, open it with r and K
merge per entry (newest wins), keep the address
DELETE /vault/requests/{id} ────────▶ deletes it all
forgets r
```

### Notes on the flow

- **What the approver sees:** the address **as the requester typed it**, so the check is visual as the owner wanted. It is also checked by cryptography: the box only opens if both addresses normalise to the same thing.
- **Why the public key is inside the address box (AAD):** a server that swaps `R` for its own key breaks the box, so the swap shows up as a mismatch. Mixing `K` into the envelope key is a second layer for the same thing.
- **The info JSON** is the export format from PR #12 plus the address: `{"format":"flatzhare-info","version":1,"address":"…","entries":[…]}`. Tombstones are included, so deletions spread too.
- **One open request per member.** A new request replaces the old one. A request expires after 24 h, and the server deletes it, with its envelope, on expiry, decline, cancel or after it is fetched.
- **Web:** `K` and `r` live in browser storage, which is weaker than the OS keystore. The tab already says so.

## Keeping copies up to date (v1)

With no long-term keys, updates reuse the same flow. To keep it hands-off:

1. When a member changes the info, their app calls `POST /vault/changed`. This bumps a content-free counter `info_rev` (the server learns only *that* something changed, not what).
2. A device whose local `info_rev` is behind sends a request **automatically**, using the address it already knows.
3. A device answers **without a tap** when the address box opens **and** the requester has received the info before (the server records `info_received_at` when a member fetches an envelope). New members always need a flatmate's tap.
4. The reply goes through the same envelope, and the receiver merges per entry, so it doesn't matter which flatmate answers.

As a fallback, the tab has a *Get latest from flatmates* button that sends the same request by hand.

### When the address changes (moving)

A member edits the address inside the info. Their device keeps the previous `K` for 30 days and tries both when opening address boxes. It answers with the `K` that opened the box, and the envelope carries the new address. The receiver then derives the new `K`. A member who missed the window just types the new address.

## API sketch (`/v1`, all with the member token)

| Call | Body / answer | Notes |
|---|---|---|
| `POST /vault/requests` | `{pubkey, address_box}` → `201 {id, expires_at}` | Replaces your open request. Rate limit: 10 per member per hour. |
| `GET /vault/requests` | → `{requests: [{id, member_id, pubkey, address_box, auto, created_at}], mine: {id, status, envelope?}?}` | `auto` = the requester has received the info before |
| `POST /vault/requests/{id}/envelope` | `{ephemeral, box}` → `204` | `409` if already answered. Not allowed on your own request. |
| `POST /vault/requests/{id}/decline` | `{reason: "address_mismatch" \| "declined"}` → `204` | |
| `DELETE /vault/requests/{id}` | → `204` | The requester, after fetching or to cancel |
| `POST /vault/changed` | → `204` | Bumps `info_rev` |

Polling uses the existing `GET /flat/changes` with a new scope `vault`. `info_rev` is part of the flat state. Sizes are capped: `address_box` ≤ 1 KB, envelope ≤ 256 KB.

Table: `vault_requests(id, flat_id, member_id, pubkey, address_box, status, decline_reason, approver_id, ephemeral, box, created_at, expires_at)` + `flats.info_rev` + `members.info_received_at`.

## Test vectors

Produced by [`tools/vault_vectors.py`](tools/vault_vectors.py) (Python `cryptography` + `argon2-cffi`). The Dart implementation must reproduce every line. All values are hex unless stated otherwise.

```
typed address:       Bahnhofstr. 12a
normalised:          bahnhofstr 12a
flat_id:             01M8Y52BQA6WRBME7GZNTKF1XN
member_id:           01M8Z0NCXG8XADVWFDY524902P
request_id:          01M90000000000000000000000
K = Argon2id:        9ce226cd022c8fb16940aa4b98317947d1510cd91632703f969b4bb9e52ba0fc
Ka:                  a08991ffb6f9aade025c68e287bfcb5578641b758b7d89fb11bc22a14a1d3ccb
requester private r: 0102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f20
requester public R:  07a37cbc142093c8b755dc1b10e86cb426374ad16aa853ed0bdfc0b2b86d1c7c
address nonce:       6465666768696a6b6c6d6e6f
address_box:         6465666768696a6b6c6d6e6fe32db681b021e172fe04b7a2d34f621405ec43f2fa7e0ce8fffdd60935bee1
ephemeral private e: 2122232425262728292a2b2c2d2e2f303132333435363738393a3b3c3d3e3f40
ephemeral public E:  5869aff450549732cbaaed5e5df9b30a6da31cb0e5742bad5ad4a1a768f1a67b
X25519(e, R):        a84dc7c3c8f058b1b2dc4cd1e9b5dc0a7987f88b6a9564cde3391fc421159e77
envelope key:        d32e7a0a5e15cd40f29291ed6529c26fe4243ed78d355477ace78747999d0dcc
payload (UTF-8):     {"format":"flatzhare-info","version":1,"address":"Bahnhofstr. 12a","entries":[]}
envelope nonce:      c8c9cacbcccdcecfd0d1d2d3
envelope box:        c8c9cacbcccdcecfd0d1d2d3ba87b6f9a4a38bf466f403583f80b4e9a885a8d817d6c708018aa8e69b6225a164fd93dd848f3e6640e8496c5d2485f1f6625cce627db08a6f23b5d08be76c2b46c392782436893ff1889108856285a87755e499f5e61ce8288189d9a1892ba5
```

Fixed nonces and keys are for the vectors only. Real runs use `Random.secure()`.

## Open points for the owner

1. **Auto-answer** for members who already received the info (step 3 above): yes, or a tap every time?
2. **Argon2id cost:** pure Dart on the web takes roughly 1 to 3 s once per device. Is that acceptable, or should we use lighter parameters?
