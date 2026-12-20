# retry

Run an attempt again when it fails, waiting longer before each new try.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#retry).

## Example

```canon
Attempts * Backoff * Milliseconds * Retried * Schedule <- retry

Unit => Program {
    Path("config.json") -> Program
}

Path => Program {
    Attempts(3)
        -> Schedule(Milliseconds(200) -> Backoff)
        -> Retried((Unit) => Result<String, IoError> { Path -> File -> Read })?
        -> String
        -> Print
    Ok()
}
```

`Schedule(Attempts * Backoff)` says how many times to try and how long to wait after the first failure. Each later wait is twice as long, so `Attempts(3)` with `Milliseconds(200)` waits 200 ms and then 400 ms.

`schedule -> Retried((Unit) => Result<T, E> { … })` runs the lambda until it gives `Ok`, at most `Attempts` times. It returns the first success as a `Retried<T>`, or the last error once the attempts are spent. The lambda reads the values around it, like any lambda, and the wait is the prelude's `Slept`.
