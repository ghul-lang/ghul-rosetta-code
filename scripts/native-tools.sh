#!/bin/bash

# Fetch the tools a wasm run needs in place of .NET: the native compiler
# released as the ghul.compiler version .config/dotnet-tools.json pins, into
# hosts/llvm/ghul where the ci-wasm configuration looks for it, and the
# Native AOT ghul-test released as the pinned ghul.test version, into
# hosts/ghul-test/. Each download is checked against its published sha256
# where one is published. Prints the path of the ghul-test executable.
#
#   GHUL_TEST=$(scripts/native-tools.sh)
#   "$GHUL_TEST" --config ci-wasm $(scripts/wasm-tasks.sh)

set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"

# The version the manifest pins for a tool.
pinned() {
    awk -v tool="\"$1\"" '
        index($0, tool) { inside = 1 }
        inside && /"version"/ {
            sub(/.*"version"[[:space:]]*:[[:space:]]*"/, "")
            sub(/".*/, "")
            print
            exit
        }
    ' .config/dotnet-tools.json
}

fetch() {
    curl -fsSL --retry 5 --retry-all-errors --retry-delay 5 --connect-timeout 30 "$@"
}

case "$(uname -m)" in
    x86_64 | amd64) triple=x86_64-unknown-linux-musl ; arch=x64 ;;
    aarch64 | arm64) triple=aarch64-unknown-linux-musl ; arch=arm64 ;;
    *) echo "native-tools: no native release for $(uname -m)" >&2 ; exit 1 ;;
esac

compiler=$(pinned ghul.compiler)
runner=$(pinned ghul.test)

if [ -z "$compiler" ] || [ -z "$runner" ] ; then
    echo "native-tools: .config/dotnet-tools.json does not pin ghul.compiler and ghul.test" >&2
    exit 1
fi

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

archive="ghul-compiler-llvm-$triple.tar.gz"
url="https://github.com/ghul-lang/ghul/releases/download/v$compiler/$archive"
fetch -o "$work/$archive" "$url"
fetch -o "$work/$archive.sha256" "$url.sha256"
(cd "$work" && sha256sum --check --quiet "$archive.sha256")
tar -xzf "$work/$archive" -C "$work"
mkdir -p hosts/llvm
cp "$work/ghul-compiler/ghul-compiler" hosts/llvm/ghul
echo "native compiler: $(hosts/llvm/ghul)" >&2

asset="ghul-test-linux-$arch.tar.gz"
rm -rf hosts/ghul-test
mkdir -p hosts/ghul-test
fetch -o "$work/$asset" "https://github.com/ghul-lang/ghul-test/releases/download/v$runner/$asset"
tar -xzf "$work/$asset" -C hosts/ghul-test
echo "ghul-test: $runner" >&2

echo "$ROOT/hosts/ghul-test/ghul-test/ghul-test"
