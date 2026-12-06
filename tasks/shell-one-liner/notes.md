The `ghul` command runs a program from its source, and `-` in place of a file name reads the source from standard input. So in a Unix shell a program can be given on one line, piped to `ghul`:

`echo 'use default; write_line("{1::10 |> map(n => n * n) |> sum()}")' | ghul -`

A `;` separates statements on one line. The program below is the same program, written as a file.
