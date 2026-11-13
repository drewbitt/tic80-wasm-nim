import internal/tic80_raw except btn, btnp, tic_exit, tic_time
export tic80_raw except btn, btnp, tic_exit, tic_time

import std/macros
macro exportWasm*(def: untyped): untyped =
  result = def
  result[^3] = nnkPragma.newTree(
    ident("exportc"),
    nnkExprColonExpr.newTree(
      ident("codegenDecl"),
      newStrLitNode("__attribute__((export_name(\"$2\"))) $1 $2$3")
    )
  )

proc font*(text: cstring, x, y: int32, transColor, char_width, char_height: int8,
    fixed: bool, scale: int8, alt: bool): int8 {.discardable.} =
  ##  Print a string using foreground sprite data as the font.
  if transColor >= 0:
    let trans_colors = transColor.uint8
    tic80_raw.font(text, x, y, addr trans_colors, 1, char_width, char_height, fixed,
      scale, alt)
  else:
    tic80_raw.font(text, x, y, nil, 0, char_width, char_height, fixed, scale, alt)

proc map*(x: int32 = 0, y: int32 = 0, w: int32 = 30, h: int32 = 17,
          sx: int32 = 0, sy: int32 = 0, transColor: Color = Null, scale: int8 = 1,
          remap: int32 = -1) =
  ##  Draw a map region.
  if transColor.int8 >= 0:
    let trans_colors = transColor.uint8
    tic80_raw.map(x, y, w, h, sx, sy, addr trans_colors, 1, scale, remap)
  else:
    tic80_raw.map(x, y, w, h, sx, sy, nil, 0, scale, remap)

proc spr*(id, x, y: int32, transColor: Color = Null, scale: int32 = 1,
    flip: int32 = 0, rotate: int32 = 0, w: int32 = 1, h: int32 = 1) =
  ##  Draw a sprite or composite sprite.
  if transColor.int8 >= 0:
    let trans_colors = transColor.uint8
    tic80_raw.spr(id, x, y, addr trans_colors, 1, scale, flip, rotate, w, h)
  else:
    tic80_raw.spr(id, x, y, nil, 0, scale, flip, rotate, w, h)

proc ttri*(x1, y1, x2, y2, x3, y3, u1, v1, u2, v2, u3, v3: cfloat,
    texsrc: int32 = 0, transColor: Color = Null,
    z1: cfloat = 0, z2: cfloat = 0, z3: cfloat = 0, depth = false) =
  ##  Draw a triangle filled with texture.
  if transColor.int8 >= 0:
    let trans_colors = transColor.uint8
    tic80_raw.ttri(x1, y1, x2, y2, x3, y3, u1, v1, u2, v2, u3, v3, texsrc,
      addr trans_colors, 1, z1, z2, z3, depth)
  else:
    tic80_raw.ttri(x1, y1, x2, y2, x3, y3, u1, v1, u2, v2, u3, v3, texsrc,
      nil, 0, z1, z2, z3, depth)

proc btn*(index: Button): bool {.inline.} =
  ##  Get gamepad button state in current frame.
  tic80_raw.btn(index) > 0

proc btnp*(index: Button, hold: int32 = -1, period: int32 = -1): bool {.inline.} =
  ##  Get gamepad button state according to previous frame.
  bool tic80_raw.btnp(index, hold, period) and 1'u32

proc mouse*(): MouseState {.inline.} =
  ##  Get XY and press state of mouse/touch.
  result = MouseState()
  tic80_raw.mouse(addr result)

proc pmemset*(address: int32; value: int64) = pmem(address, value)
  ##  Update the persistent memory.
proc pmemget*(address: int32): uint32 = pmem(address, -1)
  ##  Access the persistent memory.

proc pixset*(x, y: int32; color: Color) = pix(x, y, color)
  ##  Set the color of a single pixel.
proc pixget*(x, y: int32): uint8 = pix(x, y, Null)
  ##  Get the color of a single pixel.

proc print*(text: string; x, y: int32; color: Color = Color15; fixed = false;
           scale: int32 = 1; alt = false): int32 {.discardable.} =
  ##  Print a string using the system font.
  print(cstring(text), x, y, color, fixed, scale, alt)

proc trace*(s: string) = trace(s.cstring)
  ##  Print a string to the Console.

proc trace*(arr: varargs[string, `$`]) =
  ## trace() that accepts one or more arguments and converts them to string, similar to `echo`
  var length = 0
  for str in arr: length += str.len
  var acc = newStringOfCap(length)
  for s in arr: acc &= s
  trace(acc.cstring)

proc exit*() {.noreturn.} = tic80_raw.tic_exit()
  ##  Interrupts program and returns to console.

proc time*(): cfloat = tic80_raw.tic_time()
  ##  Returns how many milliseconds have passed since game started.

proc NimMain() {.importc.}

proc BOOT() {.exportWasm.} =
  NimMain()
