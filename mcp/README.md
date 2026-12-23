# mcp

A Model Context Protocol server: declare tools, answer JSON-RPC, and sign Claude connectors in with OAuth and PKCE.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#mcp).

## Example

```canon,run
Answer * Description * InputSchema * Instructions * Invocation * Name * Notified * Output * Reply * Returned * Rpc * Server * Tool * Version <- mcp

Greeter = Server

Unit => Greeter {
    Instructions("Greet people by name.")
        -> Server(
            List(
                Description("Greets someone.")
                    -> Tool(
                        Name("greet")
                        * {"type":"object","properties":{"who":{"type":"string"}},"required":["who"]}
                            -> InputSchema
                    )
            )
            * Name("greeter")
            * Version("1")
        )
}

Stdout => Run {
    Rpc("{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"tools/call\",\"params\":{\"name\":\"greet\",\"arguments\":{\"who\":\"Ada\"}}}")
        -> Reply(Greeter().Server) -> (
        * Answer => Unit { Answer -> print(Stdout) }
        * Invocation => Unit {
            Invocation
                -> Returned(Output(`hello {Invocation.Arguments -> Field("who")? -> Decoded?}`))
                -> print(Stdout)
        }
        * Notified => Unit { "notified" -> print(Stdout) }
    )
    Ok()
}
```

Pure Canon over the prelude: no storage, no other package.

## The protocol

A `Server` is its `Name`, `Version`, `Instructions` and `Tools`; a `Tool`
is a `Name`, a `Description` and an `InputSchema` (a JSON Schema, written
as a JSON literal). `Rpc(body) -> Reply(server)` reads one JSON-RPC
message and is one of three things:

- an `Answer`, ready to send: the reply to `initialize`, `ping` and
  `tools/list`, or a JSON-RPC error (malformed JSON, an unknown method,
  a tool that was not declared);
- an `Invocation`, a `tools/call` for a declared tool, which the program
  runs itself: dispatch on `Invocation.Name`, read `Invocation.Arguments`
  (the `arguments` object, `{}` when absent), then answer with
  `Invocation -> Returned(Output("…"))`, or with
  `Failure("…") -> Failed(Invocation)` when the tool failed;
- `Notified`, a notification, which takes no answer.

`-> Replied` is the `200` response of any JSON the package builds (an
`Answer`, a `Returned`, a `Failed`, a metadata document, a `Token`),
`Accepted()` the `202` of a notification, and `String -> Denied` the
`400` of a refused token request.

## Behind OAuth

A connector added on claude.ai signs in with OAuth 2.1 and PKCE. Codes
and tokens are signed with a `Secret` (HMAC-SHA-256) and carry their own
expiry, so the server keeps nothing: a code lives ten minutes, a token
one year, and changing the secret revokes every token at once. A code
is not marked as used; it is worth nothing without the verifier whose
`S256` challenge it carries, which is checked.

