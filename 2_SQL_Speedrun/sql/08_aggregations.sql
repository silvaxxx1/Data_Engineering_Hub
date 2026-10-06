
-- ============================================================
-- 08 — Aggregations / GROUP BY / HAVING
-- COUNT | SUM | AVG | MIN | MAX | GROUP BY | HAVING
-- Prereq: 01_create_table.sql must have been run
-- ============================================================

-- ── Block 1 — Simple aggregates ────────────────────────────
SELECT COUNT(*) FROM ecommerce.customers;
SELECT COUNT(phone) FROM ecommerce.customers;
SELECT COUNT(DISTINCT city) FROM ecommerce.customers;

SELECT SUM(price) FROM ecommerce.products;
SELECT AVG(price) FROM ecommerce.products;
SELECT MIN(price), MAX(price) FROM ecommerce.products;

-- Multiple aggregates in one row
SELECT
    COUNT(*)   AS total_products,
    SUM(price) AS total_value,
    AVG(price) AS avg_price,
    MIN(price) AS cheapest,
    MAX(price) AS most_expensive
FROM ecommerce.products;

-- ── Block 2 — GROUP BY one column ──────────────────────────
SELECT category, COUNT(*) AS num_products
FROM ecommerce.products
GROUP BY category;

SELECT category, AVG(price) AS avg_price
FROM ecommerce.products
GROUP BY category;

-- ── Block 3 — GROUP BY multiple columns ────────────────────
SELECT city, state, COUNT(*) AS num_customers
FROM ecommerce.customers
GROUP BY city, state;

-- ── Block 4 — HAVING (filter groups) ───────────────────────
SELECT category, COUNT(*) AS num_products
FROM ecommerce.products
GROUP BY category
HAVING COUNT(*) > 1;

-- ── Block 5 — WHERE + GROUP BY + HAVING ────────────────────
SELECT category, COUNT(*) AS num_products, AVG(price) AS avg_price
FROM ecommerce.products
WHERE in_stock = TRUE
GROUP BY category
HAVING AVG(price) > 20;

-- ── Block 6 — Aggregations + ORDER BY ──────────────────────
SELECT category, SUM(price) AS total_value
FROM ecommerce.products
GROUP BY category
ORDER BY total_value DESC;

-- ── Block 7 — The golden rule in action ────────────────────
-- ✅ category grouped, distinct product count aggregated
SELECT category, COUNT(DISTINCT product_name) AS distinct_products
FROM ecommerce.products
GROUP BY category;

-- ❌ This would error — product_name is neither grouped nor aggregated
-- SELECT category, product_name, COUNT(*)
-- FROM ecommerce.products
-- GROUP BY category;

-- ── Block 8 — COALESCE with aggregates ─────────────────────
-- Returns 0 instead of NULL for empty sets
SELECT COALESCE(SUM(price), 0) AS total
FROM ecommerce.products
WHERE 1 = 0;