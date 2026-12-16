#!/usr/bin/env bash
# Push each released package to ghcr.io as a component, for programs not
# written in Canon: every `<name>@v<version>` tag not there yet becomes
# ghcr.io/almaju/canon-packages/<name>:<version>, built from the tag's
# own files. A Canon package is its library component (`canon build`), a
# component package the component it ships. The source annotation links
# each to this public repository, whose visibility it takes.
set -euo pipefail
cd "$(dirname "$0")/.."

registry=ghcr.io/almaju/canon-packages
for tag in $(git tag --list '*@v*'); do
    pkg=${tag%@v*}
    ref="$registry/$pkg:${tag#*@v}"
    if wkg oci pull "$ref" -o /dev/null >/dev/null 2>&1; then
        continue
    fi
    work=$(mktemp -d)
    git archive "$tag" "$pkg" | tar -x -C "$work"
    if [ -d "$work/$pkg/src" ]; then
        canon build "$work/$pkg"
        wasm=$work/$pkg/build/$pkg.wasm
    else
        wasm=$(ls "$work/$pkg"/components/*.wasm)
    fi
    wkg oci push "$ref" "$wasm" \
        --annotation "org.opencontainers.image.source=https://github.com/Almaju/canon-packages"
    echo "published $ref"
done
