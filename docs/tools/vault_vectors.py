"""Test vectors for docs/PROTOCOL-vault.md (fixed keys and nonces)."""
import json
import re
import unicodedata

from argon2.low_level import Type, hash_secret_raw
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric.x25519 import X25519PrivateKey
from cryptography.hazmat.primitives.ciphers.aead import AESGCM
from cryptography.hazmat.primitives.kdf.hkdf import HKDF


def normalise(a: str) -> str:
    a = a.lower().replace('ß', 'ss')
    a = ''.join(c if (unicodedata.category(c)[0] in 'LN' or c.isspace()) else ' ' for c in a)
    return re.sub(r'\s+', ' ', a).strip()


def hkdf(ikm: bytes, salt: bytes, info: bytes) -> bytes:
    return HKDF(algorithm=hashes.SHA256(), length=32, salt=salt, info=info).derive(ikm)


def raw(pub) -> bytes:
    return pub.public_bytes(serialization.Encoding.Raw, serialization.PublicFormat.Raw)


h = bytes.hex
flat_id = '01M8Y52BQA6WRBME7GZNTKF1XN'
member_id = '01M8Z0NCXG8XADVWFDY524902P'
request_id = '01M90000000000000000000000'
typed = 'Bahnhofstr. 12a'
norm = normalise(typed)

k = hash_secret_raw(norm.encode(), ('flatzhare/' + flat_id).encode(), time_cost=2,
                    memory_cost=19456, parallelism=1, hash_len=32, type=Type.ID)
ka = hkdf(k, b'', b'flatzhare/v1/address')

r = X25519PrivateKey.from_private_bytes(bytes(range(1, 33)))
R = raw(r.public_key())
n1 = bytes(range(100, 112))
aad1 = b'flatzhare/v1/request' + flat_id.encode() + member_id.encode() + R
box1 = n1 + AESGCM(ka).encrypt(n1, typed.encode(), aad1)

e = X25519PrivateKey.from_private_bytes(bytes(range(33, 65)))
E = raw(e.public_key())
shared = e.exchange(X25519PrivateKey.from_private_bytes(bytes(range(1, 33))).public_key())
ke = hkdf(shared, k, b'flatzhare/v1/envelope' + request_id.encode())
payload = json.dumps({'format': 'flatzhare-info', 'version': 1, 'address': typed,
                      'entries': []}, separators=(',', ':')).encode()
n2 = bytes(range(200, 212))
box2 = n2 + AESGCM(ke).encrypt(n2, payload, E + R)

for name, v in [
    ('typed address', typed), ('normalised', norm), ('flat_id', flat_id),
    ('member_id', member_id), ('request_id', request_id),
    ('K = Argon2id', h(k)), ('Ka', h(ka)),
    ('requester private r', h(bytes(range(1, 33)))), ('requester public R', h(R)),
    ('address nonce', h(n1)), ('address_box', h(box1)),
    ('ephemeral private e', h(bytes(range(33, 65)))), ('ephemeral public E', h(E)),
    ('X25519(e, R)', h(shared)), ('envelope key', h(ke)),
    ('payload', payload.decode()), ('envelope nonce', h(n2)), ('envelope box', h(box2)),
]:
    print(f'{name}: {v}')
