# postgres

A PostgreSQL client in pure Canon, over a TCP socket.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#postgres).

## Example

```canon
Database & Parameters & Password & Postgres & Query & Rows & Sql & User from postgres

Id = Int
Note = Id & Title
Notes = List(Note)

Run -> Nothing | Text ! Network & Output & Random
  ! Postgres = Postgres(Database = "app" & Host = "localhost" & Password = "secret" & Port = 5432 & User = "app")
  ! new Output = old Output then Encoded(Notes(Rows))
  Rows = Rows(
    Postgres
    & Query(Parameters = List("10") & Sql = "select id, title from notes where id > $1")
  )

Title = Text
```

A client for the PostgreSQL wire protocol, written in Canon over the
prelude's [TCP sockets](https://github.com/Almaju/canon/blob/main/docs/src/reference/stdlib.md#tcp-host-port-socket): no driver,
no component. `Postgres(Database & Host & Password & Port & User)`
connects and signs in (SCRAM-SHA-256, the server default, or a
cleartext password); it touches the `Network`, and `Random`, which draws
the SCRAM nonce.
`Rows(Postgres & Query)` runs one statement and answers its rows as a
JSON array of objects keyed by column name, so `Notes(Rows)` reads them
into your own types ([Reading and Writing
JSON](https://github.com/Almaju/canon/blob/main/docs/src/spec/types.md#reading-and-writing-json)). `$1`, `$2`, … take
`Parameters`, text values in order; `Query(Sql = "…")` alone has none.
Booleans and numbers arrive as JSON booleans and numbers (`NaN` and the
infinities, which JSON lacks, as strings), `json` and `jsonb` as JSON,
NULL as `null`, anything else as a string. The
server's message (`syntax error at or near …`, a failed password) and
a refused connection (`connection-refused`) are the errors; the
connection stays usable after a failed statement. No TLS yet.
