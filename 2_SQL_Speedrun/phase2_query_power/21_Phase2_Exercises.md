# 21. Phase 2 Exercises — Lessons 15–20

> **Prerequisite:** `15_Functions.md` through `20_Window_Functions.md` completed.
> You have `bookstore_db` loaded and can run string/numeric/date functions, subqueries, joins, set operators, CTEs, and window functions.

---

## 🎯 What This Is

A checkpoint before Phase 3. **No new concepts.** Just practice applying
everything from Lessons 15–20.

**How to use:**
1. **Don't open the solutions** until you've tried
2. Write your query in DBeaver
3. Compare to the expected output
4. If you're stuck, open the solution

**Target:** 90–120 minutes total.

**Database:** all exercises use `bookstore_db`.

**16 exercises across four tiers:**
- 5 Warm-up
- 7 Core
- 3 Challenge
- 1 Boss

**Coverage map:**

| Phase 2 lesson | Exercises |
|:---|:---|
| 15 — Functions | 1, 2, 3 |
| 16 — Subqueries | 4, 5, 12 |
| 17 — Joins | 5, 9, 10, 14 |
| 18 — Set Operators | 11 |
| 19 — CTEs | 6, 13, 15, 16 |
| 20 — Window Functions | 6, 7, 8, 13, 14, 15, 16 |

---

## 🔥 Warm-up

### Exercise 1 — Author name formatting

**Concepts:** `UPPER`, `INITCAP`, `||`

**Prompt:** Show every author's full name as `"LASTNAME, Firstname"` — last name in uppercase, first name in title case, comma+space between. Sort by last name.

**Expected output:** 15 rows.

<details>
<summary>Solution</summary>

```sql
SELECT UPPER(last_name) || ', ' || INITCAP(first_name) AS formatted_name
FROM bookstore.authors
ORDER BY last_name;
```

**Why:** `UPPER` uppercases the last name, `INITCAP` title-cases the first name, `||` joins them. `INITCAP('george')` → `'George'`.

</details>

---

### Exercise 2 — Books published before 1960

**Concepts:** `WHERE`, comparison operators

**Prompt:** List all books published **before 1960**. Show `title`, `published_year`, and `price`. Sort by `published_year` ascending, then title.

**Expected output:** ~9 books.

<details>
<summary>Solution</summary>

```sql
SELECT title, published_year, price
FROM bookstore.books
WHERE published_year < 1960
ORDER BY published_year, title;
```

**Why:** `published_year` is an `INT` — direct comparison works.

</details>

---

### Exercise 3 — Average price per decade

**Concepts:** integer arithmetic, `ROUND`, `GROUP BY`

**Prompt:** For each **decade** (e.g. `1940s`, `1950s`), show:
- The decade (as text like `'1940s'`)
- Number of books
- Average price, rounded to 2 decimals

Sort by decade ascending.

<details>
<summary>Solution</summary>

```sql
SELECT
    (published_year / 10 * 10)::TEXT || 's' AS decade,
    COUNT(*)                                 AS num_books,
    ROUND(AVG(price), 2)                     AS avg_price
FROM bookstore.books
GROUP BY decade
ORDER BY decade;
```

**Why:** integer division `1949 / 10` = `194` (truncates), then `* 10` = `1940`. Wrap in `::TEXT` and append `'s'`. Postgres allows `GROUP BY` to reference the `SELECT` alias `decade`.

</details>

---

### Exercise 4 — Books above average price

**Concepts:** scalar subquery in `WHERE`

**Prompt:** List all books priced **above the overall average**. Show `title`, `genre`, `price`. Sort by price descending.

**Expected output:** ~11 books.

<details>
<summary>Solution</summary>

```sql
SELECT title, genre, price
FROM bookstore.books
WHERE price > (SELECT AVG(price) FROM bookstore.books)
ORDER BY price DESC;
```

**Why:** the inner `SELECT AVG(price) FROM bookstore.books` returns one number (≈ `17.80`). The outer `WHERE` uses that as a literal threshold. **Scalar subquery** — must return exactly one row, one column.

</details>

---

### Exercise 5 — Books by USA authors

**Concepts:** `IN` subquery or `INNER JOIN`

