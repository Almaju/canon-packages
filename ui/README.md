# ui

Typed HTML elements for web apps and pages.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#ui).

## Example

```canon,run
Anchor & Class & Div & H2 & Href & Paragraph from ui

Card = Html

Run -> Nothing ! Output
  ! new Output = old Output then Card("a <b>user</b> wrote this")

Text -> Card
  Card = Html(
    Class = "card"
    & Div(
        Html = "{H2(Html = "Hello")}{Paragraph(Html = Escaped(Text))}{
          Anchor(Href = "/more" & Html = "read more")
        }"
      )
  )
```

One type per element, each an `Html` named after its tag: `Button`,
`Code`, `Div`, `Em`, `Form`, `H1`, `H2`, `H3`, `Img`, `Input`, `Li`,
`Ol`, `Pre`, `Span`, `Strong`, `Table`, `Td`, `Th`, `Tr`, `Ul`, with
`Anchor` for `<a>` and `Paragraph` for `<p>`, and `El` / `ElAttr` for
any other tag. Content is `Html`: a literal (`<p>{Title}</p>`), other
elements, or a plain text (`Html = "read more"`), which goes in as it
is written, so a text that comes from a user goes through the prelude's
`Escaped` first; the attributes (`Href`, `Src`, `Alt`, `Placeholder`)
are escaped. `Html(Class = "card" & Div(…))` is the same element with a
class added to its opening tag. The [web target](https://github.com/Almaju/canon/blob/main/docs/src/reference/web-target.md#events)'s wiring is built in:
`Button` and `Form` take the `Msg` they send, `Input` takes one to
report its value, and `NavLink` takes an `Href` and the `Msg` prefix:
the link changes the address without a reload and sends the prefix and
the path on click, on boot and on Back/Forward. Its network effects
take an `Endpoint` (escaped like
`Href`) and the `Msg` prefix the response body arrives under:
`Button` fetches it on click, `Form` posts its fields to it, `Load`
fetches it when rendered, and `Load(Every = 5000 & Load(…))` fetches it
again every 5000 ms.
