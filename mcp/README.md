# mcp

A Model Context Protocol server: declare tools, answer JSON-RPC, and sign Claude connectors in with OAuth and PKCE.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#mcp).

## Example

```canon,run
Answer & Content & Description & InputSchema & Instructions & Invocation & Name & Notified & Reply & Returned & Rpc & Server & Tool & Tools & Version from mcp

Greeter = Server

Greeter & Rpc -> Told | MalformedJson
  Told = "notified" when Reply(Rpc & Server = Greeter) = Notified
  Told = Answer when Reply(Rpc & Server = Greeter) = Answer
  Told = Returned(Content = "hello {Decoded(Field(Arguments(Invocation) & "who"))}" & Invocation)
    when Reply(Rpc & Server = Greeter) = Invocation

Nothing -> Greeter
  Greeter = Server(
    Instructions = "Greet people by name."
    & Name = "greeter"
    & Tools = List(
        Tool(
          Description = "Greets someone."
          & InputSchema = {"type":"object","properties":{"who":{"type":"string"}},"required":["who"]}
          & Name = "greet"
        )
      )
    & Version = "1"
  )

Run -> Nothing | Text ! Output
  ! new Output
    = old Output
        then Told(
               Greeter()
               & Rpc = "{{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"tools/call\",\"params\":{{\"name\":\"greet\",\"arguments\":{{\"who\":\"Ada\"}}}}}}"
             )

Told = Text
```

Pure Canon: no storage, no host component.

## The protocol

A `Server` is its `Name`, `Version`, `Instructions` and `Tools`; a `Tool`
is a `Name`, a `Description` and an `InputSchema` (a JSON Schema, written
as a JSON literal). `Reply(Rpc & Server)` reads one JSON-RPC
message and is one of three things:

- an `Answer`, ready to send: the reply to `initialize`, `ping` and
  `tools/list`, or a JSON-RPC error (malformed JSON, an unknown method,
  a tool that was not declared);
- an `Invocation`, a `tools/call` for a declared tool, which the program
  runs itself: look at `Name(Invocation)`, read `Arguments(Invocation)`
  (the `arguments` object, `{}` when absent), then answer with
  `Returned(Content = "…" & Invocation)`, or with
  `Failed(Failure = "…" & Invocation)` when the tool failed;
- `Notified`, a notification, which takes no answer.

`Replied(Json)` is the `200` response of any JSON the package builds (an
`Answer`, a `Returned`, a `Failed`, a metadata document, a `Token`),
`Accepted()` the `202` of a notification, and `Denied("…")` the
`400` of a refused token request.

## Behind OAuth

A connector added on claude.ai signs in with OAuth 2.1 and PKCE. Codes
and tokens are signed with a `Secret` (HMAC-SHA-256) and carry their own
expiry, so the server keeps nothing: a code lives ten minutes, a token
one year, and changing the secret revokes every token at once. A code
is not marked as used; it is worth nothing without the verifier whose
`S256` challenge it carries, which is checked.

