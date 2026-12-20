# 16. Subqueries

> **Prerequisite:** `phase2_query_power/15_Functions.md` — you can reshape values with string, numeric, and date functions.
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

### Visual — the inner query runs FIRST

```
    Query:  SELECT title FROM books WHERE price > (SELECT AVG(price) FROM books);

    STEP 1 — inner query executes first, produces ONE value
    ┌──────────────────────────────────────────────────┐
    │ SELECT AVG(price) FROM bookstore.books           │
    │ → 17.80                                          │
    └──────────────────────────────────────────────────┘
                            │
                            │ the value 17.80 is passed
                            ▼
    STEP 2 — outer query runs, using 17.80 as a literal
    ┌──────────────────────────────────────────────────┐
    │ SELECT title FROM bookstore.books                │
    │ WHERE price > 17.80                              │
    └──────────────────────────────────────────────────┘
                            │
                            ▼
    RESULT — books priced above 17.80

    ┌──────────────────┬────────┐
    │ title            │ price  │
    ├──────────────────┼────────┤
    │ Sapiens          │ 25.99  │  ← 25.99 > 17.80 ✅
    │ Homo Deus        │ 26.50  │  ← 26.50 > 17.80 ✅
    │ 1984             │ 18.99  │  ← 18.99 > 17.80 ✅
    │ Animal Farm      │ 12.50  │  ← 12.50 > 17.80 ❌ excluded
    └──────────────────┴────────┘
```

**The mental model:** a subquery is an **expression** that produces a value — just like `42` or `'hello'`. You can use it anywhere a value is valid: in `WHERE`, in `SELECT`, in `FROM`, in `HAVING`.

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

### Visual — the four positions at a glance

```
    SELECT  ← can hold a subquery (scalar, per row)
      │
    FROM    ← can hold a subquery (derived table)
      │
    WHERE   ← can hold a subquery (scalar or set)
      │
    GROUP BY ...
    HAVING  ← can hold a subquery (scalar threshold)
      │
    ORDER BY ...
```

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

### Visual — scalar subquery: one row, one column

```
    ❌ WRONG: subquery returns multiple rows → ERROR

    SELECT title FROM books
    WHERE price > (SELECT price FROM books)         -- returns 25 values!
                    │
                    └── ERROR: more than one row returned by a subquery

    ✅ CORRECT: subquery returns ONE value

    SELECT title FROM books
    WHERE price > (SELECT AVG(price) FROM books)    -- returns ONE value: 17.80
                    │
                    └── 17.80 — a single number, usable as a literal
```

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

### Visual — IN subquery: a list of values

```
    STEP 1 — inner query produces a LIST of author_ids

    ┌─────────────────────────────────────────────┐
    │ SELECT author_id FROM authors               │
    │ WHERE country = 'USA'                       │
    │ → { 4, 9, 11, 14 }   ← a SET of IDs         │
    └─────────────────────────────────────────────┘
                          │
                          ▼
    STEP 2 — outer query checks: is author_id in {4, 9, 11, 14}?

    ┌─────────────────────────────────────────────┐
    │ SELECT title FROM books                     │
    │ WHERE author_id IN (4, 9, 11, 14)           │
    └─────────────────────────────────────────────┘
                          │
                          ▼
    RESULT — books by those authors
    (book with author_id=4 → ✅
     book with author_id=2 → ❌ excluded)
```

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

### Visual — EXISTS: per-row check

```
    For EACH outer book b, the inner query runs with that book's id:

    Outer: book 1 ("1984")          Inner: SELECT 1 FROM reviews WHERE book_id = 1
                                    → 4 rows → EXISTS = TRUE → 1984 included ✅

    Outer: book 2 ("Animal Farm")   Inner: SELECT 1 FROM reviews WHERE book_id = 2
                                    → 1 row  → EXISTS = TRUE → Animal Farm included ✅

    Outer: book 25 ("No Country")   Inner: SELECT 1 FROM reviews WHERE book_id = 25
                                    → 1 row  → EXISTS = TRUE → included ✅

    ⚠ KEY INSIGHT: EXISTS does NOT care WHAT the inner returns — only WHETHER
    it returns anything at all. SELECT 1, SELECT *, SELECT r.review_id — all identical.
```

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

### Visual — the same value stamped onto every row

