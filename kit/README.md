# kit

Styled components for web apps: buttons, tabs, cards, menus, states, diagrams.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#kit).

## Example

```canon,run
Caption * Primary * Tile <- kit

Unit => Program {
    Caption("Plan")
        -> Tile(Msg("Buy") -> Primary("Buy now"))
        -> Print
    Ok()
}
```

One constructor per component, each `= Html`, for the
[web target](https://github.com/Almaju/canon/blob/main/docs/src/reference/web-target.md):
a view pipes its model into them and the buttons send the `Msg` they
were given. Content is inserted as written: pipe user text through the
prelude's `Escaped`. Nothing here needs a script. Where
[`ui`](https://almaju.github.io/canon-packages/ui/) gives the bare
tags, `kit` gives components with their look; the
[`chat`](https://almaju.github.io/canon-packages/chat/) package builds
on the same colours.

Every component, live: [the demo](https://almaju.github.io/canon-packages/kit/demo/).

| Component | Built from | What it is |
|---|---|---|
| `Theme` | nothing | the `<style>` every element needs, once per page: colours as `--kit-*` custom properties on `:root`, light and dark |
| `Layout` | content | the root of an app: a `Sidebar`, a `Main` and an `Aside`, side by side (stacked on a phone) |
| `Sidebar`, `Brand`, `NavGroup`, `NavItem`, `NavCurrent` | content; content; `Caption`; `Msg` and a label; a label | the navigation column, with its name, headings and entries; on a phone a drawer behind a menu button at the top left |
| `Main`, `AppBar`, `Canvas`, `Footer` | content | the page beside the sidebar: a bar at the top, a column that scrolls, a line at the bottom |
| `Aside`, `Beside` | content | a pane right of the canvas, under it on a phone: beside `Main` in the `Layout`, or beside the `Canvas` inside a `Beside` to keep the `AppBar` across both |
| `BottomBar`, `BottomItem`, `BottomCurrent` | content; `Msg` and a label; a label | the navigation at the bottom of a phone, hidden on a wider screen |
| `Stack`, `Row`, `Grid`, `Spacer` | content; content; content; nothing | content piled, lined up, or in as many columns as fit; a gap that pushes the rest of a row or bar to the end |
| `Primary`, `Secondary`, `Ghost`, `Danger` | `Msg` and a label | a button, in four weights |
| `Tile`, `Fold` | `Caption` and content | a card under its caption; content folded under it |
| `Avatar`, `Rule` | content; nothing | initials in a circle; a line between two parts |
| `Switch`, `SwitchOn` | `Msg` and a label | a switch, off and on: each sends the `Msg` that flips it |
| `Dialog`, `Tooltip` | `Caption * Msg` and content; `Caption` and content | a question over the page, with its close `Msg`; a hint shown on hover |
| `Steps`, `StepDone`, `StepActive`, `StepPending` | content | a plan and where the run is in it |
| `Tabs`, `Tab`, `CurrentTab` | content; `Msg` and a label; content | a row of tabs, the current one raised |
| `Badge` | content | a count beside a label |
| `Section`, `Property` | `Caption` and content; `Caption * Summary` | a titled part of a panel; a name and its value on one row |
| `PillQueued`, `PillRunning`, `PillDone`, `PillFailed` | content | the state of a run, as a pill with its dot |
| `Banner`, `Warning` | content | a line across the top of the thread; the same, alerting |
| `Progress`, `Meter` | `Portion`; `Caption * Portion` | a bar filled to a percent; the same with its label and number |
| `Skeleton`, `Spinner`, `Vacant` | nothing; nothing; content | text still loading; work under way; nothing here yet |
| `Flowchart`, `FlowNode`, `FlowDecision`, `FlowEnd`, `FlowArrow`, `FlowBranches`, `FlowBranch` | content, except `FlowArrow`: `Caption` | a flowchart, top to bottom, its branches side by side, drawn without a script |
| `Sequence`, `Actor`, `Signal` | `Tracks` and content; content; `Receiver * Sender` and a label | a sequence diagram: a lane per actor, a signal from lane to lane, dashed when it goes back |
| `Bars`, `Bar` | content; `Caption * Portion` | a bar chart |
| `Terminal` | `Entered * Printout` | a command and what it printed, escaped |
| `Checks`, `CheckPassed`, `CheckFailed`, `CheckSkipped` | `Caption` and content; content; `Caption * Summary`; content | test results under their summary, a failure with its reason |
| `StackTrace` | `Caption * Summary` | an error, its trace folded under it, escaped |
| `FileTree`, `TreeFolder`, `TreeFile` | content; `Caption` and content; `Caption * Msg` | files and folders, a file sending its `Msg` |
| `Diff`, `DiffAdded`, `DiffRemoved`, `DiffKept` | `Caption` and content; a line | a file's changes, line by line, escaped |
| `Compare`, `Side` | content; `Caption` and content | two or more results side by side (stacked on a phone): before and after, one agent and another |
| `Menu`, `MenuItem`, `More` | content; `Caption * Msg * Summary`; `Caption` and content | a list of commands or mentions over the field; the three dots that hide the rarer `Action`s |
| `Breadcrumbs`, `Crumb`, `CurrentCrumb` | content; `Msg` and a label; content | where the thread sits, each level a button |
| `Chips`, `Chip`, `ChipOn`, `Tagged` | content; `Msg` and a label; the same; content | filters, the active one filled; a small label |
| `Timeline`, `Milestone` | content; `Caption * Summary` | what happened, in order |
| `Thumbnail`, `Lightbox` | `Address * Caption * Msg` | a picture that sends its `Msg` when pressed; the same picture over the whole page, closed by a press |
| `Toast` | content | a short notice at the top of the page, gone after four seconds |

Classes are `kit-*`. Override the `--kit-*` custom properties in a
`<style>` after `Theme()` to change the colours. The text takes the
page's font. A page that uses `Layout` gives it its height
(`#app{height:100dvh}`).
