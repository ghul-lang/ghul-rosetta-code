The ghūl compiler is written in ghūl, about 230,000 lines of it, at https://github.com/ghul-lang/ghul. Each release is compiled by the release before it. After `dotnet tool restore`, which installs a published release, `dotnet build` builds the compiler from its source.

`build/bootstrap.sh` in the same repository shows the compiler compiling itself: it builds the compiler with the published release, then builds it again with the compiler it just built, and again, and checks that the last two builds are byte for byte the same. The compiler also builds itself as a native Linux executable and as WebAssembly, which is how the `ghul` command runs it on machines without .NET.

A whole compiler is too long to show here, so the program below is one in miniature: it compiles arithmetic to code for a stack machine and runs the result.
