# Chapter 12 — Aggregation Basics

> **Module 5: ClickHouse Fundamentals** · Chapter 12 of 14
> Part of the [Data Engineering Journey](../../README.md)
> 🎯 **Goal:** Master the *reason ClickHouse exists* — aggregations at scale.

> 📋 **Assumes:** `GROUP BY`, `SUM/AVG/COUNT/MIN/MAX` from [`2_SQL_Speedrun`](../2_SQL_Speedrun/).
> **Teaches:** `count()` micro-optimization, `uniq` vs `uniqExact`, `argMax`, `-If` conditional suffixes, and **memory safety** with `max_bytes_before_external_group_by`.

---

## 🗺️ Your Game Plan for This Chapter

```mermaid
flowchart LR
    A["1. Why aggregations =<br/>the whole point"] --> B["2. Standard<br/>functions"]
    B --> C["3. GROUP BY<br/>(recap + angle)"]
    C --> D["4. ClickHouse<br/>superpowers"]
    D --> E["5. Memory<br/>management ⚠️"]
```

---

## 1️⃣ Why Aggregations = The Whole Point

> You could say **aggregations are the whole point of ClickHouse**. They are truly **the bread and butter of its analytical power**.

### The Scale We're Talking About

```mermaid
flowchart LR
    A["Not thousands of rows"] --> B["Not millions"]
    B --> C["BILLIONS of records per second"]
    C --> D["⚡ Real-time analytics<br/>on huge datasets"]
```

> ClickHouse is built from the ground up to **process billions of records per second**. This is what enables **real-time analytics** on datasets that would simply **crush traditional databases**.

---

## 2️⃣ Standard Aggregates (the ClickHouse Angle)

### `count()` — The Micro-Optimization

> `count()` does exactly what you think. **But how you use it matters a lot.**

```mermaid
flowchart LR
    subgraph Best["✅ Fastest"]
        A["count()"]
        A1["ClickHouse is incredibly<br/>optimized for empty count"]
    end

    subgraph OK["⚠️ Works, but slower"]
        B["count(*)"]
        C["count(column)"]
    end
```

```sql
-- ✅ Best performance
SELECT count() FROM sales;

-- ⚠️ Works — but slower
SELECT count(*) FROM sales;
```

> This seems like a tiny detail, but trust me — it can make a **huge difference** in your query speeds.

### `any()` — The Quiet Performance Hero

> If you're grouping by something like a `user_id` and you just need **one of their associated values** (like an email address that's the same for all their rows), **`any(email)` is way faster than `min()` or `max()`** — it just grabs the **very first one it sees**, no comparisons needed.

```sql
SELECT
    customer_id,
    any(product_id) AS a_product   -- no min/max comparison
FROM sales
GROUP BY customer_id;
```

---

## 3️⃣ `GROUP BY` — The Laundry Analogy

> Think of `GROUP BY` like **sorting laundry**. You take your big pile of data and sort it into **different baskets** based on, say, product category. Then you run your aggregations **on each individual basket**.

```mermaid
flowchart LR
    Big["Big pile of data"] --> B1["Basket: Electronics"]
    Big --> B2["Basket: Accessories"]
    Big --> B3["Basket: Furniture"]
    B1 --> A1["COUNT / SUM"]
    B2 --> A2["COUNT / SUM"]
    B3 --> A3["COUNT / SUM"]
```

```sql
SELECT
    status,
    count()      AS order_count,
    sum(amount)  AS total_revenue
FROM sales
GROUP BY status;
```

> The result: a beautifully simple summary of sales broken down by status.

---

## 4️⃣ ClickHouse Superpowers

> This is where ClickHouse **leaves traditional SQL databases in the dust**.

### `uniq` vs `uniqExact` — the Speed vs Accuracy Trade-off

> Need to **count unique users**? ClickHouse gives you **two options** — and this is a **classic trade-off**.

