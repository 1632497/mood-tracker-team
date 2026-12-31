# ADR-0003: Integer money and one rounding rule

Status: proposed (2026-12-31)

## Context

Floating-point numbers cannot represent most decimal amounts exactly. A balance that is one
cent wrong, or that differs between two screens, destroys trust in the app.

## Decision

1. Store amounts as integers in the currency's minor unit, together with the currency code.
   The number of decimals comes from the currency, not from a constant 100.
2. Store the rate as the decimal text received or typed, and convert it with integer
   arithmetic. A rate means "1 unit of the original currency = *rate* units of the base
   currency".
3. Convert the **total** first and round once, half up, to the base currency's minor unit.
   Then split the converted total.
4. In an equal split, give the remaining minor units one by one to participants in group
   order.

Example: 100.00 PLN at 0.2350 is 23.50 EUR; three shares are 7.84, 7.83 and 7.83.

## Consequences

- Shares always add up to the total, and balances always add up to zero.
- The same members receive the extra cent each time. The effect is at most one minor unit
  per expense; revisit if testers object.
- An unequal split is entered in the original currency. How its converted shares absorb the
  rounding difference must be defined in the issue that builds it.
