#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
NATIVE="$ROOT/native"

if ! command -v cargo >/dev/null 2>&1; then
    echo "cargo is required to build the codesnap NIF" >&2
    exit 1
fi

if ! command -v erlc >/dev/null 2>&1; then
    echo "erlc is required to build the codesnap NIF loader" >&2
    exit 1
fi

cd "$NATIVE"
# Keep the NIF next to this crate even if a parent process redirected Cargo's target dir.
unset CARGO_TARGET_DIR
cargo build --release

mkdir -p "$NATIVE/ebin" "$NATIVE/priv"

LIB=""
for candidate in \
    "$NATIVE/target/release/libcodesnap_raster.dylib" \
    "$NATIVE/target/release/libcodesnap_raster.so" \
    "$NATIVE/target/release/codesnap_raster.dll"
do
    if [ -f "$candidate" ]; then
        LIB=$candidate
        break
    fi
done

if [ -z "$LIB" ]; then
    echo "could not find compiled NIF library under native/target/release" >&2
    exit 1
fi

# Erlang load_nif looks for the path without an extension, then .so / .dylib.
cp "$LIB" "$NATIVE/priv/codesnap_raster.so"
cp "$LIB" "$NATIVE/ebin/codesnap_raster.so"
cp "$LIB" "$NATIVE/priv/libcodesnap_raster.so"
cp "$LIB" "$NATIVE/ebin/libcodesnap_raster.so"

erlc -o "$NATIVE/ebin" "$NATIVE/codesnap_raster.erl"
echo "built native/ebin/codesnap_raster.beam"
