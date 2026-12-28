# openai

A client for OpenAI models, through the Responses API.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#openai).

## Example

```canon
Gpt & Prompt & Reply from openai

Run -> Nothing | Text ! Client & Environment & Output
  ! new Output
    = old Output then Reply(Gpt = "gpt-6.3-astra" & Prompt = "Write a haiku about WebAssembly")
```

`Gpt & Prompt -> Reply | Text` sends the text to the
[Responses API](https://developers.openai.com/api/docs/guides/migrate-to-responses)
with the key in `OPENAI_API_KEY`, and answers with every `output_text`
joined. An unset key, a failed request, a refusal of the model (its own
words) and a response that did not complete are given as the `Text`.
