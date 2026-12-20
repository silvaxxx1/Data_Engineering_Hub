# 📁 Phase 4 Continued — Chapter 11 + Filtering & Sorting SQL

Following the progressive pattern: **lesson → code**. This message delivers:
1. `lessons/11-filtering-and-sorting-data.md`
2. `sql/06_filter_sort.sql`

> 🧭 **Anti-redundancy reminder:** `WHERE`, `IN`, `LIKE`, `ORDER BY`, `LIMIT` basics are assumed. This chapter focuses on **ClickHouse-specific filtering & sorting performance**: data skipping, `multiSearchAny`, `PREWHERE`, and top-N.

---

# 📁 `lessons/11-filtering-and-sorting-data.md` — Final Polished Version

```markdown
# Chapter 11 — Filtering & Sorting Data

> **Module 5: ClickHouse Fundamentals** · Chapter 11 of 14
> Part of the [Data Engineering Journey](../../README.md)
> 🎯 **Goal:** Make filtering & sorting *the* performance lever — not an afterthought.

> 📋 **Assumes:** `WHERE`, `IN`, `LIKE`, `ORDER BY`, `LIMIT` basics from [`2_SQL_Speedrun`](../2_SQL_Speedrun/).
> **Teaches:** data skipping via the sorting key, `multiSearchAny`, `PREWHERE`, top-N with `ORDER BY ... LIMIT`, and the "filter on key columns" rule.

---

## 🗺️ Your Game Plan for This Chapter

```mermaid
flowchart LR
    A["1. Why filtering is<br/>THE performance lever"] --> B["2. WHERE + sorting key:<br/>data skipping"]
    B --> C["3. Advanced operators:<br/>IN, multiSearchAny"]
    C --> D["4. Sorting:<br/>storage vs results"]
    D --> E["5. Top-N with<br/>ORDER BY + LIMIT"]
    E --> F["6. PREWHERE:<br/>ClickHouse-only I/O saver"]
```

---

## 1️⃣ Why Filtering Is THE Performance Lever

> In a real production system, **how you filter and sort isn't a minor detail**. It's the **number one thing** that determines your query performance.

```mermaid
flowchart LR
    A["Good filter strategy"] --> B["10 ms query"]
    C["Bad filter strategy"] --> D["10 s query"]
```

> That's the difference between **10 milliseconds** and **10 seconds**. And with a database like ClickHouse built for speed, **your filtering strategy directly decides** whether your query feels instantaneous or painfully slow.

Why? Because it's tied to **how data is physically laid out on disk** (Ch 8 + Ch 9).

---

## 2️⃣ `WHERE` + the Sorting Key: Data Skipping

### The Core Concept

> The `WHERE` clause is your **go-to workhorse**. Its whole job is to tell ClickHouse **what data to completely ignore**. We call this **data skipping** — a core concept that makes high-performance analytics possible in columnar systems.

### The Library Analogy

```mermaid
flowchart LR
    subgraph Index["✅ Index seek"]
        I1["Use library catalog"]
        I2["Find exact shelf"]
        I3["Targeted, efficient"]
    end

    subgraph Scan["⚠️ Full column scan"]
        S1["Walk the entire aisle"]
        S2["Not as direct"]
        S3["Still fast in ClickHouse<br/>(columnar, one column only)"]
    end
```

### Two Paths in ClickHouse

```mermaid
flowchart TB
    Q["WHERE clause"] --> K{"Column in<br/>ORDER BY key?"}
    K -->|"Yes"| Fast["✅ INDEX SEEK<br/>Sparse index skips granules<br/>⚡ Blazing fast"]
    K -->|"No"| Scan["⚠️ FULL COLUMN SCAN<br/>Still columnar-fast<br/>(reads 1 column, not rows)"]
