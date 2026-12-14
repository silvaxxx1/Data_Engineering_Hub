
-- ============================================================
--  sql/08_explain.sql
--  Companion to Chapter 13 — Query Execution Basics
--
--  Run with:
--    clickhouse-client --multiquery < sql/08_explain.sql
--
--  Assumes: EXPLAIN basics + sales table.
--  Focuses: ClickHouse-specific plans, pipeline, parallelism.
-- ============================================================

USE clickhouse_mastery;

-- Sanity check
SELECT count() AS sales_rows FROM sales;


-- ------------------------------------------------------------
-- 1. THE 4-STAGE JOURNEY: LOGICAL PLAN
-- ------------------------------------------------------------
-- EXPLAIN shows the high-level logical plan.

EXPLAIN
SELECT toDate(order_date) AS day, sum(amount) AS revenue
FROM sales
WHERE status = 'success'
GROUP BY day
ORDER BY revenue DESC
LIMIT 5;

-- Output will list the logical stages:
--   ReadFromMergeTree → Filter → Aggregating → Limit


-- ------------------------------------------------------------
-- 2. THE PHYSICAL PLAN: EXPLAIN PIPELINE
-- ------------------------------------------------------------
-- Shows how stages connect, which columns are read,
-- how many parts/granules are scanned, parallelism (×N).

EXPLAIN PIPELINE
SELECT toDate(order_date) AS day, sum(amount) AS revenue
FROM sales
WHERE status = 'success'
GROUP BY day
ORDER BY revenue DESC
LIMIT 5;


-- ------------------------------------------------------------
-- 3. COMPARE FAST vs SLOW QUERIES IN THE PIPELINE
-- ------------------------------------------------------------
-- 3a. KEY FILTER — order_date is first ORDER BY key → sparse index
EXPLAIN PIPELINE
SELECT count()
FROM sales
WHERE order_date >= '2026-03-05' AND order_date < '2026-03-06';

-- Look for ReadFromMergeTree with fewer granules read.

-- 3b. NON-KEY FILTER — status is not in ORDER BY key → full column scan
EXPLAIN PIPELINE
SELECT count()
FROM sales
WHERE status = 'success';

-- Look at the ReadFromMergeTree: it will show more granules read.

-- 3c. DIFF: Compare both — which columns get read, and how many granules.
-- (Notice the key filter reads FEWER granules.)


-- ------------------------------------------------------------
-- 4. VECTORIZATION AT WORK
-- ------------------------------------------------------------
-- The "Expression" stages in the pipeline show vectorized computation.
-- You'll see functions applied in one stage — not per-row.

EXPLAIN PIPELINE
SELECT
    amount * 1.18 AS amount_with_tax,
    round(amount * 1.18, 2) AS rounded
FROM sales
LIMIT 10;


-- ------------------------------------------------------------
-- 5. PARALLELISM MULTIPLIERS (×N)
-- ------------------------------------------------------------
-- Stages that run in parallel show "(×N)" where N = number of threads.
-- Compare a single-thread vs multi-thread scan.

-- 5a. Default parallelism (uses max_threads)
EXPLAIN PIPELINE
SELECT count() FROM sales;

-- 5b. Force single-threaded (×1 — no parallelism)
SELECT count() FROM sales
SETTINGS max_threads = 1;

EXPLAIN PIPELINE
SELECT count() FROM sales
SETTINGS max_threads = 1;

-- 5c. Force more parallelism
EXPLAIN PIPELINE
SELECT count() FROM sales
SETTINGS max_threads = 8;

-- In the plan you'll see "(×N)" — that's the parallelism multiplier.
-- 📌 More cores = more ×N = more speed (until hardware limit).


-- ------------------------------------------------------------
-- 6. PREWHERE vs WHERE IN THE PIPELINE
-- ------------------------------------------------------------
-- Compare the physical plans for the same query.

-- 6a. WHERE only
EXPLAIN PIPELINE
SELECT count()
FROM sales
WHERE order_date >= '2026-03-01' AND status = 'success';

-- 6b. Explicit PREWHERE
EXPLAIN PIPELINE
SELECT count()
FROM sales
PREWHERE order_date >= '2026-03-01'
WHERE status = 'success';

-- Look at how the stages are arranged — ClickHouse may also
-- auto-apply PREWHERE when it detects an advantage.


-- ------------------------------------------------------------
-- 7. READ THE REAL COST: query_log
-- ------------------------------------------------------------
-- Pair EXPLAIN with actual read counts for a full picture.

SELECT
    substring(query, 1, 100)            AS query_preview,
    formatReadableQuantity(read_rows)    AS rows_read,
    formatReadableSize(read_bytes)      AS bytes_read,
    formatReadableSize(memory_usage)    AS memory,
    query_duration_ms
FROM system.query_log
WHERE type = 'QueryFinish'
  AND query LIKE '%sales%'
ORDER BY event_time DESC
LIMIT 15;


-- ------------------------------------------------------------
-- 8. QUERY PROFILES FOR STAGE-LEVEL TIMING
-- ------------------------------------------------------------
-- system.query_log records query_profile for detailed per-stage timing.
-- Let's inspect a recent query's profile.

SELECT
    query_id,
    substring(query, 1, 60) AS query,
    query_duration_ms
FROM system.query_log
WHERE type = 'QueryFinish'
  AND query LIKE '%sales%'
ORDER BY event_time DESC
LIMIT 5;

-- For any query_id above, you can fetch the detailed profile:
--   SELECT * FROM system.query_log
--   WHERE query_id = '<paste_id_here>'
--   FORMAT Vertical;
--
-- (Look for "ProfileEvents" — that's where the stage-level
--  counters like SelectedRows, SelectedParts, etc. live.)


-- ------------------------------------------------------------
-- 9. VISUALIZE THE PIPELINE IN GRAPH FORMAT
-- ------------------------------------------------------------
-- ClickHouse supports EXPLAIN ... graph for a visual graph.
-- (Requires the client to support it, or pipe to graphviz.)

-- 9a. Text-based graph
EXPLAIN graph = 1
SELECT toDate(order_date) AS day, sum(amount) AS revenue
FROM sales
WHERE status = 'success'
GROUP BY day;

-- 9b. Dot format (pipe into graphviz externally if desired)
-- EXPLAIN graph = 1, compact = 0
-- SELECT ...  -- produces a .dot file


-- ------------------------------------------------------------
-- 10. SUMMARY: WHAT TO LOOK FOR IN EXPLAIN PIPELINE
-- ------------------------------------------------------------
-- ✅ ReadFromMergeTree: source — check the granule count
-- ✅ Filter / Prewhere: filter stage placement
-- ✅ Aggregating: GROUP BY stage
-- ✅ Limit: limit/sample stage
-- ✅ (×N): parallelism multiplier — N = threads used
-- ✅ Expression stages: vectorized computation
--
-- 📌 Quick diagnosis cheat sheet:
--   - Query slow? → Check granules scanned in ReadFromMergeTree
--   - Too many rows read? → Check WHERE / PREWHERE / index use
--   - Under-using CPU? → Check (×N) parallelism
--   - One stage dominates? → Look at query_log's ProfileEvents


SELECT 'EXPLAIN practice complete ✅' AS status, now() AS completed_at;
