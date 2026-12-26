# game

Games as web apps: a message each frame with the time elapsed and the keys held, and an SVG stage to draw on.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#game).

## Example

```canon
Frame & Height & Pressed & Stage & Width from game

Frame & Model -> Model
  Model = Model + Elapsed(Frame) * Step(Pressed(Frame & "ArrowRight"))

Init = Model
Model = Int

Model -> Html
  Html = Stage(
    Height = 180
    & <rect x="{Quotient(Model & 10)}" y="80" width="20" height="20" fill="tomato"/>
    & Width = 320
  )

Nothing -> Init
  Init = 0

Pressed -> Step
  Step = 0 when Pressed = False
  Step = 1 when Pressed = True

Step = Int
```

A game is a [web app](https://github.com/Almaju/canon/blob/main/docs/src/reference/web-target.md#events):
the model is the game's state, `Frame & Model -> Model` advances it and
`Model -> Html` draws it. `Stage` draws an SVG picture of a `Width` by a `Height`
(its `viewBox`, scaled to the window) and asks the host for frames:
every animation frame, the model gets a `Frame` (its message, or a
case of your `Message` when the game takes clicks too): the
milliseconds `Elapsed` since the previous one and the keys `Held`, by their `KeyboardEvent.code` (`ArrowLeft`, `KeyW`, `Space`).
`Pressed(Frame & "Space")` tells whether one is held. Moving by
`Elapsed` keeps the game's speed the same at any frame rate.

Frames stay out of the persisted message log, and time spent in a
hidden tab is no frame's. While the stage is shown, a held key belongs
to the game: the arrows and space no longer scroll the page. The
[demo](https://almaju.github.io/canon-packages/game/demo/) is a small
game: catch the falling drops with the arrows, space to play again.
