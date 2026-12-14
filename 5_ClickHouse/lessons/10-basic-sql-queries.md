# Chapter 10 — Basic SQL Queries

> **Module 5: ClickHouse Fundamentals** · Chapter 10 of 14
> Part of the [Data Engineering Journey](../../README.md)
> 🎯 **Goal:** Query ClickHouse *the ClickHouse way* — column-aware, vectorized, and fast.

> 📋 **Assumes:** `SELECT`, `WHERE`, `GROUP BY`, `ORDER BY`, `LIMIT`, aggregate functions — from [`2_SQL_Speedrun`](../2_SQL_Speedrun/).
> **Teaches:** projection for columnar speed, alias reuse in expressions, vectorized computation, `ORDER BY`-key filtering, `LIMIT` vs `SAMPLE`, and inline result formatting.

---

## 🗺️ Your Game Plan for This Chapter

```mermaid
flowchart LR
    A["1. SELECT in ClickHouse:<br/>be specific"] --> B["2. Vectorized<br/>expressions + aliases"]
    B --> C["3. WHERE + the<br/>sorting key"]
    C --> D["4. Aggregations<br/>(ClickHouse style)"]
    D --> E["5. LIMIT vs SAMPLE"]
    E --> F["6. Inline FORMAT"]
```

---

## 1️⃣ SELECT in ClickHouse — Be Specific

> You already know `SELECT`. In ClickHouse, `SELECT` has one overriding rule: **be specific**.

> ⚠️ **If you only remember one thing from this chapter, let it be this.**
> In ClickHouse, **you have got to be specific**. This isn't a code-cleanliness nicety — it's the **absolute core principle for performance**.

### Why: Columnar Physical Reality

Remember Ch 3 — every column is stored in its own file. So the projection list in your `SELECT` **directly controls which files get opened**.

```mermaid
flowchart LR
    subgraph Star["❌ SELECT *"]
        S1["Opens EVERY column file"]
        S2["Brute-force attack"]
        S3["Reads data you'll throw away"]
    end

    subgraph Project["✅ Explicit columns"]
        P1["Opens ONLY the columns you need"]
        P2["Surgical"]
        P3["⚡ Orders of magnitude faster"]
    end

    Star -->|"vs"| Project
```

| Pattern | What happens on disk | Cost |
|---|---|---|
| `SELECT * FROM sales` | Opens **all 5 column files** | Reads everything |
| `SELECT amount FROM sales` | Opens **1 file** (`amount.bin`) | Reads only what you need |

> The best-practice projection is **surgical** — it only touches the files it absolutely needs, which makes it **orders of magnitude faster**.

---

## 2️⃣ Vectorized Expressions + Alias Reuse

### You Can Compute in the SELECT — the Fast Way

> You don't have to just select raw data. You can do **your calculations right there in the query** — ClickHouse is **literally built for this**.

Behind it: **vectorized execution** — the CPU assembly-line model from Ch 4.

```mermaid
flowchart LR
    A["CPU assembly line"] --> B["Grab big batches<br/>(vectors)"]
    B --> C["Process all at once"]
    C --> D["Incredible speed"]
```

### Alias Reuse — the ClickHouse-Specific Twist

In ClickHouse, you can **use an alias in the very next expression** — no subquery needed.

```sql
SELECT
    amount,
    amount * 0.18            AS tax_amount,
    amount + tax_amount      AS total_price      -- ← alias reused immediately
FROM sales
WHERE amount > 100;
```

```mermaid
flowchart LR
    A["amount"] -->|"× 0.18"| T["tax_amount<br/>(alias)"]
    T -->|"amount +"| P["total_price"]
    P --> Out["One pass, one query<br/>clean business logic"]
```

> ClickHouse lets us **immediately use that new `tax_amount` alias** in the very next calculation to get the total price — **all in one go**. It just makes writing complex business logic much cleaner.

---

## 3️⃣ WHERE + the Sorting Key

