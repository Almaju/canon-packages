# slack

Post messages to Slack channels through the Web API.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#slack).

## Example

```canon
Channel * Posted * Text <- slack

Client * Environment => Run {
    Channel("C0123456789") -> Posted(Client * Environment * Text("Deployment done"))?
    Ok()
}
```

A client for Slack's Web API, written in Canon over the prelude's HTTP
client and JSON reading. It takes the entry's `Client` and
`Environment`, and signs in with the bot token in `SLACK_TOKEN`.
`Channel(..) -> Posted(Client * Environment * Text(..))?` posts a message
(`chat.postMessage`) and answers the `Posted` message's `Channel` and
`Timestamp`, Slack's id for it. Slack answers a refused call with
`"ok": false`; its error code (`channel_not_found`, `not_in_channel`,
…) is the error.
