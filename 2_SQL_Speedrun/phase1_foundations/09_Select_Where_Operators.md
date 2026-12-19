# 9. SELECT + WHERE Operators

> **Prerequisite:** `2_CRUD_Operations.md` — you know basic `SELECT`.
> This lesson dives into `WHERE` and the full operator set.

---

## 🎯 What Is `WHERE`?

`WHERE` **filters rows** based on a condition.

```sql
SELECT * FROM ecommerce.customers WHERE city = 'Chicago';
```

Only rows where the condition is true come back.

**`WHERE` runs before any grouping or aggregation.** It's the first thing Postgres does after reading the table.

---

## 📖 The Basic Syntax

```sql
SELECT column1, column2
FROM table_name
WHERE condition;
```

Where `condition` is any expression that evaluates to true, false, or null.

---

## 📖 The Five Operator Families

Every `WHERE` condition uses one of five kinds of operators.

| Family | Purpose | Examples |
|:---|:---|:---|
| **Comparison** | Compare two values | `=`, `!=`, `<`, `>`, `<=`, `>=` |
| **Range** | Check if a value is between two bounds | `BETWEEN`, `NOT BETWEEN` |
| **Search** | Match a pattern | `LIKE`, `ILIKE`, `NOT LIKE` |
| **Membership** | Check if a value is in a set | `IN`, `NOT IN` |
| **Logical** | Combine conditions | `AND`, `OR`, `NOT` |

We'll go through each with real queries against our e-commerce data.

---

## 1. Comparison Operators

| Operator | Meaning |
|:---|:---|
| `=` | Equal to |
| `!=` or `<>` | Not equal to |
| `<` | Less than |
| `>` | Greater than |
| `<=` | Less than or equal to |
| `>=` | Greater than or equal to |

### Equal to

```sql
SELECT product_name, price
FROM ecommerce.products
WHERE in_stock = TRUE;
```

**Result:** only products where `in_stock` is true.

### Not equal to

```sql
SELECT product_name, price
FROM ecommerce.products
WHERE in_stock != TRUE;
```

**Result:** the one product that's out of stock.

`!=` and `<>` are **synonyms**. Both mean "not equal." Pick one and be consistent.

### Less than / greater than

```sql
SELECT product_name, price
FROM ecommerce.products
WHERE price < 15;
```

**Result:** products cheaper than $15.

```sql
SELECT product_name, price
FROM ecommerce.products
WHERE price > 15;
```

**Result:** products more expensive than $15.

### Less than or equal to / greater than or equal to

```sql
SELECT product_name, price
FROM ecommerce.products
WHERE price <= 25.99;
```

**Result:** products up to and including $25.99.

**Key difference from `<`:** `<=` includes the boundary. `<` doesn't.

### ⚠️ Pitfall — `NULL` breaks comparisons

```sql
SELECT * FROM ecommerce.customers WHERE city = NULL;   -- ❌ always 0 rows
```

`NULL` means "unknown." `NULL = NULL` evaluates to `NULL`, not `TRUE`. So this returns **nothing**.

**Correct way to check for null:**

```sql
SELECT * FROM ecommerce.customers WHERE city IS NULL;      -- ✅
SELECT * FROM ecommerce.customers WHERE city IS NOT NULL;  -- ✅
```

`IS NULL` and `IS NOT NULL` are the only ways to compare against nulls.

---

## 2. Range Operators

### `BETWEEN`

```sql
SELECT product_name, price
FROM ecommerce.products
WHERE price BETWEEN 10 AND 30;
```

**Equivalent to:**

```sql
WHERE price >= 10 AND price <= 30
```

**Key point:** `BETWEEN` is **inclusive** on both ends. Values exactly 10 or exactly 30 are included.

### `NOT BETWEEN`

```sql
SELECT product_name, price
FROM ecommerce.products
WHERE price NOT BETWEEN 10 AND 30;
```

Products outside the range.

### ⚠️ Pitfall — `BETWEEN` with dates

```sql
-- ❌ Misses orders on 2025-11-06 itself
WHERE order_date BETWEEN '2025-11-01' AND '2025-11-06'
```

If `order_date` is a `TIMESTAMP` (which has time), `'2025-11-06'` is midnight. Orders on Nov 6 afternoon are **after** that timestamp and get excluded.

**Fix:** use `<` on the next day:

```sql
WHERE order_date >= '2025-11-01' AND order_date < '2025-11-07'
```

This is a common DE gotcha.

---

## 3. Search Operators

### `LIKE` — pattern matching

Two wildcards:

| Wildcard | Matches |
|:---|:---|
| `%` | Any sequence of characters (zero or more) |
| `_` | Exactly one character |

