-- ============================================================
--  sql/06_filter_sort.sql
--  Companion to Chapter 11 — Filtering & Sorting Data
--
--  Run with:
--    clickhouse-client --multiquery < sql/06_filter_sort.sql
--
--  Assumes: WHERE / IN / LIKE / ORDER BY / LIMIT + sales table.
--  Focuses: ClickHouse-specific filtering & sorting optimization.
-- ============================================================

USE clickhouse_mastery;


-- ------------------------------------------------------------
-- 1. KEY vs NON-KEY FILTERING (SPARSE INDEX IN ACTION)
-- ------------------------------------------------------------
-- Recall: sales is ORDER BY (order_date, customer_id)

-- 1a. Filter on KEY column (order_date) → index seek
SELECT count() AS on_key
FROM sales
WHERE order_date >= '2026-03-05' AND order_date < '2026-03-06';

-- 1b. Filter on NON-KEY column (status) → full column scan
SELECT count() AS on_non_key
FROM sales
WHERE status = 'success';

-- 1c. Combined: key filter narrows granules, then non-key filters
SELECT count() AS combined
FROM sales
WHERE order_date >= '2026-03-05' AND order_date < '2026-03-06'
  AND status = 'success';

-- Compare row reads from the query log
SELECT
    substring(query, 1, 100)          AS query_preview,
    formatReadableQuantity(read_rows) AS rows_read,
    query_duration_ms
FROM system.query_log
WHERE type = 'QueryFinish'
  AND query LIKE '%sales%'
ORDER BY event_time DESC
LIMIT 10;


-- ------------------------------------------------------------
-- 2. IN WITH A BIG LIST (STAYS FAST)
-- ------------------------------------------------------------
-- Thousands of values — still fast in ClickHouse.

SELECT count() AS matched
FROM sales
WHERE customer_id IN (
    SELECT number FROM numbers(9000, 1000)   -- 1000 synthetic IDs
);

-- Simpler: small IN list
SELECT count() AS matched_small
FROM sales
WHERE customer_id IN (1001, 1002, 1003, 1004, 1005);


-- ------------------------------------------------------------
-- 3. multiSearchAny vs CHAINED LIKE
-- ------------------------------------------------------------
-- Build a table with a text column to test on.

DROP TABLE IF EXISTS text_search_demo;

CREATE TABLE text_search_demo
(
    id      UInt32,
    message String
)
ENGINE = MergeTree()
ORDER BY id;

INSERT INTO text_search_demo
SELECT
    number,
    concat(
        'event_',
        toString(number % 100),
        '_status_',
        ['success', 'failed', 'pending', 'error'][(number % 4) + 1]
    )
FROM numbers(100000);

-- 3a. ❌ Chained LIKE with OR
SELECT count() AS chained_like_count
FROM text_search_demo
WHERE message LIKE '%success%'
   OR message LIKE '%failed%'
   OR message LIKE '%error%';

-- 3b. ✅ multiSearchAny — single optimized pass
SELECT count() AS multi_search_count
FROM text_search_demo
WHERE multiSearchAny(message, ['success', 'failed', 'error']);

-- Compare read_rows / duration in the log
SELECT
    substring(query, 1, 100)          AS query_preview,
    formatReadableQuantity(read_rows) AS rows_read,
    query_duration_ms
FROM system.query_log
WHERE type = 'QueryFinish'
  AND query LIKE '%text_search_demo%'
ORDER BY event_time DESC
LIMIT 10;


-- ------------------------------------------------------------
-- 4. ORDER BY HAS TWO PERSONALITIES
-- ------------------------------------------------------------
-- Storage ORDER BY (from CREATE TABLE) → speed
-- Results ORDER BY (in SELECT) → presentation

-- 4a. Results ORDER BY only (presentation)
SELECT order_date, amount
FROM sales
ORDER BY amount DESC
LIMIT 5;

-- 4b. The physical storage order — inspect it
SELECT
    name,
    sorting_key,
    partition_key
FROM system.tables
WHERE database = 'clickhouse_mastery' AND name = 'sales';

-- 4c. Recall: a SELECT ORDER BY on a non-key column does NOT change
--     storage — it only reorders the RESULT rows.
SELECT order_date, amount
FROM sales
ORDER BY amount DESC
LIMIT 5;

-- (Same query as 4a — but look at the read_rows: full scan of amount.)


-- ------------------------------------------------------------
-- 5. TOP-N WITH ORDER BY + LIMIT
-- ------------------------------------------------------------
-- ClickHouse keeps only the top N in memory.

-- 5a. Top 10 revenue days
SELECT
    toDate(order_date) AS day,
    sum(amount)        AS revenue
FROM sales
GROUP BY day
ORDER BY revenue DESC
LIMIT 10;

-- 5b. Bottom 5 orders
SELECT order_date, customer_id, amount
FROM sales
ORDER BY amount ASC
LIMIT 5;

-- 5c. Top N per status — still uses top-N internally
SELECT
    status,
    count()      AS orders,
    sum(amount)  AS revenue
FROM sales
GROUP BY status
ORDER BY revenue DESC
LIMIT 3;
