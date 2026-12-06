A ghūl string can't be changed, so a secret that becomes a string can't be erased: it stays in memory until the collector reuses the space. The program below keeps the card number out of strings. It reads standard input one character at a time, each as an `int`, into a list of characters that it creates at its full size before reading starts, so the list never copies itself to grow. It shows only the last four digits, and erases the list in a `finally`, so it overwrites the secret even if something fails part way through.

What stays out of the program's reach:

* The input reader and the operating system buffer the line before the program reads it, and nothing erases those buffers.
* On the native target the collector never moves an object, so the erased list is the only copy the program made. On .NET the collector can move objects when it compacts the heap, which can leave an earlier copy of the list's storage behind; a .NET program avoids that by pinning the memory, and ghūl can't pin a list. The WebAssembly engine's collector can also move objects, and nothing pins them there.
