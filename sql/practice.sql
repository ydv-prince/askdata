-- AskData: 20 business questions for SQL practice

-- BASICS (1-5)
-- Q1: Which product categories have the highest return rate?
-- Return rate = returned items / items that were not cancelled.
SELECT p.category,
       COUNT(*) FILTER (WHERE oi.returned_at IS NOT NULL) AS returned_items,
       COUNT(*) AS total_items,
       ROUND(100.0 * COUNT(*) FILTER (WHERE oi.returned_at IS NOT NULL) / NULLIF(COUNT(*), 0), 2) AS return_rate_pct
FROM order_items oi
JOIN products p ON p.id = oi.product_id
WHERE oi.status <> 'Cancelled'
GROUP BY p.category
ORDER BY return_rate_pct DESC;

-- Q2: How many users are there by country?
SELECT country, COUNT(*) AS user_count
FROM users
GROUP BY country
ORDER BY user_count DESC, country;

-- Q3: How many orders are there by status?
SELECT status, COUNT(*) AS order_count
FROM orders
GROUP BY status
ORDER BY order_count DESC, status;

-- Q4: What is the average sale price of order items?
SELECT ROUND(AVG(sale_price), 2) AS average_sale_price
FROM order_items
WHERE status <> 'Cancelled';

-- Q5: How many products are in each department?
SELECT department, COUNT(*) AS product_count
FROM products
GROUP BY department
ORDER BY product_count DESC, department;

-- JOINS (6-10)
-- Q6: Which users placed the most orders?
SELECT u.id AS user_id, u.first_name, u.last_name, COUNT(o.id) AS order_count
FROM users u
JOIN orders o ON o.user_id = u.id
GROUP BY u.id, u.first_name, u.last_name
ORDER BY order_count DESC, user_id
LIMIT 10;

-- Q7: What is the total sales value per product category?
-- Cancelled items are excluded.
SELECT p.category, ROUND(SUM(oi.sale_price), 2) AS sales_value
FROM order_items oi
JOIN products p ON p.id = oi.product_id
WHERE oi.status <> 'Cancelled'
GROUP BY p.category
ORDER BY sales_value DESC;

-- Q8: Which brands have the most items sold?
-- Cancelled items are excluded; each remaining order-item row counts as one item.
SELECT COALESCE(p.brand, 'Unknown brand') AS brand, COUNT(*) AS items_sold
FROM order_items oi
JOIN products p ON p.id = oi.product_id
WHERE oi.status <> 'Cancelled'
GROUP BY COALESCE(p.brand, 'Unknown brand')
ORDER BY items_sold DESC
LIMIT 10;

-- Q9: How many distinct users bought each product category?
SELECT p.category, COUNT(DISTINCT o.user_id) AS distinct_users
FROM order_items oi
JOIN products p ON p.id = oi.product_id
JOIN orders o ON o.id = oi.order_id
WHERE oi.status <> 'Cancelled'
GROUP BY p.category
ORDER BY distinct_users DESC, p.category;

-- Q10: Which products have never been ordered?
SELECT p.id AS product_id, p.name, p.category
FROM products p
WHERE NOT EXISTS (SELECT 1 FROM order_items oi WHERE oi.product_id = p.id)
ORDER BY p.id;

-- TIME (11-14)
-- Q11: How many orders were placed per month?
SELECT DATE_TRUNC('month', created_at)::date AS order_month, COUNT(*) AS order_count
FROM orders
WHERE created_at IS NOT NULL
GROUP BY DATE_TRUNC('month', created_at)
ORDER BY order_month;

-- Q12: What is the monthly revenue trend?
-- Revenue = sum of non-cancelled order-item sale prices, grouped by order creation month.
SELECT DATE_TRUNC('month', o.created_at)::date AS order_month,
       ROUND(SUM(oi.sale_price), 2) AS revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.id
WHERE o.created_at IS NOT NULL AND oi.status <> 'Cancelled'
GROUP BY DATE_TRUNC('month', o.created_at)
ORDER BY order_month;

-- Q13: Which month had the most returned items? Month is based on returned_at.
SELECT DATE_TRUNC('month', returned_at)::date AS return_month, COUNT(*) AS returned_item_count
FROM order_items
WHERE returned_at IS NOT NULL
GROUP BY DATE_TRUNC('month', returned_at)
ORDER BY returned_item_count DESC, return_month
LIMIT 1;

-- Q14: How many orders were placed in 2023?
SELECT COUNT(*) AS orders_placed_in_2023
FROM orders
WHERE created_at >= TIMESTAMPTZ '2023-01-01 00:00:00+00'
  AND created_at < TIMESTAMPTZ '2024-01-01 00:00:00+00';

