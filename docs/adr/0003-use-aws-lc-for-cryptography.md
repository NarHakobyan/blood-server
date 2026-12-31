# Use AWS-LC for cryptography

Since Blood 0.0.27, its packages only say that they need `crypto.Crypto` or `tls.Tls`, and the program chooses what provides them. We chose AWS-LC, through `crypto.awslc` and `tls.awslc`, for password hashes, access tokens, signing in to the database and TLS. It's a widely used library, while the other choice is Blood's own code, which is unaudited. The choice is made once, in `Cryptography` in `src/app_module.blood`. The framework doesn't make it for anyone.

## Considered options

- **Blood's own `crypto.Unaudited` and `tls.Unaudited`:** nothing to download, no C code, and signing in took 10 to 11 ms on an Apple silicon Mac instead of 14 to 15. But private keys and passwords would go through code that says itself it isn't for production.

## Consequences

- The Blood packages around AWS-LC are unaudited too, so this stays an experiment.
- Building for a platform downloads its library once, checked against a fixed hash. `blood pkg fetch` does that ahead of time. Platforms without one, such as Linux with musl, can't build the server.
- The server is 1.5 MB larger, and Blood runs the tests in `src/` every time instead of remembering their results.
- Signatures for S3 and plain hashes still come from `std.crypto`.
