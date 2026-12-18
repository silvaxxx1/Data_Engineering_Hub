# 16. Subqueries

> **Prerequisite:** `15_Functions.md` — you can reshape values with string, numeric, and date functions.
> This lesson nests one query inside another.

---

## 🎯 What Is a Subquery?

A **subquery** is a `SELECT` inside another query.

```sql
SELECT title
FROM bookstore.books
WHERE price > (SELECT AVG(price) FROM bookstore.books);
```

The inner `SELECT AVG(price) FROM bookstore.books` runs first, produces one
number, and the outer query uses that number in its `WHERE` clause.

**Think of it as a query that produces a value (or a set of values, or a table)
that the outer query consumes.**

---

## 📖 Where Subqueries Can Live

A subquery can appear in:

| Position | Purpose | Example |
|:---|:---|:---|
| `WHERE` | Filter rows by a computed value | `WHERE price > (SELECT AVG(price) ...)` |
| `SELECT` | Compute a per-row value | `SELECT title, (SELECT ...) AS x` |
| `FROM` | Act as a derived table | `FROM (SELECT ...) AS sub` |
| `HAVING` | Filter groups by a computed value | `HAVING COUNT(*) > (SELECT ...)` |
| `INSERT` / `UPDATE` / `DELETE` | Feed data into DML | `INSERT ... SELECT ...` |

This lesson covers the four that matter most: **`WHERE`**, **`SELECT`**,
**`FROM`**, and **`HAVING`**.

---

## 1. Subquery in `WHERE` — Filter by Another Query

The most common form. The inner query returns a value (or set of values)
that the outer `WHERE` uses.

### Scalar subquery — returns one value

```sql
SELECT title, price
FROM bookstore.books
WHERE price > (SELECT AVG(price) FROM bookstore.books)
ORDER BY price DESC;
```

**What it does:** finds every book priced above the average.

**The inner query** `SELECT AVG(price) FROM bookstore.books` returns one number
(≈ `17.80`). The outer query treats it as a literal:

```sql
WHERE price > 17.80
```

**Scalar subquery rule:** the inner query must return **exactly one row and one
column**. If it returns more, Postgres errors: *"more than one row returned by a
subquery used as an expression"*.

### `IN` — returns a set of values

```sql
SELECT title, price
FROM bookstore.books
WHERE author_id IN (
    SELECT author_id FROM bookstore.authors WHERE country = 'USA'
)
ORDER BY title;
```

**What it does:** finds books written by American authors.

**The inner query** returns a list of `author_id`s (one per American author).
The outer `WHERE ... IN (...)` checks whether each book's `author_id` is in that list.

**`NOT IN`** — the opposite:

```sql
SELECT title, price
FROM bookstore.books
WHERE author_id NOT IN (
    SELECT author_id FROM bookstore.authors WHERE country = 'USA'
)
ORDER BY title;
```

Books **not** by American authors.

### `EXISTS` — check if a condition holds

```sql
SELECT title
FROM bookstore.books b
WHERE EXISTS (
    SELECT 1 FROM bookstore.reviews r WHERE r.book_id = b.book_id
);
```

**What it does:** finds books that have **at least one review**.

**`EXISTS`** returns `TRUE` if the inner query returns **any** row, `FALSE` otherwise.
The inner query's `SELECT` list is ignored — `SELECT 1` is a convention (some
people write `SELECT *`). What matters is whether rows come back.

This is a **correlated subquery** — the inner query references `b.book_id`
from the outer query. We'll cover correlated subqueries fully in Section 4.

---

## 2. Subquery in `SELECT` — A Per-Row Computation

The inner query produces a value that appears as a **column** in the outer result.

```sql
SELECT
    title,
    price,
    (SELECT ROUND(AVG(price), 2) FROM bookstore.books) AS avg_price
FROM bookstore.books
LIMIT 5;
```

**What it does:** adds a column `avg_price` to every row — the table-wide
average, shown next to each book's own price.

**Every row gets the same `avg_price`** (≈ `17.80`) — because the inner query
doesn't depend on the outer row. This is a **scalar subquery**; it returns one
value.

**Why it's useful:** lets you compare each row to a global metric without a
separate query.

---

## 3. Subquery in `FROM` — A Derived Table

The inner query acts as a **table** in the outer query's `FROM`.

