#!/usr/bin/env bash
# Push each released package to ghcr.io as a component, for programs not
# written in Canon: every `<name>@v<version>` tag not there yet becomes
# ghcr.io/almaju/canon-packages/<name>:<version>, built from the tag's
# own files. A Canon package is its library component (`canon build`), a
# component package the component it ships. The source annotation links
# each to this public repository, whose visibility it takes. An older
# tag the current compiler no longer accepts is left out with a warning;
# a package's latest tag must build.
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
    git archive "$tag" | tar -x -C "$work"
    if [ -d "$work/$pkg/components" ]; then
        wasm=$(ls "$work/$pkg"/components/*.wasm)
    else
        .github/deps.sh "$pkg" "$work/$pkg" "$work"
        if ! canon build "$work/$pkg"; then
            latest=$(git tag --list "$pkg@v*" --sort=-v:refname | head -n 1)
            [ "$tag" != "$latest" ] || exit 1
            echo "::warning::$tag no longer builds; $latest supersedes it"
            continue
        fi
        wasm=$work/$pkg/build/$pkg.wasm
    fi
    wkg oci push "$ref" "$wasm" \
        --annotation "org.opencontainers.image.source=https://github.com/Almaju/canon-packages"
    echo "published $ref"
done
