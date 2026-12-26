# openai-server

Answer the OpenAI chat API from a Canon handler, so any chat client can talk to your program as if it were a model.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#openai-server).

## Example

```canon
Answer & Asked & Chat & Model & Models & Reply from openai-server

Echoed = Reply

Request -> Echoed | MalformedJson
  Chat = Chat(Json(Text(Chunks(Request))))
  Echoed = Reply(Answer = "You said: {Asked(Chat)}" & Chat)

Request -> Response
  Response = Echoed when Method(Request) != "GET" & Echoed(Request) = Echoed
  Response = Models(Model = "echo") when Method(Request) = "GET"
  Response = Response(Body = Text(MalformedJson) & Headers() & Status = 400)
    when Method(Request) != "GET" & Echoed(Request) = MalformedJson
```

Point a client's "OpenAI compatible" provider at the handler: it lists
the models on `GET /v1/models` and posts each conversation to
`/v1/chat/completions`. Routing the two paths is the program's.

Reading the request: its body read as a `Chat` (`Chat(Json)`) holds the `Messages`
(each a `Role` and a `Content`), the `Model` the client picked and
whether it wants a stream (`Streams(Chat)`). `Asked(Chat)` is the
text of the last user message, and `Said(Content)` the text of any
message, its text parts joined when the client sent a list.
`Keyed(ApiKey = "…" & Request)` says whether the request carries that key
as its bearer token.

Answering: `Models(Model = "echo")` is the model list (a `Catalog`
for several), and `Reply(Answer = "…" & Chat)` the whole answer in the
form the client asked for, one JSON `Completion` or a `Streamed` body
of server-sent events.

An answer that takes time is a stream the program builds itself:
`Streamed(Chunks)` sends a `Stream(Text)` of events as they are
pulled, each one made by `Delta(Answer = "…" & Model)` for a piece of
text, `KeptAlive()` for a comment that holds the connection open while
nothing is ready, and `Finished(Model)` for the end of the answer.