```canon
Accepted * Answer * Authorization * Bearer * ClaudeCallbacks * Denied * Description * Endpoint * Granted * InputSchema * Instructions * Invocation * Issuer * Name * Notified * Output * Registered * Registration * Replied * Reply * ResourceMetadata * Returned * Rpc * Secret * Server * ServerMetadata * Token * TokenRequest * Tool * Unauthorized * Version * authorized <- mcp

Consented = Response

Exchanged = Response

Greeter = Server

Route = String

Routed = Response

Served = Response

SignedIn = Bool

Site = Issuer

Request * Secret * SystemClock => Consented {
    Request -> SignedIn -> (
        * False { Body("sign in first") -> Response(Headers() * Status(401)) }
        * True {
            Request.path() -> (
                * None { Denied("no path") }
                * Some<String> {
                    String
                        -> Authorization
                        -> Granted(ClaudeCallbacks() * Secret * SystemClock -> Unix) -> (
                        * Err<String> { String -> Denied }
                        * Ok<Granted> {
                            Body("")
                                -> Response(
                                    Headers().set("location" * Granted -> String)
                                    * Status(302)
                                )
                        }
                    )
                }
            )
        }
    )
}

Request * Secret * SystemClock => Exchanged {
    Secret -> Token(Request.body() -> String -> TokenRequest * SystemClock -> Unix) -> (
        * Err<String> { String -> Denied }
        * Ok<Token> { Token -> Replied }
    )
}

Unit => Greeter {
    Instructions("Greet people by name.")
        -> Server(
            List(
                Description("Greets someone.")
                    -> Tool(
                        Name("greet")
                        * {"type":"object","properties":{"who":{"type":"string"}}} -> InputSchema
                    )
            )
            * Name("greeter")
            * Version("1")
        )
}

Environment * Request * SystemClock => Response {
    Environment -> EnvironmentVariable("MCP_SECRET") -> (
        * None { Body("MCP_SECRET is not set") -> Response(Headers() * Status(500)) }
        * Some<String> { Request -> Routed(String -> Secret * SystemClock) }
    )
}

Request => Route {
    Request.path() -> (
        * None { "" }
        * Some<String> {
            String -> SplitAt(Separator("?")) -> (
                * 0 { `{Request.method()} {String}` }
                * Int {
                    `{Request.method()} {String -> substring(From(1) * Int -> difference(1) -> To)}`
                }
            )
        }
    )
}

Request * Secret * SystemClock => Routed {
    Request -> Route -> (
        * "GET /.well-known/oauth-authorization-server" { Site() -> ServerMetadata -> Replied }
        * "GET /.well-known/oauth-protected-resource" {
            Endpoint("https://example.com/mcp")
                -> ResourceMetadata(Site())
                -> Replied
        }
        * "GET /authorize" { Request -> Consented(Secret * SystemClock) }
        * "POST /mcp" { Request -> Served(Secret * SystemClock) }
        * "POST /register" { Request.body() -> String -> Registration -> Registered -> Replied }
        * "POST /token" { Request -> Exchanged(Secret * SystemClock) }
        * Route { Body("not found") -> Response(Headers() * Status(404)) }
    )
}

Request * Secret * SystemClock => Served {
    Request.header("authorization") -> (
        * None { Site() -> Unauthorized }
        * Some<String> {
            String -> Bearer -> authorized(Secret * SystemClock -> Unix) -> (
                * False { Site() -> Unauthorized }
                * True {
                    Request.body() -> String -> Rpc -> Reply(Greeter().Server) -> (
                        * Answer { Answer -> Replied }
                        * Invocation {
                            Invocation
                                -> Returned(Output(`called with {Invocation.Arguments}`))
                                -> Replied
                        }
                        * Notified { Accepted() }
                    )
                }
            )
        }
    )
}

Request => SignedIn {
    Request.header("x-forwarded-user") -> (
        * None { False() }
        * Some<String> { True() }
    )
}

Unit => Site {
    "https://example.com"
}
```

The six routes are the whole flow:

- `issuer -> Unauthorized` is the `401` that sends a client to
  `endpoint -> ResourceMetadata(issuer)` and `issuer -> ServerMetadata`,
  the two `/.well-known` documents, which name `/authorize`, `/token` and
  `/register` under the issuer.
- `Registration(body) -> Registered -> Created` answers dynamic client
  registration with a `201`. Nothing is stored: the redirect a client may use is
  decided by the `Redirects` handed to `Granted`.
- `Authorization(path) -> Granted(redirects * secret * SystemClock -> Unix)` is where
  the browser goes back to, a code in its query, or an `Err` saying what
  the request lacks. It accepts only an `S256` challenge and a
  `redirect_uri` among the `Redirects`; `ClaudeCallbacks()` are Claude's.
  **Who is asking is the program's business**: call it only once the
  person has signed in, as `SignedIn` stands for here.
- `secret -> Token(TokenRequest(body) * SystemClock -> Unix)` exchanges the code for
  a token when the `code_verifier` hashes to the challenge.
- `Bearer(header) -> authorized(secret * SystemClock -> Unix)` says whether an
  `Authorization` header carries a token this secret signed and that has
  not expired.
