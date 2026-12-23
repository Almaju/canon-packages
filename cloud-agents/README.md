# cloud-agents

Start Claude and Codex sessions in their cloud, write to them, and receive what they answer.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#cloud-agents).

## Example

```canon
Brief * Routine * RoutineToken * Session <- cloud-agents

Client * Environment * Stdout => Run {
    Brief("Find why the export button does nothing on Safari, and open a pull request")
        -> Session(
            Client
            * Environment
                -> EnvironmentVariable("CLAUDE_ROUTINE_TOKEN")
                -> Required("CLAUDE_ROUTINE_TOKEN is not set")?
                -> RoutineToken
                -> Routine(
                    Environment
                        -> EnvironmentVariable("CLAUDE_ROUTINE_URL")
                        -> Required("CLAUDE_ROUTINE_URL is not set")?
                        -> Url?
                )
        )?
        -> Launched
        -> print(Stdout)
    Ok()
}

Launched = String

Session => Launched {
    `{Session.ClaudeCodeSessionId} {Session.ClaudeCodeSessionUrl}`
}
```

`Brief(text) -> Session(Client * Routine)?` fires a
[Claude Code routine](https://code.claude.com/docs/en/routines) with the
brief as its message and answers with the session it opened: its id, to
write to it later, and its address, the proof that it runs. A refusal is
the error `HTTP 400: …` with the API's own words; any other error means
the launch may or may not have happened.

## The contract, per provider

The work always runs in the provider's cloud. A provider does three
things, and each of them reports to the host program:

| | Claude | Codex |
|---|---|---|
| Launch a brief | `Brief -> Session(Client * Routine)`, from Canon | `codex exec --cloud`, by the bridge |
| Write to a session | `claude -p --cloud`, by the bridge | `codex exec resume --cloud`, by the bridge |
| Result | the session reports by itself, as its brief tells it to; its answer to a message is relayed by the bridge | the final answer, relayed by the bridge |
| Proof | the session's address | the session's id |

## The bridge

Canon runs no command, so [`bridge.sh`](bridge.sh) runs the two command
lines beside the host program. `canon add` vendors Canon sources only:
copy the script from the tag you installed. It needs `curl`, `jq`,
the `claude` and `codex` command lines signed in, and two variables:
`AGENTS_URL`, the host program's address, and `AGENTS_TOKEN`, sent as a
bearer token on every request. `AGENTS_EVERY` is the seconds between two
polls, 5 unless set.

The bridge asks the host for work with `GET /next`. An empty answer
means nothing to do; otherwise the first line is five words and the rest
is the text to send:

```text
KIND ID AGENT SESSION RUN
the brief, or the message
```

`KIND` is `run` (launch a brief) or `message` (write to `SESSION`),
`AGENT` is `claude` or `codex`, `ID` names this job and `RUN` the session
on the host's side. For a `run`, `SESSION` is the GitHub repository to
work on, `owner/name`: Codex picks the cloud environment that holds it.
A word the job does not use still holds its place, as `-`. The bridge handles `run codex`, `message codex` and
`message claude`, and reports with a `POST` whose body is plain text:

| Request | Body | Meaning |
|---|---|---|
| `/session/RUN` | the provider's session id | the launch worked |
| `/answer/RUN` | the session's final answer | a result, after a launch or a message |
| `/failed/ID` | the end of the error output | the launch failed |
| `/sent/ID` | empty | the message was delivered |
| `/unsent/ID` | the error output | the message was not delivered |
| `/quota/AGENT` | a whole number, 0 to 100 | how much of its subscription `AGENT` has used: the fuller of its five-hour and weekly windows |

The bridge reports each provider's quota every ten minutes, read with
its own sign-in: Claude's from the usage the command line's account
shows, Codex's from `codex app-server`. A host can send its next
session to the provider with more left. A provider it cannot read is
not reported.
