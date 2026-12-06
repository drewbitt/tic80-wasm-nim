# Exercise dynamic strings, ARC, graphics, and pixel readback across frames.
import tic80

var ticks = 0
var bytesSeen = 0

proc TIC() {.exportWasm.} =
  inc ticks
  for i in 0..<20:
    let label = "item-" & $(ticks * 20 + i)
    bytesSeen += label.len
  cls(Color0)
  rect(4, 4, 32, 32, Color8)
  print("OPTIMIZER SMOKE", 40, 4, Color15)
  pixset(11, 11, Color12)
  if pixget(11, 11) != 12:
    trace("\nOPTIMIZER_SMOKE_FAIL PIXEL\n")
    exit()
  if ticks == 120:
    if bytesSeen > 12000:
      trace("\nOPTIMIZER_SMOKE_PASS\n")
    else:
      trace("\nOPTIMIZER_SMOKE_FAIL STRING\n")
    exit()
