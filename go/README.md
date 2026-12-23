# go

Go source as tokens: comments, strings, raw strings and runes told apart.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#go).

## Example

```canon,run
Label * Token * Tokens <- go

Stdout => Run {
    Tokens("x := a / 2 // half\ns := `raw // not a comment`")
        -> folded(
            0
            * (Int * Token) => Int {
                Token.Kind -> Label -> eq("comment") -> (
                    * False { Int }
                    * True { Int -> sum(1) }
                )
            }
        )
        -> print(Stdout)
    Ok()
}
```

`String -> Tokens` lexes the text; each `Token` is a `Kind`, its
`Lexeme`, its `Line` and its `Offset`. Comments, interpreted and raw
strings and runes are their own tokens, so a rule matching identifiers
or punctuation never matches inside them by accident. Multi-character
operators (`:=`, `<-`, `&^=`, `...`) are one token. On all 784 Go
files of prometheus it finds the same comments and literals as
`go/scanner`.
