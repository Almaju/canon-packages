# acp

The Agent Client Protocol, version 2: read and write every message between a chat app and an agent back-end, from either side.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#acp).

## Example

A back-end answering a prompt: the prompt is acknowledged, and the
answer arrives on its own, as updates of the session.

```canon,run
Agent * Block * Call * CancelRequest * CancelSession * Chunk * CloseSession * Failed * FromAgent * FromClient * Idle * Incoming * Info * Initialize * Line * ListSessions * MessageId * Name * NewSession * Notification * Outcome * Prompt * Rejected * Resolved * ResumeSession * Rpc * Running * Said * SessionId * Speaker * StopReason * Text * UnknownMethod * Update * Updated * Version * Welcomed <- acp

Answered = String

Sent = String

FromClient => Answered {
    FromClient -> (
        * CancelSession { "" }
        * CloseSession { "" }
        * Initialize {
            Initialize
                -> Welcomed(Name("echo") -> Info(Version("1")))
                -> Line
                -> Answered
        }
        * ListSessions { "" }
        * NewSession {
            NewSession.Id
                -> Resolved(SessionId("s1") -> Outcome)
                -> Rpc
                -> Line
                -> Answered
        }
        * Prompt {
            `{Prompt.Id -> Resolved(MessageId("u1") -> Outcome) -> Rpc -> Line}{
                Running() -> Sent(Prompt.SessionId)
            }{
                Agent()
                    -> Speaker
                    -> Chunk(MessageId("a1") * Text(`you said {Prompt.Content -> Said}`) -> Block)
                    -> Sent(Prompt.SessionId)
            }{Some("end_turn") -> StopReason -> Idle -> Sent(Prompt.SessionId)}`
        }
        * ResumeSession { "" }
    )
}

SessionId * Update => Sent {
    SessionId
        -> Updated(Update)
        -> Rpc
        -> Line
        -> Sent
}

Stdout => Run {
    Rpc("{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"session/prompt\",\"params\":{\"sessionId\":\"s1\",\"prompt\":[{\"type\":\"text\",\"text\":\"hello\"}]}}")
        -> Incoming -> (
        * Call => Unit { Call -> UnknownMethod -> Line -> print(Stdout) }
        * CancelRequest => Unit { Unit }
        * Failed => Unit { Unit }
        * FromAgent => Unit { Unit }
        * FromClient => Unit { FromClient -> Answered -> print(Stdout) }
        * Notification => Unit { Unit }
        * Rejected => Unit { Rejected -> Line -> print(Stdout) }
        * Resolved => Unit { Unit }
    )
    Ok()
}
```

Pure Canon over the prelude: no storage, no other package. Checked in
both directions against the official TypeScript SDK (2.16.0, its
`experimental/v2` entry) over stdio.

## The messages

`Rpc(line) -> Incoming` reads one message, whichever side sent it:

| `Incoming` | what it is | what to do |
|---|---|---|
| `FromClient` | `Initialize`, `NewSession`, `ListSessions`, `ResumeSession`, `CloseSession`, `Prompt`, `CancelSession` | the back-end answers |
| `FromAgent` | `Updated`, `Permission`, `Question` | the app shows it, and answers the last two |
| `Resolved`, `Failed` | the result or the error of a request sent earlier, by its `Id` | read its `Outcome` or `Fault` |
| `CancelRequest` | the other side gives up on a request | stop it |
| `Call`, `Notification` | a method the package has no type for, with its raw `Params` | `Call -> UnknownMethod`, or an extension of yours |
| `Rejected` | malformed, or missing a part | send it back: it is the error to answer |

Every message is written by the same types: `-> Rpc`, then the form its
transport takes. A request is answered by `Id -> Resolved(Outcome)`, the
`Outcome` built from what the method returns (`SessionId`, `Page`,
`MessageId`, `Verdict`, `Form`, or `Outcome()` for none) and read back
by the other side as `Outcome -> Opened?`, `-> Page?`, `-> Inserted?`,
`-> Verdict?`, `-> Form?` or `-> Introduction?`. The errors are ready
made: `UnknownMethod`, `UnknownSession`, `Misfit`, `Refusal`.

