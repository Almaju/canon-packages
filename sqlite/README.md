# sqlite

SQLite for Canon programs: a database is a file, with numbered migrations and a durable job queue.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#sqlite).

## Example

```canon,run
Claimed * Database * Enqueued * Finished * Job * Lease * Migrated * Name * Parameters * Payload * Queue * Ran * Schema * Statement * Steps * Whole <- sqlite

Stdout => Run {
    Name("notes")
        -> Database?
        -> Migrated(
            Name("notes")
                -> Schema(
                    List(
                        Statement("CREATE TABLE note (body TEXT)")
                        * Statement("CREATE VIEW notes AS SELECT count(*) AS n FROM note")
                    )
                        -> Steps
                )
        )?
    Name("notes")
        -> Database?
        -> Enqueued(Payload("hello") * Queue("notes"))?
    Name("notes") -> Database? -> Claimed(Lease(60) * Queue("notes"))? -> (
        * None => Unit { "nothing to do" -> print(Stdout) }
        * Some<Job> => Unit {
            Job.Payload -> print(Stdout)
            Name("notes")
                -> Database?
                -> Finished(Job.JobId)?
        }
    )
    Name("notes")
        -> Database?
        -> Ran(Parameters() * Statement("SELECT count(*) FROM job WHERE state = 'finished'"))?
        -> Whole
        -> print(Stdout)
    Ok()
}
```

The first run creates `notes.db`, applies both steps, and prints
`hello` then `1`; a second run applies nothing and prints `hello`, `2`.

## Statements

`Name("notes") -> Database?` opens the file `notes.db` in the
program's directory, creating it when missing. `database ->
Ran(Parameters() * Statement("…"))?` runs one statement and answers its
rows; a `?` in the statement takes the next of `List(Text("a") ->
Value * Integer(3) -> Value) -> Parameters` (`Value` and its variants
come from `sqlite.spin.sqlite.sqlite.value`). `row -> Cell(Column(2))`
reads a column as text, `row -> Whole(Column(1))` as an integer, and
`ran -> Whole` the first column of the first row, for a `count(*)`.
Every error is a `String`, so `?` carries it out.

## Migrations

A `Schema` is a `Name` and its `Steps`, the statements that built the
database, oldest first. `database -> Migrated(schema)?` runs the steps
this database has not run yet, in one transaction, and remembers how
many it ran in a table `migration`: call it every time the program
opens the database. A step that fails undoes the whole call and names
itself (`notes, step 2: …`), and the next call tries again.

Changing a schema is adding steps at the end: `DROP VIEW notes`, then
`CREATE VIEW notes AS …`. A step already applied is never read again,
so editing or removing one changes nothing on a database that ran it,
and shifts the count on one that did not: only append.

A database that existed before its program migrated takes its first
steps written to pass twice (`CREATE TABLE IF NOT EXISTS …`); later
steps need no such care. Schemas with different names keep separate
counts in the same file.

## Jobs

Work that must survive the process that asked for it: `database ->
Enqueued(Payload("…") * Queue("mail"))?` stores a job and answers its
`JobId`; `database -> Claimed(Lease(60) * Queue("mail"))?` hands the
oldest due job of that queue to one caller only, as `Some<Job>` (its
`JobId`, its `Payload`, and `Attempt`, 1 the first time). Then one of:

- `database -> Finished(JobId)?`: done.
- `database -> Retried(Delay(30) * JobId * Reason("…"))?`: due again in 30 seconds.
- `database -> Abandoned(JobId * Reason("…"))?`: never claimed again.

A worker that dies says none of them: once its lease is over, 60
seconds here, the job is claimed again with the next `Attempt`. A job
therefore runs at least once; give up on `Attempt` when once is the
limit. Jobs live in a table `job` (`queue`, `payload`, `state`,
`attempt`, `due`, `reason`, `at`) that the package creates by a schema
of its own, `sqlite.job`, and finished ones stay there until the
program deletes them.

## The component

Under the Canon sources, the package is the WIT of
[`spin:sqlite`](wit/sqlite.wit) and a component exporting it: SQLite
built for WASI, under `components/`. `canon build`, `run` and `test`
link that component into the program, so it runs under `canon run` or a
stock `wasmtime run --dir .` with no host support. `Open` and `Execute`
(`sqlite.spin.sqlite.sqlite`) are its two calls, for a program that
wants the rows with their column names.

## Rebuilding the component

`component/` is its Rust source (`rusqlite` with SQLite bundled). With
[wasi-sdk](https://github.com/WebAssembly/wasi-sdk) at `$WASI_SDK`:

```sh
cd component
CC_wasm32_wasip2="$WASI_SDK/bin/clang" AR_wasm32_wasip2="$WASI_SDK/bin/llvm-ar" \
  CFLAGS_wasm32_wasip2="--sysroot=$WASI_SDK/share/wasi-sysroot" \
  cargo build --release --target wasm32-wasip2
cp target/wasm32-wasip2/release/sqlite.wasm ../components/
```
