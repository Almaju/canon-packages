# chat

The elements of a chat with an assistant: thread, messages, composer, tool calls, branches.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#chat).

Every element, live: [the demo](https://almaju.github.io/canon-packages/chat/demo/).

## Example

```canon,run
AssistantMessage & Composer & Hint & Messages & Thread & UserMessage from chat

Run -> Nothing ! Output
  ! new Output
    = old Output
        then Thread(
               Html = "{
                 Messages(
                   Html = "{UserMessage(Html = Escaped("Hi <there>"))}{AssistantMessage(<p>Hello!</p>)}"
                 )
               }{Composer(Hint = "Ask anything" & Msg = "Send:")}"
             )
```

One type per element, each an `Html`, for the
[web target](https://github.com/Almaju/canon/blob/main/docs/src/reference/web-target.md):
a view gives them its model and the buttons send the `Msg` they were
given. Content is `Html`, inserted as written: a text that comes from a
user goes through the prelude's `Escaped`, a reply through the
`markdown` package. A `Label`, a `Title` and every other text is escaped.

What is not about a chat lives in the
[`kit`](https://almaju.github.io/canon-packages/kit/) package: tabs,
pills, badges, menus, steps, diagrams, diffs, terminals, toasts. The
two are made to be used together: put `kit`'s `Theme()` beside
`Stylesheet()` and the chat takes its colours from it.

| Element | Built from | What it is |
|---|---|---|
| `Shell` | content | the root: holds the colours (light and dark), the `ThreadList`, the `Thread` and a `Panel` |
| `Stylesheet` | nothing | the `<style>` every element needs, once per page |
| `Thread`, `Header` | content | a `Header`, `Messages` and a composer, top to bottom |
| `Messages` | content | the scrolling column, pinned to the latest message, fading under what stands above it and above the composer |
| `UserMessage`, `AssistantMessage` | content | a bubble; a reply, with its Markdown styled |
| `Streaming` | content | a reply still arriving, a caret at its end |
| `Typing`, `Shimmer` | nothing; content | three dots for a reply that has not started; a line of text that shimmers while work runs |
| `Failed` | content | why a run failed |
| `Divider`, `Note` | `Label`; content | a labelled line between two days; a small line under a message |
| `Composer` | `Hint & Msg` | the field: Enter or the button sends the prefix and the text |
| `Waiting` | `Hint & Msg` | the composer during a run: its button sends the `Msg` that stops it |
| `Stop` | `Label & Msg` | in a `Toolbar`: takes the place of the send button during a run |
| `PromptBox`, `Tray`, `Toolbar` | `Hint & Msg & Toolbar & Tray`; content; content | the composer with files above the field and tools under it |
| `Attach`, `Dictate`, `Dictating` | `Msg` | the paperclip; the microphone, idle and recording; a `Dictate` built from a `Dictation` (a language, `"fr-FR"`) and its `Label` writes what the browser hears into the field |
| `Attached`, `Attachment`, `Attachments` | `Detail & Msg & Name`; `Detail & Name`; content | a file in the tray, with its cross; a file on a sent message; their row |
| `ModelPicker`, `ModelChoice`, `ModelChosen` | `Msg` and content; `Label & Slug` | a select that sends the prefix and the picked slug |
| `Actions`, `Action`, `Pressed`, `Copy` | content; `Msg` and a label; content; `Label` | the row under a message: a button, one already pressed, one that copies the message above |
| `Editing` | `Draft & Msg` and content | a sent message turned into a field that sends its new text |
| `BranchPicker` | `Branch & Branches & Next & Previous` | `‹ 2 / 3 ›`: each arrow sends its `Msg`, disabled at the ends |
| `Reasoning` | `Label` and content | thinking, folded under its label |
| `ToolCall`, `ToolRunning` | `Arguments & Outcome & Tool`; `Arguments & Tool` | a tool's call, folded, escaped; without outcome while it runs |
| `Citation`, `Sources`, `Source` | `Index & Link`; `Label` and content; `Detail & Link & Title` | a numbered chip in the text; the folded list of pages it points to |
| `CodeBlock` | `Code & Language` | code, escaped and colored by its language, under a copy button |
| `Picture`, `Video`, `Gallery` | `Alt & Link`; `Link`; content | an image, a player, a grid of pictures |
| `Artifact`, `Panel`, `Frame` | `Detail & Msg & Title`; `Msg & Title` and content; `Link & Title` | a card that opens a document; the pane beside the thread, with its close `Msg`; a sandboxed page inside it |
| `Postbox`, `Plain` | `Hint & Link & Name`, with a `Dictation` (a language, `"fr-FR"`) for a microphone; content | a composer that posts its text to an address as `text/plain` (`name=value`), for a page a server renders, growing with the lines typed, the microphone writing what the browser hears into it; a reply in plain text, its line breaks kept |
| `Question`, `Choice`, `Recommended`, `Answered` | `Title` and content; `Msg` and a label; the same; content | a question with lettered choices, the one to take outlined, the one taken kept |
| `SidePanel` | `Msg & Title` and content | the pane right of the thread (under it on a phone), with its close `Msg` |
| `Approval`, `Approve`, `Deny`, `Approved`, `Denied` | `Detail & Title` and content; `Msg` and a label; the same; content; content | a tool asking before it runs: what it will do, the two buttons, then the line the answer leaves |
| `Checkpoint` | `Msg` and a label | a line across the thread whose button goes back to that point |
| `Queue`, `Queued` | content; `Msg` and content | messages written during a run, above the composer, each with its cross |
| `Subagent`, `Author` | `Detail & Name` and content; `Detail & Name` | another agent's work, folded under its name and state; who wrote a message |
| `ThreadLink` | `Link & Title & Detail` and a status | a small link to another thread inside a message, with a card on hover or focus: the status, the title and a line such as what it waits for |
| `Quote`, `Quoted`, `Mention` | content; `Msg` and content; content | a passage cited in a message; the same waiting in the `Tray`, with its cross; a name in the text |
| `Reactions`, `Reaction`, `Reacted` | content; `Msg` and a label | emoji counts under a message, the ones already given outlined; given a `Link`, `Reactions` is a form and `Label & Name` makes each a button that posts its label |
| `Inset` | content | a composer, reactions or a question placed inside a page that is not a chat: no fade, no shadow, the width of what holds it |
| `Stats`, `Stat` | content; `Detail & Name` | what a reply cost: tokens, seconds |
| `Speak`, `Feedback` | `Label`; `Hint & Msg` | an action that reads the message above aloud; a field that sends what was wrong |
| `ToBottom` | `Label` | last in `Messages`: an arrow held at the foot of the thread, above the composer, that slides back to the latest message; shown once the thread is scrolled up, hidden while it does not scroll (always shown where the browser lacks scroll-driven animations) |
| `Voice` | `Label & Msg` | voice mode: an orb over the page, a status, a button that leaves |
| `Launcher`, `Popup` | `Label & Msg`; `Msg & Title` and content | a round button at the bottom right of any page, and the chat it opens over it; neither needs a `Shell` |
| `Welcome`, `Suggestions`, `Suggestion` | content; content; `Msg` and a label | an empty thread and its ready-made questions |
| `ThreadGroup`, `ThreadSearch`, `ThreadEntry`, `Renaming` | `Label`; `Hint & Msg`; `Msg & Title` and its tools; `Draft & Msg` | a period's heading, a search field, a thread with tools on hover, its title being renamed |
| `ThreadList`, `NewThread`, `ThreadItem`, `CurrentThread` | content; `Msg` and a label; the same; a label | the other threads: a side column; on a phone a drawer behind a menu button at the top left |

Given `Label & Name` in place of a `Msg`, `Choice` and `Recommended` are
submit buttons that send `name=label` from the form around the
`Question`.

The page gives `Shell` its height (`#app{height:100dvh}`). Colours are
the `--chat-*` custom properties on `.chat-shell`: override them in a
`<style>` after `Stylesheet`. A `Msg` is whatever the update reads: a
prefixed string or the JSON of a typed message. A reply streams by
polling: the demo renders `Streaming` beside a `data-load` refetched
with `data-every` (`Load` and `Every` of the `ui` package) until it
is whole. `Copy` and `CodeBlock` copy through the browser's clipboard;
`Speak` reads through its speech synthesis and `ToBottom` hides at the
bottom where the browser has scroll-driven animations (elsewhere it
stays shown).
`CodeBlock` colors its code with the `highlight` package: add it
beside this one, and put its `Palette()` after `Stylesheet()`.
`Dictate` built from a `Msg` only sends it, recording is the page's. `demo/` is
the demo's source, a web app of this package.
