#!/usr/bin/env bash
# Write src/examples.can: every kit test that shows a component as an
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
python3 - "$pages" "$(cat ../VERSION)" <<'PY' > src/examples.can
import glob, re, sys
pages = [row.split(': ') for row in sys.argv[1].strip().split('\n')]
page = {name: title for title, names in pages for name in names.split()}
out = {title: '' for title, _ in pages}


def shown(example):
    """What stands left of the `=` of an example."""
    depth = 0
    for i, c in enumerate(example):
        depth += (c in '([{') - (c in ')]}')
        if depth == 0 and re.match(r'\s=\s', example[i:]):
            return example[:i]


test = open('../src/kit_test.can', encoding='utf-8').read()
for example in re.split(r'\n+(?=[A-Z])', test.strip()):
    name = re.match(r'[A-Za-z]+(?=\()', example)
    if name and name[0] in page:
        code = shown(example).strip()
        text = code.replace('\\', '\\\\').replace('"', '\\"').replace('\n', '\\n')
        text = text.replace('{', '{{').replace('}', '}}')
        out[page[name[0]]] += f'{{Example(Caption = "{name[0]}" & Code = "{text}" & {code})}}'

declared = {name for path in glob.glob('../src/*.can')
            for name in re.findall(r'^(\w+) = ', open(path, encoding='utf-8').read(), re.M)}
used = set(re.findall(r'\w+', ' '.join(out.values()))) & declared
print(' & '.join(sorted(used)) + ' from kit\n\nCode = Text\n\nExamples = Html\n\nText -> Examples')
for title, examples in out.items():
    if examples:
        print(f'  Examples = "{{<h3>Examples</h3>}}{examples}" when Text = "{title}"')
rest = ' | '.join(f'"{title}"' for title, examples in out.items() if examples)
print(f'  Examples = "" when Text = (Text without ({rest}))')
print(f'\nNothing -> Release\n  Release = "{sys.argv[2]}"\n\nRelease = Text')
PY