```

### Example: Filtering on `order_date` (key column)

```sql
SELECT count()
FROM sales
WHERE order_date >= '2026-03-01' AND order_date < '2026-03-02';
```

> ClickHouse uses its index to **jump straight to the data blocks for March 1st**, and it **skips reading pretty much everything else**.

### Example: Filtering on `customer_name` (non-key column)

> If `customer_name` is **not in your primary key**, ClickHouse has to do a **full scan of that `customer_name` column** to find all rows for Alice.

> It's not as fast as the index seek — **but it's still way, way faster than a traditional row-based DB** that would have to read whole rows off disk.

| | Traditional row DB | ClickHouse (non-key filter) | ClickHouse (key filter) |
|---|---|---|---|
| Data read | Whole rows | **One column** | **A few granules** |
| Speed | Slow | Fast | ⚡ Fastest |

---

## 3️⃣ Advanced Operators

> ClickHouse gives us **specialized operators** for more complex situations — and they're **seriously optimized**.

### `IN` — Fast Even With Big Lists

> The `IN` clause **stays fast even if you give it a list of thousands of values**.

```sql
SELECT count()
FROM sales
WHERE customer_id IN (1001, 1002, 1003, /* ... thousands more ... */ 9999);
```

### `multiSearchAny` — The Pro Move Over Chained `LIKE`

> **Big one:** `multiSearchAny` should be your go-to **instead of chaining a bunch of `LIKE` conditions with `OR`**. It gives you a **huge performance boost**.

```mermaid
flowchart LR
    subgraph Old["❌ Chained LIKE with OR"]
        O1["WHERE name LIKE '%a%'<br/>OR name LIKE '%b%'<br/>OR name LIKE '%c%'"]
        O2["Multiple passes, slow"]
    end

    subgraph New["✅ multiSearchAny"]
        N1["WHERE multiSearchAny(name,<br/>['a', 'b', 'c'])"]
        N2["Single optimized pass"]
    end

    Old -->|"replace with"| New
```

```sql
-- ❌ Slow
SELECT * FROM sales
WHERE status = 'success' OR status = 'failed' OR status = 'pending';

-- ✅ Faster (for string columns, works with arrays)
SELECT * FROM sales
WHERE multiSearchAny(toString(status), ['success', 'failed', 'pending']);
```

> You **can and you should** use these with confidence in your queries.

---

## 4️⃣ Sorting: Storage vs Results

> The `ORDER BY` clause has a **dual personality** — and it's critical to understand the difference.

```mermaid
flowchart LR
    subgraph Storage["ORDER BY in CREATE TABLE"]
        S1["Physical storage order"]
        S2["⚡ Dictates query SPEED"]
        S3["Makes sparse index work"]
    end

    subgraph Results["ORDER BY in SELECT"]
        R1["Arranges final results"]
        R2["📊 Presentation only"]
        R3["Does NOT change speed"]
    end

    Storage -->|"different purpose"| Results
```

| Where | Purpose | Affects |
|---|---|---|
| `CREATE TABLE ... ORDER BY` | Physical sort order | **Query speed** |
| `SELECT ... ORDER BY` | Presentation of results | Final output only |

> One is **all about performance**; the other is **all about presentation**. (This is a theme from Ch 8 — reinforced here.)

---

## 5️⃣ Top-N with `ORDER BY ... LIMIT`

### The Pro Tip

> When you combine `ORDER BY` with `LIMIT`, ClickHouse does something **really smart**: it uses the **top-N algorithm**.

```mermaid
flowchart LR
    subgraph Naive["❌ Naive"]
        N1["Sort billions of rows"]
        N2["Keep top N at the end"]
        N3["CPU + memory expensive"]
    end

    subgraph TopN["✅ Top-N algorithm"]
        T1["Walk the data"]
        T2["Keep only current top N in memory"]
        T3["Massive CPU/memory saving"]
    end
```

> Instead of sorting **billions of rows**, ClickHouse just **keeps track of the top N results in memory** as it goes. This **saves a massive amount of CPU and memory**.

```sql
-- Top 10 revenue days — only 10 values stay in memory
SELECT toDate(order_date) AS day, sum(amount) AS revenue
FROM sales
GROUP BY day
ORDER BY revenue DESC
LIMIT 10;
```

> 💡 **Rule:** always pair `ORDER BY` with `LIMIT` if you just need top or bottom results.

---

## 6️⃣ `PREWHERE` — The ClickHouse-Only I/O Saver

> One of ClickHouse's **most powerful, most unique features** for optimizing I/O — **the secret weapon**.

### What `PREWHERE` Does

> `PREWHERE` introduces a **two-stage filtering process**.

```mermaid
flowchart LR
    Q["Query"] --> P1["Stage 1:<br/>Read ONLY columns needed<br/>for PREWHERE condition<br/>Apply lightweight filter"]
    P1 --> P2["Stage 2:<br/>For SURVIVING rows only,<br/>read the other columns<br/>and apply the final WHERE"]
    P2 --> R["⚡ Dramatically less disk I/O"]
```

### Example

Suppose you want all customers in Mumbai, but you only care about their name/address/age **after** filtering by city.

```sql
SELECT customer_name, address, age
FROM customers
PREWHERE city = 'Mumbai'
WHERE age > 30;
```

```mermaid
sequenceDiagram
    participant Q as Query
    participant City as city column (small)
    participant Other as name / address / age

    Q->>City: Stage 1: scan city only
    City-->>Q: Rows for Mumbai (much smaller set)
    Q->>Other: Stage 2: read other columns
    Note over Other: ONLY for surviving rows
    Other-->>Q: Final result
    Note over Q: ⚡ Huge I/O reduction
