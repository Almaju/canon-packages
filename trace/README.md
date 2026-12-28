# trace

Usage traces for a site: a page script records what a visitor opens, clicks and sends, and one SQLite table holds it.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#trace).

## Example

```canon,run
TraceInsert & TraceTable from trace

Run -> Nothing ! Output
  ! new Output = old Output then "{TraceTable()}\n{TraceInsert()}"
```

Three texts, for the three places a trace passes through.

`TraceScript()` is JavaScript to serve as a classic script. The page
starts it with `trace()`; from then on it records, and posts as a JSON
array to `/trace` every fifteen seconds and when the page is hidden:

| kind | when | what |
|---|---|---|
| `view` | a page is opened, or the address changes without a reload | |
| `stay` | the page was in front of an active visitor | `ms`, counted while the tab is visible and a pointer, key or scroll came in the last minute |
| `click` | a link, button or `<summary>` is clicked | its `data-trace`, else its `title`, else `link /path` or its text |
| `send` | a form is submitted | `send /path` of its action |
| `key` | a shortcut is typed outside a field, if `key` below names it | the name |

Every event carries the page and the window width. Numbers in a path
become `N` (`/orders/42` is `/orders/N`), and nothing typed into a
field is read. `trace` takes an object to change the defaults:

```text
trace({
  url: '/usage/trace',                       // where to post
  page: () => trace.anonymous(location.pathname + location.hash),
  click: element => element.dataset.name,    // what a click is called
  send: (form, submitter) => 'sent ' + form.id,
  key: event => event.key == '?' ? 'help' : '' // '' records nothing
});
```

`TraceTable()` creates the table (`kind`, `page`, `what`, `ms`, `wide`,
`at`) if it is missing, and `TraceInsert()` writes one posted body,
bound as its only parameter `?1`: it keeps the five kinds above, cuts
each text to 80 characters and stops at 200 events. With the `sqlite`
package, behind whatever decides who may post:

```text
Ran(Database & Parameters() & Statement = TraceTable())
Ran(Database & Parameters = List(Value(Text(Chunks(Request)))) & Statement = TraceInsert())
```

The time spent per page over a week is then one query:

```text
SELECT page, sum(ms) / 60000 AS minutes FROM trace WHERE kind = 'stay' AND at > datetime('now', '-7 days') GROUP BY page ORDER BY minutes DESC
```

The source of the script is `script.js`; `.github/script.sh` writes
`src/trace-script.can` from it.
