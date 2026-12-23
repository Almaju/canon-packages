# python

Python source as tokens: comments, strings and the block structure told apart.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#python).

## Example

```canon,run
Label * Token * Tokens <- python

Stdout => Run {
    Tokens("def f():\n    return 1  # one\n")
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
`Lexeme`, its `Line` and its `Offset`. Comments and strings (with any
prefix, triple-quoted or not) are their own tokens, so a rule matching
identifiers or punctuation never matches inside them by accident.
As in Python's own tokenizer, `Newline` ends a logical line (not inside
brackets or after a `\` continuation) and `Indent` / `Dedent` open and
close blocks, so a rule can tell which block a statement is in.
Multi-character operators are one token.
