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

### Visual — the whole idea in one diagram

```
    DATA: books with genre + price

    ┌────┬──────────────────┬─────────────┬────────┐
    │ id │ title            │ genre       │ price  │
    ├────┼──────────────────┼─────────────┼────────┤
    │ 1  │ 1984             │ Dystopian   │ 18.99  │
    │ 2  │ Handmaid's Tale  │ Dystopian   │ 16.50  │
    │ 3  │ Sapiens          │ Non-fiction │ 25.99  │
    │ 4  │ Homo Deus        │ Non-fiction │ 26.50  │
    └────┴──────────────────┴─────────────┴────────┘

    ═══════════════════════════════════════════════════════════════

    GROUP BY genre → 2 rows (COLLAPSED — input rows disappear)

    ┌─────────────┬────────────┐
    │ genre       │ AVG(price) │
    ├─────────────┼────────────┤
    │ Dystopian   │ 17.745     │  ← 4 input rows → 2 output rows
    │ Non-fiction │ 26.245     │
    └─────────────┴────────────┘

    ═══════════════════════════════════════════════════════════════

    OVER (PARTITION BY genre) → 4 rows (PRESERVED — every input row kept)

    ┌────┬──────────────────┬─────────────┬────────┬────────────┐
    │ id │ title            │ genre       │ price  │ genre_avg  │
    ├────┼──────────────────┼─────────────┼────────┼────────────┤
    │ 1  │ 1984             │ Dystopian   │ 18.99  │ 17.745     │ ← attached
    │ 2  │ Handmaid's Tale  │ Dystopian   │ 16.50  │ 17.745     │ ← attached
    │ 3  │ Sapiens          │ Non-fiction │ 25.99  │ 26.245     │ ← attached
    │ 4  │ Homo Deus        │ Non-fiction │ 26.50  │ 26.245     │ ← attached
    └────┴──────────────────┴─────────────┴────────┴────────────┘
                                                     ↑
                                          same value on rows
                                          in the same partition

    GROUP BY:    4 rows in → 2 rows out   (COLLAPSES)
    WINDOW:      4 rows in → 4 rows out   (PRESERVES + adds column)
```

**The single sentence to remember:**

> **`GROUP BY` collapses rows. Window functions keep every row and attach a computed column.**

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

### Visual — anatomy of a window function call

```
    RANK() OVER (PARTITION BY genre ORDER BY price DESC)
    ══════ ════  ═══════════════════════════════════════
      │     │                    │
      │     │                    └── the WINDOW specification
      │     └── OVER — marks this as a window function
      └── the FUNCTION — ranking, SUM, LAG, etc.

    ┌─────────────────────────────────────────────────────┐
    │ OVER (                                              │
    │   PARTITION BY genre    ← group rows by genre       │
    │   ORDER BY price DESC   ← order rows within group   │
    │   [frame]               ← which rows the function   │
    │                            sees (default: all of    │
    │                            partition)               │
    │ )                                                   │
    └─────────────────────────────────────────────────────┘

    PARTITION BY = "reset per group"     (like GROUP BY but keeps rows)
    ORDER BY     = "order within group"  (for ranking / running totals)
    frame        = "which rows count"    (for moving averages)
```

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

### Visual — the three ranking functions on tied prices

```
    Sorted data with a TIE at 21.99:

    ┌──────┬────────┐
    │ price│ title  │
    ├──────┼────────┤
    │ 22.50│ Book A │  ← rank 1
    │ 21.99│ Book B │  ← tie at 21.99
    │ 21.99│ Book C │  ← tie at 21.99
    │ 19.50│ Book D │  ← next
    └──────┴────────┘

    ROW_NUMBER — always unique, ties broken arbitrarily
    ┌──────┬────────┬────────────┐
    │ price│ title  │ ROW_NUMBER │
    ├──────┼────────┼────────────┤
    │ 22.50│ Book A │ 1          │
    │ 21.99│ Book B │ 2          │  ← tie broken arbitrarily
    │ 21.99│ Book C │ 3          │     (Book B vs C could swap)
    │ 19.50│ Book D │ 4          │
    └──────┴────────┴────────────┘

    RANK — ties share rank, then GAP
    ┌──────┬────────┬──────┐
    │ price│ title  │ RANK │
    ├──────┼────────┼──────┤
    │ 22.50│ Book A │ 1    │
    │ 21.99│ Book B │ 2    │  ← both get 2
    │ 21.99│ Book C │ 2    │
    │ 19.50│ Book D │ 4    │  ← 3 is SKIPPED (gap!)
    └──────┴────────┴──────┘

    DENSE_RANK — ties share rank, NO GAP
    ┌──────┬────────┬────────────┐
    │ price│ title  │ DENSE_RANK │
    ├──────┼────────┼────────────┤
    │ 22.50│ Book A │ 1          │
    │ 21.99│ Book B │ 2          │  ← both get 2
    │ 21.99│ Book C │ 2          │
    │ 19.50│ Book D │ 3          │  ← next consecutive (no gap)
    └──────┴────────┴────────────┘
```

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

