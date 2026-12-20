# 17. Joins

> **Prerequisite:** `phase2_query_power/16_Subqueries.md` — you can nest queries and filter by computed sets.
> This lesson is the workhorse: combining rows across tables.

---

## 🎯 What Is a Join?

A **join** combines rows from two or more tables based on a related column.

```sql
SELECT b.title, a.last_name
FROM bookstore.books b
JOIN bookstore.authors a ON a.author_id = b.author_id;
```

`books.author_id` points to `authors.author_id`. The `JOIN ... ON` says:
*"for each book, find the author whose `author_id` matches, and put their
columns side by side."*

**Visual — what happens:**

```
BEFORE — two separate tables

  books                          authors
  ┌────┬──────────────────┬───────────┐   ┌───────────┬───────────┐
  │ id │ title            │ author_id │   │ author_id │ last_name │
  ├────┼──────────────────┼───────────┤   ├───────────┼───────────┤
  │ 1  │ 1984             │ 1         │   │ 1         │ Orwell    │
  │ 2  │ Animal Farm      │ 1         │   │ 2         │ Austen    │
  │ 3  │ Pride & Prejudice│ 2         │   │ 3         │ Garcia M. │
  │ …  │ …                │ …         │   │ …         │ …         │
  └────┴──────────────────┴───────────┘   └───────────┴───────────┘

AFTER — INNER JOIN on author_id

  ┌────┬──────────────────┬───────────┬───────────┐
  │ id │ title            │ author_id │ last_name │
  ├────┼──────────────────┼───────────┼───────────┤
  │ 1  │ 1984             │ 1         │ Orwell    │  ← matched
  │ 2  │ Animal Farm      │ 1         │ Orwell    │  ← matched
  │ 3  │ Pride & Prejudice│ 2         │ Austen    │  ← matched
  │ …  │ …                │ …         │ …         │
  └────┴──────────────────┴───────────┴───────────┘
       ↑ from books       ↑ from books  ↑ from authors
```

**Joins are how relational databases earn the "relational."** Everything
else — `WHERE`, `GROUP BY`, `CASE` — operates on one table's rows. Joins
**stitch tables together**.

---

## 📖 The Basic Syntax

```sql
SELECT columns
FROM left_table
JOIN right_table ON join_condition;
```

- **`JOIN`** alone means **`INNER JOIN`** — the default
- **`ON`** is the join condition — usually `a.col = b.col`
- **Aliases** (`b`, `a`) shorten names — use them whenever you join

**With aliases:**

```sql
SELECT b.title, a.last_name
FROM bookstore.books   b
JOIN bookstore.authors a ON a.author_id = b.author_id;
```

The alias comes right after the table name, no `AS` needed (though `AS` is allowed).

---

## 1. `INNER JOIN` — the default

Returns only rows where **both sides match**.

```sql
SELECT b.title, a.first_name, a.last_name
FROM bookstore.books   b
JOIN bookstore.authors a ON a.author_id = b.author_id
ORDER BY b.title
LIMIT 5;
```

**What it does:** pairs each book with its author. Books whose `author_id`
doesn't match any author are **excluded**.

### Visual — INNER JOIN keeps only matches

```
    LEFT (books)                RIGHT (authors)
    ┌────┬───────────┐          ┌───────────┬───────────┐
    │ id │ author_id │          │ author_id │ last_name │
    ├────┼───────────┤          ├───────────┼───────────┤
    │ 1  │ 1         │──┐   ┌──│ 1         │ Orwell    │  ✅ match
    │ 2  │ 1         │──┤   │  │ 2         │ Austen    │  ✅ match
    │ 3  │ 2         │──┼───┘  │ 3         │ Garcia M. │
    │ 4  │ 99        │──┘      │ 4         │ Woolf     │
    │ 5  │ 3         │──┐      │ …         │ …         │
    └────┴───────────┘  │      └───────────┴───────────┘
                        └──────→ 3 → Garcia M.  ✅ match
    (id=4: author_id=99 has no match → EXCLUDED ❌)

    RESULT — only matched pairs
    ┌────┬───────────┬───────────┐
    │ id │ last_name │ (from b)  │ (from a)
    ├────┼───────────┤
    │ 1  │ Orwell    │
    │ 2  │ Orwell    │
    │ 3  │ Austen    │
    │ 5  │ Garcia M. │
    └────┴───────────┘
```

**In `bookstore_db`:** every book has a valid `author_id` pointing to an
existing author, so all 25 books appear. **No orphaned books.**

### `USING` — shortcut when column names match

```sql
SELECT b.title, a.last_name
FROM bookstore.books   b
JOIN bookstore.authors a USING (author_id);
```

`USING (author_id)` is shorthand for `ON b.author_id = a.author_id`.
**The column name must match on both sides** — and the column appears **once**
in the output, not twice.

**Rule of thumb:** use `USING` when column names align, `ON` when they don't
(or when the condition is more complex than equality).

---

## 2. `LEFT JOIN` — keep all left rows

Returns **every row from the left table**, matched with the right where
possible. Unmatched right-side columns come back as `NULL`.

```sql
SELECT c.first_name, c.last_name, o.order_id, o.total_amount
FROM bookstore.customers c
LEFT JOIN bookstore.orders o ON c.customer_id = o.customer_id
ORDER BY c.customer_id, o.order_id
LIMIT 10;
```

**What it does:** every customer appears — those with orders get one row per
order, those **without** orders get **one row** with `order_id = NULL` and
`total_amount = NULL`.

### Visual — LEFT JOIN keeps all left rows

```
    LEFT (customers)                 RIGHT (orders)
    ┌───────────┬───────────┐        ┌──────────┬───────────┐
    │ customer  │ name      │        │ order_id │ customer  │
    ├───────────┼───────────┤        ├──────────┼───────────┤
    │ 1         │ Alice     │────┐   │ 101      │ 1         │ ✅ match
    │ 2         │ Bob       │────┼──→│ 102      │ 1         │ ✅ match
    │ 3         │ Carol     │────┘   │ 103      │ 2         │ ✅ match
    │ 4         │ Dave      │        │ 104      │ 1         │ ✅ match
    └───────────┴───────────┘        └──────────┴───────────┘
                        │
                        │   Dave (id=4) has NO orders — but LEFT JOIN keeps him
                        └─→  NULL order columns  ← this is the key!
```

