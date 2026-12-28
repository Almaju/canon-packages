# stripe

Create Stripe Checkout sessions through the REST API.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#stripe).

## Example

```canon
Amount & Article & Checkout & Currency & NoPaymentRequired & Paid & Success & Unpaid from stripe

Checkout -> Shown
  Shown = "free" when PaymentStatus(Checkout) = NoPaymentRequired
  Shown = "not paid yet" when PaymentStatus(Checkout) = Unpaid
  Shown = "paid" when PaymentStatus(Checkout) = Paid

Run -> Nothing | Text ! Client & Environment & Output
  ! new Output
    = old Output
        then Shown(
               Checkout(
                 Amount = 2000
                 & Article = "Blue T-shirt"
                 & Currency = "eur"
                 & Success = "https://shop.example/thanks"
               )
             )

Shown = Text
```

A client for Stripe Checkout, written in Canon over the prelude's HTTP
client and JSON reading; it form-encodes its requests itself. Each call
touches `Client` and `Environment`, and signs in with the
secret key in `STRIPE_SECRET_KEY`.
`Amount & Article & Currency & Success -> Checkout | Text`
opens a payment page for one article (`Amount` in the currency's
smallest unit, cents for `"eur"`), and `Success` is where Stripe sends
the buyer once paid. `Checkout(Id = "cs_test_…")` reads a session back. A
`Checkout` carries its `Id`, its `Link` (the page to send the buyer to,
`Nothing` once the session is over) and its `PaymentStatus`:
`NoPaymentRequired`, `Paid` or `Unpaid`. A status other than 2xx is
refused, with Stripe's message.