**Prompt:** List all books written by authors from `'USA'`. Show `title` and the author's last name. Sort by title.

**Expected output:** ~8 books.

<details>
<summary>Solution (join)</summary>

```sql
SELECT b.title, a.last_name AS author
FROM bookstore.books b
JOIN bookstore.authors a ON a.author_id = b.author_id
WHERE a.country = 'USA'
ORDER BY b.title;
```

**Why:** `INNER JOIN` pairs each book with its author. `WHERE a.country = 'USA'` filters the joined rows. Clean and readable.

</details>

<details>
<summary>Solution (subquery)</summary>

```sql
SELECT title,
       (SELECT last_name FROM bookstore.authors a WHERE a.author_id = b.author_id) AS author
FROM bookstore.books b
WHERE author_id IN (
    SELECT author_id FROM bookstore.authors WHERE country = 'USA'
)
ORDER BY title;
```

**Why:** `IN` subquery gets the USA author IDs. The scalar subquery in `SELECT` fetches the last name. Works, but the `JOIN` version is usually cleaner.

</details>

---

## 💪 Core

### Exercise 6 — Top 3 most expensive books per genre

**Concepts:** `ROW_NUMBER` in a CTE + filter

**Prompt:** For each genre, show the **3 most expensive books**. Include `genre`, `title`, `price`, and a `rn` column (1, 2, 3). Sort by genre, then `rn`.

**Expected output:** ~45 rows.

<details>
<summary>Solution</summary>

```sql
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
```

**Why:** window functions can't be filtered in `WHERE` — wrap in a CTE. `ROW_NUMBER() OVER (PARTITION BY genre ORDER BY price DESC)` gives 1, 2, 3, … within each genre. Then `WHERE rn <= 3` keeps the top 3.

**`ROW_NUMBER` vs `RANK`:** `ROW_NUMBER` always produces unique numbers — if two books tie for price, one gets `rn=2`, the other `rn=3`. `RANK` would tie both at `2` and skip `3`. This exercise asks for **exactly 3 rows per genre** — so `ROW_NUMBER` is the right choice.

</details>

---

### Exercise 7 — Orders with previous-order delta

**Concepts:** `LAG` partitioned by customer

**Prompt:** For each order, show `customer_id`, `order_id`, `order_date::DATE`, `total_amount`, and the **previous order's amount** for that customer. Sort by customer, then date.

**Expected output:** 40 rows.

<details>
<summary>Solution</summary>

```sql
SELECT
    customer_id,
    order_id,
    order_date::DATE AS order_date,
    total_amount,
    LAG(total_amount) OVER (PARTITION BY customer_id ORDER BY order_date) AS prev_amount
FROM bookstore.orders
ORDER BY customer_id, order_date;
```

**Why:** `LAG(total_amount)` looks one row back. `PARTITION BY customer_id` resets the lookback at each customer — so a customer's first order gets `NULL` as `prev_amount`. `ORDER BY order_date` inside `OVER` controls the sequence.

</details>

---

### Exercise 8 — Genres above global average

**Concepts:** `GROUP BY`, `HAVING`, scalar subquery

**Prompt:** For each genre, show:
- `genre`
- Number of books
- Average price, rounded to 2 decimals

**Only include genres** whose average price is **above the global average price** of all books. Sort by average price descending.

<details>
<summary>Solution</summary>

```sql
SELECT
    genre,
    COUNT(*)              AS num_books,
    ROUND(AVG(price), 2)  AS avg_price
FROM bookstore.books
GROUP BY genre
HAVING AVG(price) > (SELECT AVG(price) FROM bookstore.books)
ORDER BY avg_price DESC;
```

**Why:** `HAVING` filters groups after `GROUP BY`. The scalar subquery computes the global average (≈ `17.80`). Each genre's average is compared to that threshold. **`HAVING` can reference aggregates and scalar subqueries** — but not non-aggregated columns.

</details>

---

### Exercise 9 — Customers who never ordered

**Concepts:** anti-join

**Prompt:** List customers who have **never placed an order**. Show `customer_id`, `first_name`, `last_name`. Sort by `customer_id`.

**Expected output:** 0 rows — all 20 customers have orders in the seed data. The query is still valid; the answer is just empty.

