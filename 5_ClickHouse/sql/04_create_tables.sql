-- ============================================================
--  sql/04_create_tables.sql
--  Companion to Chapter 8 — Creating Databases & Tables
--
--  Run with:
--    clickhouse-client --multiquery < sql/04_create_tables.sql
--
--  Assumes: basic CREATE TABLE / INSERT / SELECT.
--  Focuses: three pillars (engine + ORDER BY), sparse index,
--           daily table commands.
-- ============================================================


-- ------------------------------------------------------------
-- 1. ENSURE THE MODULE DATABASE EXISTS
-- ------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS clickhouse_mastery;
USE clickhouse_mastery;


-- ------------------------------------------------------------
-- 2. THE MAIN EVENT: PRODUCTION `sales` TABLE (3 PILLARS)
-- ------------------------------------------------------------
-- Schema: typed, no Nullable, Decimal for money
-- Engine: MergeTree
-- ORDER BY: matches our most common WHERE patterns

DROP TABLE IF EXISTS sales;

CREATE TABLE sales
(
    order_date   DateTime,
    customer_id  UInt32,
    product_id   UInt32,
    amount       Decimal(10, 2),
    status       Enum8('pending' = 1, 'success' = 2, 'failed' = 3)
)
ENGINE = MergeTree()
PARTITION BY toYYYYMM(order_date)
ORDER BY (order_date, customer_id);

DESCRIBE sales;

SELECT create_table_query
FROM system.tables
WHERE database = 'clickhouse_mastery' AND name = 'sales'
FORMAT Vertical;


-- ------------------------------------------------------------
-- 3. LOAD SAMPLE DATA (30 rows — mirrors data/sales_sample.csv)
-- ------------------------------------------------------------
INSERT INTO sales VALUES
    ('2026-03-01 00:00:00', 1001, 501, 1200.00, 'success'),
    ('2026-03-01 00:00:00', 1002, 502,   25.00, 'success'),
    ('2026-03-01 00:00:00', 1003, 503,   80.00, 'failed'),
    ('2026-03-02 00:00:00', 1001, 502,   25.00, 'success'),
    ('2026-03-02 00:00:00', 1004, 504,  450.00, 'success'),
    ('2026-03-02 00:00:00', 1005, 501, 1200.00, 'pending'),
    ('2026-03-03 00:00:00', 1002, 503,   80.00, 'success'),
    ('2026-03-03 00:00:00', 1006, 505,   15.00, 'success'),
    ('2026-03-03 00:00:00', 1001, 501, 1200.00, 'success'),
    ('2026-03-04 00:00:00', 1003, 504,  450.00, 'failed'),
    ('2026-03-04 00:00:00', 1004, 502,   25.00, 'success'),
    ('2026-03-04 00:00:00', 1005, 505,   15.00, 'success'),
    ('2026-03-05 00:00:00', 1006, 501, 1200.00, 'success'),
    ('2026-03-05 00:00:00', 1002, 502,   25.00, 'pending'),
    ('2026-03-05 00:00:00', 1001, 503,   80.00, 'success'),
    ('2026-03-06 00:00:00', 1003, 504,  450.00, 'success'),
    ('2026-03-06 00:00:00', 1004, 505,   15.00, 'success'),
    ('2026-03-06 00:00:00', 1005, 501, 1200.00, 'failed'),
    ('2026-03-07 00:00:00', 1006, 502,   25.00, 'success'),
    ('2026-03-07 00:00:00', 1002, 503,   80.00, 'success'),
    ('2026-03-07 00:00:00', 1001, 504,  450.00, 'success'),
    ('2026-03-08 00:00:00', 1003, 505,   15.00, 'success'),
    ('2026-03-08 00:00:00', 1004, 501, 1200.00, 'pending'),
    ('2026-03-08 00:00:00', 1005, 502,   25.00, 'success'),
    ('2026-03-09 00:00:00', 1006, 503,   80.00, 'success'),
    ('2026-03-09 00:00:00', 1002, 504,  450.00, 'success'),
    ('2026-03-09 00:00:00', 1001, 505,   15.00, 'success'),
    ('2026-03-10 00:00:00', 1003, 501, 1200.00, 'success'),
    ('2026-03-10 00:00:00', 1004, 502,   25.00, 'success'),
    ('2026-03-10 00:00:00', 1005, 503,   80.00, 'failed');

SELECT count() AS rows_loaded FROM sales;
SELECT * FROM sales ORDER BY order_date, customer_id LIMIT 5;


