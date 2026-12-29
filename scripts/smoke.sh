#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
SAMPLE="$ROOT/src/Snap/Args.selm"
OUT="$ROOT/build/smoke.png"

mkdir -p "$ROOT/build"
"$ROOT/scripts/build-native.sh"

cd "$ROOT"
if command -v erl >/dev/null 2>&1; then
    selm snap "$SAMPLE" --out "$OUT"
else
    mise x erlang@29.1 -- selm snap "$SAMPLE" --out "$OUT"
fi

magic=$(dd if="$OUT" bs=8 count=1 2>/dev/null | od -An -tx1 | tr -d ' \n')
case "$magic" in
    89504e470d0a1a0a*)
        echo "smoke ok: $OUT"
        ;;
    *)
        echo "smoke failed: $OUT is not a PNG (magic=$magic)" >&2
        exit 1
        ;;
esac
