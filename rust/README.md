# rust

Rust source as tokens: comments, strings, chars and lifetimes told apart.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#rust).

## Example

```canon,run
Closing * Comment * Documentation * Identifier * Kind * Lifetime * Literal * Opening * Punctuation * Token * Tokens <- rust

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

Stdout => Run {
    Tokens("/// Adds one.\nfn inc(x: i32) -> i32 { x + 1 } // done")
        -> Folded(
            0
            * (Int * Token) => Int {
                Token.Kind -> Commented -> (
                    * False { Int }
                    * True { Int -> Sum(1) }
                )
            }
        )
        -> Print(Stdout)
    Ok()
}
```

`String -> Tokens` lexes the text; each `Token` is a `Kind`, its
`Lexeme` and its `Line`. Comments, doc comments, strings (byte, C, raw
with hashes), chars and lifetimes are their own tokens, so a rule
matching identifiers or punctuation never matches inside them by
accident. Multi-character operators are one token; `>>` stays two, for
generics.