```mermaid
flowchart LR
    subgraph U["uniq()"]
        U1["⚡ Blazing fast"]
        U2["Tiny memory"]
        U3["Approximation — very close"]
        U4["✅ Real-time dashboards"]
    end

    subgraph UE["uniqExact()"]
        UE1["🐢 Slower"]
        UE2["High memory"]
        UE3["100% exact number"]
        UE4["✅ Exact billing/reports"]
    end
```

| Function | Speed | Memory | Accuracy | Use for |
|---|---|---|---|---|
| **`uniq()`** | ⚡ Fast | Low | ~Close | Real-time dashboards |
| **`uniqExact()`** | 🐢 Slow | High | 100% | Exact reporting |

> For **most production cases**, like tracking daily users, `uniq` is **absolutely the way to go**.

```sql
SELECT
    toDate(order_date) AS day,
    uniq(customer_id)  AS approx_customers,     -- fast
    uniqExact(customer_id) AS exact_customers   -- precise
FROM sales
GROUP BY day
ORDER BY day;
```

### `argMax` — The Beautiful Replacement for Subqueries

> **Common business question:** *"Which user made our single biggest purchase?"*
>
> In standard SQL: subqueries or window functions — complicated and slow.
> In ClickHouse: **one function**.

```mermaid
flowchart TB
    Q["Which user made<br/>the biggest purchase?"] --> A["argMax(user_id, amount)"]
    A --> R["Returns: the user_id<br/>that corresponds to<br/>MAX(amount)"]
```

```sql
SELECT argMax(customer_id, amount) AS biggest_buyer
FROM sales;
```

> You just tell it **two things**: the thing you want to find (`customer_id`), and the thing you want to maximize (`amount`). **Boom.** It finds the max amount and returns the corresponding `customer_id`. **So simple. So powerful.**

### `-If` Suffixes — Conditional Aggregates

> You can **tack `-If` onto pretty much any aggregate function** to make it conditional. This **cleans up your queries** like you wouldn't believe and makes them **run faster** by avoiding complex `CASE` statements.

```mermaid
flowchart LR
    subgraph Old["❌ CASE statements"]
        C1["SUM(CASE WHEN<br/>status = 'success'<br/>THEN amount END)"]
        C2["Verbose, slower"]
    end

    subgraph New["✅ -If suffixes"]
        N1["sumIf(amount,<br/>status = 'success')"]
        N2["Clean, faster"]
    end

    Old -->|"replace with"| New
```

```sql
-- ❌ Verbose
SELECT SUM(CASE WHEN status = 'success' THEN amount END) FROM sales;

-- ✅ Clean + fast
SELECT sumIf(amount, status = 'success') FROM sales;
```

**The big win — multiple metrics in one pass:**

```sql
SELECT
    sum(amount)                              AS total_revenue,
    sumIf(amount, status = 'success')        AS successful_revenue,
    sumIf(amount, status = 'failed')         AS failed_revenue,
    countIf(status = 'pending')              AS pending_orders,
    avgIf(amount, customer_id >= 1003)       AS avg_high_id_order
FROM sales;
```

> This lets you calculate **multiple metrics in a single pass** over the data. **Way more efficient** than filtering with a `WHERE` clause for each metric.

### The `-If` Suffix Family (Quick Reference)

| Function | What it does |
|---|---|
| `sumIf(x, cond)` | Sum where cond is true |
| `countIf(cond)` | Count where cond is true |
| `avgIf(x, cond)` | Average where cond is true |
| `minIf(x, cond)` | Minimum where cond is true |
| `maxIf(x, cond)` | Maximum where cond is true |

---

## 5️⃣ ⚠️ Memory Management During Huge Aggregations

> **Critical for production:** when you do a `GROUP BY`, ClickHouse builds a **giant table in RAM** to keep track of results for each unique key.

### The Problem

```mermaid
flowchart TB
    GB["GROUP BY user_id<br/>500M unique users"] --> RAM["In-memory hash table<br/>grows to fill RAM"]
    RAM --> Crash["💥 Server runs out of RAM<br/>Query crashes"]
```

