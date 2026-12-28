# acp

The Agent Client Protocol, version 2: read and write every message between a chat app and an agent back-end, from either side.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#acp).

## Example

A back-end answering a prompt: the prompt is acknowledged, and the
answer arrives on its own, as updates of the session.

```canon,run
Agent & Block & Call & CancelRequest & CancelSession & Chunk & CloseSession & Failed & FromAgent & FromClient & Idle & Incoming & Info & Initialize & Line & ListSessions & MessageId & Name & NewSession & Notification & Outcome & Prompt & Rejected & Resolved & ResumeSession & Rpc & Running & Said & SessionId & Speaker & StopReason & UnknownMethod & Update & Updated & Version & Welcomed from acp

Answered = Text

FromClient -> Answered
  Answered = "" when FromClient = (CancelSession | CloseSession | ListSessions | ResumeSession)
  Answered = "{Line(Rpc(Resolved(Id(Prompt) & Outcome(MessageId = "u1"))))}{
    Sent(SessionId(Prompt) & Update = Running)
  }{
    Sent(
      SessionId(Prompt)
      & Update = Chunk(Block("you said {Said(Content(Prompt))}") & MessageId = "a1" & Speaker = Agent)
    )
  }{Sent(SessionId(Prompt) & Update = Idle(StopReason("end_turn")))}"
    when FromClient = Prompt
  Answered = Line(Rpc(Resolved(Id(NewSession) & Outcome(SessionId = "s1"))))
    when FromClient = NewSession
  Answered = Line(Welcomed(Info(Name = "echo" & Version = "1") & Initialize))
    when FromClient = Initialize

Incoming -> Answered
  Answered = "" when Incoming = (CancelRequest | Failed | FromAgent | Notification | Resolved)
  Answered = Answered(FromClient) when Incoming = FromClient
  Answered = Line(Rejected) when Incoming = Rejected
  Answered = Line(UnknownMethod(Call)) when Incoming = Call

Run -> Nothing ! Output
  ! new Output
    = old Output
        then Answered(
               Incoming(
                 Rpc(
                   "{{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"session/prompt\",\"params\":{{\"sessionId\":\"s1\",\"prompt\":[{{\"type\":\"text\",\"text\":\"hello\"}}]}}}}"
                 )
               )
             )

Sent = Line

SessionId & Update -> Sent
  Sent = Line(Rpc(Updated(SessionId & Update)))
```

Pure Canon over the prelude: no storage, no other package. Checked in
both directions against the official TypeScript SDK (2.16.0, its
`experimental/v2` entry) over stdio.

## The messages

`Incoming(Rpc("…"))` reads one message, whichever side sent it:

| `Incoming` | what it is | what to do |
|---|---|---|
| `FromClient` | `Initialize`, `NewSession`, `ListSessions`, `ResumeSession`, `CloseSession`, `Prompt`, `CancelSession` | the back-end answers |
| `FromAgent` | `Updated`, `Permission`, `Question` | the app shows it, and answers the last two |
| `Resolved`, `Failed` | the result or the error of a request sent earlier, by its `Id` | read its `Outcome` or `Fault` |
| `CancelRequest` | the other side gives up on a request | stop it |
| `Call`, `Notification` | a method the package has no type for, with its raw `Params` | `UnknownMethod(Call)`, or an extension of yours |
| `Rejected` | malformed, or missing a part | send it back: it is the error to answer |

Every message is written by the same types: `Rpc(…)`, then the form its
transport takes. A request is answered by `Resolved(Id & Outcome)`, the
`Outcome` built from what the method returns (`SessionId`, `Page`,
`MessageId`, `Verdict`, `Form`, or `Outcome()` for none) and read back
by the other side as an `Opened`, a `Page`, an `Inserted`, a `Verdict`,
a `Form` or an `Introduction`, or refused as `MalformedJson`. The errors are ready
made: `UnknownMethod`, `UnknownSession`, `Misfit`, `Refusal`.

An `Updated` may be sent at any time, with no prompt behind it: that is
how a back-end that wakes up on its own writes to the app. Its `Update`
is a `Chunk` or a whole `Message` (of the `Agent`, the `User`, or a
`Thought`), a `ToolCall`, the session's title (`Titled`), its state
(`Running`, `RequiresAction`, `Idle`), or `ReplayComplete`.

A `Block` is made from a text, or from a `ResourceLink` (`Name & Uri`)
to show a file by its address: a picture, a video. `Said(Content)`
reads the text of a message, `Links(Content)` its resources.

