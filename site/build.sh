#!/usr/bin/env bash
# Build the package index into _site/: the index, every package as a
# tile, searchable by name, description and type; one page per package
# (its README rendered by the `markdown` package of this repository,
# its first example followed by what it prints when fenced
# ```canon,run), its API reference from `canon doc` under <name>/api/,
# versions read from the `<name>@v*` tags.
set -euo pipefail
cd "$(dirname "$0")/.."

rm -rf _site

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
        dep="$project/src/$pkg@0.0.0"
        mkdir -p "$dep"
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

# A package's demo, a web app of the package, under <name>/demo/: each
# package of this repository it imports, as this commit holds it, beside
# its sources at the package's version.
for demo in */demo; do
    pkg=${demo%/demo}
    for dep in $(grep -rhoE '<- [a-z0-9-]+' "$demo/src" --include='*.can' | cut -c4- | sort -u); do
        [ -d "$dep/src" ] || continue
        copy="$demo/src/$dep@$(cat "$dep/VERSION")"
        cp -R "$dep/src" "$copy"
        rm -f "$copy"/*_test.can
        for extra in wit components; do
            [ -d "$dep/$extra" ] && cp -R "$dep/$extra" "$copy/"
        done
    done
    canon build "$demo" >/dev/null
    rm -rf "$demo"/src/*@*/
    mv "$demo/build" "_site/$demo"
    [ -d "$demo/assets" ] && cp "$demo"/assets/* "_site/$demo/"
done

canon run site $(git tag --list '*@v*' --sort=version:refname)
