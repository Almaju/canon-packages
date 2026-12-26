# canon-packages

The packages of [Canon](https://github.com/Almaju/canon) that a program
can live without: one folder per package, each released by its own tag.
The index of every package, with its version, install command and an
example, is at **https://almaju.github.io/canon-packages/**, built from
these folders.

```sh
canon add https://github.com/Almaju/canon-packages//postgres@v0.4.0
```

`canon add` fetches this repository at the tag `postgres@v0.4.0` and
writes the pin `src/postgres@0.4.0`, one line naming the `postgres/`
folder (after the `//`) of this repository.
A program then imports its names by the package's name
(`Rows from postgres`).

A program not written in Canon takes a package as a WebAssembly
component instead, its passages exported as the WIT interface
`canon:<name>/<name>` (shown on its page of the index):

```sh
wkg oci pull ghcr.io/almaju/canon-packages/ansi:0.1.0 -o ansi.wasm
```

## A package

```
<name>/
  VERSION         # the package's version, like 0.1.0
  README.md       # line 3 is the description; the first ```canon block is the example,
                  # its output shown on the index when fenced ```canon,run
  src/            # Canon sources, its tests as *_test.can, and the pins of
                  # the packages it depends on (<name>@<version>)
  wit/            # optional: the WIT its bindings import
  components/     # optional: components exporting that WIT, linked at build
  script.js       # optional: a page script, written into src/<name>-script.can
                  # as `Nothing -> <Name>Script` by .github/script.sh
```

A package depends on another of this repository the way a program does,
by a pin in its `src/` (`markdown/src/highlight@0.5.0`), and imports it by
name (`Highlighted from highlight`). A program that adds the package gets
what it pins: one pinned version, released, never the folder beside it.

Releasing is raising `VERSION` in a pull request: once it merges, CI
tags that commit `<name>@v<version>`, the tag `canon add` clones, and
`.github/publish.sh` pushes the tag's component to
`ghcr.io/almaju/canon-packages/<name>:<version>` (its `canon build`
component, or a component package's own `.wasm`). The index shows the highest tag of
each package.

## CI

On every pull request, every push to `main` and every morning, each
package runs against the latest nightly `canon`: `canon test` on its
`src/`, and `canon check` on every ```` ```canon ```` block of its README as
a program that vendored it (```` ```canon,run ```` blocks also run). A
fragment that is not a whole program is fenced ```` ```text ````.
`.github/check.sh [name...]` runs the same locally. After a push to `main`
or a new tag, `site/build.sh` rebuilds the index and GitHub Pages
publishes it: `site/` is a Canon program that writes an index of every package
(searchable by package and by type, filtered by usage: the `Usage`
of a name in `site/src/main.can`, where a new package goes) and a page per
package (its README rendered by `markdown`, its first example followed
by what it prints, beside its `canon doc` API reference), every page
listing all the packages to move between them.