A `Message` and a `Prompt` carry a `Meta`, the `_meta` object where ACP
lets two sides add what it does not define, under a name with a domain
(`example.com/sent`): `Nothing` when there is none, `Field(Meta & "example.com/sent")` to read it.

## The app

The same package on the other side: open the conversation, send a
prompt, and turn what comes back into something to show.

```canon,run
Block & Call & CancelRequest & Capabilities & Chunk & Content & Failed & FromAgent & FromClient & Id & IdempotencyKey & Idle & Incoming & Info & Initialize & Introduction & Line & Message & Meta & Name & Notification & Permission & Prompt & ProtocolVersion & Question & Raw & Rejected & ReplayComplete & RequiresAction & Resolved & Rpc & Running & Said & SessionId & Titled & ToolCall & Unknown & Update & Updated & Version from acp

Asked = Line

FromAgent -> Shown
  Shown = Shown(Update(Updated)) when FromAgent = Updated
  Shown = Subject(Permission) when FromAgent = Permission
  Shown = Subject(Question) when FromAgent = Question

Incoming -> Shown
  Shown = "" when Incoming = (Call | CancelRequest | FromClient | Notification | Rejected)
  Shown = "answered {Id(Resolved)}" when Incoming = Resolved
  Shown = "refused: {Reason(Fault(Failed))}" when Incoming = Failed
  Shown = Shown(FromAgent) when Incoming = FromAgent

Nothing -> Opening
  Opening = Line(
    Rpc(
      Initialize(
        Id = Encoded(0)
        & Introduction(
            Capabilities = Raw({"elicitation":{"form":{}}})
            & Info(Name = "app" & Version = "1")
            & ProtocolVersion = 2
          )
      )
    )
  )

Opening = Line

Run -> Nothing ! Output
  ! new Output
    = old Output
        then "{Opening()}{Asked("hello")}{
               Shown(
                 Incoming(
                   Rpc(
                     "{{\"jsonrpc\":\"2.0\",\"method\":\"session/update\",\"params\":{{\"sessionId\":\"s1\",\"update\":{{\"sessionUpdate\":\"agent_message_chunk\",\"messageId\":\"a1\",\"content\":{{\"type\":\"text\",\"text\":\"hi\"}}}}}}}}"
                   )
                 )
               )
             }"

Shown = Text

Text -> Asked
  Asked = Line(
    Rpc(
      Prompt(
        Content = List(Block(Text))
        & Id = Encoded(3)
        & IdempotencyKey = Nothing
        & Meta = Nothing
        & SessionId = "s1"
      )
    )
  )

Update -> Shown
  Shown = "" when Update = (ReplayComplete | Titled | Unknown)
  Shown = "ready" when Update = Idle
  Shown = "tool {ToolCallId(ToolCall)}" when Update = ToolCall
  Shown = "waiting for you" when Update = RequiresAction
  Shown = "working" when Update = Running
  Shown = Said(Block(Chunk)) when Update = Chunk
  Shown = Said(Content(Message)) when Update = Message
```

A part that may be absent (`Capabilities`, `Details`) is `Nothing | Raw`,
`Raw` being the JSON as it stands: `Capabilities = Raw({…})`.

## Transports

- **stdio**, the transport of the specification: one `Line` per message.
- **HTTP**, still a draft of the protocol, server side only: `Welcomed`
  goes out as `Connected(ConnectionId & Welcomed)`, every other post is
  answered `Accepted()`, and messages leave on a stream of `Event`, with
  `KeptAlive()` between them, as `Events(Chunks)`.

A Canon program cannot be the app over HTTP yet: Canon's own client
gives back a whole body, without its headers or its stream. The messages
are the same; the connection has to come from the host.

## Extensions

A method or an update whose name starts with `_` is yours. It arrives as
a `Call`, a `Notification`, or an `Unknown` update holding its JSON, and
an update leaves the same way:
`Unknown(Payload({"sessionUpdate":"_reaction","messageId":"a1","emoji":"👍"}))`.

## Left out

- Version 1: a client that only speaks it is refused with the error the
  protocol gives (`Unsupported`, `-32022`). Version 2 is in Preview and
  may still change.
- Authentication, configuration options, deleting a session, MCP
  servers and extra directories: the methods arrive as `Call`, the parts
  are not read.
- Plans, usage, terminals and notices: they arrive as `Unknown` updates.
- `Question` is a form only, not a link to open.

Some names (`Name`, `Info`, `Directory`, `Unknown`) may be declared by
another module too: write their import by hand, `canon check --fix` does
not choose.
