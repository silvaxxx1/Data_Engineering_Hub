# 15. Functions

> **Prerequisite:** `14_Phase1_Exercises.md` — you can filter, group, aggregate, and handle nulls.
> This lesson turns to SQL's built-in transformers: string, numeric, and date functions.

---

## 🎯 What Are Functions?

A **function** takes one or more inputs and returns a single output.

```sql
SELECT UPPER('hello');   -- → 'HELLO'
```

SQL ships with hundreds of built-in functions. You'll use maybe 20 of them
regularly. This lesson covers the three families you'll reach for daily:

- **String functions** — reshape text
- **Numeric functions** — reshape numbers
- **Date functions** — extract from and manipulate timestamps

Think of them the way you think of Python's built-in methods — `str.upper()`,
`round()`, `datetime.strftime()`. Same idea, different syntax.

---

## 📖 The General Shape

Every function call looks like this:

```sql
function_name(arg1, arg2, ...)
```

Functions can be **nested** — the output of one is the input of the next:

```sql
SELECT UPPER(TRIM('  hello  '));   -- → 'HELLO'
```

Functions appear in `SELECT`, `WHERE`, `ORDER BY`, `GROUP BY`, and `HAVING`.
Anywhere an expression is valid, a function call is valid.

---

## 1. String Functions

All examples use `bookstore.books` and `bookstore.customers`.

### `UPPER` / `LOWER` — change case

```sql
SELECT title, UPPER(title) AS title_upper
FROM bookstore.books
LIMIT 3;
```

**What it does:** returns the string in all uppercase (or lowercase for `LOWER`).

### `LENGTH` — count characters

```sql
SELECT title, LENGTH(title) AS title_length
FROM bookstore.books
ORDER BY title_length DESC
LIMIT 5;
```

**What it does:** returns the number of characters. `LENGTH(NULL)` returns `NULL`.

### `TRIM` / `LTRIM` / `RTRIM` — strip whitespace

```sql
SELECT TRIM('  hello  ');   -- → 'hello'
SELECT LTRIM('  hello  ');  -- → 'hello  '
SELECT RTRIM('  hello  ');  -- → '  hello'
```

**What it does:** removes leading/trailing spaces. `TRIM` removes both sides.

### `SUBSTRING` — extract a slice

```sql
SELECT SUBSTRING('PostgreSQL', 1, 4);   -- → 'Post'
SELECT SUBSTRING('PostgreSQL', 5);      -- → 'greSQL'
```

**What it does:** `SUBSTRING(str, start, length)` — 1-indexed. Omit length to take the rest.

### `CONCAT` and `||` — join strings

```sql
SELECT CONCAT(first_name, ' ', last_name) AS full_name
FROM bookstore.customers
LIMIT 3;

SELECT first_name || ' ' || last_name AS full_name
FROM bookstore.customers
LIMIT 3;
```

**What it does:** joins strings. `||` is the SQL-standard operator; `CONCAT` is a function form.

### `REPLACE` — swap substrings

```sql
SELECT title, REPLACE(title, 'The ', '') AS no_the
FROM bookstore.books
WHERE title LIKE 'The %';
```

**What it does:** replaces every occurrence of the search substring.

### `LEFT` / `RIGHT` — take from the ends

```sql
SELECT LEFT(title, 10)  AS first_10,
       RIGHT(title, 10) AS last_10
FROM bookstore.books
LIMIT 3;
```

**What it does:** `LEFT(str, n)` returns the first `n` characters; `RIGHT` the last `n`.

### `POSITION` — find a substring's index

```sql
SELECT POSITION('a' IN title) AS first_a_pos
FROM bookstore.books
WHERE title LIKE '%a%'
LIMIT 3;
```

**What it does:** returns the 1-indexed position of the first match, or `0` if not found.

### `SPLIT_PART` — split and take a piece

```sql
SELECT SPLIT_PART('2024-06-30', '-', 1);   -- → '2024'
SELECT SPLIT_PART('2024-06-30', '-', 3);   -- → '30'
```

**What it does:** splits on a delimiter, returns the n-th part. Postgres-specific.

### `INITCAP` — capitalize each word

```sql
SELECT INITCAP('the handmaid''s tale');   -- → 'The Handmaid''s Tale'
```

**What it does:** title-cases a string. Postgres-specific.

---

## 2. Numeric Functions

### `ROUND` — round to n decimal places

