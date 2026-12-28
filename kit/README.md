# kit

Styled components for web apps: layout, buttons, forms, tables, cards, menus, overlays, states, diagrams.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#kit).

## Example

```canon,run
Caption & Primary & Tile from kit

Run -> Nothing ! Output
  ! new Output = old Output then Tile(Caption = "Plan" & Primary(Msg = "Buy" & Html = "Buy now"))
```

One constructor per component, each `= Html`, for the
[web target](https://github.com/Almaju/canon/blob/main/docs/src/reference/web-target.md):
a view gives them its model and the buttons send the `Msg` they were
given. A `Caption`, a `Summary` and every other text is escaped. Content is
`Html`: a literal (`<p>{Title}</p>`), other components, or a plain label
(`Html = "Buy now"`), which goes in as it is written, so a text that comes
from a user goes through the prelude's `Escaped` first
(`Html = Escaped(Title)`). Nothing here needs a script. Where
[`ui`](https://almaju.github.io/canon-packages/ui/) gives the bare
tags, `kit` gives components with their look; the
[`chat`](https://almaju.github.io/canon-packages/chat/) package builds
on the same colours.

Every component, live: [the demo](https://almaju.github.io/canon-packages/kit/demo/). It also holds showcases, whole apps (a shop, finance, mail, a dashboard) made of kit. Each example there shows its code, taken from `src/kit_test.can`: a test is both an example and its proof.

| Component | Built from | What it is |
|---|---|---|
| `Theme` | nothing | the `<style>` every element needs, once per page: colours as `--kit-*` custom properties on `:root`, light and dark |
| `Skin` | a name | a ready-made set of colours to put after `Theme()`: `zinc` (black and white), `ocean`, `forest`, `violet`, `rose`, `amber`; any other name leaves the theme as it is (clay) |
| `Layout` | content | the root of an app: a `Sidebar`, a `Main` and an `Aside`, side by side (stacked on a phone) |
| `Sidebar`, `Brand`, `NavGroup`, `NavItem`, `NavCurrent` | content; content; `Caption`; `Msg` and a label; a label, with a `Msg` to stay clickable | the navigation column, with its name, headings and entries (an `Icon` first in a label sits muted before it; a `<span>` in a label is cut to fit, a `<small>` in it is a second line); on a phone a drawer behind a menu button at the top left |
| `NavFold` | `Caption` and content | a navigation heading that hides its entries until clicked |
| `Main`, `AppBar`, `Canvas`, `Footer` | content | the page beside the sidebar: a bar at the top, a column that scrolls, a line at the bottom (at the end of a `Tile`, its bar of buttons) |
| `Aside`, `Beside` | content | a pane right of the canvas, under it on a phone: beside `Main` in the `Layout`, or beside the `Canvas` inside a `Beside` to keep the `AppBar` across both |
| `Drawer` | content | an `Aside` of the `Layout` that a window narrower than 64rem hides behind a button at the top right; `NavGroup` and `NavItem` fit in it |
| `Pane` | content | a second page right of `Main` in the `Layout`, such as a thread opened beside its conversation, with its own `AppBar`; a window narrower than 64rem shows it over the first |
| `BottomBar`, `BottomItem`, `BottomCurrent` | content; `Msg` and a label; a label | the navigation at the bottom of a phone, hidden on a wider screen |
| `Stack`, `Row`, `Grid`, `Spacer` | content; content; content; nothing | content piled, lined up, or in as many columns as fit (an image or video in a grid fills its column); a gap that pushes the rest of a row or bar to the end |
| `Primary`, `Secondary`, `Ghost`, `Danger` | `Msg` and a label, or a label alone | a button, in four weights; with no `Msg` it is disabled (put a `Spinner` in its label while a request runs) |
| `Tile`, `Fold` | `Caption` and content (a `Tile` may take `Actions`, or an `Address` that the whole card opens) | a card under its caption, its actions beside it; content folded under it |
| `Avatar`, `Rule` | content, or `Address & Caption`; nothing | initials in a circle, or a photo named by its caption; a line between two parts |
| `Icon` | a name: `alert`, `arrow-left`, `arrow-right`, `bell`, `calendar`, `chart`, `check`, `chevron-down`, `chevron-left`, `chevron-right`, `chevron-up`, `clock`, `close`, `copy`, `download`, `edit`, `external`, `file`, `filter`, `folder`, `home`, `info`, `link`, `lock`, `mail`, `menu`, `moon`, `more`, `pause`, `plus`, `refresh`, `search`, `send`, `settings`, `star`, `sun`, `trash`, `user` | a line icon in the colour of the text (`Icon("search")`), nothing for another name |
| `ButtonGroup`, `IconButton`, `Toggle`, `ToggleOn` | content; `Caption & Msg` and content; `Msg` and a label | buttons joined in one bar; a square button named by its caption; a button that stays pressed |
| `Form`, `Fill`, `Memo`, `Submit` | `Address` and content; `Caption & Named & Typed`; the same; a label, or `Named & Typed` and a label | a form that posts its named fields to an address as `text/plain` (`name=value` per line), for a page a server renders: a line, several lines, the button that sends, and a button that sends its own value |
| `Anchor`, `Shortcut` | `Address` and content; content | a link in the text; a key to press |
| `Labelled` | `Caption & Summary` and a control | a control under its label and over its hint |
| `Invalid` | `Caption & Summary` and a control | a `Labelled` in error: the hint, in red, says what is wrong |
| `TextBox`, `TextArea`, `DateBox` | `Caption & Msg & Typed`; the same; `Msg & Typed` | a line, several lines, a day: each sends `Msg` + its value on change, `Caption` being the placeholder |
| `Affixed`, `Suggest`, `NumberBox` | content; `Caption & Msg & Typed` and `Pick`s; `Least & Most & Msg & Step & Typed` | a field with text or an icon beside it (what isn't the input is an affix); a line that offers the `Pick`s as you type; a number between two bounds: each sends `Msg` + its value |
| `Picker`, `Pick`, `Picked` | `Msg` and options; `Caption` | a select that sends `Msg` + the option picked; an option, and the one shown. Given `Named` instead of a `Msg`, a `Picker` posts its form as soon as an option is picked, and `Pick`/`Picked` take a label and a `Typed` value |
| `Checkbox`, `CheckboxOn`, `Radios`, `Radio`, `RadioOn` | `Msg` and a label; content; `Msg` and a label; a label | a tick box, off and on; one choice among several. Given `Named & Typed` instead of a `Msg`, a `Radio` is a form's button that posts its value, and a `<small>` in its label is a muted second line |
| `Slider` | `Msg & Portion` | a percent to drag, sent as `Msg` + its value |
| `Rating` | `Msg` and an `Int` | five stars, as many filled as the `Int`; pressing one sends `Msg` + its number (1 to 5) |
| `DataTable`, `HeadRow`, `DataRow`, `HeadCell`, `Cell` | content | a table that scrolls sideways on a phone |
| `Pages`, `PageLink`, `PageCurrent` | content; `Msg` and a label; content | pagination |
| `Calendar`, `DayName`, `DayLink`, `DayOff`, `DayPicked` | `Caption` and content; content; `Msg` and a label; content | a month on seven columns: the app lays out the days |
| `Metric`, `Donut` | `Caption & Summary` and a value; `Caption & Portion` | a number under its name; a ring filled to a percent |
| `Trend`, `Sparkline` | `Portion`; `Portions` | ▲ or ▼ and the percent, green up and red down; a line through percents, one point each |
| `ItemList`, `ListItem` | content; `Caption & Summary` and a control | settings rows under one border, the control at the end |
| `MarkedItem` | `Caption & Marks` and a control | a row whose second line is markup: tags, pills |
| `LinkedItem` | `Address & Caption & Marks` and a control | a row that opens its address wherever it is clicked; its controls still work |
| `Nested` | `Level` and rows | rows indented by their depth in a tree, `1` to `9` |
| `Accordion`, `Carousel`, `Slide`, `Scroll`, `Resizable` | content | folds stacked; panels that snap sideways; a box that scrolls; a box dragged wider |
| `Docked` | `Address & Caption` and content | a full-height panel beside the main column, its × a link to `Address`; full screen on a phone. For a thread or a detail opened next to the page, like a conversation in a side panel |
| `Sheet`, `BottomSheet`, `Commands` | `Caption & Msg` and content | a panel from the side or the bottom, and a command palette (`Caption` its placeholder, `MenuItem`s inside), each with its close `Msg` |
| `Popover`, `HoverCard` | `Caption` and content | content under a button; a card shown on hover |
| `Avatars`, `Prose` | content | avatars overlapping; plain tags (`h1`, `p`, `ul`, `blockquote`, `pre`) given the look of the kit; a button inside a `pre` sits in its corner and shows on hover |
| `Callout`, `Presence` | `Caption & Hue` and content; `Avatar & Hue` | a titled note tinted with a colour of the palette; a dot of that colour on an avatar (online, away) |
| `Switch`, `SwitchOn` | `Msg` and a label | a switch, off and on: each sends the `Msg` that flips it |
| `Dialog`, `Tooltip` | `Caption & Msg` and content; `Caption` and content | a question over the page, with its close `Msg`; a hint shown on hover |
| `Steps`, `StepDone`, `StepActive`, `StepPending` | content | a plan and where the run is in it |
| `Stepper` | content | the same steps on one line, joined, for a form in several parts |
| `Tabs`, `Tab`, `CurrentTab` | content; `Msg` and a label; content | a row of tabs, the current one raised |
| `Badge` | content | a count beside a label |
| `Swatch` | a `Hue` (`orange`, `green`, `blue`, `purple`, `red`, `pink`, `yellow`, `teal`) | a small coloured square before a label, to tell the entries of a list apart |
| `Tag`, `Pill` | `Caption & Hue` | a small label, and a state with its dot (queued, running, done), tinted with a colour of the palette (`Hue = "blue"`), grey with `Hue = ""` |
| `Section`, `Property` | `Caption` and content; `Caption & Summary` | a titled part of a panel; a name and its value on one row |
| `Preferences`, `Setting` | `Address & Caption`, a `Rail` of nav items and content; `Caption & Summary` and a control | a settings window: a large dialog with a rail of sections on the left (on top on a phone); a setting's name and one-line explanation on the left, its control on the right (under them when it holds a text area) |
| `Banner` | `Hue` and content | a line across the top of the page, tinted (`Hue = "yellow"` to alert) |
| `Progress`, `Meter` | `Portion`; `Caption & Portion` | a bar filled to a percent; the same with its label and number |
| `Skeleton`, `Spinner`, `Vacant` | nothing; nothing; content | text still loading; work under way; nothing here yet |
| `Flowchart`, `FlowNode`, `FlowDecision`, `FlowEnd`, `FlowArrow`, `FlowBranches`, `FlowBranch` | content, except `FlowArrow`: `Caption` | a flowchart, top to bottom, its branches side by side, drawn without a script |
| `Sequence`, `Actor`, `Signal` | `Tracks` and content; content; `Receiver & Sender` and a label | a sequence diagram: a lane per actor, a signal from lane to lane, dashed when it goes back |
| `Bars`, `Bar` | content; `Caption & Portion` | a bar chart |
| `Chart` | `Caption & Portions` | a line over its axes (0, 50, 100), under its caption |
| `Terminal` | `Entered & Printout` | a command and what it printed, escaped |
| `Checks`, `Check` | `Caption` and content; `Caption & Hue & Summary` | test results under their summary, each a dot of its colour and its reason (none with `Summary = ""`) |
| `StackTrace` | `Caption & Summary` | an error, its trace folded under it, escaped |
| `FileTree`, `TreeFolder`, `TreeFile` | content; `Caption` and content; `Caption & Msg` | files and folders, a file sending its `Msg` |
| `TreeLink`, `TreeCurrent` | `Address & Level` and content; `Level` and content | a tree as flat rows indented by depth, like a folder pane: a row that opens its address, and the row you are on (content `<span>label</span><small>state</small>` puts the state on the right); an `Aside` of them beside `Main` hides on a phone, so the page keeps the whole screen |
| `Diff`, `DiffAdded`, `DiffRemoved`, `DiffKept` | `Caption` and content; a line | a file's changes, line by line, escaped |
| `Compare`, `Side` | content; `Caption` and content | two or more results side by side (stacked on a phone): before and after, one agent and another |
| `Menu`, `MenuItem`, `More` | content; `Caption & Msg & Summary` or `Address & Caption & Summary` (a link); `Caption` and content | a list of commands or mentions over the field; the three dots that hide the rarer `Action`s, a `Form` inside them showing its buttons as menu items |
| `MenuBar` | content | `Popover`s on one bar, each a menu under its name |
| `Breadcrumbs`, `Crumb`, `CurrentCrumb` | content; `Msg` and a label; content | where the thread sits, each level a button |
| `Chips`, `Chip`, `ChipOn` | content; `Msg` and a label; the same | filters, the active one filled |
| `Timeline`, `Milestone`, `MilestoneLink` | content; `Caption & Summary`; `Address & Caption & Summary` | what happened, in order; a milestone whose caption is a link |
| `Thumbnail`, `Lightbox` | `Address & Caption & Msg` | a picture that sends its `Msg` when pressed; the same picture over the whole page, closed by a press |
| `Toast` | content | a short notice at the top of the page, gone after four seconds |

Given an `Address` in place of a `Msg`, `NavItem`, `NavCurrent` (still a way back to the page it marks), `MenuItem`, `BottomItem`, `Crumb`,
`Chip`, `IconButton`, `Primary`, `Secondary`, `Ghost` and `Danger` are links with the
same look: `NavItem(Address = "/inbox" & Html = "Inbox")`. `Sheet` and `Dialog`
given an `Address` close by going there, from their × or the shade around them,
so a page served at its own address can show one. Given a `Msg`, `Dialog`,
`Sheet`, `BottomSheet` and `Commands` send it from their × and from a click on
the shade around them, and from Escape where the host sends it. An open `Popover` or `More` closes on a click outside it.

Classes are `kit-*`. Override the `--kit-*` custom properties in a
`<style>` after `Theme()` to change the colours. The text takes the
page's font. A page that uses `Layout` gives it its height
(`#app{height:100dvh}`).

## Colours

`Theme()` declares three layers of custom properties on `:root`:

- neutrals: `--kit-bg`, `--kit-canvas`, `--kit-sunken`, `--kit-soft`, `--kit-line`, `--kit-fg`, `--kit-muted`;
- roles: `--kit-accent` and `--kit-on-accent` (primary buttons, links, what is on), `--kit-tint` (a wash of the accent);
- a palette of eight colours that read on light and dark: `--kit-red`, `--kit-orange`, `--kit-yellow`, `--kit-green`, `--kit-teal`, `--kit-blue`, `--kit-purple`, `--kit-pink`. `Swatch` takes them by name, and every component with a `Hue` (`Callout`, `Banner`, `Tag`, `Pill`, `Check`, `Presence`) by its `Hue`: red for an error, green for success, blue for information.

A `Skin` sets the roles and the neutrals together, for light and for dark. An app with its own colours writes the same properties in a `<style>` after `Theme()`.

Each colour is a `light-dark()` pair, so the page follows the system's light or dark mode; a page that offers its own switch sets `color-scheme` on `:root` (`<style>:root{color-scheme:dark}</style>` after `Theme()`).
