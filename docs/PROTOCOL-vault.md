# Flat info transfer protocol (vault v1)

Status: **revised proposal (2026-12-04), waiting for the owner's OK.** Nothing here is built yet beyond the local store (PR #12).

The *Flat info* tab (internally: the vault) holds the Wi-Fi details, door codes, contacts and the flat's address. It lives only on members' devices. This document covers the one job the server has: **passing a copy to another flatmate without being able to read it.**

## Principles

- **Only transmitted encrypted.** The server handles nothing but public keys and ciphertext, and deletes them within a day.
- **Only the requesting device can read the answer.** Each request has its own one-time key pair.
- **The address is a clue, not a key** (owner, 2026-12-04). The requester types it, and the approving flatmate sees it next to the requester's name before sending. It plays no part in deriving any key. It travels encrypted, so the server never sees it.
- **Keep it simple.** Plain X25519 + HKDF + AES-256-GCM from the Dart `cryptography` package. No password hashing, signatures, ratchets or key history.

## Threat model (agreed with the owner)

| Who | What they have | What they get |
|---|---|---|
| Someone with the invitation code only | Can join and send a request | Nothing, unless they type the right address *and* a flatmate taps *Send* on a card showing their name. A wrong address is declined automatically. |
| Someone with the code **and** the address | A request that looks right | Only if a flatmate taps *Send* for them. **This is the accepted risk.** |
| A database dump | Hashed or sealed invite codes (PR #13), public keys, ciphertext of open requests | Nothing readable. |
| The server operator, acting maliciously | Everything in transit | Could swap public keys (man-in-the-middle) and read a transfer. **Accepted:** the owner runs the server, and stopping this would need key verification, which v1 leaves out. |

## Keys

| Key | Lifetime | Where |
|---|---|---|
| **Device key** `(h, H)`, X25519 | Made the first time this device holds the flat info, and kept until the member leaves. It can simply be regenerated, for example after a reinstall. | Private part in secure storage. Public part registered on the server, one per member token. |
| **Request key** `(r, R)`, X25519 | One request | In secure storage until the answer is opened, then deleted |
| **Sender key** `(e, E)`, X25519 | One envelope | In memory only |

`box(key, plaintext, aad)` = AES-256-GCM with a random 12-byte nonce, sent as base64 of `nonce ‖ ciphertext ‖ tag`. `HKDF` = HKDF-SHA256 with no salt and 32-byte output. `‖` joins bytes; ids are their UTF-8 bytes, and public keys are their 32 raw bytes.

## The flow

```
New flatmate (R)                      Server                        Flatmate with the info (device H)
────────────────                      ──────                        ─────────────────────────────────
types the address
one-time pair (r, R)
GET /vault/devices ─────────────────▶ device keys of members
                                      holding the info
for each holder device H:
  k = HKDF(X25519(r, H), "flatzhare/v1/address"
           ‖ flat_id ‖ member_id ‖ device_id)
  address_box = box(k, typed address, aad = R ‖ H)
POST /vault/requests ───────────────▶ stores it (24 h)
  {pubkey: R, boxes: [{device_id,      bumps scope "vault" ───────▶ sees it on the next poll
                       address_box}]}                               opens its address_box with h
                                                                    normalise(typed) ≠ own address
                                                                      → auto-decline (address_mismatch)
                                                                    equal → card:
                                                                      "Jonas asks for the flat info
                                                                       «Bahnhofstr. 12a» ✓"
                                                                       [Decline]  [Send]
                                                                    on Send: one-time pair (e, E)
                                                                      key = HKDF(X25519(e, R),
                                                                        "flatzhare/v1/envelope" ‖ request_id)
                                                                      box(key, info JSON, aad = E ‖ R)
                                      stores it, first one wins ◀── POST /vault/requests/{id}/envelope
sees "sent" on the next poll ◀─────── (409 after the first)
opens the envelope with r, merges each entry (newest wins),
registers its own device key, DELETE /vault/requests/{id} ─▶ deletes everything
```

### Details

- **The address check** compares `normalise()` of both (lowercase, `ß`→`ss`, punctuation removed, spaces collapsed), so `Bahnhofstr. 12a` matches `bahnhofstr 12A`. This function is already in `flat_info.dart`. The card shows the address **as the requester typed it**.
- **The info JSON** is the export format from PR #12 plus the address: `{"format":"flatzhare-info","version":1,"address":"…","entries":[…]}`. Tombstones are included, so deletions spread too.
- **The first flatmate** has nobody to ask. They type the address once in the tab, and their device registers its key.
- **Limits:** one open request per member (a new one replaces the old one), 10 requests per member per hour, `address_box` ≤ 1 KB, envelope ≤ 256 KB. The server deletes a request and its envelope when it expires (24 h), is declined or cancelled, or after it is fetched.
- **Web:** private keys sit in browser storage, which is weaker than the OS keystore. The tab already says so.

## Keeping copies up to date (owner: automatic for known members)

1. When a member changes the info, their app calls `POST /vault/changed`. This bumps a counter `info_rev` that has no content: the server learns only *that* something changed.
2. A device whose local `info_rev` is behind sends a request **automatically**, using the address it knows.
3. A holder device answers **without a tap** if the address matches **and** the requester has received the info before (the server sets `members.info_received_at` when a member fetches an envelope). A new member always needs a flatmate's tap.
4. The receiver merges entry by entry, so it doesn't matter which flatmate answers.

As a fallback, the tab has a *Get latest from flatmates* button that sends the same request by hand.

**Moving:** a member edits the address in the info, and the change spreads like any other edit. For 30 days, devices also accept the previous address in automatic requests, so nobody gets stuck between the two.

## API sketch (`/v1`, all with the member token)

| Call | Body / answer | Notes |
|---|---|---|
| `PUT /vault/device` | `{pubkey}` → `200 {device_id}` | Registers or replaces this token's device key |
| `GET /vault/devices` | → `{devices: [{device_id, member_id, pubkey}]}` | Leaves out your own device |
| `POST /vault/requests` | `{pubkey, boxes: [{device_id, address_box}]}` → `201 {id, expires_at}` | Replaces your open request |
| `GET /vault/requests` | → `{requests: [{id, member_id, pubkey, address_box, auto, created_at}], mine: {id, status, decline_reason?, envelope?}?}` | Each device gets only the box for its own key. `auto` = the requester has received the info before. |
| `POST /vault/requests/{id}/envelope` | `{ephemeral, box}` → `204` | `409` once answered. Not allowed on your own request. |
| `POST /vault/requests/{id}/decline` | `{reason: "address_mismatch" \| "declined"}` → `204` | |
| `DELETE /vault/requests/{id}` | → `204` | The requester, after fetching or to cancel |
| `POST /vault/changed` | → `204` | Bumps `info_rev` |

Polling uses the existing `GET /flat/changes` with a new scope `vault`. `info_rev` is part of the flat state. Removing a member or leaving the flat deletes their device keys.

Tables: `vault_devices(id, member_id, token_id, pubkey, created_at)` · `vault_requests(id, flat_id, member_id, pubkey, status, decline_reason, approver_id, ephemeral, box, created_at, expires_at)` · `vault_request_boxes(request_id, device_id, address_box)` · `flats.info_rev` · `members.info_received_at`.

## Test vectors

Produced by [`tools/vault_vectors.py`](tools/vault_vectors.py) (Python `cryptography`). The Dart code must reproduce every line. Values are hex unless stated otherwise. Fixed keys and nonces are for the vectors only; real runs use `Random.secure()`.

```
flat_id:             01M8Y52BQA6WRBME7GZNTKF1XN
member_id:           01M8Z0NCXG8XADVWFDY524902P
device_id:           01M8Z1DEV1CE00000000000000
request_id:          01M90000000000000000000000
typed address:       Bahnhofstr. 12a
holder private h:    4142434445464748494a4b4c4d4e4f505152535455565758595a5b5c5d5e5f60
holder public H:     64b101b1d0be5a8704bd078f9895001fc03e8e9f9522f188dd128d9846d48466
requester private r: 0102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f20
requester public R:  07a37cbc142093c8b755dc1b10e86cb426374ad16aa853ed0bdfc0b2b86d1c7c
X25519(r, H):        26c2c17fdb82161cb21ad16e721315355b64d1763119b10bfc962530dc7cc163
address key:         7f80a3bb405065dd305397c1b474bea722fa93efeec34f597ad3c56b5fbf8264
address nonce:       6465666768696a6b6c6d6e6f
address box:         6465666768696a6b6c6d6e6f35144ea54250da87a3541dab3c00ce9994f514fba397f941ac727066f957d5
sender private e:    2122232425262728292a2b2c2d2e2f303132333435363738393a3b3c3d3e3f40
sender public E:     5869aff450549732cbaaed5e5df9b30a6da31cb0e5742bad5ad4a1a768f1a67b
X25519(e, R):        a84dc7c3c8f058b1b2dc4cd1e9b5dc0a7987f88b6a9564cde3391fc421159e77
envelope key:        5ef34dc17bb7150cabf38db1e016214b17b6c0c2b6b1aebe88c2859f1e297d99
payload (UTF-8):     {"format":"flatzhare-info","version":1,"address":"Bahnhofstr. 12a","entries":[]}
envelope nonce:      c8c9cacbcccdcecfd0d1d2d3
envelope box:        c8c9cacbcccdcecfd0d1d2d35095767e3ffc48c17e071cf34dcedc25ecc2ec4741ff74e4cb144fa75b013f5b397219e40b8685c6e2ebab7e33a28b72205490aa6acfb020f4bb4e093609f3844f0e3c397601e5eb60d6fe9b24d6edfd3bd7929c48093292bcf15a18193fbdb1
```
