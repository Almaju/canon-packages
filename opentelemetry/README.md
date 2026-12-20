# opentelemetry

Traces for a Canon program, sent to an OpenTelemetry collector over OTLP/HTTP.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#opentelemetry).

## Example

```canon
Attribute * Child * Exported * Failed * Name * Span <- opentelemetry

Unit => Program {
    Name("checkout")
        -> Span
        -> Attribute("cart.items" * "3")
        -> Checkout?
    Ok()
}

Checkout = Unit

Span => Result<Checkout, String> {
    Span
        -> Child("charge")
        -> Failed("card declined")
        -> Exported?
    Span -> Exported?
    Ok()
}
```

`Name("checkout") -> Span` starts a span: a new trace, the time it
starts, nothing else. `span -> Child("charge")` starts one inside it,
in the same trace. `-> Attribute("key" * "value")` adds a string
attribute, and `-> Failed("why")` gives it an error status.

`span -> Exported?` ends the span now and posts it as OTLP JSON to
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
