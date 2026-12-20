# ansi

Terminal styling: colors and attributes as ANSI escape sequences.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#ansi).

## Example

```canon,run
Styled <- ansi

Unit => Program {
    "ok"
        -> Styled(Green())
        -> Print
    "careful"
        -> Styled(Yellow())
        -> Styled(Bold())
        -> Print
    Ok()
}
```

`Style` is the union of the eight colors (`Black` … `White`) and the
attributes `Bold`, `Dim`, `Italic`, `Underline`; `text -> Styled(style)`
wraps the text in the SGR escape sequence and its reset. Styles
compose by nesting, as above.
