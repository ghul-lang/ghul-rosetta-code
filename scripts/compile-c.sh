#!/usr/bin/env bash
#
# Compiles the C that programs with a ghul-project.json link with: for each
# object file a manifest's llvm.link names that has a .c file of the same name
# beside it, runs cc on that file. Run it before building such a program.
#
#   scripts/compile-c.sh $(scripts/project-tasks.sh)
#
# Takes program directories. Needs cc, and jq.

set -euo pipefail

cd "$(dirname "$0")/.."

for directory in "$@" ; do
    for object in $(jq -r '.llvm.link // [] | .[] | select(endswith(".o"))' "$directory/ghul-project.json") ; do
        source=$directory/${object%.o}.c

        if [ -f "$source" ] ; then
            echo "compile-c: $source" >&2
            "${CC:-cc}" -O1 -c "$source" -o "$directory/$object"
        fi
    done
done
