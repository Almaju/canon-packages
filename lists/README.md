# lists

Remove or replace the element at a position of a list.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#lists).

## Example

```canon,run
RemovedAt * ReplacedAt <- lists

Shopping = String

Stdout => Run {
    List("milk" * "eggs" * "bread")
        -> ReplacedAt(Position(2) * "butter")
        -> RemovedAt(Position(1))
        -> Folded(
            Shopping("")
            * (Shopping * String) => Shopping { Shopping(`{Shopping}{String} `) }
        )
        -> Print(Stdout)
    Ok()
}
```

The prelude reads a list by position (`At(2)`, `Take`, `Skip`) but
builds a new one only at its ends (`Append`, `Joined`); changing the
middle meant a recursion that walks the list and counts down.
`list -> RemovedAt(Position(n))` is the list without its `n`th
element, `list -> ReplacedAt(Position(n) * value)` the list with
`value` in its place. Positions count from 1, like `At`; a position
outside the list leaves it whole. Both are generic over the element,
so an update in place reads the element with `At` and writes it back
(`examples/todo-fullstack`, toggling a todo).
