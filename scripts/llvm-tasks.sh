#!/bin/bash

# The programs to build and run as native executables for llvm, one test
# directory a line: every program under the given task directories (all of
# tasks/ when none is given) that llvm-exempt.txt doesn't list.
#
#   dotnet ghul-test --config llvm $(scripts/llvm-tasks.sh)
#   scripts/llvm-tasks.sh --check    # every exemption names a program, once
#   scripts/llvm-tasks.sh --others   # the programs left out instead
#
# A program is a directory holding a source named after it. Its id is its
# path under tasks/, as the index writes it. One with a ghul-project.json
# is in scripts/project-tasks.sh's list instead.

set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
LIST=llvm-exempt.txt

exempt_ids() {
    [ -f "$ROOT/$LIST" ] || return 0
    sed -e 's/#.*//' "$ROOT/$LIST" | awk 'NF { print $1 }'
}

programs() {
    local dir
    for dir in "$@" ; do
        find "$ROOT/$dir" -name '.*' -prune -o -type d -print
    done | while read -r candidate ; do
        if [ -f "$candidate/$(basename "$candidate").ghul" ] \
            && [ ! -f "$candidate/ghul-project.json" ] ; then
            echo "${candidate#"$ROOT"/}"
        fi
    done | sort -u
}

if [ "${1:-}" = --check ] ; then
    STATUS=0
    for id in $(exempt_ids) ; do
        if [ ! -f "$ROOT/tasks/$id/$(basename "$id").ghul" ] ; then
            echo "$LIST: $id is not a program under tasks/" >&2
            STATUS=1
        fi
    done
    for id in $(exempt_ids | sort | uniq -d) ; do
        echo "$id is listed more than once in $LIST" >&2
        STATUS=1
    done
    exit $STATUS
fi

OTHERS=
if [ "${1:-}" = --others ] ; then
    OTHERS=1
    shift
fi

[ $# -gt 0 ] || set -- tasks

declare -A SKIP
for id in $(exempt_ids) ; do
    SKIP[tasks/$id]=1
done

for program in $(programs "$@") ; do
    if [ -n "${SKIP[$program]:-}" ] ; then
        [ -n "$OTHERS" ] && echo "$program"
        continue
    fi
    [ -n "$OTHERS" ] || echo "$program"
done