An `Updated` may be sent at any time, with no prompt behind it: that is
how a back-end that wakes up on its own writes to the app. Its `Update`
is a `Chunk` or a whole `Message` (of the `Agent`, the `User`, or a
`Thought`), a `ToolCall`, the session's title (`Titled`), its state
(`Running`, `RequiresAction`, `Idle`), or `ReplayComplete`.

A `Block` is made from `Text`, or from a `ResourceLink` (`Name * Uri`)
to show a file by its address: a picture, a video. `Content -> Said`
reads the text of a message, `Content -> Links` its resources.

A `Message` and a `Prompt` carry a `Meta`, the `_meta` object where ACP
lets two sides add what it does not define, under a name with a domain
(`example.com/sent`): `""` when there is none, `Meta -> Field(…)` to read it.

## The app

The same package on the other side: open the conversation, send a
prompt, and turn what comes back into something to show.

```canon,run
Block * Call * CancelRequest * Capabilities * Chunk * Content * Failed * FromAgent * FromClient * Id * IdempotencyKey * Idle * Incoming * Info * Initialize * Introduction * Line * Message * Meta * Name * Notification * Permission * Prompt * ProtocolVersion * Question * Raw * Rejected * ReplayComplete * RequiresAction * Resolved * Rpc * Running * Said * SessionId * Text * Titled * ToolCall * Unknown * Update * Updated * Version <- acp

Asked = Line

Shown = String

Text => Asked {
    Id("3")
        -> Prompt(
            List(Text -> Block) -> Content
            * None() -> IdempotencyKey
            * Meta("")
            * SessionId("s1")
        )
        -> Rpc
        -> Line
}

Update => Shown {
    Update -> (
        * Chunk { Chunk.Block -> Said }
        * Idle { "ready" }
        * Message { Message.Content -> Said }
        * ReplayComplete { "" }
        * RequiresAction { "waiting for you" }
        * Running { "working" }
        * Titled { "" }
        * ToolCall { `tool {ToolCall.ToolCallId}` }
        * Unknown { "" }
    )
}

Rpc => Shown {
    Rpc -> Incoming -> (
        * Call { "" }
        * CancelRequest { "" }
        * Failed { `refused: {Failed.Fault.Reason}` }
        * FromAgent {
            FromAgent -> (
                * Permission { Permission.Subject }
                * Question { Question.Subject }
                * Updated { Updated.Update -> Shown }
            )
        }
        * FromClient { "" }
        * Notification { "" }
        * Rejected { "" }
        * Resolved { `answered {Resolved.Id}` }
    )
}

Stdout => Run {
    Id("0")
        -> Initialize(
            {"elicitation":{"form":{}}}
                -> Raw
                -> Some
                -> Capabilities
                -> Introduction(Name("app") -> Info(Version("1")) * ProtocolVersion(2))
        )
        -> Rpc
        -> Line
        -> print(Stdout)
    Text("hello")
        -> Asked
        -> print(Stdout)
    Rpc("{\"jsonrpc\":\"2.0\",\"method\":\"session/update\",\"params\":{\"sessionId\":\"s1\",\"update\":{\"sessionUpdate\":\"agent_message_chunk\",\"messageId\":\"a1\",\"content\":{\"type\":\"text\",\"text\":\"hi\"}}}}")
        -> Shown
        -> print(Stdout)
    Ok()
}
```

A part that may be absent (`Capabilities`, `Details`) is an `Option` of
`Raw`, the JSON as it stands: `{…} -> Raw -> Some -> Capabilities`.

## Transports

- **stdio**, the transport of the specification: one `Line` per message.
- **HTTP**, still a draft of the protocol, server side only: `Welcomed`
  goes out as `ConnectionId -> Connected(Welcomed)`, every other post is
  answered `Accepted()`, and messages leave on a stream of `Event`, with
  `KeptAlive()` between them, as `Chunks -> Events`.

A Canon program cannot be the app over HTTP yet: Canon's own client
gives back a whole body, without its headers or its stream. The messages
are the same; the connection has to come from the host.

## Extensions

A method or an update whose name starts with `_` is yours. It arrives as
a `Call`, a `Notification`, or an `Unknown` update holding its JSON, and
an update leaves the same way:
`{"sessionUpdate":"_reaction","messageId":"a1","emoji":"👍"} -> Payload -> Unknown`.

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
