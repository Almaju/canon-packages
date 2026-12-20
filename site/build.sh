#!/usr/bin/env bash
# Build the package index into _site/: the index, every package as a
# tile, searchable by name, description and type; one page per package
# (its README rendered by the `markdown` package of this repository,
# its first example followed by what it prints when fenced
# ```canon,run), its API reference from `canon doc` under <name>/api/,
# versions read from the `<name>@v*` tags.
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

# The chat package's demo, a web app of the package, under chat/demo/.
rm -rf chat/demo/deps
for pkg in chat highlight kit markdown; do
    dep=chat/demo/deps/almaju/$pkg@0.0.0
    mkdir -p "$dep"
    find "$pkg/src" -name '*.can' ! -name '*_test.can' -exec cp {} "$dep/" \;
done
canon build chat/demo >/dev/null
mv chat/demo/build _site/chat/demo
cp chat/demo/assets/* _site/chat/demo/

# The highlight package's demo, every language colored, under highlight/demo/.
rm -rf highlight/demo/deps
dep=highlight/demo/deps/almaju/highlight@0.0.0
mkdir -p "$dep"
find highlight/src -name '*.can' ! -name '*_test.can' -exec cp {} "$dep/" \;
canon build highlight/demo >/dev/null
mv highlight/demo/build _site/highlight/demo

# The kit package's demo, every component on one page, under kit/demo/.
rm -rf kit/demo/deps
dep=kit/demo/deps/almaju/kit@0.0.0
mkdir -p "$dep"
find kit/src -name '*.can' ! -name '*_test.can' -exec cp {} "$dep/" \;
canon build kit/demo >/dev/null
mv kit/demo/build _site/kit/demo
cp chat/demo/assets/dawn.svg _site/kit/demo/

canon run site $(git tag --list '*@v*' --sort=version:refname)
