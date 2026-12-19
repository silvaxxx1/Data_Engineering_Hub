# Lesson 19 — CTEs

Delivering both files now. Same style contract.

---

## 📄 `phase2_query_power/19_CTEs.md`

```markdown
# 19. CTEs

> **Prerequisite:** `phase2_query_power/18_Set_Operators.md` — you can combine query results with `UNION`, `INTERSECT`, `EXCEPT`.
> This lesson names intermediate results so queries read like steps.

---

## 🎯 What Is a CTE?

A **CTE** (Common Table Expression) is a **named subquery** defined with `WITH`
and used in the query that follows.

```sql
WITH avg_price AS (
    SELECT AVG(price) AS value FROM bookstore.books
)
SELECT title, price
FROM bookstore.books, avg_price
WHERE price > avg_price.value;
```

**`WITH avg_price AS (...)`** — defines a temporary named result set.
**Then** the main `SELECT` runs against it as if it were a table.

**Think of it as:** *"let me name this intermediate result so the rest of the
query can refer to it by name."*

A CTE is **`FROM (SELECT ...) AS alias`** — the derived table you learned in
Lesson 16 — but written **before** the main query and **readable in order**:
*"first compute X, then compute Y, then select."*

---

## 📖 The Basic Syntax

```sql
WITH cte_name AS (
    SELECT ...
)
SELECT ...
FROM cte_name
WHERE ...;
```

- **`WITH`** — introduces the CTE block
- **`cte_name`** — the name you give the intermediate result
- **`AS ( ... )`** — the subquery that produces the CTE
- The main `SELECT` **immediately follows** — no semicolon between the CTE and the main query

**Multiple CTEs** — comma-separated:

```sql
WITH cte_a AS (...),
     cte_b AS (...),
     cte_c AS (...)
SELECT ...
FROM cte_a
JOIN cte_b ON ...
JOIN cte_c ON ...;
```

Each CTE can reference **earlier** CTEs — but **not later** ones. Order matters.

---

## 1. Why CTEs — Readability

The main reason to use CTEs is **readability**. Compare:

### Without CTE — nested subquery

```sql
SELECT genre, avg_price
FROM (
    SELECT genre, ROUND(AVG(price), 2) AS avg_price
    FROM bookstore.books
    GROUP BY genre
) AS genre_stats
WHERE avg_price > 15
ORDER BY avg_price DESC;
```

Reads **inside-out** — you have to find the innermost query first.

### With CTE — named steps

```sql
WITH genre_stats AS (
    SELECT genre, ROUND(AVG(price), 2) AS avg_price
    FROM bookstore.books
    GROUP BY genre
)
SELECT genre, avg_price
FROM genre_stats
WHERE avg_price > 15
ORDER BY avg_price DESC;
```

Reads **top-to-bottom** — *"first compute genre stats, then filter and sort."*

**Same result. Better flow.** That's what CTEs are for.

---

## 2. Multiple CTEs — Compose Steps

CTEs **chain**. Each one can reference the ones above it.

```sql
WITH
    usa_authors AS (
        SELECT author_id FROM bookstore.authors WHERE country = 'USA'
    ),
    usa_books AS (
        SELECT b.title, b.price, b.genre
        FROM bookstore.books b
        JOIN usa_authors ua ON ua.author_id = b.author_id
    ),
    avg_by_genre AS (
        SELECT genre, ROUND(AVG(price), 2) AS avg_price
        FROM usa_books
        GROUP BY genre
    )
SELECT *
FROM avg_by_genre
ORDER BY avg_price DESC;
```

**What it does:**

1. `usa_authors` — USA author IDs
2. `usa_books` — books by those authors (references CTE 1)
3. `avg_by_genre` — average price per genre from CTE 2
4. Main query — sort the result of CTE 3

**Each step reads like a sentence.** The `FROM` in step 2 is `usa_authors` —
the CTE defined in step 1. Same for step 3. The final `SELECT` reads from step 3.

**You can't go "forward"** — `usa_authors` can't reference `usa_books` (it
doesn't exist yet). Order matters.

---

## 3. CTEs vs Derived Tables (Subquery in `FROM`)

CTEs and derived tables produce the same result. The differences:

| | Derived table | CTE |
|:---|:---|:---|
| **Where it's written** | Inside `FROM (...)` | Before the main query, via `WITH` |
| **Reads** | Inside-out | Top-to-bottom |
| **Reusable in the same query** | ❌ Must repeat the subquery | ✅ Reference by name, multiple times |
| **Readability** | Harder as the query grows | Scales — linear |
| **Scope** | Only the enclosing `FROM` | The whole query that follows |

### Reuse is the killer feature

```sql
WITH active_customers AS (
    SELECT customer_id FROM bookstore.customers WHERE loyalty_tier = 'gold'
)
SELECT
    (SELECT COUNT(*) FROM active_customers)         AS gold_count,
    (SELECT ROUND(AVG(total_amount), 2) FROM bookstore.orders
       WHERE customer_id IN (SELECT customer_id FROM active_customers))
                                                     AS gold_avg;