```sql
SELECT
    genre,
    avg_price
FROM (
    SELECT genre, ROUND(AVG(price), 2) AS avg_price
    FROM bookstore.books
    GROUP BY genre
) AS genre_stats
ORDER BY avg_price DESC;
```

**What it does:** the inner query computes the average price per genre.
The outer query wraps it, renames the result table as `genre_stats`, and sorts
by `avg_price`.

**Key point:** you **must alias** the derived table (`AS genre_stats`).
Postgres rejects `FROM (SELECT ...)` without an alias.

**Why it's useful:** you can't put `ORDER BY` on an aggregate expression
directly inside some places, or you want to filter on a computed column
(`WHERE avg_price > 20`) that doesn't exist in the base table. Wrapping the
query as a derived table gives you a **named result set** to `SELECT` from.

---

## 4. Correlated Subqueries — When the Inner Query Depends on the Outer Row

A **correlated subquery** references a column from the outer query. It runs
**once per outer row**, not once for the whole statement.

### Example — Books above their own genre's average

```sql
SELECT
    b.title,
    b.genre,
    b.price
FROM bookstore.books b
WHERE b.price > (
    SELECT AVG(b2.price)
    FROM bookstore.books b2
    WHERE b2.genre = b.genre
)
ORDER BY b.genre, b.price DESC;
```

**What it does:** for **each** book `b`, the inner query computes the average
price **within `b`'s genre** (because `WHERE b2.genre = b.genre` ties the inner
query to the outer row). The outer `WHERE` then keeps the book if its price is
above that genre average.

**Contrast with a scalar subquery:**

| Type | Inner query runs | Depends on outer row? |
|:---|:---|:---|
| **Scalar** | Once | ❌ No |
| **Correlated** | Once **per outer row** | ✅ Yes |

**Performance note:** correlated subqueries can be **slow** — they run once
per outer row, so N rows × 1 inner query = N inner queries. For large tables,
rewrite using `JOIN` or window functions (Lesson 20). But for small tables
(`bookstore.books` has 25 rows) it's fine.

### `EXISTS` correlated — books with reviews by a specific country

```sql
SELECT title
FROM bookstore.books b
WHERE EXISTS (
    SELECT 1
    FROM bookstore.reviews r
    JOIN bookstore.customers c ON c.customer_id = r.customer_id
    WHERE r.book_id = b.book_id
      AND c.country = 'USA'
);
```

**What it does:** finds books reviewed by at least one USA customer.

**The `WHERE` clause** has two parts:
- `r.book_id = b.book_id` — the correlation (ties inner to outer)
- `c.country = 'USA'` — the condition on the review's author

`EXISTS` stops as soon as it finds **one** match — usually faster than `IN` for
large sets.

---

## 5. Subquery in `HAVING` — Filter Groups by a Computed Value

```sql
SELECT
    author_id,
    COUNT(*) AS num_books
FROM bookstore.books
GROUP BY author_id
HAVING COUNT(*) > (
    SELECT AVG(book_count)
    FROM (
        SELECT COUNT(*) AS book_count
        FROM bookstore.books
        GROUP BY author_id
    ) AS per_author
)
ORDER BY num_books DESC;
```

**What it does:** finds authors who have **more books than the average author**.

**Step by step:**

1. **Innermost query** — `SELECT COUNT(*) AS book_count FROM bookstore.books GROUP BY author_id` — counts books per author. Result: a list like `{2, 1, 2, 2, 2, ...}` (25 rows, one per author).
2. **Middle query** — `SELECT AVG(book_count) FROM (...)` — averages those counts. Result: one number.
3. **Outer query** — `GROUP BY author_id` then `HAVING COUNT(*) > avg` — keeps only authors with more than the average.

**Key point:** `HAVING` can't reference a subquery directly in the `SELECT` list — but it **can** reference a subquery in its own `HAVING` condition. That's what makes this work.

---

## 6. `IN` vs `EXISTS` — When to Use Which

Both filter by "does this value exist in some set?" — but they behave differently.

