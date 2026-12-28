# ansi

Terminal styling: colors and attributes as ANSI escape sequences.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#ansi).

## Example

```canon,run
Style & Styled from ansi

Run -> Nothing ! Output
  ! new Output
    = old Output
        then "{Styled("ok" & Style = Green)}\n{
               Styled(Styled("careful" & Style = Yellow) & Style = Bold)
             }"
```

`Style` is a choice between the eight colors (`Black` … `White`) and the
attributes `Bold`, `Dim`, `Italic`, `Underline`; `Styled(Text & Style)`
wraps the text in the SGR escape sequence and its reset. Styles
compose by nesting, as above.