```
    RESULT — all 4 customers, Dave padded with NULLs
    ┌───────────┬───────────┬──────────┬───────────┐
    │ customer  │ name      │ order_id │ total     │
    ├───────────┼───────────┼──────────┼───────────┤
    │ 1         │ Alice     │ 101      │ 44.98     │
    │ 1         │ Alice     │ 102      │ 33.48     │
    │ 1         │ Alice     │ 104      │ 62.97     │
    │ 2         │ Bob       │ 103      │ 25.99     │
    │ 3         │ Carol     │ …        │ …         │
    │ 4         │ Dave      │ NULL     │ NULL      │ ← kept! (no orders)
    └───────────┴───────────┴──────────┴───────────┘
```

**When to use:** *"show all X, plus Y if it exists."* You saw this in
Exercise 14 (`customers` with `'No orders'`).

### The "keep all left" mental model

```
INNER JOIN:   [all matched pairs]                ← drops unmatched left AND right
LEFT JOIN:    [all left] + [matched right]       ← keeps ALL left; pads with NULL
RIGHT JOIN:   [matched left] + [all right]       ← keeps ALL right
FULL OUTER:   [all left] + [all right]           ← keeps BOTH sides
```

---

## 3. `RIGHT JOIN` — keep all right rows

The mirror image. Returns **every row from the right table**, matched with the
left where possible.

```sql
SELECT c.first_name, c.last_name, o.order_id
FROM bookstore.customers c
RIGHT JOIN bookstore.orders o ON c.customer_id = o.customer_id
ORDER BY o.order_id;
```

**What it does:** every order appears — if an order's `customer_id` didn't
match any customer, the customer columns would be `NULL`.

### Visual — RIGHT JOIN keeps all right rows

```
    LEFT (customers)                 RIGHT (orders)
    ┌───────────┬───────────┐        ┌──────────┬───────────┐
    │ customer  │ name      │        │ order_id │ customer  │
    ├───────────┼───────────┤        ├──────────┼───────────┤
    │ 1         │ Alice     │←───────│ 101      │ 1         │ ✅ match
    │ 2         │ Bob       │←───────│ 102      │ 2         │ ✅ match
    └───────────┴───────────┘        │ 103      │ 999       │ ❌ no customer 999
                                     └──────────┴───────────┘
                                                              │
                      customer_id=999 has no match in customers
                      → LEFT columns padded with NULL
                      → order 103 STILL KEPT (because RIGHT JOIN)
```

```
    RESULT — all 3 orders, customer 999 padded with NULLs
    ┌───────────┬───────────┬──────────┬───────────┐
    │ customer  │ name      │ order_id │ total     │
    ├───────────┼───────────┼──────────┼───────────┤
    │ 1         │ Alice     │ 101      │ 44.98     │
    │ 2         │ Bob       │ 102      │ 25.99     │
    │ NULL      │ NULL      │ 103      │ 12.50     │ ← kept! (orphan order)
    └───────────┴───────────┴──────────┴───────────┘
```

**In practice:** `RIGHT JOIN` is rare. You can always rewrite it as a
`LEFT JOIN` by swapping the table order:

```sql
-- Equivalent to the RIGHT JOIN above
SELECT c.first_name, c.last_name, o.order_id
FROM bookstore.orders o
LEFT JOIN bookstore.customers c ON c.customer_id = o.customer_id
ORDER BY o.order_id;
```

**Visual proof — RIGHT(A,B) = LEFT(B,A):**

```
RIGHT(A,B):   A LEFT     B RIGHT    ← "keep all B"
LEFT(B,A):    B LEFT     A RIGHT    ← "keep all B"  ← SAME!

Same result — just tables swapped.
```

**Rule of thumb:** prefer `LEFT JOIN` — it reads naturally as *"all X, plus Y"*.
Use `RIGHT JOIN` only when the right table is the one you want to keep all rows from
and you don't want to swap the `FROM` clause.

---

## 4. `FULL OUTER JOIN` — keep all rows from both sides

Returns **all rows from both tables** — matched where possible, `NULL`-padded
where not.

```sql
SELECT c.first_name, c.last_name, o.order_id
FROM bookstore.customers c
FULL OUTER JOIN bookstore.orders o ON c.customer_id = o.customer_id
ORDER BY c.customer_id NULLS LAST, o.order_id
LIMIT 20;
```

**What it does:**

- Matched pairs → shown together
- Customers **without** orders → customer columns filled, order columns `NULL`
- Orders **without** a matching customer → order columns filled, customer columns `NULL`

### Visual — FULL OUTER keeps everything

```
    LEFT (customers)                 RIGHT (orders)
    ┌───────────┬───────────┐        ┌──────────┬───────────┐
    │ customer  │ name      │        │ order_id │ customer  │
    ├───────────┼───────────┤        ├──────────┼───────────┤
    │ 1         │ Alice     │────────│ 101      │ 1         │ ✅ matched
    │ 2         │ Bob       │────────│ 102      │ 2         │ ✅ matched
    │ 3         │ Carol     │        │ 103      │ 999       │
    └───────────┴───────────┘        └──────────┴───────────┘
         │                                   │
         │ Carol (no orders)                 │ Order 103 (no customer)
         │ → kept, order cols NULL           │ → kept, customer cols NULL
         │                                   │
         └─────────────┬─────────────────────┘
                       │
                       ▼
    RESULT — all 4 rows (both sides, unmatched preserved)
    ┌───────────┬───────────┬──────────┬───────────┐
    │ customer  │ name      │ order_id │ total     │
    ├───────────┼───────────┼──────────┼───────────┤
    │ 1         │ Alice     │ 101      │ 44.98     │  ← matched
    │ 2         │ Bob       │ 102      │ 25.99     │  ← matched
    │ 3         │ Carol     │ NULL     │ NULL      │  ← kept! (left-only)
    │ NULL      │ NULL      │ 103      │ 12.50     │  ← kept! (right-only)
    └───────────┴───────────┴──────────┴───────────┘
```

**When to use:** *"reconcile two tables — show me everything on both sides
including the unmatched."*

**In `bookstore_db`:** there are no orphaned orders (every `customer_id` in
`orders` exists in `customers`), so `FULL OUTER JOIN` produces the same
result as `LEFT JOIN` here. But on messy data — after a `DELETE` without
`CASCADE`, or during data migrations — `FULL OUTER` is the diagnostic tool.

---

## 5. `CROSS JOIN` — cartesian product

Every row from the left paired with every row from the right.
**No `ON` clause** (or `ON TRUE`).

```sql
SELECT c.first_name, b.title
FROM bookstore.customers c
CROSS JOIN bookstore.books b
LIMIT 5;
```

**What it does:** 20 customers × 25 books = **500 rows**. Each customer paired
with each book.

### Visual — CROSS JOIN is every combination

