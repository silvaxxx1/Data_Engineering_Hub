# Lesson 20 — Window Functions

**Final Phase 2 lesson.** Delivering both files now. Same style contract.

---

## 📄 `phase2_query_power/20_Window_Functions.md`

```markdown
# 20. Window Functions

> **Prerequisite:** `phase2_query_power/19_CTEs.md` — you can name intermediate results and chain steps.
> This lesson is the last of Phase 2: SQL that thinks row-by-row but returns one row per input.

---

## 🎯 What Is a Window Function?

A **window function** computes a value **across a set of rows related to the
current row** — without collapsing them into a single output.

```sql
SELECT
    title,
    genre,
    price,
    RANK() OVER (PARTITION BY genre ORDER BY price DESC) AS price_rank
FROM bookstore.books;
```

**What it does:** for each book, adds a `price_rank` — where it stands **within
its genre** by price. Every input row comes back **with** the computed column.

**Contrast with `GROUP BY`:** `GROUP BY genre` would give you **one row per
genre**. `OVER (PARTITION BY genre)` gives you **every book** with its
group-level context attached.

**Think of it as:** *"compute this aggregate, but don't collapse the rows —
attach it to each row as a column."*

---

## 📖 The Core Syntax

```sql
function_name(...) OVER (
    [PARTITION BY column, ...]
    [ORDER BY column [ASC|DESC], ...]
    [frame_clause]
)
```

| Piece | Meaning |
|:---|:---|
| **`OVER`** | Marks this as a window function |
| **`PARTITION BY`** | Split rows into groups (like `GROUP BY`, but keeps rows) |
| **`ORDER BY`** | Order rows within each partition |
| **Frame** | Which rows the function sees (default: all of partition) |

**Every window function call has `OVER`.** No `OVER` → it's a regular aggregate
(and collapses rows like `GROUP BY`).

---

## 1. Ranking Functions — `ROW_NUMBER`, `RANK`, `DENSE_RANK`

These three assign a **position** to each row within its partition.

### `ROW_NUMBER` — always unique

```sql
SELECT
    title,
    genre,
    price,
    ROW_NUMBER() OVER (PARTITION BY genre ORDER BY price DESC) AS rn
FROM bookstore.books
ORDER BY genre, rn;
```

**What it does:** 1, 2, 3, … within each genre — **always consecutive**, even
for tied prices. Ties get broken arbitrarily (Postgres picks an order).

### `RANK` — ties get the same rank, then a gap

```sql
SELECT
    title,
    genre,
    price,
    RANK() OVER (PARTITION BY genre ORDER BY price DESC) AS rnk
FROM bookstore.books
ORDER BY genre, rnk;
```

**What it does:** if two books tie for rank 2, **both** get `2`, and the next
one gets `4` (a gap — rank 3 is skipped).

### `DENSE_RANK` — ties get the same rank, no gap

```sql
SELECT
    title,
    genre,
    price,
    DENSE_RANK() OVER (PARTITION BY genre ORDER BY price DESC) AS dense_rnk
FROM bookstore.books
ORDER BY genre, dense_rnk;
```

**What it does:** tied rows share a rank; the next rank is `rank + 1` — **no gaps**.

### The differences, side by side

| Prices sorted DESC | `ROW_NUMBER` | `RANK` | `DENSE_RANK` |
|:---|:---:|:---:|:---:|
| 22.50 | 1 | 1 | 1 |
| 21.99 | 2 | 2 | 2 |
| 21.99 | 3 | 2 | 2 |
| 19.50 | 4 | 4 | 3 |

- **`ROW_NUMBER`** — every row gets a distinct number
- **`RANK`** — ties share a number, then skips
- **`DENSE_RANK`** — ties share a number, no skip

**Rule of thumb:** `ROW_NUMBER` for "top N rows, no ties ambiguity." `RANK` for
"what position is this row in." `DENSE_RANK` for "how many distinct values are
above me."

---

## 2. `OVER` With vs Without `PARTITION BY`

### No `PARTITION BY` → whole table is one window

```sql
SELECT
    title,
    price,
    RANK() OVER (ORDER BY price DESC) AS global_rank
FROM bookstore.books
ORDER BY global_rank;
```

**What it does:** ranks books across the **entire** table — one global ranking.

### With `PARTITION BY` → one ranking per group

```sql
SELECT
    title,
    genre,
    price,
    RANK() OVER (PARTITION BY genre ORDER BY price DESC) AS genre_rank