| | `IN` | `EXISTS` |
|:---|:---|:---|
| **Semicolon** | `WHERE id IN (SELECT id FROM ...)` | `WHERE EXISTS (SELECT 1 FROM ... WHERE ...)` |
| **NULL handling** | `NOT IN` with a `NULL` in the list → **0 rows** | `NOT EXISTS` with a `NULL` → **works correctly** |
| **Performance** | Good for small sets | Better for large sets / short-circuit |
| **Reads as** | *"is this value in that list?"* | *"does there exist a row that matches?"* |
| **Correlation** | Uncorrelated (usually) | Correlated (usually) |

### The `NOT IN` + `NULL` trap

```sql
-- ❌ If authors has any author_id = NULL (none here, but in general):
SELECT title
FROM bookstore.books
WHERE author_id NOT IN (SELECT author_id FROM bookstore.authors);
```

**What goes wrong:** if the inner query returns a `NULL`, then `author_id NOT IN (list, NULL)` evaluates to `NULL` for every row — and `WHERE` drops all `NULL` rows. **Result: 0 rows.**

**`NOT EXISTS` is safer:**

```sql
-- ✅ Works even if the subquery has NULLs
SELECT title
FROM bookstore.books b
WHERE NOT EXISTS (
    SELECT 1 FROM bookstore.authors a WHERE a.author_id = b.author_id
);
```

**`NOT EXISTS` only checks existence** — it doesn't care about `NULL` in the
inner result.

**Rule of thumb:** prefer `NOT EXISTS` over `NOT IN` when the inner query
might contain `NULL`. Use `NOT IN` only when you're confident the inner
column is `NOT NULL` (like a `PRIMARY KEY`).

---

## ⚠️ Common Pitfalls — Summary

| Pitfall | Fix |
|:---|:---|
| Scalar subquery returns >1 row | Add `LIMIT 1`, or ensure a unique constraint, or use `IN` / `EXISTS` instead |
| Subquery in `FROM` has no alias | Always add `AS alias` — Postgres requires it |
| `NOT IN` with a `NULL` in the list → 0 rows | Use `NOT EXISTS` instead |
| Correlated subquery on a big table | Rewrite as `JOIN` or window function (Lesson 17 / 20) |
| Multiple `SELECT`s in one subquery | Only one `SELECT` per subquery — no `UNION` unless wrapped |
| Correlated subquery in `SELECT` returns multiple rows | Use `LIMIT 1`, aggregate, or restructure |
| `IN` with a subquery that returns a `NULL` | Filter: `WHERE col IS NOT NULL` inside the subquery, or use `EXISTS` |
| `HAVING` references a subquery — no `GROUP BY`? | `HAVING` needs `GROUP BY` (or an aggregate in `SELECT`) |

---

## 🧠 Rule of Thumb

| Need | Use |
|:---|:---|
| Filter rows by a computed value | `WHERE x > (SELECT AVG(x) ...)` — scalar subquery |
| Filter rows by a set of values | `WHERE x IN (SELECT ...)` |
| Filter rows by "does a match exist" | `WHERE EXISTS (SELECT 1 ...)` |
| Filter rows by "no match exists" | `WHERE NOT EXISTS (SELECT 1 ...)` — safer than `NOT IN` |
| Per-row comparison to a group metric | Correlated subquery in `WHERE` |
| Add a computed column to every row | Scalar subquery in `SELECT` |
| Build a named intermediate result | Subquery in `FROM` (with `AS alias`) |
| Filter groups by a computed threshold | Subquery in `HAVING` |
| Insert from another query | `INSERT INTO ... SELECT ...` |
| Prefer for NULL safety | `EXISTS` / `NOT EXISTS` over `IN` / `NOT IN` |
| Prefer for large tables | `EXISTS` — short-circuits |
| Avoid | Correlated subqueries on large tables — use `JOIN` instead |

---

## 🧪 Run the Demo

This lesson has a matching SQL file:

📄 **`sql/13_subqueries.sql`**

It walks through every subquery position against the `bookstore` data.

### Block 1 — Scalar subquery in `WHERE`

```sql
SELECT title, price
FROM bookstore.books
WHERE price > (SELECT AVG(price) FROM bookstore.books)
ORDER BY price DESC;
```

### Block 2 — `IN` subquery

```sql
SELECT title, price
FROM bookstore.books
WHERE author_id IN (
    SELECT author_id FROM bookstore.authors WHERE country = 'USA'
)
ORDER BY title;
```

### Block 3 — `EXISTS` subquery

