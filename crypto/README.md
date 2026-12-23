# crypto

SHA-256, HMAC-SHA-256, PBKDF2 and Base64 in pure Canon.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#crypto).

## Example

```canon,run
Base64 * Digest * Hmac * HmacKey * HmacMessage * Octets * Sha256 * Text <- crypto

Stdout => Run {
    Text("abc")
        -> Octets
        -> Digest
        -> Sha256
        -> Octets
        -> Base64
        -> print(Stdout)
    Text("key")
        -> Octets
        -> HmacKey
        -> Hmac(Text("The quick brown fox jumps over the lazy dog") -> Octets -> HmacMessage)
        -> Octets
        -> Base64
        -> print(Stdout)
    Ok()
}
```

Bytes are `Octets`, a list of `Int`s from 0 to 255: `Text("…") -> Octets`
reads a string's UTF-8 bytes and `Octets -> Text` reads them back,
`Base64("…") -> Octets` and `Octets -> Base64` cross Base64. A digest is
`Octets -> Digest -> Sha256`; a MAC is `HmacKey -> Hmac(HmacMessage)`;
`Secret -> SaltedPassword(Iterations(n) * Salt)` stretches a password
with PBKDF2-HMAC-SHA-256, as SCRAM does.

Everything is computed in Canon over the prelude's bitwise `Int`
operations: no host function, no component, so it runs wherever a
Canon program does.
