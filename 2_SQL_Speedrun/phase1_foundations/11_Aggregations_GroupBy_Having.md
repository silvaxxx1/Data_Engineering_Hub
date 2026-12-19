# 11. Aggregations / GROUP BY / HAVING

> **Prerequisite:** `phase1_foundations/10_Order_By_Limit_Fetch.md` — you can sort and limit results.

---

## 🎯 What Are Aggregations?

An **aggregate function** takes many rows and returns **one value**.

```sql
SELECT COUNT(*) FROM ecommerce.customers;
```

**Result:** `6` — one number, summarizing six rows.

Aggregations are how SQL turns raw data into insight:
- How many customers?
- What's the average price?
- What's the highest order quantity?

---

## 📖 The Five Aggregate Functions

| Function | What It Does | Example |
|:---|:---|:---|
| `COUNT` | Counts rows | `COUNT(*)` |
| `SUM` | Adds up a numeric column | `SUM(price)` |
| `AVG` | Averages a numeric column | `AVG(price)` |
| `MIN` | Smallest value | `MIN(price)` |
| `MAX` | Largest value | `MAX(price)` |

---

### `COUNT`

Counts rows.

```sql
SELECT COUNT(*) FROM ecommerce.customers;   -- 6
```

### `COUNT(column)` vs `COUNT(*)`

| Expression | Counts |
|:---|:---|
| `COUNT(*)` | All rows, including those with nulls |
| `COUNT(column)` | Only rows where `column IS NOT NULL` |

```sql
-- Counts all customers
SELECT COUNT(*) FROM ecommerce.customers;

-- Counts only customers with a phone number
SELECT COUNT(phone) FROM ecommerce.customers;
```

These give **different results** if some rows have `NULL` in that column.

### `COUNT(DISTINCT column)`

Counts unique values.

```sql
SELECT COUNT(DISTINCT city) FROM ecommerce.customers;
```

**Result:** number of distinct cities customers live in.

**Commonly used for:**
- Unique users
- Distinct products ordered
- Number of unique combinations

---

### `SUM`

Adds numeric values.

```sql
SELECT SUM(price) FROM ecommerce.products;
```

**Result:** the total price of all products.

**Note:** `SUM` ignores `NULL`s. If a column has `NULL` for every row, `SUM` returns `NULL` (not 0).

### `AVG`

Averages numeric values.

```sql
SELECT AVG(price) FROM ecommerce.products;
```

**Result:** the mean price.

**Pitfall:** `AVG` ignores `NULL`. If half the rows have null prices, the average is over the *non-null* half, not all rows.

### `MIN` and `MAX`

Find the smallest and largest values.

```sql
SELECT MIN(price), MAX(price) FROM ecommerce.products;
```

**Result:** cheapest and most expensive products.

`MIN` and `MAX` work on **any** type — numbers, dates, strings.

```sql
SELECT MIN(order_date), MAX(order_date) FROM ecommerce.orders;
```

**Result:** earliest and latest order dates.

---

## 📖 Combining Aggregates

Multiple aggregates in one query:

```sql
SELECT
    COUNT(*)      AS total_products,
    SUM(price)    AS total_value,
    AVG(price)    AS avg_price,
    MIN(price)    AS cheapest,
    MAX(price)    AS most_expensive
FROM ecommerce.products;
```

**Result:** one row summarizing all products.

---

## 📖 `GROUP BY` — Aggregate Per Group

So far, aggregates collapse the entire table into one row. **`GROUP BY` lets you aggregate per category.**

```sql
SELECT category, COUNT(*)
FROM ecommerce.products
GROUP BY category;
```

**Result:**

| category | count |
|:---|:---|
| Electronics | 2 |
| Home & Kitchen | 2 |

**How it works:**
1. `GROUP BY category` groups rows with the same `category`
2. `COUNT(*)` counts rows in each group
3. One row per unique `category`

### Multiple aggregates per group

```sql
SELECT
    category,
    COUNT(*)      AS num_products,
    AVG(price)    AS avg_price,
    MAX(price)    AS max_price
FROM ecommerce.products
GROUP BY category;
```

### Group by multiple columns

```sql
SELECT city, state, COUNT(*)
FROM ecommerce.customers
GROUP BY city, state;
```

Groups by the **combination** of city and state.

