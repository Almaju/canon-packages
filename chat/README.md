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
| `Shell` | content | the root: holds the colours (light and dark), the `ThreadList`, the `Thread` and a `Panel` |
| `Stylesheet` | nothing | the `<style>` every element needs, once per page |
| `Thread`, `Header` | content | a `Header`, `Messages` and a composer, top to bottom |
| `Messages` | content | the scrolling column, pinned to the latest message |
| `UserMessage`, `AssistantMessage` | content | a bubble; a reply, with its Markdown styled |
| `Streaming` | content | a reply still arriving, a caret at its end |
| `Typing`, `Shimmer` | nothing; content | three dots for a reply that has not started; a line of text that shimmers while work runs |
| `Failed` | content | why a run failed |
| `Divider`, `Note` | `Label`; content | a labelled line between two days; a small line under a message |
| `Composer` | `Hint * Msg` | the field: Enter or the button sends the prefix and the text |
| `Waiting` | `Hint * Msg` | the composer during a run: its button sends the `Msg` that stops it |
| `PromptBox`, `Tray`, `Toolbar` | `Hint * Msg * Toolbar * Tray`; content; content | the composer with files above the field and tools under it |
| `Attach`, `Dictate`, `Dictating` | `Msg` | the paperclip; the microphone, idle and recording |
| `Attached`, `Attachment`, `Attachments` | `Detail * Msg * Name`; `Detail * Name`; content | a file in the tray, with its cross; a file on a sent message; their row |
| `ModelPicker`, `ModelChoice`, `ModelChosen` | `Msg` and content; `Label * Slug` | a select that sends the prefix and the picked slug |
| `Actions`, `Action`, `Pressed`, `Copy` | content; `Msg` and a label; content; `Label` | the row under a message: a button, one already pressed, one that copies the message above |
| `Editing` | `Draft * Msg` and content | a sent message turned into a field that sends its new text |
| `BranchPicker` | `Branch * Branches * Next * Previous` | `‹ 2 / 3 ›`: each arrow sends its `Msg`, disabled at the ends |
| `Reasoning` | `Label` and content | thinking, folded under its label |
| `ToolCall`, `ToolRunning` | `Arguments * Outcome * Tool`; `Arguments * Tool` | a tool's call, folded, escaped; without outcome while it runs |
| `Steps`, `StepDone`, `StepActive`, `StepPending` | content | a plan and where the run is in it |
| `Citation`, `Sources`, `Source` | `Index * Link`; `Label` and content; `Detail * Link * Title` | a numbered chip in the text; the folded list of pages it points to |
| `CodeBlock` | `Code * Language` | code, escaped, under its language and a copy button; `data-info` names the language, so the `highlight` package's `Colored` paints it |
| `Picture`, `Video`, `Gallery` | `Alt * Link`; `Link`; content | an image, a player, a grid of pictures |
| `Artifact`, `Panel`, `Frame` | `Detail * Msg * Title`; `Msg * Title` and content; `Link * Title` | a card that opens a document; the pane beside the thread, with its close `Msg`; a sandboxed page inside it |
| `Question`, `Choice`, `Recommended`, `Answered` | `Title` and content; `Msg` and a label; the same; content | a question with lettered choices, the one to take outlined, the one taken kept |
| `SidePanel`, `Tabs`, `Tab`, `CurrentTab` | `Msg * Title` and content; content; `Msg` and a label; content | the pane right of the thread (under it on a phone), with its close `Msg` and its tabs |
| `Section`, `Property` | `Label` and content; `Detail * Name` | a titled part of a panel; a name and its value on one row |
| `PillQueued`, `PillRunning`, `PillDone`, `PillFailed` | content | the state of a run, as a pill with its dot |
| `Banner`, `Warning` | content | a line across the top of the thread; the same, alerting |
| `Progress`, `Meter` | `Percent`; `Label * Percent` | a bar filled to a percent; the same with its label and number |
| `Skeleton`, `Spinner`, `Vacant` | nothing; nothing; content | text still loading; work under way; nothing here yet |
| `Flowchart`, `FlowNode`, `FlowDecision`, `FlowEnd`, `FlowArrow`, `FlowBranches`, `FlowBranch` | content, except `FlowArrow`: `Label` | a flowchart, top to bottom, its branches side by side, drawn without a script |
| `Sequence`, `Actor`, `Signal` | `Lanes` and content; content; `Destination * Origin` and a label | a sequence diagram: a lane per actor, a signal from lane to lane, dashed when it goes back |
| `Bars`, `Bar` | content; `Label * Percent` | a bar chart |
| `Welcome`, `Suggestions`, `Suggestion` | content; content; `Msg` and a label | an empty thread and its ready-made questions |
| `ThreadGroup`, `ThreadSearch`, `ThreadEntry`, `Renaming`, `Badge` | `Label`; `Hint * Msg`; `Msg * Title` and its tools; `Draft * Msg`; content | a period's heading, a search field, a thread with tools on hover, its title being renamed, a count |
| `ThreadList`, `NewThread`, `ThreadItem`, `CurrentThread` | content; `Msg` and a label; the same; a label | the other threads: a side column, a strip on a phone |

The page gives `Shell` its height (`#app{height:100dvh}`). Colours are
the `--chat-*` custom properties on `.chat-shell`: override them in a
`<style>` after `Stylesheet`. A `Msg` is whatever the update reads: a
prefixed string or the JSON of a typed message. A reply streams by
polling: the demo renders `Streaming` beside a `data-load` refetched
with `data-every` (`Load` and `Every` of the `ui` package) until it
is whole. `Copy` and `CodeBlock` copy through the browser's clipboard;
Code is colored by the `highlight` package: put its `Palette()` beside
`Stylesheet()` and pipe the page through `Colored`, which paints every
`CodeBlock` and every fenced block of a Markdown reply.
`Dictate` only sends its `Msg`, recording is the page's. `demo/` is
the demo's source, a web app of this package.
