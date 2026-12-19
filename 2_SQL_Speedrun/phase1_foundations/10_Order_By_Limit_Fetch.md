# 10. ORDER BY / LIMIT / FETCH

> **Prerequisite:** `9_Select_Where_Operators.md` — you can filter rows with `WHERE`.

---

## 🎯 Why This Lesson Exists

`WHERE` filters **which rows** come back. `ORDER BY` and `LIMIT` control **how many** come back, and in **what order**.

Without `ORDER BY`, Postgres returns rows in whatever order it finds them — which can change between runs. This is a common source of bugs.

---

## 📖 `ORDER BY` — Sort the Results

```sql
SELECT product_name, price
FROM ecommerce.products
ORDER BY price;
```

**What it does:** sorts the result set by the `price` column.

### Ascending (default)

```sql
ORDER BY price              -- ascending
ORDER BY price ASC          -- same thing, explicit
```

Smallest first, largest last.

### Descending

```sql
ORDER BY price DESC
```

Largest first, smallest last.

### Sort by multiple columns

```sql
SELECT product_name, category, price
FROM ecommerce.products
ORDER BY category ASC, price DESC;
```

**How it works:**
1. First, sort by `category` (ascending)
2. Within each category, sort by `price` (descending)

**Example output:**

| product_name | category | price |
|:---|:---|:---|
| Wireless Mouse | Electronics | 25.99 |
| Bluetooth Headphones | Electronics | 79.50 |
| Coffee Mug | Home & Kitchen | 12.99 |
| Desk Lamp | Home & Kitchen | 0.00 |

Within `Electronics`, prices descend. Within `Home & Kitchen`, prices descend.

### Sort by an expression

```sql
SELECT product_name, price, price * 0.9 AS discounted
FROM ecommerce.products
ORDER BY price * 0.9 DESC;
```

You can sort by any expression, not just a column.

### Sort by column alias

```sql
SELECT product_name, price * 0.9 AS discounted
FROM ecommerce.products
ORDER BY discounted DESC;
```

**Unlike `WHERE`, `ORDER BY` can use `SELECT` aliases.** This is because `ORDER BY` runs *after* `SELECT`.

### Sort by column position (avoid)

```sql
SELECT product_name, price
FROM ecommerce.products
ORDER BY 2 DESC;   -- 2 = second column (price)
```

**Works, but don't do it.** Fragile — if you reorder the `SELECT`, the sort breaks. Always name the column.

### NULL sorting

By default, `NULL`s sort **last in ascending order** and **first in descending**:

```sql
SELECT product_name, category
FROM ecommerce.products
ORDER BY category ASC NULLS LAST;
```

You can control it explicitly:

```sql
ORDER BY category ASC NULLS LAST     -- nulls at the end
ORDER BY category ASC NULLS FIRST    -- nulls at the start
ORDER BY category DESC NULLS LAST
ORDER BY category DESC NULLS FIRST
```

**Postgres default:** `NULLS LAST` for `ASC`, `NULLS FIRST` for `DESC`. This is the *opposite* of MySQL and SQL Server. Always be explicit if nulls matter.

---

## 📖 `LIMIT` — Cap the Number of Rows

```sql
SELECT product_name, price
FROM ecommerce.products
ORDER BY price DESC
LIMIT 3;
```

**What it does:** returns only the first 3 rows of the sorted result.

**Critical rule:** always pair `LIMIT` with `ORDER BY`. Without it, you get 3 arbitrary rows.

### `OFFSET` — Skip rows

```sql
SELECT product_name, price
FROM ecommerce.products
ORDER BY price DESC
LIMIT 3
OFFSET 1;
```

**What it does:**
- Sort by price descending
- Skip the first row (`OFFSET 1`)
- Return the next 3 rows

**Common use — pagination:**

```sql
-- Page 1
SELECT * FROM ecommerce.products ORDER BY product_id LIMIT 10 OFFSET 0;

-- Page 2
SELECT * FROM ecommerce.products ORDER BY product_id LIMIT 10 OFFSET 10;

-- Page 3
SELECT * FROM ecommerce.products ORDER BY product_id LIMIT 10 OFFSET 20;
```

### ⚠️ Pitfall — `OFFSET` is slow on large tables

`OFFSET 1000000` still scans the first 1 million rows before returning anything. For deep pagination, use **keyset pagination** instead:

```sql
SELECT * FROM ecommerce.products
WHERE product_id > 1000000
ORDER BY product_id
LIMIT 10;
```

This is a **DE-level concern** — we'll revisit in SQL Deep Dive.

---

## 📖 `FETCH` — SQL-Standard `LIMIT`

`FETCH` does what `LIMIT` does, but it's the SQL standard form:

```sql
SELECT product_name, price
FROM ecommerce.products
ORDER BY price DESC
FETCH FIRST 3 ROWS ONLY;
```

### Differences from `LIMIT`

| | `LIMIT` | `FETCH` |
|:---|:---|:---|
| Standard | Postgres-specific | SQL standard |
| Offset support | `LIMIT ... OFFSET ...` | `OFFSET ... FETCH ...` |
| Readability | Common, familiar | More verbose |

### `FETCH` with `OFFSET`

```sql
SELECT product_name, price
FROM ecommerce.products
ORDER BY price DESC
OFFSET 1 ROWS
FETCH NEXT 3 ROWS ONLY;
```

### `WITH TIES` — include rows that tie at the boundary

```sql
SELECT product_name, price
FROM ecommerce.products
ORDER BY price DESC
FETCH FIRST 3 ROWS WITH TIES;
```

