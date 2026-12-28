# Data cleaning

This document records every change made to the theLook CSV files before they are loaded into PostgreSQL, and why.

## Principles

1. **Raw files are never edited.** All cleaning happens in `scripts/load_data.py`, so the cleaning can be repeated on a fresh download.
2. **Fill a value only when a placeholder is clearer than a gap.** Never invent data that could mislead a user.
3. **Never delete rows to fix a problem** if other tables depend on them.

## Source files

| File | Rows | Loaded into |
|---|---|---|
| `users.csv` | 100,000 | `users` |
| `products.csv` | 29,120 | `products` |
| `orders.csv` | 125,226 | `orders` |
| `order_items.csv` | 181,759 | `order_items` |

The loader also ignores `events.csv`, `inventory_items.csv` and `distribution_centers.csv`. They are not needed for the current questions.

## Issues and decisions

| Table | Column | Issue | Rows affected | Decision |
|---|---|---|---|---|
| products | name | Empty | 2 | Set to `Unknown product <id>` |
| products | brand | Empty | 24 | Keep `NULL` |
| order_items | returned_at | Empty | Most rows | Keep `NULL`. It means "not returned". |
| users | country | `Brasil` is not in English | 14,507 | Renamed to `Brazil` |
| users | country | `Deutschland` duplicates `Germany` | 2 | Renamed to `Germany` |
| users | country | `España` duplicates `Spain` | 2 | Renamed to `Spain` |

### Why `Unknown product <id>` and not deletion

`order_items.product_id` points to these two products. Deleting them would either break the foreign key or force us to delete real sales. The placeholder keeps the sales and makes the gap visible in results.

### Why `brand` stays `NULL`

We don't know the brand. Guessing one would give users a wrong answer to questions like "which brand had the most returns?"

### Why `returned_at` stays `NULL`

In this dataset, an empty `returned_at` means the item was not returned. That is the correct meaning, so it is not a missing value.

### Why country names are standardised

The same country appeared under different spellings, which split its totals in any query grouped by country. The mapping is `COUNTRY_FIXES` in `scripts/load_data.py`.

`España` may show as garbled characters in PowerShell output. This is a console display issue; the CSV file itself is correct UTF-8.

## Checks

| Check | Status |
|---|---|
| Row counts match the CSV files | Done, in `load_data.py` |
| Every `order_items.product_id` exists in `products` | Verified manually, not yet in the script |
| Every `orders.user_id` exists in `users` | Verified manually, not yet in the script |

The foreign-key checks were run with pandas during analysis. Adding them to the loader is a future task.

## Schema changes made because of the data

| Change | Reason |
|---|---|
| `products.name` is `NOT NULL` | Enforced after cleaning |
| `users.first_name`, `last_name` are `NOT NULL` | No empty values found |
| Timestamps are `TIMESTAMPTZ` | Source data includes `+00:00` offsets |
| `order_items.status` has a `CHECK` constraint | Restricts values to the five in the data |