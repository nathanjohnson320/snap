#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
SAMPLE="$ROOT/src/Snap/Args.selm"
OUT="$ROOT/build/smoke.png"

mkdir -p "$ROOT/build"

cd "$ROOT"
if erl -noshell -eval 'halt().' >/dev/null 2>&1; then
    selm snap "$SAMPLE" --out "$OUT"
elif command -v mise >/dev/null 2>&1; then
    mise x erlang@29.1 -- selm snap "$SAMPLE" --out "$OUT"
else
    echo "Erlang/OTP is required (erl and erlc on PATH)" >&2
    exit 1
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