If multiple rows have the same price as the 3rd row, they all come back. Useful for top-N reports.

**`LIMIT` can't do this.** `FETCH` is more powerful.

### Which should you use?

**Either works.** `LIMIT` is more common in Postgres, but `FETCH` is portable.

For this module:
- **`LIMIT`** — for quick interactive queries
- **`FETCH`** — when you want SQL-standard syntax or `WITH TIES`

---

## 📖 The Full Query Order

Here's the final word on the order of SQL clauses:

```
FROM        → load the table
WHERE       → filter rows
GROUP BY    → group rows
HAVING      → filter groups
SELECT      → pick columns
ORDER BY    → sort                ← you are here
LIMIT       → trim the results
```

Two consequences:

1. **`ORDER BY` can use `SELECT` aliases** — because it runs after `SELECT`.
2. **`WHERE` cannot use `SELECT` aliases** — because it runs before.

Remember this. It explains a huge class of beginner errors.

---

## 🧠 Rule of Thumb

| Need | Do this |
|:---|:---|
| Sort results | Always add `ORDER BY` |
| Get the top N | `ORDER BY col DESC LIMIT N` |
| Get the bottom N | `ORDER BY col ASC LIMIT N` |
| Skip the first N rows | `OFFSET N` |
| Sort with nulls controlled | `NULLS FIRST` / `NULLS LAST` |
| SQL-standard top-N | `FETCH FIRST N ROWS ONLY` |
| Include tied rows | `FETCH FIRST N ROWS WITH TIES` |

---

## ⚠️ Common Pitfalls

### 1. `LIMIT` without `ORDER BY`

```sql
-- ❌ 5 random rows, order varies between runs
SELECT * FROM ecommerce.products LIMIT 5;
```

**Always pair `LIMIT` with `ORDER BY`.** Otherwise the result is non-deterministic.

### 2. Assuming default `NULL` handling

Postgres defaults `NULL`s to `LAST` in `ASC` and `FIRST` in `DESC`. Other databases differ. If `NULL` placement matters, **always be explicit**.

### 3. `ORDER BY` a column not in the `SELECT`

```sql
SELECT product_name FROM ecommerce.products ORDER BY price;
```

**This works.** `ORDER BY` can sort by a column that's not in the output. You just won't see the column in the results.

### 4. `OFFSET` deep pagination

Very large `OFFSET` values are slow — the query still scans all skipped rows. Use `WHERE id > last_seen_id` for large pagination.

### 5. Assuming `LIMIT` is on the same table as `WHERE`

```sql
SELECT * FROM ecommerce.orders WHERE quantity > 2 ORDER BY order_date LIMIT 5;
```

Order of execution:
1. `FROM` — read `orders`
2. `WHERE` — keep rows where `quantity > 2`
3. `ORDER BY` — sort by date
4. `LIMIT` — return the first 5

**`LIMIT` applies after `WHERE` and `ORDER BY`.** It caps the *filtered, sorted* set.

---

## 🧪 Run the Demo

This lesson has a matching SQL file:

📄 **`sql/07_order_limit.sql`**

### Block 1 — `ORDER BY` single column

```sql
SELECT product_name, price FROM ecommerce.products ORDER BY price;
SELECT product_name, price FROM ecommerce.products ORDER BY price DESC;
```

### Block 2 — `ORDER BY` multiple columns

```sql
SELECT product_name, category, price
FROM ecommerce.products
ORDER BY category ASC, price DESC;
```

### Block 3 — `ORDER BY` an expression or alias

```sql
SELECT product_name, price * 0.9 AS discounted
FROM ecommerce.products
ORDER BY discounted DESC;
```

### Block 4 — `NULL` handling

```sql
SELECT product_name, category
FROM ecommerce.products
ORDER BY category ASC NULLS LAST;
```

### Block 5 — `LIMIT`

```sql
SELECT product_name, price
FROM ecommerce.products
ORDER BY price DESC
LIMIT 3;
```

### Block 6 — `LIMIT` with `OFFSET`

```sql
SELECT product_name, price
FROM ecommerce.products
ORDER BY price DESC
LIMIT 2
OFFSET 1;
```

### Block 7 — `FETCH`

```sql
SELECT product_name, price
FROM ecommerce.products
ORDER BY price DESC
FETCH FIRST 2 ROWS ONLY;
```

### Block 8 — `FETCH ... WITH TIES`

```sql
SELECT product_name, category, price
FROM ecommerce.products
ORDER BY category, price DESC
FETCH FIRST 2 ROWS WITH TIES;
```

---

## 🧩 Concepts Introduced

- **`ORDER BY`** — sort the result
- **`ASC` / `DESC`** — sort direction
- **Multi-column sort** — hierarchy of sort keys
- **`ORDER BY` an expression** — sort by computed values
- **`ORDER BY` an alias** — allowed because `ORDER BY` runs after `SELECT`
- **`NULLS FIRST` / `NULLS LAST`** — control where nulls go
- **`LIMIT`** — cap the number of rows
- **`OFFSET`** — skip the first N rows
- **`FETCH FIRST N ROWS ONLY`** — SQL-standard `LIMIT`
- **`WITH TIES`** — include rows tied at the boundary
- **Full query order** — `FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT`

---

## ➡️ Next

**`phase1_foundations/11_Aggregations_GroupBy_Having.md`** — how to summarize data: `COUNT`, `SUM`,
`AVG`, `MIN`, `MAX`, and the `GROUP BY` / `HAVING` clauses that turn
individual rows into summary rows.
