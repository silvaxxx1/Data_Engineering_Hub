
-- ============================================================
--  sql/03_data_types.sql
--  Companion to Chapter 7 — ClickHouse Data Types
--
--  Run with:
--    clickhouse-client --multiquery < sql/03_data_types.sql
--
--  Assumes: basic CREATE TABLE / INSERT / SELECT.
--  Focuses: ClickHouse type behavior, storage costs, Nullable trap.
-- ============================================================

USE clickhouse_mastery;


-- ------------------------------------------------------------
-- 1. INTEGER SIZING: THE 7-BYTE REVELATION
-- ------------------------------------------------------------
-- Compare storage: tight types (UInt8/Int16) vs fat defaults (Int64).

DROP TABLE IF EXISTS customers_tight;
DROP TABLE IF EXISTS customers_fat;

CREATE TABLE customers_tight
(
    id      UInt32,
    age     UInt8,
    score   Int16,
    visits  UInt32
)
ENGINE = MergeTree()
ORDER BY id;

CREATE TABLE customers_fat
(
    id      Int64,
    age     Int64,
    score   Int64,
    visits  Int64
)
ENGINE = MergeTree()
ORDER BY id;

INSERT INTO customers_tight
SELECT
    number                              AS id,
    (number % 90) + 10                  AS age,
    ((number * 7) % 1000) - 500         AS score,
    number * 3                          AS visits
FROM numbers(10000);

INSERT INTO customers_fat
SELECT
    number                              AS id,
    (number % 90) + 10                  AS age,
    ((number * 7) % 1000) - 500         AS score,
    number * 3                          AS visits
FROM numbers(10000);

-- COMPARE STORAGE: tight vs fat
SELECT
    table                                  AS table_name,
    formatReadableSize(sum(bytes_on_disk)) AS disk_size,
    sum(rows)                              AS total_rows,
    formatReadableSize(sum(bytes_on_disk) / sum(rows)) AS per_row
FROM system.parts
WHERE active
  AND table IN ('customers_tight', 'customers_fat')
  AND database = 'clickhouse_mastery'
GROUP BY table
ORDER BY disk_size;


