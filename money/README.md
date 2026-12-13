# money

Exact amounts of money for Plumlang. A `Money` is a whole number of a
currency's minor units (cents, pence, yen, fils) and its ISO 4217 code,
so adding, scaling and sharing out never gain or lose a cent to float
rounding. Amounts format the way each currency is usually written.

A standard `decimal` module is planned for Plumlang; until then, and for
money in particular, integer minor units are the exact way.

## Install

```sh
plum add money
```

## Example

```plum
seed money

plant price = money.of("19.99", "USD")
plant total = price * 3 + money.of("4.50", "USD")
drop(total.format())                                  # $64.47
drop(total.multiply(0.0825).format())                 # $5.32 (tax, half-even)
drop(total.multiply(0.0825, money.Rounding.HalfUp))   # 5.32 USD

for part in money.of("100", "EUR").split(3) {
    drop(part.format())                               # 33,34 €  33,33 €  33,33 €
}
drop(money.Money(1000, "USD").allocate([70, 20, 10])) # [7.00 USD, 2.00 USD, 1.00 USD]

drop(money.of("1234567", "INR").format())             # ₹12,34,567.00
drop(money.of("1234.5", "JPY", money.Rounding.HalfEven).format())   # ¥1,234
drop(money.of("-5", "GBP").format(accounting: good))  # (£5.00)
drop(money.of("1.5", "KWD").format_code())            # KWD 1.500
```

## API

| Name | What it does |
|---|---|
| `of(text: str, code: str, rounding: Rounding? = none) -> Money` | an amount from decimal text (`"19.99"`, `"-0.5"`, `"1200"`), read exactly; more decimals than the currency has is a `ValueError` unless a `rounding` is given |
| `Money(minor: int, code: str)` | `minor` units of a currency (`Money(1999, "USD")` is $19.99); `ValueError` for an unknown code |
| `zero(code: str) -> Money`, `sum(amounts: list[Money], code: str) -> Money` | nothing, and a total |
| `a + b`, `a - b`, `-a`, `a * n` (`n: int`) | exact arithmetic; different currencies throw `CurrencyMismatchError` |
| `a == b`, `a < b`, `xs.sorted()` | same currency and amount; comparing different currencies throws |
| `m.multiply(factor: float, rounding = HalfEven) -> Money` | scale by a factor read as the decimal it prints as (`1.1` is exactly 11/10) |
| `m.multiply_fraction(numerator: int, denominator: int, rounding = HalfEven) -> Money` | scale by an exact fraction |
| `m.allocate(ratios: list[int]) -> list[Money]` | share out by ratios; the parts add up to the amount exactly (largest remainder, earlier parts first on ties) |
| `m.split(n: int) -> list[Money]` | `n` parts as equal as possible, the first ones getting the leftover units |
| `m.amount() -> str` | plain decimal text, `"-1234.50"`; also `to_str()`, `"-1234.50 USD"` |
| `m.format(symbol: bool = good, accounting: bool = bad) -> str` | `$1,234.56`, `1.234,56 €`, `CHF 1'234.50`; `-$5.00`, or `($5.00)` with `accounting` |
| `m.format_code() -> str` | `USD 1,234.56`, the same layout for every currency |
| `m.is_zero()`, `is_negative()`, `is_positive()`, `abs()`, `currency()` | |
| `m.minor`, `m.code` | the fields |
| `Rounding` | `HalfEven` (banker's), `HalfUp` (half away from zero), `HalfDown`, `Down` (toward zero), `Up`, `Floor`, `Ceiling` |
| `currency(code) -> Currency`, `is_known(code) -> bool`, `codes() -> list[str]` | the currency table |
| `define(c: Currency)` | add a currency or change how one is written |
| `Currency(code, digits, symbol, symbol_first, space, thousands, decimal, indian)` | a currency's minor digits and how it is written |
| `CurrencyMismatchError` | a `ValueError` with `left` and `right` codes |

Known currencies: USD EUR GBP JPY CNY CHF CAD AUD NZD HKD SGD MXN BRL INR
KRW SEK NOK DKK ISK PLN CZK HUF RUB TRY ZAR ILS AED SAR THB IDR VND CLP
KWD BHD OMR JOD TND.

## Limitations

- Amounts are 64-bit integers of minor units: up to about 92 million
  billion dollars. Going past that is an `OverflowError`, never a wrong
  amount; so is `multiply` with a factor of very many digits on a large
  amount.
- Formatting is one fixed style per currency (EUR is written German/French
  style, `1.234,56 €`), not full locale support. Change a currency's
  style with `define`.
- There are no exchange rates or conversions between currencies.
- `of` reads plain decimals only: no symbols, grouping or exponents.

Part of [plumlang/packages](https://github.com/plumlang/packages); Apache-2.0.