### Visual — global rank vs partitioned rank

```
    DATA:
    ┌──────────────────┬─────────────┬────────┐
    │ title            │ genre       │ price  │
    ├──────────────────┼─────────────┼────────┤
    │ Sapiens          │ Non-fiction │ 25.99  │
    │ Homo Deus        │ Non-fiction │ 26.50  │
    │ 1984             │ Dystopian   │ 18.99  │
    │ Handmaid's Tale  │ Dystopian   │ 16.50  │
    └──────────────────┴─────────────┴────────┘

    ═══════════════════════════════════════════════════════════════

    OVER (ORDER BY price DESC) — ONE GLOBAL RANKING

    ┌──────────────────┬────────┬─────────────┐
    │ title            │ price  │ global_rank │
    ├──────────────────┼────────┼─────────────┤
    │ Homo Deus        │ 26.50  │ 1           │
    │ Sapiens          │ 25.99  │ 2           │
    │ 1984             │ 18.99  │ 3           │
    │ Handmaid's Tale  │ 16.50  │ 4           │
    └──────────────────┴────────┴─────────────┘
                                         ↑ one counter for all

    ═══════════════════════════════════════════════════════════════

    OVER (PARTITION BY genre ORDER BY price DESC) — RESET PER GENRE

    ┌──────────────────┬─────────────┬────────┬────────────┐
    │ title            │ genre       │ price  │ genre_rank │
    ├──────────────────┼─────────────┼────────┼────────────┤
    │ Homo Deus        │ Non-fiction │ 26.50  │ 1          │ ← Non-fiction #1
    │ Sapiens          │ Non-fiction │ 25.99  │ 2          │ ← Non-fiction #2
    │ 1984             │ Dystopian   │ 18.99  │ 1          │ ← reset! Dystopian #1
    │ Handmaid's Tale  │ Dystopian   │ 16.50  │ 2          │ ← Dystopian #2
    └──────────────────┴─────────────┴────────┴────────────┘
                                                ↑ counter resets
                                                  per genre
```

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

### Visual — LAG and LEAD are arrows between rows

```
    Orders sorted by date:

    ┌────────────┬────────┬───────────────┬───────────────┐
    │ order_date │ amount │ prev_amount   │ next_amount   │
    ├────────────┼────────┼───────────────┼───────────────┤
    │ 2024-01-08 │ 89.96  │ NULL          │ 44.98         │ ← LAG none (first row)
    │ 2024-01-10 │ 44.98  │ 89.96         │ 25.99         │
    │ 2024-01-12 │ 95.46  │ 44.98         │ 78.97         │
    │ 2024-01-18 │ 41.98  │ 95.46         │ 28.49         │
    │ 2024-01-25 │ 25.99  │ 41.98         │ 62.47         │
    │ 2024-01-30 │ 28.49  │ 25.99         │ 38.49         │
    └────────────┴────────┴───────────────┴───────────────┘

    LAG — value from the PREVIOUS row
    ╔═════════════════╗      ╔═════════════════╗
    ║ 2024-01-08 89.96║─────▶║ 2024-01-10 44.98║  LAG = 89.96
    ╚═════════════════╝      ╚═════════════════╝
                                    │
                                    ▼
    ╔═════════════════╗      ╔═════════════════╗
    ║ 2024-01-10 44.98║─────▶║ 2024-01-12 95.46║  LAG = 44.98
    ╚═════════════════╝      ╚═════════════════╝

    LEAD — value from the NEXT row
    ╔═════════════════╗      ╔═════════════════╗
    ║ 2024-01-08 89.96║◀─────║ 2024-01-10 44.98║  LEAD = 44.98
    ╚═════════════════╝      ╚═════════════════╝
                                    │
                                    ▼
    ╔═════════════════╗      ╔═════════════════╗
    ║ 2024-01-10 44.98║◀─────║ 2024-01-12 95.46║  LEAD = 95.46
    ╚═════════════════╝      ╚═════════════════╝

    Edge behavior:
    ┌─────────────────────┐     ┌─────────────────────┐
    │ FIRST row:          │     │ LAST row:           │
    │ LAG → NULL (no prev)│     │ LEAD → NULL (no next)│
    └─────────────────────┘     └─────────────────────┘
```

