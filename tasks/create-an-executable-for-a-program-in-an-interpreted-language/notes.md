ghūl is a compiled language, but the `ghul` command can run a file of top-level statements from its source, as a script: with the program below saved as `hello.ghul`, `ghul hello.ghul` compiles it, keeps the result in a cache and runs it.

To ship the program as an executable instead, build it for the native target. `GHUL_TARGET=llvm ghul compile hello.ghul` prints the path of the executable it builds: on Linux, one statically linked file, which runs on a machine that doesn't have ghūl or .NET installed.