<details>
<summary>Solution (LEFT JOIN)</summary>

```sql
SELECT c.customer_id, c.first_name, c.last_name
FROM bookstore.customers c
LEFT JOIN bookstore.orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id;
```

**Why:** `LEFT JOIN` keeps every customer. For those with no order, `o.order_id` is `NULL`. The `WHERE` filters to just those. **`IS NULL` — never `= NULL`.**

</details>

<details>
<summary>Solution (NOT EXISTS)</summary>

```sql
SELECT c.customer_id, c.first_name, c.last_name
FROM bookstore.customers c
WHERE NOT EXISTS (
    SELECT 1 FROM bookstore.orders o WHERE o.customer_id = c.customer_id
)
ORDER BY c.customer_id;
```

**Why:** `NOT EXISTS` is the null-safe equivalent. Often faster on large tables.

</details>

<details>
<summary>Solution (EXCEPT)</summary>

```sql
SELECT customer_id, first_name, last_name FROM bookstore.customers
EXCEPT
SELECT c.customer_id, c.first_name, c.last_name
FROM bookstore.customers c
JOIN bookstore.orders o ON c.customer_id = o.customer_id
ORDER BY customer_id;
```

**Why:** the `EXCEPT` version reads *"customers minus customers-who-ordered."* Verbose because you duplicate the column list — but useful when you want the anti-join in set-operator form.

**All three give the same answer.** Pick whichever reads clearer.

</details>

---

### Exercise 10 — Books reviewed by USA customers

**Concepts:** semi-join, multi-join

**Prompt:** List books that have been reviewed by **at least one** customer from `'USA'`. Show `title` and the number of USA reviews. Sort by title.

**Expected output:** ~15 books.

<details>
<summary>Solution</summary>

```sql
SELECT
    b.title,
    COUNT(DISTINCT r.review_id) AS usa_review_count
FROM bookstore.books b
JOIN bookstore.reviews r ON r.book_id = b.book_id
JOIN bookstore.customers c ON c.customer_id = r.customer_id
WHERE c.country = 'USA'
GROUP BY b.book_id, b.title
ORDER BY b.title;
```

**Why:** `INNER JOIN` through all three tables. `WHERE c.country = 'USA'` filters reviews to USA customers. `GROUP BY b.book_id, b.title` collapses books. `COUNT(DISTINCT r.review_id)` counts each review once. `INNER JOIN` on `reviews` already excludes books with **no** reviews — you get only books that have **at least one** USA review.

**`COUNT(DISTINCT ...)`:** `reviews.review_id` is a primary key — no duplicates within a book. The `DISTINCT` is defensive (in case a book's review list somehow had duplicates — it won't).

</details>

<details>
<summary>Solution (semi-join via EXISTS)</summary>

```sql
SELECT b.title
FROM bookstore.books b
WHERE EXISTS (
    SELECT 1
    FROM bookstore.reviews r
    JOIN bookstore.customers c ON c.customer_id = r.customer_id
    WHERE r.book_id = b.book_id
      AND c.country = 'USA'
)
ORDER BY b.title;
```

**Why:** `EXISTS` is the semi-join — shows each book **once** without the `GROUP BY`. If you don't need the count, `EXISTS` is cleaner.

</details>

---

### Exercise 11 — Sci-Fi or Dystopian titles

**Concepts:** `UNION ALL` + label column

**Prompt:** Combine Sci-Fi and Dystopian books into one result with a `category` column (`'Sci-Fi'` or `'Dystopian'`) and a `title` column. Sort by category, then title.

**Expected output:** ~5 rows.

<details>
<summary>Solution</summary>

```sql
SELECT 'Sci-Fi' AS category, title FROM bookstore.books WHERE genre = 'Sci-Fi'
UNION ALL
SELECT 'Dystopian' AS category, title FROM bookstore.books WHERE genre = 'Dystopian'
ORDER BY category, title;
```

**Why:** `UNION ALL` stacks rows from both queries. The `'Sci-Fi'` / `'Dystopian'` literal in each `SELECT` adds a source label. The two queries are mutually exclusive (a book has one genre) — so **`UNION ALL` is correct** (no dedup needed, faster).

**Column names come from the first `SELECT`** — so both queries alias the label as `category`.