-- ------------------------------------------------------------
-- 4. SPARSE INDEX DEMO: ROW READS VIA system.query_log
-- ------------------------------------------------------------
-- Filter on ORDER BY key (order_date) → skips granules
SELECT count() AS rows_march_5
FROM sales
WHERE order_date >= '2026-03-05' AND order_date < '2026-03-06';

-- Filter on non-key column (status) → full column scan
SELECT count() AS rows_status_success
FROM sales
WHERE status = 'success';

-- Compare read_rows in the query log
SELECT
    substring(query, 1, 90)          AS query_preview,
    formatReadableQuantity(read_rows) AS rows_read,
    query_duration_ms
FROM system.query_log
WHERE type = 'QueryFinish'
  AND query LIKE '%sales%'
ORDER BY event_time DESC
LIMIT 5;


-- ------------------------------------------------------------
-- 5. CLONE A TABLE (backup / staging)
-- ------------------------------------------------------------
DROP TABLE IF EXISTS sales_backup;
CREATE TABLE sales_backup AS sales;

SELECT count() AS backup_rows FROM sales_backup;

SELECT
    name,
    engine,
    sorting_key,
    partition_key,
    total_rows
FROM system.tables
WHERE database = 'clickhouse_mastery'
  AND name IN ('sales', 'sales_backup')
ORDER BY name;


-- ------------------------------------------------------------
-- 6. THE BIG THREE: DESCRIBE / TRUNCATE / DROP
-- ------------------------------------------------------------
DESCRIBE sales;

DROP TABLE IF EXISTS sales_truncate_demo;
CREATE TABLE sales_truncate_demo AS sales;

SELECT count() AS before_truncate FROM sales_truncate_demo;
TRUNCATE TABLE sales_truncate_demo;
SELECT count() AS after_truncate FROM sales_truncate_demo;

SELECT name FROM system.tables
WHERE database = 'clickhouse_mastery' AND name = 'sales_truncate_demo';

DROP TABLE IF EXISTS sales_truncate_demo;

SELECT count() AS should_be_zero
FROM system.tables
WHERE database = 'clickhouse_mastery' AND name = 'sales_truncate_demo';


-- ------------------------------------------------------------
-- 7. PRACTICE: DESIGN mobile_events FROM REQUIREMENTS
-- ------------------------------------------------------------
-- Requirements:
--   - Most queries filter by event_date and user_id
--   - Need event_type, screen_name, duration_ms
--   - Monthly partitions
--   → ORDER BY (event_date, user_id); PARTITION BY toYYYYMM(event_date)

DROP TABLE IF EXISTS mobile_events;

CREATE TABLE mobile_events
(
    event_date   DateTime,
    user_id      UInt32,
    event_type   Enum8('view' = 1, 'click' = 2, 'purchase' = 3, 'error' = 4),
    screen_name  String,
    duration_ms  UInt32,
    is_paid      UInt8,
    platform     Enum8('ios' = 1, 'android' = 2, 'web' = 3)
)
ENGINE = MergeTree()
PARTITION BY toYYYYMM(event_date)
ORDER BY (event_date, user_id);

INSERT INTO mobile_events VALUES
    ('2026-03-01 09:00:00', 42, 'view',     'home',     1200, 0, 'ios'),
    ('2026-03-01 09:00:05', 42, 'click',    'product',   450, 0, 'ios'),
    ('2026-03-01 09:00:15', 42, 'purchase', 'checkout', 3800, 1, 'ios'),
    ('2026-03-01 09:01:00', 17, 'view',     'home',      900, 0, 'android'),
    ('2026-03-01 09:01:30', 17, 'error',    'checkout',  250, 0, 'android');

SELECT event_date, user_id, event_type, screen_name, duration_ms, platform
FROM mobile_events
ORDER BY event_date, user_id;

DESCRIBE mobile_events;


-- ------------------------------------------------------------
-- 8. SUMMARY: WHAT'S IN THE MODULE DATABASE?
-- ------------------------------------------------------------
SELECT
    name                               AS table_name,
    engine,
    formatReadableQuantity(total_rows) AS rows_approx,
    formatReadableSize(total_bytes)    AS size,
    sorting_key,
    partition_key
FROM system.tables
WHERE database = 'clickhouse_mastery'
ORDER BY name;


SELECT 'Create tables practice complete ✅' AS status, now() AS completed_at;
