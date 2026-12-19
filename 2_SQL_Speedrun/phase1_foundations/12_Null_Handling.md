# 12. NULL Handling

> **Prerequisite:** `phase1_foundations/11_Aggregations_GroupBy_Having.md` — you can group and aggregate rows.

---

## 🎯 What Is `NULL`?

`NULL` means **"unknown"** or **"not present"**. It's not zero. It's not an empty string. It's the **absence of a value**.

This is the single most misunderstood concept in SQL — and it breaks more queries than anything else.

---

## 🧠 The Key Fact

**`NULL` is not equal to anything — not even to another `NULL`.**

```sql
NULL = NULL           -- → NULL (unknown), not TRUE
NULL != NULL          -- → NULL (unknown), not TRUE
NULL = 5              -- → NULL (unknown)
NULL != 5             -- → NULL (unknown)
```

**Why?** Because `NULL` means "we don't know." Comparing two unknowns gives another unknown.

This is **not** the same as in Python, where `None == None` is `True`.

---

## ⚠️ The Biggest Pitfall

```sql
-- ❌ This returns NOTHING
SELECT * FROM ecommerce.customers WHERE city = NULL;
```

Beginners write this constantly. **It never returns rows.** Why?

- `city = NULL` evaluates to `NULL` (unknown)
- `WHERE` only keeps rows where the condition is `TRUE`
- `NULL` is not `TRUE`, so nothing matches

**The correct way:**

```sql
-- ✅ This works
SELECT * FROM ecommerce.customers WHERE city IS NULL;
```

**`IS NULL` and `IS NOT NULL` are the only ways to test for null.**

---

## 📖 Detecting `NULL`

### `IS NULL`

```sql
SELECT * FROM ecommerce.customers WHERE phone IS NULL;
```

Rows where `phone` is missing.

### `IS NOT NULL`

```sql
SELECT * FROM ecommerce.customers WHERE phone IS NOT NULL;
```

Rows where `phone` has a value.

### `IS DISTINCT FROM` — null-safe comparison

Postgres has a special operator for null-safe comparison:

```sql
SELECT * FROM ecommerce.customers WHERE city IS DISTINCT FROM 'Chicago';
```

**What it does:** like `!=` but treats `NULL` as a real value.

| Expression | Result |
|:---|:---|
| `'NY' != 'Chicago'` | `TRUE` |
| `'Chicago' != 'Chicago'` | `FALSE` |
| `NULL != 'Chicago'` | `NULL` |
| `'NY' IS DISTINCT FROM 'Chicago'` | `TRUE` |
| `'Chicago' IS DISTINCT FROM 'Chicago'` | `FALSE` |
| `NULL IS DISTINCT FROM 'Chicago'` | `TRUE` |

Use `IS DISTINCT FROM` when you want `NULL` to actually be compared.

**Opposite:** `IS NOT DISTINCT FROM` — null-safe equality.

---

## 📖 `NULL` in Aggregates

**Aggregate functions ignore `NULL`.**

```sql
SELECT COUNT(*) FROM ecommerce.customers;        -- counts all rows
SELECT COUNT(phone) FROM ecommerce.customers;    -- counts non-null phones
SELECT AVG(price) FROM ecommerce.products;       -- averages non-null prices
SELECT SUM(price) FROM ecommerce.products;       -- sums non-null prices
```

**Implications:**
- `COUNT(*)` and `COUNT(column)` differ if the column has nulls
- `AVG` divides by the count of non-null values, not total rows
- `SUM` of all-null column returns `NULL`, not `0`

---

## 📖 `NULL` in `WHERE`

### `AND` / `OR` with `NULL`

This is where it gets tricky. SQL uses **three-valued logic**: `TRUE`, `FALSE`, `NULL`.

| Expression | Result |
|:---|:---|
| `TRUE AND NULL` | `NULL` |
| `FALSE AND NULL` | `FALSE` |
| `TRUE OR NULL` | `TRUE` |
| `FALSE OR NULL` | `NULL` |
| `NOT NULL` | `NULL` |

**Rule:** `WHERE` only keeps rows where the condition is `TRUE`. `FALSE` and `NULL` both get filtered out.

### Example

```sql
SELECT * FROM ecommerce.customers
WHERE city = 'Chicago' OR state = 'TX';
```

If `city = 'Chicago'` is `TRUE`, the whole thing is `TRUE` (kept).
If `city` is `NULL` and `state = 'TX'` is `FALSE`, the whole thing is `NULL` (dropped).