```
    customers (3 rows)              books (2 rows)
    ┌───────────┐                   ┌───────────────────┐
    │ name      │                   │ title             │
    ├───────────┤                   ├───────────────────┤
    │ Alice     │                   │ 1984              │
    │ Bob       │                   │ Animal Farm       │
    │ Carol     │                   └───────────────────┘
    └───────────┘

    Every customer × every book = 3 × 2 = 6 rows

    ┌───────────┬───────────────────┐
    │ name      │ title             │
    ├───────────┼───────────────────┤
    │ Alice     │ 1984              │  ← pair 1
    │ Alice     │ Animal Farm       │  ← pair 2
    │ Bob       │ 1984              │  ← pair 3
    │ Bob       │ Animal Farm       │  ← pair 4
    │ Carol     │ 1984              │  ← pair 5
    │ Carol     │ Animal Farm       │  ← pair 6
    └───────────┴───────────────────┘
```

**When it's intentional:** generating combinations (e.g. "for each customer,
show every book in the catalog"), building a date grid, or testing.

**When it's a bug:** you forgot the `ON` clause:

```sql
-- ❌ Missing ON — this is a CROSS JOIN in disguise
SELECT * FROM bookstore.books b, bookstore.authors a;

-- ✅ Correct — this is an INNER JOIN
SELECT * FROM bookstore.books b
JOIN bookstore.authors a ON a.author_id = b.author_id;
```

### Visual — missing ON = accidental CROSS JOIN

```
    WRONG: FROM books b, authors a  (no ON — comma join = cross join)

    books has 25 rows, authors has 15 rows
    → 25 × 15 = 375 rows of every book × every author

    RIGHT: FROM books b JOIN authors a ON a.author_id = b.author_id
    → 25 rows — each book with its one author

    The comma join silently produces 15× more rows than you wanted.
    This is the #1 "why is my query so slow" bug.
```

**Rule of thumb:** if you see a `JOIN` with no `ON` and you're not **intending**
a cartesian product, **you have a bug**. The comma syntax `FROM a, b` is old
style and produces a cross join too — avoid it.

---

## 6. `SELF JOIN` — table joined to itself

You join a table to **itself** using **two aliases**.

### Example — authors who share a country

```sql
SELECT a1.first_name || ' ' || a1.last_name AS author_a,
       a2.first_name || ' ' || a2.last_name AS author_b,
       a1.country
FROM bookstore.authors a1
JOIN bookstore.authors a2
  ON a1.country = a2.country
  AND a1.author_id < a2.author_id
ORDER BY a1.country, author_a, author_b;
```

**What it does:** finds pairs of authors from the same country.

### Visual — SELF JOIN is one table, two aliases

```
    authors (one physical table, two logical copies)

    a1 (alias 1)                          a2 (alias 2)
    ┌───────────┬───────────┬─────────┐   ┌───────────┬───────────┬─────────┐
    │ author_id │ last_name │ country │   │ author_id │ last_name │ country │
    ├───────────┼───────────┼─────────┤   ├───────────┼───────────┼─────────┤
    │ 1         │ Orwell    │ UK      │   │ 1         │ Orwell    │ UK      │
    │ 2         │ Austen    │ UK      │   │ 2         │ Austen    │ UK      │
    │ 3         │ Garcia M. │ Colombia│   │ 3         │ Garcia M. │ Colombia│
    │ 8         │ Woolf     │ UK      │   │ 8         │ Woolf     │ UK      │
    └───────────┴───────────┴─────────┘   └───────────┴───────────┴─────────┘

    JOIN ON a1.country = a2.country AND a1.author_id < a2.author_id

    Pairs found (same country, no self-pair, no duplicates):
      (Orwell, Austen)   — a1=1, a2=2  ✅
      (Orwell, Woolf)    — a1=1, a2=8  ✅
      (Austen, Woolf)    — a1=2, a2=8  ✅

    NOT included:
      (Orwell, Orwell)   — a1=1, a2=1 → a1.id < a2.id is FALSE
      (Austen, Orwell)   — a1=2, a2=1 → a1.id < a2.id is FALSE (would be duplicate)
      (Garcia M., ...)   — Colombia has only 1 author → no pairs
```

**Key points:**

- **Two aliases** — `a1` and `a2`. Same table, different names.
- **`a1.author_id < a2.author_id`** — prevents pairing each author with themselves AND avoids duplicate pairs (`A,B` and `B,A`). Without it, you'd get `(Orwell, Orwell)`, `(Orwell, Woolf)`, `(Woolf, Orwell)` — messy.
- Result: pairs of authors from the same country, one row per unique pair

### Common use — hierarchical data

The classic self-join is **org charts** (employee → manager):

```sql
-- Hypothetical (not in bookstore_db)
SELECT e.name AS employee,
       m.name AS manager
FROM employees e
LEFT JOIN employees m ON m.id = e.manager_id;
```

**`LEFT JOIN`** because top-level employees have no manager
(`manager_id IS NULL`) — you still want them in the result.

### Visual — org chart as self-join

```
    employees (one table)
    ┌────┬───────────┬─────────────┐
    │ id │ name      │ manager_id  │
    ├────┼───────────┼─────────────┤
    │ 1  │ CEO       │ NULL        │  ← no manager (top of tree)
    │ 2  │ CTO       │ 1           │  ← reports to CEO
    │ 3  │ Engineer  │ 2           │  ← reports to CTO
    │ 4  │ Engineer  │ 2           │  ← reports to CTO
    └────┴───────────┴─────────────┘

    Self join: e (employee) LEFT JOIN m (manager) ON m.id = e.manager_id

    e.id=1 (CEO)    → m.id=NULL  → manager=NULL     ← kept by LEFT JOIN
    e.id=2 (CTO)    → m.id=1     → manager=CEO
    e.id=3 (Eng)    → m.id=2     → manager=CTO
    e.id=4 (Eng)    → m.id=2     → manager=CTO
```

### Common use — comparing rows within a table

```sql
-- Books in the same genre where one is more expensive than the other
SELECT b1.title AS cheaper,
       b2.title AS pricier,
       b1.genre,
       b1.price AS cheaper_price,
       b2.price AS pricier_price
FROM bookstore.books b1
JOIN bookstore.books b2
  ON b1.genre = b2.genre
  AND b1.book_id < b2.book_id
  AND b1.price < b2.price
ORDER BY b1.genre, b1.price
LIMIT 10;
```

**What it does:** pairs of books in the same genre where the first is cheaper.

