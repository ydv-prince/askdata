# AskData Business Metrics Glossary

These definitions use the four-table AskData schema:

- `users(id, first_name, last_name, email, state, city, country, created_at)`
- `products(id, name, category, brand, department, retail_price, cost)`
- `orders(id, user_id, status, created_at)`
- `order_items(id, order_id, product_id, status, sale_price, returned_at)`

The examples below use `oi` for `order_items`, `o` for `orders`, `p` for `products`, and `u` for `users`.

## Revenue (gross)

**Definition:** Gross revenue is the sum of the sale prices of order items that were not cancelled.

**SQL filter:**
```sql
WHERE oi.status <> 'Cancelled'
```

## Net revenue

**Definition:** Net revenue is gross revenue after subtracting the sale prices of returned items, so returned items are excluded as well as cancelled items.

**SQL filter:**
```sql
WHERE oi.status <> 'Cancelled'
  AND oi.returned_at IS NULL
```

## Return rate

**Definition:** Return rate is the number of returned order items divided by all non-cancelled order items, expressed as a percentage.

**SQL filter and calculation:**
```sql
WHERE oi.status <> 'Cancelled'

-- Numerator:
COUNT(*) FILTER (WHERE oi.returned_at IS NOT NULL)

-- Denominator:
COUNT(*)
```

The numerator and denominator refer to the same population of non-cancelled order-item rows.

## Time basis

- Sales, revenue and orders are assigned to the month of `orders.created_at`.
- Return counts are assigned to the month of `order_items.returned_at`.
- Return rate for a period uses items ordered in that period (`orders.created_at`), whenever they were returned.

## Cancelled rate

**Definition:** Cancelled rate is the number of cancelled order-item rows divided by all order-item rows, expressed as a percentage.

**SQL filter and calculation:**
```sql
-- Numerator:
COUNT(*) FILTER (WHERE oi.status = 'Cancelled')

-- Denominator:
COUNT(*)
```

Do not filter cancelled rows out of the denominator.

## Items sold

**Definition:** The number of non-cancelled order-item rows, including items returned later.

## Average sale price

**Definition:** The average `sale_price` of non-cancelled order items.

## Gross margin

**Definition:** Gross margin is the sale price minus product cost for non-cancelled order items, reported as a money amount and as a percentage of gross revenue.

**SQL filter and calculation:**
```sql
WHERE oi.status <> 'Cancelled'

-- Gross margin amount:
SUM(oi.sale_price - p.cost)

-- Gross margin percentage:
100.0 * SUM(oi.sale_price - p.cost)
      / NULLIF(SUM(oi.sale_price), 0)
```

This assumes each order-item row represents one unit and `products.cost` is the applicable unit cost.

## Average order value (AOV)

**Definition:** Average order value is gross revenue divided by the number of distinct orders containing at least one non-cancelled order item.

**SQL filter and calculation:**
```sql
WHERE oi.status <> 'Cancelled'

-- Numerator:
SUM(oi.sale_price)

-- Denominator:
COUNT(DISTINCT oi.order_id)
```

Calculate the sum and distinct-order count over the same filtered order-item population.

## Active user

**Definition:** An active user is a customer with at least one non-cancelled order in the specified period.

**SQL filter pattern:**
```sql
WHERE o.created_at >= :period_start
  AND o.created_at <  :period_end
  AND o.status <> 'Cancelled'
```

Count unique customers with `COUNT(DISTINCT o.user_id)` after joining `orders o` to `users u` if customer attributes are needed.

## Last quarter

**Definition:** Last quarter means a specifically named, completed calendar quarter with an explicit start date and exclusive end date, not an ambiguous rolling period.

**SQL filter pattern (example: Q4 2023):**
```sql
WHERE o.created_at >= TIMESTAMPTZ '2023-10-01 00:00:00+00'
  AND o.created_at <  TIMESTAMPTZ '2024-01-01 00:00:00+00'
```

Name the intended quarter in the business question. The dataset's end date does not change the meaning of a calendar quarter.

---

## Consistency checks

- Return rate: returned non-cancelled items / all non-cancelled items.
- Cancelled rate: cancelled items / all items.
- Gross revenue: excludes cancelled items.
- Net revenue: excludes cancelled and returned items.
- Gross margin: uses the same non-cancelled item population for sales and costs.
- AOV: revenue and distinct-order denominator use the same non-cancelled item population.