```

> ClickHouse will **first scan only the `city` column** — which might be really small and easy to read. It finds all rows for Mumbai. **Then, just for that much smaller set of rows**, it reads `customer_name`, `address`, and `age` to apply the final condition. **Dramatically cuts down the amount of data it has to read from disk.**

### When to Use `PREWHERE`

| Use `PREWHERE` when... |
|---|
| You have a **very selective filter** on a **lightweight column** |
| The filter will **throw away most rows** |
| You're reading **multiple heavy columns** after filtering |

> 💡 Modern ClickHouse can often auto-move filters to `PREWHERE`, but knowing it explicitly lets you **control** the optimization.

---

## 🧠 Key Takeaways

1. **Filtering is THE performance lever** — 10ms vs 10s depends on it.
2. **Filter on `ORDER BY` key columns** → sparse index → **data skipping**.
3. **Non-key column filters** do a column scan (still fast, but no skipping).
4. **`IN`** stays fast even with thousands of values.
5. **`multiSearchAny`** beats chained `LIKE ... OR LIKE ...`.
6. **`ORDER BY` has two roles** — storage order (speed) vs results order (presentation).
7. **`ORDER BY ... LIMIT`** = top-N in memory → saves CPU + memory.
8. **`PREWHERE`** = two-stage filtering → huge I/O savings on selective filters.

---

## 📝 Review Questions

1. Why is filtering the **number one performance lever** in ClickHouse?
2. What happens when your `WHERE` filters on a column **in** the `ORDER BY` key?
3. What happens when it filters on a column **not** in the `ORDER BY` key?
4. Why is `multiSearchAny` better than chained `LIKE` with `OR`?
5. Explain the **dual personality** of `ORDER BY`.
6. How does `ORDER BY ... LIMIT` avoid sorting billions of rows?
7. Describe `PREWHERE`'s **two-stage process** and when to use it.
8. What is the trade-off of putting a low-cardinality column first in `ORDER BY`?

---

## 🔧 Try It: `sql/06_filter_sort.sql`

> The runnable companion script — practice `IN` with big lists, `multiSearchAny` vs chained `LIKE`, `ORDER BY ... LIMIT` top-N, `PREWHERE` with row-count comparisons, and inspecting the actual I/O savings via `system.query_log`.

```bash
clickhouse-client --multiquery < sql/06_filter_sort.sql
```

---

## 🔮 What's Next

> In **Chapter 12**, we dive into **aggregation basics** — the bread and butter of ClickHouse — including `uniq`, `argMax`, the `-If` suffix, and memory management during huge aggregations.

```mermaid
flowchart LR
    C11["Chapter 11<br/>Filtering & Sorting ✅"] --> C12["Chapter 12<br/>Aggregation Basics<br/>🔜 Next"]
```

---

[← Back to Module README](../README.md) · [Next → Chapter 12: Aggregation Basics](./12-aggregation-basics.md)
```

---

# 📁 `sql/06_filter_sort.sql` — Filtering & Sorting Practice

