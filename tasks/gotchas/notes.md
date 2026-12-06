These are constructs that compile and run, but do something that may be surprising.

A string is an ordinary object, and `==` on any object asks whether the two sides are the same object. Two literals with the
same spelling usually are, so the comparison looks right until one side is read
from a file or built at run time. `=~` compares the characters.

Two string literals separated only by white space are one literal, so a comma
left out of a list of strings joins two elements instead of failing to compile.
The comma is the fix, and reading the count is the cheap check.

`byte` is the signed type and `ubyte` the unsigned one, the reverse of .NET's
names for the same two types. Code that reads binary data wants `ubyte`.

What `filter` and the other stages return is a lazy sequence: nothing is
computed until something reads it, and every read starts from the beginning and
runs the stages again. Reading it twice does the work twice, and a stage with a
side effect repeats it. Build a list from it, with `LIST()`, when it is going to
be read more than once.
