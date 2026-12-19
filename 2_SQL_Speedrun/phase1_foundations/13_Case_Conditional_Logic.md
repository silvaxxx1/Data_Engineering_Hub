
# 13. CASE Conditional Logic

> **Prerequisite:** `phase1_foundations/12_Null_Handling.md` — you understand `NULL` and `COALESCE`.

---

## 🎯 What Is `CASE`?

`CASE` is SQL's **if-then-else**. It lets you return different values based on conditions — inside a query.

If you've written Python, `CASE` is like a chain of `if`/`elif`/`else`:

```python
# Python
if category == 'Electronics':
    label = 'Tech'
elif category == 'Home & Kitchen':
    label = 'Home'
else:
    label = 'Other'
```

```sql
-- SQL equivalent
CASE category
    WHEN 'Electronics'    THEN 'Tech'
    WHEN 'Home & Kitchen' THEN 'Home'
    ELSE 'Other'
END
```

**Same idea, different syntax.**

---

## 📖 Two Forms of `CASE`

### Form 1 — Simple `CASE`

Compares **one expression** against a list of values.

```sql
CASE category
    WHEN 'Electronics'    THEN 'Tech'
    WHEN 'Home & Kitchen' THEN 'Home'
    ELSE 'Other'
END
```

**How it works:**
1. Look at `category`
2. If it equals `'Electronics'` → return `'Tech'`
3. If it equals `'Home & Kitchen'` → return `'Home'`
4. Otherwise → return `'Other'`

**Good for:** mapping one column's values to labels.

### Form 2 — Searched `CASE`

Evaluates a **different condition** in each branch.

```sql
CASE
    WHEN price > 50 THEN 'Premium'
    WHEN price > 20 THEN 'Standard'
    ELSE 'Budget'
END
```

**How it works:**
1. If `price > 50` → return `'Premium'`
2. Else if `price > 20` → return `'Standard'`
3. Else → return `'Budget'`

**Good for:** anything involving comparisons, multiple columns, or complex logic.

**Searched `CASE` is more powerful.** Simple `CASE` is just shorthand for equality checks.

---

## 📖 Where `CASE` Can Go

`CASE` is an **expression** — it produces a value. So you can use it almost anywhere a value goes.

| Location | Example |
|:---|:---|
| **`SELECT`** | Produce a new column |
| **`WHERE`** | Conditional filter |
| **`ORDER BY`** | Sort by computed category |
| **`GROUP BY`** | Group by a computed bucket |
| **`HAVING`** | Filter groups by a CASE-derived condition |
| **Inside another function** | `COALESCE(CASE ... END, 'default')` |

**Everywhere.** That's why it's essential.

---

## 📖 `CASE` in `SELECT`

The most common use — creating a new column with computed values.

```sql
SELECT
    product_name,
    price,
    CASE
        WHEN price >= 50 THEN 'Premium'
        WHEN price >= 20 THEN 'Standard'
        ELSE 'Budget'
    END AS price_tier
FROM ecommerce.products;
```

**Result:**

| product_name | price | price_tier |
|:---|:---|:---|
| Wireless Mouse | 25.99 | Standard |
| Bluetooth Headphones | 79.50 | Premium |
| Coffee Mug | 12.99 | Budget |
| Desk Lamp | 0.00 | Budget |

Each row gets a tier based on the price.

---

## 📖 `CASE` in `WHERE`

Filter rows using a conditional expression.

```sql
SELECT product_name, price
FROM ecommerce.products
WHERE CASE
    WHEN in_stock = TRUE THEN price < 50
    ELSE FALSE
END;
```

**What this does:** keep rows that are in stock AND priced under $50. Out-of-stock rows are excluded.

**This is rarely the best way to write the query.** The same result:

```sql
WHERE in_stock = TRUE AND price < 50
```

**Rule:** don't use `CASE` in `WHERE` unless the logic genuinely branches.

---

## 📖 `CASE` in `ORDER BY`

Sort by a computed category.

```sql
SELECT product_name, category, price
FROM ecommerce.products
ORDER BY
    CASE category
        WHEN 'Electronics'    THEN 1
        WHEN 'Home & Kitchen' THEN 2
        ELSE 3
    END,
    price DESC;
```

**What this does:**
1. First sort: `Electronics` (1), then `Home & Kitchen` (2), then anything else (3)
2. Within each category: sort by price descending

**Useful for:** custom sort orders that don't follow alphabetical or numeric rules.

---

## 📖 `CASE` in `GROUP BY`

Group rows by a computed bucket.

