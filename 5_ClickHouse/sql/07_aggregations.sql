```

---

# 📁 `sql/07_aggregations.sql` — Aggregation Practice

```sql
-- ============================================================
--  sql/07_aggregations.sql
--  Companion to Chapter 12 — Aggregation Basics
--
--  Run with:
--    clickhouse-client --multiquery < sql/07_aggregations.sql
--
--  Assumes: GROUP BY / SUM / AVG / COUNT / MIN / MAX + sales table.
--  Focuses: ClickHouse-specific aggregation superpowers.
-- ============================================================

USE clickhouse_mastery;


-- ------------------------------------------------------------
-- 1. count() MICRO-OPTIMIZATION
-- ------------------------------------------------------------
-- Fastest form: nothing inside count()
SELECT count()     AS fastest FROM sales;      -- ✅ best
SELECT count(*)    AS star    FROM sales;      -- ⚠️ works
SELECT count(order_date) AS col FROM sales;    -- ⚠️ slower

-- Compare read_rows/duration in the query log
SELECT
    substring(query, 1, 60)          AS query_preview,
    formatReadableQuantity(read_rows) AS rows_read,
    query_duration_ms
FROM system.query_log
WHERE type = 'QueryFinish'
  AND query LIKE 'SELECT count%sales%'
ORDER BY event_time DESC
LIMIT 5;


-- ------------------------------------------------------------
-- 2. any() — QUIET PERFORMANCE HERO
-- ------------------------------------------------------------
-- Group by customer, get ONE product_id per customer.
-- any() grabs the first it sees — no comparisons.

SELECT
    customer_id,
    count()                         AS order_count,
    any(product_id)                 AS one_product,
    min(product_id)                 AS min_product,        -- for comparison
    max(product_id)                 AS max_product
FROM sales
GROUP BY customer_id
ORDER BY customer_id;


-- ------------------------------------------------------------
-- 3. GROUP BY RECAP + AGGREGATION PER GROUP
-- ------------------------------------------------------------
SELECT
    status,
    count()      AS orders,
    sum(amount)  AS revenue,
    avg(amount)  AS avg_order,
    min(amount)  AS smallest,
    max(amount)  AS biggest
FROM sales
GROUP BY status
ORDER BY revenue DESC;


-- ------------------------------------------------------------
-- 4. uniq() vs uniqExact() — SPEED vs ACCURACY
-- ------------------------------------------------------------
-- Count unique customers per day (approximate vs exact).

SELECT
    toDate(order_date)      AS day,
    uniq(customer_id)       AS approx_customers,
    uniqExact(customer_id)  AS exact_customers
FROM sales
GROUP BY day
ORDER BY day;

-- On a big table the difference shows; on 30 rows it's the same.
-- The trade-off is real at scale: uniq() uses ~constant memory,
-- uniqExact() scales with unique count.


-- ------------------------------------------------------------
-- 5. argMax() — REPLACES SUBQUERIES
-- ------------------------------------------------------------
-- "Which customer made the single biggest purchase?"

SELECT argMax(customer_id, amount) AS biggest_buyer
FROM sales;

-- Also: which product was sold at the highest price per customer?
SELECT
    customer_id,
    argMax(product_id, amount) AS top_product,
    max(amount)                AS max_amount
FROM sales
GROUP BY customer_id
ORDER BY max_amount DESC;


-- ------------------------------------------------------------
-- 6. -If SUFFIXES — MULTIPLE METRICS IN ONE PASS
-- ------------------------------------------------------------
-- Traditional way (verbose):
SELECT
    sum(amount)                                              AS total_rev,
    SUM(CASE WHEN status = 'success' THEN amount ELSE 0 END) AS success_rev_case,
    SUM(CASE WHEN status = 'failed'  THEN amount ELSE 0 END) AS failed_rev_case
FROM sales;