</details>

---

### Exercise 12 — Authors with 2+ books

**Concepts:** `GROUP BY`, `HAVING`, `COUNT`

**Prompt:** List authors who have published **2 or more books**. Show `author_id`, `first_name`, `last_name`, and `num_books`. Sort by `num_books` descending.

**Expected output:** ~2 rows (Orwell has 2, Austen has 2, Murakami has 2, Dostoevsky has 2, Woolf has 2, Harari has 2, Le Guin has 2, Atwood has 2, McCarthy has 2 — actually **9 authors**).

<details>
<summary>Solution</summary>

```sql
SELECT
    a.author_id,
    a.first_name,
    a.last_name,
    COUNT(*) AS num_books
FROM bookstore.authors a
JOIN bookstore.books b ON b.author_id = a.author_id
GROUP BY a.author_id, a.first_name, a.last_name
HAVING COUNT(*) >= 2
ORDER BY num_books DESC, a.last_name;
```

**Why:** `JOIN` pairs authors with their books. `GROUP BY` collapses per author. `HAVING COUNT(*) >= 2` keeps only authors with 2+. `COUNT(*)` counts joined rows — one per book, per author.

**Expected output:** 9 authors — most authors have 2 books in the seed data.

</details>

---

## 🔥 Challenge

### Exercise 13 — Customer lifetime value ranking

**Concepts:** CTE chain, `RANK`, `SUM`, `COUNT`

**Prompt:** For each customer, show:
- `customer_id`, full name, `loyalty_tier`
- `num_orders`
- `total_spent` (sum of `total_amount`)
- `spend_rank` — 1 = highest spender

Only include customers with **at least one order**. Sort by `spend_rank`.

**Expected output:** 20 rows.

<details>
<summary>Solution</summary>

```sql
WITH customer_stats AS (
    SELECT
        customer_id,
        COUNT(*)                    AS num_orders,
        ROUND(SUM(total_amount), 2) AS total_spent
    FROM bookstore.orders
    GROUP BY customer_id
)
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name  AS customer,
    c.loyalty_tier,
    cs.num_orders,
    cs.total_spent,
    RANK() OVER (ORDER BY cs.total_spent DESC) AS spend_rank
FROM customer_stats cs
JOIN bookstore.customers c ON c.customer_id = cs.customer_id
ORDER BY spend_rank;
```

**Why:** the CTE aggregates `orders` per customer. Then the outer query joins to `customers` and applies `RANK()` over the sum. `RANK` (not `ROW_NUMBER`) because ties should share a rank — if two customers spent the same amount, both get the same rank. (`DENSE_RANK` would also work — the difference is whether gaps appear after ties.)

**Why `RANK` over `ROW_NUMBER`:** if two customers tied at the top, `RANK` gives both rank 1; `ROW_NUMBER` arbitrarily picks one as 1 and the other as 2. For a **ranking report**, ties should be visible — `RANK` is the right choice.

</details>

---

### Exercise 14 — Best-selling book per genre

**Concepts:** multi-step CTE, `ROW_NUMBER`, `SUM`, multiple joins

**Prompt:** For each genre, show the **single best-selling book** — the one with the **highest total revenue** (`SUM(quantity * unit_price)` from `order_items`). Show:
- `genre`
- `title`
- `total_revenue` (rounded to 2 decimals)

Sort by genre.

<details>
<summary>Solution</summary>

```sql
WITH book_revenue AS (
    SELECT
        oi.book_id,
        ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_revenue
    FROM bookstore.order_items oi
    GROUP BY oi.book_id
),
ranked AS (
    SELECT
        b.genre,
        b.title,
        br.total_revenue,
        ROW_NUMBER() OVER (PARTITION BY b.genre ORDER BY br.total_revenue DESC) AS rn
    FROM bookstore.books b
    JOIN book_revenue br ON br.book_id = b.book_id
)
SELECT genre, title, total_revenue
FROM ranked
WHERE rn = 1
ORDER BY genre;
```

**Why:**
- **CTE 1** (`book_revenue`) — aggregates `order_items` per book
- **CTE 2** (`ranked`) — joins `books` to get `genre`, applies `ROW_NUMBER() OVER (PARTITION BY genre ORDER BY total_revenue DESC)`
- **Outer query** — `WHERE rn = 1` picks the best-seller per genre