```sql
SELECT product_name
FROM ecommerce.products
WHERE product_name LIKE '%mouse%';
```

**Result:** products with "mouse" anywhere in the name.

```sql
SELECT product_name
FROM ecommerce.products
WHERE product_name LIKE 'Wireless%';
```

**Result:** products starting with "Wireless".

```sql
SELECT product_name
FROM ecommerce.products
WHERE product_name LIKE '%Mug';
```

**Result:** products ending in "Mug".

### `ILIKE` — case-insensitive pattern matching

```sql
SELECT product_name
FROM ecommerce.products
WHERE product_name ILIKE '%MOUSE%';
```

Same as `LIKE` but ignores case. **Postgres-specific** — MySQL uses `LIKE` for this by default.

### `NOT LIKE`

```sql
SELECT product_name
FROM ecommerce.products
WHERE product_name NOT LIKE '%mouse%';
```

Products **without** "mouse" in the name.

### ⚠️ Pitfall — `LIKE` is case-sensitive

```sql
WHERE product_name LIKE '%mouse%'    -- ❌ matches 'mouse' but not 'Mouse'
WHERE product_name ILIKE '%mouse%'   -- ✅ matches both
```

**Postgres is case-sensitive for `LIKE`.** Use `ILIKE` when you don't care about case.

---

## 4. Membership Operators

### `IN`

```sql
SELECT product_name, category
FROM ecommerce.products
WHERE category IN ('Electronics', 'Home & Kitchen');
```

**Equivalent to:**

```sql
WHERE category = 'Electronics' OR category = 'Home & Kitchen'
```

`IN` is shorter and easier to read when comparing against many values.

```sql
SELECT * FROM ecommerce.customers
WHERE city IN ('Chicago', 'Houston', 'Miami');
```

### `NOT IN`

```sql
SELECT * FROM ecommerce.customers
WHERE city NOT IN ('Chicago', 'Houston');
```

### ⚠️ Pitfall — `NOT IN` with `NULL`

If the list contains `NULL`, `NOT IN` returns **no rows**:

```sql
WHERE city NOT IN ('Chicago', NULL);   -- ❌ always 0 rows
```

Why? Because `city != NULL` is `NULL` (unknown), so the whole condition is never `TRUE`.

**Fix:** never put `NULL` in an `IN` list. Or use `IS NOT NULL` separately.

---

## 5. Logical Operators

### `AND` — both conditions must be true

```sql
SELECT product_name, price
FROM ecommerce.products
WHERE price < 50 AND in_stock = TRUE;
```

### `OR` — at least one condition must be true

```sql
SELECT product_name, price
FROM ecommerce.products
WHERE price < 15 OR price > 50;
```

### `NOT` — inverts the condition

```sql
SELECT product_name, price
FROM ecommerce.products
WHERE NOT (price < 15);
```

### Combining them

```sql
SELECT product_name, price, category
FROM ecommerce.products
WHERE (category = 'Electronics' OR category = 'Home & Kitchen')
  AND price > 15
  AND in_stock = TRUE;
```

### ⚠️ Operator precedence — this WILL bite you

**`AND` binds tighter than `OR`.** So:

```sql
WHERE a OR b AND c
```

Is parsed as:

```sql
WHERE a OR (b AND c)
```

Not:

```sql
WHERE (a OR b) AND c
```

**Fix:** always use parentheses when mixing `AND` and `OR`:

```sql
WHERE (a OR b) AND c   -- ✅ unambiguous
```

**Rule of thumb:** if you're mixing `AND` and `OR`, use parentheses. Always.

---

## 📖 Order of Evaluation

`WHERE` is evaluated in a specific place in the query:

```
FROM        → load the table
WHERE       → filter rows          ← you are here
GROUP BY    → group rows
HAVING      → filter groups
SELECT      → pick columns
ORDER BY    → sort
LIMIT       → trim
```

**Consequence:** you can't use `SELECT` column aliases in `WHERE`.

```sql
-- ❌ total is defined in SELECT; WHERE runs first
SELECT price * quantity AS total
FROM ecommerce.orders
WHERE total > 100;

-- ✅ Repeat the expression
SELECT price * quantity AS total
FROM ecommerce.orders
WHERE price * quantity > 100;
```

We'll see this again with `GROUP BY` and `HAVING` in Lesson 12.

---

## 🧠 Rule of Thumb

| Need | Use |
|:---|:---|
| Check for equality | `=` |
| Check for inequality | `!=` or `<>` |
| Compare against null | `IS NULL` / `IS NOT NULL` — never `=` |
| Check a range | `BETWEEN` |
| Match a pattern | `LIKE` (case-sensitive) or `ILIKE` (case-insensitive) |
| Compare against many values | `IN` |
| Combine conditions | `AND` / `OR` / `NOT` — parentheses for mixed |

