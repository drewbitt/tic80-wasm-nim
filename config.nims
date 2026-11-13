from std/os import `/`

let wasi = getEnv("WASI_SDK_PATH")
if wasi == "" and not defined(nimsuggest):
  quit("\nError:\nDownload the WASI SDK (https://github.com/WebAssembly/wasi-sdk) " &
       "and set the $WASI_SDK_PATH environment variable!\n", QuitFailure)

switch("path", "." / "src") # so demos can `import tic80`

switch("cc", "clang")
switch("clang.exe", wasi / "bin" / "clang")
switch("clang.linkerexe", wasi / "bin" / "clang")

switch("os", "any")        # wasm is linux-like
switch("cpu", "wasm32")    # Target WebAssembly 32-bit
switch("gc", "arc")        # ARC is much more embedded-friendly
switch("threads", "off")   # WebAssembly doesn't support threads

switch("define", "posix")            # needed for --os:any
switch("define", "noSignalHandler")  # WASM has no signal handlers
switch("define", "useMalloc")        # Use system malloc for smaller binary
switch("noMain")                     # The only entrypoints are TIC and BOOT

switch("passC", "--sysroot=" & (wasi / "share" / "wasi-sysroot"))

switch("passL", "-mexec-model=reactor")
switch("passL", "-Wl,-zstack-size=106496")
switch("passL", "-Wl,--stack-first")
switch("passL", "-Wl,--no-entry")
switch("passL", "-Wl,--import-memory")
switch("passL", "-Wl,--initial-memory=262144")
switch("passL", "-Wl,--max-memory=262144")

when defined(release):
  switch("opt", "size")
  switch("panics", "on")     # Treat defects as errors for smaller binary
  switch("passC", "-flto")
  switch("passL", "-Wl,--strip-all,--gc-sections,--lto-O3") # removes unused Nim functions
else:
  switch("passL", "-Wl,--gc-sections")

  # From WASM-4 template. Uncomment if you don't need stack traces
  # switch("assertions", "off")
  # switch("checks", "off")
  # switch("stackTrace", "off")
  # switch("lineTrace", "off")
  # switch("lineDir", "off")
  # switch("debugger", "native")