```sql
SELECT title, price, ROUND(price) AS rounded
FROM bookstore.books
LIMIT 3;
```

**What it does:** `ROUND(x)` rounds to the nearest integer. `ROUND(x, n)` rounds to `n` decimals.

### `CEIL` / `FLOOR` — round up or down

```sql
SELECT CEIL(18.99)  AS up,     -- → 19
       FLOOR(18.99) AS down;   -- → 18
```

**What it does:** `CEIL` always goes up; `FLOOR` always goes down. Both return integers.

### `ABS` — absolute value

```sql
SELECT ABS(-5);   -- → 5
SELECT ABS(5);    -- → 5
```

**What it does:** strips the sign.

### `MOD` — modulus (remainder)

```sql
SELECT MOD(10, 3);   -- → 1
```

**What it does:** returns the remainder of `a / b`. Equivalent to `a % b`.

### `POWER` / `SQRT` — powers and roots

```sql
SELECT POWER(2, 10) AS two_to_ten,   -- → 1024
       SQRT(16)     AS sqrt_16;      -- → 4
```

**What it does:** `POWER(a, b)` = `a^b`; `SQRT(x)` = √x.

### `TRUNC` — chop decimals without rounding

```sql
SELECT TRUNC(18.999);      -- → 18
SELECT TRUNC(18.999, 1);   -- → 18.9
```

**What it does:** discards digits — unlike `ROUND`, it never increases the value.

---

## 3. Date Functions

### `CURRENT_DATE` / `CURRENT_TIMESTAMP` / `NOW()` — get "today"

```sql
SELECT CURRENT_DATE;          -- → 2025-12-17 (DATE)
SELECT CURRENT_TIMESTAMP;     -- → 2025-12-17 14:23:01.123 (TIMESTAMPTZ)
SELECT NOW();                 -- → same as CURRENT_TIMESTAMP
```

**What it does:** `CURRENT_DATE` returns today's date as DATE. The others return the
full timestamp with timezone. `CURRENT_TIMESTAMP` and `NOW()` are equivalent in Postgres.

### `EXTRACT` — pull a field out of a date/timestamp

```sql
SELECT EXTRACT(YEAR  FROM order_date) AS year,
       EXTRACT(MONTH FROM order_date) AS month,
       EXTRACT(DAY   FROM order_date) AS day
FROM bookstore.orders
LIMIT 5;
```

**What it does:** returns a numeric field. Valid fields: `YEAR`, `MONTH`, `DAY`,
`HOUR`, `MINUTE`, `SECOND`, `DOW` (day of week), `DOY` (day of year), `WEEK`, `QUARTER`.

### `DATE_PART` — same as `EXTRACT`, different syntax

```sql
SELECT DATE_PART('year', order_date) AS year
FROM bookstore.orders
LIMIT 5;
```

**What it does:** returns the same value as `EXTRACT`, but the field is a string.
Commonly seen in codebases — prefer `EXTRACT` in new code (SQL-standard).

### `AGE` — human-readable difference

```sql
SELECT AGE(CURRENT_DATE, '2003-01-15');   -- → '22 years 11 mons 2 days'
```

**What it does:** computes the interval between two dates, in years/months/days.

### `DATE_TRUNC` — snap a timestamp to a boundary

```sql
SELECT order_date,
       DATE_TRUNC('month', order_date) AS month_start,
       DATE_TRUNC('day',   order_date) AS day_start
FROM bookstore.orders
LIMIT 5;
```

**What it does:** zeroes out the smaller fields. Useful for grouping by day/week/month.

### `TO_CHAR` — format a date as text

```sql
SELECT order_date,
       TO_CHAR(order_date, 'YYYY-MM')    AS year_month,
       TO_CHAR(order_date, 'Mon DD, YYYY') AS pretty
FROM bookstore.orders
LIMIT 5;
```

**What it does:** formats a date/timestamp to a string using a template.
Common patterns: `YYYY`, `MM`, `DD`, `Mon`, `Month`, `HH24`, `MI`, `SS`.

### `INTERVAL` — date arithmetic

```sql
SELECT CURRENT_DATE + INTERVAL '7 days'   AS next_week,
       CURRENT_DATE - INTERVAL '1 month'  AS last_month;
```

**What it does:** adds or subtracts a time span. `INTERVAL '7 days'`, `INTERVAL '3 months'`,
`INTERVAL '1 year'` are all valid.

