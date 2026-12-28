# encoding

Base64 and hex encoding and decoding, in pure Canon.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#encoding).

## Example

```canon,run
Base64 & Base64Decoded & Base64Encoded & HexEncoded from encoding

Run -> Nothing | Text ! Output
  ! new Output
    = old Output
        then "{Base64Encoded("Canon")}\n{Base64Decoded(Base64 = "Q2Fub24=")}\n{HexEncoded("Canon")}"
```

`Base64Encoded` / `HexEncoded` encode a text's bytes — RFC 4648
base64 with padding, lowercase hex octets — in pure Canon. Decoding is
the direction that may refuse: name the received text (`Base64 = …` /
`Hex = …`) and ask for its `Base64Decoded` / `HexDecoded`; bad length,
characters outside the alphabet, or padding before the end give a
`MalformedBase64` / `MalformedHex`, which says where. A
base64 text that no text encodes to, like `Zh==`, is refused too.
Uppercase hex digits decode fine; encoding always emits lowercase.