-- ✅ ClickHouse way — multiple metrics in ONE pass:
SELECT
    sum(amount)                          AS total_revenue,
    sumIf(amount, status = 'success')    AS success_revenue,
    sumIf(amount, status = 'failed')     AS failed_revenue,
    countIf(status = 'pending')          AS pending_orders,
    avgIf(amount, status = 'success')    AS avg_success_order,
    maxIf(amount, customer_id >= 1003)   AS max_high_id_order
FROM sales;

-- -If with grouping
SELECT
    customer_id,
    count()                                AS total_orders,
    countIf(status = 'success')            AS successful_orders,
    sumIf(amount, status = 'success')      AS successful_spend,
    avgIf(amount, status = 'success')      AS avg_success_order
FROM sales
GROUP BY customer_id
ORDER BY successful_spend DESC
LIMIT 10;


-- ------------------------------------------------------------
-- 7. HIGH-CARDINALITY GROUP BY (simulate the problem)
-- ------------------------------------------------------------
-- A high-cardinality GROUP BY builds a large in-memory hash table.
-- Here: 100,000 unique users — memory-heavy but manageable.

DROP TABLE IF EXISTS events_high_card;

CREATE TABLE events_high_card
(
    user_id    UInt32,
    event_date DateTime,
    amount     Decimal(10, 2)
)
ENGINE = MergeTree()
ORDER BY user_id;

INSERT INTO events_high_card
SELECT
    number                                                       AS user_id,
    toDateTime('2026-03-01 00:00:00') + number * 60              AS event_date,
    toDecimal64((number % 1000) + 1, 2)                          AS amount
FROM numbers(100000);

-- 7a. GROUP BY high cardinality — uses lots of RAM
SELECT count() AS rows_before
FROM events_high_card;

SELECT
    user_id,
    sum(amount) AS total
FROM events_high_card
GROUP BY user_id
ORDER BY total DESC
LIMIT 10;


-- ------------------------------------------------------------
-- 8. max_bytes_before_external_group_by — MEMORY SAFETY
-- ------------------------------------------------------------
-- Set the threshold to spill to disk instead of crashing.
-- Here we set a low threshold to actually trigger spilling.

SELECT
    user_id,
    sum(amount) AS total
FROM events_high_card
GROUP BY user_id
ORDER BY total DESC
LIMIT 10
SETTINGS max_bytes_before_external_group_by = 1000000;   -- 1 MB (low, to trigger)

-- Compare query log entries (in-memory vs spilled)
SELECT
    substring(query, 1, 80)            AS query_preview,
    formatReadableSize(memory_usage)   AS memory_used,
    query_duration_ms
FROM system.query_log
WHERE type = 'QueryFinish'
  AND query LIKE '%events_high_card%'
ORDER BY event_time DESC
LIMIT 10;


-- ------------------------------------------------------------
-- 9. PUTTING IT TOGETHER: FULL BUSINESS QUERY
-- ------------------------------------------------------------
-- "For each day in March 2026, show:
--    - total orders and revenue
--    - successful vs failed revenue
--    - unique customers (approx)
--    - who placed the biggest order that day"

SELECT
    toDate(order_date)                       AS day,
    count()                                  AS total_orders,
    sum(amount)                              AS total_revenue,
    sumIf(amount, status = 'success')        AS success_revenue,
    sumIf(amount, status = 'failed')         AS failed_revenue,
    countIf(status = 'success')              AS success_orders,
    uniq(customer_id)                        AS unique_customers,
    argMax(customer_id, amount)              AS biggest_buyer
FROM sales
WHERE order_date >= '2026-03-01' AND order_date < '2026-04-01'
GROUP BY day
ORDER BY day;


-- ------------------------------------------------------------
-- 10. CLEANUP (optional)
-- ------------------------------------------------------------
-- DROP TABLE IF EXISTS events_high_card;


SELECT 'Aggregations practice complete ✅' AS status, now() AS completed_at;
