# canon-packages

The packages of [Canon](https://github.com/Almaju/canon) that a program
can live without: one folder per package, each released by its own tag.
The index of every package, with its version, install command and an
example, is at **https://almaju.github.io/canon-packages/**, built from
these folders.

```sh
canon add https://github.com/Almaju/canon-packages//postgres@v0.1.0
```

`canon add` clones this repository at the tag `postgres@v0.1.0` and
vendors the `postgres/` folder (after the `//`) under
`deps/almaju/postgres@0.1.0/`.
A program then imports its names by the package's name
(`Rows <- postgres`).

## A package

```
<name>/
  VERSION         # the package's version, like 0.1.0
  README.md       # line 3 is the description; the first ```canon block is the example
  src/            # Canon sources, and its tests as *_test.can
  wit/            # optional: the WIT its bindings import
  components/     # optional: components exporting that WIT, linked at build
```

Releasing is raising `VERSION` in a pull request: once it merges, CI
tags that commit `<name>@v<version>`, the tag `canon add` clones. The
index shows the highest tag of each package.

## CI

On every pull request, every push to `main` and every morning, each
package runs against the latest nightly `canon`: `canon test` on its
`src/`, and `canon check` on every ```` ```canon ```` block of its README as
a program that vendored it (```` ```canon,run ```` blocks also run). A
fragment that is not a whole program is fenced ```` ```text ````.
`.github/check.sh [name...]` runs the same locally. After a push to `main`
or a new tag, `site/build.sh` rebuilds the index and GitHub Pages
publishes it: `site/` is a Canon program that writes a page per package
(its README rendered by `markdown`, examples highlighted, beside its
`canon doc` API reference) and a searchable index.
