# chat

The elements of a chat with an assistant: thread, messages, composer, tool calls, branches.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#chat).

Every element, live: [the demo](https://almaju.github.io/canon-packages/chat/demo/).

## Example

```canon,run
AssistantMessage * Composer * Hint * Messages * Thread * UserMessage <- chat

Unit => Program {
    Thread(`{Messages(`{Escaped("Hi <there>") -> UserMessage}{AssistantMessage("<p>Hello!</p>")}`)}{
        Hint("Ask anything") -> Composer(Msg("Send:"))
    }`)
        -> Print
    Ok()
}
```

One constructor per element, each `= Html`, for the
[web target](https://github.com/Almaju/canon/blob/main/docs/src/reference/web-target.md):
a view pipes its model into them and the buttons send the `Msg` they
were given. Content is inserted as written: pipe user text through the
prelude's `Escaped`, and a reply through the `markdown` package.

| Element | Built from | What it is |
|---|---|---|
| `Shell` | content | the root: holds the colours (light and dark), the `ThreadList` and the `Thread` |
| `Stylesheet` | nothing | the `<style>` every element needs, once per page |
| `Thread` | content | `Messages` above a `Composer` |
| `Messages` | content | the scrolling column, pinned to the latest message |
| `UserMessage`, `AssistantMessage` | content | a bubble; a reply, with its Markdown styled |
| `Composer` | `Hint * Msg` | the field: Enter or the button sends the prefix and the text |
| `Waiting` | `Hint * Msg` | the composer during a run: its button sends the `Msg` that stops it |
| `Typing` | nothing | three dots for a reply that has not started |
| `Failed` | content | why a run failed |
| `Actions`, `Action` | content; `Msg` and a label | the row of small buttons under a message |
| `BranchPicker` | `Branch * Branches * Msg` | `‹ 2 / 3 ›`: an arrow sends the prefix and the branch to show |
| `Reasoning` | `Label` and content | thinking, folded under its label |
| `ToolCall`, `ToolRunning` | `Arguments * Outcome * Tool`; `Arguments * Tool` | a tool's call, folded, escaped; without outcome while it runs |
| `Welcome`, `Suggestions`, `Suggestion` | content; content; `Msg` and a label | an empty thread and its ready-made questions |
| `ThreadList`, `NewThread`, `ThreadItem`, `CurrentThread` | content; `Msg` and a label; the same; a label | the other threads: a side column, a strip on a phone |

The page gives `Shell` its height (`#app{height:100dvh}`). Colours are
the `--chat-*` custom properties on `.chat-shell`: override them in a
`<style>` after `Stylesheet`. A reply that streams is a `Load` of the
`ui` package beside `Typing`, refetched with `Every`. `demo/` is the
demo's source, a web app of this package.
