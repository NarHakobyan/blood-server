# Sign access tokens with EdDSA

The NestJS boilerplate this comes from signs its tokens with RS256. Blood has no public RSA signing, and writing our own would mean handling a private key in code nobody has reviewed. We use EdDSA (Ed25519) instead, which Blood's `jwt` package supports. It keeps what mattered about RS256: other services can verify a token with the public key alone.

## Consequences

- Keys, tokens and anything that verifies them can't be carried over from the NestJS version. The same goes for passwords: they're hashed with Argon2id here, not bcrypt.
- Blood's cryptography is unaudited, whichever algorithm we pick, and so is its connection to [AWS-LC](0003-use-aws-lc-for-cryptography.md). This stays an experiment until that changes.
