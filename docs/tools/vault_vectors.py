"""Test vectors for docs/PROTOCOL-vault.md (fixed keys and nonces, never use them for real).

Run: python3 -m venv v && v/bin/pip install cryptography argon2-cffi && v/bin/python -I vault_vectors.py
"""
import base64
import hashlib
import hmac
import json
import re

from argon2.low_level import Type, hash_secret_raw
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric.x25519 import X25519PrivateKey, X25519PublicKey
from cryptography.hazmat.primitives.ciphers.aead import AESGCM
from cryptography.hazmat.primitives.kdf.hkdf import HKDF


def normalise(code: str) -> str:
    return '-'.join(w for w in re.split(r'[^a-z]+', code.lower()) if w)


def hkdf(ikm: bytes, info: bytes, salt=None) -> bytes:
    return HKDF(algorithm=hashes.SHA256(), length=32, salt=salt, info=info).derive(ikm)


def pair(seed: int):
    priv = bytes(range(seed, seed + 32))
    pub = X25519PrivateKey.from_private_bytes(priv).public_key().public_bytes(
        serialization.Encoding.Raw, serialization.PublicFormat.Raw)
    return priv, pub


def dh(priv: bytes, pub: bytes) -> bytes:
    return X25519PrivateKey.from_private_bytes(priv).exchange(X25519PublicKey.from_public_bytes(pub))


def seal(k_flat: bytes, e_priv: bytes, e_pub: bytes, to: bytes, info: bytes, nonce: bytes,
         plaintext: bytes):
    shared = dh(e_priv, to)
    key = hkdf(shared, info, salt=k_flat)
    return shared, key, nonce + AESGCM(key).encrypt(nonce, plaintext, e_pub + to)


h = bytes.hex
flat_id = '01M8Y52BQA6WRBME7GZNTKF1XN'
requester_id = '01M8Z0NCXG8XADVWFDY524902P'
holder_device = '01M8Z1DEV1CE00000000000000'
new_device = '01M8Z2DEV1CE00000000000000'
server_secret = bytes(range(200, 232))
typed_code = ' Tulip  Otter-maple CRANE '
typed_address = 'Bahnhofstr. 12a'

# From the code to K.
code = normalise(typed_code)
seed = hash_secret_raw(code.encode(), b'flatzhare/v1/invite', time_cost=3, memory_cost=65536,
                       parallelism=1, hash_len=32, type=Type.ID)
join = hkdf(seed, b'flatzhare/v1/join')
k_flat = hkdf(seed, b'flatzhare/v1/flat-key')
lookup = hmac.new(server_secret, join, hashlib.sha256).digest()

h_priv, H = pair(65)   # a flatmate's device key
d_priv, D = pair(1)    # the new device's key
e1_priv, E1 = pair(33)  # sender key for the address box
e2_priv, E2 = pair(97)  # sender key for the info envelope

# The new device seals the typed address to the flatmate's device.
s1, k1, box1 = seal(k_flat, e1_priv, E1, H,
                    b'flatzhare/v1/address' + flat_id.encode() + requester_id.encode()
                    + holder_device.encode(),
                    bytes(range(100, 112)), typed_address.encode())

# The flatmate seals the flat info to the new device.
payload = json.dumps({
    'format': 'flatzhare-info', 'version': 1, 'address': typed_address,
    'address_updated_at': 1765065600000, 'code': code, 'code_rev': 2,
    'devices': [{'pubkey': base64.urlsafe_b64encode(D).decode().rstrip('='), 'member_id': requester_id,
                 'removed': False}],
    'entries': [],
}, separators=(',', ':')).encode()
s2, k2, box2 = seal(k_flat, e2_priv, E2, D,
                    b'flatzhare/v1/info' + flat_id.encode() + new_device.encode(),
                    bytes(range(140, 152)), payload)

for name, v in [
    ('typed code', repr(typed_code)), ('code', code),
    ('Argon2id seed', h(seed)), ('join', h(join)),
    ('join (base64url)', base64.urlsafe_b64encode(join).decode().rstrip('=')),
    ('K', h(k_flat)), ('server secret', h(server_secret)), ('lookup', h(lookup)),
    ('flat_id', flat_id), ('requester member_id', requester_id),
    ('holder device_id', holder_device), ('new device_id', new_device),
    ('holder private h', h(h_priv)), ('holder public H', h(H)),
    ('new private d', h(d_priv)), ('new public D', h(D)),
    ('D fingerprint', hashlib.sha256(D).hexdigest()[:8].upper()),
    ('typed address', typed_address),
    ('address sender e', h(e1_priv)), ('address sender E', h(E1)),
    ('X25519(e, H)', h(s1)), ('address key', h(k1)), ('address box', h(box1)),
    ('info sender e', h(e2_priv)), ('info sender E', h(E2)),
    ('X25519(e, D)', h(s2)), ('info key', h(k2)),
    ('payload (UTF-8)', payload.decode()), ('info box', h(box2)),
]:
    print(f'{name + ":":<22}{v}')
