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

A program not written in Canon takes a package as a WebAssembly
component instead, its constructors exported as the WIT interface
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
  src/            # Canon sources, and its tests as *_test.can
  wit/            # optional: the WIT its bindings import
  components/     # optional: components exporting that WIT, linked at build
  script.js       # optional: a page script, written into src/<name>-script.can
                  # as `Unit => <Name>Script` by .github/script.sh
```

A package may import another of this repository (`Highlighted <- highlight`
in `markdown`). `canon add` vendors one package, not what it imports: a
program adds both, and the package's README says so. CI vendors them
with `.github/deps.sh`.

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
table in `site/src/main.can`, where a new package goes) and a page per
package (its README rendered by `markdown`, its first example followed
by what it prints, beside its `canon doc` API reference), every page
listing all the packages to move between them.
