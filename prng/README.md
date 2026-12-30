# prng

Seeded pseudo-random numbers that replay the same sequence.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#prng).

## Example

```canon,run
Bound & Drawn & Next & Seed from prng

Run -> Nothing ! Output
  ! new Output = old Output then "{Drawn(Bound = 6 & Seed = Next(Seed("any text"))) + 1}"
```

Randomness without a host: the prelude's `Random` draws from
`wasi:random`, which the browser and the HTTP handler world cannot
import, and a game or a test wants a reply it can replay. `Seed` is
an `Int`; `Seed("any text")` hashes a text into one, `Next(Seed)` is
the next state of a linear congruential generator (31-bit, so the
arithmetic never overflows), and `Drawn(Bound = 6 & Seed)` reads a
number in `0 … 5` from its high bits. A `Bound` of `0`
gives `0`. The same seed always gives
the same sequence — `examples/tic-tac-toe` seeds the computer's move
from the board itself.
