
-- ============================================================
--  sql/05_basic_queries.sql
--  Companion to Chapter 10 — Basic SQL Queries
--
--  Run with:
--    clickhouse-client --multiquery < sql/05_basic_queries.sql
--
--  Assumes: SELECT / WHERE / GROUP BY / ORDER BY / LIMIT,
--           plus the `sales` table from sql/04.
--  Focuses: ClickHouse-specific query angles.
-- ============================================================

USE clickhouse_mastery;

-- Make sure the sales table exists
SELECT count() AS sales_rows FROM sales;


-- ------------------------------------------------------------
-- 1. COLUMN PROJECTION: BE SPECIFIC
-- ------------------------------------------------------------
-- Compare what SELECT * touches vs an explicit projection.
-- (Look at system.query_log read_rows afterward.)

-- ❌ Reads ALL 5 columns
SELECT * FROM sales LIMIT 5;

-- ✅ Reads ONLY the column we need (for this sum)
SELECT sum(amount) AS total_revenue FROM sales;

-- ✅ Two columns only
SELECT order_date, amount FROM sales ORDER BY order_date LIMIT 5;


-- ------------------------------------------------------------
-- 2. VECTORIZED EXPRESSIONS + ALIAS REUSE
-- ------------------------------------------------------------
-- Compute 18% tax, name it, then reuse the alias in the SAME SELECT.

SELECT
    order_date,
    amount,
    amount * 0.18       AS tax_amount,
    amount + tax_amount AS total_price    -- alias reused immediately
FROM sales
WHERE amount > 100
ORDER BY amount DESC
LIMIT 10;


-- ------------------------------------------------------------
-- 3. WHERE ON THE ORDER BY KEY vs A NON-KEY COLUMN
-- ------------------------------------------------------------
-- sales is ORDER BY (order_date, customer_id)

-- 3a. Key column: sparse index skips granules
SELECT count() AS march_5_rows
FROM sales
WHERE order_date >= '2026-03-05' AND order_date < '2026-03-06';

-- 3b. Non-key column: full column scan
SELECT count() AS successful_rows
FROM sales
WHERE status = 'success';

-- 3c. Both: key filter narrows granules first, then status filter applies
SELECT count() AS successful_march_5
FROM sales
WHERE order_date >= '2026-03-05' AND order_date < '2026-03-06'
  AND status = 'success';

-- Inspect the read_rows from the query log to compare
SELECT
    substring(query, 1, 100)          AS query_preview,
    formatReadableQuantity(read_rows) AS rows_read,
    formatReadableQuantity(result_rows) AS result_rows,
    query_duration_ms
FROM system.query_log
WHERE type = 'QueryFinish'
  AND query LIKE '%sales%'
ORDER BY event_time DESC
LIMIT 10;


-- ------------------------------------------------------------
-- 4. AGGREGATIONS — CLICKHOUSE STYLE
-- ------------------------------------------------------------
-- 4a. Fastest count: nothing inside the parens
SELECT count() AS fastest_count FROM sales;

-- 4b. Standard aggregates
SELECT
    count()               AS orders,
    sum(amount)           AS total_revenue,
    avg(amount)           AS avg_order_value,
    min(amount)           AS smallest_order,
    max(amount)           AS biggest_order
FROM sales;

-- 4c. Per-customer view with `any()`
-- any() grabs the first product_id it sees — no comparisons,
-- faster than min()/max() when any value works.
SELECT
    customer_id,
    count()           AS order_count,
    sum(amount)       AS total_spent,
    any(product_id)   AS one_product
FROM sales
GROUP BY customer_id
ORDER BY total_spent DESC
LIMIT 10;

-- 4d. Per-status breakdown
SELECT
    status,
    count()      AS orders,
    sum(amount)  AS revenue
FROM sales
GROUP BY status
ORDER BY revenue DESC;


-- ------------------------------------------------------------
-- 5. LIMIT vs SAMPLE
-- ------------------------------------------------------------
-- 5a. LIMIT — runs the FULL query, then trims
SELECT order_date, amount
FROM sales
ORDER BY order_date
LIMIT 5;

-- 5b. SAMPLE — only scans a fraction of the data
-- (On a 30-row table this is toy-sized; on billions it's huge.)
SELECT count() FROM sales SAMPLE 0.1;
SELECT count() FROM sales SAMPLE 0.5;

-- 5c. LIMIT after aggregation (common pattern)
SELECT
    customer_id,
    sum(amount) AS total_spent
FROM sales
GROUP BY customer_id
ORDER BY total_spent DESC
LIMIT 3;


-- ------------------------------------------------------------
-- 6. INLINE FORMAT
-- ------------------------------------------------------------
-- 6a. JSON — API-ready
SELECT order_date, amount
FROM sales
ORDER BY order_date
LIMIT 3
FORMAT JSON;

-- 6b. Vertical — pivot columns to rows for readability
SELECT *
FROM sales
ORDER BY order_date
LIMIT 2
FORMAT Vertical;

-- 6c. CSV — export-ready
SELECT order_date, customer_id, amount
FROM sales
LIMIT 3
FORMAT CSV;

-- 6d. TSV — default ClickHouse format (tab-separated)
SELECT customer_id, amount FROM sales LIMIT 3 FORMAT TSV;


-- ------------------------------------------------------------
-- 7. PUTTING IT TOGETHER: A REAL ANALYTICS QUERY
-- ------------------------------------------------------------
-- "What were our top 3 revenue days in early March?"
-- Uses: explicit projection, WHERE on ORDER BY key,
--       GROUP BY, ORDER BY + LIMIT, alias reuse.

SELECT
    toDate(order_date)             AS day,
    count()                        AS order_count,
    sum(amount)                    AS revenue,
    round(avg(amount), 2)          AS avg_order_value,
    sumIf(amount, status = 'success') AS successful_revenue
FROM sales
WHERE order_date >= '2026-03-01' AND order_date < '2026-03-11'
GROUP BY day
ORDER BY revenue DESC
LIMIT 3;


-- ------------------------------------------------------------
-- 8. QUERY LOG: SEE WHAT CLICKHOUSE ACTUALLY READ
-- ------------------------------------------------------------
-- After running the queries above, this shows the cost of each one.
-- Useful for spotting a SELECT * that pulled too much.

SELECT
    event_time,
    substring(query, 1, 80)            AS query_preview,
    formatReadableQuantity(read_rows)  AS rows_read,
    formatReadableSize(read_bytes)     AS bytes_read,
    query_duration_ms
FROM system.query_log
WHERE type = 'QueryFinish'
  AND query NOT LIKE '%system.query_log%'
ORDER BY event_time DESC
LIMIT 15;


SELECT 'Basic queries practice complete ✅' AS status, now() AS completed_at;