```
    STEP 1 — inner query runs ONCE, produces ONE value

    ┌─────────────────────────────────────────────┐
    │ SELECT ROUND(AVG(price), 2) FROM books      │
    │ → 17.80                                     │
    └─────────────────────────────────────────────┘
                          │
                          ▼
    STEP 2 — the value is added as a column to every row

    ┌──────────────────┬────────┬───────────┐
    │ title            │ price  │ avg_price │
    ├──────────────────┼────────┼───────────┤
    │ 1984             │ 18.99  │ 17.80     │  ← same 17.80 on every row
    │ Animal Farm      │ 12.50  │ 17.80     │  ← same
    │ Pride & Prej.    │ 14.99  │ 17.80     │  ← same
    │ Sense & Sens.    │ 13.75  │ 17.80     │  ← same
    │ Sapiens          │ 25.99  │ 17.80     │  ← same
    └──────────────────┴────────┴───────────┘
                                        ↑
                        this column is the subquery result,
                        repeated on every row
```

**Why useful:** now you can compare — `price > avg_price` tells you "is this book above average?" — without a second query or a JOIN.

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

### Visual — the derived table is a named temporary table

```
    STEP 1 — inner query produces a virtual table

    ┌─────────────────────────────┐
    │ SELECT genre, ROUND(AVG(price),2) │
    │ FROM books GROUP BY genre         │
    │ → genre | avg_price               │
    └─────────────────────────────┘
                    │
                    │  "AS genre_stats" — names this virtual table
                    ▼
    ┌──────────────────────────────────────────┐
    │ genre_stats (temporary — exists only     │
    │              for this query)             │
    ├────────────────────┬─────────────────────┤
    │ genre              │ avg_price           │
    ├────────────────────┼─────────────────────┤
    │ Dystopian          │ 17.75               │
    │ Non-fiction        │ 26.25               │
    │ Sci-Fi             │ 19.33               │
    │ …                  │ …                   │
    └────────────────────┴─────────────────────┘
                    │
                    │  outer query queries this virtual table
                    ▼
    STEP 2 — outer query: SELECT ... FROM genre_stats ORDER BY avg_price DESC

    ┌────────────────────┬───────────┐
    │ genre              │ avg_price │
    ├────────────────────┼───────────┤
    │ Non-fiction        │ 26.25     │  ← sorted descending
    │ Philosophical      │ 24.99     │
    │ Psychological      │ 22.50     │
    │ Magical Realism    │ 20.99     │
    │ …                  │ …         │
    └────────────────────┴───────────┘
```

**The mental model:** the derived table is **a temporary table that exists only for the duration of this query**. Like a staging area — the inner query computes, the outer query reads.

### Visual — WHY you'd use a derived table

```
    ❌ This FAILS — you can't filter on an alias in WHERE

    SELECT genre, ROUND(AVG(price), 2) AS avg_price
    FROM books
    WHERE avg_price > 20        ← ERROR: column "avg_price" does not exist
    GROUP BY genre;

    ✅ The fix: wrap the query, filter on the OUTER query's WHERE

    SELECT genre, avg_price
    FROM (
        SELECT genre, ROUND(AVG(price), 2) AS avg_price
        FROM books
        GROUP BY genre
    ) AS genre_stats
    WHERE avg_price > 20        ← now avg_price is a COLUMN of the derived table
    ORDER BY avg_price DESC;
```

**The killer use case:** `WHERE` cannot reference `SELECT` aliases — `WHERE` runs before `SELECT`. But `WHERE` on the **outer** query CAN reference **columns** of the derived table. That's what the derived table buys you.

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

### Visual — THIS IS THE KEY DIAGRAM

```
    CORRELATED SUBQUERY: inner query runs ONCE PER OUTER ROW

    Outer row 1:  1984 (genre=Dystopian, price=18.99)
       │
       └──▶ inner query runs with b.genre = 'Dystopian':
            SELECT AVG(price) FROM books WHERE genre = 'Dystopian'
            → 17.745
       │
       └──▶ 18.99 > 17.745? → TRUE → 1984 included ✅

    Outer row 2:  Handmaid's Tale (genre=Dystopian, price=16.50)
       │
       └──▶ inner query runs AGAIN with b.genre = 'Dystopian':
            SELECT AVG(price) FROM books WHERE genre = 'Dystopian'
            → 17.745
       │
       └──▶ 16.50 > 17.745? → FALSE → excluded ❌

    Outer row 3:  Sapiens (genre=Non-fiction, price=25.99)
       │
       └──▶ inner query runs AGAIN with b.genre = 'Non-fiction':
            SELECT AVG(price) FROM books WHERE genre = 'Non-fiction'
            → 26.245                     ← DIFFERENT average!
       │
       └──▶ 25.99 > 26.245? → FALSE → excluded ❌

    Outer row 4:  Homo Deus (genre=Non-fiction, price=26.50)
       │
       └──▶ inner query runs AGAIN with b.genre = 'Non-fiction':
            SELECT AVG(price) FROM books WHERE genre = 'Non-fiction'
            → 26.245
       │
       └──▶ 26.50 > 26.245? → TRUE → included ✅

    ⚠ THE SUBQUERY RESULT IS DIFFERENT FOR EACH OUTER ROW.
    That's what "correlated" means — the inner query DEPENDS on the outer row.
```