FROM bookstore.books
ORDER BY genre, genre_rank;
```

**What it does:** ranks books **within each genre** — the rank resets for each genre.

### Both at once

```sql
SELECT
    title,
    genre,
    price,
    RANK() OVER (ORDER BY price DESC)                        AS global_rank,
    RANK() OVER (PARTITION BY genre ORDER BY price DESC)     AS genre_rank
FROM bookstore.books
ORDER BY genre, genre_rank;
```

**Two window functions in one `SELECT`** — each with its own `OVER` clause.

---

## 3. `LAG` / `LEAD` — Look Backward and Forward

`LAG` gives you the value **from a previous row**. `LEAD` gives you the value
from a **later** row.

```sql
SELECT
    order_date::DATE AS order_date,
    total_amount,
    LAG(total_amount)  OVER (ORDER BY order_date) AS previous_order,
    LEAD(total_amount) OVER (ORDER BY order_date) AS next_order
FROM bookstore.orders
ORDER BY order_date
LIMIT 10;
```

**What it does:** for each order, shows the **previous** order's amount and the
**next** order's amount. First row has `previous_order = NULL`; last row has
`next_order = NULL`.

### With offset — look 2 rows back

```sql
LAG(total_amount, 2) OVER (ORDER BY order_date)
```

**Two rows back.**

### With a default — avoid NULL at the edges

```sql
LAG(total_amount, 1, 0) OVER (ORDER BY order_date)
```

**`LAG(col, offset, default)`** — `default` is returned when there's no previous
row. Here `0` instead of `NULL` for the first row.

### With `PARTITION BY` — reset per group

```sql
SELECT
    customer_id,
    order_date::DATE AS order_date,
    total_amount,
    LAG(total_amount) OVER (PARTITION BY customer_id ORDER BY order_date) AS prev_order_amt
FROM bookstore.orders
ORDER BY customer_id, order_date
LIMIT 15;
```

**What it does:** shows each customer's **own** previous order amount — resets at
the first order for each customer.

### Practical use — compute deltas / growth

```sql
SELECT
    order_date::DATE AS order_date,
    total_amount,
    total_amount - LAG(total_amount) OVER (ORDER BY order_date) AS diff_from_previous
