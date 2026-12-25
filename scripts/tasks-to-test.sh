#!/bin/bash

# Which tasks a change needs tested: the changed paths, one a line on standard
# input, in; on standard output either `full`, when something outside the
# tasks could affect any of them, or the task directories to run, space
# separated and possibly none.
#
#   git diff --name-only BASE HEAD | scripts/tasks-to-test.sh [BASE HEAD]
#
# ci.yml asks here for every pull request. Given BASE and HEAD, a change to
# one of the program lists runs the programs whose lines it changed; without
# them, it runs everything.
#
# A path ledger-only.sh accepts - a ledger entry, or a task.json - records a
# task's state and runs nothing, so it names no task to run; asking that
# script rather than repeating its pattern keeps the two answers the same.

set -euo pipefail

HERE=$(dirname "$0")
CHANGED=$(cat)
BASE=${1:-}
HEAD=${2:-}

# Paths no task build or test reads: documentation, the wiki pages, the
# review bot's brief, the workflows other than ci.yml, none of which builds or
# runs a task, and the script the nightly one runs. A change confined to these
# runs nothing.
DOCUMENTS='^(AGENTS\.md|README\.md|LICENSE|wiki-pages/.*|\.github/claude-review\.md|\.github/workflows/(index|ledger|nightly|review)\.yml|scripts/check-links\.sh)$'

# The lists that place programs: on wasm or .NET (wasm-exempt.txt,
# wasm-never.txt), on llvm rather than wasm in the compiler's CI
# (wasm-slow.txt), and off the opt-in llvm runs (llvm-exempt.txt). A line
# names one program, so a change to a list reaches only the programs whose
# lines it adds or removes.
LISTS='^(wasm-exempt\.txt|wasm-never\.txt|wasm-slow\.txt|llvm-exempt\.txt)$'

# A change outside tasks/ and ledger/ - the tool, the scripts, the build
# props, the tool manifest, ci.yml - can reach every task.
OUTSIDE=$(echo "$CHANGED" | grep -v -e '^tasks/' -e '^ledger/' -e '^$' \
    | grep -vE "$DOCUMENTS" || true)

LISTED=
if [ -n "$OUTSIDE" ] ; then
    if [ -z "$BASE" ] || [ -z "$HEAD" ] || echo "$OUTSIDE" | grep -qvE "$LISTS" ; then
        echo full
        exit 0
    fi

    # Each changed line's first field is a program's id, with or without the
    # leading tasks/; the program's task is run whole.
    for LIST in $OUTSIDE ; do
        for ID in $(git diff -U0 "$BASE" "$HEAD" -- "$LIST" \
            | sed -n 's/^[-+]\([^-+].*\)$/\1/p' | sed 's/#.*//' | awk 'NF { print $1 }') ; do
            LISTED="$LISTED tasks/$(echo "${ID#tasks/}" | cut -d/ -f1)"
        done
    done
fi

# A task project reaching outside its own task directory would make a task's
# result depend on a directory the diff does not name. A reference between
# the parts of one task stays inside it, and the task is run whole, so only
# one that leaves the task counts.
for PROJECT in $(grep -rl ProjectReference tasks \
    --include='*.ghulproj' --include='*.csproj' || true) ; do
    TASK=$(echo "$PROJECT" | cut -d/ -f1,2)

    for REFERENCE in $(grep -o 'ProjectReference Include="[^"]*"' "$PROJECT" \
        | sed 's/.*Include="\(.*\)"/\1/') ; do
        TARGET=$(realpath -m --relative-to=. "$(dirname "$PROJECT")/$REFERENCE")

        case "$TARGET" in
            "$TASK"/*) ;;
            *) echo full; exit 0 ;;
        esac
    done
done

TASKS=
for PATH_ in $(echo "$CHANGED" | grep '^tasks/' || true) ; do
    if echo "$PATH_" | bash "$HERE/ledger-only.sh" ; then
        continue
    fi

    TASKS="$TASKS $(echo "$PATH_" | cut -d/ -f1,2)"
done

# A task the change deletes, or a list line naming no task, has nothing to run.
RUN=
for TASK in $TASKS $LISTED ; do
    if [ -d "$TASK" ] ; then
        RUN="$RUN $TASK"
    fi
done

echo $(echo $RUN | tr ' ' '\n' | sort -u)