---

## 📖 `COALESCE` — Replace `NULL` with a Value

`COALESCE` returns the **first non-null** value from its arguments.

```sql
SELECT COALESCE(phone, 'No phone') AS contact
FROM ecommerce.customers;
```

**What it does:** if `phone` is `NULL`, use `'No phone'`. Otherwise, show the phone.

### Multiple fallbacks

```sql
COALESCE(phone, email, 'No contact')
```

Returns `phone` if present, else `email` if present, else `'No contact'`.

### Common uses

| Use case | Example |
|:---|:---|
| Replace null with a default | `COALESCE(price, 0)` |
| Fall back across columns | `COALESCE(phone, email)` |
| Make aggregates null-safe | `COALESCE(SUM(x), 0)` |
| Handle join misses | `COALESCE(c.first_name, 'Unknown')` |

---

## 📖 `NULLIF` — Turn a Value into `NULL`

`NULLIF(a, b)` returns `NULL` if `a = b`, otherwise returns `a`.

```sql
SELECT NULLIF(price, 0) FROM ecommerce.products;
```

**What it does:** if `price` is `0`, return `NULL`. Otherwise, return `price`.

### Why is this useful?

**Prevent divide-by-zero:**

```sql
SELECT total / NULLIF(count, 0) FROM stats;
```

If `count = 0`, `NULLIF(count, 0)` returns `NULL`. Division by `NULL` returns `NULL` (not an error) — safer than crashing.

### Other uses

| Use case | Example |
|:---|:---|
| Convert sentinel to null | `NULLIF(status, 'unknown')` |
| Avoid divide-by-zero | `x / NULLIF(y, 0)` |
| Normalize placeholder values | `NULLIF(phone, '000-000-0000')` |

---

## 📖 `COALESCE` + `NULLIF` = Powerful Combo

```sql
SELECT COALESCE(NULLIF(phone, ''), 'No phone') AS contact
FROM ecommerce.customers;
```

**What it does:**
1. `NULLIF(phone, '')` — if `phone` is an empty string, make it `NULL`
2. `COALESCE(..., 'No phone')` — if it's `NULL` (either originally or after step 1), use `'No phone'`

This normalizes **empty strings** and **nulls** into a single fallback.

---

## 📖 `NULL` in Different Contexts

| Context | Behavior |
|:---|:---|
| `SELECT` | Returns `NULL` as `NULL` |
| `WHERE` | `NULL` is filtered out (not `TRUE`) |
| `GROUP BY` | All `NULL`s form one group |
| `ORDER BY` | Sorts last (asc) or first (desc) by default |
| `COUNT(*)` | Includes `NULL` rows |
| `COUNT(col)` | Excludes `NULL`s |
| `SUM` / `AVG` | Ignores `NULL`s |
| `UNIQUE` constraint | Allows multiple `NULL`s |
| `PRIMARY KEY` | Doesn't allow `NULL` |
| `FOREIGN KEY` | Allows `NULL` (means "no reference") |
| `JOIN` | `NULL` doesn't match anything (use `IS NULL` or `IS DISTINCT FROM`) |

---

## 🧠 Rule of Thumb

| Need | Use |
|:---|:---|
| Check for null | `IS NULL` / `IS NOT NULL` — never `=` |
| Compare null-safely | `IS DISTINCT FROM` / `IS NOT DISTINCT FROM` |
| Replace null with default | `COALESCE(x, default)` |
| Turn a value into null | `NULLIF(x, sentinel)` |
| Avoid divide-by-zero | `x / NULLIF(y, 0)` |
| Empty table sum | `COALESCE(SUM(x), 0)` |
| Nulls in `ORDER BY` | `NULLS FIRST` / `NULLS LAST` |

---

## ⚠️ Common Pitfalls — Summary

| Pitfall | Fix |
|:---|:---|
| `WHERE x = NULL` returns nothing | Use `IS NULL` |
| `NOT IN (list, NULL)` returns nothing | Remove `NULL` from the list |
| `SUM` of empty set returns `NULL` | Wrap in `COALESCE` |
| `AVG` includes `NULL` rows in divisor | It doesn't — but be aware |
| `NULL + 5` returns `NULL` | Use `COALESCE(x, 0) + 5` |
| `COUNT(*)` and `COUNT(col)` give different results | Understand the difference |
| `NULL` in `JOIN` condition | Use `IS NOT DISTINCT FROM` if needed |
| Concatenating `NULL` | `'a' || NULL` → `NULL`; use `COALESCE` |

