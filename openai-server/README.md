# openai-server

Answer the OpenAI chat API from a Canon handler, so any chat client can talk to your program as if it were a model.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#openai-server).

## Example

```canon
Answer * Asked * Chat * Model * Models * Reply <- openai-server

Echoed = Reply

Chat => Echoed {
    Answer(`You said: {Chat -> Asked}`) -> Reply(Chat)
}

Request => Result<Echoed, MalformedJson> {
    Request
        .body()
        -> String
        -> Json?
        -> Chat?
        -> Echoed
        -> Ok
}

Request => Response {
    Request.method() -> (
        * "GET" { Model("echo") -> Models }
        * String {
            Request -> Echoed -> (
                * Err<MalformedJson> {
                    MalformedJson
                        -> String
                        -> Body
                        -> Response(Headers() * Status(400))
                }
                * Ok<Echoed> { Echoed }
            )
        }
    )
}
```

Point a client's "OpenAI compatible" provider at the handler: it lists
the models on `GET /v1/models` and posts each conversation to
`/v1/chat/completions`. Routing the two paths is the program's.

Reading the request: its body read as a `Chat` holds the `Messages`
(each a `Role` and a `Content`), the `Model` the client picked and
whether it wants a stream (`chat -> Streams`). `chat -> Asked` is the
text of the last user message, and `content -> Said` the text of any
message, its text parts joined when the client sent a list.
`ApiKey("…") -> Keyed(Request)` says whether the request carries that key
as its bearer token.

Answering: `Model("echo") -> Models` is the model list (a `Catalog`
for several), and `Answer("…") -> Reply(Chat)` the whole answer in the
form the client asked for, one JSON `Completion` or a `Streamed` body
of server-sent events.

An answer that takes time is a stream the program builds itself:
`chunks -> Streamed` sends a `Stream<String>` of events as they are
pulled, each one made by `Answer("…") -> Delta(Model)` for a piece of
text, `KeptAlive()` for a comment that holds the connection open while
nothing is ready, and `Model -> Finished` for the end of the answer.