### `EXTRACT(EPOCH FROM ...)` — seconds since 1970

```sql
SELECT EXTRACT(EPOCH FROM order_date)::BIGINT AS epoch_seconds
FROM bookstore.orders
LIMIT 3;
```

**What it does:** returns Unix epoch seconds. Useful for computing elapsed time
or joining with event streams.

---

## 🧠 Rule of Thumb

| Need | Use |
|:---|:---|
| Change case | `UPPER` / `LOWER` / `INITCAP` |
| Count characters | `LENGTH` |
| Strip whitespace | `TRIM` |
| Extract a slice | `SUBSTRING` / `LEFT` / `RIGHT` |
| Join strings | `\|\|` or `CONCAT` |
| Replace substring | `REPLACE` |
| Find position | `POSITION` or `STRPOS` |
| Split a string | `SPLIT_PART` |
| Round to decimals | `ROUND(x, n)` |
| Round up / down | `CEIL` / `FLOOR` |
| Chop decimals | `TRUNC` |
| Modulus | `MOD` or `%` |
| Today's date | `CURRENT_DATE` |
| Now (with time) | `CURRENT_TIMESTAMP` or `NOW()` |
| Pull year/month/day | `EXTRACT(field FROM x)` |
| Snap to month/week | `DATE_TRUNC('month', x)` |
| Format date as text | `TO_CHAR(x, 'YYYY-MM')` |
| Add or subtract time | `x + INTERVAL '7 days'` |
| Date difference | `AGE(a, b)` or `a - b` |

---

## ⚠️ Common Pitfalls — Summary

| Pitfall | Fix |
|:---|:---|
| `LENGTH(NULL)` returns `NULL` | Wrap in `COALESCE(LENGTH(x), 0)` |
| `'a' \|\| NULL` returns `NULL` | Use `CONCAT('a', x)` — it skips nulls |
| `CONCAT` with NULL arguments | `CONCAT('a', NULL, 'b')` → `'ab'` (drops nulls); `'a' \|\| NULL \|\| 'b'` → `NULL` |
| `SUBSTRING` is 1-indexed, not 0 | Count from 1, not 0 (unlike Python slicing) |
| `EXTRACT` returns `NUMERIC`, `DATE_PART` returns `DOUBLE PRECISION` | For integer fields they look the same; for seconds they differ in precision |
| `DATE_PART('month', ...)` — month is a string | `EXTRACT(MONTH FROM ...)` is a keyword, not a string — prefer `EXTRACT` |
| `TO_CHAR` format codes are case-sensitive | `'YYYY'` = 4-digit year; `'yyyy'` = same in Postgres, but `'MM'` ≠ `'mm'` (minutes) |
| `date + INTERVAL` returns `TIMESTAMP`, not `DATE` | Cast back with `::DATE` if you need pure DATE |
| Subtracting two dates gives an `INTEGER` (days) | Subtracting two timestamps gives an `INTERVAL` |
| `NOW()` is frozen per transaction | Every call in one transaction returns the same value |

---

## 🧪 Run the Demo

This lesson has a matching SQL file:

📄 **`sql/12_functions.sql`**

It walks through every function family against the `bookstore` data.

### Block 1 — String: case + trim

```sql
SELECT title, UPPER(title) AS upper_title, LOWER(title) AS lower_title
FROM bookstore.books LIMIT 3;

SELECT TRIM('  hello  ') AS trimmed, LTRIM('  hello  ') AS l, RTRIM('  hello  ') AS r;
```

### Block 2 — String: length + substring

```sql
SELECT title, LENGTH(title) AS chars FROM bookstore.books ORDER BY chars DESC LIMIT 5;

SELECT SUBSTRING('PostgreSQL', 1, 4) AS s1,
       SUBSTRING('PostgreSQL', 5)    AS s2,
       LEFT('PostgreSQL', 4)         AS l,
       RIGHT('PostgreSQL', 4)        AS r;
```

### Block 3 — String: concatenation + replace

```sql
SELECT first_name || ' ' || last_name AS full_name
FROM bookstore.customers LIMIT 3;

SELECT CONCAT(first_name, ' ', last_name) AS full_name
FROM bookstore.customers LIMIT 3;

SELECT title, REPLACE(title, 'The ', '') AS no_the
FROM bookstore.books WHERE title LIKE 'The %';
```

