#!/bin/sh
# Starts burn-analyzer the ways an editor does and checks that `burn lsp` answers through it.
set -eu

exe="${1:-build/burn-analyzer}"
burn="$(command -v burn)"

"$exe" --version | grep -q "^burn-analyzer "
"$exe" --help | grep -q "burn lsp"

init='{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}'
quit='{"jsonrpc":"2.0","id":2,"method":"shutdown"}'
bye='{"jsonrpc":"2.0","method":"exit"}'
request() {
    printf 'Content-Length: %d\r\n\r\n%s' "${#init}" "$init"
    printf 'Content-Length: %d\r\n\r\n%s' "${#quit}" "$quit"
    printf 'Content-Length: %d\r\n\r\n%s' "${#bye}" "$bye"
}

request | BURN_PATH="$burn" "$exe" | grep -q '"capabilities"'
request | "$exe" | grep -q '"capabilities"'

if BURN_PATH="$(pwd)/$exe" PATH=/usr/bin:/bin "$exe" < /dev/null 2> err.txt; then
    echo "burn-analyzer ran itself"
    exit 1
fi
grep -q "not found" err.txt
rm -f err.txt
echo "burn-analyzer works"
