# Flat info transfer protocol (vault v1)

Status: **approved by the owner (2026-12-07).** Built in the API and the app (branch `feat/vault-transfer`).

The *Flat info* tab (internally: the vault) holds the Wi-Fi details, door codes and contacts. It lives only on members' devices. This document covers the one job the server has: **passing a copy to another flatmate without being able to read it.**

## Principles

- **The invitation code is the flat's key** (owner, 2026-12-07). Phones turn the code into two values: a *join value* that the server sees, and a *flat key K* that never leaves the phone. The server never gets the code itself.
- **K goes into every encryption key.** So a server that swaps public keys or invents requests and envelopes gets nothing it can read, and phones throw away anything that doesn't open with K.
- **The address is a clue, not a key** (owner, 2026-12-04). The requester types it when asking (it is not kept in the flat info), and the approving flatmate reads it as plain text next to the requester's name and decides. The app doesn't compare it (spellings differ) and it plays no part in any key. It travels encrypted.
- **A person approves every new device.** Later updates go out automatically, but only to devices that a flatmate approved. That list lives inside the encrypted flat info, not on the server.
- **Only transmitted encrypted, and only briefly.** The server handles join values, public keys and ciphertext, and deletes ciphertext within a day.
- **Keep it simple.** Argon2id, X25519, HKDF and AES-256-GCM from the Dart `cryptography` package. No signatures, ratchets or key history.

## Threat model

