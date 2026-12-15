# postgres

A PostgreSQL client in pure Canon, over a TCP socket.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#postgres).

## Example

```canon
Database <- postgres
Parameters <- postgres
Password <- postgres
Postgres <- postgres
Query <- postgres
Rows <- postgres
Sql <- postgres
User <- postgres

Unit => Program {
    Host("localhost")
        -> Postgres(Database("app") * Password("secret") * Port(5432) * User("app"))?
        -> Rows(Sql("select id, title from notes where id > $1") -> Query(List("10") -> Parameters))?
        -> Notes?
        -> Encoded
        -> Print
    Ok()
}

Id = Int

Note = Id * Title

Notes = List<Note>

Title = String
```

A client for the PostgreSQL wire protocol, written in Canon over the
prelude's [TCP sockets](https://github.com/Almaju/canon/blob/main/docs/src/reference/stdlib.md#tcp-host-port-socket): no driver,
no component. `Host(..) -> Postgres(Database * Password * Port * User)?`
connects and signs in (SCRAM-SHA-256, the server default, or a
cleartext password). `postgres -> Rows(query)?` runs one statement and
answers its rows as a JSON array of objects keyed by column name, so
`-> Notes?` reads them into your own types ([Reading and Writing
JSON](https://github.com/Almaju/canon/blob/main/docs/src/spec/types.md#reading-and-writing-json)). `$1`, `$2`, … take
`Parameters`, text values in order; `Sql(..) -> Query` alone has none.
Booleans and numbers arrive as JSON booleans and numbers, `json` and
`jsonb` as JSON, NULL as `null`, anything else as a string. The
server's message (`syntax error at or near …`, a failed password) and
a refused connection (`connection-refused`) are the errors; the
connection stays usable after a failed statement. No TLS yet.
