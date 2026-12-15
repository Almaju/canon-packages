# sqlite

SQLite for Canon programs: a database is a file, no host support needed.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#sqlite).

The package is the WIT of [`spin:sqlite`](wit/sqlite.wit) and a
component exporting it: SQLite built for WASI, under `components/`.
`canon build`, `run` and `test` link that component into the program, so
`Open("notes")` is the file `notes.db` in the program's directory, under
`canon run` or a stock `wasmtime run --dir .`.

## Example

```canon,run
Blob <- sqlite.spin.sqlite.sqlite.value
Error <- sqlite.spin.sqlite.sqlite.error
Execute <- sqlite.spin.sqlite.sqlite
Integer <- sqlite.spin.sqlite.sqlite.value
Null <- sqlite.spin.sqlite.sqlite.value
Open <- sqlite.spin.sqlite.sqlite
Real <- sqlite.spin.sqlite.sqlite.value
RowResult <- sqlite.spin.sqlite.sqlite.row-result
Text <- sqlite.spin.sqlite.sqlite.value
Value <- sqlite.spin.sqlite.sqlite.value

Line = String

Notes = String

Value => Line {
    Value -> (
        * Blob { "blob" }
        * Integer { `{Integer}` }
        * Null { "null" }
        * Real { "real" }
        * Text { Text }
    )
}

Unit => Notes {
    Open("notes") -> (
        * Err<Error> { "no database" }
        * Ok<Open> {
            Open -> Execute(List() * "CREATE TABLE IF NOT EXISTS notes (body TEXT)") -> (
                * Err<Error> { "create failed" }
                * Ok<Execute> {
                    Open
                        -> Execute(
                            List(Text("hello") -> Value)
                            * "INSERT INTO notes (body) VALUES (?)"
                        ) -> (
                        * Err<Error> { "insert failed" }
                        * Ok<Execute> {
                            Open -> Execute(List() * "SELECT count(*), max(body) FROM notes") -> (
                                * Err<Error> { "select failed" }
                                * Ok<Execute> {
                                    Execute.QueryResult.Rows
                                        -> Folded(
                                            Line("")
                                            * (Line * RowResult) => Line {
                                                RowResult
                                                    -> Folded(
                                                        Line
                                                        * (Line * Value) => Line {
                                                            `{Line}{Value -> Line};`
                                                        }
                                                    )
                                            }
                                        )
                                }
                            )
                        }
                    )
                }
            )
        }
    )
}

Unit => Program {
    Notes() -> Print
    Ok()
}
```

Each run inserts one note and prints the count and the latest body:
`1;hello;`, then `2;hello;`.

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
