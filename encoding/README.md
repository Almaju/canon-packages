# encoding

Base64 and hex encoding and decoding, in pure Canon.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#encoding).

## Example

```canon
Base64 <- encoding
Base64Decoded <- encoding
Base64Encoded <- encoding
HexEncoded <- encoding

Unit => Program {
    Base64Encoded("Canon") -> Print
    Base64("Q2Fub24=")
        -> Base64Decoded?
        -> Print
    HexEncoded("Canon") -> Print
    Ok()
}
```

`Base64Encoded` / `HexEncoded` encode a string's bytes — RFC 4648
base64 with padding, lowercase hex octets — in pure Canon. Decoding is
the validating direction: tag the received text (`Base64(s)` /
`Hex(s)`) and pipe `-> Base64Decoded?` / `-> HexDecoded?`; bad length,
characters outside the alphabet, or padding before the end are the
module's `MalformedBase64` / `MalformedHex` error. Uppercase hex
digits decode fine; encoding always emits lowercase.
