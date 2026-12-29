# codesnap

CLI that turns a source file into a highlighted PNG of an editor window.

## Requirements

- Selm
- Erlang/OTP 29 (`erl`, `erlc`)
- Rust / Cargo, to build the SVG rasterizer NIF

On this machine Erlang is installed with mise but may not be the default:

```sh
mise x erlang@29.1 -- selm snap src/Main.selm
```

## Build the NIF

```sh
./scripts/build-native.sh
```

## Snap a file

From this directory:

```sh
selm snap src/Main.selm
selm snap src/Main.selm --out /tmp/main.png --lang selm --no-line-numbers
```

`selm snap` with no file prints usage. `./bin/codesnap --help` does the same; Selm itself swallows `--help` before a task can see it.

From anywhere:

```sh
./bin/codesnap path/to/file.gleam
```

Defaults:

- output: the input path with a `.png` extension
- language: from the file extension
- macOS-style window chrome and line numbers
- transparent background and a dark editor pane

## Test

```sh
selm test
./scripts/smoke.sh
```