```sql
SELECT
    CASE
        WHEN price >= 50 THEN 'Premium'
        WHEN price >= 20 THEN 'Standard'
        ELSE 'Budget'
    END AS price_tier,
    COUNT(*) AS num_products,
    AVG(price) AS avg_price
FROM ecommerce.products
GROUP BY
    CASE
        WHEN price >= 50 THEN 'Premium'
        WHEN price >= 20 THEN 'Standard'
        ELSE 'Budget'
    END;
```

**Result:**

| price_tier | num_products | avg_price |
|:---|:---|:---|
| Premium | 1 | 79.50 |
| Standard | 1 | 25.99 |
| Budget | 2 | 6.49 |

**What this does:** turns a continuous value (`price`) into discrete buckets, then aggregates per bucket. **One of the most common patterns in reporting.**

**Pitfall:** you must repeat the `CASE` expression in both `SELECT` and `GROUP BY` — Postgres doesn't let you use the `SELECT` alias in `GROUP BY`.

**Workaround:** use a CTE or subquery (Lesson 15, 18).

---

## 📖 `CASE` with `ELSE` Optional

`ELSE` is optional. Without it, unmatched rows get `NULL`.

```sql
SELECT
    product_name,
    CASE
        WHEN price >= 50 THEN 'Premium'
    END AS tier
FROM ecommerce.products;
```

**Result:** `Premium` for expensive products, `NULL` for the rest.

**Best practice:** always include `ELSE` unless you actually want `NULL`. Explicit is better.

---

## 📖 `CASE` for Pivoting

A classic use — turn row values into columns.

```sql
SELECT
    category,
    SUM(CASE WHEN in_stock = TRUE  THEN 1 ELSE 0 END) AS in_stock_count,
    SUM(CASE WHEN in_stock = FALSE THEN 1 ELSE 0 END) AS out_of_stock_count
FROM ecommerce.products
GROUP BY category;
```

**Result:**

| category | in_stock_count | out_of_stock_count |
|:---|:---|:---|
| Electronics | 2 | 0 |
| Home & Kitchen | 1 | 1 |

**How it works:**
- For each row, `CASE` returns 1 if it meets the condition, else 0
- `SUM` adds them up per group
- The result: counts per category without needing `GROUP BY` on `in_stock`

**This is the manual pivot pattern.** Postgres also has `PIVOT` in newer versions, but `CASE` + `SUM` works everywhere.

---

## 🧠 Rule of Thumb

| Situation | Do this |
|:---|:---|
| Map values to labels | Simple `CASE` |
| Multiple conditions | Searched `CASE` |
| Compute a new column | `CASE ... END AS new_col` |
| Bucket a continuous value | `CASE` in `GROUP BY` |
| Custom sort order | `CASE` in `ORDER BY` |
| Pivot rows to columns | `SUM(CASE WHEN ... THEN 1 ELSE 0 END)` |
| Always handle unmatched cases | Include `ELSE` unless you want NULL |

---

## ⚠️ Common Pitfalls

### 1. Forgetting `END`

```sql
-- ❌ Errors — CASE must end with END
SELECT CASE WHEN price > 50 THEN 'Premium' FROM ecommerce.products;

-- ✅
SELECT CASE WHEN price > 50 THEN 'Premium' END FROM ecommerce.products;
```

**Every `CASE` must end with `END`.**

### 2. Order of conditions matters

```sql
CASE
    WHEN price > 20 THEN 'Standard'   -- ← this matches first
    WHEN price > 50 THEN 'Premium'    -- ← this never runs
    ELSE 'Budget'
END
```

**Evaluated top-to-bottom.** The first `TRUE` branch wins. Put the **most specific** condition first.

**Correct order:**

```sql
CASE
    WHEN price > 50 THEN 'Premium'
    WHEN price > 20 THEN 'Standard'
    ELSE 'Budget'
END
```

### 3. Type mismatch in branches

```sql
-- ⚠️ Postgres will try to cast, but may fail
CASE
    WHEN x = 1 THEN 100
    WHEN x = 2 THEN 'two'    -- string in a numeric CASE
END
```

All branches **should return the same type**. If not, Postgres tries to cast — and sometimes fails.

**Fix:** keep branch types consistent.

### 4. `CASE` in `GROUP BY` — repeating the expression

```sql
-- ❌ This doesn't work — alias not available in GROUP BY
SELECT
    CASE WHEN price > 50 THEN 'High' ELSE 'Low' END AS tier,
    COUNT(*)
FROM ecommerce.products
GROUP BY tier;

-- ✅ Repeat the expression
SELECT
    CASE WHEN price > 50 THEN 'High' ELSE 'Low' END AS tier,
    COUNT(*)
FROM ecommerce.products
GROUP BY CASE WHEN price > 50 THEN 'High' ELSE 'Low' END;
```

**Annoying but necessary.** The CTE lesson shows a cleaner way.

### 5. `CASE` slows down large scans