### With offset — look 2 rows back

```sql
LAG(total_amount, 2) OVER (ORDER BY order_date)
```

**Two rows back.**

### Visual — offset moves the arrow further

```
    LAG(amount, 1) — default offset
    ┌────────────┬────────┐
    │ 89.96      │        │  ← NULL (no previous row)
    │ 44.98      │ 89.96  │  ← 1 row back
    │ 95.46      │ 44.98  │  ← 1 row back
    └────────────┴────────┘
                    ║
                    ╚═ 1 row back

    LAG(amount, 2) — 2 rows back
    ┌────────────┬────────┐
    │ 89.96      │ NULL   │  ← no row 2 back
    │ 44.98      │ NULL   │  ← no row 2 back
    │ 95.46      │ 89.96  │  ← 2 rows back
    │ 41.98      │ 44.98  │  ← 2 rows back
    └────────────┴────────┘
                    ║
                    ╚═ 2 rows back
```

### With a default — avoid NULL at the edges

```sql
LAG(total_amount, 1, 0) OVER (ORDER BY order_date)
```

**`LAG(col, offset, default)`** — `default` is returned when there's no previous
row. Here `0` instead of `NULL` for the first row.

### Visual — default replaces NULL at edges

```
    WITHOUT default:  LAG(amount) → NULL for first row
    ┌────────────┬────────┐
    │ 89.96      │ NULL   │  ← NULL
    │ 44.98      │ 89.96  │
    └────────────┴────────┘

    WITH default:  LAG(amount, 1, 0) → 0 for first row
    ┌────────────┬────────┐
    │ 89.96      │ 0      │  ← 0 (default)
    │ 44.98      │ 89.96  │
    └────────────┴────────┘

    Useful when you'll ADD/SUBTRACT — 89.96 - 0 = 89.96
    Instead of 89.96 - NULL = NULL (poisoned)
```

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

### Visual — PARTITION BY resets the arrow

```
    WITHOUT PARTITION BY — one continuous chain:

    ┌──────┬────────────┬────────┬───────────────┐
    │ cust │ order_date │ amount │ LAG(amount)   │
    ├──────┼────────────┼────────┼───────────────┤
    │ 1    │ 2024-01-10 │ 44.98  │ NULL          │
    │ 1    │ 2024-02-15 │ 33.48  │ 44.98         │ ← customer 1's previous
    │ 2    │ 2024-01-25 │ 25.99  │ 33.48         │ ← WRONG! customer 2's prev
    │ 2    │ 2024-03-01 │ 0      │ 25.99         │     is customer 1's order!
    └──────┴────────────┴────────┴───────────────┘

    WITH PARTITION BY customer_id — reset at each customer:

    ┌──────┬────────────┬────────┬───────────────┐
    │ cust │ order_date │ amount │ LAG(amount)   │
    ├──────┼────────────┼────────┼───────────────┤
    │ 1    │ 2024-01-10 │ 44.98  │ NULL          │ ← first for cust 1
    │ 1    │ 2024-02-15 │ 33.48  │ 44.98         │ ← cust 1's previous ✅
    │ 2    │ 2024-01-25 │ 25.99  │ NULL          │ ← reset! first for cust 2
    │ 2    │ 2024-03-01 │ 0      │ 25.99         │ ← cust 2's previous ✅
    └──────┴────────────┴────────┴───────────────┘

    ⚠ PARTITION BY resets the LAG/LEAD chain at each partition boundary.
```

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

### Visual — delta computation

```
    ┌────────────┬────────┬───────────────┬──────────────────┐
    │ order_date │ amount │ prev_amount   │ diff_from_prev   │
    ├────────────┼────────┼───────────────┼──────────────────┤
    │ 2024-01-08 │ 89.96  │ NULL          │ NULL             │ ← no prev
    │ 2024-01-10 │ 44.98  │ 89.96         │ -44.98           │ ← 44.98 − 89.96
    │ 2024-01-12 │ 95.46  │ 44.98         │ +50.48           │ ← 95.46 − 44.98
    │ 2024-01-18 │ 41.98  │ 95.46         │ -53.48           │ ← 41.98 − 95.46
    │ 2024-01-25 │ 25.99  │ 41.98         │ -15.99           │ ← 25.99 − 41.98
    └────────────┴────────┴───────────────┴──────────────────┘

    amount − LAG(amount) = change between consecutive rows
                           (positive = increase, negative = decrease)
```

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