-- ------------------------------------------------------------
-- 2. DECIMAL vs FLOAT FOR MONEY (DON'T DO FLOAT!)
-- ------------------------------------------------------------
SELECT
    toFloat64(0.1) + toFloat64(0.2)           AS float_sum,
    toDecimal64(0.1, 2) + toDecimal64(0.2, 2) AS decimal_sum;
-- float_sum   = 0.30000000000000004  ❌ WRONG for money
-- decimal_sum = 0.30                 ✅ EXACT


-- ------------------------------------------------------------
-- 3. TEXT: STRING vs FIXEDSTRING
-- ------------------------------------------------------------
DROP TABLE IF EXISTS text_demo;

CREATE TABLE text_demo
(
    id      UInt32,
    code    FixedString(3),
    comment String
)
ENGINE = MergeTree()
ORDER BY id;

INSERT INTO text_demo VALUES
    (1, 'USD', 'Purchase of a laptop'),
    (2, 'EUR', 'Subscription renewal'),
    (3, 'GBP', 'Refund');

SELECT id, code, comment, length(code) AS code_bytes FROM text_demo ORDER BY id;


-- ------------------------------------------------------------
-- 4. DATES: STORED AS NUMBERS
-- ------------------------------------------------------------
SELECT
    toDate('2026-03-01')                          AS as_date,
    toInt32(toDate('2026-03-01'))                 AS as_number,
    toDate('2026-03-01') + INTERVAL 7 DAY         AS plus_7_days,
    toDate('2026-03-01') - toDate('2026-02-01')   AS days_between;


-- ------------------------------------------------------------
-- 5. ARRAY: LISTS INSIDE A ROW (NO JOIN NEEDED)
-- ------------------------------------------------------------
DROP TABLE IF EXISTS blog_posts;

CREATE TABLE blog_posts
(
    post_id   UInt32,
    title     String,
    tags      Array(UInt32)
)
ENGINE = MergeTree()
ORDER BY post_id;

INSERT INTO blog_posts VALUES
    (1, 'Intro to ClickHouse',       [101, 202, 303]),
    (2, 'Columnar Storage Deep Dive',[101, 404]),
    (3, 'SQL Speedrun',              [202, 505, 606, 707]);

SELECT post_id, title, tags, length(tags) AS tag_count
FROM blog_posts
ORDER BY post_id;

-- Query INSIDE the array — no JOIN
SELECT post_id, title
FROM blog_posts
WHERE has(tags, 101)
ORDER BY post_id;


-- ------------------------------------------------------------
-- 6. MAP: SEMI-STRUCTURED EVENTS
-- ------------------------------------------------------------
DROP TABLE IF EXISTS events;

CREATE TABLE events
(
    event_id   UInt32,
    event_time DateTime,
    event_type String,
    props      Map(String, String)
)
ENGINE = MergeTree()
ORDER BY (event_type, event_time);

INSERT INTO events VALUES
    (1, '2026-03-01 10:00:00', 'page_view',  {'user_id': '42', 'page': '/home'}),
    (2, '2026-03-01 10:00:05', 'purchase',   {'item_id': '501', 'price': '25.00'}),
    (3, '2026-03-01 10:00:10', 'page_view',  {'user_id': '17', 'page': '/about'}),
    (4, '2026-03-01 10:00:15', 'signup',     {'user_id': '99', 'country': 'IN'});

SELECT
    event_id,
    event_type,
    props['user_id'] AS user_id,
    props['page']    AS page
FROM events
WHERE event_type = 'page_view'
ORDER BY event_id;


-- ------------------------------------------------------------
-- 7. ENUM: INTEGER SPEED, STRING READABILITY
-- ------------------------------------------------------------
DROP TABLE IF EXISTS orders_enum;

CREATE TABLE orders_enum
(
    order_id  UInt32,
    status    Enum8('pending' = 1, 'success' = 2, 'failed' = 3)
)
ENGINE = MergeTree()
ORDER BY order_id;

INSERT INTO orders_enum VALUES
    (1, 'pending'),
    (2, 'success'),
    (3, 'failed'),
    (4, 'success');

SELECT
    order_id,
    status,
    toInt8(status) AS status_int
FROM orders_enum
ORDER BY order_id;

SELECT count() AS success_count FROM orders_enum WHERE status = 'success';


-- ------------------------------------------------------------
-- 8. ⚠️ THE NULLABLE TRAP
-- ------------------------------------------------------------
DROP TABLE IF EXISTS nullable_demo;
DROP TABLE IF EXISTS default_demo;

CREATE TABLE nullable_demo
(
    id    UInt32,
    email Nullable(String),
    age   Nullable(UInt8)
)
ENGINE = MergeTree()
ORDER BY id;

CREATE TABLE default_demo
(
    id    UInt32,
    email String,
    age   UInt8
)
ENGINE = MergeTree()
ORDER BY id;

INSERT INTO nullable_demo
SELECT
    number,
    if(number % 3 = 0, NULL, concat('user', toString(number), '@example.com')),
    if(number % 5 = 0, NULL, toUInt8((number % 90) + 10))
FROM numbers(10000);

INSERT INTO default_demo
SELECT
    number,
    if(number % 3 = 0, '', concat('user', toString(number), '@example.com')),
    if(number % 5 = 0, 0, toUInt8((number % 90) + 10))
FROM numbers(10000);

-- COMPARE FILE COUNTS: Nullable creates extra files
SELECT
    table,
    count()                                AS file_count,
    formatReadableSize(sum(bytes_on_disk)) AS total_size
FROM system.parts
WHERE active
  AND table IN ('nullable_demo', 'default_demo')
  AND database = 'clickhouse_mastery'
GROUP BY table
ORDER BY table;


-- ------------------------------------------------------------
-- 9. COMPLETE EXAMPLE: sales_typed
-- ------------------------------------------------------------
DROP TABLE IF EXISTS sales_typed;

CREATE TABLE sales_typed
(
    order_id     UInt32,
    order_date   DateTime,
    customer_id  UInt32,
    product_id   UInt32,
    amount       Decimal(10, 2),
    status       Enum8('pending' = 1, 'success' = 2, 'failed' = 3),
    tags         Array(String),
    metadata     Map(String, String),
    ip           IPv4
)
ENGINE = MergeTree()
ORDER BY (order_date, customer_id);

INSERT INTO sales_typed VALUES
    (1, '2026-03-01 12:00:00', 1001, 501, 1200.00, 'success',
     ['electronics', 'laptop'], {'source': 'web'}, '192.168.1.1'),
    (2, '2026-03-01 12:05:00', 1002, 502, 25.00, 'success',
     ['accessories', 'mouse'], {'source': 'app'}, '10.0.0.42');

SELECT order_id, order_date, amount, status, tags, metadata, ip
FROM sales_typed
ORDER BY order_id;


-- ------------------------------------------------------------
-- 10. CLEANUP (optional)
-- ------------------------------------------------------------
-- DROP TABLE IF EXISTS customers_tight;
-- DROP TABLE IF EXISTS customers_fat;
-- DROP TABLE IF EXISTS text_demo;
-- DROP TABLE IF EXISTS blog_posts;
-- DROP TABLE IF EXISTS events;
-- DROP TABLE IF EXISTS orders_enum;
-- DROP TABLE IF EXISTS nullable_demo;
-- DROP TABLE IF EXISTS default_demo;
-- DROP TABLE IF EXISTS sales_typed;


SELECT 'Data types practice complete ✅' AS status, now() AS completed_at;
