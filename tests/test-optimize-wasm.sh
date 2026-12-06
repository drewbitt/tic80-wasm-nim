#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
for tool in nim wasm-opt tic80 timeout; do
  command -v "$tool" >/dev/null || { echo "$tool is required" >&2; exit 1; }
done
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
nim c -d:release --nimcache:"$tmp/cache" -o:"$tmp/original.wasm" tests/optimizer_smoke.nim
cp "$tmp/original.wasm" "$tmp/input with spaces.wasm"
bash tools/optimize-wasm.sh "$tmp/input with spaces.wasm" "$tmp/output with spaces.wasm"
cmp "$tmp/original.wasm" "$tmp/input with spaces.wasm"
cp "$tmp/output with spaces.wasm" "$tmp/small.wasm"
# A failing optimizer must preserve both an existing destination and the input.
mkdir "$tmp/fake"
printf '#!/bin/sh\nexit 42\n' > "$tmp/fake/wasm-opt"
chmod +x "$tmp/fake/wasm-opt"
printf 'keep existing destination' > "$tmp/existing.wasm"
cp "$tmp/existing.wasm" "$tmp/expected"
if PATH="$tmp/fake:$PATH" bash tools/optimize-wasm.sh "$tmp/original.wasm" "$tmp/existing.wasm"; then
  echo 'expected optimizer failure' >&2; exit 1
fi
cmp "$tmp/existing.wasm" "$tmp/expected"
# An empty output from a broken optimizer must not replace the destination.
printf '#!/bin/sh\nexit 0\n' > "$tmp/fake/wasm-opt"
if PATH="$tmp/fake:$PATH" bash tools/optimize-wasm.sh "$tmp/original.wasm" "$tmp/existing.wasm"; then
  echo 'expected empty output to fail' >&2; exit 1
fi
cmp "$tmp/existing.wasm" "$tmp/expected"
# If optimization grows the module, publish the original bytes.
cat > "$tmp/fake/wasm-opt" <<'FAKE'
#!/usr/bin/env bash
set -eu
input=
output=
while (($#)); do
  if [[ $1 == -o ]]; then shift; output=$1
  elif [[ $1 != -* ]]; then input=$1
  fi
  shift
done
cp "$input" "$output"
printf 'larger' >> "$output"
FAKE
chmod +x "$tmp/fake/wasm-opt"
PATH="$tmp/fake:$PATH" bash tools/optimize-wasm.sh "$tmp/original.wasm" "$tmp/kept.wasm"
cmp "$tmp/original.wasm" "$tmp/kept.wasm"
# Check deliberate in-place optimization, too.
cp "$tmp/original.wasm" "$tmp/inplace.wasm"
bash tools/optimize-wasm.sh "$tmp/inplace.wasm" "$tmp/inplace.wasm"
cmp "$tmp/inplace.wasm" "$tmp/small.wasm"
for kind in original small; do
  pack=$(timeout -k 5 30 tic80 --cli --fs "$tmp" --cmd "new wasm & import binary $kind.wasm & save $kind.tic & exit" 2>&1)
  if ! grep -Fq "$kind.wasm imported :)" <<<"$pack" || ! grep -Fq "cart $kind.tic saved!" <<<"$pack"; then
    printf '%s\n' "$pack" >&2; exit 1
  fi
  output=$(timeout -k 5 30 tic80 --cli --fs "$tmp" --cmd "load $kind.tic & run & exit" 2>&1)
  if ! grep -Fxq 'OPTIMIZER_SMOKE_PASS' <<<"$output" || grep -Eqi 'OPTIMIZER_SMOKE_FAIL|\[trap\]|error:' <<<"$output"; then
    printf '%s\n' "$output" >&2; exit 1
  fi
  printf '%s: TIC-80 smoke passed\n' "$kind"
done