### Visual — FIRST_VALUE vs LAST_VALUE on a partition

```
    Dystopian books sorted by price DESC:

    ┌──────────────────┬────────┐
    │ title            │ price  │
    ├──────────────────┼────────┤
    │ 1984             │ 18.99  │  ← first (most expensive)
    │ Handmaid's Tale  │ 16.50  │
    │ Dystopia X       │ 14.50  │
    │ Dystopia Y       │ 12.50  │  ← last (least expensive)
    └──────────────────┴────────┘

    FIRST_VALUE(title) → '1984' on EVERY row
    ┌──────────────────┬────────┬──────────────────┐
    │ title            │ price  │ first_in_genre   │
    ├──────────────────┼────────┼──────────────────┤
    │ 1984             │ 18.99  │ 1984             │ ← first
    │ Handmaid's Tale  │ 16.50  │ 1984             │ ← same
    │ Dystopia X       │ 14.50  │ 1984             │ ← same
    │ Dystopia Y       │ 12.50  │ 1984             │ ← same
    └──────────────────┴────────┴──────────────────┘

    LAST_VALUE(title) — WITH proper frame → 'Dystopia Y' on EVERY row
    ┌──────────────────┬────────┬──────────────────┐
    │ title            │ price  │ last_in_genre    │
    ├──────────────────┼────────┼──────────────────┤
    │ 1984             │ 18.99  │ Dystopia Y       │ ← last
    │ Handmaid's Tale  │ 16.50  │ Dystopia Y       │ ← same
    │ Dystopia X       │ 14.50  │ Dystopia Y       │ ← same
    │ Dystopia Y       │ 12.50  │ Dystopia Y       │ ← same
    └──────────────────┴────────┴──────────────────┘
```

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

### Visual — the LAST_VALUE trap

```
    ❌ WITHOUT frame — default is "UNBOUNDED PRECEDING TO CURRENT ROW"
       → LAST_VALUE = the CURRENT ROW

    ┌──────────────────┬────────┬──────────────────┐
    │ title            │ price  │ last_in_genre    │
    ├──────────────────┼────────┼──────────────────┤
    │ 1984             │ 18.99  │ 1984             │ ← last of frame = current row!
    │ Handmaid's Tale  │ 16.50  │ Handmaid's Tale  │ ← last of frame = current row!
    │ Dystopia X       │ 14.50  │ Dystopia X       │ ← last of frame = current row!
    │ Dystopia Y       │ 12.50  │ Dystopia Y       │ ← last of frame = current row!
    └──────────────────┴────────┴──────────────────┘

    The frame at row 1 is: [1984]              → last = 1984
    The frame at row 2 is: [1984, Handmaid's]  → last = Handmaid's Tale
    The frame at row 3 is: [1984, Handmaid's, Dystopia X] → last = Dystopia X
    The frame at row 4 is: [..., Dystopia Y]   → last = Dystopia Y

    LAST_VALUE returns the last row of the CURRENT frame = the current row.
    It looks like it returns each row's own value — useless.

    ═══════════════════════════════════════════════════════════════

    ✅ WITH explicit frame — extend frame to the END of the partition

    LAST_VALUE(title) OVER (
        PARTITION BY genre ORDER BY price DESC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    )

    ┌──────────────────┬────────┬──────────────────┐
    │ title            │ price  │ last_in_genre    │
    ├──────────────────┼────────┼──────────────────┤
    │ 1984             │ 18.99  │ Dystopia Y       │ ← last of FULL partition ✅
    │ Handmaid's Tale  │ 16.50  │ Dystopia Y       │ ← same ✅
    │ Dystopia X       │ 14.50  │ Dystopia Y       │ ← same ✅
    │ Dystopia Y       │ 12.50  │ Dystopia Y       │ ← same ✅
    └──────────────────┴────────┴──────────────────┘

    The frame at EVERY row is: [1984, Handmaid's, Dystopia X, Dystopia Y]
    → last = Dystopia Y for all rows ✅
```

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

### Visual — running total is a staircase