```canon
Accepted & Answer & Authorization & Authorized & Bearer & ClaudeCallbacks & Content & Created & Denied & Description & Endpoint & Granted & InputSchema & Instructions & Invocation & Issuer & Name & Notified & Redirects & Registered & Registration & Replied & Reply & ResourceMetadata & Returned & Rpc & Secret & Server & ServerMetadata & Token & TokenRequest & Tool & Tools & Unauthorized & Version from mcp

Consented = Response
Exchanged = Response
Greeter = Server
Heard = Response

Nothing -> Greeter
  Greeter = Server(
    Instructions = "Greet people by name."
    & Name = "greeter"
    & Tools = List(
        Tool(
          Description = "Greets someone."
          & InputSchema = {"type":"object","properties":{"who":{"type":"string"}}}
          & Name = "greet"
        )
      )
    & Version = "1"
  )

Nothing -> Site
  Site = "https://example.com"

Request & Secret & Unix -> Consented
  Consented = Denied("no path") when SignedIn(Request) = True & Path(Request) = Nothing
  Consented = Denied(Text)
    when SignedIn(Request) = True
      & Path(Request) = Path
      & Granted(Authorization = Path & Redirects = ClaudeCallbacks() & Secret & Unix) = Text
  Consented = Response(Body = "" & Headers(Headers() & "location" & Granted) & Status = 302)
    when SignedIn(Request) = True
      & Path(Request) = Path
      & Granted(Authorization = Path & Redirects = ClaudeCallbacks() & Secret & Unix) = Granted
  Consented = Response(Body = "sign in first" & Headers() & Status = 401)
    when SignedIn(Request) = False

Request & Secret & Unix -> Exchanged
  Exchanged = Denied(Text) when Token(Secret & TokenRequest = Text(Chunks(Request)) & Unix) = Text
  Exchanged = Replied(Token)
    when Token(Secret & TokenRequest = Text(Chunks(Request)) & Unix) = Token

Request & Secret & Unix -> Routed
  Routed = Consented(Request & Secret & Unix) when Route(Request) = "GET /authorize"
  Routed = Created(Registered(Registration = Text(Chunks(Request))))
    when Route(Request) = "POST /register"
  Routed = Exchanged(Request & Secret & Unix) when Route(Request) = "POST /token"
  Routed = Replied(ResourceMetadata(Endpoint = "https://example.com/mcp" & Issuer = Site()))
    when Route(Request) = "GET /.well-known/oauth-protected-resource"
  Routed = Replied(ServerMetadata(Site()))
    when Route(Request) = "GET /.well-known/oauth-authorization-server"
  Routed = Response(Body = "not found" & Headers() & Status = 404)
    when Route(Request)
      != ("GET /.well-known/oauth-authorization-server"
            | "GET /.well-known/oauth-protected-resource"
            | "GET /authorize"
            | "POST /mcp"
            | "POST /register"
            | "POST /token")
  Routed = Served(Request & Secret & Unix) when Route(Request) = "POST /mcp"

Request & Secret & Unix -> Served
  Served = Heard(Rpc = Text(Chunks(Request)))
    when Header(Request & "authorization") = Header & Authorized(Bearer = Header & Secret & Unix) = True
  Served = Unauthorized(Site())
    when Header(Request & "authorization") = Header & Authorized(Bearer = Header & Secret & Unix) = False
  Served = Unauthorized(Site()) when Header(Request & "authorization") = Nothing

Request -> Response ! Clock & Environment
  ! Response = Response(Body = "MCP_SECRET is not set" & Headers() & Status = 500)
    when EnvironmentVariable("MCP_SECRET") = Nothing
  ! Response = Routed(Request & Secret = EnvironmentVariable & Unix(Clock))
    when EnvironmentVariable("MCP_SECRET") = EnvironmentVariable

Request -> Route
  Route = "" when Path(Request) = Nothing
  Route = "{Method(Request)} {Path}" when Path(Request) = Path & SplitAt(Separator = "?" & Path) = 0
  Route = "{Method(Request)} {Substring(Path & From = 1 & To = SplitAt(Separator = "?" & Path) - 1)}"
    when Path(Request) = Path & SplitAt(Separator = "?" & Path) != 0

Request -> SignedIn
  SignedIn = (Header(Request & "x-forwarded-user") != Nothing)

Route = Text
Routed = Response

Rpc -> Heard
  Heard = Accepted() when Reply(Rpc & Server = Greeter()) = Notified
  Heard = Replied(Answer) when Reply(Rpc & Server = Greeter()) = Answer
  Heard = Replied(Returned(Content = "called with {Arguments(Invocation)}" & Invocation))
    when Reply(Rpc & Server = Greeter()) = Invocation

Served = Response
SignedIn = Bool
Site = Issuer
```

The six routes are the whole flow:

- `Unauthorized(Issuer)` is the `401` that sends a client to
  `ResourceMetadata(Endpoint & Issuer)` and `ServerMetadata(Issuer)`,
  the two `/.well-known` documents, which name `/authorize`, `/token` and
  `/register` under the issuer.
- `Created(Registered(Registration))` answers dynamic client
  registration with a `201`. Nothing is stored: the redirect a client may use is
  decided by the `Redirects` handed to `Granted`.
- `Granted(Authorization & Redirects & Secret & Unix)` is where
  the browser goes back to, a code in its query, or a `Text` saying what
  the request lacks. It accepts only an `S256` challenge and a
  `redirect_uri` among the `Redirects`; `ClaudeCallbacks()` are Claude's.
  **Who is asking is the program's business**: call it only once the
  person has signed in, as `SignedIn` stands for here.
- `Token(Secret & TokenRequest & Unix)` exchanges the code for a token when the `code_verifier` hashes to the challenge.
- `Authorized(Bearer & Secret & Unix)` says whether an
  `Authorization` header carries a token this secret signed and that has
  not expired.
