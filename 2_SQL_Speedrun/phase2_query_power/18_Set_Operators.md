# 18. Set Operators

> **Prerequisite:** `phase2_query_power/17_Joins.md` — you can combine tables side by side.
> This lesson stacks query results vertically.

---

## 🎯 What Are Set Operators?

A **set operator** combines the **results of two queries** into one result set.

```sql
SELECT title FROM bookstore.books WHERE genre = 'Sci-Fi'
UNION
SELECT title FROM bookstore.books WHERE price > 20;
```

Two `SELECT`s, one output. Rows from both queries are **stacked vertically** —
not placed side by side (that's what joins do).

**Think of it as:** *"run query A, run query B, then combine their row sets."*

---

## 📖 The Three Set Operators

| Operator | Meaning |
|:---|:---|
| **`UNION`** | All rows from both queries, **duplicates removed** |
| **`UNION ALL`** | All rows from both queries, **duplicates kept** |
| **`INTERSECT`** | Only rows that appear in **both** queries |
| **`EXCEPT`** | Rows in the **first** query but not the **second** |

Each operator takes two `SELECT` statements and produces one result.

---

## 1. The Rules — What Both Queries Must Share

Set operators have strict rules:

1. **Same number of columns** in both `SELECT`s
2. **Compatible data types** — column 1 of query A must match column 1 of query B, etc. (Postgres is lenient — `INT` + `BIGINT` works — but `TEXT` + `INT` won't)
3. **Column names come from the first `SELECT`** — the second `SELECT`'s aliases are ignored
4. **Order of rows is not guaranteed** — add `ORDER BY` at the end if you need it (applies to the combined result)

### Example — valid

```sql
SELECT title, price FROM bookstore.books WHERE genre = 'Sci-Fi'
UNION
SELECT title, price FROM bookstore.books WHERE genre = 'Dystopian';
```

Both `SELECT`s have 2 columns: `(VARCHAR, NUMERIC)`. Types match. Column names come from the first query — `title`, `price`.

### Example — invalid

```sql
-- ❌ Different column counts
SELECT title FROM bookstore.books
UNION
SELECT title, price FROM bookstore.books;
```

Postgres errors: *"each UNION query must have the same number of columns."*

---

## 2. `UNION` — Combine, Remove Duplicates

```sql
SELECT title FROM bookstore.books WHERE genre = 'Sci-Fi'
UNION
SELECT title FROM bookstore.books WHERE genre = 'Dystopian'
ORDER BY title;
```

**What it does:** returns every title that is either Sci-Fi or Dystopian — **once**. If a book appeared in both queries (impossible here since a book has one genre, but hypothetically), it would show up **once**.

**`UNION` deduplicates** — it compares **full rows** (all columns), and drops exact duplicates.

### Why `UNION` removes duplicates

`UNION` treats the two result sets as **mathematical sets** — sets have no duplicates. So after combining, Postgres **sorts and deduplicates**.

**That has a cost:** deduplication requires comparing every row against every other row. On large result sets, **`UNION` is significantly slower than `UNION ALL`**.

---

## 3. `UNION ALL` — Combine, Keep Duplicates

```sql
SELECT title FROM bookstore.books WHERE genre = 'Sci-Fi'
UNION ALL
SELECT title FROM bookstore.books WHERE genre = 'Dystopian'
ORDER BY title;
```

**What it does:** returns **every row from both queries** — **without deduplication**.

**When to use:** when you **know** there are no duplicates (e.g. the two `WHERE` clauses are mutually exclusive), or when duplicates are **intentional** (e.g. `UNION ALL` of "Sales this year" + "Sales last year" — both counts matter even if amounts match).

### Performance

| Operator | Deduplication | Speed |
|:---|:---|:---|
| **`UNION`** | Yes (sort + remove) | Slower — especially on large results |
| **`UNION ALL`** | No | Faster — just append |

**Rule of thumb:** use **`UNION ALL` by default** and switch to `UNION` only when you **actually need deduplication**. This is one of the most common performance wins.

---

## 4. `INTERSECT` — Rows in Both Queries

```sql
-- Books priced above average AND rated 5 stars
SELECT b.title
FROM bookstore.books b
WHERE b.price > (SELECT AVG(price) FROM bookstore.books)
INTERSECT
SELECT b.title
FROM bookstore.books b
JOIN bookstore.reviews r ON r.book_id = b.book_id
WHERE r.rating = 5
ORDER BY title;
```

**What it does:** returns titles that appear in **both** queries — i.e. books that are **both** above average in price **and** have a 5-star review.

**`INTERSECT` deduplicates** — same as `UNION`. Each book appears **once** even if multiple reviews are 5-star.

**`INTERSECT ALL`** — Postgres 15+ supports keeping duplicates. Rarely used.

### When to use

`INTERSECT` is a **clean way to express "AND"** across two queries:

- *"Books in genre X **and** authored by someone in country Y"* — but joining is usually cleaner
- *"Customers who placed an order **and** left a review"* — `INTERSECT` on `customer_id`s

**Rule of thumb:** `INTERSECT` is less common than `UNION` — but useful when both queries produce comparable sets and you want the overlap.

---

## 5. `EXCEPT` — Rows in First But Not Second

```sql
-- Books above average price that do NOT have a 5-star review
SELECT b.title
FROM bookstore.books b
WHERE b.price > (SELECT AVG(price) FROM bookstore.books)
EXCEPT
SELECT b.title
FROM bookstore.books b
JOIN bookstore.reviews r ON r.book_id = b.book_id
WHERE r.rating = 5
ORDER BY title;
```

**What it does:** returns titles from the **first** query that do **not** appear in the **second**.

**Direction matters:** `A EXCEPT B` ≠ `B EXCEPT A`.

- `A EXCEPT B` = rows in A but not in B
- `B EXCEPT A` = rows in B but not in A

**`EXCEPT` deduplicates** — same as `UNION` and `INTERSECT`.

### When to use

`EXCEPT` is the **anti-join in set-operator form**:

- *"Customers who placed an order but never left a review"*
- *"Products in the catalog but never ordered"*

You saw the anti-join in Lesson 17 via `LEFT JOIN ... WHERE right.id IS NULL` and `NOT EXISTS`. **`EXCEPT` is often the cleanest version** — because it reads exactly like the requirement.

**Caveat:** `EXCEPT` compares **full rows** — all columns. If you `SELECT customer_id, first_name`, `EXCEPT` will consider a customer different if any column differs. If you only want to compare on one column:

```sql
-- ✅ Compare only on customer_id
SELECT customer_id FROM bookstore.customers
EXCEPT
SELECT customer_id FROM bookstore.reviews;

-- ❌ Compares all columns — may not give the answer you want
SELECT customer_id, first_name FROM bookstore.customers
EXCEPT
SELECT customer_id, first_name FROM bookstore.reviews;
```

**Rule of thumb:** `EXCEPT` compares **whole rows**. `SELECT` only the columns you want to compare.

---

## 6. `ORDER BY` and `LIMIT` With Set Operators

`ORDER BY` applies to the **whole combined result**, and goes at the **end**, after the last `SELECT`:

```sql
SELECT title FROM bookstore.books WHERE genre = 'Sci-Fi'
UNION
SELECT title FROM bookstore.books WHERE genre = 'Dystopian'
ORDER BY title
LIMIT 5;
```

**What it does:** combine both queries, sort the result by `title`, take the first 5.

**Rules:**

- You **can't** put `ORDER BY` on the first `SELECT` — it has no meaning (order applies after combining)
- You **can** wrap the whole thing in a subquery if you want to sort inside:

```sql
SELECT *
FROM (
    SELECT title FROM bookstore.books WHERE genre = 'Sci-Fi'
    UNION
    SELECT title FROM bookstore.books WHERE genre = 'Dystopian'
) AS combined
ORDER BY title;
```

**But that's redundant** — just put `ORDER BY` at the end.

**`LIMIT`** — same pattern: applies to the combined result, goes at the end.

---

## 7. `UNION` vs `JOIN` — When to Use Which

| | `JOIN` | `UNION` |
|:---|:---|:---|
| **Direction** | Side by side (adds **columns**) | Vertically (adds **rows**) |
| **Relationship** | Same row, related tables | Different rows, same schema |
| **Use when** | *"I want to see X alongside Y"* | *"I want X rows, plus Y rows"* |
| **Example** | Books + author name | Books from genre A + books from genre B |

### Concrete comparison

**Join:**
```sql
-- One row per book, with its author
SELECT b.title, a.last_name
FROM bookstore.books b
JOIN bookstore.authors a ON a.author_id = b.author_id;
```
→ 25 rows, columns: `title`, `last_name`

**Union:**
```sql
-- Sci-Fi titles plus Dystopian titles
SELECT title FROM bookstore.books WHERE genre = 'Sci-Fi'
UNION
SELECT title FROM bookstore.books WHERE genre = 'Dystopian';
```
→ ~5 rows (Sci-Fi + Dystopian), column: `title`

**They answer different questions.** Join = "pair columns from different tables."
Union = "stack row sets from different queries."

---

## 8. `UNION` With `CASE` — A Real Pattern

Sometimes you have **two different filters** over the **same table**, and you want to tag the rows:

```sql
SELECT 'Sci-Fi' AS category, title FROM bookstore.books WHERE genre = 'Sci-Fi'
UNION ALL
SELECT 'Dystopian' AS category, title FROM bookstore.books WHERE genre = 'Dystopian'
ORDER BY category, title;
```

**What it does:** one result with a `category` column telling you which query each row came from.

**Why `UNION ALL`:** the two queries are **mutually exclusive** (a book has one genre). No duplicates possible.

**Alternative** using `CASE` in one query:

```sql
SELECT genre AS category, title
FROM bookstore.books
WHERE genre IN ('Sci-Fi', 'Dystopian')
ORDER BY category, title;
```

**Simpler.** But the `UNION ALL` version scales — you can combine **arbitrarily many** categories, each with its own `WHERE` condition.

---

## 9. `EXCEPT` — The Anti-Join Pattern

Let me show the same problem from three angles you've seen already:

**Goal:** *"customers who have never ordered."*

### Method 1 — `LEFT JOIN ... IS NULL` (Lesson 17)

```sql
SELECT c.customer_id, c.first_name
FROM bookstore.customers c
LEFT JOIN bookstore.orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;
```

### Method 2 — `NOT EXISTS` (Lesson 16)

```sql
SELECT c.customer_id, c.first_name
FROM bookstore.customers c
WHERE NOT EXISTS (
    SELECT 1 FROM bookstore.orders o WHERE o.customer_id = c.customer_id
);
```

### Method 3 — `EXCEPT` (this lesson)

```sql
SELECT customer_id, first_name FROM bookstore.customers
EXCEPT
SELECT c.customer_id, c.first_name
FROM bookstore.customers c
JOIN bookstore.orders o ON c.customer_id = o.customer_id;
```

**All three give the same answer.** The `EXCEPT` version reads most naturally — *"customers minus customers-who-ordered"* — but requires duplicating the `customer_id, first_name` column list.

**In `bookstore_db`:** all 20 customers have ordered, so **all three queries return 0 rows**. The queries are correct — the data just has no zero-order customer.

**Rule of thumb:** use whichever reads clearer for the requirement. `EXCEPT` is often the most direct translation of *"A minus B"*, but the column list duplication can be a hassle when you want many columns.

---

## 10. Set Operator Precedence

When you mix set operators, **`INTERSECT` has higher precedence than `UNION` and `EXCEPT`** (SQL standard):

```sql
-- Postgres evaluates INTERSECT first, then UNION
SELECT ... UNION SELECT ... INTERSECT SELECT ...
-- is parsed as:
SELECT ... UNION (SELECT ... INTERSECT SELECT ...)
```

**Same as `AND` > `OR` from Lesson 9.** If you're mixing, **use parentheses**:

```sql
(SELECT title FROM bookstore.books WHERE genre = 'Sci-Fi')
UNION
(SELECT title FROM bookstore.books WHERE genre = 'Dystopian')
EXCEPT
(SELECT title FROM bookstore.books WHERE price > 30);
```

Now the order is explicit.

**Rule of thumb:** if you're mixing `UNION` / `INTERSECT` / `EXCEPT`, add parentheses. Same logic as "parenthesize `AND`/`OR`" from Lesson 9.

---

## 📖 Set Operators Cheat Sheet

| Operator | Keeps | Removes duplicates? | Read as |
|:---|:---|:---|:---|
| `UNION` | All rows from both | ✅ Yes | *"A **or** B, each once"* |
| `UNION ALL` | All rows from both | ❌ No | *"A **plus** B, as-is"* |
| `INTERSECT` | Rows in both | ✅ Yes | *"A **and** B"* |
| `EXCEPT` | Rows in first, not second | ✅ Yes | *"A **minus** B"* |

---

## ⚠️ Common Pitfalls — Summary

| Pitfall | Fix |
|:---|:---|
| `UNION` when `UNION ALL` would do → slow | Use `UNION ALL` unless you actually need dedup |
| Different column counts in the two `SELECT`s | Both must have the same number of columns |
| Incompatible types (e.g. `TEXT` + `INT`) | Cast one side: `SELECT x::TEXT ...` |
| Different column names — expecting both to appear | Column names come from the **first** `SELECT`; alias both sides the same |
| `ORDER BY` on the first `SELECT` | Move `ORDER BY` to the end — it applies to the combined result |
| `EXCEPT` with too many columns → wrong result | `SELECT` only the columns you want to compare |
| `EXCEPT` direction reversed | `A EXCEPT B` ≠ `B EXCEPT A` — check which one you want |
| `INTERSECT` / `UNION` precedence surprise | Add parentheses if you're mixing operators |
| `UNION` removes duplicates of the **whole row** | If you want to dedupe on one column, `SELECT` fewer columns or use `DISTINCT ON` |
| Comparing VARCHAR lengths — strict match needed | `UNION` compares full string values — `'a'` = `'a '` = `FALSE` (trailing spaces differ) |

---

## 🧠 Rule of Thumb

| Need | Use |
|:---|:---|
| Combine two result sets, each row once | `UNION` |
| Combine two result sets, keep duplicates | `UNION ALL` — **default choice** |
| Only rows that appear in both | `INTERSECT` |
| Rows in first but not second | `EXCEPT` |
| Anti-join in set-operator form | `EXCEPT` (or `NOT EXISTS` / `LEFT JOIN IS NULL` — all equivalent) |
| Same schema, different filters, want all rows | `UNION ALL` |
| Tag source of each row | `'label' AS src` in each `SELECT`, `UNION ALL` |
| Performance-first | `UNION ALL` — never `UNION` unless you need dedup |
| Column names | Come from first `SELECT` — alias both sides the same |
| Ordering | `ORDER BY` at the end, after the last `SELECT` |
| Mixing operators | Add parentheses — `INTERSECT` binds tighter than `UNION` / `EXCEPT` |
| Type mismatch | Cast one side with `::TYPE` |

---

## 🧪 Run the Demo

This lesson has a matching SQL file:

📄 **`sql/15_set_operators.sql`**

### Block 1 — `UNION`

```sql
SELECT title FROM bookstore.books WHERE genre = 'Sci-Fi'
UNION
SELECT title FROM bookstore.books WHERE genre = 'Dystopian'
ORDER BY title;
```

### Block 2 — `UNION ALL`

```sql
SELECT title FROM bookstore.books WHERE genre = 'Sci-Fi'
UNION ALL
SELECT title FROM bookstore.books WHERE genre = 'Dystopian'
ORDER BY title;
```

### Block 3 — `INTERSECT`

```sql
SELECT b.title
FROM bookstore.books b
WHERE b.price > (SELECT AVG(price) FROM bookstore.books)
INTERSECT
SELECT b.title
FROM bookstore.books b
JOIN bookstore.reviews r ON r.book_id = b.book_id
WHERE r.rating = 5
ORDER BY title;
```

### Block 4 — `EXCEPT`

```sql
SELECT b.title
FROM bookstore.books b
WHERE b.price > (SELECT AVG(price) FROM bookstore.books)
EXCEPT
SELECT b.title
FROM bookstore.books b
JOIN bookstore.reviews r ON r.book_id = b.book_id
WHERE r.rating = 5
ORDER BY title;
```

### Block 5 — `UNION ALL` + label column

```sql
SELECT 'Sci-Fi' AS category, title FROM bookstore.books WHERE genre = 'Sci-Fi'
UNION ALL
SELECT 'Dystopian' AS category, title FROM bookstore.books WHERE genre = 'Dystopian'
ORDER BY category, title;
```

### Block 6 — `EXCEPT` as anti-join

```sql
-- Customers who have never ordered
SELECT customer_id, first_name FROM bookstore.customers
EXCEPT
SELECT c.customer_id, c.first_name
FROM bookstore.customers c
JOIN bookstore.orders o ON c.customer_id = o.customer_id;
```

### Block 7 — `ORDER BY` at the end

```sql
SELECT title, price FROM bookstore.books WHERE genre = 'Sci-Fi'
UNION ALL
SELECT title, price FROM bookstore.books WHERE genre = 'Dystopian'
ORDER BY price DESC, title
LIMIT 5;
```

### Block 8 — Precedence with parentheses

```sql
(SELECT title FROM bookstore.books WHERE genre = 'Sci-Fi')
UNION
(SELECT title FROM bookstore.books WHERE genre = 'Dystopian')
EXCEPT
(SELECT title FROM bookstore.books WHERE price > 30)
ORDER BY title;
```

---

## 🧩 Concepts Introduced

- **Set operator** — combines the **results** of two `SELECT` statements
- **`UNION`** — all rows from both queries, duplicates **removed**
- **`UNION ALL`** — all rows from both queries, duplicates **kept** — the fast default
- **`INTERSECT`** — only rows that appear in **both** queries
- **`EXCEPT`** — rows in the **first** query but not the **second** — the set-operator anti-join
- **Column count and type must match** — both `SELECT`s must have the same shape
- **Column names come from the first query** — the second `SELECT`'s aliases are ignored
- **`ORDER BY` goes at the end** — it sorts the combined result, not individual queries
- **`UNION` deduplicates whole rows** — not single columns
- **`EXCEPT` compares whole rows** — `SELECT` only the columns you want to compare
- **Precedence** — `INTERSECT` binds tighter than `UNION` / `EXCEPT`; parenthesize when mixing
- **Set operators vs joins** — set operators stack **rows**, joins add **columns**

---

## ➡️ Next

**`phase2_query_power/19_CTEs.md`** — Common Table Expressions. You'll learn to name intermediate
query results with `WITH`, break complex queries into readable steps, and
write recursive queries for hierarchies.
```

---

## 📄 `sql/15_set_operators.sql`

```sql
-- ============================================================
-- 15 — Set Operators
-- UNION | UNION ALL | INTERSECT | EXCEPT
-- Prereq: 10_phase1_setup.sql must have been run
-- Database: bookstore_db
-- ============================================================

-- ── Block 1 — UNION ────────────────────────────────────────
-- Combine Sci-Fi and Dystopian titles (duplicates removed — none here)

SELECT title FROM bookstore.books WHERE genre = 'Sci-Fi'
UNION
SELECT title FROM bookstore.books WHERE genre = 'Dystopian'
ORDER BY title;

-- ── Block 2 — UNION ALL ────────────────────────────────────
-- Same, but keep all rows (faster, no deduplication)

SELECT title FROM bookstore.books WHERE genre = 'Sci-Fi'
UNION ALL
SELECT title FROM bookstore.books WHERE genre = 'Dystopian'
ORDER BY title;

-- ── Block 3 — INTERSECT ────────────────────────────────────
-- Books above average price AND rated 5 stars

SELECT b.title
FROM bookstore.books b
WHERE b.price > (SELECT AVG(price) FROM bookstore.books)
INTERSECT
SELECT b.title
FROM bookstore.books b
JOIN bookstore.reviews r ON r.book_id = b.book_id
WHERE r.rating = 5
ORDER BY title;

-- ── Block 4 — EXCEPT ───────────────────────────────────────
-- Books above average price that do NOT have a 5-star review

SELECT b.title
FROM bookstore.books b
WHERE b.price > (SELECT AVG(price) FROM bookstore.books)
EXCEPT
SELECT b.title
FROM bookstore.books b
JOIN bookstore.reviews r ON r.book_id = b.book_id
WHERE r.rating = 5
ORDER BY title;

-- ── Block 5 — UNION ALL + label column ─────────────────────
-- Tag the source of each row

SELECT 'Sci-Fi' AS category, title FROM bookstore.books WHERE genre = 'Sci-Fi'
UNION ALL
SELECT 'Dystopian' AS category, title FROM bookstore.books WHERE genre = 'Dystopian'
ORDER BY category, title;

-- ── Block 6 — EXCEPT as anti-join ──────────────────────────
-- Customers who have never ordered

SELECT customer_id, first_name FROM bookstore.customers
EXCEPT
SELECT c.customer_id, c.first_name
FROM bookstore.customers c
JOIN bookstore.orders o ON c.customer_id = o.customer_id;

-- (0 rows expected — all 20 customers have ordered)

-- ── Block 7 — ORDER BY at the end ──────────────────────────

SELECT title, price FROM bookstore.books WHERE genre = 'Sci-Fi'
UNION ALL
SELECT title, price FROM bookstore.books WHERE genre = 'Dystopian'
ORDER BY price DESC, title
LIMIT 5;

-- ── Block 8 — Precedence with parentheses ──────────────────

(SELECT title FROM bookstore.books WHERE genre = 'Sci-Fi')
UNION
(SELECT title FROM bookstore.books WHERE genre = 'Dystopian')
EXCEPT
(SELECT title FROM bookstore.books WHERE price > 30)
ORDER BY title;
