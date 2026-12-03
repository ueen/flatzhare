"""Test vectors for docs/PROTOCOL-vault.md (fixed keys and nonces, never use them for real).

Run: python3 -m venv v && v/bin/pip install cryptography && v/bin/python -I vault_vectors.py
"""
import json

from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric.x25519 import X25519PrivateKey
from cryptography.hazmat.primitives.ciphers.aead import AESGCM
from cryptography.hazmat.primitives.kdf.hkdf import HKDF


def hkdf(ikm: bytes, info: bytes) -> bytes:
    return HKDF(algorithm=hashes.SHA256(), length=32, salt=None, info=info).derive(ikm)


def pair(seed: int):
    priv = bytes(range(seed, seed + 32))
    pub = X25519PrivateKey.from_private_bytes(priv).public_key().public_bytes(
        serialization.Encoding.Raw, serialization.PublicFormat.Raw)
    return priv, pub


def x(priv: bytes, pub_of: bytes) -> bytes:
    other = X25519PrivateKey.from_private_bytes(pub_of).public_key()
    return X25519PrivateKey.from_private_bytes(priv).exchange(other)


h = bytes.hex
flat_id = '01M8Y52BQA6WRBME7GZNTKF1XN'
member_id = '01M8Z0NCXG8XADVWFDY524902P'
device_id = '01M8Z1DEV1CE00000000000000'
request_id = '01M90000000000000000000000'
typed = 'Bahnhofstr. 12a'

h_priv, H = pair(65)   # a holder's device key
r_priv, R = pair(1)    # the requester's one-time key
e_priv, E = pair(33)   # the sender's one-time key

# Request: the typed address, sealed to one holder device.
s1 = x(r_priv, h_priv)
k1 = hkdf(s1, b'flatzhare/v1/address' + flat_id.encode() + member_id.encode() + device_id.encode())
n1 = bytes(range(100, 112))
box1 = n1 + AESGCM(k1).encrypt(n1, typed.encode(), R + H)

# Envelope: the flat info, sealed to the requester's one-time key.
s2 = x(e_priv, r_priv)
k2 = hkdf(s2, b'flatzhare/v1/envelope' + request_id.encode())
payload = json.dumps({'format': 'flatzhare-info', 'version': 1, 'address': typed,
                      'entries': []}, separators=(',', ':')).encode()
n2 = bytes(range(200, 212))
box2 = n2 + AESGCM(k2).encrypt(n2, payload, E + R)

for name, v in [
    ('flat_id', flat_id), ('member_id', member_id), ('device_id', device_id),
    ('request_id', request_id), ('typed address', typed),
    ('holder private h', h(h_priv)), ('holder public H', h(H)),
    ('requester private r', h(r_priv)), ('requester public R', h(R)),
    ('X25519(r, H)', h(s1)), ('address key', h(k1)),
    ('address nonce', h(n1)), ('address box', h(box1)),
    ('sender private e', h(e_priv)), ('sender public E', h(E)),
    ('X25519(e, R)', h(s2)), ('envelope key', h(k2)),
    ('payload (UTF-8)', payload.decode()), ('envelope nonce', h(n2)), ('envelope box', h(box2)),
]:
    print(f'{name + ":":<21}{v}')
