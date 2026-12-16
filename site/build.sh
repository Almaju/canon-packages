#!/usr/bin/env bash
# Build the package index into _site/: one page per package (its README
# rendered by the `markdown` package of this repository, its examples
# highlighted), its API reference from `canon doc` under <name>/api/,
# and the searchable index, versions read from the `<name>@v*` tags.
set -euo pipefail
cd "$(dirname "$0")/.."

rm -rf _site site/deps
dep=site/deps/almaju/markdown@0.0.0
mkdir -p "$dep"
find markdown/src -name '*.can' ! -name '*_test.can' -exec cp {} "$dep/" \;

for dir in */; do
    pkg=${dir%/}
    [ -f "$pkg/README.md" ] && [ "$pkg" != site ] || continue
    mkdir -p "_site/$pkg"
    if [ -d "$pkg/src" ]; then
        canon doc "$pkg" >/dev/null
        cp -R "$pkg/build/doc" "_site/$pkg/api"
        rm -rf "$pkg/build"
    fi
done

canon run site $(git tag --list '*@v*' --sort=version:refname)