**Two customers in Chicago, IL → one row. One customer in Houston, TX → one row.**

---

## ⚠️ The Golden Rule of `GROUP BY`

**Every column in `SELECT` must either be:**
- **in `GROUP BY`**, or
- **inside an aggregate function**

```sql
-- ✅ Correct
SELECT category, COUNT(*)
FROM ecommerce.products
GROUP BY category;

-- ❌ Wrong — product_name is neither grouped nor aggregated
SELECT category, product_name, COUNT(*)
FROM ecommerce.products
GROUP BY category;
-- Error: column "product_name" must appear in the GROUP BY clause
--        or be used in an aggregate function
```

**Why:** if a group has 2 products, what `product_name` should be shown? Postgres refuses to guess.

### The fix

Either group by `product_name` too:

```sql
SELECT category, product_name, COUNT(*)
FROM ecommerce.products
GROUP BY category, product_name;
```

Or aggregate it:

```sql
SELECT category, COUNT(DISTINCT product_name)
FROM ecommerce.products
GROUP BY category;
```

Or drop it from the `SELECT`.

**This rule trips up every SQL beginner.** Memorize it.

---

## 📖 `HAVING` — Filter Groups

`WHERE` filters rows **before** grouping. `HAVING` filters groups **after** grouping.

```sql
SELECT category, COUNT(*) AS num_products
FROM ecommerce.products
GROUP BY category
HAVING COUNT(*) > 1;
```

**Result:** only categories with more than 1 product.

### `WHERE` vs `HAVING`

| Clause | Filters | Runs | Can use aggregates? |
|:---|:---|:---|:---|
| `WHERE` | Rows | Before `GROUP BY` | ❌ No |
| `HAVING` | Groups | After `GROUP BY` | ✅ Yes |

### Using both

```sql
SELECT category, COUNT(*) AS num_products, AVG(price) AS avg_price
FROM ecommerce.products
WHERE in_stock = TRUE                    -- filter rows first
GROUP BY category
HAVING AVG(price) > 20;                  -- then filter groups
```

**How to read it:**
1. `WHERE in_stock = TRUE` — keep only in-stock products
2. `GROUP BY category` — group them
3. `HAVING AVG(price) > 20` — keep only groups with avg price above $20

**Order matters.** `WHERE` can't reference `AVG(price)` because it runs before grouping.

---

## 📖 Full Evaluation Order

```
FROM        → load the table
WHERE       → filter rows              ← no aggregates here
GROUP BY    → group remaining rows
HAVING      → filter groups            ← aggregates allowed
SELECT      → pick columns, apply aggregates
ORDER BY    → sort
LIMIT       → trim
```

Two consequences:

1. **`WHERE` cannot use aggregate functions.** Use `HAVING`.
2. **`WHERE` cannot use `SELECT` aliases.** `HAVING` **can** — Postgres allows it.

---

## 🧠 Rule of Thumb

| Need | Do this |
|:---|:---|
| Count rows | `COUNT(*)` |
| Count non-null values | `COUNT(column)` |
| Count unique values | `COUNT(DISTINCT column)` |
| Sum values | `SUM(column)` |
| Average values | `AVG(column)` |
| Smallest/largest | `MIN(column)` / `MAX(column)` |
| One number for the whole table | Just an aggregate, no `GROUP BY` |
| One number per group | `GROUP BY` + aggregate |
| Filter rows before grouping | `WHERE` |
| Filter groups after grouping | `HAVING` |

---

## ⚠️ Common Pitfalls

### 1. Selecting a column that isn't grouped or aggregated

```sql
-- ❌ Errors
SELECT category, product_name FROM ecommerce.products GROUP BY category;
```

**Fix:** add to `GROUP BY`, wrap in an aggregate, or remove from `SELECT`.

### 2. Using `WHERE` when you meant `HAVING`

```sql
-- ❌ Errors — aggregates not allowed in WHERE
SELECT category, COUNT(*) FROM ecommerce.products
WHERE COUNT(*) > 1
GROUP BY category;
```

**Fix:** use `HAVING`.

### 3. Assuming `COUNT(column)` == `COUNT(*)`

```sql
SELECT COUNT(phone) FROM ecommerce.customers;   -- excludes NULL phones
SELECT COUNT(*) FROM ecommerce.customers;       -- all rows
```

These give different answers if any row has a null phone.

