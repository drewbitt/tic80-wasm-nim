#!/usr/bin/env bash
# Optimize a linked TIC-80 WASM module without risking the input on failure.
set -euo pipefail
if [[ $# != 2 ]]; then
  printf 'usage: %s INPUT.wasm OUTPUT.wasm\n' "$0" >&2
  exit 2
fi
input=$1
output=$2
command -v wasm-opt >/dev/null || { echo 'wasm-opt is required (install Binaryen).' >&2; exit 1; }
[[ -f "$input" ]] || { printf 'input file not found: %s\n' "$input" >&2; exit 1; }
# Stage beside the destination so the final rename stays on the same filesystem.
tmp=$(mktemp "${output}.tmp.XXXXXX")
trap 'rm -f -- "$tmp"' EXIT
# WASI SDK 34 output uses bulk memory. These features work with TIC-80 1.4.1;
# other compiler features may need different flags or a different runtime.
wasm-opt -Oz --enable-bulk-memory --enable-nontrapping-float-to-int --enable-sign-ext "$input" -o "$tmp"
before=$(wc -c < "$input")
after=$(wc -c < "$tmp")
(( after >= 8 )) || { echo 'wasm-opt produced an incomplete WASM file' >&2; exit 1; }
if (( after > before )); then
  cp -- "$input" "$tmp"
  after=$before
fi
mv -f -- "$tmp" "$output"
printf 'WASM: %d -> %d bytes (saved %d)\n' "$before" "$after" "$((before - after))"
