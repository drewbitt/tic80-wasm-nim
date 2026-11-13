import tic80

var x = 20

proc main =
  dec x
  trace $(2 div x) # this will trigger division by zero and produce stack trace

proc TIC {.exportWasm.} =
  try: main()
  except Exception as e:
    trace "Traceback (most recent call last)\n" & getStackTrace(e) &
          "\nError: " & $e.name & ": " & e.msg
    exit()
