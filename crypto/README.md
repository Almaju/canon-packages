# crypto

SHA-256, HMAC-SHA-256, PBKDF2 and Base64 in pure Canon.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#crypto).

## Example

```canon,run
Base64 & Digest & Hmac & HmacKey & HmacMessage & Octets & Sha256 from crypto

Run -> Nothing ! Output
  ! new Output
    = old Output
        then Base64(Sha256(Digest(Octets(Text = "abc"))))
        then Base64(
               Hmac(
                 HmacKey = Octets(Text = "key")
                 & HmacMessage = Octets(Text = "The quick brown fox jumps over the lazy dog")
               )
             )
```

Bytes are `Octets`, a list of `Int`s from 0 to 255: `Octets(Text)` is
the UTF-8 bytes of a text and `Utf8(Octets)` the text they spell,
`Octets(Base64)` and `Base64(Octets)` cross Base64. A digest is
`Sha256(Digest(Octets))`, a MAC is `Hmac(HmacKey & HmacMessage)`, and
`SaltedPassword(Iterations & Salt & Secret)` stretches a password with
PBKDF2-HMAC-SHA-256, as SCRAM does.

Everything is computed in Canon over the prelude's bitwise `Int`
operations: no host function, no component, so it runs wherever a
Canon program does.
