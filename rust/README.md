# rust

Rust source as tokens: comments, strings, chars and lifetimes told apart.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#rust).

## Example

```canon
Closing <- rust
Comment <- rust
Documentation <- rust
Identifier <- rust
Kind <- rust
Lifetime <- rust
Literal <- rust
Opening <- rust
Punctuation <- rust
Token <- rust
Tokens <- rust

Commented = Bool

Kind => Commented {
    Kind -> (
        * Closing { False() }
        * Comment { True() }
        * Documentation { True() }
        * Identifier { False() }
        * Lifetime { False() }
        * Literal { False() }
        * Opening { False() }
        * Punctuation { False() }
    )
}

Unit => Program {
    Tokens("/// Adds one.\nfn inc(x: i32) -> i32 { x + 1 } // done")
        -> Filtered((Token) => Bool { Token.Kind -> Commented })
        -> Length
        -> Print
    Ok()
}
```

`String -> Tokens` lexes the text; each `Token` is a `Kind`, its
`Lexeme` and its `Line`. Comments, doc comments, strings (byte, C, raw
with hashes), chars and lifetimes are their own tokens, so a rule
matching identifiers or punctuation never matches inside them by
accident. Multi-character operators are one token; `>>` stays two, for
generics.
