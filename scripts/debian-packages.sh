#!/usr/bin/env bash
#
# The Debian packages that native builds of programs need installed, one a
# line: the ones each program's ghul-project.json names for its system
# libraries, and the ones the libraries it depends on name in theirs, however
# deep. A dependency's manifest is read at the newest release in the range the
# program asks for, which is the one a build fetches.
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

# The newest of the releases on standard input, oldest first, that the range $1
# takes: ^x.y.z, ~x.y.z, >=x.y.z or x.y.z.
newest_in() {
    local low=${1#[\^~]}
    low=${low#>=}
    low=${low// /}

    local major minor patch
    IFS=. read -r major minor patch <<< "$low"

    local prefix
    case $1 in
        '>='*) prefix= ;;
        '~'*) prefix=$major.$minor. ;;
        '^'*)
            if [ "$major" != 0 ] ; then
                prefix=$major.
            elif [ "$minor" != 0 ] ; then
                prefix=0.$minor.
            else
                prefix=$low
            fi ;;
        *) prefix=$low ;;
    esac

    local version newest=
    while read -r version ; do
        if [ "$1" = "$low" ] || [ "$prefix" = "$low" ] ; then
            [ "$version" = "$low" ] || continue
        elif [[ $version != "$prefix"* ]] || [ "$(printf '%s\n' "$low" "$version" | sort -V | head -n 1)" != "$low" ] ; then
            continue
        fi

        newest=$version
    done

    echo "$newest"
}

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

    libraries=$(jq -r '.dependencies // {} | .[] | select(.git) | [.git, .directory // ".", .version // ">=0.0.0"] | @tsv' "$manifest")

    while IFS=$'\t' read -r url subdirectory range ; do
        if [ -z "$url" ] ; then
            continue
        fi

        if [ -z "${releases[$url]:-}" ] ; then
            tags=$(git ls-remote --tags --refs "$url" 'v*')
            releases[$url]=$(sed 's|.*refs/tags/v||' <<< "$tags" | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' | sort -V || true)
        fi

        version=$(newest_in "$range" <<< "${releases[$url]}")

        if [ -z "$version" ] ; then
            echo "debian-packages: $url has no release in $range" >&2
            exit 1
        fi

        if [ -z "${seen[$url $version]:-}" ] ; then
            seen[$url $version]=yes
            echo "debian-packages: ${url##*/} $version" >&2
        fi

        projects+=("${url/github.com/raw.githubusercontent.com}/v$version"$'\t'"$(realpath -m "/$subdirectory")")
    done <<< "$libraries"
done

if [ ${#packages[@]} -gt 0 ] ; then
    printf '%s\n' "${packages[@]}" | sort -u
fi