> You know `WHERE`. What's new is **how `WHERE` behaves** when it hits the `ORDER BY` key you chose in Ch 8.

### The Million-Dollar Takeaway

```mermaid
flowchart TB
    W["WHERE clause filters<br/>on a column in ORDER BY key"] --> SI["ClickHouse uses SPARSE INDEX<br/>(from Ch 9)"]
    SI --> Jump["Jumps directly to relevant granules"]
    Jump --> Skip["Skips huge irrelevant blocks"]
    Skip --> Fast["⚡ Blazing fast"]
```

> When your `WHERE` clause filters on a column that is **part of that sorting key**, ClickHouse doesn't have to read every row. It uses the **sparse index** to instantly jump over massive blocks of data it knows it doesn't need.

### The Fast Path

Suppose `order_date` is the **first column in your sorting key**:

```sql
SELECT count()
FROM sales
WHERE order_date >= '2026-03-01' AND order_date < '2026-03-02';
```

```mermaid
flowchart LR
    Q["Filter on order_date"] --> SI["Sparse index says:<br/>'March 1 is in Granule 42'"]
    SI --> Jump["Jump directly to Granule 42"]
    Jump --> Ignore["Ignore everything else on disk"]
    Ignore --> Result["⚡ Result in milliseconds"]
```

> ClickHouse looks at its index, figures out **exactly where the data blocks from March 1st are**, and **completely ignores everything else** on disk.

### The Trade-off

| Filter on... | Cost |
|---|---|
| Column **in** `ORDER BY` | Sparse index → skips granules → **fast** |
| Column **not in** `ORDER BY` | Full column scan (still columnar-fast, but no skipping) |

> Still way faster than a traditional row-based DB — but the index path is *dramatically* faster.

---

## 4️⃣ Aggregations (ClickHouse Style)

> You know `COUNT`, `SUM`, `AVG`. Here's **how they run** in ClickHouse.

### Why Aggregations Fly Here

> Because ClickHouse stores data in **columns**, it can just **stream these columns of numbers directly into the CPU** to do the math. It can chew through **millions, even billions of rows in the blink of an eye**.

```mermaid
flowchart LR
    Col["amount.bin<br/>(all values together)"] --> Stream["Stream column<br/>to CPU"]
    Stream --> Vec["Vectorized processing"]
    Vec --> Result["SUM / AVG / COUNT<br/>⚡ billions of rows, ms"]
```

### The `count()` Micro-Optimization

> You know `count(*)` and `count(column)`. In ClickHouse, the fastest form is **`count()` with nothing inside**.

```sql
-- ✅ Fastest
SELECT count() FROM sales;

-- ⚠️ Works, but slower
SELECT count(*) FROM sales;
SELECT count(order_date) FROM sales;
```

> ClickHouse is **incredibly optimized for the empty `count()`**. Seems like a tiny detail — but it can make a **huge difference in query speeds**.

### `any()` — the Quiet Performance Hero

> If you're grouping by something like a `user_id` and you just need **one of their associated values** (like an email address that's the same for all their rows), **`any()` is way faster than `min()` or `max()`** — it just grabs the **very first one it sees**, no comparisons needed.

```sql
SELECT
    customer_id,
    any(product_id) AS one_product   -- faster than min(product_id)
FROM sales
GROUP BY customer_id;
```

---

## 5️⃣ LIMIT vs SAMPLE — Totally Different Tools

> Both reduce the number of rows you get back — but they are **completely different tools** used for **completely different jobs**.

```mermaid
flowchart LR
    subgraph Limit["LIMIT"]
        L1["Runs the ENTIRE query"]
        L2["All work done"]
        L3["Then returns first N rows"]
        L4["✅ Accurate preview"]
    end

    subgraph Sample["SAMPLE"]
        S1["Only runs on a FRACTION<br/>of the data to begin with"]
        S2["⚡ Incredibly fast"]
        S3["✅ Rough back-of-napkin answer"]
    end
```

