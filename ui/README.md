# ui

Typed HTML elements for web apps and pages.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#ui).

## Example

```canon
A <- ui
Class <- ui
Div <- ui
H2 <- ui
Href <- ui
P <- ui

Card = Html

String => Card {
    H2("Hello")
        -> Joined(String -> Escaped -> P)
        -> Joined(Href("/more") -> A("read more"))
        -> Div
        -> Class("card")
}

Unit => Program {
    Card("a <b>user</b> wrote this") -> Print
    Ok()
}
```

One constructor per element, each `= Html` and named after its tag:
`A`, `Button`, `Code`, `Div`, `Em`, `Form`, `H1`, `H2`, `H3`, `Img`,
`Input`, `Li`, `Ol`, `P`, `Pre`, `Span`, `Strong`, `Table`, `Td`, `Th`,
`Tr`, `Ul`, and `El` / `ElAttr` for any other tag. Content is inserted
as written — pipe user text through the prelude's `Escaped` first; the
attribute newtypes (`Href`, `Src`, `Alt`, `Placeholder`) escape
themselves. `Class` is a message: `-> Class("card")` adds a class to
any element's opening tag. The [web target](https://github.com/Almaju/canon/blob/main/docs/src/reference/web-target.md#events)'s wiring is built in:
`Button` and `Form` take the `Msg` they send, `Input` takes one to
report its value.
