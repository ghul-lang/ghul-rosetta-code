ghūl has no aspect-oriented system: nothing can intercept a call to a function without the code that makes the call taking part. What it has are two ways to keep a feature's code in one place.

A function that takes a function and returns one wraps it with advice: code that runs before the call, sees its arguments, and runs after it with the result, and that could change either or skip the call. In the program below `advise` is that wrapper: the program writes it once, generically, and applies it to a method. Only a call through the wrapped function gets the advice; a call through `account.deposit` directly bypasses it.

`partial` adds members to a type declared elsewhere, properties that hold state among them, and `impl` makes the type implement a trait as well, so a feature's members and its state can live in a file of their own rather than in the class. Both work only in the assembly that declares the type.