```

`active_customers` is referenced **twice** — once in the outer `SELECT` count, once
inside the subquery. With a derived table, you'd have to **repeat** the whole
`SELECT ... WHERE loyalty_tier = 'gold'` twice.

**Rule of thumb:** if you reference the same intermediate result **more than
once**, a CTE is almost always cleaner than a derived table.

---

## 4. CTE Referenced Twice

```sql
WITH big_spenders AS (
    SELECT customer_id, SUM(total_amount) AS total
    FROM bookstore.orders
    GROUP BY customer_id
    HAVING SUM(total_amount) > 100
)
SELECT
    c.first_name || ' ' || c.last_name AS customer,
    bs.total
FROM bookstore.customers c
JOIN big_spenders bs ON bs.customer_id = c.customer_id
ORDER BY bs.total DESC;
```

**What it does:** finds customers whose total order amount exceeds $100, then joins to get their names.

**If you wanted the same filter twice** — say, *"big spenders who are also gold tier"*:

```sql
WITH big_spenders AS (
    SELECT customer_id, SUM(total_amount) AS total
    FROM bookstore.orders
    GROUP BY customer_id
    HAVING SUM(total_amount) > 100
)
SELECT c.first_name, c.last_name, c.loyalty_tier, bs.total
FROM bookstore.customers c
JOIN big_spenders bs ON bs.customer_id = c.customer_id
WHERE c.loyalty_tier = 'gold'
ORDER BY bs.total DESC;
```

The CTE is computed **once**, referenced in the `FROM` and in any subsequent
`WHERE` / `JOIN` via its `customer_id` column.

---

## 5. `WITH ... SELECT` — The `MATERIALIZED` Hint

By default, Postgres **inlines** the CTE — it rewrites the query as if the CTE
didn't exist. Sometimes that's fast. Sometimes it's **slower** — because the
CTE runs **more than once** (once per reference).

You can force **materialization** — compute the CTE once, store the result:

```sql
WITH genre_stats AS MATERIALIZED (
    SELECT genre, ROUND(AVG(price), 2) AS avg_price
    FROM bookstore.books
    GROUP BY genre
)
SELECT * FROM genre_stats;
```

`MATERIALIZED` — compute and cache once. Use when:
- The CTE is **referenced multiple times**
- The CTE is **expensive** (large table, complex aggregation)
- You suspect Postgres is **re-executing** it

**`NOT MATERIALIZED`** — force inlining (the default in most cases):

```sql
WITH genre_stats AS NOT MATERIALIZED (
    SELECT genre, ROUND(AVG(price), 2) AS avg_price
    FROM bookstore.books
    GROUP BY genre
)
SELECT * FROM genre_stats;
```

**When to use which:**

| Situation | Hint |
|:---|:---|
| CTE referenced once, cheap | `NOT MATERIALIZED` (default — no hint needed) |
| CTE referenced multiple times | `MATERIALIZED` |
| CTE is expensive (big aggregation) | `MATERIALIZED` |
| CTE is a filter, referenced once | `NOT MATERIALIZED` |

**Rule of thumb:** don't add hints unless you have a reason. Postgres's default
is usually good. If a query is slow, **try `MATERIALIZED`** and measure.

---

## 6. Recursive CTEs — When the Query Calls Itself

A **recursive CTE** references **itself**. Used to walk hierarchies, generate
sequences, or process graphs.

### Syntax

```sql
WITH RECURSIVE name AS (
    -- Anchor: the base case
    SELECT ...
    UNION ALL
    -- Recursive step: references the CTE
    SELECT ...
    FROM name
    WHERE ...
)
SELECT * FROM name;
```

- **`WITH RECURSIVE`** — keyword to enable self-reference
- **Anchor** — the starting rows (does not reference the CTE)
- **Recursive step** — references the CTE, produces the next iteration
- **Stops** when the recursive step produces **no new rows**

### Example — generate numbers 1 to 10

```sql
WITH RECURSIVE nums AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM nums WHERE n < 10
)
SELECT n FROM nums;
```

**What it does:**

- **Anchor:** `1` (start)
- **Recursive step:** `n + 1`, as long as `n < 10`
- **Produces:** 1, 2, 3, ..., 10 — stops when `n = 10`

**This pattern is used for:** generating date series, number ranges, path enumeration.

### Example — date series

```sql
WITH RECURSIVE dates AS (
    SELECT DATE '2024-01-01' AS d
    UNION ALL
    SELECT d + INTERVAL '1 day' FROM dates WHERE d < DATE '2024-01-10'
)
SELECT d::DATE FROM dates;
```

**Produces:** Jan 1, 2, 3, …, 10. Useful for **date spines** — joining against
all dates in a range so gaps show up as NULL rather than missing rows.

### Example — hierarchical (not in `bookstore_db`)

```sql
-- Hypothetical: employees.manager_id → employees.id
WITH RECURSIVE org_chart AS (
    -- Anchor: top-level employees (no manager)
    SELECT id, name, manager_id, 1 AS level
    FROM employees
    WHERE manager_id IS NULL

    UNION ALL

    -- Recursive: employees whose manager is in the result
    SELECT e.id, e.name, e.manager_id, oc.level + 1
    FROM employees e
    JOIN org_chart oc ON oc.id = e.manager_id
)
SELECT * FROM org_chart ORDER BY level, name;
```

**What it does:** starting from top-level employees, finds their reports, their
reports' reports, etc. — walking the tree.

**`bookstore_db` has no hierarchy** — books/authors/customers/orders/reviews are flat.
You'd use recursive CTEs for: org charts, category trees, threaded comments,
dependency graphs, bill-of-materials.

### ⚠️ The infinite loop pitfall

```sql
-- ❌ No termination — will run forever
WITH RECURSIVE infinite AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM infinite       -- no WHERE clause!
)
SELECT * FROM infinite;
```

**Always include a `WHERE` that prevents infinite recursion** — or trust that
your data has no cycles. Recursive CTEs with cycles can be stopped with:

```sql
UNION ALL
SELECT ... FROM graph WHERE ... AND NOT (visited_node = any(...))
```

…or in Postgres, `CYCLE` clause (advanced). **For the speedrun: just always
include a termination condition.**

**Rule of thumb:** every recursive CTE has (a) an **anchor** that produces the
first row(s), (b) a **recursive step** that references the CTE, (c) a
**termination condition** that eventually stops it.

---

## 7. CTEs With DML — `WITH ... INSERT` / `UPDATE` / `DELETE`

A CTE can wrap a **data-modifying** statement. You can `INSERT`, `UPDATE`, or
`DELETE` inside a CTE, and the outer query can reference the result:

```sql
WITH inserted AS (
    INSERT INTO bookstore.authors (first_name, last_name, country, birth_year)
    VALUES ('Test', 'Author', 'Testland', 2000)
    RETURNING author_id, first_name, last_name
)
SELECT * FROM inserted;
```

**What it does:** `INSERT` a new author, `RETURNING` the new row, and the outer
`SELECT` displays it.

**Key points:**

- **`RETURNING`** — captures the row(s) affected by the DML
- The outer `SELECT` sees the **returned** rows
- **Useful for:** `INSERT ... RETURNING`, chaining multiple operations

### Chain DML

```sql
WITH new_author AS (
    INSERT INTO bookstore.authors (first_name, last_name, country)
    VALUES ('Octavia', 'Butler', 'USA')
    RETURNING author_id
),
new_book AS (
    INSERT INTO bookstore.books (title, author_id, genre, price)
    SELECT 'Kindred', author_id, 'Sci-Fi', 15.99
    FROM new_author
    RETURNING book_id, title
)
SELECT * FROM new_book;
```

**What it does:** insert an author, then use their generated `author_id` to
insert a book, then return the new book's row.

**This is powerful for multi-step inserts** that depend on generated IDs.

**Cleanup** (from the demo):

```sql
DELETE FROM bookstore.books WHERE title = 'Kindred';
DELETE FROM bookstore.authors WHERE first_name = 'Octavia' AND last_name = 'Butler';
```

---

## 8. CTE vs Temp Table vs View — When to Use Which

You'll see references to all three. Quick comparison:

| | CTE | Temp table | View |
|:---|:---|:---|:---|
| **Scope** | Single query | Session | Persistent |
| **Materialized** | Optional (default inline) | Yes | Optional |
| **Survives the query** | ❌ | ✅ within the session | ✅ forever |
| **Can be indexed** | ❌ | ✅ | ✅ (materialized view) |
| **DML allowed** | ✅ (wrapped) | ✅ | Only via rule/trigger |
| **Use when** | Readable one-query workflow | Reused across multiple queries in a session | Reused across sessions / queries |

**Rule of thumb:** *"Do I need this result once (in the same query)?"* → CTE.
*"Do I need it across multiple queries?"* → temp table or view.
*"Do I need it permanently, but computed?"* → materialized view (Lesson 21).

---

## ⚠️ Common Pitfalls — Summary

| Pitfall | Fix |
|:---|:---|
| CTE referenced "later" CTE in a forward reference | CTEs can only reference ones **defined above** — reorder |
| Recursive CTE with no termination → infinite loop | Always include a `WHERE` that stops the recursion |
| CTE name collides with a real table | Postgres allows shadowing — but don't do it; use distinctive names |
| Expecting CTE to run **once** | By default Postgres **inlines** it — may re-execute per reference. Use `MATERIALIZED` hint |
| `WITH` query ends with a semicolon before the outer `SELECT` | Semicolon goes at the very end — after the outer query |
| CTE with no outer `SELECT` (e.g. only `WITH ...`) | Postgres requires a consumer — the `WITH` block must be followed by `SELECT` / `INSERT` / etc. |
| Expecting CTE to persist beyond the query | It's **scoped** to the current statement — use temp table for session scope |
| Recursive CTE with an `UNION` (not `UNION ALL`) | `UNION` dedupes each iteration — usually slower, sometimes wrong |
| CTE inside a subquery | Not supported — `WITH` must be at the **start** of the statement (or inside a `FROM`-level CTE via `WITH` clause of subquery in PG 12+) |

---

## 🧠 Rule of Thumb

| Need | Use |
|:---|:---|
| Name an intermediate result for readability | `WITH name AS (...)` |
| Reference the same subquery **twice** | CTE — avoids duplication |
| Make a query read **top-to-bottom** | CTE chain — one CTE per step |
| Reuse across **multiple queries** in a session | Temp table (`CREATE TEMP TABLE`) |
| Reuse across **sessions** | View or materialized view (Lesson 21) |
| Force CTE computation **once** | `WITH name AS MATERIALIZED (...)` |
| Prevent CTE re-execution | `MATERIALIZED` hint |
| Generate a **date series** | `WITH RECURSIVE dates AS (...)` |
| Walk a **hierarchy** (org chart, tree) | `WITH RECURSIVE ...` |
| `INSERT` / `UPDATE` / `DELETE` + capture result | `WITH ... AS (INSERT/UPDATE/DELETE ... RETURNING ...) SELECT ...` |
| Chain DML that depends on generated IDs | Multi-CTE with `RETURNING` |
| Recursive CTE **termination** | Always add a `WHERE` that stops the recursion |
| **Avoid** | Deeply nested derived tables — replace with CTE |
| **Avoid** | Recursive CTEs on cyclic graphs without a cycle-guard |

---

## 🧪 Run the Demo

This lesson has a matching SQL file:

📄 **`sql/16_ctes.sql`**

## 🧩 Concepts Introduced

- **CTE** — Common Table Expression; a named subquery defined with `WITH`
- **`WITH name AS (...)`** — the basic syntax
- **Multiple CTEs** — comma-separated; each can reference earlier ones
- **CTE chain** — step-by-step composition; reads top-to-bottom
- **Reuse** — reference a CTE multiple times in the same query
- **`MATERIALIZED` / `NOT MATERIALIZED`** — hints to control CTE inlining
- **Recursive CTE** — `WITH RECURSIVE` — self-referencing; for hierarchies, sequences, date spines
- **Anchor + recursive step** — the two parts of a recursive CTE
- **Termination** — must have a `WHERE` that stops the recursion
- **`WITH ... INSERT/UPDATE/DELETE ... RETURNING`** — DML inside CTEs
- **Chain DML** — multi-CTE inserts that depend on generated IDs
- **`RETURNING`** — capture rows affected by DML
- **CTE vs derived table** — CTE reads top-down; can be reused
- **CTE vs temp table vs view** — scope differences: query vs session vs persistent

---

## ➡️ Next

**`phase2_query_power/20_Window_Functions.md`** — the final lesson of Phase 2. You'll learn
`OVER`, `PARTITION BY`, `ROW_NUMBER`, `RANK`, `LAG`/`LEAD`, running totals,
and moving averages — the tools that turn SQL into a spreadsheet.
