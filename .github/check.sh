#!/usr/bin/env bash
# Check every package against the `canon` on PATH: its tests pass, and
# every Canon example in its README checks — and runs, when fenced
# ```canon,run — as a program that vendored the package and the
# packages it imports.
# Usage: .github/check.sh [package...]   (default: every package)
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failed=()

packages=("$@")
if [ ${#packages[@]} -eq 0 ]; then
    for dir in "$root"/*/; do
        [ -f "$dir/README.md" ] && [ "$(basename "$dir")" != site ] && packages+=("$(basename "$dir")")
    done
fi

for pkg in "${packages[@]}"; do
    dir="$root/$pkg"
    echo "::group::$pkg"
    ok=1
    if ! grep -qE '^[0-9]+\.[0-9]+\.[0-9]+$' "$dir/VERSION" 2>/dev/null; then
        echo "$pkg: VERSION must hold one version, like 0.1.0"
        ok=0
    fi
    rm -rf "$dir/deps"
    "$root/.github/deps.sh" "$pkg" "$dir"
    if compgen -G "$dir/src/*_test.can" >/dev/null; then
        canon test "$dir/src" || ok=0
    fi
    rm -rf "$dir/deps"
    examples="$work/$pkg-examples"
    mkdir -p "$examples"
    awk -v out="$examples" '
        /^```canon(,run)?$/ { n++; file = out "/" n (($0 ~ /,run$/) ? ".run" : ".check"); printf "" >file; next }
        file && /^```$/ { close(file); file = ""; next }
        file { print >file }
    ' "$dir/README.md"
    n=0
    for example in $(ls "$examples" | sort -n); do
        n=$((n + 1))
        project="$work/$pkg-$n"
        dep="$project/deps/almaju/$pkg@0.0.0"
        mkdir -p "$project/src" "$dep"
        [ -d "$dir/src" ] && cp -R "$dir/src/." "$dep/"
        rm -f "$dep"/*_test.can
        for extra in wit components; do
            [ -d "$dir/$extra" ] && cp -R "$dir/$extra" "$dep/"
        done
        "$root/.github/deps.sh" "$pkg" "$project"
        cp "$examples/$example" "$project/src/main.can"
        echo "example $example"
        canon check "$project" || { ok=0; continue; }
        if [ "${example##*.}" = run ]; then
            (cd "$project" && canon run .) || ok=0
        fi
    done
    if [ "$n" -eq 0 ]; then
        echo "$pkg: README.md has no \`\`\`canon example"
        ok=0
    fi
    echo "::endgroup::"
    [ "$ok" -eq 1 ] || failed+=("$pkg")
done

if [ ${#failed[@]} -gt 0 ]; then
    echo "failed: ${failed[*]}"
    exit 1
fi
echo "all ${#packages[@]} packages pass"