### Block 4 — String: pattern utilities

```sql
SELECT POSITION('a' IN title) AS first_a FROM bookstore.books WHERE title LIKE '%a%' LIMIT 3;
SELECT SPLIT_PART('2024-06-30', '-', 1) AS year,
       SPLIT_PART('2024-06-30', '-', 2) AS month,
       SPLIT_PART('2024-06-30', '-', 3) AS day;
SELECT INITCAP('the handmaid''s tale') AS titled;
```

### Block 5 — Numeric: rounding + floor/ceil

```sql
SELECT price, ROUND(price) AS rounded, ROUND(price, 1) AS one_dp
FROM bookstore.books LIMIT 5;

SELECT CEIL(18.99) AS up, FLOOR(18.99) AS down, TRUNC(18.99) AS chopped;
```

### Block 6 — Numeric: abs / mod / power / sqrt

```sql
SELECT ABS(-5) AS abs_neg, MOD(10, 3) AS mod_10_3,
       POWER(2, 10) AS pow_2_10, SQRT(16) AS sqrt_16;
```

### Block 7 — Date: current + extraction

```sql
SELECT CURRENT_DATE AS today, CURRENT_TIMESTAMP AS now, NOW() AS now2;

SELECT order_id, order_date,
       EXTRACT(YEAR  FROM order_date) AS year,
       EXTRACT(MONTH FROM order_date) AS month,
       EXTRACT(DAY   FROM order_date) AS day
FROM bookstore.orders LIMIT 5;
```

### Block 8 — Date: age + difference

```sql
SELECT AGE(CURRENT_DATE, '2003-01-15') AS age_string;

SELECT order_id,
       order_date,
       CURRENT_DATE - order_date::DATE AS days_since
FROM bookstore.orders LIMIT 5;
```

### Block 9 — Date: truncate + format

```sql
SELECT order_date,
       DATE_TRUNC('month', order_date) AS month_start,
       DATE_TRUNC('week',  order_date) AS week_start
FROM bookstore.orders LIMIT 5;

SELECT order_date,
       TO_CHAR(order_date, 'YYYY-MM')      AS yyyymm,
       TO_CHAR(order_date, 'Mon DD, YYYY') AS pretty
FROM bookstore.orders LIMIT 5;
```

### Block 10 — Date arithmetic with INTERVAL

```sql
SELECT CURRENT_DATE                      AS today,
       CURRENT_DATE + INTERVAL '7 days'  AS next_week,
       CURRENT_DATE - INTERVAL '1 month' AS last_month,
       CURRENT_DATE + INTERVAL '1 year'  AS next_year;

SELECT order_id, order_date,
       order_date + INTERVAL '30 days' AS due_date
FROM bookstore.orders LIMIT 5;
```

---

## 🧩 Concepts Introduced

- **String functions** — `UPPER`, `LOWER`, `INITCAP`, `LENGTH`, `TRIM`/`LTRIM`/`RTRIM`, `SUBSTRING`, `LEFT`/`RIGHT`, `CONCAT`/`||`, `REPLACE`, `POSITION`, `SPLIT_PART`
- **Numeric functions** — `ROUND`, `CEIL`/`FLOOR`, `TRUNC`, `ABS`, `MOD`, `POWER`/`SQRT`
- **Date functions** — `CURRENT_DATE`, `CURRENT_TIMESTAMP`/`NOW()`, `EXTRACT`, `DATE_PART`, `AGE`, `DATE_TRUNC`, `TO_CHAR`, `INTERVAL`
- **Function nesting** — output of one function feeds the next
- **`SUBSTRING` is 1-indexed** — unlike Python slicing
- **`||` vs `CONCAT`** — `||` returns NULL if any input is NULL; `CONCAT` skips NULLs
- **`EXTRACT` vs `DATE_PART`** — same result, different syntax; prefer `EXTRACT`
- **`TO_CHAR` format templates** — `YYYY`, `MM`, `DD`, `Mon`, `HH24`, etc.
- **`INTERVAL` arithmetic** — add/subtract time spans from dates and timestamps
- **Date subtraction** — `DATE - DATE` → integer days; `TIMESTAMP - TIMESTAMP` → interval

---

## ➡️ Next

**`16_Subqueries.md`** — queries inside queries. You'll learn to nest a
`SELECT` inside another `SELECT`, filter by another table's result, and use
correlated subqueries to compare each row against its group.