---

## 🧪 Run the Demo

This lesson has a matching SQL file:

📄 **`sql/09_null_case.sql`**

### Block 1 — Comparing to `NULL`

```sql
-- ❌ Returns nothing
SELECT * FROM ecommerce.customers WHERE city = NULL;

-- ✅ Correct
SELECT * FROM ecommerce.customers WHERE city IS NULL;
SELECT * FROM ecommerce.customers WHERE city IS NOT NULL;
```

### Block 2 — `NULL` arithmetic

```sql
-- Any arithmetic with NULL is NULL
SELECT 5 + NULL AS result;         -- NULL
SELECT NULL * 10 AS result;        -- NULL
SELECT 'a' || NULL AS result;      -- NULL
```

### Block 3 — `COALESCE`

```sql
-- Replace NULL with a fallback
SELECT
    customer_id,
    first_name,
    COALESCE(phone, 'No phone') AS phone
FROM ecommerce.customers;

-- Multiple fallbacks
SELECT
    customer_id,
    COALESCE(phone, email, 'No contact') AS best_contact
FROM ecommerce.customers;
```

### Block 4 — `NULLIF`

```sql
-- Turn 0 prices into NULL
SELECT
    product_name,
    price,
    NULLIF(price, 0) AS price_if_not_free
FROM ecommerce.products;

-- Avoid divide-by-zero
SELECT 100 / NULLIF(0, 0) AS safe_division;   -- NULL, not an error
```

### Block 5 — `COALESCE` + `NULLIF`

```sql
-- Normalize both NULLs and empty strings
SELECT
    customer_id,
    COALESCE(NULLIF(phone, ''), 'No phone') AS phone
FROM ecommerce.customers;
```

### Block 6 — `NULL` in aggregates

```sql
-- COUNT(*) vs COUNT(column)
SELECT
    COUNT(*)          AS all_rows,
    COUNT(phone)      AS rows_with_phone,
    COUNT(city)       AS rows_with_city
FROM ecommerce.customers;

-- SUM of empty set is NULL
SELECT SUM(price) AS total
FROM ecommerce.products
WHERE 1 = 0;

-- Wrap to get 0 instead
SELECT COALESCE(SUM(price), 0) AS total
FROM ecommerce.products
WHERE 1 = 0;
```

### Block 7 — `NULL` in `ORDER BY`

```sql
SELECT product_name, category
FROM ecommerce.products
ORDER BY category ASC NULLS LAST;

SELECT product_name, category
FROM ecommerce.products
ORDER BY category DESC NULLS FIRST;
```

### Block 8 — `NULL` in `GROUP BY`

```sql
-- All NULLs in one group
SELECT
    COALESCE(category, 'Uncategorized') AS cat,
    COUNT(*) AS num
FROM ecommerce.products
GROUP BY category
ORDER BY cat;
```

### Block 9 — `NULL` with `ON CONFLICT`

```sql
-- NULL emails don't conflict (unique allows multiple NULLs)
INSERT INTO ecommerce.customers (first_name, email)
VALUES ('Test', NULL)
ON CONFLICT (email) DO NOTHING;

SELECT customer_id, first_name, email
FROM ecommerce.customers
WHERE email IS NULL;

-- Clean up
-- DELETE FROM ecommerce.customers WHERE first_name = 'Test' AND email IS NULL;
```

---

## 🧩 Concepts Introduced

- **`NULL`** — means "unknown," not zero or empty
- **Three-valued logic** — `TRUE`, `FALSE`, `NULL`
- **`IS NULL` / `IS NOT NULL`** — the only correct null checks
- **`IS DISTINCT FROM` / `IS NOT DISTINCT FROM`** — null-safe comparison
- **`COALESCE`** — replace null with a fallback
- **`NULLIF`** — turn a value into null
- **`COALESCE(NULLIF(...))` pattern** — normalize empty strings and nulls
- **`NULL` in aggregates** — ignored by `SUM`, `AVG`, `COUNT(col)`
- **`NULL` in `GROUP BY`** — forms its own group
- **`NULL` in `ORDER BY`** — controlled by `NULLS FIRST` / `NULLS LAST`
- **`UNIQUE` allows multiple `NULL`s**

---

## ➡️ Next

**`phase1_foundations/13_Case_Conditional_Logic.md`** — `CASE` is SQL's if-then-else. It brings
conditional logic into queries, letting you produce different values
based on conditions. We'll cover both forms (`CASE WHEN` and `CASE expr WHEN`).