---

## ⚠️ Common Pitfalls — Summary

| Pitfall | Fix |
|:---|:---|
| `WHERE x = NULL` returns nothing | Use `IS NULL` |
| `BETWEEN '2025-11-01' AND '2025-11-06'` misses Nov 6 | Use `< '2025-11-07'` |
| `LIKE '%Mouse%'` misses `'mouse'` | Use `ILIKE` |
| `NOT IN (list, NULL)` returns nothing | Remove `NULL` from the list |
| `WHERE a OR b AND c` groups wrongly | Add parentheses: `WHERE (a OR b) AND c` |
| Using a `SELECT` alias in `WHERE` | Repeat the expression or use a subquery |

---

## 🧪 Run the Demo

This lesson has a matching SQL file:

📄 **`sql/06_select_where.sql`**

It walks through every operator family against the e-commerce data.

### Block 1 — Comparison operators

```sql
-- Equal
SELECT product_name, price FROM ecommerce.products WHERE in_stock = TRUE;

-- Not equal
SELECT product_name, price FROM ecommerce.products WHERE in_stock != TRUE;

-- Less than
SELECT product_name, price FROM ecommerce.products WHERE price < 15;

-- Greater than
SELECT product_name, price FROM ecommerce.products WHERE price > 15;

-- Less than or equal
SELECT product_name, price FROM ecommerce.products WHERE price <= 25.99;
```

### Block 2 — Range

```sql
SELECT product_name, price FROM ecommerce.products WHERE price BETWEEN 10 AND 30;
```

### Block 3 — Search

```sql
SELECT product_name FROM ecommerce.products WHERE product_name LIKE '%Mug%';
SELECT product_name FROM ecommerce.products WHERE product_name ILIKE '%MUG%';
SELECT product_name FROM ecommerce.products WHERE product_name LIKE 'Wireless%';
SELECT product_name FROM ecommerce.products WHERE product_name LIKE '%Mouse';
```

### Block 4 — Membership

```sql
SELECT product_name, category
FROM ecommerce.products
WHERE category IN ('Electronics', 'Home & Kitchen');
```

### Block 5 — Logical

```sql
-- AND
SELECT product_name, price FROM ecommerce.products
WHERE price < 50 AND in_stock = TRUE;

-- OR
SELECT product_name, price FROM ecommerce.products
WHERE price < 15 OR price > 50;

-- NOT
SELECT product_name, price FROM ecommerce.products
WHERE NOT (price < 15);

-- Parentheses
SELECT product_name, price, category FROM ecommerce.products
WHERE (category = 'Electronics' OR category = 'Home & Kitchen')
  AND price > 15;
```

### Block 6 — NULL handling

```sql
-- These return nothing (comparing to NULL with =)
SELECT * FROM ecommerce.customers WHERE city = NULL;

-- Correct ways
SELECT * FROM ecommerce.customers WHERE city IS NULL;
SELECT * FROM ecommerce.customers WHERE city IS NOT NULL;
```

### Block 7 — Bonus: `ON CONFLICT`

```sql
-- Insert if new, skip if exists
INSERT INTO ecommerce.customers (first_name, email)
VALUES ('Ava', 'ava.brown@example.com')
ON CONFLICT (email) DO NOTHING;

-- Insert or update if exists
INSERT INTO ecommerce.customers (first_name, email)
VALUES ('Ava', 'ava.brown@example.com')
ON CONFLICT (email) DO UPDATE
SET first_name = EXCLUDED.first_name;
```

`EXCLUDED` refers to the row Postgres tried to insert — its values are available in the `DO UPDATE` clause.

---

## 🧩 Concepts Introduced

- **`WHERE`** — filter rows
- **Comparison operators** — `=`, `!=`, `<`, `>`, `<=`, `>=`
- **`IS NULL` / `IS NOT NULL`** — the only way to compare to null
- **`BETWEEN`** — inclusive range
- **`LIKE` / `ILIKE`** — pattern matching with `%` and `_`
- **`IN` / `NOT IN`** — membership
- **`AND` / `OR` / `NOT`** — logical combination
- **Operator precedence** — `AND` binds tighter than `OR`
- **Query evaluation order** — `WHERE` runs before `SELECT`
- **`ON CONFLICT`** — insert-or-skip, insert-or-update
- **`EXCLUDED`** — the pseudo-table holding the conflicting row

---

## ➡️ Next

**`phase1_foundations/10_Order_By_Limit_Fetch.md`** — how to control the order of results
and limit how many come back. Small lesson, but you'll use it in almost
every query.
