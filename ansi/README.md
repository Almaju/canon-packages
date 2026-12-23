# ansi

Terminal styling: colors and attributes as ANSI escape sequences.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#ansi).

## Example

```canon,run
styled <- ansi

Stdout => Run {
    "ok"
        -> styled(Green())
        -> print(Stdout)
    "careful"
        -> styled(Yellow())
        -> styled(Bold())
        -> print(Stdout)
    Ok()
}
```

`Style` is the union of the eight colors (`Black` … `White`) and the
attributes `Bold`, `Dim`, `Italic`, `Underline`; `text -> styled(style)`
wraps the text in the SGR escape sequence and its reset. Styles
compose by nesting, as above.
