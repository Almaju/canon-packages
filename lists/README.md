# lists

Remove or replace the element at a position of a list.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#lists).

## Example

```canon,run
RemovedAt & ReplacedAt from lists

Run -> Nothing ! Output
  ! new Output
    = old Output
        then "{
               Folded(
                 RemovedAt(
                   ReplacedAt(("milk" then "eggs" then "bread") & Position = 2 & "butter")
                   & Position = 1
                 )
                 & Shopping = ""
                 & (Shopping & Text -> Shopping = "{Shopping}{Text} ")
               )
             }"

Shopping = Text
```

The prelude reads a list by position (`At`, `Taken`, `Skipped`) but
builds a new one only at its ends (`then`); changing the
middle meant a passage that walks the list and counts down.
`RemovedAt(List & Position = 2)` is the list without its second
element, `ReplacedAt(List & Position = 2 & Value)` the list with
the value in its place. Positions count from 1, like `At`; a position
outside the list leaves it whole. Both take a list of anything,
so an update in place reads the element with `At` and writes it back
(`examples/todo-fullstack`, toggling a todo).
