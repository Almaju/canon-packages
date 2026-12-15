# redis

A Redis client in pure Canon, speaking RESP over a TCP socket.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#redis).

## Example

```canon
Assignment <- redis
Expiration <- redis
Found <- redis
Key <- redis
Lookup <- redis
Missing <- redis
Password <- redis
Redis <- redis
Text <- redis
TimeToLive <- redis

Unit => Program {
    Host("localhost")
        -> Redis(Port(6379))?
        -> Password("secret")?
        -> Assignment(Key("greeting") * Text("bonjour"))?
        -> Expiration(Key("greeting") * TimeToLive(60))?
        -> Lookup(Key("greeting"))? -> (
        * Found => Unit { Found -> Print }
        * Missing => Unit { "nothing yet" -> Print }
    )
    Ok()
}
```

A client for Redis's RESP protocol, written in Canon over the
prelude's [TCP sockets](https://github.com/Almaju/canon/blob/main/docs/src/reference/stdlib.md#tcp-host-port-socket).
`Host(..) -> Redis(Port(..))?` connects; `-> Password(..)?` signs in
(`AUTH`). Each command that changes the store is a message piped into
the connection, which comes back for the next one: `Assignment` sets a
key (`SET`), `Deletion` removes it (`DEL`), `Expiration` gives it a
`TimeToLive` in seconds (`EXPIRE`). `Lookup` reads a key (`GET`) as
`Found` or `Missing`; `Incremented` adds one to a counter (`INCR`) and
answers its new value. Any other command goes through
`-> Reply(Command(List("LRANGE" * "queue" * "0" * "-1")))?`, whose
answer is a `Reply`: `Array`, `Bulk`, `Integer`, `Nil` or `Simple`.
`Key` is also the prelude's map key, so a file names the one it means
with `Key <- redis`; without it the checker reports the ambiguity. An
error reply (`WRONGTYPE …`, `WRONGPASS …`) and a refused connection
(`connection-refused`) are the errors. No TLS yet.
