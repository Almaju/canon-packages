# morph

A page script that shows new server HTML without redrawing the page: only the nodes that changed are touched.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#morph).

## Example

```canon
MorphScript from morph

Request -> Response
  Response = Response(
    Body = MorphScript()
    & Headers(Headers() & "content-type" & "text/javascript")
    & Status = 200
  )
```

`MorphScript()` is JavaScript to serve as a classic script, before the
page's own. It declares two functions:

```text
const shadow = twin(live);            // once, before any script decorates `live`
morph(live, shadow, [...fresh.childNodes]);   // each time the server has new HTML
```

`live` is the element the visitor sees. Its shadow is a detached copy
of the server HTML it was built from. `morph` compares the new nodes
with the shadow, never with `live`, so what page scripts added to it (a
button beside a field, a link made from a URL) is not taken for a
change and survives; each difference is replayed on both. Unchanged
nodes keep their scroll position, selection, open `<details>` and
running media; a field with an `id` keeps its focus and value when its
parent is replaced.

A page that polls itself:

```text
const live = document.getElementById('live'), shadow = twin(live);
setInterval(() => fetch(location).then(r => r.text()).then(t => {
  const page = new DOMParser().parseFromString(t, 'text/html');
  morph(live, shadow, [...page.getElementById('live').childNodes]);
}), 5000);
```

A Canon web app renders into a detached element and lets `morph` copy
each render to the page: pass that element to `canonWebStart` as its
root, and set
`canonAfterRender = root => morph(app, shadow, [...root.childNodes])`
with `shadow = document.createElement('div')` for an empty `app`.

When scripts changed a subtree so much that a difference cannot be
replayed, that subtree is replaced whole, so a script that decorates
nodes must be safe to run again after each `morph`.

The source is `script.js`; `.github/script.sh` writes
`src/morph-script.can` from it.
