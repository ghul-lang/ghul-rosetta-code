`ghul -h` lists the `ghul` command's commands and options, and `-h` after any command, such as `ghul run -h`, prints the same list. The REPL, started with `ghul repl`, lists its own commands with `:help`; among them, `:type` shows the type of an expression without running it, so `:type [1, 2, 3] |> map(n => n * n)` answers `int{}`.

In an editor with the ghūl extension, hovering over a name shows its declaration, and the text of a `///` comment written above it, as for `sum_of_squares` in the program below. The language reference is at https://ghul.dev.
