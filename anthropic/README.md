# anthropic

A client for Claude, through the Anthropic Messages API.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#anthropic).

## Example

```canon
ApiKey & Claude & Prompt & Reply from anthropic

Nothing -> ApiKey | Text ! Environment
  ! ApiKey = Required(EnvironmentVariable("ANTHROPIC_API_KEY") & "ANTHROPIC_API_KEY is not set")

Run -> Nothing | Text ! Client & Environment & Output
  ! new Output
    = old Output
        then Reply(
               ApiKey()
               & Claude = "claude-opus-5-5"
               & Prompt = "Write a haiku about WebAssembly"
             )
```

`ApiKey & Claude & Prompt -> Reply | Text` sends one user message to the
[Messages API](https://platform.claude.com/docs/en/api/messages) with
the key it is given, here read from `ANTHROPIC_API_KEY`, and answers with the text of the reply,
every text block joined. An unset key, a failed request (the
`HttpError` text, `HTTP 401: …` with the API's error body) and a
refused answer are refusals, each a `Text` that says why.