| Who | What they have | What they get |
|---|---|---|
| A database dump | Join lookups (HMAC with the server's secret), public keys, ciphertext from the last day | Nothing readable. Guessing the code needs the server's secret *and* the Argon2id search below. |
| Someone with the invitation code only (an old group chat, a former flatmate) | Can join, knows K | Can ask for the flat info. Gets it only if a flatmate taps *Send* on a card showing their name and the address they typed. Can't open anyone else's envelopes, because those are sealed to device keys. Copies they send are ignored, because devices only take copies from devices on their trusted list (see "Whose copies a device takes"). A new device that has no copy yet doesn't take its first one on its own: it shows whose device sent it ("Jonas sent you the flat info. Is Jonas one of your flatmates?") and takes it only after a tap. A code holder who joined as a visible member and runs a modified app could still answer first, and could rename themselves to a flatmate's name (every member can edit names; the audit log records it). Members see each other in the app; remove strangers and rotate the code. |
| The server, run maliciously or hacked | Join values, everything in transit | **Can't read the flat info.** It can't make or open anything without K. To get K it would have to guess the code from a join value: 2⁴¹ codes, each costing one Argon2id run (64 MiB, about 0.14 s on a laptop core), about **5,000 CPU-years on average**. Big clusters cut that down, so this is *expensive*, not *impossible*. It can still block or delete transfers. |
| The server **and** the code | Everything | Everything. **Accepted risk.** If the code may have leaked, rotate it (see below). |
| The web app, when the server is malicious | The server delivers the web app's code | Everything that browser shows. No protocol can fix this. The tab says so on the web. |

## Keys

| Key | Lifetime | Where |
|---|---|---|
| **Flat key K** | Until the code is rotated | Secure storage, on every phone that knows the code |
| **Device key** `(d, D)`, X25519 | Made the first time a device needs the flat info, kept until the member leaves. It can simply be regenerated, for example after a reinstall (a flatmate then approves it again). | Private part in secure storage. Public part registered on the server, one per member token. |
| **Sender key** `(e, E)` | The sender's own device key `(d, D)` | Not a separate key: using the device key lets the receiver see which device sent a message |

### From the code to K

```
code   = normalise(typed)            lowercase, split on anything that isn't a-z, exactly 4 words
                                     from the list, joined with "-"
seed   = Argon2id(code, salt = "flatzhare/v1/invite", m = 64 MiB, t = 3, p = 1, 32 bytes)
join   = HKDF(seed, info = "flatzhare/v1/join")       → sent to the server (base64url)
K      = HKDF(seed, info = "flatzhare/v1/flat-key")   → stays on the phone
lookup = HMAC-SHA256(server secret, join)              → what the server stores to find the flat
```

The salt is fixed because a joining phone doesn't know the flat yet. Argon2id runs once per create, join or rotation. Phones need well under a second. On the web the pure-Dart version may be slow, so if it takes more than about 3 s there we use a WebAssembly Argon2 build with the same output. While it runs, the app shows a progress indicator with a short text ("Securing the invitation code…"). On the web the work runs in a Web Worker, because a busy main thread would freeze the indicator.

### Sealing

Everything sent between devices uses one function, `seal(P, purpose, ids, plaintext)` for the recipient's public key `P`:

```
(e, E) = the sender's device key (d, D)
key    = HKDF(ikm = X25519(e, P), salt = K, info = "flatzhare/v1/" ‖ purpose ‖ ids)
box    = nonce ‖ AES-256-GCM(key, nonce, plaintext, aad = E ‖ P)       random 12-byte nonce
send     {ephemeral: E, box}
```

`E` is the sender's device key, not a fresh one, so the receiver knows which device sealed the message. A device only takes the flat info from devices it trusts (below), and a request's address boxes must be sealed with the requesting device's own key (`ephemeral == pubkey`), so the server can't move a box from one request to another. Two devices reuse the same pair key for many messages; that is safe because every message has its own random 96-bit nonce (far below the 2³² messages per key where GCM nonces start to collide).

`HKDF` = HKDF-SHA256 with 32-byte output; it has no salt unless one is given. `‖` joins bytes; ids are their UTF-8 bytes, and public keys are their 32 raw bytes. Binary values go over the API as base64.

| purpose | ids | plaintext |
|---|---|---|
| `address` | `flat_id ‖ requester member_id ‖ holder device_id` | the address as typed |
| `info` | `flat_id ‖ recipient device_id` | the flat info JSON |

## Joining and the invitation code

- **Create:** the phone (or the web app in the browser) picks the 4 words from the EFF short list (bundled in the app) with a secure random generator, computes `join` and K, and sends `join` with the flat name. The server answers 409 in the very unlikely case that the lookup is taken, and the phone picks new words. **The server never sees the code**, so the current server-side reservation (`POST /flats/code`) goes away.
- **Join:** the phone sends `join` and the display name. Rate limits stay as they are (per IP and per flat).
- **Phones keep the code** in secure storage (on the web: browser storage) to show it on the invite screen. The server no longer stores a sealed copy. This replaces part of PR #13.
- **The link puts the code after `#`:** `https://<host>/join#tulip-otter-maple-crane`. Browsers never send the part after `#` to the server, so the code stays out of its logs. The apps read it the same way.

## The flow: a new member or a new device

```
New device (D)                         Server                          Flatmate's device (H)
──────────────                         ──────                          ─────────────────────
knows K (typed the code)
types the address
PUT /vault/device {D} ───────────────▶ stores D
GET /vault/devices ──────────────────▶ device keys of members
for each other device H:
  seal(H, "address", …, typed address)
POST /vault/requests {boxes} ────────▶ stores it (24 h)
                                       bumps scope "vault" ──────────▶ sees it on the next poll
                                                                       opens its box with h and K
                                                                       (doesn't open → dropped)
                                                                       card:
                                                                         "Jonas asks for the flat info
                                                                          Address: «Bahnhofstr 12a»
                                                                          Ours:    «Bahnhofstr. 12a»
                                                                          Device: 3F9A C21B"
                                                                         [Decline]  [Send]
                                                                       on Send: adds D to the trusted
                                                                       devices, then sends the info to
                                                                       D and to every trusted device
                                       stores them, closes ◀────────── POST /vault/envelopes
                                       the request
sees it on the next poll ◀──────────── GET /vault/envelopes
opens it with d and K, merges,
DELETE /vault/envelopes/{id} ────────▶ deletes it
```

### Details

- **The address check is done by a person.** The card shows the address exactly as typed and asks "Is that your flat's address?", plus a short fingerprint of D (first 4 bytes of SHA-256, in hex). The app never declines on its own.
- **The first flatmate** has nobody to ask. Their device adds its own key as the first trusted device when they first add something.
- **The flat info JSON** is the export format from PR #12, plus the current code and the trusted devices:
  `{"format":"flatzhare-info","version":1,"code":"…","code_rev":…,"devices":[{"pubkey":"…","member_id":"…","removed":false}],"entries":[…]}`.
  Entries merge one by one (newest wins); tombstones are included, so deletions spread too. Devices merge by public key; `removed: true` wins. `code_rev` is the revision of `code`: a device takes the code (and switches to its K) only when `code_rev` is higher than the one it knows, so two rotations racing each other can't move it back to an older code.
- **Limits:** one open request per device (a new one replaces it), 10 requests per member per hour, a box ≤ 1 KB for `address` and ≤ 256 KB for `info`. Ciphertext is deleted once the recipient has opened it, when a request is declined or cancelled, when the device gets a new key, or after 24 h.

## Keeping copies up to date (owner: automatic for known members)

1. **Push:** when a member changes the info (an entry, an approval or a removal), their device seals the new info to **every trusted device** and posts the envelopes.
2. **Missed it:** a device that is on the trusted list, with at least one other trusted device, asks on its own every 6 hours (no button; the tab shows a quiet "syncs on its own" note). It sends a request with no address boxes. Any flatmate's device that has the requester's key in its trusted list answers **without a tap**. A key that isn't on the list always needs a person.
3. Export and import of the info as a plain JSON file (a backup, or moving flats) live in the settings, not in the tab.
4. The receiver merges entry by entry, so it doesn't matter which flatmate answers.

Because the trusted list travels inside the encrypted info, the server can't add anyone to it.

### Whose copies a device takes

Anyone who knows the code knows K and could seal something to a device. So a device takes a copy only when:

1. the sender (`E`) is on its own trusted list, **or**
2. the device has no copy that links it to the flat yet (it's not trusted, or it's the only trusted device), it has its own open or answered request, the copy itself lists both the sender and this device as trusted, the sender is a registered device of a current member, **and the person on this device confirms the sender**. The tab shows a card with the sender's member name and the number of entries; nothing is merged until they tap *Take it*. *Not my flatmate* deletes that envelope and, once no other copy waits, closes the request so they can ask again. While a copy waits, the device keeps its answered request, so the copy still counts as asked for.

Everything else is left on the server and expires after a day. Copies are tried again in a loop, so a copy from a sender that becomes known through another copy is still taken: after the person takes one first copy, any other waiting copy from a device that copy trusts is merged on its own. Case 2 is the one place where a device trusts a sender it doesn't know yet, and only with a person's OK; see the threat model.

## Rotating the invitation code

Any member can rotate (for example after someone moves out, or if the link ended up somewhere it shouldn't).

1. Their phone picks new words, computes the new `join` and K′, and calls `PUT /flat/code {join}`. The server swaps the lookup and bumps `code_rev`. Old invite links stop working.
2. The phone pushes the info with the new code to every trusted device, **sealed with the old K** this one time (the receivers don't have K′ yet). Each receiver takes the code from it and switches to K′.
3. A device that missed this sees that `code_rev` changed and asks its member to type the new code (a flatmate can share it). This is the same as for a new member.

Removing a member marks their devices `removed` in the info and suggests rotating the code. Only a rotation shuts them out completely, because until then they still know K.

## API (`/v1`, all with the member token)

`contract/openapi.yaml` (tag `vault`) is the source of truth; this is the overview.

| Call | Body / answer | Notes |
|---|---|---|
| `POST /flats` | `{name, join, member_name}` → `201` | `409` if the lookup is taken |
| `POST /join` | `{join, name}` → member token | The code itself is never sent |
| `PUT /flat/code` | `{join}` → `{code_rev}` | Rotation |
| `PUT /vault/device` | `{pubkey}` → `{device_id}` | Registers or replaces this token's device key. The same key returns the same id; a new key drops everything sealed to the old one. `409 key_taken` if another device has it. |
| `GET /vault/devices` | → `{devices: [{device_id, member_id, pubkey}]}` | Leaves out your own device |
| `POST /vault/requests` | `{boxes: [{device_id, ephemeral, box}]}` → `201 {id, expires_at}` | From your registered device (`409 no_device` otherwise). `boxes` is empty for *Get latest*. `429` after 10 per hour. |
| `GET /vault/requests` | → `{requests: [{id, member_id, device_id, pubkey, status, closed_by, ephemeral, box, created_at, expires_at}]}` | Open requests of other devices, each with only the box sealed to your key (or null), plus your own request in any status (`open`, `answered`, `declined`) so the requester sees the outcome |
| `POST /vault/requests/{id}/decline` | → `204` | `409 own_request` / `request_closed` |
| `DELETE /vault/requests/{id}` | → `204` | The requester cancels, or clears it after the outcome |
| `POST /vault/envelopes` | `{request_id?, envelopes: [{device_id, ephemeral, box}]}` → `204` | Push or answer. With `request_id`, an open request closes as `answered`; later answers still deliver. The server keeps the newest 5 envelopes per sender and recipient device, so nobody can flood a device. |
| `GET /vault/envelopes` | → `{envelopes: [{id, from_member_id, ephemeral, box, created_at}]}` | Only those for your device |
| `DELETE /vault/envelopes/{id}` | → `204` | After opening |

Polling uses the existing `GET /flat/changes` with a new scope `vault`. `code_rev` is part of the flat state. Removing a member or leaving the flat deletes their device keys on the server.

Tables: `flats.join_lookup` and `flats.code_rev` (replacing `code_hash` and `code_sealed`) · `vault_devices(id, flat_id, member_id, token_hash, pubkey, created_at)` (one per member token) · `vault_requests(id, flat_id, device_id, status, closed_by, created_at, expires_at)` · `vault_request_boxes(request_id, device_id, ephemeral, box)` · `vault_envelopes(id, device_id, from_member_id, ephemeral, box, created_at, expires_at)`.

## Test vectors

Produced by [`tools/vault_vectors.py`](tools/vault_vectors.py) (Python `cryptography` and `argon2-cffi`). The Dart code must reproduce every line. Values are hex unless stated otherwise; public keys inside the JSON are base64url without padding, as in the API. The fixed keys, nonces and server secret are for the vectors only; real runs use `Random.secure()`.

```
typed code:           ' Tulip  Otter-maple CRANE '
code:                 tulip-otter-maple-crane
Argon2id seed:        7002b17804da80d86f4a44594873a4556b04c718eb0fd850f8ecdf1659c86d35
join:                 940026df0220bace6da6677691985e27f8b8617c65d83b5be151c66663e4e852
join (base64url):     lAAm3wIgus5tpmd2kZheJ_i4YXxl2Dtb4VHGZmPk6FI
K:                    c9384d4b4da9fa127b07163e5e11e7a575f558bb4f21f799ddbf6242854cbcfd
server secret:        c8c9cacbcccdcecfd0d1d2d3d4d5d6d7d8d9dadbdcdddedfe0e1e2e3e4e5e6e7
lookup:               a5fbb54337be291f547e2117faa7aca95e7cddb86f2765e62332a4191674b611
flat_id:              01M8Y52BQA6WRBME7GZNTKF1XN
requester member_id:  01M8Z0NCXG8XADVWFDY524902P
holder device_id:     01M8Z1DEV1CE00000000000000
new device_id:        01M8Z2DEV1CE00000000000000
holder private h:     4142434445464748494a4b4c4d4e4f505152535455565758595a5b5c5d5e5f60
holder public H:      64b101b1d0be5a8704bd078f9895001fc03e8e9f9522f188dd128d9846d48466
new private d:        0102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f20
new public D:         07a37cbc142093c8b755dc1b10e86cb426374ad16aa853ed0bdfc0b2b86d1c7c
D fingerprint:        AAA8FFF7
typed address:        Bahnhofstr. 12a
address sender e:     2122232425262728292a2b2c2d2e2f303132333435363738393a3b3c3d3e3f40
address sender E:     5869aff450549732cbaaed5e5df9b30a6da31cb0e5742bad5ad4a1a768f1a67b
X25519(e, H):         b6ddcb217f2edb78fe01f0d967925f1e3fda132789e4566ddc2abcd3e2fd9526
address key:          83fa3a02a78df01655fcceeded34aabf3184f9121a9ca548a0c5a92ccbac541c
address box:          6465666768696a6b6c6d6e6fcc9f8a43c426ed3ec5f8f7e816c6d1928765f77064f2981e4f3393cafc24a4
info sender e:        6162636465666768696a6b6c6d6e6f707172737475767778797a7b7c7d7e7f80
info sender E:        244fe3b963e899dd295baffce248d3530f3a9a7479ba063002680ebfe7adad49
X25519(e, D):         f14f39609e38389ffdbbd30e7f789ef10ba2d111f891063485de45fcb2700f58
info key:             4153cb4cc49a60534ec3539e203e7032af86bf3fc3f1584911be7caf31e189eb
payload (UTF-8):      {"format":"flatzhare-info","version":1,"code":"tulip-otter-maple-crane","code_rev":2,"devices":[{"pubkey":"B6N8vBQgk8i3VdwbEOhstCY3StFqqFPtC9_AsrhtHHw","member_id":"01M8Z0NCXG8XADVWFDY524902P","removed":false}],"entries":[]}
info box:             8c8d8e8f9091929394959697d8e3451438d52cb316d84738ae1ff269c9c3bb8311f1138cd5fc827dc693b6a77f2eb9fd2603d4d095678008b8bd5367e5acf1ef61585e43183b4fcdbec94da3f9eb2fd970ec792d7a2f5d5feb61b778ae4731a339dbffc7901a76aebdcc0a8f6831caea96836eff8c2527a27ca5f2f251048317da118b06d089d224c20950b5e911037184c7946262ff52a5e54931ad137b8654248bd3a9645f052793a4740ec049cb6222b3c211ebb49bc823af9bf972b695aa04f80ea1ea0a0b1bf14648580dc65711640dca4ad32add5f6c640aae4d517d946c7ae24c56d8a793cf9ec759f4e107b26465158b2c94aaa53569a482
```
