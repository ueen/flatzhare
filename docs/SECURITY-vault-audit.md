# Flat info (vault) security review

Reviewed on 2026-12-10, against `docs/PROTOCOL-vault.md`, `app/lib/features/info/` and the
vault part of `api/index.php`. This is an internal review, not an independent audit.

## The question

The flat info will hold things like the Wi-Fi password, door codes and probably the login for
the flat's shared bank account. Nobody is likely to target one flat share on purpose, but a leak
would still be bad. How well is it protected in practice?

## Short answer

**Well against the server and against outsiders. Weaker against anyone who has the
invitation code, and against attacks on the web app itself.**

- Someone who **hacks or runs the server** sees only ciphertext, public keys and join values.
  Reading the flat info would take guessing the 4-word code: 2⁴¹ codes, each costing one
  Argon2id run (64 MiB). That is about 5,000 CPU-years on average. A big cluster makes it
  cheaper, but it stays out of reach for an attacker with no particular interest in one flat.
- An **outsider with no code** gets nothing. The join endpoint is rate limited, and guessing the
  code online is hopeless.
- **Anyone with the code** (an old group chat, a former flatmate) can join the flat. They can't
  get the flat info without a flatmate tapping *Send*, and a new device asks its person before
  it takes a first copy from anyone (H1 below).
- The **weak points are the code and the devices**, not the cryptography. Treat the code like
  a house key: rotate it when someone moves out or when it may have leaked.

## What's good

- Standard, well-reviewed primitives from the Dart `cryptography` package: Argon2id, X25519,
  HKDF-SHA256, AES-256-GCM. No home-made crypto.
- The server never sees the code. The app derives `join` on the device and sends only that.
  The server stores `HMAC(server secret, join)`, so even a database dump needs `code.key` *and*
  the Argon2id search.
- Every message key mixes in both the device key exchange **and** K. A server that knows K
  still can't open envelopes without a device's private key, and a server that swaps keys
  still doesn't know K.
- The AAD binds each box to sender and recipient key, and the HKDF info binds it to flat,
  purpose and device ids. A box can't be replayed into another context.
- The trusted device list travels **inside** the encrypted info, so the server can't add a
  device to it.
- Short-lived ciphertext on the server (deleted when fetched, or after 24 h), size limits, and
  strict base64 checks on keys and boxes.
- `code_rev` only goes up, so a stale rotation can't move a device back to an old code.

## Findings

| # | Severity | Finding | Status |
|---|---|---|---|
| H1 | High | Any code holder could push a forged copy of the flat info | **Fixed**; first copy needs a person's OK |
| M1 | Medium | The web app shares the `ueen.github.io` origin | Open: recommendation |
| M2 | Medium | Web app supply chain (Pages build, CDN for the Flutter engine) | Partly fixed: no CDN, CSP |
| M3 | Medium | Former members keep their copy and K until the code is rotated | By design, documented |
| L1 | Low | Backup export is plaintext JSON | Warned in the UI, open |
| L2 | Low | Envelope flooding | **Fixed** in this branch (cap of 5 per sender) |
| L3 | Low | Device fingerprint is 32 bits | Open: recommendation |
| L4 | Low | No app lock | Open: recommendation |
| L5 | Low | Copying an entry puts the secret on the clipboard | Accepted |

### H1: forged copies from a code holder (fixed)

**Before:** envelopes used a fresh sender key, so a receiving device couldn't tell who sent one.
Anyone with the code knows K, and every device's public key is listed by the server, so a code
holder could seal a "flat info" to every device. Receivers merged it: the attacker could add
their own device to the trusted list (and then get every future change automatically), replace
entries, or push a new code.

**Fix:** the sender now seals with its own device key, so `E` identifies the sending device. A
device takes a copy only from a device on its trusted list. The one exception is a device that
has no linked copy yet and has its own open request: it takes a copy whose sender is a
registered member device and which lists both the sender and itself as trusted. Address boxes
in a request must be sealed with the requester's own key, so the server can't move a box to
another request. Tests in `app/test/features/info/vault_sync_test.dart` cover each case and
fail on the old code.