-- BUSINESS METRICS (15-18)
-- Q15: What is the gross margin per product category?
-- Gross margin value = sum(sale price - product cost) for non-cancelled items.
SELECT p.category,
       ROUND(SUM(oi.sale_price - p.cost), 2) AS gross_margin,
       ROUND(100.0 * SUM(oi.sale_price - p.cost) / NULLIF(SUM(oi.sale_price), 0), 2) AS gross_margin_pct
FROM order_items oi
JOIN products p ON p.id = oi.product_id
WHERE oi.status <> 'Cancelled'
GROUP BY p.category
ORDER BY gross_margin DESC;

-- Q16: Which country has the highest average order value?
-- Calculate each order value first, then average order values by customer country.
SELECT u.country, ROUND(AVG(ot.order_value), 2) AS average_order_value
FROM (
    SELECT o.id AS order_id, o.user_id, SUM(oi.sale_price) AS order_value
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.id
    WHERE oi.status <> 'Cancelled'
    GROUP BY o.id, o.user_id
) ot
JOIN users u ON u.id = ot.user_id
GROUP BY u.country
ORDER BY average_order_value DESC
LIMIT 1;

-- Q17: What share of all orders are cancelled?
SELECT COUNT(*) FILTER (WHERE status = 'Cancelled') AS cancelled_orders,
       COUNT(*) AS total_orders,
       ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'Cancelled') / NULLIF(COUNT(*), 0), 2) AS cancelled_order_pct
FROM orders;

-- Q18: What is the cancelled rate by country?
-- Cancelled rate = cancelled order items / all order items.
-- Country is taken from the customer who placed the order.
SELECT
    u.country,
    COUNT(*) FILTER (WHERE oi.status = 'Cancelled') AS cancelled_items,
    COUNT(*) AS total_items,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE oi.status = 'Cancelled')
        / NULLIF(COUNT(*), 0),
        2
    ) AS cancelled_rate_pct
FROM order_items oi
JOIN orders o ON o.id = oi.order_id
JOIN users u ON u.id = o.user_id
GROUP BY u.country
ORDER BY cancelled_rate_pct DESC, u.country;

-- THINKING QUESTIONS (19-20)
-- Q19: Which users have returned items in more than one product category?
SELECT u.id AS user_id, u.first_name, u.last_name,
       COUNT(DISTINCT p.category) AS returned_category_count
FROM users u
JOIN orders o ON o.user_id = u.id
JOIN order_items oi ON oi.order_id = o.id
JOIN products p ON p.id = oi.product_id
WHERE oi.returned_at IS NOT NULL
GROUP BY u.id, u.first_name, u.last_name
HAVING COUNT(DISTINCT p.category) > 1
ORDER BY returned_category_count DESC, user_id
LIMIT 20;

-- Q20: Which products have a return rate above the average for their category?
-- Both rates use non-cancelled order items.

WITH product_rates AS (
    SELECT
        p.id AS product_id,
        p.name,
        p.category,
        COUNT(*) AS item_count,
        COUNT(*) FILTER (
            WHERE oi.returned_at IS NOT NULL
        )::numeric / NULLIF(COUNT(*), 0) AS product_return_rate
    FROM products p
    JOIN order_items oi
        ON oi.product_id = p.id
    WHERE oi.status <> 'Cancelled'
    GROUP BY p.id, p.name, p.category
),

category_rates AS (
    SELECT
        p.category,
        COUNT(*) FILTER (
            WHERE oi.returned_at IS NOT NULL
        )::numeric / NULLIF(COUNT(*), 0) AS category_return_rate
    FROM products p
    JOIN order_items oi
        ON oi.product_id = p.id
    WHERE oi.status <> 'Cancelled'
    GROUP BY p.category
)

SELECT
    pr.product_id,
    pr.name,
    pr.category,
    pr.item_count,
    ROUND(100.0 * pr.product_return_rate, 2)
        AS product_return_rate_pct,
    ROUND(100.0 * cr.category_return_rate, 2)
        AS category_return_rate_pct
FROM product_rates pr
JOIN category_rates cr
    ON cr.category = pr.category
WHERE pr.product_return_rate > cr.category_return_rate
  AND pr.item_count >= 15
ORDER BY
    pr.category,
    pr.product_return_rate DESC;

-- Only products with at least 15 non-cancelled items. At this size,
-- one return moves the rate by about 7 points, so treat results as leads.