**Notes:**
- `ROW_NUMBER` (not `RANK`) — you want exactly **one** book per genre. If two books tied for top revenue, `ROW_NUMBER` breaks the tie arbitrarily. If you'd used `RANK`, tied books would both get `rn = 1` — you'd get **more than one book** per genre, which violates *"single best-selling book."*
- Books with **no orders** don't appear in `book_revenue` — they're excluded by the `INNER JOIN`
- Only books that have been ordered can be "best-selling"

</details>

---

### Exercise 15 — Month-over-month revenue growth

**Concepts:** `DATE_TRUNC`, `SUM`, `LAG`

**Prompt:** For each **month** in 2024 (where orders exist), show:
- The month (`'YYYY-MM'` format)
- Monthly revenue (`SUM(total_amount)`)
- Previous month's revenue
- Month-over-month growth (`monthly − previous`)

Sort by month ascending.

<details>
<summary>Solution</summary>

```sql
WITH monthly AS (
    SELECT
        TO_CHAR(DATE_TRUNC('month', order_date), 'YYYY-MM') AS month,
        ROUND(SUM(total_amount), 2)                          AS revenue
    FROM bookstore.orders
    GROUP BY DATE_TRUNC('month', order_date)
)
SELECT
    month,
    revenue,
    LAG(revenue) OVER (ORDER BY month)             AS prev_revenue,
    ROUND(revenue - LAG(revenue) OVER (ORDER BY month), 2) AS mom_growth
FROM monthly
ORDER BY month;
```

**Why:**
- **CTE** — groups `orders` by month, sums `total_amount`
- **Outer query** — applies `LAG(revenue)` over the months to get the previous month's value
- **`mom_growth`** — difference between current and previous month
- **`LAG(revenue)`** — first month's `prev_revenue` is `NULL` (as expected)

**Note on `TO_CHAR(DATE_TRUNC('month', order_date), 'YYYY-MM')`:** `DATE_TRUNC('month', ...)` snaps the timestamp to the start of the month. `TO_CHAR(..., 'YYYY-MM')` formats as `'2024-01'`, `'2024-02'`, etc. String sort works because the `'YYYY-MM'` format is lexicographically sortable.

**Alternative without `LAG`:**
```sql
ROUND(revenue - (SELECT revenue FROM monthly m2 WHERE m2.month < m.month ORDER BY m2.month DESC LIMIT 1), 2)
```
— but this is a correlated subquery, much slower. `LAG` is idiomatic.

</details>

---

## 👑 Boss

### Exercise 16 — Customer 360 report

**Difficulty:** Boss
**Concepts:** multi-CTE, `LEFT JOIN`, `COALESCE`, `CASE`, `RANK`, `MAX`, `COUNT`, `SUM`

**Prompt:** Build a **complete customer 360 report** — one row per customer with:

| Column | Description |
|:---|:---|
| `customer_id` | From `customers` |
| `full_name` | `first_name \|\| ' ' \|\| last_name` |
| `country` | From `customers` |
| `loyalty_tier` | From `customers` |
| `num_orders` | Count of orders, or `0` if none |
| `total_spent` | Sum of `total_amount`, or `0` if none |
| `avg_order_value` | `total_spent / num_orders`, or `NULL` if no orders |
| `last_order_date` | Most recent `order_date::DATE`, or `NULL` if none |
| `spend_rank` | 1 = highest total spent (use `RANK()`) |
| `activity_status` | `'active'` if ≥1 order, `'never ordered'` otherwise |

Sort by `spend_rank`, then `customer_id`. Include **all** customers — even those with zero orders.

**Design it however you like.** Justify your choices.

<details>
<summary>Solution</summary>