**This changes the protocol the owner approved on 2026-12-07** (the sender key is no longer
fresh per message). The envelope format and the test vectors stay the same. The owner approved
the change on 2026-12-10.

**First copy, confirmed by hand (2026-12-10):** a new device used to trust the first member
device that answered its request (trust on first use). A code holder who had joined as a
member, ran a modified app, and was quicker than the real flatmates could hand a new device a
forged copy, and that device would then spread the forged trust entry. Now the new device
shows the sender's member name ("Jonas sent you the flat info. Is Jonas one of your
flatmates?") and merges nothing until the person taps *Take it*. *Not my flatmate* drops the
copy. Tests: `a first copy from a code holder is dropped when refused` and `a first copy waits
for an OK across refreshes`.

**What remains:** the name comes from the member list, and every member can rename anyone, so
an attacker could take a flatmate's name (the audit log shows it). The person also has to
read the card rather than tap through. Signing trust entries (Ed25519) would close this fully;
not worth the complexity for now.

### M1: shared web origin

The web app runs at `https://ueen.github.io/flatzhare`. Browsers treat every Pages site under
`ueen.github.io` as **one origin**. On the web, the member token, K, the device private key and
the flat info all live in `localStorage` (flutter_secure_storage encrypts it, but the key is in
the same storage). Any script on any other `ueen.github.io/...` page could read them.

**Recommendation:** serve the web app from its own subdomain (e.g. `flat.u4n.de`, or a custom
domain on Pages) before many people use it, and set `cors_origin` to that. Until then, don't
publish other Pages sites under the account with third-party scripts.

### M2: web app supply chain

Whoever can change the Pages build (a GitHub account takeover, a malicious dependency, a
compromised Action) can ship a web app that sends the flat info elsewhere. Flutter also loads
CanvasKit from Google's CDN by default. This is true of every web app; the phone apps are less
exposed because a store update takes longer and is signed.

**Recommendations:**
- 2FA on the GitHub account (and a hardware key if possible).
- ~~Build with `--no-web-resources-cdn` so the whole app comes from one place.~~ Done: CI and
  the Pages build use it.
- ~~Add a Content-Security-Policy.~~ Done as a `<meta>` tag in `app/web/index.html` (Pages
  can't send headers): scripts only from the app's origin plus `'wasm-unsafe-eval'`.
  `connect-src` allows any `https:` host, not only the API, because the app can talk to
  self-hosted servers. Roboto is bundled; only Flutter's fallback fonts (emoji, scripts
  other than Latin, Greek and Cyrillic) still come from `fonts.gstatic.com` when needed.
- Pin Action versions to commit hashes.

The flat info tab already says that the web is the weaker option.

### M3: former members

A member who leaves keeps whatever copy their device had, and knows K until the code is
rotated. That can't be undone by cryptography. The app suggests rotating the code when a member
is removed. **After someone moves out, rotate the code and change the passwords that matter**
(the bank login first).

### L1: plaintext backup

*Settings → Backup* writes the whole flat, including the flat info, as plain JSON. The screen
warns about it. Optional improvement: a passphrase that encrypts the file (Argon2id + AES-GCM,
the same building blocks).

### L3: short fingerprint

The approval card shows 4 bytes of SHA-256 of the device key. A matching fake would need about
2³² tries, which is cheap, but the attacker also needs K for the address box to open at all, so
the fingerprint is a secondary check. Showing 6 to 8 bytes would cost little.

### L4: no app lock

Anyone holding an unlocked phone can open the flat info. An optional biometric or PIN lock for
the tab (via `local_auth`) would help on shared or lost devices.

### L5: clipboard

Copying an entry puts it on the system clipboard, where other apps may read it. Accepted for
convenience. Android 13+ and iOS show a notice when an app reads it.

## What to tell flatmates

- The invitation code is the key to the flat. Share it only in a private chat with the
  flatmates.
- When someone moves out: remove them, rotate the code, and change the important passwords.
- Use the phone app rather than the web app for the flat info if you can.
- Exported backups are not encrypted. Keep them somewhere private.
