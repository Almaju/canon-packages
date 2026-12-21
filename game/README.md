# game

Games as web apps: a message each frame with the time elapsed and the keys held, and an SVG stage to draw on.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#game).

## Example

```canon
Frame * Height * Pressed * Stage * Width <- game

Init = Model

Message = Frame + Reset

Model = Int

Reset = Unit

Step = Int

Model => Html {
    Height(180)
        -> Stage(
            <g data-msg="{Reset() -> Message -> Encoded}"><rect x="{Model -> Quotient(10)}" y="80" width="20" height="20" fill="tomato"/></g>
            * Width(320)
        )
}

Unit => Init {
    0
}

Model * Message => Model {
    Message -> (
        * Frame {
            Frame
                -> Pressed("ArrowRight")
                -> Step
                -> Product(Frame.Elapsed)
                -> Sum(Model)
                -> Model
        }
        * Reset { 0 }
    )
}

Pressed => Step {
    Pressed -> (
        * False { 0 }
        * True { 1 }
    )
}
```

A game is a [web app](https://github.com/Almaju/canon/blob/main/docs/src/reference/web-target.md#events):
the model is the game's state, `update` advances it and the view
draws it. `Stage` draws an SVG picture of a `Width` by a `Height`
(its `viewBox`, scaled to the window) and asks the host for frames:
every animation frame, `update` gets a `Frame` of your `Message`
union, the milliseconds `Elapsed` since the previous one and the keys
`Held`, by their `KeyboardEvent.code` (`ArrowLeft`, `KeyW`, `Space`).
`Frame -> Pressed("Space")` tells whether one is held. Moving by
`Elapsed` keeps the game's speed the same at any frame rate.

Frames stay out of the persisted message log, and time spent in a
hidden tab is no frame's. While the stage is shown, a held key belongs
to the game: the arrows and space no longer scroll the page. The
[demo](https://almaju.github.io/canon-packages/game/demo/) is a small
game: catch the falling drops with the arrows.
