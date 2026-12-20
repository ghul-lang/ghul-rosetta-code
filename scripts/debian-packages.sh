#!/usr/bin/env bash
#
# The Debian packages that native builds of programs need installed, one a
# line: the ones each program's ghul-project.json names for its system
# libraries, and the ones the libraries it depends on name in theirs, however
# deep. A dependency's manifest is read at its newest release, which is the
# one a build fetches for the open-ended versions the programs ask for.
#
# Usage: scripts/debian-packages.sh <directory>...
#
# A directory without a ghul-project.json adds nothing. Needs curl, git and jq.

set -euo pipefail

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# Not the checkout, which git refuses to read in a container that runs as
# another user.
top=$(cd "$(dirname "$0")/.." && pwd)
cd "$work"

manifests=()

for directory in "$@" ; do
    case $directory in
        /*) manifest=$directory/ghul-project.json ;;
        *) manifest=$top/$directory/ghul-project.json ;;
    esac

    if [ -f "$manifest" ] ; then
        manifests+=("$manifest")
    fi
done

declare -A seen=()
packages=()

while [ ${#manifests[@]} -gt 0 ] ; do
    manifest=${manifests[0]}
    manifests=("${manifests[@]:1}")

    named=$(jq -r '.llvm.native // {} | .[].install.debian // empty' "$manifest")
    packages+=($named)

    urls=$(jq -r '.dependencies // {} | .[].git // empty' "$manifest")

    for url in $urls ; do
        if [ -n "${seen[$url]:-}" ] ; then
            continue
        fi

        seen[$url]=yes

        tags=$(git ls-remote --tags --refs "$url" 'v*')
        tag=$(sed 's|.*refs/tags/||' <<< "$tags" | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -n 1 || true)

        if [ -z "$tag" ] ; then
            echo "debian-packages: $url has no release" >&2
            exit 1
        fi

        fetched="$work/${#seen[@]}.json"

        curl -fsSL --retry 5 -o "$fetched" "${url/github.com/raw.githubusercontent.com}/$tag/ghul-project.json"
        echo "debian-packages: ${url##*/} $tag" >&2
        manifests+=("$fetched")
    done
done

if [ ${#packages[@]} -gt 0 ] ; then
    printf '%s\n' "${packages[@]}" | sort -u
fi
