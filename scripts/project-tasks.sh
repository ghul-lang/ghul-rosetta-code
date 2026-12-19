#!/bin/bash

# The programs that ghul builds from a ghul-project.json of their own, one
# test directory a line: those that link with a system library, such as
# libX11, or use a library the other configurations don't have the sources
# of. Takes task directories, or lists all of tasks/ when given none.
#
#   ghul-test --config projects $(scripts/project-tasks.sh)

set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)

[ $# -gt 0 ] || set -- tasks

for dir in "$@" ; do
    find "$ROOT/$dir" -name ghul-project.json -printf '%h\n'
done | while read -r candidate ; do
    if [ -f "$candidate/$(basename "$candidate").ghul" ] ; then
        echo "${candidate#"$ROOT"/}"
    fi
done | sort -u