```sql
SELECT title
FROM bookstore.books b
WHERE EXISTS (
    SELECT 1 FROM bookstore.reviews r WHERE r.book_id = b.book_id
)
ORDER BY title;
```

### Block 4 — Subquery in `SELECT`

```sql
SELECT
    title,
    price,
    (SELECT ROUND(AVG(price), 2) FROM bookstore.books) AS avg_price
FROM bookstore.books
LIMIT 5;
```

### Block 5 — Subquery in `FROM` (derived table)

```sql
SELECT genre, avg_price
FROM (
    SELECT genre, ROUND(AVG(price), 2) AS avg_price
    FROM bookstore.books
    GROUP BY genre
) AS genre_stats
ORDER BY avg_price DESC;
```

### Block 6 — Correlated subquery

```sql
SELECT b.title, b.genre, b.price
FROM bookstore.books b
WHERE b.price > (
    SELECT AVG(b2.price)
    FROM bookstore.books b2
    WHERE b2.genre = b.genre
)
ORDER BY b.genre, b.price DESC;
```

### Block 7 — `EXISTS` correlated

```sql
SELECT title
FROM bookstore.books b
WHERE EXISTS (
    SELECT 1
    FROM bookstore.reviews r
    JOIN bookstore.customers c ON c.customer_id = r.customer_id
    WHERE r.book_id = b.book_id
      AND c.country = 'USA'
)
ORDER BY title;
```

### Block 8 — Subquery in `HAVING`

```sql
SELECT author_id, COUNT(*) AS num_books
FROM bookstore.books
GROUP BY author_id
HAVING COUNT(*) > (
    SELECT AVG(book_count)
    FROM (
        SELECT COUNT(*) AS book_count
        FROM bookstore.books
        GROUP BY author_id
    ) AS per_author
)
ORDER BY num_books DESC;
```

### Block 9 — `NOT IN` vs `NOT EXISTS`

```sql
-- NOT IN — safe here because author_id is a PRIMARY KEY (no NULLs)
SELECT title FROM bookstore.books
WHERE author_id NOT IN (
    SELECT author_id FROM bookstore.authors WHERE country = 'USA'
)
ORDER BY title;

-- NOT EXISTS — the null-safe equivalent
SELECT title FROM bookstore.books b
WHERE NOT EXISTS (
    SELECT 1 FROM bookstore.authors a
    WHERE a.author_id = b.author_id AND a.country = 'USA'
)
ORDER BY title;
```

### Block 10 — `INSERT ... SELECT`

```sql
-- Create a summary table from a query (for demo purposes)
CREATE TABLE IF NOT EXISTS bookstore.genre_summary (
    genre      VARCHAR(50),
    num_books  INT,
    avg_price  NUMERIC(8,2)
);

INSERT INTO bookstore.genre_summary (genre, num_books, avg_price)
SELECT
    genre,
    COUNT(*),
    ROUND(AVG(price), 2)
FROM bookstore.books
GROUP BY genre;

SELECT * FROM bookstore.genre_summary ORDER BY genre;

-- Clean up
-- DROP TABLE bookstore.genre_summary;
```

---

## 🧩 Concepts Introduced

- **Subquery** — a `SELECT` inside another query
- **Scalar subquery** — returns one row, one column; usable anywhere a value is valid
- **Set subquery** — returns one column, many rows; used with `IN`
- **Correlated subquery** — references the outer row; runs once per outer row
- **Subquery in `WHERE`** — filter by a computed value or set
- **Subquery in `SELECT`** — add a computed column to every row
- **Subquery in `FROM`** — derived table (must have an alias)
- **Subquery in `HAVING`** — filter groups by a computed threshold
- **`EXISTS`** — "does any row match?" — short-circuits on first match
- **`NOT EXISTS`** — "does no row match?" — null-safe alternative to `NOT IN`
- **`IN` vs `EXISTS`** — `IN` for small sets, `EXISTS` for large sets; `NOT EXISTS` is NULL-safe
- **`NOT IN` + `NULL` trap** — a `NULL` in the list makes the result 0 rows
- **`INSERT ... SELECT`** — feed a query's result into a table

---

## ➡️ Next

**`17_Joins.md`** — the real workhorse of SQL. You'll learn `INNER`, `LEFT`,
`RIGHT`, `FULL`, `CROSS`, and `SELF` joins — and how to combine rows across
tables instead of just filtering them.
