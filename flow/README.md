# flow

A node-graph editor for web apps: drag nodes, wire an output to an input, pan and zoom the canvas.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#flow).

## Example

```canon
Connected & Edit & Editor & Graph & Id & Label & Left & Node & Nodes & Source & Spot & Target & Top from flow

Graph & Msg -> Graph
  Graph = Graph(Edit = Msg & Graph)

Graph -> Html
  Html = Editor(Graph)

Init = Graph

Nothing -> Init
  Init = Connected(
    Graph(
      Nodes = (Node(Id = "fetch" & Label = "Fetch" & Spot(Left = 40 & Top = 80))
         then Node(Id = "post" & Label = "Post" & Spot(Left = 300 & Top = 80)))
    )
    & Source = "fetch"
    & Target = "post"
  )
```

A `Graph` is the editor's whole state: its `Nodes`, the `Edges`
between them, where the canvas is panned and its `Zoom`. `Editor`
draws it, with its own stylesheet over [kit](https://almaju.github.io/canon-packages/kit/)'s
colours when the page has kit's `Theme`. Every gesture in the editor
comes back as a `Msg`, which `Graph(Edit = Msg & Graph)` applies:

- dragging a node moves it, dragging the canvas pans it (the
  [web target](https://github.com/Almaju/canon/blob/main/docs/src/reference/web-target.md#events)'s
  `data-msg-drag`);
- dragging from a node's output to another node's input wires them,
  a dashed wire following the pointer until it is released
  (`data-msg-drop`); clicking the output, then the input, does too;
  clicking a wire removes it;
- the `+` and `−` buttons zoom between 30 % and 200 %;
- `Add:` followed by a label adds a node at the top left of the view,
  so a form with `data-msg-form="Add:"` creates nodes.

`Connected` and `Added` do the same from code. A node's `Id` names it in
the messages, so it holds no space. Since the app sees each `Msg`
first, it can keep other state beside the graph and send it only
the editor's messages. The graph writes itself as JSON
(`Encoded(Graph)`), nodes with their place and wires by `source`
and `target`: the [demo](https://almaju.github.io/canon-packages/flow/demo/)
shows it live under the editor.