```
    ┌────────────┬────────┬───────────────┐
    │ order_date │ amount │ running_total │
    ├────────────┼────────┼───────────────┤
    │ 2024-01-08 │ 89.96  │ 89.96         │ ← 89.96
    │ 2024-01-10 │ 44.98  │ 134.94        │ ← 89.96 + 44.98
    │ 2024-01-12 │ 95.46  │ 230.40        │ ← 134.94 + 95.46
    │ 2024-01-18 │ 41.98  │ 272.38        │ ← 230.40 + 41.98
    │ 2024-01-25 │ 25.99  │ 298.37        │ ← 272.38 + 25.99
    └────────────┴────────┴───────────────┘

    Visualized as a staircase:

    running_total
        ▲
    300 │                              ┌── 298.37
        │                        ┌─────┘
    250 │                        │ 272.38
        │                  ┌─────┘
    200 │                  │ 230.40
        │            ┌─────┘
    150 │            │ 134.94
        │      ┌─────┘
    100 │      │ 89.96
        │  ┌───┘
      0 └──┴──────────────────────────────▶ order_date
           1/08  1/10  1/12  1/18  1/25

    Each step ADDS the new row to the previous total.
    Frame: UNBOUNDED PRECEDING TO CURRENT ROW (the default with ORDER BY).
```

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

### Visual — partition resets the running total

```
    ┌──────┬────────────┬────────┬─────────────────────┐
    │ cust │ order_date │ amount │ running_total       │
    ├──────┼────────────┼────────┼─────────────────────┤
    │ 1    │ 2024-01-10 │ 44.98  │ 44.98               │ ← cust 1 starts
    │ 1    │ 2024-02-15 │ 33.48  │ 78.46               │ ← 44.98 + 33.48
    │ 1    │ 2024-03-20 │ 62.97  │ 141.43              │ ← 78.46 + 62.97
    │ 2    │ 2024-01-25 │ 25.99  │ 25.99               │ ← RESET! cust 2 starts
    │ 2    │ 2024-03-01 │ 0      │ 25.99               │ ← 25.99 + 0
    │ 3    │ 2024-02-05 │ 38.49  │ 38.49               │ ← RESET! cust 3 starts
    └──────┴────────────┴────────┴─────────────────────┘
                                          ↑ resets at each
                                            customer boundary
```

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

### Visual — moving average is a SLIDING window

```
    Data: order amounts sorted by date

    ┌────────────┬────────┬─────────────────────────────────────┐
    │ order_date │ amount │ window [2 PRECEDING ... CURRENT]    │
    ├────────────┼────────┼─────────────────────────────────────┤
    │ 2024-01-08 │ 89.96  │ [89.96]                             │ ← only 1 row available
    │ 2024-01-10 │ 44.98  │ [89.96, 44.98]                      │ ← 2 rows
    │ 2024-01-12 │ 95.46  │ [89.96, 44.98, 95.46]               │ ← 3 rows
    │ 2024-01-18 │ 41.98  │       [44.98, 95.46, 41.98]         │ ← 3 rows (prev 2 + curr)
    │ 2024-01-25 │ 25.99  │              [95.46, 41.98, 25.99]  │ ← 3 rows
    └────────────┴────────┴─────────────────────────────────────┘

    Computing AVG of each window:
    ┌────────────┬────────┬─────────────────────────────────────┐
    │ order_date │ amount │ moving_avg_3                        │
    ├────────────┼────────┼─────────────────────────────────────┤
    │ 2024-01-08 │ 89.96  │ 89.96 / 1 = 89.96                   │
    │ 2024-01-10 │ 44.98  │ (89.96+44.98) / 2 = 67.47           │
    │ 2024-01-12 │ 95.46  │ (89.96+44.98+95.46) / 3 = 76.80     │
    │ 2024-01-18 │ 41.98  │ (44.98+95.46+41.98) / 3 = 60.81     │
    │ 2024-01-25 │ 25.99  │ (95.46+41.98+25.99) / 3 = 54.48     │
    └────────────┴────────┴─────────────────────────────────────┘

    ═══════════════════════════════════════════════════════════════

    Sliding window visual — the frame MOVES down one row at a time:

    row 1:  [■]  .   .   .   .    ← 1 row (can't go 2 back)
    row 2:  [■  ■]  .   .   .    ← 2 rows
    row 3:  [■  ■  ■]  .   .    ← 3 rows
    row 4:  .  [■  ■  ■]  .    ← moves! drops row 1, adds row 4
    row 5:  .   . [■  ■  ■]    ← moves! drops row 2, adds row 5

    Each ■ = a row in the frame. The window is a sliding 3-row "window"
    over the sorted rows.
```

