# stripe

Create Stripe Checkout sessions through the REST API.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#stripe).

## Example

```canon
Amount <- stripe
Article <- stripe
Checkout <- stripe
Currency <- stripe
Id <- stripe
NoPaymentRequired <- stripe
Paid <- stripe
Success <- stripe
Unpaid <- stripe

Unit => Program {
    Article("Blue T-shirt")
        -> Checkout(Amount(2000) * Currency("eur") * Success("https://shop.example/thanks"))?
    Id("cs_test_a1b2c3") -> Checkout -> (
        * Err<String> => Unit { String -> Print }
        * Ok<Checkout> => Unit {
            Checkout.PaymentStatus -> (
                * NoPaymentRequired { "free" -> Print }
                * Paid { "paid" -> Print }
                * Unpaid { "not paid yet" -> Print }
            )
        }
    )
    Ok()
}
```

A client for Stripe Checkout, written in Canon over the prelude's HTTP
client and JSON reading; it form-encodes its requests itself. It signs
in with the secret key in `STRIPE_SECRET_KEY`.
`Article(..) -> Checkout(Amount(..) * Currency(..) * Success(..))?`
opens a payment page for one article (`Amount` in the currency's
smallest unit, cents for `"eur"`), and `Success` is where Stripe sends
the buyer once paid. `Id(..) -> Checkout?` reads a session back. A
`Checkout` carries its `Id`, its `Link` (the page to send the buyer to,
`None` once the session is over) and its `PaymentStatus`:
`NoPaymentRequired`, `Paid` or `Unpaid`. A status other than 2xx is the
error, with Stripe's message.
