# redis

A Redis client in pure Canon, speaking RESP over a TCP socket.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#redis).

## Example

```canon
Assignment & Expiration & Found & Key & Lookup & Missing & Password & Redis & TimeToLive from redis

Greeting = Text

Lookup -> Greeting
  Greeting = "nothing yet" when Lookup = Missing
  Greeting = Found when Lookup = Found

Nothing -> Stored | Text ! Network
  ! Stored = Redis(
    Expiration(Key = "greeting" & TimeToLive = 60)
    & Redis = Redis(
        Assignment(Key = "greeting" & "bonjour")
        & Redis = Redis(Password = "secret" & Redis = Redis(Host = "localhost" & Port = 6379))
      )
  )

Run -> Nothing | Text ! Network & Output
  ! new Output = old Output then Greeting(Lookup(Key = "greeting" & Redis = Stored()))

Stored = Redis
```

A client for Redis's RESP protocol, written in Canon over the
prelude's [TCP sockets](https://github.com/Almaju/canon/blob/main/docs/src/reference/stdlib.md#tcp-host-port-socket).
`Redis(Host & Port)` connects, which touches the `Network`;
`Redis(Password & Redis)` signs in (`AUTH`). Each command that changes the store is given with the
connection, which comes back for the next one: `Assignment` sets a
key (`SET`), `Deletion` removes it (`DEL`), `Expiration` gives it a
`TimeToLive` in seconds (`EXPIRE`). `Lookup` reads a key (`GET`) as
`Found` or `Missing`; `Incremented` adds one to a counter (`INCR`) and
answers its new value. Any other command goes through
`Reply(Command = ("LRANGE" then "queue" then "0" then "-1") & Redis)`,
a `Reply`: `Array`, `Bulk`, `Integer`, `Nil` or `Simple`.
`Key` is also the prelude's map key, so a file names the one it means
with `Key from redis`; without it the checker reports the ambiguity. An
error reply (`WRONGTYPE …`, `WRONGPASS …`) and a refused connection
(`connection-refused`) are the errors. No TLS yet.
