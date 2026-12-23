# lists

Remove or replace the element at a position of a list.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#lists).

## Example

```canon,run
removedAt * replacedAt <- lists

Shopping = String

Stdout => Run {
    List("milk" * "eggs" * "bread")
        -> replacedAt(Position(2) * "butter")
        -> removedAt(Position(1))
        -> folded(
            Shopping("")
            * (Shopping * String) => Shopping { Shopping(`{Shopping}{String} `) }
        )
        -> print(Stdout)
    Ok()
}
```

The prelude reads a list by position (`at(2)`, `take`, `skip`) but
builds a new one only at its ends (`append`, `joined`); changing the
middle meant a recursion that walks the list and counts down.
`list -> removedAt(Position(n))` is the list without its `n`th
element, `list -> replacedAt(Position(n) * value)` the list with
`value` in its place. Positions count from 1, like `at`; a position
outside the list leaves it whole. Both are generic over the element,
so an update in place reads the element with `at` and writes it back
(`examples/todo-fullstack`, toggling a todo).
