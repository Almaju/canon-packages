# highlight

Syntax highlighting: source code to colored HTML, in pure Canon.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#highlight). See every language colored on [the demo](https://almaju.github.io/canon-packages/highlight/demo/).

## Example

```canon,run
Highlighted * Syntax <- highlight

Unit => Program {
    "let total = price * 2; // doubled"
        -> Highlighted(Syntax("rust"))
        -> Print
    Ok()
}
```

`code -> Highlighted(syntax)` escapes the code and wraps each comment,
keyword, string, number, type, function and property in a
`<span class="hl-…">`; put the result in a `<pre><code>`. `Palette()`
is the `<style>` that colors those classes, light and dark; a page
overrides a color by setting its variable (`--hl-keyword`,
`--hl-string`, …).

```canon
Highlighted * Palette * Syntax <- highlight

Unit => Program {
    `{Palette()}<pre><code>{"SELECT 1" -> Highlighted(Syntax("sql"))}</code></pre>` -> Print
    Ok()
}
```

A page already rendered goes through `Colored`: it paints the code of
every `<pre data-info="language"><code>` block, the shape the
`markdown` package gives a fenced block and the `chat` package its
`CodeBlock`, and leaves the rest of the page alone.

```canon
Colored <- highlight

Unit => Program {
    Html("<p>Run it:</p><pre data-info=\"sh\"><code>echo &quot;hi&quot; # greet</code></pre>")
        -> Colored
        -> Print
    Ok()
}
```

`Syntax("…")` takes a language by any of its usual names, in any case,
as a Markdown fence spells them:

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
| YAML | `yaml` `yml` |

Any other name, and any code over 50 000 bytes, is escaped and left
uncolored. The highlighter reads tokens, not grammar: it is one pass
over the bytes with a keyword list per language, so it never fails on
code that is incomplete or wrong, which is what a chat streams.
