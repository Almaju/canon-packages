#!/usr/bin/env bash
# Build the package index into _site/: one page per package (its README
# rendered by the `markdown` package of this repository, its examples
# highlighted), its API reference from `canon doc` under <name>/api/,
# and the index grouped by usage, each card with its first example and,
# when that example is fenced ```canon,run, what it prints; the search
# finds packages by name, description and type, versions read from the
# `<name>@v*` tags.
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
        ls "_site/$pkg/api/type" | sed 's/\.html$//' | tr '\n' ' ' > "_site/$pkg/types.txt"
    fi
    # The first example, run the way .github/check.sh runs it.
    if [ "$(grep -m1 '^```canon' "$pkg/README.md")" = '```canon,run' ]; then
        project=$(mktemp -d)
        dep="$project/deps/almaju/$pkg@0.0.0"
        mkdir -p "$project/src" "$dep"
        [ -d "$pkg/src" ] && cp -R "$pkg/src/." "$dep/" && rm -f "$dep"/*_test.can
        for extra in wit components; do
            [ -d "$pkg/$extra" ] && cp -R "$pkg/$extra" "$dep/"
        done
        awk '/^```canon/ { n++; next } n == 1 && /^```$/ { exit } n == 1' "$pkg/README.md" > "$project/src/main.can"
        (cd "$project" && canon run .) > "_site/$pkg/output.txt"
        rm -rf "$project"
    fi
done

# A package that is a component already ships its WIT.
for wit in */wit/*.wit; do
    pkg=${wit%%/*}
    [ -d "$pkg/components" ] && [ -d "_site/$pkg" ] && cp "$wit" "_site/$pkg/interface.wit"
done

canon run site $(git tag --list '*@v*' --sort=version:refname)