`CASE` is evaluated per row. On huge tables, complex `CASE` chains can be slow.

**Mitigation:** precompute the derived column and store it. Or use a materialized view (Lesson 20).

---

## 🧪 Run the Demo

The SQL file is **updated** — `sql/09_null_case.sql` now includes both NULL and CASE examples.

### Block 1 — Simple `CASE`

```sql
SELECT
    product_name,
    category,
    CASE category
        WHEN 'Electronics'    THEN 'Tech'
        WHEN 'Home & Kitchen' THEN 'Home'
        ELSE 'Other'
    END AS category_group
FROM ecommerce.products
ORDER BY product_id;
```

### Block 2 — Searched `CASE`

```sql
SELECT
    product_name,
    price,
    CASE
        WHEN price >= 50 THEN 'Premium'
        WHEN price >= 20 THEN 'Standard'
        ELSE 'Budget'
    END AS price_tier
FROM ecommerce.products
ORDER BY price DESC;
```

### Block 3 — `CASE` in `ORDER BY`

```sql
SELECT product_name, category, price
FROM ecommerce.products
ORDER BY
    CASE category
        WHEN 'Electronics'    THEN 1
        WHEN 'Home & Kitchen' THEN 2
        ELSE 3
    END,
    price DESC;
```

### Block 4 — `CASE` in `GROUP BY`

```sql
SELECT
    CASE
        WHEN price >= 50 THEN 'Premium'
        WHEN price >= 20 THEN 'Standard'
        ELSE 'Budget'
    END AS price_tier,
    COUNT(*)   AS num_products,
    AVG(price) AS avg_price
FROM ecommerce.products
GROUP BY
    CASE
        WHEN price >= 50 THEN 'Premium'
        WHEN price >= 20 THEN 'Standard'
        ELSE 'Budget'
    END;
```

### Block 5 — Pivot with `CASE`

```sql
SELECT
    category,
    SUM(CASE WHEN in_stock = TRUE  THEN 1 ELSE 0 END) AS in_stock,
    SUM(CASE WHEN in_stock = FALSE THEN 1 ELSE 0 END) AS out_of_stock
FROM ecommerce.products
GROUP BY category;
```

### Block 6 — `CASE` + `NULL`

```sql
-- CASE handles NULL in the condition
SELECT
    customer_id,
    first_name,
    COALESCE(phone, 'No phone') AS phone,
    CASE
        WHEN phone IS NULL THEN 'Missing'
        ELSE 'On file'
    END AS phone_status
FROM ecommerce.customers
ORDER BY customer_id;
```

### Block 7 — `CASE` inside another function

```sql
SELECT
    product_name,
    price,
    COALESCE(
        CASE WHEN price > 0 THEN price END,
        0
    ) AS price_or_zero
FROM ecommerce.products
ORDER BY product_id;
```

### Block 8 — The order matters pitfall

```sql
-- ❌ Wrong order — everything ≥ 20 gets 'Standard'
SELECT
    product_name,
    price,
    CASE
        WHEN price >= 20 THEN 'Standard'
        WHEN price >= 50 THEN 'Premium'
        ELSE 'Budget'
    END AS tier_wrong
FROM ecommerce.products
ORDER BY price DESC;

-- ✅ Right order — most specific first
SELECT
    product_name,
    price,
    CASE
        WHEN price >= 50 THEN 'Premium'
        WHEN price >= 20 THEN 'Standard'
        ELSE 'Budget'
    END AS tier_right
FROM ecommerce.products
ORDER BY price DESC;
```

---

## 🧩 Concepts Introduced

- **`CASE`** — SQL's if-then-else
- **Simple `CASE`** — compare one expression against values
- **Searched `CASE`** — evaluate different conditions per branch
- **`WHEN ... THEN ...`** — one branch
- **`ELSE`** — the fallback
- **`END`** — mandatory terminator
- **`CASE` in `SELECT`** — computed columns
- **`CASE` in `WHERE`** — conditional filtering
- **`CASE` in `ORDER BY`** — custom sort order
- **`CASE` in `GROUP BY`** — bucketing
- **Manual pivot** — `SUM(CASE WHEN ... THEN 1 ELSE 0 END)`
- **Order matters** — first `TRUE` branch wins
- **Type consistency** — all branches should return the same type

---

## ➡️ Next

**`phase2_query_power/15_Functions.md`** — SQL's built-in functions for text
(`UPPER`, `LOWER`, `CONCAT`, `SUBSTRING`, `LENGTH`, `REPLACE`), numbers
(`ROUND`, `CEIL`, `FLOOR`, `ABS`, `POWER`, `RANDOM`), and dates
(`CURRENT_DATE`, `NOW`, `EXTRACT`, `DATE_TRUNC`). This is where SQL starts
to feel like a real programming language.
