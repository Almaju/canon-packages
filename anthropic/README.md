# anthropic

A client for Claude, through the Anthropic Messages API.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#anthropic).

## Example

```canon
Claude * Prompt * Reply <- anthropic

Client * Environment * Stdout => Run {
    Claude("claude-opus-5-5")
        -> Reply(Client * Environment * Prompt("Write a haiku about WebAssembly"))?
        -> Print(Stdout)
    Ok()
}
```

`Claude(model) -> Reply(Client * Environment * Prompt(text))?` sends one user message to the
[Messages API](https://platform.claude.com/docs/en/api/messages) with
the key in `ANTHROPIC_API_KEY`, and answers with the text of the reply,
every text block joined. An unset key, a failed request (the
`HttpError` text, `HTTP 401: …` with the API's error body) and a
refused answer are errors.
