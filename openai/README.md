# openai

A client for OpenAI models, through the Responses API.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#openai).

## Example

```canon
Gpt * Prompt * Reply <- openai

Client * Environment * Stdout => Run {
    Gpt("gpt-6.3-astra")
        -> Reply(Client * Environment * Prompt("Write a haiku about WebAssembly"))?
        -> Print(Stdout)
    Ok()
}
```

`Gpt(model) -> Reply(Client * Environment * Prompt(text))?` sends the text to the
[Responses API](https://developers.openai.com/api/docs/guides/migrate-to-responses)
with the key in `OPENAI_API_KEY`, and answers with every `output_text`
joined. An unset key, a failed request, a refusal (its text is the
error) and a response that did not complete are errors.
