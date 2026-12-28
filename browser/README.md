# browser

Browser APIs for web apps, asked for in the view: `localStorage` first.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#browser).

## Example

```canon,run
Load from ui
Save & Saved from browser

Run -> Nothing ! Output
  ! new Output
    = old Output
        then "{Load(Msg = "theme" & Saved = Key("theme"))}\n{
               Load(Save(Key = "theme" & Value = "dark"))
             }"
```

What a web app makes of a message (`Model & Msg -> Model`) touches
nothing, so it never calls the browser: the view asks, and the answer comes back as a
message. Each request is a [`ui`](https://almaju.github.io/canon-packages/ui/)
`Load`, run by the
[web target](https://github.com/Almaju/canon/blob/main/docs/src/reference/web-target.md#events)'s
host once each time it appears in a render. `Saved` sends the value
`localStorage` holds under a `Key` as the `Msg` it was given, and
nothing when the key is unset. `Save` writes a `Value` under a `Key`:
render the model's value in it and the host writes it each time it
changes. Neither answer enters the persisted message log, so a reload
reads the browser afresh.
