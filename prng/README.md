# prng

Seeded pseudo-random numbers that replay the same sequence.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#prng).

## Example

```canon,run
Below * Bound * Next * Seed <- prng

Stdout => Run {
    Seed("any text")
        -> Next
        -> Below(Bound(6))
        -> Sum(1)
        -> Print(Stdout)
    Ok()
}
```

Randomness without a host: the prelude's `Random -> GetRandomU64` draws from
`wasi:random`, which the browser and the HTTP handler world cannot
import, and a game or a test wants a reply it can replay. `Seed` is
an `Int`; `String -> Seed` hashes text into one, `seed -> Next` is
the next state of a linear congruential generator (31-bit, so the
arithmetic never overflows), and `seed -> Below(Bound(n))` reads a
number in `0 … n-1` from its high bits. The same seed always gives
the same sequence — `examples/tic-tac-toe` seeds the computer's move
from the board itself.
