# baked in

The `ghul` command builds a program for one of three targets, named with `GHUL_TARGET` (or `--target` in a project), and fetches the tools a target needs the first time it builds for it:

* `GHUL_TARGET=dotnet ghul compile program.ghul` builds a .NET assembly, with `ghul-runtime.dll` and a `.runtimeconfig.json` beside it. The same files run with `dotnet` on Windows, Linux and macOS, so a program built on one runs on the others where .NET 10 is installed.
* `GHUL_TARGET=wasm ghul compile program.ghul` builds a WebAssembly module and a JavaScript loader, which run under Node.js on any of them, or in a browser.
* `GHUL_TARGET=llvm ghul compile program.ghul` builds a native executable, statically linked, which runs on any Linux of the same architecture without ghūl or .NET installed.

The native target is the one that makes a platform's own executable, and it only targets Linux, for the architecture of the machine doing the build: x64 or arm64. So it can't make a Linux executable on Windows, nor a Windows executable on Linux; between those two, the .NET and WebAssembly builds run on both.

Code that differs between targets carries `@IF.dotnet()`, `@IF.wasm()` or `@IF.llvm()`, or `@IF.not.` followed by the name, and the compiler compiles it only for the targets it names. In the program below, .NET reads the XML with its base class library, which the other two targets don't have.