```sql
WITH customer_orders AS (
    SELECT
        customer_id,
        COUNT(*)                     AS num_orders,
        ROUND(SUM(total_amount), 2)  AS total_spent,
        MAX(order_date)::DATE        AS last_order_date
    FROM bookstore.orders
    GROUP BY customer_id
)
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name                            AS full_name,
    c.country,
    c.loyalty_tier,
    COALESCE(co.num_orders, 0)                                    AS num_orders,
    COALESCE(co.total_spent, 0)                                   AS total_spent,
    ROUND(co.total_spent::NUMERIC / NULLIF(co.num_orders, 0), 2)  AS avg_order_value,
    co.last_order_date,
    RANK() OVER (ORDER BY COALESCE(co.total_spent, 0) DESC)       AS spend_rank,
    CASE
        WHEN COALESCE(co.num_orders, 0) > 0 THEN 'active'
        ELSE 'never ordered'
    END                                                           AS activity_status
FROM bookstore.customers c
LEFT JOIN customer_orders co ON co.customer_id = c.customer_id
ORDER BY spend_rank, c.customer_id;
```

**Why it works:**

- **CTE `customer_orders`** — aggregates `orders` per customer in one pass. The `MAX(order_date)::DATE` captures the last order date.
- **`LEFT JOIN`** — keeps **all** customers. Zero-order customers get `NULL` for the CTE columns.
- **`COALESCE(co.num_orders, 0)`** — converts `NULL` → `0` for zero-order customers
- **`NULLIF(co.num_orders, 0)`** — turns `0` into `NULL` → **avoids divide-by-zero** in `avg_order_value`. If `num_orders = 0`, division by `NULL` returns `NULL`, not an error.
- **`RANK() OVER (ORDER BY COALESCE(co.total_spent, 0) DESC)`** — ranks customers by **total spent**. The `COALESCE` ensures zero-order customers get `total_spent = 0` for the rank — they fall to the bottom of the ranking (correct: they've spent nothing).
- **`CASE` in `activity_status`** — labels customers based on order count. `COALESCE` inside `CASE` handles the `NULL` for zero-order customers.
- **`ORDER BY spend_rank, c.customer_id`** — sort by rank; `customer_id` as tiebreaker

**Expected output:** 20 rows — all customers included, even if some have zero orders (in `bookstore_db` the seed data has all 20 customers with orders, so `activity_status` is `'active'` for all — the `'never ordered'` branch would only fire if a customer had zero orders).

**Design notes:**

- **CTE over subquery** — cleaner reading; the aggregation is clearly separated
- **`LEFT JOIN`** — not `INNER` — because we want **all** customers
- **`COALESCE`** — for `0` defaults; `NULLIF` — for safe division
- **`RANK`** — appropriate for a ranking report (ties share rank)
- **No `GROUP BY` in outer query** — the CTE already did the aggregation; the outer query is one row per customer

</details>

---

## 📊 Grading Yourself

After each exercise, compare your query to the solution. Ask:

1. **Did you get the right rows?** — Row count matches?
2. **Did you get the right columns?** — Names and order?
3. **Did you use the right tool?** — window vs subquery vs CTE vs join?
4. **Could your query be simpler?** — The solution isn't always the *only* answer

**You don't have to match exactly.** Different approaches can both be correct. The point is understanding *why* the query works.

**The key Phase 2 patterns you should now own:**

- **Subquery** — scalar (single value), `IN` (set), `EXISTS` (existence check), correlated (per-row)
- **Join type** — `INNER` (matches only), `LEFT` (keep left), `FULL` (keep both), `SELF` (hierarchy), `CROSS` (cartesian)
- **Anti-join** — `LEFT JOIN ... IS NULL` or `NOT EXISTS`
- **Set operators** — `UNION` (dedup), `UNION ALL` (fast), `INTERSECT`, `EXCEPT`
- **CTE** — named intermediate result; chain for readability; recursive for hierarchies
- **Window function** — `OVER (PARTITION BY ... ORDER BY ...)` — keeps every row, attaches group-level or running value
- **Top-N per group** — `ROW_NUMBER` in CTE + `WHERE rn <= N`
- **Running total / moving average** — `SUM`/`AVG` over `ORDER BY` with frame
- **`LAG`/`LEAD`** — previous/next row value within a partition
- **`RANK` vs `ROW_NUMBER` vs `DENSE_RANK`** — ties, gaps, uniqueness

---

## ➡️ Next

**Phase 3 — Encapsulation** begins with **`22_Views_and_Materialized_Views.md`** —
you'll wrap queries into reusable database objects, cache expensive computations,
and refresh them on demand.

