// Checks the vendored hash-wasm Argon2id against the protocol's test vector
// (docs/PROTOCOL-vault.md), with the settings the web worker uses. CI runs it
// with Node: `node tool/check_hash_wasm.cjs`.
const { argon2id } = require('../web/vendor/hash-wasm/argon2.umd.min.js');

const expected =
  '7002b17804da80d86f4a44594873a4556b04c718eb0fd850f8ecdf1659c86d35';

argon2id({
  password: 'tulip-otter-maple-crane',
  salt: 'flatzhare/v1/invite',
  parallelism: 1,
  iterations: 3,
  memorySize: 65536,
  hashLength: 32,
  outputType: 'hex',
}).then((seed) => {
  if (seed !== expected) {
    console.error(`hash-wasm seed ${seed} does not match the test vector`);
    process.exit(1);
  }
  console.log('hash-wasm matches the test vector');
});
