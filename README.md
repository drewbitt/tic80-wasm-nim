# TIC80-WASM-Nim

**TIC80-WASM-Nim** is a template for building TIC-80 WASM carts using the Nim programming language.

> **Mirror.** The canonical repository is
> [codeberg.org/janAkali/tic80-wasm-nim](https://codeberg.org/janAkali/tic80-wasm-nim).
> This GitHub copy tracks `master` there and accepts no pull requests; send
> changes upstream.

## Getting Started

Follow the steps below to set up the project:

### Prerequisites

- [WASI-SDK](https://github.com/WebAssembly/wasi-sdk) installed anywhere on your system
- [TIC-80](https://tic80.com/) added to your system's `PATH`
- [Nim](https://nim-lang.org/) compiler (version 2.0.0 or higher)

### Installation

1. Clone the repository:
   ```bash
   git clone https://codeberg.org/janakali/tic80-wasm-nim
   cd tic80-wasm-nim
   ```

2. Set the `WASI_SDK_PATH` environment variable to point to your WASI-SDK installation:
   ```bash
   export WASI_SDK_PATH=/path/to/wasi-sdk
   ```

3. Verify that `tic80` is available in your `PATH`:
   ```bash
   tic80 --version
   ```

## Building and Running

This template provides two ways to build and run your project:

### Method 1: Using Nimble Tasks (Recommended)

The main way to build and run your project is through nimble tasks defined in `cart.nimble`

*Arguments after task name are passed to Nim compiler*

- **Build and run the cartridge**:
  ```bash
  nimble runcart            # debug build
  ```
  ```bash
  nimble runcart -d:release # release build
  ```

- **Build only (without running)**:
  ```bash
  nimble buildcart
  ```

- **Edit the base cartridge** (to modify sprites, sounds, or music):
  ```bash
  nimble editcart
  ```

### Optional: smaller release WASM

Install [Binaryen](https://github.com/WebAssembly/binaryen) so `wasm-opt` is on
`PATH`, then run:

```sh
nimble buildsmall
```

This builds the regular `cart.wasm` with release settings and writes a separate
`cart-small.wasm` using `wasm-opt -Oz`. To include it in a cartridge, load the
base `.tic` in TIC-80, run `import binary cart-small.wasm`, and save a new `.tic`.
The regular build and debug workflow remain available. Size and performance vary
by game; test the optimized cart on your target TIC-80 version. These flags were
tested with Binaryen 133, WASI SDK 34, and TIC-80 1.4.1.

Run `bash tests/test-optimize-wasm.sh` with Nim, `wasm-opt`, `tic80`, and GNU
`timeout` on `PATH` to check 120 frames of the original and optimized smoke cart.

You can also optimize a different existing WASM file:

```sh
bash tools/optimize-wasm.sh input.wasm output.wasm
```

### Method 2: Using Build Script

Alternatively, you can use the `build.sh` script if you prefer not to use nimble tasks. The script accepts an optional directory path as an argument:

- **Build and run main project**:
  ```bash
  sh build.sh
  ```

- **Or specify a project/demo directory**:
  ```bash
  # Build and run main project
  sh build.sh src

  # Build and run blockgame demo
  sh build.sh demo/blockgame
  ```

The build script compiles the Nim code to WebAssembly, imports it into the TIC-80 cartridge, and automatically runs the result.

## Demo Projects

The template includes two demo projects in the `demo/` directory:
- `blockgame/` - A simple tetris clone example
- `bunnymark/` - A performance testing demo

To run a demo:
```bash
sh build.sh demo/blockgame
```


## Exceptions

If you build in debug mode, you can get exception stacktraces and messages, by wrapping your code in `try: except:` block:

```nim
import tic80

var x = 20

proc main =
  dec x
  trace $(2 div x) # this will trigger division by zero and produce stack trace

proc TIC {.exportWasm.} =
  try: main()
  except Exception as e:
    trace "Traceback (most recent call last)\n" & getStackTrace(e) &
          "\n\nError: " & $e.name & ": " & e.msg
    texit()
```

## Contributing

Contributions are welcome! Please feel free to submit a pull request or open an issue on Codeberg.

## License

This project is licensed under the [MIT License](LICENSE).