**Contrast with a scalar subquery:**

| Type | Inner query runs | Depends on outer row? |
|:---|:---|:---|
| **Scalar** | Once | ❌ No |
| **Correlated** | Once **per outer row** | ✅ Yes |

### Visual — scalar vs correlated, side by side

```
    SCALAR (uncorrelated)                        CORRELATED
    ════════════════════════                     ════════════════════════

    SELECT title, price FROM books               SELECT b.title FROM books b
    WHERE price > (                              WHERE b.price > (
      SELECT AVG(price) FROM books    ← ONCE        SELECT AVG(price) FROM books b2
    );                                              WHERE b2.genre = b.genre  ← PER ROW
                                                 );

    Inner runs: 1 time                           Inner runs: N times (one per book)

    Result same for every row?                   Result different per row?
    YES — one global average                     YES — each row's own genre average

    ┌───────────┐                                ┌───────────┐
    │ avg=17.80 │                                │ avg=Dystopian=17.75 │
    │ (for ALL  │                                │ avg=Sci-Fi=19.33    │
    │  rows)    │                                │ avg=Non-fiction=26.25│
    └───────────┘                                └─────────────────────┘
                                                 (different per row!)
```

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

### Visual — EXISTS stops at the first match

```
    For EACH outer book b, check "does at least one USA customer review exist?"

    Outer: 1984 (book_id=1)
       │
       └──▶ inner query looks for: reviews WHERE book_id=1 AND country='USA'
            ├── review 1: customer 1 (USA) ✅ → EXISTS short-circuits → TRUE
            │   (never checks reviews 2, 3, 4 — stops at first match!)
            │
            └── 1984 included ✅

    Outer: book with NO USA reviews
       │
       └──▶ inner query looks through all reviews for book_id
            ├── review: customer 11 (UK) — country≠USA → skip
            ├── review: customer 15 (Japan) — country≠USA → skip
            ├── ... none match ...
            └── 0 matches → EXISTS = FALSE → book excluded ❌

    ⚠ Short-circuit: EXISTS returns TRUE the MOMENT it finds one row.
      That's why it's often faster than IN for large sets.
```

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

### Visual — three levels of nesting, inside-out

```
    Query structure (innermost → outermost):

    LEVEL 3 (innermost):  SELECT COUNT(*) AS book_count
                          FROM books GROUP BY author_id
                          → per-author book counts: {2, 1, 2, 2, 3, ...}

    LEVEL 2 (middle):     SELECT AVG(book_count) FROM (LEVEL 3) AS per_author
                          → one number: 1.67 (average books per author)

    LEVEL 1 (outer):      SELECT author_id, COUNT(*)
                          FROM books GROUP BY author_id
                          HAVING COUNT(*) > 1.67
                          → authors with MORE than 1.67 books (= 2+)

    EXECUTION ORDER — inside-out:

    ┌────────────────────────────────────────────────┐
    │ 1. Compute per-author counts (innermost)       │
    │    {Orwell: 2, Austen: 2, Murakami: 2, ...}    │
    └────────────────────────────────────────────────┘
                        │
                        ▼
    ┌────────────────────────────────────────────────┐
    │ 2. Average those counts → 1.67                 │
    └────────────────────────────────────────────────┘
                        │
                        ▼
    ┌────────────────────────────────────────────────┐
    │ 3. Outer GROUP BY → for each author, count     │
    │    Keep only authors where count > 1.67         │
    └────────────────────────────────────────────────┘
                        │
                        ▼
    RESULT: authors with 2+ books
    ┌───────────┬────────────┐
    │ author_id │ num_books  │
    ├───────────┼────────────┤
    │ 1         │ 2          │  ← Orwell: 2 > 1.67 ✅
    │ 2         │ 2          │  ← Austen: 2 > 1.67 ✅
    │ 5         │ 2          │  ← Murakami: 2 > 1.67 ✅
    │ 7         │ 2          │  ← Dostoevsky: 2 > 1.67 ✅
    │ …         │ …          │
    └───────────┴────────────┘
```

**Key point:** `HAVING` can't reference a subquery directly in the `SELECT` list — but it **can** reference a subquery in its own `HAVING` condition. That's what makes this work.

### Visual — WHERE vs HAVING with a subquery

