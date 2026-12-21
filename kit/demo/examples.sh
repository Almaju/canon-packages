#!/usr/bin/env bash
# Write src/examples.can: every kit test of the shape `… -> Eq("…")` as an
# example on its page of the demo, its code above what it draws. The tests
# are the one source: the demo shows them, `canon doc` shows them, CI runs
# them. Also kit's VERSION, as the demo's Release. Run before building the
# demo (site/build.sh does).
set -euo pipefail
cd "$(dirname "$0")"
pages='
buttons: Button Danger ButtonGroup Ghost Icon IconButton Primary Secondary Toggle ToggleOn
forms: Affixed Checkbox CheckboxOn DateBox Form Invalid Labelled Memo NumberBox Pick Picked Picker Radio RadioOn Radios Rating Slider Submit Suggest Switch SwitchOn TextArea TextBox
text: Anchor Prose Shortcut
cards: Accordion Avatar Avatars Carousel Compare Fold ItemList LinkedItem ListItem MarkedItem Nested Property Resizable Rule Scroll Section Slide Tile
data: Bar Bars Calendar Cell Chart DataRow DataTable DayLink DayName DayOff DayPicked Donut HeadCell HeadRow Meter Metric PageCurrent PageLink Pages Progress Sparkline Trend
states: Badge Banner Callout Pill Presence Skeleton Spinner StepActive StepDone StepPending Steps Tag Vacant
over: BottomSheet Commands Dialog HoverCard Lightbox Menu MenuItem More Popover Sheet Thumbnail Toast Tooltip
navigation: BottomBar Brand Breadcrumbs CurrentTab MenuBar MilestoneLink NavCurrent NavGroup NavItem Stepper Tab Tabs Timeline TreeCurrent TreeLink Chips
layout: Aside Beside Footer Grid Layout Main Row Sidebar Spacer Stack
themes: Skin Swatch Theme
code: Check Checks Diff FileTree StackTrace Terminal
diagrams: Actor FlowArrow FlowBranch FlowBranches FlowDecision FlowEnd FlowNode Flowchart Sequence Signal
'
awk -v pages="$pages" -v version="$(cat ../VERSION)" '
    BEGIN {
        n = split(pages, rows, "\n")
        for (i = 1; i <= n; i++) {
            if (rows[i] == "") continue
            split(rows[i], kv, ": ")
            order[++pagecount] = kv[1]
            m = split(kv[2], names, " ")
            for (j = 1; j <= m; j++) page[names[j]] = kv[1]
        }
    }
    /^Unit => [A-Za-z]+ \{$/ { name = $3; count = 0; inside = 1; next }
    inside && /^\}$/ {
        inside = 0
        if (count < 3 || body[count] != "        -> TestResult" || body[count - 1] !~ /^        -> Eq\(/) next
        comp = ""
        for (c in page) if (index(name, c) == 1 && length(c) > length(comp)) comp = c
        if (comp == "") next
        code = ""
        for (k = 1; k <= count - 2; k++) {
            line = substr(body[k], 5)
            esc = line; gsub(/\\/, "\\\\", esc); gsub(/"/, "\\\"", esc)
            code = code (k > 1 ? "\\n" : "") esc
            expr = expr "\n" line
        }
        rest = substr(name, length(comp) + 1)
        gsub(/[A-Z]/, " &", rest)
        caption = comp tolower(rest)
        out[page[comp]] = out[page[comp]] "{Caption(\"" caption "\") -> Example(Code(\"" code "\") * Html(`{" expr "\n}`))}"
        expr = ""
        next
    }
    inside { body[++count] = $0 }
    END {
        print "Typed <- kit\n\nCode = String\n\nExamples = Html\n\nString => Examples {\n    String -> ("
        for (i = 1; i <= pagecount; i++) {
            p = order[i]
            if (out[p] == "") continue
            print "        * \"" p "\" { Html(`<h3>Examples</h3>" out[p] "`) }"
        }
        print "        * String { Html(\"\") }\n    )\n}\n\nRelease = String\n\nUnit => Release { \"" version "\" }"
    }
' ../src/kit_test.can > src/examples.can
