# DAX Measures

All measures reference `Fact_sales_view` unless stated otherwise.

## Core Totals

```dax
Total Revenue = SUM(Fact_sales_view[Revenue])
Total Cost    = SUM(Fact_sales_view[Cost])
Total Profit  = SUM(Fact_sales_view[Profit])
```
Net figures — returns are already correctly signed at the row level, so these
sum to the true net financial result with no extra logic needed.

## Gross vs. Net (Returns Transparency)

```dax
Gross Revenue = SUMX(Fact_sales_view, ABS(Fact_sales_view[Revenue]))
Gross Cost    = SUMX(Fact_sales_view, ABS(Fact_sales_view[Cost]))
```
`ABS` is applied row-by-row (`SUMX`, not `ABS(SUM(...))`) — applying ABS after
summing would let positive and negative rows cancel out before the absolute
value is ever taken, defeating the purpose.

```dax
Returns Amount =
CALCULATE(
    SUMX(Fact_sales_view, ABS(Fact_sales_view[Revenue])),
    Fact_sales_view[Returned] = 1
)
```

```dax
Revenue Loss from Returns % = DIVIDE([Returns Amount], [Gross Revenue], 0)
```

## Margin

```dax
Gross Margin % = DIVIDE(SUM(Fact_sales_view[Profit]), SUM(Fact_sales_view[Revenue]), 0)
```

## Loss Analysis (split by cause)

```dax
Loss from Discounting =
CALCULATE(
    SUMX(Fact_sales_view, IF(Fact_sales_view[Profit] < 0, Fact_sales_view[Profit], 0)),
    Fact_sales_view[Returned] = 0
)
```
Restricted to non-returned orders — without this filter, return-driven losses
get double-counted alongside genuine discount-driven losses.

```dax
Loss from Returns =
CALCULATE(
    SUM(Fact_sales_view[Profit]),
    Fact_sales_view[Returned] = 1
)
```

```dax
Loss order =
CALCULATE(
    DISTINCTCOUNT(Fact_sales_view[OrderID]),
    Fact_sales_view[Profit] < 0
)
```

```dax
Loss Order Rate =
DIVIDE(
    [Loss order],
    DISTINCTCOUNT(Fact_sales_view[OrderID]),
    0
)
```
Numerator and denominator are both at distinct-order grain. An earlier version
divided by `COUNTROWS` (order-line grain) instead of `DISTINCTCOUNT(OrderID)`,
which silently produced an incorrect rate (order lines ≠ distinct orders,
since most orders contain multiple line items).

```dax
Profit Impact vs No Disc % =
VAR ActualProfit = [Total Profit]
VAR ProfitNoDiscount =
    SUMX(
        Fact_sales_view,
        Fact_sales_view[Units] * Fact_sales_view[UnitPrice] - Fact_sales_view[Cost]
    )
RETURN DIVIDE(ActualProfit - ProfitNoDiscount, ProfitNoDiscount, 0)
```
Counterfactual: what profit would have been with zero discounts applied,
compared to actual profit.

## Notes on Grain

`SUMX`/iterator functions are used whenever a row-level calculation (ABS, IF,
custom arithmetic) must happen *before* aggregation. Wrapping a scalar
function around a plain `SUM()` applies it to the already-aggregated total
instead — a different (and usually wrong) result for anything sign- or
condition-dependent.
