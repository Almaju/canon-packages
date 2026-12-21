# opentelemetry

Traces for a Canon program, sent to an OpenTelemetry collector over OTLP/HTTP.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#opentelemetry).

## Example

```canon
Attribute * Child * Exported * Failed * Name * Span * SpanId * Start <- opentelemetry

Client * Environment * Random * SystemClock => Run {
    Random
        -> Span("checkout" * SystemClock)
        -> Attribute("cart.items" * "3")
        -> Checkout(Client * Environment * Random * SystemClock)?
    Ok()
}

Checkout = Unit

Client * Environment * Random * Span * SystemClock => Result<Checkout, String> {
    Span
        -> Child(Name("charge") * Random -> SpanId * SystemClock -> Start)
        -> Failed("card declined")
        -> Exported(Client * Environment * SystemClock)?
    Span -> Exported(Client * Environment * SystemClock)?
    Ok()
}
```

`Random -> Span("checkout" * SystemClock)` starts a span: a new trace,
the time it starts, nothing else. `span -> Child(Name("charge") * Random
-> SpanId * SystemClock -> Start)` starts one inside it, in the same
trace, with its own id and start time. `-> Attribute("key" * "value")` adds a string
attribute, and `-> Failed("why")` gives it an error status.

`span -> Exported(Client * Environment * SystemClock)?` ends the span now and posts it as OTLP JSON to
`$OTEL_EXPORTER_OTLP_ENDPOINT/v1/traces` (`http://localhost:4318` when
unset), for the service named in `OTEL_SERVICE_NAME`
(`unknown_service` when unset). A failed request is an error. Each
span is sent on its own, as it ends: export a child before its parent.

To see the spans, run a collector that prints them:

```text
receivers:
  otlp:
    protocols:
      http:
        endpoint: 127.0.0.1:4318
exporters:
  debug:
    verbosity: detailed
service:
  pipelines:
    traces:
      receivers: [otlp]
      exporters: [debug]
```