| | `LIMIT` | `SAMPLE` |
|---|---|---|
| Data scanned | **All** | **A fraction** |
| Accuracy | 100% accurate | Approximation |
| Speed | Normal | ⚡ Very fast |
| Use for | Previewing a **complete** answer | Trend analysis on **huge** datasets |

```sql
-- LIMIT: full query, then trim
SELECT order_date, amount FROM sales ORDER BY order_date LIMIT 10;

-- SAMPLE: only scans a fraction of data
SELECT count() FROM sales SAMPLE 0.1;   -- ≈ 10% of the data
```

> ⚠️ Use `LIMIT` when you want a **complete accurate answer**. Use `SAMPLE` when you need a **rough back-of-the-napkin answer** for trend analysis on **huge** datasets.

---

## 6️⃣ Inline FORMAT — Format Results in the Query

> You don't have to rely on your client tool to format your results. **Tell ClickHouse exactly what format you want** right in the query.

### For APIs: `FORMAT JSON`

```sql
SELECT order_date, amount FROM sales LIMIT 5 FORMAT JSON;
```

> Building an API? Just tack on `FORMAT JSON` and boom — you get a **perfect JSON object** back. No fuss.

### For CLI readability: `FORMAT Vertical`

```sql
SELECT * FROM sales LIMIT 2 FORMAT Vertical;
```

> In the CLI trying to read a table with **50 columns**? `FORMAT Vertical` pivots the whole thing so you can actually **read it without your head spinning**.

```mermaid
flowchart LR
    Q["Query"] --> F{"FORMAT ?"}
    F -->|JSON| API["API-ready response"]
    F -->|Vertical| CLI["CLI-readable<br/>(one column per line)"]
    F -->|CSV| Export["Export-ready"]
```

---

## 🧠 Key Takeaways

1. **Be specific** — `SELECT` only the columns you need; every column costs one file open.
2. **Compute inline** — ClickHouse's vectorized execution makes expressions in `SELECT` cheap.
3. **Alias reuse** — a named alias is available in the **very next expression** (no subquery).
4. **`WHERE` on the `ORDER BY` key** hits the sparse index → skips granules → **fastest path**.
5. **Aggregations fly** because columns stream straight to the CPU.
6. **`count()`** with **nothing inside** is the fastest count; **`any()`** beats `min`/`max` for one-value-per-group.
7. **`LIMIT` vs `SAMPLE`** — full query and trim vs scan-a-fraction. Pick by accuracy needed.
8. **`FORMAT JSON` / `FORMAT Vertical`** — format right in the query.

---

## 📝 Review Questions

1. Why is `SELECT *` especially expensive in ClickHouse (compared to a row store)?
2. Show an example of **alias reuse** in a `SELECT` expression.
3. What happens when a `WHERE` clause filters on a column **in** the `ORDER BY` key?
4. What happens when it filters on a column **not** in the `ORDER BY` key?
5. Why is `count()` faster than `count(*)` in ClickHouse?
6. When would you choose `any()` over `min()`?
7. Explain the difference between `LIMIT` and `SAMPLE` — data scanned, accuracy, and use case.
8. What does `FORMAT Vertical` solve?

---

## 🔧 Try It: `sql/05_basic_queries.sql`

> The runnable companion script — exercise column projection, alias reuse, `ORDER BY`-key filtering (with row-count comparison), `count()`, `any()`, `LIMIT` vs `SAMPLE`, and `FORMAT` variants against your `sales` table.

```bash
clickhouse-client --multiquery < sql/05_basic_queries.sql
```

---

## 🔮 What's Next

> In **Chapter 11**, we go deeper into **filtering and sorting** — including the ClickHouse-only **`PREWHERE`** optimization that can cut I/O dramatically.

```mermaid
flowchart LR
    C10["Chapter 10<br/>Basic SQL Queries ✅"] --> C11["Chapter 11<br/>Filtering & Sorting<br/>🔜 Next"]
```

---

[← Back to Module README](../README.md) · [Next → Chapter 11: Filtering & Sorting Data](./11-filtering-and-sorting-data.md)
