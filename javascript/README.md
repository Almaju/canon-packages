# javascript

JavaScript and TypeScript source (JSX included) as tokens: comments, strings, templates and regular expressions told apart.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#javascript).

## Example

```canon,run
Label * Token * Tokens <- javascript

Stdout => Run {
    Tokens("const a = b / 2; // half\nconst r = /\\/\\//g;")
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
`Lexeme`, its `Line` and its `Offset`. Comments (a `#!` first line
included), strings, template literals (with the code inside `${…}`
kept in the one literal) and regular expressions are their own tokens,
so a rule matching identifiers or punctuation never matches inside
them by accident. A `/` is a regular expression where an operand is
expected and a division after one, as in the language itself; JSX
closing tags (`</a>`, `<a />`) read as punctuation. JSX text is lexed
as code. Multi-character operators are one token; `>` stays one
character, for generics.
