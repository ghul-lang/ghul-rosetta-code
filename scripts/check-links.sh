#!/usr/bin/env bash
#
# Checks that every link to a ghul-lang repository in a task's notes.md still
# resolves, so renaming or moving a file one of them names is noticed. Prints
# each link that doesn't, with the notes it is in, and exits 1 if there are any.
#
# Usage: scripts/check-links.sh [<directory>]
#
# Looks under tasks/ unless told otherwise. Needs curl, but no GitHub
# credentials: a reader of the wiki has none either.

set -euo pipefail

directory=${1:-$(cd "$(dirname "$0")/.." && pwd)/tasks}

links=$({ find "$directory" -name notes.md -exec grep -hoE 'https://github\.com/ghul-lang[^][:space:])>"`]*' {} + || true ; } \
    | sed -E 's/[.,;:]+$//' | sort -u)

if [ -z "$links" ] ; then
    echo "check-links: no links to github.com/ghul-lang under $directory" >&2
    exit 1
fi

broken=0
count=0

while read -r link ; do
    count=$((count + 1))

    status=$(curl --silent --location --output /dev/null --write-out '%{http_code}' \
        --retry 4 --retry-all-errors --max-time 30 "$link") || true

    if [ "$status" != 200 ] ; then
        broken=$((broken + 1))
        echo "check-links: $link: status $status, in:" >&2
        find "$directory" -name notes.md -exec grep -lF "$link" {} + | sed 's/^/  /' >&2 || true
    fi
done <<< "$links"

echo "check-links: $count links checked, $broken broken"
[ "$broken" -eq 0 ]
