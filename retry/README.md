# retry

Run an attempt again when it fails, waiting longer before each new try.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#retry).

## Example

```canon
Attempts & Backoff & Milliseconds & Retried & Schedule from retry

Config = Text

Path -> Config | IoError ! Disk
  ! Config = Text(Read(File(Path)))

Run -> Nothing | Text ! Disk & MonotonicClock & Output
  ! new Output
    = old Output
        then Retried(
               Schedule(Attempts = 3 & Backoff = Milliseconds(200))
               & (Nothing -> Config | IoError = Config(Path = "config.json"))
             )
```

`Schedule(Attempts & Backoff)` says how many times to try and how long to wait after the first failure. Each later wait is twice as long, so 3 `Attempts` with 200 `Milliseconds` waits 200 ms and then 400 ms.

`Retried(Schedule & (Nothing -> Config | IoError …))` asks the passage it is given until it answers, at most `Attempts` times. It gives the first answer, or the last refusal once the attempts are spent. The passage reads the values around it, like any passage given as a value, and the wait is the prelude's `Slept`, on the `MonotonicClock`.