### Common frames

| Frame | Meaning |
|:---|:---|
| `ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW` | Running total from start to now (default with `ORDER BY`) |
| `ROWS BETWEEN CURRENT ROW AND UNBOUNDED FOLLOWING` | Running total from now to end |
| `ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING` | Whole partition (used for `LAST_VALUE`) |
| `ROWS BETWEEN 2 PRECEDING AND CURRENT ROW` | Last 3 rows (2 before + current) |
| `ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING` | Centered 3-row window (prev + current + next) |
| `ROWS BETWEEN 3 PRECEDING AND 3 FOLLOWING` | Centered 7-row window |

### Visual — frame boundaries

```
    For a given row (marked ★), show what's inside the frame:

    UNBOUNDED PRECEDING ... CURRENT ROW
    [■  ■  ■  ■  ★  .  .  .  .]     ← all prior rows + current

    CURRENT ROW ... UNBOUNDED FOLLOWING
    [.  .  .  .  ★  ■  ■  ■  ■]     ← current + all following rows

    UNBOUNDED PRECEDING ... UNBOUNDED FOLLOWING
    [■  ■  ■  ■  ★  ■  ■  ■  ■]     ← the entire partition

    2 PRECEDING ... CURRENT ROW
    [.  .  ■  ■  ★  .  .  .  .]     ← 2 before + current (3-row window)

    1 PRECEDING ... 1 FOLLOWING
    [.  .  .  ■  ★  ■  .  .  .]     ← prev + current + next (centered)

    3 PRECEDING ... 3 FOLLOWING
    [.  ■  ■  ■  ★  ■  ■  ■  .]     ← 3 before + current + 3 after

    ★ = current row    ■ = in frame    . = outside frame
```

**`ROWS` vs `RANGE`:** `ROWS` counts physical rows. `RANGE` groups **ties** by
`ORDER BY` value. `ROWS` is more common. Use `RANGE` when tied values should be
treated as one group.

### Visual — ROWS vs RANGE

```
    Data with a TIE:
    ┌────────┬────────┐
    │ row_id │ amount │
    ├────────┼────────┤
    │ 1      │ 10     │
    │ 2      │ 20     │  ← tie at 20
    │ 3      │ 20     │  ← tie at 20
    │ 4      │ 30     │
    └────────┴────────┘

    Frame: 1 PRECEDING TO 1 FOLLOWING, at row 2 (amount=20)

    ROWS  — counts PHYSICAL rows
    Frame = [row 1, row 2, row 3]     ← row 3 included (even though tied)
             10     20     20
    → 3 rows in frame

    RANGE — groups TIES by ORDER BY value
    Frame = [all rows with amount ∈ (prev_val, current_val, next_val)]
    "1 PRECEDING" = "rows with amount up to 20 - (20-10) = 10"?
    With RANGE, "1 PRECEDING" means the value 1 step back — but
    ties are all treated as ONE unit. Row 3 (tied with row 2)
    is part of the SAME group as row 2.
    → Frame = [row 1 (10), rows 2-3 (20)] → 3 rows (both 20s share)

    ⚠ ROWS = physical rows (row 2 and row 3 are distinct rows)
      RANGE = tie groups (row 2 and row 3 are ONE value = "20")
      Default is RANGE when ORDER BY is present.
      Use ROWS explicitly for sliding-window semantics.
```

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

### Visual — NTILE divides rows into buckets

```
    25 books, NTILE(4) → 4 buckets

    ┌────────────────────────────────────────────────┐
    │ sorted by price DESC:                          │
    │                                                │
    │ ┌──────────────────────┐  ← bucket 1 (7 books) │
    │ │ prices 26.50 → 21.99 │    quartile = 1      │
    │ ├──────────────────────┤                        │
    │ │ prices 21.99 → 18.50 │  ← bucket 2 (6 books) │
    │ │                      │    quartile = 2      │
    │ ├──────────────────────┤                        │
    │ │ prices 18.49 → 15.50 │  ← bucket 3 (6 books) │
    │ │                      │    quartile = 3      │
    │ ├──────────────────────┤                        │
    │ │ prices 15.49 → 11.99 │  ← bucket 4 (6 books) │
    │ └──────────────────────┘    quartile = 4      │
    └────────────────────────────────────────────────┘

    ⚠ 25 / 4 = 6.25 — remainder 1 goes to the FIRST bucket
      → bucket 1 gets 7, buckets 2-4 get 6
```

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

### Visual — multiple windows, multiple sorts

