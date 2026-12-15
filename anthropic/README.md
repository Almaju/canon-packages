# anthropic

A client for Claude, through the Anthropic Messages API.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#anthropic).

## Example

```canon
Claude <- anthropic
Prompt <- anthropic
Reply <- anthropic

Unit => Program {
    Claude("claude-opus-5-5")
        -> Reply(Prompt("Write a haiku about WebAssembly"))?
        -> Print
    Ok()
}
```

`Claude(model) -> Reply(Prompt(text))?` sends one user message to the
[Messages API](https://platform.claude.com/docs/en/api/messages) with
the key in `ANTHROPIC_API_KEY`, and answers with the text of the reply,
every text block joined. An unset key, a failed request (the
`HttpError` text, `HTTP 401: …` with the API's error body) and a
refused answer are errors.
