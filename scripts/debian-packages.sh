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

# Each entry is a root, a tab and a directory. The root is empty for a directory
# on this machine, and otherwise the address of a release's files, with the
# directory taken from the top of the repository.
projects=()

for directory in "$@" ; do
    case $directory in
        /*) projects+=($'\t'"$directory") ;;
        *) projects+=($'\t'"$top/$directory") ;;
    esac
done

declare -A seen=()
declare -A releases=()
packages=()

while [ ${#projects[@]} -gt 0 ] ; do
    project=${projects[0]}
    projects=("${projects[@]:1}")

    if [ -n "${seen[$project]:-}" ] ; then
        continue
    fi

    seen[$project]=yes

    root=${project%%$'\t'*}
    directory=${project#*$'\t'}

    if [ -n "$root" ] ; then
        manifest="$work/${#seen[@]}.json"
        curl -fsSL --retry 5 -o "$manifest" "$root${directory%/}/ghul-project.json"
    else
        manifest=$directory/ghul-project.json

        if [ ! -f "$manifest" ] ; then
            continue
        fi
    fi

    named=$(jq -r '.llvm.native // {} | .[].install.debian // empty' "$manifest")
    packages+=($named)

    paths=$(jq -r '.dependencies // {} | .[].path // empty' "$manifest")

    while read -r path ; do
        if [ -n "$path" ] ; then
            projects+=("$root"$'\t'"$(realpath -m "$directory/$path")")
        fi
    done <<< "$paths"

    libraries=$(jq -r '.dependencies // {} | .[] | select(.git) | [.git, .directory // "."] | @tsv' "$manifest")

    while IFS=$'\t' read -r url subdirectory ; do
        if [ -z "$url" ] ; then
            continue
        fi

        if [ -z "${releases[$url]:-}" ] ; then
            tags=$(git ls-remote --tags --refs "$url" 'v*')
            tag=$(sed 's|.*refs/tags/||' <<< "$tags" | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -n 1 || true)

            if [ -z "$tag" ] ; then
                echo "debian-packages: $url has no release" >&2
                exit 1
            fi

            echo "debian-packages: ${url##*/} $tag" >&2
            releases[$url]=$tag
        fi

        projects+=("${url/github.com/raw.githubusercontent.com}/${releases[$url]}"$'\t'"$(realpath -m "/$subdirectory")")
    done <<< "$libraries"
done

if [ ${#packages[@]} -gt 0 ] ; then
    printf '%s\n' "${packages[@]}" | sort -u
fi