> What happens if you group by something with **super-high cardinality**, like a `user_id` in a table with **500 million unique users**? That in-memory table can get so big it **eats up all your server's RAM** — and then **your query just crashes**.

### The Solution: `max_bytes_before_external_group_by`

> Your safety net — a setting that tells ClickHouse: *"If this aggregation starts using more than X GB of RAM, start writing temporary data to disk."*

```mermaid
flowchart LR
    A["GROUP BY high-cardinality"] --> B{"Memory ><br/>max_bytes_before_external_group_by?"}
    B -->|"No"| RAM["✅ Stay in RAM"]
    B -->|"Yes"| Disk["⚠️ Spill temp data<br/>to disk"]
    Disk --> Finish["Query finishes<br/>slower, but ✅"]
```

```sql
-- Set the threshold for this query
SELECT
    customer_id,
    sum(amount) AS total
FROM sales
GROUP BY customer_id
SETTINGS max_bytes_before_external_group_by = 10000000000;  -- 10 GB
```

> 💡 This **will slow the query down** because disk is slower than RAM. **But** — and this is the important part — **your query will finish. It won't crash.**
>
> In production, **finishing is what matters most**.

### The Trade-off

| Behavior | Without setting | With setting |
|---|---|---|
| Spills to disk? | Never | At threshold |
| Query outcome | May crash on OOM | ✅ Always finishes |
| Speed | Fast if fits in RAM | Slower, but reliable |

---

## 🧠 Key Takeaways

1. **Aggregations are the whole point** of ClickHouse — built for **billions of records/second**.
2. **`count()`** with nothing inside is the fastest count.
3. **`any()`** beats `min()`/`max()` when you just need one value per group.
4. **`uniq()`** = fast approximate; **`uniqExact()`** = slow & exact — pick by need.
5. **`argMax(value, maximize_by)`** replaces subqueries for "which X had the biggest Y".
6. **`-If` suffixes** (`sumIf`, `countIf`, `avgIf`, …) — clean + fast conditional aggregates in **one pass**.
7. **`max_bytes_before_external_group_by`** = memory safety net for high-cardinality `GROUP BY`. Slower, but **finishes instead of crashing**.

---

## 📝 Review Questions

1. Why is aggregation the "whole point" of ClickHouse?
2. Why is `count()` faster than `count(*)` in ClickHouse?
3. When should you use `any()` instead of `min()` or `max()`?
4. Compare `uniq()` and `uniqExact()` — speed, memory, accuracy, use case.
5. How does `argMax()` solve "which user made the biggest purchase" in one function?
6. What does the `-If` suffix let you do, and why is it better than `CASE`?
7. What problem does `max_bytes_before_external_group_by` solve, and what's the trade-off?
8. When would you set `max_bytes_before_external_group_by` in production?

---

## 🔧 Try It: `sql/07_aggregations.sql`

> The runnable companion script — exercise `count()` vs `count(*)`, `any()` vs `min()`, `uniq` vs `uniqExact`, `argMax`, `-If` suffixes, high-cardinality `GROUP BY`, and `max_bytes_before_external_group_by` with row/memory comparisons.

```bash
clickhouse-client --multiquery < sql/07_aggregations.sql
```

---

## 🔮 What's Next

> In **Chapter 13**, we peel back the curtain on **query execution** — how ClickHouse runs a query in 4 stages, how vectorization + parallelism actually work, and how to read `EXPLAIN` / `EXPLAIN PIPELINE`.

```mermaid
flowchart LR
    C12["Chapter 12<br/>Aggregation Basics ✅"] --> C13["Chapter 13<br/>Query Execution Basics<br/>🔜 Next"]
```

---

[← Back to Module README](../README.md) · [Next → Chapter 13: Query Execution Basics](./13-query-execution-basics.md)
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
