#!/usr/bin/env bash
# Vendor into <project>/deps/ the packages of this repository that
# <package> imports (`Name <- other`), and theirs in turn, the way
# `canon add` would: a program that adds a package adds those too.
# Usage: .github/deps.sh <package> <project> [root]   (root: this repository)
set -euo pipefail

pkg=$1
project=$2
root=${3:-$(cd "$(dirname "$0")/.." && pwd)}

for dep in $(grep -rhoE '<- [a-z0-9-]+' "$root/$pkg/src" --include='*.can' 2>/dev/null | cut -c4- | sort -u); do
    dest="$project/deps/almaju/$dep@0.0.0"
    [ "$dep" != "$pkg" ] && [ -d "$root/$dep/src" ] && [ ! -d "$dest" ] || continue
    mkdir -p "$dest"
    cp -R "$root/$dep/src/." "$dest/"
    rm -f "$dest"/*_test.can
    for extra in wit components; do
        [ -d "$root/$dep/$extra" ] && cp -R "$root/$dep/$extra" "$dest/"
    done
    "$0" "$dep" "$project" "$root"
done