```
    Each OVER clause = a separate window = a separate sort:

    RANK() OVER (ORDER BY price DESC)
              └── sort #1: all books by price desc   → global_rank

    RANK() OVER (PARTITION BY genre ORDER BY price DESC)
              └── sort #2: by genre, then price desc → genre_rank

    AVG(price) OVER (ORDER BY price DESC)
              └── sort #3: all books by price desc   → running_avg

    NTILE(4) OVER (ORDER BY price DESC)
              └── sort #4: all books by price desc   → quartile

    ⚠ 4 window functions → up to 4 sorts
      Sort #1 and sort #3 sort the same way — but Postgres may not share them
      unless they have IDENTICAL OVER clauses.

    Named windows (Section 8) let multiple functions SHARE one sort.
```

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

### Visual — named window shares the sort

```
    WITHOUT named window — 3 functions, 3 sorts:

    RANK() OVER (PARTITION BY genre ORDER BY price DESC)       ── sort #1
    DENSE_RANK() OVER (PARTITION BY genre ORDER BY price DESC) ── sort #2
    AVG(price) OVER (PARTITION BY genre ORDER BY price DESC)   ── sort #3

    WITH named window — 3 functions, 1 sort:

    WINDOW w AS (PARTITION BY genre ORDER BY price DESC)       ── sort #1 (shared)

    RANK()       OVER w   ← uses w
    DENSE_RANK() OVER w   ← uses w (same sort)
    AVG(price)   OVER w   ← uses w (same sort)

    ⚠ When Postgres sees identical OVER specs, it may share sorts
      — but a named window GUARANTEES the sharing.
```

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

### Visual — collapse vs preserve, side by side

```
    DATA: 4 books across 2 genres

    ┌────┬──────────────────┬─────────────┐
    │ id │ title            │ genre       │
    ├────┼──────────────────┼─────────────┤
    │ 1  │ 1984             │ Dystopian   │
    │ 2  │ Handmaid's Tale  │ Dystopian   │
    │ 3  │ Sapiens          │ Non-fiction │
    │ 4  │ Homo Deus        │ Non-fiction │
    └────┴──────────────────┴─────────────┘

    ═══════════════════════════════════════════════════════════════

    GROUP BY genre → 2 rows (COLLAPSED — row-level detail lost)

    ┌─────────────┬───────────┐
    │ genre       │ num_books │
    ├─────────────┼───────────┤
    │ Dystopian   │ 2         │  ← 2 rows in → 1 row out
    │ Non-fiction │ 2         │
    └─────────────┴───────────┘
       4 input rows ──────→ 2 output rows
       (title + price + id all gone)

    ═══════════════════════════════════════════════════════════════

    COUNT(*) OVER (PARTITION BY genre) → 4 rows (PRESERVED)

    ┌────┬──────────────────┬─────────────┬───────────────┐
    │ id │ title            │ genre       │ books_in_genre│
    ├────┼──────────────────┼─────────────┼───────────────┤
    │ 1  │ 1984             │ Dystopian   │ 2             │ ← attached
    │ 2  │ Handmaid's Tale  │ Dystopian   │ 2             │ ← attached
    │ 3  │ Sapiens          │ Non-fiction │ 2             │ ← attached
    │ 4  │ Homo Deus        │ Non-fiction │ 2             │ ← attached
    └────┴──────────────────┴─────────────┴───────────────┘
       4 input rows ──────→ 4 output rows
       (every title still there, plus genre count added)

    ⚠ GROUP BY: 4 → 2   (aggregates then discards row detail)
      WINDOW:  4 → 4   (keeps rows, adds the aggregate as a column)
```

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

### Visual — why WHERE fails with window functions