### 4. `COUNT(DISTINCT x, y)` grouping mistake

```sql
-- ❌ Only counts distinct city values
SELECT COUNT(DISTINCT city, state) FROM ecommerce.customers;
```

Postgres does support `COUNT(DISTINCT a, b)` — but it counts distinct **combinations**. Different meaning from `COUNT(DISTINCT a)`.

### 5. `SUM` of all-null column

```sql
SELECT SUM(price) FROM ecommerce.products WHERE 1 = 0;
```

**Result:** `NULL`, not `0`. Wrap with `COALESCE` if you want a number:

```sql
SELECT COALESCE(SUM(price), 0) FROM ecommerce.products WHERE 1 = 0;
```

### 6. `AVG` of integer column returns integer? **No.**

```sql
SELECT AVG(quantity) FROM ecommerce.orders;
```

Postgres returns a **`numeric`** result, not integer. So `AVG` of `1, 2` is `1.5`, not `1`.

---

## 🧪 Run the Demo

This lesson has a matching SQL file:

📄 **`sql/08_aggregations.sql`**

### Block 1 — Simple aggregates (no grouping)

```sql
SELECT COUNT(*) FROM ecommerce.customers;
SELECT COUNT(phone) FROM ecommerce.customers;
SELECT COUNT(DISTINCT city) FROM ecommerce.customers;

SELECT SUM(price) FROM ecommerce.products;
SELECT AVG(price) FROM ecommerce.products;
SELECT MIN(price), MAX(price) FROM ecommerce.products;

-- Multiple aggregates in one query
SELECT
    COUNT(*)   AS total_products,
    SUM(price) AS total_value,
    AVG(price) AS avg_price,
    MIN(price) AS cheapest,
    MAX(price) AS most_expensive
FROM ecommerce.products;
```

### Block 2 — `GROUP BY` one column

```sql
SELECT category, COUNT(*)
FROM ecommerce.products
GROUP BY category;

SELECT category, AVG(price) AS avg_price
FROM ecommerce.products
GROUP BY category;
```

### Block 3 — `GROUP BY` multiple columns

```sql
SELECT city, state, COUNT(*)
FROM ecommerce.customers
GROUP BY city, state;
```

### Block 4 — `HAVING`

```sql
SELECT category, COUNT(*) AS num_products
FROM ecommerce.products
GROUP BY category
HAVING COUNT(*) > 1;
```

### Block 5 — `WHERE` + `GROUP BY` + `HAVING`

```sql
SELECT category, COUNT(*) AS num_products, AVG(price) AS avg_price
FROM ecommerce.products
WHERE in_stock = TRUE
GROUP BY category
HAVING AVG(price) > 20;
```

### Block 6 — Aggregations + `ORDER BY`

```sql
SELECT category, SUM(price) AS total_value
FROM ecommerce.products
GROUP BY category
ORDER BY total_value DESC;
```

### Block 7 — The golden rule in action

```sql
-- ✅ Works — category is grouped, product count is aggregated
SELECT category, COUNT(DISTINCT product_name) AS distinct_products
FROM ecommerce.products
GROUP BY category;

-- ❌ Errors — product_name is neither grouped nor aggregated
-- SELECT category, product_name, COUNT(*)
-- FROM ecommerce.products
-- GROUP BY category;
```

---

## 🧩 Concepts Introduced

- **Aggregate functions** — `COUNT`, `SUM`, `AVG`, `MIN`, `MAX`
- **`COUNT(*)` vs `COUNT(column)`** — null handling
- **`COUNT(DISTINCT x)`** — unique values
- **`GROUP BY`** — one summary row per group
- **Multi-column `GROUP BY`** — groups by combination
- **The golden rule** — every selected column is grouped or aggregated
- **`HAVING`** — filter groups after `GROUP BY`
- **`WHERE` vs `HAVING`** — before vs after grouping
- **Evaluation order** — `FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT`
- **`COALESCE` for empty aggregates** — turning `NULL` into `0`

---

## ➡️ Next

**`phase1_foundations/12_Null_Handling.md`** — everything about `NULL`: how it behaves, how
to detect it, how to replace it (`COALESCE`, `NULLIF`), and how to compare
values when `NULL` is involved. `NULL` is the single most mis-understood
concept in SQL — this lesson clears it up.
