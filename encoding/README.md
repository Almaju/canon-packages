# encoding

Base64 and hex encoding and decoding, in pure Canon.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#encoding).

## Example

```canon,run
Base64 * Base64Decoded * Base64Encoded * HexEncoded <- encoding

Stdout => Run {
    Base64Encoded("Canon") -> print(Stdout)
    Base64("Q2Fub24=")
        -> Base64Decoded?
        -> print(Stdout)
    HexEncoded("Canon") -> print(Stdout)
    Ok()
}
```

`Base64Encoded` / `HexEncoded` encode a string's bytes — RFC 4648
base64 with padding, lowercase hex octets — in pure Canon. Decoding is
the validating direction: tag the received text (`Base64(s)` /
`Hex(s)`) and pipe `-> Base64Decoded?` / `-> HexDecoded?`; bad length,
characters outside the alphabet, or padding before the end are the
module's `MalformedBase64` / `MalformedHex` error, which says where. A
base64 text that no string encodes to, like `Zh==`, is refused too.
Uppercase hex digits decode fine; encoding always emits lowercase.
