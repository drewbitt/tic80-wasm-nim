# Package

version       = "0.2.3"
author        = "JanAkali"
description   = "TIC-80 WASM Template"
license       = "MIT"
srcDir        = "src"


# Dependencies

requires "nim >= 2.0.0"

# Tasks

import std/os

proc get_args(task_name: string): tuple[flags: string, target: string] =
  let args = command_line_params()
  for arg in args[args.find(task_name) + 1 .. ^1]:
    if arg.startsWith "-": result.flags &= arg & " "
    else: result.target = arg
  if result.target == "": result.target = "src/main"

proc get_base_cart(target: string): string =
  let (dir, name, _) = target.splitFile()
  dir / name & ".tic"

task buildwasm, "Build wasm binary":
  let (flags, target) = get_args("buildwasm")
  exec("nim c -o:cart.wasm " & flags & target)

task buildsmall, "Build an optional size-optimized release WASM (requires Binaryen)":
  let (flags, target) = get_args("buildsmall")
  exec("nim c -d:release -o:cart.wasm " & flags & target)
  exec("bash tools/optimize-wasm.sh cart.wasm cart-small.wasm")

task buildcart, "Build wasm binary and import it to tic80 cart":
  rmFile("cart.tic")
  let (flags, target) = get_args("buildcart")
  let base_cart = get_base_cart(target)
  exec("nim c -o:cart.wasm " & flags & target)
  exec("tic80 --cli --fs=\"$PWD\" --cmd=\"load " & base_cart & " & import binary cart.wasm & save cart.tic & exit\"")

task runcart, "Build wasm binary, import to tic80 and run it":
  rmFile("cart.tic")
  let (flags, target) = get_args("runcart")
  let base_cart = get_base_cart(target)
  exec("nim c -o:cart.wasm " & flags & target)
  exec("tic80 --skip --fs=\"$PWD\" --cmd=\"load " & base_cart & " & import binary cart.wasm & save cart.tic & run\"")

task editcart, "Open base cart in tic80 editor":
  let (_, target) = get_args("editcart")
  let base_cart = get_base_cart(target)
  exec("tic80 --skip --fs=\"$PWD\" --cmd=\"load " & base_cart & " & edit\"")
