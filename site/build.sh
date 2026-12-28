#!/usr/bin/env bash
# Build the package index into _site/: the index, every package as a
# tile, searchable by name, description and type; one page per package
# (its README rendered by the `markdown` package of this repository,
# its first example followed by what it prints when fenced
# ```canon,run), its API reference from `canon doc` under <name>/api/
# in the same `kit` shell, versions read from the `<name>@v*` tags.
set -euo pipefail
cd "$(dirname "$0")/.."

rm -rf _site canon

# The prelude lives in the compiler's repository; its reference is built
# here with the others, as the package canon. CANON_REPO names a local
# checkout to read it from instead of the main branch.
if [ -n "${CANON_REPO:-}" ]; then
    cp -R "$CANON_REPO/packages/canon" canon
else
    prelude=$(mktemp -d)
    git clone -q --depth 1 https://github.com/Almaju/canon "$prelude"
    cp -R "$prelude/packages/canon" canon
    rm -rf "$prelude"
fi
rm -rf canon/sandbox

for dir in */; do
    pkg=${dir%/}
    [ -f "$pkg/README.md" ] && [ "$pkg" != site ] || continue
    mkdir -p "_site/$pkg"
    if [ -d "$pkg/src" ]; then
        canon doc "$pkg" >/dev/null
        cp -R "$pkg/build/doc" "_site/$pkg/api"
        # The interface its component exports, for a host not in Canon:
        # the package's own WIT out of the built world, flattened. The
        # prelude is no component.
        [ "$pkg" = canon ] || canon build "$pkg" >/dev/null
        [ "$pkg" = canon ] || awk -v p="$pkg" '
            $0 == "package canon:" p " {" { printf "package canon:%s;\n\n", p; on = 1; next }
            on && $0 == "}" { on = 0; next }
            on { sub(/^  /, ""); print }
        ' "$pkg/build/$pkg.wit" > "_site/$pkg/interface.wit"
        # The component itself, for a host that downloads and runs it
        # (Wassemble calls its functions through canon:sandbox).
        [ "$pkg" = canon ] || cp "$pkg/build/$pkg.wasm" "_site/$pkg/$pkg.wasm"
        rm -rf "$pkg/build"
        # The site wraps each reference page in its own shell (site/src):
        # the pages it wraps, the modules its sidebar lists, and the
        # install line this repository gives.
        (cd "_site/$pkg" && find api -name '*.html' | sort) > "_site/$pkg/pages.txt"
        (cd "_site/$pkg/api/module" && find . -name '*.html' | sed 's|^\./||; s|\.html$||' | sort) > "_site/$pkg/modules.txt"
        rm "_site/$pkg/api/style.css"
        [ "$pkg" = canon ] || sed -i "s|canon add $pkg<|canon add https://github.com/Almaju/canon-packages//$pkg@v$(cat "$pkg/VERSION")<|" "_site/$pkg/api/index.html"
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

# The packages of this repository an app imports, as this commit holds
# them, beside its sources at the package's version: a package's demo
# (a web app of the package, under <name>/demo/) and the site itself.
# A package it pins from here is vendored the same way, in place of the
# pin, so the app holds one version of each.
vendor() {
    for dep in $(find "$1" -path "$1/*@*" -prune -o -name '*.can' -exec sed -nE 's/^[A-Z][A-Za-z0-9 &]* from ([a-z0-9-]+).*$/\1/p' {} + | sort -u); do
        [ -d "$dep/src" ] && [ "$dep" != canon ] || continue
        # The package itself, where it takes a name from the library.
        case "${1##*/}" in "$dep"@*) continue ;; esac
        rm -rf "$1/$dep"@*
        copy="$1/$dep@$(cat "$dep/VERSION")"
        cp -R "$dep/src" "$copy"
        rm -f "$copy"/*_test.can
        for extra in wit components; do
            if [ -d "$dep/$extra" ]; then cp -R "$dep/$extra" "$copy/"; fi
        done
        vendor "$copy"
    done
}

for demo in */demo; do
    # A demo may write part of its source first (kit's examples, from its
    # tests); `--fix` gives that part its imports and its layout.
    if [ -x "$demo/examples.sh" ]; then "$demo/examples.sh"; fi
    vendor "$demo/src"
    canon check --fix "$demo" >/dev/null
    canon build "$demo" >/dev/null
    rm -rf "$demo"/src/*@*/
    # The site is the bundle, not the desktop app `canon build` writes beside it.
    rm -f "$demo/build/demo" "$demo/build/canon-window"
    mv "$demo/build" "_site/$demo"
    [ -d "$demo/assets" ] && cp "$demo"/assets/* "_site/$demo/"
done

vendor site/src
tags=$(git tag --list '*@v*' --sort=version:refname)
# Compiled once, run once for the index and once per package for its
# reference pages: each run holds its own memory.
canon build site >/dev/null
canon run site/build/site.wasm $tags
for pages in _site/*/pages.txt; do
    pkg=${pages#_site/}
    canon run site/build/site.wasm api "./${pkg%/pages.txt}" $tags
done
rm -rf site/src/*@*/ site/build canon
