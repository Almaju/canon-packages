# opentelemetry

Traces for a Canon program, sent to an OpenTelemetry collector over OTLP/HTTP.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#opentelemetry).

## Example

```canon
Attribute & Child & Exported & Failed & Name & Span & SpanId & Start from opentelemetry

Charged = Exported

Run -> Nothing | Text ! Client & Clock & Environment & Random
  ! Traced(Span(Attribute("cart.items" & "3") & Span("checkout")))

Span -> Charged | Text ! Client & Clock & Environment & Random
  ! Charged = Exported(
    Span(Failed = "card declined" & Span(Child(Name = "charge" & SpanId() & Start(Clock)) & Span))
  )

Span -> Traced | Text ! Client & Clock & Environment & Random
  ! Traced = Exported(Span) when Charged(Span) = Exported

Traced = Exported
```

`Span("checkout")` starts a span: a new trace,
the time it starts, nothing else. `Span(Child & Span)` starts one inside
it, in the same trace, a `Child` holding its name, its own id and its
start time. `Span(Attribute("key" & "value") & Span)` adds a text
attribute, and `Span(Failed = "why" & Span)` gives it an error status.

`Exported(Span)` ends the span now and posts it as OTLP JSON to
`$OTEL_EXPORTER_OTLP_ENDPOINT/v1/traces` (`http://localhost:4318` when
unset), for the service named in `OTEL_SERVICE_NAME`
(`unknown_service` when unset). A failed request is refused with a `Text`. Each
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
