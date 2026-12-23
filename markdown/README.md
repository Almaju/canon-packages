# markdown

Markdown to HTML, rendered in pure Canon.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#markdown), and [highlight](https://almaju.github.io/canon-packages/#highlight) with it: a fenced block is colored by that package, in `hl-*` spans its `Palette()` styles.

The package renders Markdown to HTML entirely in
Canon -- no external parser, no build plugin. The renderer is an
ordinary Canon program (dispatch on bytes, recursion in place of
loops), compiled through the same pipeline as everything else -- which
is how the Canon docs site renders itself.

## Example

`Markdown` is a `String` newtype. Piping it to `Html` runs the renderer:

```canon,run
Markdown <- markdown

Stdout => Run {
    Markdown("# Canon Docs\nRendered by Canon itself.\n\n## Why\nThe docs compile through the same pipeline as programs.")
        -> Html
        -> print(Stdout)
    Ok()
}
```

Output:

```html
<h1>Canon Docs</h1><p>Rendered by Canon itself.</p><h2>Why</h2><p>The docs compile through the same pipeline as programs.</p>
```

Because a file's `Read` stream drains to a `String` (see Using WASI
Interfaces), a whole file renders at runtime in one pipe:

```canon
Markdown <- markdown

Stdout => Run {
    Path("notes.md")
        -> File
        -> Read?
        -> String
        -> Markdown
        -> Html
        -> print(Stdout)
    Ok()
}
```

## Importing markdown files

Writing markdown inside `.can` string literals is awkward. A name
resolves to a file -- `User` to the `user.can` beside it, or in the
folder its [import](https://github.com/Almaju/canon/blob/main/docs/src/spec/modules.md#imports) names -- and that rule
extends from `.can` to `.md`: **referencing the PascalCase name a
markdown file kebab-cases to loads the document as a `Markdown` value**,
baked in at compile time.

Given `intro.md` and `guide.md` beside your source, `Intro` and `Guide`
name them — here in `examples/markdown-web`'s page picker (a page in
another folder is imported like any name, `Hello <- tour`):

```text
Page => Content {
    Page -> (
        * "guide" { Guide() -> Html }
        * String { Intro() -> Html }
    )
}
```

The compiler synthesizes `Intro = Markdown` and a nullary constructor
carrying the (escaped) file contents, then resolves `Markdown` to the
stdlib renderer as usual. `Intro()` is the document; `Intro() -> Html`
renders it. The markdown lives in `intro.md`, never in a string literal,
and `canon check --fix` leaves `.md` files untouched.

## In the browser

The renderer is pure string work -- no host imports -- so it runs in the
web target too. A web app's `view` can render an
imported document client-side, so the page *is* a Canon program compiled
to WebAssembly:

```text
Page => Html {
    <div class="doc">
        {Styles()}
        <nav>
            <button data-msg="Show:intro">Intro</button>
            <button data-msg="Show:guide">Guide</button>
        </nav>
        <hr>
        {Page -> Content}
    </div>
}
```

The view is written as an HTML literal; `{Page -> Content}` interpolates
the rendered document (Html passes through the hole unescaped).

See `examples/markdown-web` for the full triple: nav messages switch the
page held in the model, and each page is its own imported `.md` file,
rendered to HTML entirely in Canon with no JavaScript and no bundler.

## Lifting a code block out

`Language * Markdown => Excerpt` finds the first fenced block whose
language (the first word of its info string, aliases folded as
[highlight](https://almaju.github.io/canon-packages/#highlight) folds them) is the one asked, and gives its
`Code`, its `Info` string and the `Rest` of the document without it,
so a page can show the code beside its prose. A document without one
gives empty `Code` and `Info`, and itself as `Rest`.

```canon,run
Excerpt * Language * Markdown <- markdown

Stdout => Run {
    Markdown("A step.\n\n```canon\nUnit => Run {\n}\n```\n")
        -> Excerpt(Language("canon"))
        -> Shown
        -> print(Stdout)
    Ok()
}

Shown = String

Excerpt => Shown {
    `{Excerpt.Code}{Excerpt.Rest -> Html}`
}
```

## What it renders

The renderer is a practical subset, not a full CommonMark implementation:

| Markdown | HTML |
|---|---|
| `# H`, `## H`, `### H` (space required) | `<h1>`/`<h2>`/`<h3>`; deeper levels clamp to `<h3>` |
| consecutive text lines | one `<p>...</p>` (soft-wrapped lines join with a space) |
| `- item` lines | `<ul><li>...</li></ul>` (one level of `  - ` nesting) |
| `1. item` lines | `<ol><li>...</li></ol>` |
| `> quote` lines | `<blockquote>...</blockquote>` (consecutive lines joined) |
| ` ``` ` fenced block | `<pre data-info="…"><button class="md-copy">copy</button><code>...</code></pre>` (escaped, no inline pass, colored by the language its fence names; the button copies the code, styled by the page) |
| `**bold**` | `<strong>...</strong>` (inner text formatted) |
| `*italic*` | `<em>...</em>` (inner text formatted) |
| `` `code` `` | `<code>...</code>` (contents escaped) |
| `[text](url)` | `<a href="url">...</a>` (url escaped, text formatted) |
| `\| a \| b \|` + `\|---\|---\|` | `<table>` with a `<thead>` header row and `<tbody>` body rows (cells formatted inline) |
| blank lines | block separators |

Text is HTML-escaped as it is walked (`"` `&` `<` `>`), so `a < b & c`
renders as `a &lt; b &amp; c`. A `#` with no following space, and a lone
unmatched `*`, are treated as literal text.

Pipe tables (a header row, a `|---|---|` delimiter, then body rows) render
to `<table>`; cell text runs through the inline pass, so `**bold**`,
`` `code` ``, and links work inside cells.

Not yet handled: lists nested more than one level, `_underscore_`
emphasis, setext headings, and images -- each an additive
extension in the same byte-walking style. The renderer is byte-oriented, so non-ASCII (UTF-8) text in string
literals is subject to the compiler's existing lexer handling of
multi-byte characters; ASCII markdown is unaffected.

## Current limits

Two compiler rough edges are worth knowing when writing renderer-style
code (both are bugs, tracked, not language rules):

- When a piped value and a paren argument could fill each other's
  fields in a two-field constructor, prefer piping the *earlier* field
  (`level -> HeadingHtml(content)`, not the reverse) — the other order
  can miscompile.
- When a web app's model is a `String` newtype, give the update's
  message its own newtype too (`Msg = String`, `Page * Msg => Page`),
  so a bare `String` reference in the body is unambiguous.
