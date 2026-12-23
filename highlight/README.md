# highlight

Syntax highlighting: source code to colored HTML, in pure Canon.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#highlight).

Every language, colored live: [the demo](https://almaju.github.io/canon-packages/highlight/demo/).

## Example

```canon,run
Highlighted * Syntax <- highlight

Stdout => Run {
    "let total = price * 2; // doubled"
        -> Highlighted(Syntax("rust"))
        -> print(Stdout)
    Ok()
}
```

`code -> Highlighted(syntax)` escapes the code and wraps each comment,
keyword, string, number, type, function and property in a
`<span class="hl-…">`; put the result in a `<pre><code>`. `Palette()`
is the `<style>` that colors those classes, light and dark; a page
overrides a color by setting its variable (`--hl-keyword`,
`--hl-string`, …).

In Canon the case of a name says what it is, and so does its color: a
function is lowercase (`sum(1)`, `-> print(Stdout)`, `ord<T> = …`), a
type is capitalised, also where it builds a value (`List(1 * 2)`,
`-> Json`). A field read (`User.Name`) is a property after its
variable; the code in a `{…}` hole of a backtick string is colored as
code.

```canon
Highlighted * Palette * Syntax <- highlight

Stdout => Run {
    `{Palette()}<pre><code>{"SELECT 1" -> Highlighted(Syntax("sql"))}</code></pre>` -> print(Stdout)
    Ok()
}
```

Plain text that carries fenced blocks, as an agent or a model writes
it, goes through `Fenced`: the text is escaped and left as it is, and
each ` ``` ` block becomes a `<pre data-info="language"><code>` with
its code colored, even while its closing fence has not arrived.

```canon
Fenced <- highlight

Stdout => Run {
    Fenced("Run it:\n```sh\necho \"hi\" # greet\n```") -> print(Stdout)
    Ok()
}
```

The `markdown` package colors its fenced blocks with this package, and
the `chat` package its `CodeBlock`.

`Syntax("…")` takes a language by any of its usual names, in any case,
as a Markdown fence spells them; only the first word of a fence counts
(`canon,run` is `canon`):

| Language | Names |
|---|---|
| C family | `c` `cpp` `c++` `h` `cs` `csharp` `c#` `java` `kotlin` `swift` `php` |
| Canon | `canon` `can` |
| CSS | `css` `scss` |
| Diff | `diff` `patch` |
| Go | `go` `golang` |
| HTML | `html` `htm` `xml` `svg` |
| JavaScript, TypeScript | `javascript` `js` `jsx` `mjs` `typescript` `ts` `tsx` |
| JSON | `json` `jsonc` |
| Python | `python` `py` |
| Rust | `rust` `rs` |
| Shell | `shell` `sh` `bash` `zsh` `console` |
| SQL | `sql` `sqlite` `postgres` `postgresql` `mysql` |
| TOML | `toml` `ini` |
| WIT | `wit` |
| YAML | `yaml` `yml` |

Any other name, and any code over 50 000 bytes, is escaped and left
uncolored. The highlighter reads tokens, not grammar: it is one pass
over the bytes with a keyword list per language, so it never fails on
code that is incomplete or wrong, which is what a chat streams.
