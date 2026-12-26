# AI Agent Guide for the ghūl Rosetta Code solutions

## Purpose

This guide is for AI agents and other automated contributors working in this repository. It holds
ghūl solutions to [Rosetta Code](https://rosettacode.org) tasks, which are written and tested here
before being posted to the wiki.

Read [README.md](./README.md) first for the layout and the workflow. Read
[GHUL.md](https://github.com/ghul-lang/ghul/blob/main/GHUL.md), the language reference in the
compiler's repository, rather than working from what you remember of the language: the syntax is
unusual enough that a half-remembered version of it produces confident, wrong code, and the build
is where you find out.

## The wiki page is the audience

A solution here is not a test fixture that happens to be readable. It is the artefact that goes on
a public page beside implementations in fifty other languages, and it is read far more often than
it is run. So:

- Follow the task's own wording, including the parts that look arbitrary. Solving a tidier nearby
  problem is the single thing most likely to draw an objection there.
- No scaffolding. No commented-out alternatives, no unused helpers, no `// TODO`.
- Prefer idiomatic ghūl to short ghūl. If a generator, a pipe chain, a union or an `if let` is the
  natural way to express the task, use it - that is the reason for the entry existing.
- Comment only where a reader who does not know ghūl would otherwise misread the code. A comment
  explaining what the task is, or narrating the algorithm line by line, is noise.
- The test has to hold the solution to something, which is not the same as the task being
  deterministic. A task built on randomness seeds its generator, or asserts the invariant the
  task is about - a cipher round-tripping, a generated position being legal - and prints that.
  A task whose input is a remote file ships the file here instead of fetching it: a fetched
  input makes the build depend on somebody else's uptime, and silently pins a wrong answer
  when the file changes.
- A task about time, a clock, a path or anything else whose output legitimately differs from one
  run to the next is solved as the task asks, and its test judges the run with `run.check` rather
  than a captured `run.expected` - with `run.args`, `run.session` and `run.exit.expected` where
  they apply. Output that can be made the same every time still should be.

## The style guide applies here

[`STYLE.md`](https://github.com/ghul-lang/ghul-style/blob/main/STYLE.md) in
[ghul-lang/ghul-style](https://github.com/ghul-lang/ghul-style) holds the terminology, tone and
code-style rules for everything in the ghūl ecosystem that a person reads. It was written for
`ghul-examples` and `ghul-dev`, and it governs the solutions here too: they are posted to a public
wiki, and they are carried on ghul.dev as runnable examples, so a reader meets them in the same
places they meet everything else that guide covers.

Read it before writing a solution or editing this repository's prose. What it asks for most often:

- **Ordinary domain words for identifiers.** `running_totals`, `smallest_factor`, `left`, `right`.
  Not abbreviations, and not an alias that shortens a name the reader already knows - `use wl =
  IO.Std.write_line` saves eight characters and costs every reader the lookup. A single letter is
  right only where the task itself uses it, or where it is the notation the problem is stated in.
- **Its vocabulary rules**, in the repository's prose and in a solution's identifiers alike:
  *anonymous function* rather than *lambda*, *local variable* rather than *binding* for what `let`
  defines. Each rule is about a sense rather than a spelling, and the guide says how to tell.
- **Its register** for `README.md` and for anything else here a person reads: plain declarative
  sentences, the mechanism as the subject, no em-dashes.

Three of its sections do not apply, because this repository's own rules are stricter or its
programs are shaped differently:

- **Code comments.** The guide says when to comment and how; "When a solution carries words, and
  when it does not" below says when an entry here carries any, and that wins. The guide's comment rules
  apply to this file, `README.md`, and the tooling under `tools/` and `scripts/`.
- **`entry()` first, with the work in named subroutines.** That is the shape of a tour file in
  `ghul-examples`. A solution here is a program with top-level statements.
- **Its "imitate these" and "flag these" lists.** Both name files in other repositories.

`AGENTS.md` is written for agents rather than for users, which the guide exempts from its register
rules; the vocabulary rules still apply to it.

## Write ghūl, not C# with odd syntax

Most of these pages carry a C# entry, and the two languages are close enough
that a reader could get from ours to theirs by swapping keywords. When that is
true of an entry, it is showing them nothing, and there was no reason to write
it.

So, in rough order of how often it comes up:

- **Thread with `|>` and the global pipe functions.** They are global
  functions and `Pipe[T]` declares none of its own, so a chain of them either
  threads or nests, and here it threads:
  `xs |> map(f) |> filter(p) |> join()`, never
  `join(filter(map(xs, f), p), ", ")`.
  The value the chain is about is its head, and every stage after it is
  `|> f()`, including the first: a function that transforms a value you
  already have - `runes`, `graphemes`, `words`, `digits`, `lines` - is a
  stage, so `text |> runes() |> count()`, never `runes(text) |> count()`.
  A function that produces a sequence from nothing, or from a parameter
  that is not the subject, is the head: `from(1) |> …`, `repeat(0, n) |> …`,
  `1::limit |> …`, `stream(seed, step) |> …`. A call with no chain after it
  is a call: `let points = runes(text)`, not `text |> runes()`.
- **Lean towards functions, but use the right tool.** A class earns its place
  when the task is itself about objects, when state and the operations on it
  belong together - a bitmap and its pixels, a parser and its cursor - or when
  it is otherwise plainly clearer than the alternative. What the lean is
  against is the class that carries no weight: two fields and one method where
  three functions would do is a transliteration of somebody else's entry, not
  encapsulation.
- **Prefer an expression body.** `=>` over `is` ... `si` wherever the body is an
  expression, including where that expression is an `if`, a `case`, or a block.
  Write a block expression parenthesised rather than with `val` ... `lav`: the
  two mean the same thing, and the parentheses are the spelling a reader from
  any language recognises as an expression. Where the block is the body of a
  `=>` or the right-hand side of an `=`, the opening paren ends the line with
  that token, the statements inside are indented one level, and the closing
  paren goes on a line of its own at the indent of the line that opened it:

```ghul
let stats = (
    let total mut = 0, largest mut = 0

    for x in xs do
        total = total + x
        largest = max(largest, x)
    od

    (total, largest)
)
```

  A short block is laid out the same way: the closing paren always has a line
  of its own. Never put the opening paren on the line below, or line the
  statements up under it. The formatter lays blocks out like this, as it does
  everything else ([Layout is the formatter's](#layout-is-the-formatters)).
- **An `if`, a `case` or a loop is never parenthesised.** Each is an
  expression closed by its own keyword, so `level + if c then 1 else -1 fi`
  and `if a then 4 else 0 fi + if b then 2 else 0 fi` read as they are.
  Nor is anything inside one: each arm of an `if` or `case`, and each loop
  body, is already a list of statements whose last is its value, so an arm
  that needs a local declares it straight after `then`:

```ghul
rebalance(tree: Tree) -> Tree =>
    case tree
    when n: Tree.NODE then
        let tilt = balance(n)

        if tilt > 1 then rotate_right(tree)
        elif tilt < -1 then rotate_left(tree)
        else tree
        fi
    else tree
    esac
```
- **A chain of `let ... in` is one `let`.** Three or more `let ... in` in a
  row stutter. Where the locals are short, declare them in one `let`,
  separated by commas, with `in` on a line of its own before the expression:

```ghul
distance(a: POINT, b: POINT) -> double =>
    let
        dx = a.x - b.x, dy = a.y - b.y,
        squared = dx * dx + dy * dy
    in
        Ghul.Math.sqrt(squared)
```

  Where an initializer spans several lines, or the locals run long, make the
  body a parenthesised block of `let` statements instead.

  `is` ... `si` is for the rest: a body that is long or whose control flow is
  involved, one that returns from the middle (a `return` inside a block exits
  the block, which works but misses its point), one that returns nothing and is
  called for its effect, and one whose result is housekeeping, such as a task or
  an error result, rather than the value the function exists to compute.

- **Open with `use default`.** It brings in `write_line`, the pipes and the collections, which is
  what almost every solution wants; name anything further on its own line after it. A `use` for
  something it already covers, such as `Collections.LIST`, says nothing and goes. Import a whole
  namespace where a solution uses more than a couple of its names, unless that collides with
  something the file already has; a name as common as `List`, `LIST`, `MAP` or `SET` is imported
  and written bare rather than reached through its namespace. Something uncommon that a solution
  names once, a static method in particular, is written with its namespace instead.
- **A `use` of a type the file declares goes straight after that declaration.** `use Suit.*`
  brings an enum's members or a union's variants into scope, and belongs on the line after the
  type's closing `si`, not with the `use` lines at the head of the file.
- **A function literal that only forwards its parameter is not written.**
  Where the body is one call or one operator and the parameter appears once,
  as a whole argument or operand, write the call with `*` in its place:
  `max_by(spread(box, *))`, `map(* + 1)`. Where the parameter is the only
  argument of a function with one overload, pass the function: `map(parse)`.
  An overloaded function, as most .NET statics are, keeps the `*`:
  `map(int.parse(*))`, since a bare `int.parse` gives overload resolution
  nothing to choose by, where the `*` takes its type from the formal it fills.
  The literal stays where the parameter is a receiver (`p => p.name`), appears
  twice, or sits inside a further expression.
- **A position comes from `find_index`, membership from `contains`.** A list or array
  position is `xs |> find_index(* == v)`, a `MAYBE[int]` tested with `?` or
  unwrapped with `!`, never `.index_of(v)` and a `-1` test. A string asks
  `s.contains(c)` rather than `s.index_of(c) >= 0`; `index_of` stays for where
  a substring is in a string.
- **Reach for what has no equivalent in the language next door.** `let x = e in`
  and `assert c else "..." in` as expressions, `if let` and `while let` in place
  of a test followed by a cast, unions with `case` pattern matching in place of
  a class hierarchy and a chain of type tests, generators in place of building a
  list to return, `rec` for a recursive function literal.

None of this is a licence to be clever. A solution that reaches for a construct
it does not need is as bad as one that reaches for none of them; the point is
that where ghūl has its own way of saying something, the entry should say it
that way.

## Keep a generic solution generic

Keep a generic solution generic: where a solution declares a generic type or function, keep its
type parameters and the signatures that carry them, even where every use is at one type.

## Write a type once

The compiler infers a local variable's type from its initializer and from how the variable is
used later in the same body, and a constructor's type arguments from its arguments, from the slot
the value goes into, and from later use. So most types in a solution need not be written, and a
type that is written where inference already has it is noise a reader has to check.

```ghul
let seen = SET()
seen.add(first)               // seen is SET[int]

let counts = MAP()
counts[word] = counts[word] + 1

let total = cast(count) * 2n     // the 2n operand pins the cast
```

Where a type does have to be written, write it once, at the site that needs it:

- On the constructor (`LIST[int]()`) rather than on the local, when nothing later pins the
  element type - a list that is only printed, say. A local declared at an interface type
  (`let rows: int[] = LIST()`) is the exception: the annotation is the point, so it stays and
  the constructor's arguments go.
- On the cast (`cast bigint(n)`) where no slot pins the target, rather than moving it to a `let`
  annotation. Where a slot does pin it - a typed initializer, an assignment, a return, an operand,
  an argument to a function with one applicable overload - `cast(n)` is enough.
- A `bigint` value from an integer literal is the literal with an `n` suffix (`1n`, `1000000n`),
  never `cast bigint(1)` or `bigint.one`. From an integer expression it is `cast(value)` where the
  slot pins it, and otherwise the constructor `bigint(value)`; a solution should use one of those
  two throughout rather than both.

Removing a type is the aim, moving it is not: a `LIST()` that only compiles once the local gains an
annotation has not gained anything, and the original spelling stays. Keep one solution consistent
with itself - `LIST[int]()` on one line and `LIST()` a few lines down, for no reason a reader can
see, is worse than either alone.

## A constructor that only captures its parameters is a primary constructor

A class or struct whose `init` does nothing but copy its parameters into members is written with a
primary constructor, which declares the same members and the same constructor in one line:

```ghul
struct POINT(x: double, y: double);

class CIRCLE(x: double, y: double, r: double): Shape is
    super(x, y);

    area() -> double => r * r * 3.14159
si
```

The forms for the cases around it:

- `init(..)` for a body that does more once the captures are done.
- `init(.., extra)` for a second constructor taking further arguments.
- `x: T private`, or naming the parameter `_x`, for state that is not public.
- `x: T field` for a real field rather than an auto-property, which is what a struct with a
  declared memory layout wants.
- `x: T init` for a parameter the constructor consumes rather than stores. A parameter whose value
  is stored is `private` or `_x`; writing `init` and then capturing it in the body says both
  things at once and means neither.

An explicit `init` stays where it does work the primary form cannot express, and where the task is
about constructors or member declarations themselves - say which in the pull request where it is
not obvious from the task. A task about reflection is not one of those unless listing the declared
members is its point, and the primary form declares the same members anyway.

## Arithmetic on a type of your own uses operators

Where a solution has vectors, points, matrices, complex or modular numbers, polynomials,
quaternions, intervals - anything a reader would write in notation - it defines the operators
rather than calling `plus(a, b)` and `times(p, k)`. A global operator works on a type the solution
did not declare, a tuple alias included:

```ghul
use Point = (x: double, y: double, z: double)

+(a: Point, b: Point) -> Point => (x = a.x + b.x, y = a.y + b.y, z = a.z + b.z)
*(p: Point, k: double) -> Point => (x = p.x * k, y = p.y * k, z = p.z * k)
```

and then `p + q * 2.0D` reads the way the mathematics does. The Unicode operator characters are
ordinary operators with sensible precedence, so a dot product is `a ⋅ b` and a cross product
`a × b` (GHUL.md, "operators"). A function can carry a non-ASCII name where that is the standard
mathematical one - `π`, `φ`, `ζ` - and every other identifier stays ASCII. A capital Greek letter
reads as non-snake-case, so `Σ` and `Γ` draw `non-snake-case-name` and need it suppressed to keep.
Keep a named function where there is no accepted symbol, and do not invent notation.

An operator declared this way is also a value, so ``points |> reduce(origin, `+)`` passes it to a
combinator by name, backtick-escaped so the operator reads as an identifier. The built-in
operators on the scalar types are instructions rather than methods and cannot be named that way,
so a fold over numbers takes a function literal, or `sum()`.

## Grids, vectors and matrices

A rectangular grid of values is a `T[,]`, not a list of lists and not a flat list indexed
`row * width + column`. `m[row, column]` reads a cell; iterating `m` gives its rows, `m.columns` its
columns, `m.transpose` the transpose (a view, not a copy) and `m.elements` every cell in row order.
`write_line(m)` prints its elements. Write a matrix as a matrix literal, where `;` ends a row:
`let m = [1.0, 2.0; 3.0, 4.0]` is a `double[,]` with no annotation. One written over several lines
puts one row on each. A nested literal of rows, `[[1.0, 2.0], [3.0, 4.0]]`, is a list of lists
unless a `T[,]` is expected of it, so don't use it for a matrix.
`repeat(x) |> MATRIX(rows, columns)` makes one to fill in, `cells |> MATRIX(rows, columns)` one
from a sequence in row order, and `rows |> MATRIX()` one from a pipe of rows. `T[,]` has no assigning
indexer, so a grid that is written to is a `MATRIX_2[T]`; a function that only reads one takes
`T[,]`. Watch for one index where two are meant: `m[i]` is row `i`, so a flat index left behind
still compiles. A buffer of fixed length that is only assigned by index is a `VECTOR`,
`repeat(x) |> VECTOR(n)`.

`use Ghul.LinearAlgebra` gives these and `T[]` the arithmetic for any numeric element type:
`+`, `-` and `*` by a scalar, `⊙` element by element, `⋅` (dot), `⊗` (outer and Kronecker),
`*` for the matrix product and matrix by vector, `**` to an integer power, and `identity`, `trace`,
`determinant`, `inverse` and `solve`. A solution uses them rather than writing its own. Where the
operation is itself the task (transposition, matrix multiplication, a determinant), the entry
shows both, the library call and the algorithm written out, as two parts: `01-with-the-library`
and `02-written-out` (see "Showing a task more than one way").

## Names a solution does not write

The pipe functions in `Ghul.Pipes` cover what a solution would reach into LINQ for, so a solution
does not name `System.Linq`. Nor `Ghul.Internal`, which holds the attributes carrying language
facts between assemblies and is not reachable from source; nor `MAYBE`, which is one of the three
carriers behind `T?` and is spelled `T?` wherever it is written.

A list of `n` copies of a value is `repeat(value, n) |> LIST()`, not
`LIST[T](System.Linq.Enumerable.repeat(value, n))`; `repeat(value)`, `from(start)` and
`from(start, step)` are the unbounded forms.

## A collection is built by a pipe, not by a loop

A list whose elements are a function of what it is built from is built by a pipe ending in the
collection's constructor - `LIST()`, `SET()`, `MAP()`, or `ARRAY()` for an array - not by
declaring an empty `LIST` and adding to it in a `for`:

```ghul
let doubled = values |> map(value => value * 2) |> LIST()
let flags = repeat(false, limit) |> LIST()
```

A grid is the same shape twice, with one rule: the outer level is `map` and never `repeat`, because
`repeat` evaluates its argument once and would hand every row the same list.

```ghul
let cells = 0..rows
    |> map(_ => repeat(0, columns) |> LIST())
    |> LIST()
```

No terminal at all where the result is read once: a pipe passed to a `for`, a `join`, or a
function taking a sequence is already what it needs, and a function whose callers only read its
result returns `T{}` rather than `T[]`. Where a result is read more than once, or indexed,
`list()` gives it as a `T[]`, computed once on first use and kept, materialised only as far as it
has been read, so an unbounded source needs no guessed limit:

```ghul
let primes = from(2) |> filter(is_prime) |> list()
```

`T[]` is `Collections.List[T]`, the read-only list, and an array is `ARRAY[T]`: an array is a
`T[]`, so a literal or an `ARRAY()` result passes wherever a `T[]` is expected. `ARRAY()` is for
when the work has to happen at that line: the source reads state that changes afterwards, the
elements start tasks or threads, several threads read the result, or a .NET API or the result's
meaning wants an array, and then the type it goes into is written `ARRAY[T]`. `LIST()` is for a
result that is then mutated. The `collect*` terminals are the older names for the same
constructors and are not written in new solutions.

Filling the grid by index afterwards does not change that: how the elements get there is a separate
question from how the rows are made.

An array literal is already a `T[]`, so `LIST(...)` around one builds a second collection to
hold the same elements: write the literal on its own where nothing mutates the value, and keep
`LIST` for a list something adds to, removes from, sorts in place or assigns by index. A type that
is written follows the same rule - a return type, parameter or field is `T[]` where nothing
downstream mutates it, and `MAP` and `SET` give way to `Map` and `Set` on the same terms. A
function that builds its result by mutation keeps a `LIST` local and returns it as a `T[]`,
which needs no conversion.

The loop stays where the body does more than add one element, where each element depends on the
ones already added, or where the list is being appended to rather than built.

A `for` disposes nothing it iterated, so a sequence holding a resource - a file being read a line
at a time - names its iterator and lets `let use` close it: `let use lines =
IO.File.read_lines(path).iterator`, then `for line in lines do`.

A count whose two ends are known is a range, `a..b` or `a::b`, choosing `::` where the task's
wording includes the last value. `from(start)` is for a count nothing bounds, which something
downstream ends - `take_while`, `find`, `first`, or a `take` counting results rather than
candidates.

```ghul
let eban = 1::limit |> filter(is_eban)
let first_twenty = from(1) |> filter(is_eban) |> take(20)
```

A fold that adds or multiplies is `sum()` or `product()`, and a sort into natural order is
`sort()` with no comparator. Both `sum` and `product` are global functions, so a local of either
name shadows the one being called and draws `shadowed-non-callable`: inline the expression, or
name the local for what the value is.

Swapping two values is one assignment, `(a, b) = (b, a)`, rather than three through a temporary.
One that runs long keeps `= (` on its line and breaks between the parentheses: a continuation line
opening with `(` would read as a new statement.

## A loop that computes one value is a function

The section above is about building a collection. This one is about the loop itself: a `while`
over two or three `mut` locals that walks, searches, merges or converges. Each of those has a
spelling in which the state is a parameter or a pattern rather than a variable, and that spelling
is the one to write when it is no longer than the loop and reads at least as plainly. A loop that
is the task's own shape stays a loop.

Which of these spellings is available is decided by the representation, before any loop is
written. A value the algorithm walks element by element - the digits of a number, the cells of a
row, the symbols of a numeral - is held as a sequence of those elements, `T{}`, least significant
first where position carries weight, and rendered to a `string` only in `to_string`. Held as the
string that displays it, every operation goes through indices, `mut` cursors and a carry
variable, and trimming leading zeroes is a loop; held as a sequence, addition is a `case` over
`([x, ..xs], [y, ..ys])`, negation is a `map`, and the trim is `skip_while`. A sequence pattern
matches a lazy `T{}` directly, so nothing is collected on the way.

```ghul
add(a: int{}, b: int{}) -> int{} =>
    case (a, b)
    when ([], _) then b
    when (_, []) then a
    when ([x, ..xs], [y, ..ys]) then
        case x + y
        when 2 then [-1] ++ add(xs, add(ys, [1]))
        when -2 then [1] ++ add(xs, add(ys, [-1]))
        else [x + y] ++ add(xs, ys)
        esac
    esac
```

- **A recursive function over `[]` and `[x, ..rest]`** where the algorithm is structural: a merge,
  a split, a fold the pipe functions do not have. The rest element is a view of the source, so
  peeling a list this way copies nothing.
- **A `case` over a tuple of sequences**, `when ([], _)`, `when ([x, ..xr], [y, ..yr])`, where two
  sequences are consumed together, in place of two indices and a `while`.
- **A nested recursive function** whose parameters are the loop's state, in place of a `while` over
  `mut` locals: a digit walk, a search, a convergence. `walk(remaining / base, total + digit)` says
  what the loop's two assignments did.
- **A `case` over a tuple as the whole body**, `case (n % 3, n % 5) when (0, 0) then ...`, where
  the branches test the same few values, in place of a chain of `if` and `elif`.
- **`from(start)` or a generator ended downstream** where the task asks for the first `n` results
  or for results until a condition, in place of a sieve or a table filled to a guessed limit.
- **`reduce`, `sum`, `count`, `find`, `any` and `all`** where the loop does one thing to each
  element, in place of a `mut` accumulator the loop updates.

```ghul
merge(xs: int[], ys: int[]) -> int{} =>
    case (xs, ys)
    when ([], _) then ys
    when (_, []) then xs
    when ([x, ..xr], [y, ..yr]) then
        if x <= y then [x] ++ merge(xr, ys) else [y] ++ merge(xs, yr) fi
    esac

digit_sum(value: int, base: int) -> int is
    walk(remaining: int, total: int) -> int =>
        if remaining == 0 then total
        else walk(remaining / base, total + remaining % base) fi

    walk(value, 0)
si
```

## Print a value in the form ghūl already gives it

Where interpolation already writes a value readably - a list as `[1, 2, 3]`, a tuple as
`(1, "one")`, a list of lists as `[[], [1], [1, 2]]` - print it that way, with `"{value}"`. Code
that rebuilds the text in another notation, such as braces for a set, is code the reader has to
read past to get to the answer. A list stands for a set without being written as one. Format the
output by hand only where the task asks for a form the default does not give.

## Write syntax directly, not through a helper

Don't write a helper whose body is syntax the language already has: a tuple, list or record
literal, a field read, an operator, a cast, or a call with its arguments reordered. Write the
syntax directly. A helper earns its place when its body computes something, or names a step the
task describes.

## Output that has to line up is ASCII

The wiki's monospace font has no box-drawing, geometric or most mathematical characters, so a
browser draws them from a fallback font where they are not the width of a space, and columns built
from them come out ragged. Where output depends on alignment - a board, a box, a tree's guide
lines, a table - draw it in ASCII (`+--+`, `|`, `\-`, `o`, `#`), or draw a picture instead.
Non-ASCII output is fine where nothing has to line up with it.

Columns are laid out by the interpolation itself, `"{name,-12}{score,5:F2}"`, rather than by
padding a string by hand. The alignment is part of what the entry shows a reader, and the test
will not catch it changing: see "Test requirements".

## Solutions are not marked `pure`

The pipe combinators take pure functions, and most of what a solution passes them is not provably
one, so `map` and `reduce` draw `impure-function-argument`. The fix is not to mark the solution's
helpers `pure`. That warning is advice - the call it sits on is judged on its own callee either
way - and a `pure` written only to silence it puts a keyword on a public wiki page that says
nothing about the task, in a repository that does not apply it anywhere else. It is suppressed in
`Directory.Build.props`, for every task and for the aggregate project alike.

`impure-function-value` is a different warning and is not suppressed: it fires where a function
that might store is put into a slot declared pure, and something downstream is then entitled to
trust it. If one appears, fix the code.

## A precedence trap

**A shift mixed with a bitwise operator needs parentheses.** `&`, `|` and `^` bind tighter than
`<<` and `>>` in ghūl, the opposite of C, so `nibble >> (3 - b) & 1` is
`nibble >> ((3 - b) & 1)` and reads the wrong bits. It compiles clean and produces plausible
output, which is the worst way to be wrong. Write `(nibble >> (3 - b)) & 1`. Mixing a bitwise
operator with a comparison needs no parentheses and is right as it reads, since bitwise binds
tighter than relational: `flags & bit == 0` is `(flags & bit) == 0`, unlike C.

## A suspected bug is not a reason to change the solution

A solution producing unexpected output through a pipe chain is not evidence
that the pipe machinery is broken. The first step is a minimal repro outside
the solution. Most suspected bugs turn out to be the solution's own: an
exclusive `..` range that counts one element short, an operator-precedence
surprise, a misread of the task text.

When a minimal repro reproduces the problem outside the solution, it is a
compiler bug, and a Rosetta Code entry is not the place to work around one.
Raise it in ghul-lang/ghul, mark the task blocked against the issue, and move
on to the next task. Rewriting the solution as an imperative loop instead
ships the workaround to the wiki, where it outlives the bug and teaches
readers an idiom that does not exist.

This is not a ban on imperative loops. A loop is the natural shape of some
tasks and the right choice there. It is the wrong choice when a pipe chain
is the natural shape and the only reason for the loop is a bug that has not
been confirmed.

## Solutions carry no statement terminators

A statement's terminator can be left off at the end of a line, and here it always is. The line
break is the terminator. Every task's own build carries `--warn-as-error redundant-semicolon`
from the root `Directory.Build.props`, so a stray `;` fails that task's build where it sits.

```ghul
use IO.Std.write_line

binary(value: int) -> string =>
    if value < 2 then "{value}" else "{binary(value / 2)}{value % 2}" fi

for value in [5, 50, 9000] do
    write_line(binary(value))
od
```

Two statements on one line still need the `;` between them, and so does a statement that ends on a
string literal followed by one that begins with one - without it the two literals chain into a
single literal across the line break. Both are rare enough in a solution that meeting one is a
reason to look at the line again. `GHUL.md`'s "statement terminators" section has the rules that
keep a wrapped expression unambiguous; the ones that come up here are that a continuation line
opens with `.` or `|>`, and that a wrapped operator expression carries the operator at the end
of the line rather than the start of the next.

## Keep lines narrow

A solution is read in a column, not in your editor: on Rosetta Code it sits in a fixed-width block,
and on ghul.dev it sits in a prose column narrower than that. A line that runs past the edge either
wraps in the middle of an expression or scrolls out of sight, and neither reads well.

**Never exceed 76 columns.** That comes from where the code is read rather than from habit.
ghul.dev renders an example in a prose column about 77 characters wide at the size it uses,
so a line past that scrolls out of sight - and the examples written for that site sit well inside
it, 99% of their lines at 68 columns or less. The usual 80 and 100 are already too wide here.

```sh
scripts/check-width.sh            # every line over the limits, worst first
```

The formatter wraps an expression that is simply long, at 76 columns
([Layout is the formatter's](#layout-is-the-formatters)).

Where a line is long because of what it says rather than how it is laid out, break it up: a local
variable for a sub-expression usually reads better than a continuation, and a long string of
output is better built than written out.

## Layout is the formatter's

Every source starts as the compiler's formatter writes it at 76 columns, and CI checks that it
stays so unless a `format-exempt` file says otherwise. Run it over what you change before opening
a pull request:

```sh
scripts/check-format.sh          # every source the formatter would change, as a diff
scripts/check-format.sh --fix    # rewrite them
```

What it does, so that a source written by hand already reads the same:

- Indentation is four spaces a level, and depends only on nesting: nothing is lined up under an
  opening bracket or the token above.
- A function header that does not fit puts one parameter a line, and `) -> T =>` on a line of
  its own.
- The right-hand side of `=`, `=>`, `return` and `yield` stays on the line where it fits.
  Otherwise one that opens with a bracket - a block, a tuple, an array literal, a call of a name -
  stays on the line and breaks inside its brackets, and anything else, a pipe chain, an `if` or a
  `case`, an operator chain, moves to the next line one level in.
- Arguments, tuples and parameters that do not fit go one a line between brackets on lines of
  their own. A last argument that is a function literal or an array literal hugs the call:
  `map(x =>` with its body on the next line, `f([` ... `])`.
- An array literal keeps the rows its author wrote - a board stays a board - and a row too long
  for the width is filled, as many elements a line as fit. One written on one line that does not
  fit is filled too when its elements are literals and names, and goes one a line otherwise.
- A pipe chain that does not fit puts every stage on a line of its own, `|>` first, one level
  in from its head.
- An operator chain that does not fit breaks after its lowest-precedence operators, with every
  operand at the first one's indent.
- An `if`, a loop, a `case` arm or a single-variable `let ... in` written on one line stays on
  one line where it fits, and one written over several lines stays that way. A header that does
  not fit - `if`, `elif`, `while`, `for`, a `when` list - puts the keyword alone, the condition
  one level in, and `then` or `do` alone.
- Two or more variables in one `let ... in` take block form: `let` alone, a variable a line,
  `in` alone, the body one level in. Write them so; a chain of single-variable `let ... in`
  lines is the same thing spelled longer.
- A string literal is never broken, nor a comment re-wrapped. A line that is long because of a
  string stays long; break the string into adjacent literals, or build it, to bring it in.

A `format-exempt` file names the sources to leave alone, one path a line relative to the task,
with the reason on a `#` line above. The formatter's layout is the baseline, not the law: where
it writes a line that reads worse than a hand layout would - a short `case` spread over five
lines, a pipe chain rejoined so its stages no longer line up with what each does, a table of
arguments wrapped out of its columns - lay it out by hand and name the source here, with the `#`
line saying what the hand layout shows that the formatter's does not. The line is for the next
reader, who otherwise runs `--fix` and undoes it. Two further cases always earn one: a source
that is also its own data - a quine, a program that reads its own text - because laying it out
differently changes what the program prints; and a source whose layout is itself what the entry
demonstrates, such as the Comments task's block comment inside a call. The formatter writes a
`\uXXXX` escape back as it was written, so a solution doesn't need an exemption for an escape.

A hand layout still keeps to 76 columns, four-space indentation that depends only on nesting,
and no statement terminators; what it chooses is where the breaks fall.

## Reaching shared state from a function

A solution with no `namespace` runs its top-level statements as the entry point,
and a `let` written there is visible to whatever is written below it: the
statements that follow, and the named functions declared after it. A function
written above the `let` it reads is an error, `global variable ... is used
before its declaration`, however late it is called, so a helper that reads one
goes below it.

```ghul
let rows = ["one", "three", "seventeen"]

widest() -> int =>
    rows |> reduce(0, (w, r) => if r.length > w then r.length else w fi)

write_line("{widest()}")
```

A bare `let` cannot be reassigned anywhere; a `let ... mut` can be reassigned
from later statements and from functions alike. Prefer the bare form and mutate
what it holds - a list, a map - rather than reassigning it, so nothing in the
file is written from two places.

A top-level `let ... mut` is the right shape when the state genuinely belongs
to the program: a counter the whole run advances, a seed the next draw reads.
These are short, often imperative programs, and a global that the program is
about is not a smell.

What to avoid is hoisting one function's working data up there so that a named
function can reach it without being passed anything. Passing what a function
needs as an argument is usually shorter, and always clearer.

The case that tempts hardest is a helper that has to carry state from one call
to the next - a cursor into a buffer. It belongs inside the function whose state
it is: a named function written among that body's statements is a local like
any other, and a `let ... mut` is captured by reference, so the helper reads and
writes the enclosing function's own state directly. A function literal in a
local variable is the same thing spelled another way.

```ghul
read_ppm(path: string) -> BITMAP is
    let raw = IO.File.read_all_bytes(path)

    let at mut = 0

    token() -> string is
        let from = at

        while at < raw.count /\ !space(raw[at]) do
            at = at + 1
        od

        return string(
            (from..at)
                |> map(index => cast char(raw[index]))
                |> ARRAY()
        )
    si

    assert token() =~ "P6" else "not a binary PPM"
si
```

The cursor stays where it belongs, and nothing outside `read_ppm` can reach it.
A helper that needs no state of its own is a global function taking what it
reads as an argument, as `space` is here.

Where the state and the operations on it are the subject rather than a detail
of one function - a bitmap that is filled, written and read back - a class says
so more plainly than either, and is the right answer. The preference for
functions is a lean, not a rule; see "Lean towards functions" above.

## When a solution carries words, and when it does not

Every published section lists its **notation**: a note above the code for each
ghūl construct in the source that a reader from another language may not know -
`T{}`, `T[]`, the `LIST`, `SET`, `MAP`, `STACK`, `QUEUE`, `LINKED_LIST` and
`ARRAY` types, `list()`, a collection constructor ending a pipe, `yield`, `|>`,
`&|>`, `*` as an argument, `=~` and `==`, pattern matching, `memo` - every one
that appears, in that fixed order: a note comes after the ones whose terms it
uses. A solution that declares a type named like one of those library types
gets no note for it, as the name is its own. The list is derived from the code
when the section is rendered (`tools/rosetta`, `notation.ghul`), from a fixed
table whose wording is the only wording, so every solution says the same thing
the same way. Nothing for it goes in the source: CI fails a source that carries
a comment block of notes (`scripts/construct-notes.pl --fix` removes one).
`dotnet run --project tools/rosetta -- notation <file>` shows the list a source
gets. Where the scan is wrong for a task, `"notation": false` in its `task.json`
leaves the list out. The notes say what a construct is, never why it was used,
and nothing about the algorithm. Beyond them, most solutions carry no words, and
that is the shape a reader of the wiki expects.

A comment that restates a formula the next lines compute, such as
`// C(n) = sum over i of C(i) * C(n - 1 - i)` above the function that sums it, is left out: a
reader who knows the formula doesn't need it, and one who doesn't won't learn it from one line.

When a reader would be left with a question, the first three answers are not
words at all, in this order:

1. **Fix the solution**, where the question is that it does something other
   than the task asks.
2. **Make the code say it**, where the question is a trick: rewrite the
   expression or rename the thing so it carries its own meaning.
3. **Retire or rework** a solution that does not really answer the task.

Only then:

4. A **note before the source**, `notes.md` beside it, for a general fact about
   the whole solution that a reader will recognise when they reach the code.
5. A **comment at a line**, for something local to that line.

What earns either:

- What the ghūl language is doing, where that is interesting or opaque to a
  programmer coming from another language and matters to the task. This is the
  main legitimate case. It states what happens; it never justifies or
  apologises for the language.
- A design choice of the program that a reader would otherwise have to infer:
  why a measurement is taken over a quarter of a swing, why a puzzle is
  shuffled by playing legal moves backwards. A few words.
- An explanation the task itself asks for. It has to carry the key fact rather
  than gesture at it, and the fact has to be taken from the code.

What does not:

- **Mathematics.** This is a site about programming languages. A reader either
  knows the mathematics and needs nothing, or does not and does not care. A
  note that would surprise a competent mathematician is the only exception.
- **The task restated**, the code narrated, or a standard technique named.
- **A fixed seed.** Everyone knows that seeding makes a run reproducible.
- **Jargon** that leaves the reader no wiser.
- A comment that **apologises for the language**. An entry that needs one
  should not be posted: park the task against the issue instead.

Everything here goes on a public wiki under the account of the person who posts
it, so anything written has to be something they could defend by pointing at
the code beneath it. Write plainly: a fact or a reason, never a sale. A value
comes from a computation rather than being read off one, and nothing
"leverages" anything. Mathematical notation is not neutral either: `a^b` reads
as the xor operator, so write what the code spells.

## Tasks that are not solved

The three cryptocurrency tasks - Base58Check encoding, Bitcoin/address validation and
Bitcoin/public point to address - are solved and published as ordinary tasks. Any other
cryptocurrency task is asked about before it is taken on.

## Adding a task

```sh
scripts/new-task.sh <slug> "<Rosetta task title>"
```

Then write the solution, run it, and capture the output:

```sh
dotnet run --project tasks/<slug>
dotnet ghul-test tasks/<slug>
scripts/capture.sh tasks/<slug>
```

Read the produced output before capturing it. `capture.sh` turns whatever the program printed into
the permanent expectation, so capturing without reading is how a wrong answer gets pinned as
correct.

Don't tag a new task unless it's slow. The compiler's CI builds and runs every task on each of its
pull requests, except the ones with a `tags` file that says `nightly`, which it only type-checks
until its nightly run. If `dotnet ghul-test tasks/<slug>` takes more than about 8 seconds and you
can't make the program faster without spoiling it, add the file beside the source:

```sh
echo nightly > tasks/<slug>/tags
```

Then record it in the ledger:

```sh
dotnet run --project tools/rosetta -- sync
```

`ledger/` is the authority on what has been done and what has been decided against. Never
edit a `task.json` status by hand - `sync` writes it. `sync` records the tasks in `tasks/` as
solved, but it never writes `published`: a section on the wiki that this ledger did not publish
came from another run of the repository, and `sync` reports those and exits non-zero rather than
adopting them, because a publish recorded without its hash is what makes a page unpublishable
later. When a task turns out not to be worth
doing, say so once and for all rather than leaving it to be reassessed:

```sh
dotnet run --project tools/rosetta -- set "Animate a pendulum" rejected needs-gui
```

The reasons are a fixed set - `needs-gui`, `needs-network`, `needs-interaction`,
`nondeterministic`, `needs-native-lib`, `output-unbounded`, `no-equivalent`, `excluded`,
`task-unclear` - and `blocked` is the one state that
comes back: it names a compiler or runtime issue and is retried when that closes.

`no-equivalent` is for a task about a feature ghūl does not have, where the task page asks languages
without the feature to leave the task out. Any other task of that kind is answered: see 'A task about
a feature ghūl does not have' below.

`excluded` is for a task this repository does not solve.

Four of the reasons are narrower than they read. `nondeterministic` is for a task whose output no
check can judge, rather than one that merely varies from run to run: a varying output is asserted
with `run.check`. `needs-native-lib` is for a task that needs a library you can't install on Linux.
If a task's point is calling a shared library, you can solve it: call the library through `@extern`
on a function without a body. `needs-interaction` is for a task with no output worth reading rather
than one that prompts: a prompting program is driven by `run.session` and a program reading a stream
by `run.in`. `needs-network` is narrower still: a task whose point is talking to a service is solved
against a stand-in for it, as below, and the reason is left for one where the live data or the
particular machine is the whole of the answer.

None of these reasons is for a task ghūl can do but the tests cannot run: one that needs a
display, a sound device, a terminal, a piece of hardware or a live service. That task is solved,
and tested as 'A task that cannot run where the tests do' describes.

### A task about a feature ghūl does not have

- Where a short program simulates the feature, the entry opens by saying that ghūl doesn't support it,
  in a `notes.md` of a sentence or two, and the program follows the note.
- Where nothing comes close, there isn't an entry. Reject the task with its reason. If the wiki has an
  entry of ours, `rosetta omit <slug> <reason>` removes it, marks the task page
  `{{omit from|Ghul}}` and records the rejection. Then delete `tasks/<slug>/`.
- Where the task asks for an explanation and not a program, the entry can be the note alone:
  `tasks/<slug>/` holds `notes.md` and a `task.json` with `task`, `url` and `status`, and no source,
  project or test. A `wiki-output.txt` beside them, where there is one, is shown below the note as
  output. Such a task isn't a program, so the index and the test runs leave it out.

### A task that reads or changes files

A task that reads, writes, renames or deletes files does it in its working directory, by relative
paths, and the files it starts with go in a `fixture/` directory beside its source. The test runs
the program in a fresh copy of `fixture/`, so the solution shows only the task: no scratch
directory, no change of directory and no clean-up. An empty directory is committed holding a
`.keep` file, and a fixture that starts empty is a `fixture/.keep` alone. List each fixture file in
`playground-files` (`fixture/input.txt`, `fixture/docs/.keep`) so the playground starts the run
with the same files. Where the task also asks about the file system root, the solution reports
what happens there, since a test can't arrange the root.

### A task that talks to a service

A client for HTTP, HTTPS, SMTP, DNS, FTP, SOAP or a web API is published against the real service,
and tested against a stand-in the published code never mentions. `tasks/https` is the model:

- `tasks/<slug>/<slug>.ghul` is the only file the wiki gets, so it is the task alone: the client in
  a function that takes whatever a stand-in has to replace (an endpoint, an `Http.Request`, a
  resolver's answer), and top-level statements that call it with the real service, the one the
  task names or the other entries use. No argument selects anything test-shaped.
- `tasks/<slug>/stand-in.ghul` holds the stand-in and an `@entry()` function, `test_entry`, that
  starts it on the loopback address, on a port the system picks, and calls the published
  function against it. The test runs that entry, so its output is the same on every run and
  needs no network.
- Neither file declares a namespace, so the two share names. A function the stand-in calls
  writes out its parameter and return types: one whose signature is left to inference is
  usable only from its own file. A `.ghulproj` suppresses `top-level-statements-not-run`, since
  under the test the published file's top-level statements are not the entry. The `ghul-project.json`
  at the root does that for every task that has one of its own.
- An HTTP or HTTPS client uses [ghul-net](https://github.com/ghul-lang/ghul-net), so the task has a
  `ghul-project.json`. The playground lets a program send requests only to the sites listed in
  ghul-playground's `web/wwwroot/http-origins.js`: `https://rosettacode.org` and
  `https://httpbin.org`. It doesn't follow redirects. For a program that reads one of those, list
  the targets as `wasm`, then `llvm`, and put `{ "build_targets": ["wasm", "llvm"] }` in `test.json`
  so the stand-in is tested on both. For any other site the target is `llvm` alone. Rosetta Code's
  API lets a program in a browser read it only if the request has `origin=*` in its query. Such a
  task takes its warning settings from the `ghul-project.json` at the root, so it doesn't write a
  `diagnostics` section. A change to the settings in `Directory.Build.props` goes in that file too.
- A TLS stand-in makes its certificate for the run, serves it with the `openssl` command, and
  passes a request that trusts only that certificate. Nothing accepts any certificate.
- A stand-in for a web API answers from a recorded reply shipped with the task, whose first line
  names the date it was captured.
- `tasks/<slug>/wiki-output.txt` is a run of the published file against the real service,
  recorded by hand, and `scripts/generate-wiki.sh` shows it in place of the test's output, which
  is the stand-in's answer. A long run is trimmed with an ellipsis. Where the service cannot be
  reached from here, or needs an account (sending email), there is no recording.
- `dotnet run --project tasks/<slug>` runs the test's entry, the stand-in, or `ghul run` in the
  directory of a task with a `ghul-project.json`. To run the published file against the real
  service, copy it to a directory of its own, with the `ghul-project.json` if it has one, and run
  it there.
- The task carries `playground-unsupported` unless it only sends HTTP requests to the sites the
  playground allows: the playground doesn't have sockets. It also carries one, and lists `llvm`
  alone, if a run sends more than a few dozen requests, such as one for every task on the wiki. A
  task's page on ghul.dev runs the program as soon as it opens, so every visit would send them all.

### A task that uses a library

A task names a library such as ghul-gui or ghul-net in its `ghul-project.json` by a compatible range
from the newest release, `"version": "^1.0.0"`, not `>=`. The range stops before the library's next
breaking release, which for a library before 1.0.0 is its next minor version. So that release can't
break `main` or a project a reader fetched. To move to it, change the range in every task that uses
the library, with whatever the solutions need, in one pull request. ghul-runtime keeps `>=`, as
`ghul new` writes it.

### A task that links with C of its own

A program that needs C code beside it keeps the `.c` file in its directory and names the object file
in its `ghul-project.json`, under `llvm.link`. The manifest's `pre-build` holds the command that
compiles it, `[["cc", "-c", "query.c"]]`, which `ghul` runs before every build.

Where the C program has the `main` and calls ghūl, the project's `kind` is `object` and each function C
calls has `@export`. The `post-build` command links the C with `out/llvm/<name>.o` and writes the
program to `out/llvm/<name>`, which is the file ghul-test runs. Name that file in `runs` as well, so
`ghul run` and `ghul test` run it. See
`use-another-language-to-call-a-function`.

Either way, list the C files in `playground-files`, so `ghul rosetta` fetches them. Show C of your own
in a comment in the solution, since the wiki page has only the ghūl source. C that the task gives
doesn't need that, because the reader has it already.

### A task that cannot run where the tests do

A task whose program needs something CI does not have - a display, a sound device, a terminal, a
joystick or tape drive, a browser, a live service with no stand-in - is not rejected for that. It
is solved as the task asks, and its test holds it to as much as can be checked without the
device:

- Where the device can be handed in - a path, a stream, a command to run, an endpoint - the
  published file takes it as a parameter, and a `stand-in.ghul` beside it runs the same code
  against a fake, as for a service above. The test runs the stand-in's entry and asserts its
  output, so the logic is checked on every run.
- Where it cannot, the task's `test.json` is `{ "run": false }`: CI builds the program, so it still
  compiles, and doesn't run it. A program that links with a system library, such as libX11 or
  libncursesw, has a `ghul-project.json` that names the library, and CI builds it for llvm only.
  Such a test carries no `run.expected`, `run.check`, `run.in`, `run.args`, `run.session`,
  `run.err.expected` or `run.exit.expected`, and fails if it does, since they describe a run that
  never happens.
- Either way the task carries `playground-unsupported`, saying what the playground lacks. The
  exception is a program whose only window is ghul-gui-gl's and which needs no event but `CLOSE`: the
  playground shows that window. Its `ghul-project.json` names the targets as `wasm`, then `llvm`, and
  its `test.json` is `{ "build_targets": ["wasm", "llvm"], "run": false }`.
- A run by hand on a machine that has the device is recorded in `wiki-output.txt`, as for a
  service. A built-only task without one has no output to show, so `scripts/generate-wiki.sh`
  leaves it out.
- A program that draws on an X11 display has its pictures taken on a virtual one by
  `scripts/x11-capture.sh <slug>`. The task's `x11-capture` file drives the program and says when
  to take each picture, as the script's header describes, and several pictures become one animated
  PNG. Commit the `<name>.png.expected` it writes and name it with an `<<image <name>.png>>` line in
  `wiki-output.txt`. Nothing compares the image, so run the script again when the drawing changes.
  The script draws the mouse pointer in where a picture needs it; the solution never does.

A rejection can also be reversed, when what made the task impossible stops being true. That is
`reopen`, and it takes the reason for the reversal rather than being a bare undo:

```sh
dotnet run --project tools/rosetta -- reopen "100 prisoners" "seeded, and the ~31% answer is the point"
```

The verdict being overturned is written into the entry's note, so a later run reads why the old
reason no longer holds instead of re-reaching it. Reopening without saying what changed just
sets the task up to be rejected again.

## Explanatory text

A note before the source is written as Markdown in `tasks/<slug>/notes.md`, or
beside a part's source for a task with parts: paragraphs, `#`/`##` headings,
bullet and numbered lists, `**bold**`, `*italic*`, `` `code` `` spans and
`[text](url)` links are the supported subset. `scripts/generate-wiki.sh` converts it to wiki markup and
places it ahead of the code. Render it on its own and read the result before
doing anything else with it:

```sh
dotnet run --project tools/rosetta -- render-notes tasks/<slug>/notes.md
```

**Show the user the rendered text and get it read before the branch is raised
for merge, and do not arm auto-merge on it.** The code in a task is covered by a
captured test; the prose is not, and unlike the code it makes a claim to the
reader rather than an assertion the test can check automatically. Follow
`raise-pr` as usual to open the pull request, but stop short of the auto-merge
step `land-pr` would otherwise arm immediately, and say plainly that the PR is
waiting on a person because it carries prose. This is independent of
publishing, which is already gated on an explicit request from the user -
README.md's 'writing explanatory text' has the detail.

## A command line a reader sees

A task the program takes arguments from carries them in `run.args`, one argument a line, and the
test runner starts it with them. The playground reads the same file, shows the arguments as a
command line, and lets a visitor edit it before running the task, so the line has two audiences:
it is an assertion and it is an example.

Write a command line worth reading rather than only one worth asserting. Command-line arguments
passes `first`, `second argument`, `--flag` and `last`: a visitor sees a line somebody might type,
and the space in the second still shows what quoting is for.

The playground quotes an argument containing whitespace or a quote, escaping either with a
backslash, so a line with a space in it means the same thing in both directions. The file itself
stays one argument a line.

## Running in the playground

Every entry links to the solution in the ghūl playground, which fetches the source from this
repository and runs it in the reader's browser. It compiles one source file against the ghūl
runtime, `ghul.raster`, `ghul-net`, `ghul-gui-gl`, `ghul-xml` and the parts of .NET that work in a browser, reads standard
input from a box under the output, shows the images a program draws, runs threads, and holds the
files a task ships in a filesystem of its own. What it rules out is a network connection other than
a request to Rosetta Code or httpbin.org, a child process, `Environment.exit` and a second source
file. Deciding whether a solution needs one of those takes reading it, so it is part of writing it:
a program that cannot run there carries a `playground-unsupported` file beside its source, one full
sentence saying why.
`scripts/generate-wiki.sh` writes that sentence in place of the link, and the playground shows it
to anyone who opens the program there. The link itself
transcludes the wiki's `Template:Ghul playground` and passes only the program's path, so the
wording is the template's rather than each entry's. README.md's 'running a solution in the
playground' has the detail.

A long run is not by itself a reason to withhold it. What a visitor cannot read is a page that
sits there saying nothing, and a program that says what it is doing may take as long as the task
needs. The playground runs five to ten times slower than the same program does natively, so:

- Under about three seconds natively, a solution needs nothing. The figure is the silence budget
  divided by the worst of that ten: what matters is not the number but whether someone could be
  left looking at a blank box for more than about half a minute.
- Over that, it prints something as it goes, and keeps printing: a line before the work saying it
  will take a while, a line per step, a count against an estimated total. That output is part of
  what the test captures, so it has to be the same on every run - a line per item rather than a
  timer. A figure that genuinely varies, an elapsed time among them, is allowed where a
  `run.check` asserts the part that does not vary and only that the rest was reported;
  `pi-to-1-million-digits` does exactly that.
- `playground-unsupported` is for what genuinely cannot run there: a network connection other
  than a request to Rosetta Code or httpbin.org, a child process, a filesystem, memory the browser
  will not give, or more than about a minute natively, which is ten minutes there even with the
  progress showing.

Thirty seconds of silence is the most a page should ever ask of someone; several minutes of
visible progress asks nothing at all.

### Which target to write for

Write a solution for the first of these that can run it:

1. WebAssembly, if the program can run in a browser without code that is there only to make that
   possible.
2. Native, built for llvm. X11 doesn't run in a browser, so a task that needs it is native only.

.NET is for browsers that can't run the WebAssembly program. Don't write a solution that only runs
on .NET, and don't use `System.*`, `Microsoft.*` or `DllImport` in a solution unless its task asks
for .NET. Use ghūl's own libraries (`Process`, `Net`, `Json`, `IO`, `Concurrency`), and `@extern` for
a C function. If the libraries don't have what a task needs, report it as a gap before you write the
solution another way.

`wasm-exempt.txt` and `wasm-never.txt` list the programs that don't run as WebAssembly, and
`llvm-exempt.txt` the ones that don't build or pass for llvm, each with the reason. Run a new
program with `dotnet ghul-test --config wasm tasks/<slug>` and
`dotnet ghul-test --config llvm tasks/<slug>`. Add a line only if the program can't avoid the
reason. "It uses a .NET API" isn't a reason for a new program: the solution has to change. If a
program's output is different on llvm or WebAssembly, report it as a compiler or runtime bug, and
don't code around it.

A program that is native only, or links with a system library, has a `ghul-project.json` in place
of a `.ghulproj`. Run it with `dotnet ghul-test --config projects tasks/<slug>`. Don't add it to the
exemption lists.

## Publishing, and the record of it

```sh
scripts/publish.sh <slug>...      # or --solved, for everything not yet on the wiki
```

That one command generates the markup, makes the edits, commits the digests the run wrote into
`ledger/`, pushes, and opens the pull request. Do not run `rosetta publish` directly, and do not
publish and leave the record to be committed afterwards.

The digest is the whole reason. `publish` writes each page's new digest into the ledger as it goes,
and a later run compares the live section against it to tell an edit somebody else made from one of
ours: a section whose digest is not the recorded one is refused rather than overwritten. A record
that never reaches `main` therefore does not merely go missing. It leaves every page it covers
unpublishable, and the refusal that follows months later reads as though a stranger had edited a
hundred pages at once.

The pull request needs nothing from anybody. `.github/workflows/ledger.yml` approves a change that
touches only `ledger/` and `tasks/*/task.json`. `scripts/publish.sh` arms auto-merge when it raises
the pull request, and it lands when the shards pass; the workflow only approves.
That path test is the whole distinction between what lands unread and what does not, so a
ledger-only pull request must carry nothing else - not a compiler pin, not a recaptured
expectation, not a solution. Raise those separately.


## Showing a task more than one way

A task worth showing two ways - the library call, and the same thing written out - is held as
parts: `tasks/<slug>/NN-name/`, each a whole program with its own project and its own test, each
becoming one `===heading===` section of the entry. `scripts/new-part.sh <slug> <NN-name>` scaffolds
one. `README.md` has the layout.

Reach for it when the two ways are genuinely different things a reader would want to see side by
side. A solution that prints several results is one part, not several.

## Test requirements

The integration tests must pass before a pull request merges. They are what CI runs, and they
build each task as they go.

| Step | How to run | Typical duration |
|------|-----------|------------------|
| One task's test | `dotnet ghul-test tasks/<slug>` | seconds |
| Integration tests | `dotnet ghul-test tasks` | minutes |

Locally, run the tests for the tasks you created or edited, and no others: name them on one command
line (`tasks/<slug-a> tasks/<slug-b>`). A new task has to be run anyway to capture its expectation,
and an edited one to show it still passes. A task nobody touched cannot have changed, and CI runs the
touched tasks on every pull request, the programs whose lines a program list change adds or removes,
and the whole suite whenever something outside the tasks changes other than documentation
(`scripts/tasks-to-test.sh` decides), so adding solutions
never calls for running all of them. Whether
to run the whole suite, or a subset, is a judgement call only when something every task depends on
has changed: the compiler or runtime version, `Directory.Build.props` or `Directory.Packages.props`,
the test runner or how the tests are run, or a shared script.

Build and run a single task with `dotnet run --project tasks/<slug>`.

- Each task directory is its own test case: the `test.json` and `*.expected` files sit beside
  the source. `scripts/new-task.sh` and `scripts/new-part.sh` scaffold them.
- Tests assert the program's output. There are deliberately no IL snapshots - a test folder with
  no `il.expected` has its IL ignored, and `capture.sh` will not create one.
- **The output comparison ignores changes in whitespace.** `run.expected` is diffed with `-b`, so
  a change to how columns line up passes a test that was captured before it, and `capture.sh`
  then has nothing to promote. Read the run, and where alignment is the point write the file
  rather than relying on a capture to notice.
- Which file a test asserts with depends on what the program does: `run.expected` for output that
  is the same every time; `run.check`, an executable judging `run.out` and passing by exiting
  zero, where it is not; `run.err.expected` for what the program wrote to standard error;
  `run.exit.expected` where a non-zero status is the subject, since without it any non-zero status
  fails; `run.args` for a command line; `run.in` for input sent and the stream closed;
  `run.session` for a program that prompts, answered a line at a time and echoed into the
  transcript; `<name>.png.expected` for an image, compared by bytes and then by pixels. A test
  carrying both `run.in` and `run.session` fails.
- A task whose output is drawn in a terminal, with colors, cursor movement or an animation redrawn
  in place, can carry a `terminal-capture` file: JSON with `columns`, `rows` and `frame_ms`. Its
  section then shows a picture of the terminal in place of the escape sequences, taken at publish
  time by `scripts/terminal-capture.sh` from the output `run.expected` asserts. The picture,
  `terminal.png`, is not committed and nothing compares it; `run.expected` stays the test.
- A compiler pass that throws writes an `exception:` line, and a test whose compiler output holds
  one fails on that alone, whatever it asserts.
- A failing test is your change. This repository's tests are pinned to output that was read and
  captured deliberately, so a failure means either the solution changed or the compiler did. Find
  out which before touching an expectation file.

Don't try to make the tasks build together as programs by wrapping solutions in an `entry()`
function. A task's source should read the way it will read on the wiki, and top-level statements
are the reason a ghūl entry there needs no wrapper at all. Each task is built and run on its own,
from its own folder.

## See also

- [README.md](./README.md) - layout and workflow
- [GHUL.md](https://github.com/ghul-lang/ghul/blob/main/GHUL.md) - language reference