FROM bookstore.orders
ORDER BY order_date
LIMIT 10;
```

**What it does:** difference between this order and the previous one. **Classic
growth / change-over-time pattern.**

---

## 4. `FIRST_VALUE` / `LAST_VALUE` — The Boundary Values

Get the value from the **first** or **last** row **of the window**.

```sql
SELECT
    genre,
    title,
    price,
    FIRST_VALUE(title) OVER (PARTITION BY genre ORDER BY price DESC) AS top_in_genre,
    LAST_VALUE(title)  OVER (
        PARTITION BY genre ORDER BY price DESC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS bottom_in_genre
FROM bookstore.books
ORDER BY genre, price DESC;
```

**What it does:** each book gets the title of its genre's **most expensive**
(`FIRST_VALUE`) and **least expensive** (`LAST_VALUE`) book attached.

### ⚠️ The `LAST_VALUE` trap

Without an explicit frame, `LAST_VALUE` returns the **current row's** value —
not the last of the partition:

```sql
-- ❌ LAST_VALUE returns the current row (default frame)
SELECT
    genre, title, price,
    LAST_VALUE(title) OVER (PARTITION BY genre ORDER BY price DESC) AS last_book
FROM bookstore.books;
```

**Why:** the default window frame is `RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`.
`LAST_VALUE` returns the last row **in that frame** — which is the current row.

**The fix — explicit frame:**

```sql
-- ✅ Extends frame to end of partition
LAST_VALUE(title) OVER (
    PARTITION BY genre ORDER BY price DESC
    ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
) AS last_book
```

**Rule of thumb:** whenever you use `LAST_VALUE`, **explicitly specify the frame**
— `ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING`. Without it, you get the wrong answer silently.

---

## 5. Aggregate Window Functions — Running Totals & Moving Averages

The aggregate functions you learned in Phase 1 (`SUM`, `AVG`, `COUNT`, `MIN`,
`MAX`) work as **window functions** when you add `OVER`.

### Running total

```sql
SELECT
    order_date::DATE AS order_date,
    total_amount,
    SUM(total_amount) OVER (ORDER BY order_date) AS running_total
FROM bookstore.orders
ORDER BY order_date
LIMIT 10;
```

**What it does:** cumulative sum of `total_amount`, ordered by date. Each row's
`running_total` = this row + all earlier rows.

**Why it works:** with `ORDER BY` and no explicit frame, `SUM(...) OVER (ORDER BY ...)`
defaults to **`RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`** — a
running total by nature.

### Running total per partition

```sql
SELECT
    customer_id,
    order_date::DATE AS order_date,
    total_amount,
    SUM(total_amount) OVER (
        PARTITION BY customer_id ORDER BY order_date
    ) AS customer_running_total
FROM bookstore.orders
ORDER BY customer_id, order_date
LIMIT 20;
```

**What it does:** each customer's **own** running total — restarts when a new
customer starts.

### Moving average — last 3 orders

```sql
SELECT
    order_date::DATE AS order_date,
    total_amount,
    ROUND(
        AVG(total_amount) OVER (
            ORDER BY order_date
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS moving_avg_3
FROM bookstore.orders
ORDER BY order_date
LIMIT 10;
```

**What it does:** for each order, the average of the **current + 2 previous**
orders. This is a **moving (sliding) average**.

**`ROWS BETWEEN 2 PRECEDING AND CURRENT ROW`** — the frame is "the 2 rows before
this one, plus this one." That's the classic **moving-window** syntax.

### Common frames

| Frame | Meaning |
|:---|:---|
| `ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW` | Running total from start to now (default with `ORDER BY`) |
| `ROWS BETWEEN CURRENT ROW AND UNBOUNDED FOLLOWING` | Running total from now to end |
| `ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING` | Whole partition (used for `LAST_VALUE`) |
| `ROWS BETWEEN 2 PRECEDING AND CURRENT ROW` | Last 3 rows (2 before + current) |
| `ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING` | Centered 3-row window (prev + current + next) |
| `ROWS BETWEEN 3 PRECEDING AND 3 FOLLOWING` | Centered 7-row window |

**`ROWS` vs `RANGE`:** `ROWS` counts physical rows. `RANGE` groups **ties** by
`ORDER BY` value. `ROWS` is more common. Use `RANGE` when tied values should be
treated as one group.

---

## 6. `NTILE` — Bucket Rows Into N Groups

```sql
SELECT
    title,
    price,
    NTILE(4) OVER (ORDER BY price DESC) AS quartile
FROM bookstore.books
ORDER BY price DESC;
```

**What it does:** splits the ordered rows into **4 approximately equal groups**,
labelled 1–4. Books with the highest prices get quartile 1; lowest get quartile 4.

**Use cases:**

- **Quartiles / deciles / percentiles** — "top 10% of spenders"
- **Segmentation** — "split customers into 3 tiers"
- **Test groups** — "assign rows to 2 experiments"

**For odd counts:** `NTILE` distributes the remainder to the **first** buckets.
With 25 books into 4 buckets: bucket 1 gets 7, buckets 2–4 get 6 each.

---

## 7. Multiple Window Functions — Different Windows in One Query

Each window function has its **own** `OVER` — different `PARTITION BY`, different `ORDER BY`, different frame.

```sql
SELECT
    title,
    genre,
    price,
    -- Global rank
    RANK() OVER (ORDER BY price DESC)                        AS global_rank,
    -- Rank within genre
    RANK() OVER (PARTITION BY genre ORDER BY price DESC)     AS genre_rank,
    -- Running average of price (ordered by price)
    ROUND(AVG(price) OVER (ORDER BY price DESC), 2)          AS running_avg_price,
    -- Quartile across all books
    NTILE(4) OVER (ORDER BY price DESC)                      AS quartile
FROM bookstore.books
ORDER BY price DESC
LIMIT 15;
```

**Four window functions, four different windows** — all in one `SELECT`.

**Performance note:** each `OVER` clause with a different `PARTITION BY` or
`ORDER BY` is **a separate sort**. Multiple windows = multiple sorts. For small
tables, no problem. For large tables, use **named windows** (below) to share
sort keys.

---

## 8. Named Windows — `WINDOW` Clause

When multiple window functions share the **same** `OVER` spec, name it:

```sql
SELECT
    title,
    genre,
    price,
    RANK() OVER w                                       AS rank_in_genre,
    DENSE_RANK() OVER w                                 AS dense_rank_in_genre,
    ROUND(AVG(price) OVER w, 2)                         AS avg_in_genre
FROM bookstore.books
WINDOW w AS (PARTITION BY genre ORDER BY price DESC)
ORDER BY genre, rank_in_genre;
```

**`WINDOW w AS (...)`** — defines a named window. Reference it with `OVER w`.
**Postgres sorts once** for the shared window, not per function.

**Rule of thumb:** if 2+ window functions share the same `OVER` spec, give it a name.

---

## 9. Window Functions vs `GROUP BY` — The Distinction

The single most important idea. `GROUP BY` **collapses** rows; windows **keep** them.

### `GROUP BY genre` — one row per genre

```sql
SELECT genre, COUNT(*) AS num_books
FROM bookstore.books
GROUP BY genre;
```

**Result:** ~17 rows (one per genre). Each genre's count is in one row.

### `COUNT(*) OVER (PARTITION BY genre)` — every row keeps its genre count

```sql
SELECT
    title,
    genre,
    COUNT(*) OVER (PARTITION BY genre) AS books_in_genre
FROM bookstore.books;
```

**Result:** 25 rows (every book). Each book has the count of its genre attached.

### The difference in one sentence

> **`GROUP BY` = "I want one row per group."**
> **Window = "I want every row, with the group's value attached."**

### When to use which

| Need | Use |
|:---|:---|
| One row per group | `GROUP BY` |
| Every row, with group context | Window (`OVER (PARTITION BY ...)`) |
| Every row, with **running** metric | Window (`OVER (ORDER BY ...)`) |
| Top-N within each group | `ROW_NUMBER` / `RANK` + filter |
| Both aggregate **and** row detail | Window |

---

## 10. Filtering Window Functions — Wrap in a CTE

You **cannot** put a window function in `WHERE`. It evaluates **after** `WHERE`
and `GROUP BY` — same reason you can't filter on an alias from `SELECT`.

```sql
-- ❌ ERROR: window functions not allowed in WHERE
SELECT title, RANK() OVER (ORDER BY price DESC) AS rnk
FROM bookstore.books
WHERE RANK() OVER (ORDER BY price DESC) <= 5;
```

**The fix — wrap in a CTE:**

```sql
WITH ranked AS (
    SELECT
        title,
        price,
        RANK() OVER (ORDER BY price DESC) AS rnk
    FROM bookstore.books
)
SELECT title, price, rnk
FROM ranked
WHERE rnk <= 5
ORDER BY rnk;
```

**Now you can filter `WHERE rnk <= 5`** — the CTE computed the rank first, the
outer query filters the results.

### Practical — top 3 books per genre

```sql
WITH ranked AS (
    SELECT
        genre,
        title,
        price,
        RANK() OVER (PARTITION BY genre ORDER BY price DESC) AS rnk
    FROM bookstore.books
)
SELECT genre, title, price, rnk
FROM ranked
WHERE rnk <= 3
ORDER BY genre, rnk;
```

**What it does:** for each genre, shows the top 3 most expensive books.

**This pattern is everywhere in analytics.** It's *the* "top N per group" query.

### `QUALIFY` — Postgres doesn't have it

Some databases (Snowflake, BigQuery) support:

```sql
-- ❌ Not in Postgres
SELECT ...
QUALIFY RANK() OVER (...) <= 5
```

**Postgres doesn't have `QUALIFY`.** Use the CTE wrapper pattern instead — it
works everywhere.

---

## 📖 Window Function Cheat Sheet

| Function | Returns |
|:---|:---|
| `ROW_NUMBER()` | Unique sequential number per row |
| `RANK()` | Rank with ties; gaps after ties |
| `DENSE_RANK()` | Rank with ties; no gaps |
| `NTILE(n)` | Bucket 1..n, near-equal distribution |
| `LAG(col [, offset [, default]])` | Previous row's value |
| `LEAD(col [, offset [, default]])` | Next row's value |
| `FIRST_VALUE(col)` | Value from first row of window |
| `LAST_VALUE(col)` | Value from last row of window (needs frame) |
| `SUM(col) OVER (...)` | Running total / windowed sum |
| `AVG(col) OVER (...)` | Moving average / windowed avg |
| `COUNT(col) OVER (...)` | Count over window |
| `MIN` / `MAX` `OVER (...)` | Window min / max |

---

## ⚠️ Common Pitfalls — Summary

| Pitfall | Fix |
|:---|:---|
| Window function in `WHERE` | Wrap in a CTE and filter the outer query |
| `LAST_VALUE` returns the current row | Add `ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING` |
| `RANK` vs `ROW_NUMBER` vs `DENSE_RANK` confused | `ROW_NUMBER` = unique; `RANK` = ties + gaps; `DENSE_RANK` = ties + no gaps |
| No `ORDER BY` in `OVER` → arbitrary order | Always specify `ORDER BY` for ranking/running functions |
| Multiple `OVER`s with different `ORDER BY` → slow | Use `WINDOW w AS (...)` — sort once |
| Expecting `PARTITION BY` to reduce rows | It doesn't — window functions **always** keep all rows |
| `ORDER BY` in `OVER` vs outer `ORDER BY` confused | The `OVER` `ORDER BY` controls **within-window** order; the outer `ORDER BY` controls the **output** order |
| `NULL` values in `ORDER BY` | Default is `NULLS LAST` (ASC) / `NULLS FIRST` (DESC) — use explicit `NULLS FIRST` / `NULLS LAST` if needed |
| `ROWS` vs `RANGE` frame semantics | `ROWS` = physical rows; `RANGE` = grouped by tie values; default is `RANGE` |
| Expecting window function to **collapse** rows | It doesn't — use `GROUP BY` if you want one row per group |

---

## 🧠 Rule of Thumb

| Need | Use |
|:---|:---|
| Unique rank per row | `ROW_NUMBER()` |
| Rank with ties (gaps after) | `RANK()` |
| Rank with ties (no gaps) | `DENSE_RANK()` |
| Previous / next row's value | `LAG()` / `LEAD()` |
| First / last value in window | `FIRST_VALUE` / `LAST_VALUE` (with frame!) |
| Running total | `SUM(...) OVER (ORDER BY ...)` |
| Moving average | `AVG(...) OVER (ORDER BY ... ROWS BETWEEN ...)` |
| Bucket rows into groups | `NTILE(n)` |
| Rank within each group | `OVER (PARTITION BY group ORDER BY ...)` |
| Rank globally | `OVER (ORDER BY ...)` (no `PARTITION BY`) |
| Filter on a window function | Wrap in CTE — `WHERE` can't reference windows |
| Top-N per group | CTE + `ROW_NUMBER` + `WHERE rn <= N` |
| Share a window spec across functions | `WINDOW w AS (...)` + `OVER w` |
| Collapse rows (one per group) | `GROUP BY` — not a window function |
| Don't do `LAST_VALUE` without a frame | Explicit `ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING` |

---

## 🧪 Run the Demo

This lesson has a matching SQL file:

📄 **`sql/17_window_functions.sql`**

## 🧩 Concepts Introduced

- **Window function** — aggregate over a related set of rows, keeping every input row
- **`OVER`** — marks a call as a window function; defines the window
- **`PARTITION BY`** — split rows into groups (like `GROUP BY`, but keeps rows)
- **`ORDER BY` in `OVER`** — order rows within each partition
- **Frame** — which subset of the partition the function sees
- **`ROW_NUMBER`** — unique sequential number per row
- **`RANK`** — rank with ties (gaps after ties)
- **`DENSE_RANK`** — rank with ties (no gaps)
- **`NTILE(n)`** — bucket rows into n near-equal groups
- **`LAG` / `LEAD`** — previous / next row's value
- **`FIRST_VALUE` / `LAST_VALUE`** — first / last value in the window (needs frame)
- **Running total** — `SUM(...) OVER (ORDER BY ...)` — default frame = all prior rows
- **Moving average** — `AVG(...) OVER (ORDER BY ... ROWS BETWEEN N PRECEDING AND CURRENT ROW)`
- **Named window** — `WINDOW w AS (...)` — share one window spec across functions
- **Filtering window functions** — wrap in a CTE; `WHERE` can't reference a window
- **Top-N per group** — `ROW_NUMBER` in a CTE + `WHERE rn <= N`
- **`ROWS` vs `RANGE` frame** — physical rows vs tie-grouped rows
- **No `QUALIFY` in Postgres** — use the CTE wrapper pattern

---

## ➡️ Next

**Phase 3 — Encapsulation** begins with **`phase3_encapsulation/22_Views_and_Materialized_Views.md`** —
you'll wrap queries into reusable database objects, cache expensive computations,
and refresh them on demand.

-- ============================================================
-- 17 — Window Functions
-- RANK | LAG/LEAD | Running totals | Moving averages | CTE filters
-- Prereq: 10_phase1_setup.sql must have been run
-- Database: bookstore_db
-- ============================================================

-- ── Block 1 — ROW_NUMBER / RANK / DENSE_RANK ───────────────

SELECT
    title,
    genre,
    price,
    ROW_NUMBER() OVER (PARTITION BY genre ORDER BY price DESC) AS rn,
    RANK()       OVER (PARTITION BY genre ORDER BY price DESC) AS rnk,
    DENSE_RANK() OVER (PARTITION BY genre ORDER BY price DESC) AS dense_rnk
FROM bookstore.books
ORDER BY genre, rn;

-- ── Block 2 — Global vs partitioned rank ───────────────────

SELECT
    title,
    genre,
    price,
    RANK() OVER (ORDER BY price DESC)                    AS global_rank,
    RANK() OVER (PARTITION BY genre ORDER BY price DESC) AS genre_rank
FROM bookstore.books
ORDER BY price DESC
LIMIT 15;

-- ── Block 3 — LAG / LEAD ───────────────────────────────────

SELECT
    order_date::DATE AS order_date,
    total_amount,
    LAG(total_amount)  OVER (ORDER BY order_date) AS prev_amount,
    LEAD(total_amount) OVER (ORDER BY order_date) AS next_amount
FROM bookstore.orders
ORDER BY order_date
LIMIT 10;

-- ── Block 4 — LAG partitioned by customer ──────────────────

SELECT
    customer_id,
    order_date::DATE AS order_date,
    total_amount,
    LAG(total_amount) OVER (PARTITION BY customer_id ORDER BY order_date) AS prev_order_amt
FROM bookstore.orders
ORDER BY customer_id, order_date
LIMIT 15;

-- ── Block 5 — FIRST_VALUE / LAST_VALUE (with frame) ────────

SELECT
    genre,
    title,
    price,
    FIRST_VALUE(title) OVER (PARTITION BY genre ORDER BY price DESC) AS most_expensive,
    LAST_VALUE(title)  OVER (
        PARTITION BY genre ORDER BY price DESC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS least_expensive
FROM bookstore.books
ORDER BY genre, price DESC;

-- ── Block 6 — Running total ────────────────────────────────

SELECT
    order_date::DATE AS order_date,
    total_amount,
    SUM(total_amount) OVER (ORDER BY order_date) AS running_total
FROM bookstore.orders
ORDER BY order_date
LIMIT 10;

-- ── Block 7 — Running total per customer ───────────────────

SELECT
    customer_id,
    order_date::DATE AS order_date,
    total_amount,
    SUM(total_amount) OVER (
        PARTITION BY customer_id ORDER BY order_date
    ) AS customer_running_total
FROM bookstore.orders
ORDER BY customer_id, order_date
LIMIT 20;

-- ── Block 8 — Moving average (3-row window) ────────────────

SELECT
    order_date::DATE AS order_date,
    total_amount,
    ROUND(
        AVG(total_amount) OVER (
            ORDER BY order_date
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS moving_avg_3
FROM bookstore.orders
ORDER BY order_date
LIMIT 10;

-- ── Block 9 — NTILE quartiles ──────────────────────────────

SELECT
    title,
    price,
    NTILE(4) OVER (ORDER BY price DESC) AS quartile
FROM bookstore.books
ORDER BY price DESC;

-- ── Block 10 — Named window (WINDOW clause) ────────────────

SELECT
    title,
    genre,
    price,
    RANK()       OVER w AS rank_in_genre,
    DENSE_RANK() OVER w AS dense_rank_in_genre,
    ROUND(AVG(price) OVER w, 2) AS avg_in_genre
FROM bookstore.books
WINDOW w AS (PARTITION BY genre ORDER BY price DESC)
ORDER BY genre, rank_in_genre;

-- ── Block 11 — Top-N per group (CTE + ROW_NUMBER) ──────────

WITH ranked AS (
    SELECT
        genre,
        title,
        price,
        ROW_NUMBER() OVER (PARTITION BY genre ORDER BY price DESC) AS rn
    FROM bookstore.books
)
SELECT genre, title, price, rn
FROM ranked
WHERE rn <= 3
ORDER BY genre, rn;

-- ── Block 12 — Practical: customer order growth ────────────

WITH order_deltas AS (
    SELECT
        customer_id,
        order_id,
        order_date::DATE AS order_date,
        total_amount,
        LAG(total_amount) OVER (PARTITION BY customer_id ORDER BY order_date) AS prev_amount
    FROM bookstore.orders
)
SELECT
    customer_id,
    order_id,
    order_date,
    total_amount,
    prev_amount,
    total_amount - prev_amount AS growth
FROM order_deltas
WHERE prev_amount IS NOT NULL
ORDER BY growth DESC
LIMIT 10;
