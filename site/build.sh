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
        # The interface its component exports, for a host not in Canon:
        # the package's own WIT out of the built world, flattened.
        canon build "$pkg" >/dev/null
        awk -v p="$pkg" '
            $0 == "package canon:" p " {" { printf "package canon:%s;\n\n", p; on = 1; next }
            on && $0 == "}" { on = 0; next }
            on { sub(/^  /, ""); print }
        ' "$pkg/build/$pkg.wit" > "_site/$pkg/interface.wit"
        rm -rf "$pkg/build"
        # One site, not two: every reference page leads back to its
        # package page, and installs the way this repository does.
        find "_site/$pkg/api" -name '*.html' -exec sed -i \
            -e "s|<a class=\"brand\" href=\"\([^\"]*\)index.html\">|<a class=\"up\" href=\"\1../\">\&#8592; $pkg</a>\n&|" \
            -e "s|canon add $pkg<|canon add https://github.com/Almaju/canon-packages//$pkg@v$(cat "$pkg/VERSION")<|" {} +
    fi
done

# A package that is a component already ships its WIT.
for wit in */wit/*.wit; do
    pkg=${wit%%/*}
    [ -d "$pkg/components" ] && [ -d "_site/$pkg" ] && cp "$wit" "_site/$pkg/interface.wit"
done

canon run site $(git tag --list '*@v*' --sort=version:refname)