```
    Query processing order:

    FROM       ── read table
    WHERE      ← ❌ window function NOT evaluated yet (window is after this!)
    GROUP BY   ── group rows
    HAVING     ── filter groups
    SELECT     ── compute SELECT list (window functions compute HERE)
    ORDER BY   ── sort output
    LIMIT      ── take N

    So WHERE tries to use RANK() — but RANK() hasn't been computed yet.
    ERROR: window functions are not allowed in WHERE

    ═══════════════════════════════════════════════════════════════

    The CTE fix — compute rank first, filter second:

    WITH ranked AS (
        SELECT title, price,
               RANK() OVER (ORDER BY price DESC) AS rnk    ← compute rank here
        FROM bookstore.books
    )
    SELECT title, price, rnk
    FROM ranked
    WHERE rnk <= 5                                         ← filter AFTER
    ORDER BY rnk;

    ┌─────────────────────────────────┐
    │ CTE runs FIRST:                 │
    │ - computes RANK() for every row │
    │ - result: title, price, rnk     │
    └─────────────────────────────────┘
                    │
                    ▼
    ┌─────────────────────────────────┐
    │ Outer query runs SECOND:        │
    │ - reads the CTE result          │
    │ - WHERE rnk <= 5 filters it     │
    │ - rnk is now a regular COLUMN   │
    └─────────────────────────────────┘
                    │
                    ▼
    RESULT: top 5 by price ✅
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

### Visual — top-N per group: the classic pattern

```
    Step 1 — CTE computes rank per genre

    ┌──────────────────┬─────────────┬────────┬──────┐
    │ title            │ genre       │ price  │ rnk  │
    ├──────────────────┼─────────────┼────────┼──────┤
    │ Homo Deus        │ Non-fiction │ 26.50  │ 1    │
    │ Sapiens          │ Non-fiction │ 25.99  │ 2    │
    │ 1984             │ Dystopian   │ 18.99  │ 1    │
    │ Handmaid's Tale  │ Dystopian   │ 16.50  │ 2    │
    │ …                │ …           │ …      │ …    │
    └──────────────────┴─────────────┴────────┴──────┘

    Step 2 — outer query filters rnk <= 3

    ┌──────────────────┬─────────────┬────────┬──────┐
    │ Homo Deus        │ Non-fiction │ 26.50  │ 1    │ ✅
    │ Sapiens          │ Non-fiction │ 25.99  │ 2    │ ✅
    │ 1984             │ Dystopian   │ 18.99  │ 1    │ ✅
    │ Handmaid's Tale  │ Dystopian   │ 16.50  │ 2    │ ✅
    │ …                │ …           │ …      │      │
    └──────────────────┴─────────────┴────────┴──────┘

    Per genre, top 3 rows — no more.
    This is THE pattern for "top N per group."
```

**This pattern is everywhere in analytics.** It's *the* "top N per group" query.

### `QUALIFY` — Postgres doesn't have it

Some databases (Snowflake, BigQuery) support:

```sql
-- ❌ Not in Postgres
SELECT ...
QUALIFY RANK() OVER (...) <= 5
```

### Visual — QUALIFY in other DBs vs CTE in Postgres

```
    BIGQUERY / SNOWFLAKE — QUALIFY lets you filter directly:

    SELECT title, price, RANK() OVER (ORDER BY price DESC) AS rnk
    FROM books
    QUALIFY rnk <= 5;

    ═══════════════════════════════════════════════════════════════

    POSTGRES — no QUALIFY; use the CTE wrapper:

    WITH ranked AS (
        SELECT title, price, RANK() OVER (ORDER BY price DESC) AS rnk
        FROM books
    )
    SELECT * FROM ranked WHERE rnk <= 5;

    ⚠ The CTE pattern works EVERYWHERE — Postgres, MySQL, SQL Server,
      Oracle. If you write one version, write the CTE version.
```

**Postgres doesn't have `QUALIFY`.** Use the CTE wrapper pattern instead — it
works everywhere.

---

## 📖 Window Function Cheat Sheet

```
    ┌─────────────────────────────────────────────────────────────┐
    │ RANKING — assign a position within the partition             │
    │                                                              │
    │   ROW_NUMBER()  → 1, 2, 3, 4   always unique                │
    │   RANK()        → 1, 2, 2, 4   ties share, GAP after        │
    │   DENSE_RANK()  → 1, 2, 2, 3   ties share, NO GAP           │
    │   NTILE(n)      → bucket 1..n  near-equal distribution      │
    ├─────────────────────────────────────────────────────────────┤
    │ NAVIGATION — look at neighboring rows                        │
    │                                                              │
    │   LAG(col, k, d)  → value from k rows back (default d)      │
    │   LEAD(col, k, d) → value from k rows forward (default d)   │
    │   FIRST_VALUE(c)  → value from first row of window          │
    │   LAST_VALUE(c)   → value from last row (needs FRAME!)      │
    ├─────────────────────────────────────────────────────────────┤
    │ AGGREGATE — compute across the window                        │
    │                                                              │
    │   SUM/AVG/COUNT/MIN/MAX OVER (...)                          │
    │       with ORDER BY → running total / moving average        │
    │       without ORDER BY → aggregate over entire partition    │
    └─────────────────────────────────────────────────────────────┘
```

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
