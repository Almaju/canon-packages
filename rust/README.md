# rust

Rust source as tokens: comments, strings, chars and lifetimes told apart.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#rust).

## Example

```canon,run
Token & Tokens from rust

Run -> Nothing ! Output
  ! new Output
    = old Output
        then Length(
               Filtered(
                 Tokens("/// Adds one.\nfn inc(x: i32) -> i32 {{ x + 1 }} // done")
                 & Test = (Token -> Bool = Kind(Token) = (Comment | Documentation))
               )
             )
```

`Tokens(Text)` lexes the text; each `Token` is a `Kind`, its `Lexeme`,
its `Line` and its `Offset`. Comments, doc comments, strings (byte, C,
raw with hashes), chars and lifetimes are their own tokens, so a rule
matching identifiers or punctuation never matches inside them by
accident. Multi-character operators are one token; `>>` stays two, for
generics.