```sql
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


-- ------------------------------------------------------------
-- 6. PREWHERE: TWO-STAGE FILTERING
-- ------------------------------------------------------------
-- Create a bigger table to see the I/O difference.

DROP TABLE IF EXISTS customers_big;

CREATE TABLE customers_big
(
    id            UInt32,
    city          LowCardinality(String),
    name          String,
    address       String,
    age           UInt8
)
ENGINE = MergeTree()
ORDER BY id;

INSERT INTO customers_big
SELECT
    number                              AS id,
    ['Mumbai', 'Delhi', 'Bangalore', 'Chennai', 'Kolkata'][(number % 5) + 1] AS city,
    concat('Customer ', toString(number))  AS name,
    concat('Address line ', toString(number), ', Some Street, Long City Name') AS address,
    toUInt8((number % 60) + 18)         AS age
FROM numbers(100000);

-- 6a. WHERE only — ClickHouse reads ALL columns it needs
--     for the final filter after checking city.
SELECT count() AS where_only
FROM customers_big
WHERE city = 'Mumbai' AND age > 30;

-- 6b. PREWHERE — first filter on the lightweight city column,
--     then read the other columns only for surviving rows.
SELECT count() AS prewhere_demo
FROM customers_big
PREWHERE city = 'Mumbai'
WHERE age > 30;

-- 6c. Compare read_rows / read_bytes in the query log
SELECT
    substring(query, 1, 120)          AS query_preview,
    formatReadableQuantity(read_rows) AS rows_read,
    formatReadableSize(read_bytes)    AS bytes_read,
    query_duration_ms
FROM system.query_log
WHERE type = 'QueryFinish'
  AND query LIKE '%customers_big%'
ORDER BY event_time DESC
LIMIT 10;


-- ------------------------------------------------------------
-- 7. COMBINING IT ALL: REAL ANALYTICS
-- ------------------------------------------------------------
-- "Which customers from Mumbai with age > 30 placed
--  successful orders in March 2026, and how much did they spend?"

SELECT
    c.id               AS customer_id,
    c.name             AS customer_name,
    c.city,
    c.age,
    count()            AS order_count,
    sum(s.amount)      AS total_spent
FROM customers_big AS c
INNER JOIN sales AS s ON c.id = s.customer_id
PREWHERE c.city = 'Mumbai'
WHERE c.age > 30
  AND s.status = 'success'
  AND s.order_date >= '2026-03-01'
  AND s.order_date < '2026-04-01'
GROUP BY c.id, c.name, c.city, c.age
ORDER BY total_spent DESC
LIMIT 10;


-- ------------------------------------------------------------
-- 8. QUERY LOG: SEE THE REAL COST
-- ------------------------------------------------------------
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
LIMIT 20;


-- ------------------------------------------------------------
-- 9. OPTIONAL CLEANUP
-- ------------------------------------------------------------
-- DROP TABLE IF EXISTS text_search_demo;
-- DROP TABLE IF EXISTS customers_big;


SELECT 'Filter & sort practice complete ✅' AS status, now() AS completed_at;
```

---

# 📁 Updated Repo Layout

```
5_ClickHouse/
├── README.md
├── lessons/
│   ├── 01-introduction-to-clickhouse.md        ✅
│   ├── 02-oltp-vs-olap.md                      ✅
│   ├── 03-columnar-databases-explained.md      ✅
│   ├── 04-clickhouse-architecture-overview.md  ✅
│   ├── 05-installing-clickhouse.md             ✅
│   ├── 06-server-and-client-tools.md           ✅
│   ├── 07-clickhouse-data-types.md             ✅
│   ├── 08-creating-databases-and-tables.md     ✅
│   ├── 09-column-storage-fundamentals.md       ✅
│   ├── 10-basic-sql-queries.md                 ✅
│   ├── 11-filtering-and-sorting-data.md        ✅  ← new
│   └── 12..14-*.md                             🔜
├── sql/
│   ├── 01_setup.sql                            ✅
│   ├── 02_client_tools.sql                     ✅
│   ├── 03_data_types.sql                       ✅
│   ├── 04_create_tables.sql                    ✅
│   ├── 05_basic_queries.sql                    ✅
│   └── 06_filter_sort.sql                      ✅  ← new
└── data/
    └── sales_sample.csv                        ✅
```

---

# ✅ Progress Update

```mermaid
flowchart LR
    subgraph P1["✅ Phase 1: Concepts"]
        C1["Ch 1 ✅"]
        C2["Ch 2 ✅"]
        C3["Ch 3 ✅"]
        C4["Ch 4 ✅"]
    end
    subgraph P2["✅ Phase 2: Setup"]
        C5["Ch 5 ✅"]
        C6["Ch 6 ✅"]
        SQL1["sql/01 ✅"]
        SQL2["sql/02 ✅"]
    end
    subgraph P3["✅ Phase 3: Types & Tables"]
        C7["Ch 7 ✅"]
        C8["Ch 8 ✅"]
        C9["Ch 9 ✅"]
        SQL3["sql/03 ✅"]
        SQL4["sql/04 ✅"]
    end
    subgraph P4["🟢 Phase 4: Querying"]
        C10["Ch 10 ✅"]
        C11["Ch 11 ✅"]
        SQL5["sql/05 ✅"]
        SQL6["sql/06 ✅"]
        C12["Ch 12 🔜"]
    end

    P1 --> P2 --> P3 --> P4
```

| Deliverable | Status |
|---|---|
| Ch 1–11 lessons | ✅ Done |
| `sql/01`–`sql/06` | ✅ Done |
| `data/sales_sample.csv` | ✅ Done |
| **Ch 12 + `sql/07_aggregations.sql`** | 🔜 **Next** |
| Ch 13–14 | 🔜 |

---

# 🎯 What You Just Got