```
    WHERE  — filters ROWS      (before grouping)
    HAVING — filters GROUPS    (after grouping)

    ┌──────────────────────────────────────────────────────┐
    │ FROM books                                            │
    │   │                                                    │
    │   ▼                                                    │
    │ WHERE  ← subquery here filters ROWS  (e.g. price > 15)│
    │   │                                                    │
    │   ▼                                                    │
    │ GROUP BY author_id                                     │
    │   │                                                    │
    │   ▼                                                    │
    │ HAVING  ← subquery here filters GROUPS (e.g. COUNT > avg)│
    │   │                                                    │
    │   ▼                                                    │
    │ SELECT ...                                             │
    └──────────────────────────────────────────────────────┘

    The HAVING subquery compares an AGGREGATE (COUNT(*)) against
    a computed threshold (AVG of counts) — only HAVING can do that.
```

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

### Visual — IN vs EXISTS mental model

```
    IN — "is x in this LIST?"              EXISTS — "does a row exist?"

    ┌─────────────────────────┐             ┌─────────────────────────┐
    │ x IN (a, b, c)          │             │ EXISTS (                │
    │                         │             │   SELECT 1 FROM t       │
    │ x = a? → true           │             │   WHERE t.k = x         │
    │ x = b? → true           │             │ )                       │
    │ x = c? → true           │             │                         │
    │ else → false            │             │ does ANY row match?     │
    │                         │             │ → true / false          │
    └─────────────────────────┘             └─────────────────────────┘

    "Is this value among those values?"    "Is there at least one row
                                            whose key equals this?"
```

### The `NOT IN` + `NULL` trap

```sql
-- ❌ If authors has any author_id = NULL (none here, but in general):
SELECT title
FROM bookstore.books
WHERE author_id NOT IN (SELECT author_id FROM bookstore.authors);
```

**What goes wrong:** if the inner query returns a `NULL`, then `author_id NOT IN (list, NULL)` evaluates to `NULL` for every row — and `WHERE` drops all `NULL` rows. **Result: 0 rows.**

### Visual — why NULL poisons NOT IN

```
    Suppose authors table has author_ids: {1, 2, 3, NULL}

    Inner query returns: {1, 2, 3, NULL}

    Now check book with author_id = 4:
      4 NOT IN (1, 2, 3, NULL)
      → 4≠1 AND 4≠2 AND 4≠3 AND 4≠NULL
      → TRUE AND TRUE AND TRUE AND NULL
      → NULL          ← NOT TRUE!  WHERE drops it

    Now check book with author_id = 1:
      1 NOT IN (1, 2, 3, NULL)
      → 1≠1 → FALSE → short-circuits to FALSE
      → FALSE         ← also dropped

    Now check book with author_id = 2:
      2 NOT IN (1, 2, 3, NULL)
      → 2≠1 AND 2≠2 → FALSE → short-circuits
      → FALSE

    RESULT: EVERY book evaluated to NULL or FALSE → 0 rows returned ❌

    ⚠ The NULL in the list makes NOT IN ALWAYS false or NULL — never true.
      So NOT IN returns NOTHING. This is the #1 "NOT IN returns 0 rows" bug.
```

**`NOT EXISTS` is safer:**

```sql
-- ✅ Works even if the subquery has NULLs
SELECT title
FROM bookstore.books b
WHERE NOT EXISTS (
    SELECT 1 FROM bookstore.authors a WHERE a.author_id = b.author_id
);
```

### Visual — NOT EXISTS handles NULLs fine

```
    NOT EXISTS (SELECT 1 FROM authors a WHERE a.author_id = b.author_id)

    For book with author_id = 4:
      Does a row exist with a.author_id = 4?
      Look through authors {1, 2, 3, NULL}:
        author_id=1? No. author_id=2? No. author_id=3? No. author_id=NULL?
        NULL = 4 → NULL (unknown) → not a match
      → No match → NOT EXISTS = TRUE → book INCLUDED ✅

    For book with author_id = 1:
      Does a row exist with a.author_id = 1?
      Yes (author_id=1) → EXISTS = TRUE → NOT EXISTS = FALSE → excluded
      ✅ Correct

    ⚠ NOT EXISTS doesn't compare against a list — it asks "does a matching
      row exist?" NULL author_ids simply don't match, but they don't poison
      the result the way NOT IN does.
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

**`phase2_query_power/17_Joins.md`** — the real workhorse of SQL. You'll learn `INNER`, `LEFT`,
`RIGHT`, `FULL`, `CROSS`, and `SELF` joins — and how to combine rows across
tables instead of just filtering them.
