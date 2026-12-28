# texts

Join a list of texts into one, and replace a piece of a text by another.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#texts).

## Example

```canon,run
Glue & Glued & Replaced from texts

Run -> Nothing ! Output
  ! new Output
    = old Output
        then "{Glued(Glue = ", " & ("milk" then "eggs" then "bread"))}\n{
               Replaced("2026-12-28" & Glue = "/" & Separator = "-")
             }"
```

This prints `milk, eggs, bread` and `2026/12/28`.

`Glued(Glue & List)` is the other way round from the prelude's `Split`:
the texts of the list with the `Glue` between each two, `""` for an
empty list. `Replaced(Glue & Separator & Text)` is the text with the
`Glue` wherever the `Separator` stood, read from left to right.
