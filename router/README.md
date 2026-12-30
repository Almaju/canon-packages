# router

HTTP request routing for Canon handlers.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#router).

## Example

```canon
JsonResponse & Location & NotFound & Redirect & Segments from router

Request -> Response
  Response = JsonResponse({"notes":[]})
    when First(Segments(Path)) = Text & Path(Request) = Path & Text = "notes"
  Response = NotFound() when First(Segments(Path)) = Text & Path(Request) = Path & Text != "notes"
  Response = NotFound() when Path(Request) = Nothing
  Response = Redirect(Location = "/notes")
    when First(Segments(Path)) = Nothing & Path(Request) = Path
```

Pure Canon over the prelude's handler surface. Reading the request
target: `Segments(Path)` is the path's segments as a `List(Text)` (the
query dropped, empty segments skipped), so a route is a case on
`First` and its parameters are `At(Segments & 2)`, `At(Segments & 3)`, …;
`Query(Path)` is the text after `?`, and `Param(Key("id") & Query)`
looks a parameter up (`Param | Nothing`, no percent-decoding).
Building the response:
`HtmlResponse`, `JsonResponse`, and `TextResponse` are a 200 with the
matching `content-type`; `TextResponse(Status = 422 & "…")` picks the
status; `NotFound()` is a 404 and `Redirect(Location = "/x")` a 303.
Each is a `Response`, so a passage of yours that gives one is an
ordinary one (`RoutePath -> Routed`, see `examples/notes-api`).