**Rule of thumb:** use `SELF JOIN` whenever you need to **compare rows within
the same table** (hierarchies, ranking, "find duplicate-ish rows", "pair up rows
sharing a property").

---

## 7. `ON` vs `WHERE` — The Critical Distinction

This is the single most common source of join bugs. **For `INNER JOIN`,
`ON` and `WHERE` are equivalent. For `LEFT` / `RIGHT` / `FULL` joins,
they're very different.**

### `INNER JOIN` — equivalent

```sql
-- These produce the same result
SELECT b.title, a.last_name
FROM bookstore.books b JOIN bookstore.authors a ON a.author_id = b.author_id
WHERE a.country = 'USA';

SELECT b.title, a.last_name
FROM bookstore.books b JOIN bookstore.authors a ON a.author_id = b.author_id
  AND a.country = 'USA';
```

**Why equivalent:** in an `INNER JOIN`, the `ON` condition and the `WHERE`
condition both filter rows out — the order doesn't matter. Both are applied to
the same Cartesian-product candidate set.

### `LEFT JOIN` — very different

```sql
-- ❌ Filters AFTER the join — removes unmatched rows → becomes INNER JOIN
SELECT c.first_name, o.order_id
FROM bookstore.customers c
LEFT JOIN bookstore.orders o ON c.customer_id = o.customer_id
WHERE o.status = 'delivered';
```

**What goes wrong:** `WHERE o.status = 'delivered'` evaluates **after** the join.
For a customer with no orders, `o.status` is `NULL` — and `NULL = 'delivered'`
is `NULL` (not true). That row gets **dropped**. Result: **only customers with
delivered orders** appear. The `LEFT JOIN` is defeated — it acts like an `INNER JOIN`.

### Visual — WHERE defeats LEFT JOIN

```
    Step 1: LEFT JOIN (all customers × their orders)

    ┌───────────┬──────────┬───────────────┐
    │ customer  │ order_id │ status        │
    ├───────────┼──────────┼───────────────┤
    │ Alice     │ 101      │ delivered     │
    │ Alice     │ 102      │ pending       │
    │ Bob       │ 103      │ delivered     │
    │ Carol     │ NULL     │ NULL          │  ← no orders (LEFT keeps her)
    │ Dave      │ NULL     │ NULL          │  ← no orders (LEFT keeps him)
    └───────────┴──────────┴───────────────┘

    Step 2: WHERE o.status = 'delivered'  (applied AFTER the join)

    ┌───────────┬──────────┬───────────────┐
    │ Alice     │ 101      │ delivered     │  ✅ kept
    │ Alice     │ 102      │ pending       │  ❌ dropped (not delivered)
    │ Bob       │ 103      │ delivered     │  ✅ kept
    │ Carol     │ NULL     │ NULL          │  ❌ dropped (NULL ≠ 'delivered')
    │ Dave      │ NULL     │ NULL          │  ❌ dropped (NULL ≠ 'delivered')
    └───────────┴──────────┴───────────────┘

    Carol and Dave DISAPPEARED — LEFT JOIN defeated → result is like INNER JOIN
```

**The fix:** put the filter in `ON`:

```sql
-- ✅ Filters DURING the join — keeps all customers
SELECT c.first_name, o.order_id
FROM bookstore.customers c
LEFT JOIN bookstore.orders o
  ON c.customer_id = o.customer_id
 AND o.status = 'delivered';
```

### Visual — ON keeps all left rows

```
    ON is part of the MATCHING logic — evaluated during the join

    For Carol (no orders):     ON condition is FALSE → no match
    → LEFT JOIN produces 1 row with NULL right columns
    → Carol is KEPT

    For Alice (3 orders):      Only the delivered one matches ON
    → Alice gets 1 row (the delivered order)
    → Other orders are NOT matched — but Alice is kept

    RESULT:
    ┌───────────┬──────────┬───────────────┐
    │ customer  │ order_id │ status        │
    ├───────────┼──────────┼───────────────┤
    │ Alice     │ 101      │ delivered     │  ✅
    │ Alice     │ NULL     │ NULL          │  ← Alice kept (unmatched)
    │ Bob       │ 103      │ delivered     │  ✅
    │ Carol     │ NULL     │ NULL          │  ✅ kept (no orders)
    │ Dave      │ NULL     │ NULL          │  ✅ kept (no orders)
    └───────────┴──────────┴───────────────┘

    All 5 rows preserved — CAROL AND DAVE ARE BACK
```

**Row counts prove it:**

| Query | Rows |
|:---|:---|
| `LEFT JOIN ... ON customer_id` | 20 customers × up to 5 orders = **more than 20** |
| `LEFT JOIN ... WHERE o.status = 'delivered'` | only customers with a delivered order = **~18** |
| `LEFT JOIN ... ON customer_id AND status = 'delivered'` | all 20 customers, with orders where delivered = **20+** |

### Rule of thumb

| Join type | Where to filter |
|:---|:---|
| `INNER JOIN` | `ON` or `WHERE` — same result |
| `LEFT JOIN` (filtering the **right** table) | `ON` — keeps all left rows |
| `LEFT JOIN` (filtering the **left** table) | `WHERE` — OK, left rows are kept either way |
| `RIGHT JOIN` | Mirror of `LEFT` — filter right-table conditions in `ON` |
| `FULL OUTER JOIN` | Usually `ON` — but think carefully |

**Simplest rule:** *"In an outer join, filters that concern the outer side go in `ON`.
Filters on the inner (preserved) side can go in `WHERE`."*

---

## 8. Multi-Join — 3+ Tables

Joins compose. Just keep adding `JOIN ... ON` clauses.

### Visual — joins chain left to right

```
    Query:
      FROM orders o
      JOIN customers   c  ON c.customer_id = o.customer_id
      JOIN order_items oi ON oi.order_id  = o.order_id
      JOIN books       b  ON b.book_id    = oi.book_id

    Start: orders (o)
      ┌──────────┬───────────┐
      │ order_id │ customer  │
      ├──────────┼───────────┤
      │ 1        │ 1         │
      │ 2        │ 2         │
      │ …        │ …         │
      └──────────┴───────────┘
            │
            │ JOIN customers c ON c.customer_id = o.customer_id
            ▼
      ┌──────────┬───────────┬───────────┐
      │ order_id │ customer  │ name      │
      ├──────────┼───────────┼───────────┤
      │ 1        │ 1         │ Alice     │
      │ 2        │ 2         │ Bob       │
      │ …        │ …         │ …         │
      └──────────┴───────────┴───────────┘
            │
            │ JOIN order_items oi ON oi.order_id = o.order_id
            ▼
      ┌──────────┬───────────┬───────────┬───────────┐
      │ order_id │ customer  │ name      │ item_id   │
      ├──────────┼───────────┼───────────┼───────────┤
      │ 1        │ 1         │ Alice     │ 1         │  ← order 1 has multiple items
      │ 1        │ 1         │ Alice     │ 2         │     → order 1 REPEATS
      │ 2        │ 2         │ Bob       │ 3         │
      │ …        │ …         │ …         │ …         │
      └──────────┴───────────┴───────────┴───────────┘
            │
            │ JOIN books b ON b.book_id = oi.book_id
            ▼
      ┌──────────┬───────────┬───────────┬───────────┬───────────┐
      │ order_id │ customer  │ name      │ item_id   │ title     │
      ├──────────┼───────────┼───────────┼───────────┼───────────┤
      │ 1        │ 1         │ Alice     │ 1         │ 1984      │
      │ 1        │ 1         │ Alice     │ 2         │ Animal F. │
      │ 2        │ 2         │ Bob       │ 3         │ 1984      │
      │ …        │ …         │ …         │ …         │ …         │
      └──────────┴───────────┴───────────┴───────────┴───────────┘
```

**Each `JOIN` adds columns from the new table** — and may **multiply rows** (if the join is 1:many).

### Books → authors → reviews

```sql
SELECT b.title,
       a.last_name AS author,
       COUNT(r.review_id) AS num_reviews
FROM bookstore.books b
JOIN bookstore.authors a ON a.author_id = b.author_id
LEFT JOIN bookstore.reviews r ON r.book_id = b.book_id
GROUP BY b.book_id, b.title, a.last_name
ORDER BY num_reviews DESC, b.title
LIMIT 10;
```

**What it does:** for each book, shows the author and its review count.

### Visual — LEFT JOIN here keeps books with zero reviews

```
    After INNER JOIN books → authors (25 rows — every book has an author)
    Then LEFT JOIN reviews:

    For book "1984" (has 4 reviews):        → 4 rows (one per review)
    For book with NO reviews:                → 1 row, review_id = NULL
    COUNT(r.review_id) → counts non-null:
       "1984" → 4
       book with no reviews → 0  ✅ (NOT 1)

    Why COUNT(r.review_id) not COUNT(*):
       COUNT(*) counts the NULL row → would give 1 for "no reviews" ❌
       COUNT(r.review_id) skips NULL → gives 0 for "no reviews" ✅
```

**Key points:**

- **`INNER JOIN` books → authors** — every book has an author, so no loss
- **`LEFT JOIN` books → reviews** — some books have **no reviews**; `LEFT` keeps them, `COUNT(r.review_id)` returns 0
- **`COUNT(r.review_id)` not `COUNT(*)`** — you learned this in Exercise 14: `COUNT(column)` skips NULLs from the unmatched LEFT JOIN
- **`GROUP BY b.book_id, b.title, a.last_name`** — every non-aggregated `SELECT` column must be in `GROUP BY` (or aggregated)

### Full order detail — orders → customers → order_items → books

```sql
SELECT
    o.order_id,
    c.first_name || ' ' || c.last_name AS customer,
    o.order_date::DATE                  AS order_date,
    COUNT(oi.order_item_id)             AS num_items,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS computed_total
FROM bookstore.orders o
JOIN bookstore.customers   c  ON c.customer_id = o.customer_id
JOIN bookstore.order_items oi ON oi.order_id  = o.order_id
JOIN bookstore.books       b  ON b.book_id    = oi.book_id
GROUP BY o.order_id, c.first_name, c.last_name, o.order_date
ORDER BY o.order_id
LIMIT 10;
```

**What it does:** one row per order with the customer name, number of items,
and the computed total.

**Key points:**

- **Four tables, three joins** — joins chain
- **`INNER JOIN` throughout** — only orders that have a customer AND at least one item AND each item has a book. That's intentional here.
- **`COUNT(oi.order_item_id)`** — counts items per order
- **`SUM(oi.quantity * oi.unit_price)`** — computes the total from line items (should be close to `o.total_amount`, which is stored as a denormalized cache)
- **Join order** — Postgres optimizes join order internally; you write the joins in any order you like, as long as the `ON` conditions connect them correctly

---

## 9. Anti-Join — Rows in A With No Match in B

**"Find customers who have never ordered."** This is an **anti-join** — you want
rows from A that have **no** corresponding row in B.

### Method 1 — `LEFT JOIN ... WHERE ... IS NULL`

```sql
SELECT c.customer_id, c.first_name, c.last_name
FROM bookstore.customers c
LEFT JOIN bookstore.orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id;
```

**What it does:** `LEFT JOIN` keeps every customer. For those without an order,
`o.order_id` is `NULL`. The `WHERE o.order_id IS NULL` filters to just those.

### Visual — anti-join = LEFT JOIN then keep NULLs

```
    Step 1: LEFT JOIN (all customers × orders)

    ┌───────────┬──────────┬──────────┬───────────┐
    │ customer  │ name     │ order_id │ total     │
    ├───────────┼──────────┼──────────┼───────────┤
    │ 1         │ Alice    │ 101      │ 44.98     │
    │ 1         │ Alice    │ 102      │ 33.48     │
    │ 2         │ Bob      │ 103      │ 25.99     │
    │ 3         │ Carol    │ NULL     │ NULL      │  ← no orders
    │ 4         │ Dave     │ NULL     │ NULL      │  ← no orders
    └───────────┴──────────┴──────────┴───────────┘

    Step 2: WHERE o.order_id IS NULL  (keep only the "no match" rows)

    ┌───────────┬──────────┬──────────┬───────────┐
    │ 3         │ Carol    │ NULL     │ NULL      │  ✅ kept
    │ 4         │ Dave     │ NULL     │ NULL      │  ✅ kept
    └───────────┴──────────┴──────────┴───────────┘

    Result = customers WITHOUT orders
```

**In `bookstore_db`:** every customer has at least one order, so this returns **0 rows**. That's correct — the query works; the data just has no unmatched customers.

### Method 2 — `NOT EXISTS`

```sql
SELECT c.customer_id, c.first_name, c.last_name
FROM bookstore.customers c
WHERE NOT EXISTS (
    SELECT 1 FROM bookstore.orders o WHERE o.customer_id = c.customer_id
)
ORDER BY c.customer_id;
```

**What it does:** for each customer, check *"does any order exist for this customer?"* If not, return the customer.

### Visual — NOT EXISTS = per-row absence check

```
    For each customer c:
      Run: SELECT 1 FROM orders o WHERE o.customer_id = c.customer_id

    Alice (id=1):  → 3 orders  → EXISTS = TRUE  → NOT EXISTS = FALSE → excluded
    Bob   (id=2):  → 1 order   → EXISTS = TRUE  → NOT EXISTS = FALSE → excluded
    Carol (id=3):  → 0 orders  → EXISTS = FALSE → NOT EXISTS = TRUE  → KEPT
    Dave  (id=4):  → 0 orders  → EXISTS = FALSE → NOT EXISTS = TRUE  → KEPT

    Result: Carol, Dave
```

**Equivalent to Method 1** — but:

- **`NOT EXISTS`** is often **faster** — short-circuits on first match
- **`NOT EXISTS`** is **NULL-safe** — if `orders.customer_id` had NULLs (it can't — it's a `NOT NULL` FK), `NOT IN` would break, but `NOT EXISTS` wouldn't
- **`NOT IN`** also works here but needs care — you saw the NULL trap in Lesson 16

**`NOT IN` (works here but riskier):**

```sql
SELECT c.customer_id
FROM bookstore.customers c
WHERE c.customer_id NOT IN (
    SELECT customer_id FROM bookstore.orders
);
```

Safe **only because** `orders.customer_id` is `NOT NULL`. If that column could ever be `NULL`, `NOT IN` would return **0 rows**.

### Rule of thumb

| Preference | When |
|:---|:---|
| `LEFT JOIN ... WHERE right.id IS NULL` | You want to see **columns from both sides** in the result |
| `NOT EXISTS` | You just want to filter A by absence — **preferred for large tables / NULL safety** |
| `NOT IN` | Small sets, inner column is guaranteed `NOT NULL` — avoid otherwise |

---

## 10. Semi-Join — Rows in A That Have a Match in B

**"Find books that have at least one review."** This is a **semi-join** — you
want rows from A that **do** have a match in B.

You already know this from Lesson 16:

```sql
SELECT b.title
FROM bookstore.books b
WHERE EXISTS (
    SELECT 1 FROM bookstore.reviews r WHERE r.book_id = b.book_id
)
ORDER BY b.title;
```

### Visual — semi-join vs INNER JOIN

```
    Goal: list every book that has at least one review
          (each book ONCE, no matter how many reviews)

    Method A: EXISTS (semi-join) — CORRECT
    For each book b:
      EXISTS (SELECT 1 FROM reviews r WHERE r.book_id = b.book_id)
      → TRUE / FALSE per book
    → Each book appears at most ONCE ✅

    Method B: INNER JOIN — WRONG (multiplies rows)
      FROM books b JOIN reviews r ON r.book_id = b.book_id

      "1984" (4 reviews) → 4 rows in result  ❌
      A book with 3 reviews appears 3 times
```

```
    Data:                     INNER JOIN (multiplies)     EXISTS (semi-join)
    ┌──────────┬────────┐     ┌──────────┬──────────┐     ┌──────────┐
    │ book_id  │ title  │     │ title    │ review   │     │ title    │
    ├──────────┼────────┤     ├──────────┼──────────┤     ├──────────┤
    │ 1        │ 1984   │     │ 1984     │ rev 1    │     │ 1984     │  ← once
    │ 2        │ Animal │     │ 1984     │ rev 2    │     │ Animal   │  ← once
    │ 3        │ Pride  │     │ 1984     │ rev 3    │     │ Pride    │  ← once
    └──────────┴────────┘     │ 1984     │ rev 4    │     │ …        │
      reviews: 4 for book 1   │ Animal   │ rev 5    │     └──────────┘
                               │ Pride    │ rev 6    │     Each book ONCE ✅
                               └──────────┴──────────┘
                               "1984" appears 4× ❌
```

**`EXISTS`** is the canonical semi-join. **`IN`** also works:

```sql
SELECT title
FROM bookstore.books
WHERE book_id IN (SELECT book_id FROM bookstore.reviews)
ORDER BY title;
```

**Why not `INNER JOIN`?**

```sql
-- ❌ Wrong: books with N reviews appear N times
SELECT b.title
FROM bookstore.books b
JOIN bookstore.reviews r ON r.book_id = b.book_id
ORDER BY b.title;
```

**`INNER JOIN` multiplies rows** — a book with 3 reviews appears 3 times. **A
semi-join shows each book once.** That's the difference.

**If you need the count, not just presence:** use `GROUP BY` + `COUNT`:

```sql
SELECT b.title, COUNT(r.review_id) AS num_reviews
FROM bookstore.books b
LEFT JOIN bookstore.reviews r ON r.book_id = b.book_id
GROUP BY b.book_id, b.title
ORDER BY num_reviews DESC;
```

---

## 11. `NULL` in Join Keys — Joins Miss `NULL`

`ON a.col = b.col` uses `=`, and **`NULL = NULL` is never true**. So rows
where the join column is `NULL` on either side **do not match**.

### Example — authors with a missing country

In `bookstore.authors`, **no** author has `country = NULL` — all 15 have a
value. But imagine one did:

```sql
-- Hypothetical: author with NULL country
SELECT a1.last_name, a2.last_name
FROM bookstore.authors a1
JOIN bookstore.authors a2 ON a1.country = a2.country
WHERE a1.country IS NULL;
```

### Visual — NULL doesn't match NULL

```
    a1.country    a2.country    a1.country = a2.country
    ─────────     ─────────    ────────────────────────
    'UK'          'UK'         TRUE    ✅ match
    'USA'         'USA'        TRUE    ✅ match
    NULL          NULL         NULL    ❌ NOT TRUE — no match!
    NULL          'UK'         NULL    ❌ NOT TRUE — no match
    'UK'          NULL         NULL    ❌ NOT TRUE — no match

    Rule: NULL = NULL is NULL (unknown), not TRUE.
    WHERE keeps only TRUE rows → all NULL-keyed joins are DROPPED.
```

**Result:** the author with `country = NULL` doesn't join with **itself** via
`ON a1.country = a2.country` — because `NULL = NULL` is `NULL` (unknown),
not `TRUE`. The row is **dropped**.

**If you need to match NULLs**, use `IS NOT DISTINCT FROM`:

```sql
ON a1.country IS NOT DISTINCT FROM a2.country
```

**`IS NOT DISTINCT FROM`** is **null-safe equality** — `NULL IS NOT DISTINCT FROM NULL`
is `TRUE`. (You saw this operator in Lesson 12.)

### Visual — IS NOT DISTINCT FROM matches NULLs

```
    a1.country    a2.country    a1 IS NOT DISTINCT FROM a2
    ─────────     ─────────    ────────────────────────────
    'UK'          'UK'         TRUE    ✅
    NULL          NULL         TRUE    ✅ (NULL = NULL under this operator)
    NULL          'UK'         FALSE   ❌
    'UK'          NULL         FALSE   ❌
```

**But in practice:** you rarely want to match `NULL = NULL` in a join.
If both sides are `NULL`, you have "two unknowns" — there's no reason to
treat them as equal. **Normally**, unmatched NULL join keys are a symptom
of bad data, not a case you want to handle.

**Rule of thumb:** if you're seeing weird counts where a foreign-key column
might be `NULL` (e.g. `reviews.customer_id` if the customer was deleted but
`CASCADE` didn't fire), **check whether `NULL` join keys are silently dropping
rows**. `IS NOT DISTINCT FROM` is the escape hatch — but "fix the data" is
usually the right answer.

---

## 12. Fan-Out — Row Multiplication

When you **join a `1 : many`** relationship, **each "one" row gets duplicated**
once per matching "many" row.

### Visual — 1:many join multiplies rows

```
    customers                     orders
    ┌────┬────────┐               ┌────┬───────┬────────┐
    │ id │ name   │               │ id │ cust  │ total  │
    ├────┼────────┤               ├────┼───────┼────────┤
    │ 1  │ Alice  │               │101 │ 1     │ 44.98  │
    │ 2  │ Bob    │               │102 │ 1     │ 33.48  │
    │ 3  │ Carol  │               │103 │ 1     │ 62.97  │
    └────┴────────┘               │104 │ 2     │ 25.99  │
                                   └────┴───────┴────────┘

    JOIN customers c ON c.id = o.cust:

    ┌────┬────────┬───────┬────────┐
    │ id │ name   │ o.id  │ total  │
    ├────┼────────┼───────┼────────┤
    │ 1  │ Alice  │ 101   │ 44.98  │  ← Alice row 1
    │ 1  │ Alice  │ 102   │ 33.48  │  ← Alice row 2 (SAME Alice!)
    │ 1  │ Alice  │ 103   │ 62.97  │  ← Alice row 3 (SAME Alice!)
    │ 2  │ Bob    │ 104   │ 25.99  │  ← Bob row 1
    └────┴────────┴───────┴────────┘
         ↑ ↑      ↑
         │ │      └── Each order = one row
         │ └─── "Alice" REPEATS 3× (once per order)
         └────── customer_id 1 appears 3× in result

    Even though there are 3 customers, the join returns 4 rows.
    A customer with N orders appears N times.
```

**What happens:** Customer 1 (Alice) has **3 orders**, so Alice appears
**3 times** — once per order. The result has **40+ rows**, not 20 (one per customer).

**That's the intended behavior of an `INNER JOIN` on a 1:many** — you get
**one row per matching pair**. But it surprises people who expect "one row per customer."

### The count trap

```sql
-- ❌ Counts are inflated by the join
SELECT c.customer_id,
       COUNT(*) AS num_orders,          -- counts joined rows, not orders
       SUM(o.total_amount) AS sum_amount
FROM bookstore.customers c
JOIN bookstore.orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id;
```

**Here `COUNT(*)` actually works** (each joined row is one order), but if you
join `customers → orders → order_items`, you get **one row per item**:

```sql
-- ❌ Inflates
SELECT c.customer_id,
       COUNT(*) AS num_items,               -- counts items, not orders
       SUM(o.total_amount) AS sum_amount    -- DOUBLE-COUNTS the order total!
FROM bookstore.customers c
JOIN bookstore.orders o ON c.customer_id = o.customer_id
JOIN bookstore.order_items oi ON oi.order_id = o.order_id
GROUP BY c.customer_id;
```

### Visual — multi-join double-counts

```
    One order (order 101, total=44.98) has 3 line items:
      (book 1, qty 2, unit 18.99)
      (book 2, qty 1, unit 12.50)
      (book 3, qty 1, unit 13.99)

    customers → orders → order_items:

    ┌────────┬──────────┬──────────┬──────────┬──────────┐
    │ cust   │ order_id │ total    │ item_id  │ item_amt │
    ├────────┼──────────┼──────────┼──────────┼──────────┤
    │ 1      │ 101      │ 44.98    │ 1        │ 37.98    │
    │ 1      │ 101      │ 44.98    │ 2        │ 12.50    │  ← total 44.98 REPEATS
    │ 1      │ 101      │ 44.98    │ 3        │ 13.99    │  ← total 44.98 REPEATS
    └────────┴──────────┴──────────┴──────────┴──────────┘

    SUM(o.total_amount) = 44.98 + 44.98 + 44.98 = 134.94  ❌ (3× the real total!)
    The true order total is 44.98 — but SUM says 134.94.

    COUNT(*) = 3 (counts line items, not orders)  ❌
```

**`SUM(o.total_amount)` double-counts** — because each order's `total_amount`
appears once per line item. If an order has 3 items, its total appears 3 times.

**The fix:** aggregate from the **correct level**:

```sql
-- ✅ Aggregate order totals from the orders table, then join the customer
SELECT c.customer_id,
       o.total_amount,
       COUNT(oi.order_item_id) AS num_items
FROM bookstore.customers c
JOIN bookstore.orders o ON c.customer_id = o.customer_id
LEFT JOIN bookstore.order_items oi ON oi.order_id = o.order_id
GROUP BY c.customer_id, o.order_id, o.total_amount;
```

### Visual — fix by grouping at the right level

```
    Group by order_id (not customer_id) — then o.total_amount appears ONCE per order:

    ┌────────┬──────────┬──────────┬──────────┐
    │ cust   │ order_id │ total    │ num_items│
    ├────────┼──────────┼──────────┼──────────┤
    │ 1      │ 101      │ 44.98    │ 3        │  ← grouped by order → total appears once
    │ 1      │ 102      │ 33.48    │ 2        │
    │ 1      │ 103      │ 62.97    │ 4        │
    └────────┴──────────┴──────────┴──────────┘

    Now SUM(total) = 44.98 + 33.48 + 62.97 = 141.43  ✅ (correct — one per order)
```

Or use a subquery/CTE to pre-aggregate one side before joining.

**Rule of thumb:** when you join 1:many and then `GROUP BY`, **`COUNT(*)` and
`SUM()` on the "one" side can get inflated**. Decide what level you're grouping
at and make sure the aggregate operates on the correct set of rows.

---

## 📖 Join Type Cheat Sheet

```
    A      B           INNER JOIN     A      B           LEFT JOIN
    ┌──┐   ┌──┐        A ∩ B          ┌──┐   ┌──┐        A ∪ B (A all, B where match)
    │1 │───│1 │        → 1             │1 │───│1 │        → 1
    │2 │   │2 │        → (no match)    │2 │   │2 │        → 2 + NULL
    │3 │───│3 │        → 3             │3 │───│3 │        → 3
    └──┘   └──┘        Result: 2 rows  └──┘   └──┘        Result: 3 rows

    A      B           RIGHT JOIN     A      B           FULL OUTER JOIN
    ┌──┐   ┌──┐        A ∪ B (B all)  ┌──┐   ┌──┐        A ∪ B (both all)
    │1 │───│1 │        → 1             │1 │───│1 │        → 1
    │2 │   │2 │        → 2 + NULL      │2 │   │2 │        → 2 + NULL (A side)
    │3 │───│3 │        → 3             │3 │───│3 │        → 3
    └──┘   └──┘        Result: 3 rows  └──┘   └──┘        Result: 4 rows
                                                            (1, 2+NULL, 3, NULL+2)
```

| Join | Keeps | Use when |
|:---|:---|:---|
| `INNER JOIN` | Rows matching on **both** sides | You want pairs — both sides must exist |
| `LEFT JOIN` | All **left** rows, plus matches | *"All X, plus Y if exists"* |
| `RIGHT JOIN` | All **right** rows, plus matches | Mirror of `LEFT` — prefer `LEFT` |
| `FULL OUTER JOIN` | All rows from **both** sides | Reconcile / find unmatched on either side |
| `CROSS JOIN` | Every pair (cartesian product) | Intentional combinations only |
| `SELF JOIN` | Table with itself (via two aliases) | Hierarchies, within-table comparisons |
| `LEFT JOIN ... WHERE right.id IS NULL` | Anti-join — A with no B | "Customers with no orders" |
| `EXISTS (SELECT 1 ... WHERE ...)` | Semi-join — A with any B | "Books with reviews" |

---

## ⚠️ Common Pitfalls — Summary

| Pitfall | Fix |
|:---|:---|
| `LEFT JOIN` + `WHERE` on the right table → loses unmatched | Move the filter to `ON` |
| `CROSS JOIN` by accident (missing `ON`) | Check every `JOIN` has `ON` — unless you truly want a cartesian product |
| Comma join `FROM a, b` produces a cross join | Use explicit `JOIN ... ON` syntax |
| `COUNT(*)` after a 1:many join inflates counts | Use `COUNT(column_from_joined_table)` — or aggregate at the right level |
| `SUM()` after a multi-join double-counts | Group at the correct level, or pre-aggregate in a subquery/CTE |
| `NULL` join keys don't match | Use `IS NOT DISTINCT FROM` — but usually "fix the data" |
| `SELECT *` from a 3+ table join produces duplicate column names | Always `SELECT` explicit columns, alias tables |
| Forgetting `GROUP BY` columns | Every non-aggregated `SELECT` column must be in `GROUP BY` |
| `INNER` when you want `LEFT` → silently drops rows | Check: *"do I want unmatched rows?"* — if yes, use `LEFT` |
| Self-join without an inequality guard | `AND a1.id < a2.id` prevents duplicates and self-pairs |
| Correlated subquery inside `SELECT` — what join do I need? | A subquery in `SELECT` is often a `LEFT JOIN` in disguise |

---

## 🧠 Rule of Thumb

| Need | Use |
|:---|:---|
| Pair rows where both sides match | `INNER JOIN` |
| All left rows, plus matches | `LEFT JOIN` |
| All rows from both sides | `FULL OUTER JOIN` |
| Mirror of `LEFT` (prefer swap) | `RIGHT JOIN` |
| Intentional cartesian product | `CROSS JOIN` |
| Compare rows within a table | `SELF JOIN` (two aliases) |
| Columns match on both sides | `USING (col)` |
| Columns don't match / complex condition | `ON` |
| Filter **right** table in a `LEFT JOIN` | Put it in `ON` — not `WHERE` |
| Filter **left** table in a `LEFT JOIN` | `WHERE` is fine |
| "Rows in A with no B" | `LEFT JOIN ... WHERE B.id IS NULL` or `NOT EXISTS` |
| "Rows in A with some B" (one per A) | `EXISTS` or `IN` (not `INNER JOIN`) |
| Count rows after a 1:many join | `COUNT(joined_col)` — not `COUNT(*)` |
| Sum after a multi-join | Group at the correct level — pre-aggregate |
| `NULL` join key | Usually data problem — `IS NOT DISTINCT FROM` if intentional |
| Prefer which over which? | `NOT EXISTS` over `NOT IN`; `LEFT JOIN` over `RIGHT JOIN` |

---

## 🧪 Run the Demo

This lesson has a matching SQL file:

📄 **`sql/14_joins.sql`**

It walks through every join type against the `bookstore` data.


## 🧩 Concepts Introduced

- **Join** — combining rows from two or more tables based on a condition
- **`INNER JOIN`** — the default; only rows matching on both sides
- **`LEFT JOIN`** — all left rows, matched with right where possible; unmatched right → NULL
- **`RIGHT JOIN`** — mirror of `LEFT`; prefer `LEFT` by swapping table order
- **`FULL OUTER JOIN`** — all rows from both sides; matched where possible
- **`CROSS JOIN`** — cartesian product; every row of A × every row of B
- **`SELF JOIN`** — table joined to itself via two aliases; for hierarchies / within-table comparisons
- **`ON` clause** — the join condition
- **`USING (col)`** — shorthand for `ON a.col = b.col` when names match
- **`ON` vs `WHERE`** — equivalent for `INNER`, very different for `OUTER` joins
- **Multi-join** — chaining 3+ tables; order doesn't affect correctness (Postgres optimizes)
- **Anti-join** — `LEFT JOIN ... WHERE right.id IS NULL` or `NOT EXISTS` — "A with no B"
- **Semi-join** — `EXISTS` / `IN` — "A with at least one B"; shows each A once
- **Fan-out / row multiplication** — 1:many joins duplicate rows; `COUNT(*)` and `SUM()` can inflate
- **`NULL` join keys** — `NULL = NULL` is not true; joins silently drop NULL-keyed rows
- **`IS NOT DISTINCT FROM`** — null-safe equality for joins
- **`SELECT *` in multi-join** — produces duplicate column names; always select explicit columns

---

## ➡️ Next

**`phase2_query_power/18_Set_Operators.md`** — `UNION`, `INTERSECT`, and `EXCEPT`. You'll learn
to stack query results vertically (unlike joins, which place them side by side)
and combine sets of rows from different queries.