1. **Chapter 11 lesson** — polished, with 6 ClickHouse-specific sections, 10 Mermaid diagrams, 3 tables, 8 review questions
2. **`sql/06_filter_sort.sql`** — 9 sections:
   - Key vs non-key filter **row-count comparison** via `system.query_log`
   - `IN` with a 1000-value synthetic list
   - **`multiSearchAny` vs chained LIKE** — 100k rows, compares read_rows/duration
   - `ORDER BY` dual personality (storage vs presentation)
   - **Top-N** demos
   - **`PREWHERE` demo** on 100k customers — real I/O comparison
   - Combined analytics query (JOIN + PREWHERE + WHERE + GROUP BY)
   - Query log inspection

> 🟢 **Phase 4 is 2/5 done.** Next up: **Ch 12 — Aggregation Basics** — the bread and butter of ClickHouse (`uniq`, `argMax`, `-If` suffix, memory limits with `max_bytes_before_external_group_by`).
---

## 📄 `sql/18_phase2_exercises.sql`

```sql
-- ============================================================
-- 18 — Phase 2 Exercises (Lessons 15–20)
-- Database: bookstore_db
-- Prereq: 10_phase1_setup.sql has been run
-- Instructions: Write each query yourself before looking at
-- the solutions in 21_Phase2_Exercises.md
-- ============================================================

-- ── WARM-UP ────────────────────────────────────────────────

-- Exercise 1 — Author name formatting
-- Show every author's full name as "LASTNAME, Firstname" —
-- last name in uppercase, first name in title case.
-- Sort by last name.

-- Exercise 2 — Books published before 1960
-- List all books published before 1960.
-- Show title, published_year, price.
-- Sort by published_year, then title.

-- Exercise 3 — Average price per decade
-- For each decade (e.g. '1940s'), show:
--   decade, num_books, avg_price (rounded to 2 decimals).
-- Sort by decade ascending.

-- Exercise 4 — Books above average price
-- List all books priced above the overall average.
-- Show title, genre, price. Sort by price descending.

-- Exercise 5 — Books by USA authors
-- List all books written by authors from 'USA'.
-- Show title and author last name. Sort by title.

-- ── CORE ───────────────────────────────────────────────────

-- Exercise 6 — Top 3 most expensive books per genre
-- For each genre, show the 3 most expensive books.
-- Include genre, title, price, and rn (1, 2, 3).
-- Sort by genre, then rn.

-- Exercise 7 — Orders with previous-order delta
-- For each order, show customer_id, order_id, order_date,
-- total_amount, and the previous order's amount for that customer.
-- Sort by customer, then date.

-- Exercise 8 — Genres above global average
-- For each genre, show genre, num_books, avg_price
-- (rounded to 2 decimals).
-- Only include genres whose average price is above the
-- global average price of all books.
-- Sort by average price descending.

-- Exercise 9 — Customers who never ordered
-- List customers who have never placed an order.
-- Show customer_id, first_name, last_name.
-- Sort by customer_id.

-- Exercise 10 — Books reviewed by USA customers
-- List books reviewed by at least one customer from 'USA'.
-- Show title and number of USA reviews.
-- Sort by title.

-- Exercise 11 — Sci-Fi or Dystopian titles
-- Combine Sci-Fi and Dystopian books into one result
-- with a category column ('Sci-Fi' or 'Dystopian')
-- and a title column.
-- Sort by category, then title.

-- Exercise 12 — Authors with 2+ books
-- List authors who have published 2 or more books.
-- Show author_id, first_name, last_name, num_books.
-- Sort by num_books descending.

-- ── CHALLENGE ──────────────────────────────────────────────

-- Exercise 13 — Customer lifetime value ranking
-- For each customer, show:
--   customer_id, full_name, loyalty_tier, num_orders,
--   total_spent, spend_rank (1 = highest spender).
-- Only include customers with at least one order.
-- Sort by spend_rank.

-- Exercise 14 — Best-selling book per genre
-- For each genre, show the single best-selling book
-- (highest total revenue from order_items).
-- Show genre, title, total_revenue (rounded to 2 decimals).
-- Sort by genre.

-- Exercise 15 — Month-over-month revenue growth
-- For each month in 2024 where orders exist, show:
--   month (YYYY-MM), revenue, prev_revenue, mom_growth.
-- Sort by month ascending.

-- ── BOSS ───────────────────────────────────────────────────

-- Exercise 16 — Customer 360 report
-- Build a complete customer report — one row per customer with:
--   customer_id, full_name, country, loyalty_tier,
--   num_orders (0 if none), total_spent (0 if none),
--   avg_order_value (NULL if none), last_order_date (NULL if none),
--   spend_rank (RANK by total spent),
--   activity_status ('active' or 'never ordered').
-- Include ALL customers. Sort by spend_rank, then customer_id.

-- ── END OF EXERCISES ───────────────────────────────────────
