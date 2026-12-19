# 14. Phase 1 Exercises — Lessons 1–13

> **Prerequisite:** `01_create_table.sql` and `11_phase1_setup.sql` have been run.
> You have two databases: `ecommerce_db` (small) and `bookstore_db` (practice).

---

## 🎯 What This Is

A checkpoint before Phase 2. **No new concepts.** Just practice applying
everything from Lessons 1–13.

**How to use:**
1. **Don't open the solutions** until you've tried
2. Write your query in DBeaver
3. Compare to the expected output
4. If you're stuck, open the solution

**Target:** 60–90 minutes total.

**Database:** all exercises use `bookstore_db`.

**16 exercises across four tiers:**
- 5 Warm-up
- 7 Core
- 3 Challenge
- 1 Boss

---

## 🔥 Warm-up

### Exercise 1 — US customers

**Concepts:** SELECT, WHERE, ORDER BY

**Prompt:** List all customers from the USA (`country = 'USA'`), sorted by last name alphabetically. Show their full name, city, and loyalty tier.

**Expected output:** 8 rows.

<details>
<summary>Solution</summary>

```sql
SELECT first_name, last_name, city, loyalty_tier
FROM bookstore.customers
WHERE country = 'USA'
ORDER BY last_name;
```

**Why:** simple `WHERE` + `ORDER BY last_name` (ascending by default).

</details>

---

### Exercise 2 — Expensive books

**Concepts:** WHERE, ORDER BY, LIMIT

**Prompt:** Find the 5 most expensive books. Show title, price, and genre. Sort by price descending.

<details>
<summary>Solution</summary>

```sql
SELECT title, price, genre
FROM bookstore.books
ORDER BY price DESC
LIMIT 5;
```

**Why:** sort by price descending, take the top 5.

</details>

---

### Exercise 3 — Books in a price range

**Concepts:** WHERE, BETWEEN

**Prompt:** List all books priced between $15 and $20 (inclusive). Show title and price, sorted by price.

**Expected output:** ~9 books.

<details>
<summary>Solution</summary>

```sql
SELECT title, price
FROM bookstore.books
WHERE price BETWEEN 15 AND 20
ORDER BY price;
```

**Why:** `BETWEEN` is inclusive on both ends. `ORDER BY price` defaults to ascending.

</details>

---

### Exercise 4 — Insert a new author

**Concepts:** INSERT, DEFAULT, RETURNING

**Prompt:** Insert a new author: `'Ursula'`, `'K. Le Guin'` is already there — insert a new one instead: `'Octavia'`, `'Butler'`, country `'USA'`, birth year `1947`. Return the generated `author_id` and `created_at`.

<details>
<summary>Solution</summary>

```sql
INSERT INTO bookstore.authors (first_name, last_name, country, birth_year)
VALUES ('Octavia', 'Butler', 'USA', 1947)
RETURNING author_id, created_at;
```

**Why:** omit `author_id` (SERIAL generates it) and `created_at` (DEFAULT fills it). `RETURNING` shows what was inserted.

**Cleanup:** `DELETE FROM bookstore.authors WHERE first_name = 'Octavia' AND last_name = 'Butler';`

</details>

---

### Exercise 5 — Upsert a customer

**Concepts:** INSERT ... ON CONFLICT

**Prompt:** Insert a customer with email `'alice.a@example.com'`. If the email already exists, update the `loyalty_tier` to `'platinum'`. Do not create a duplicate.

<details>
<summary>Solution</summary>

```sql
INSERT INTO bookstore.customers (first_name, last_name, email, loyalty_tier)
VALUES ('Alice', 'Anderson', 'alice.a@example.com', 'platinum')
ON CONFLICT (email) DO UPDATE
SET loyalty_tier = EXCLUDED.loyalty_tier;
```

**Why:** `email` has a `UNIQUE` constraint — valid conflict target. The `DO UPDATE` sets `loyalty_tier` from the conflicting row (`EXCLUDED`).

**Check:** `SELECT * FROM bookstore.customers WHERE email = 'alice.a@example.com';`

**Reset:** `UPDATE bookstore.customers SET loyalty_tier = 'gold' WHERE email = 'alice.a@example.com';`

</details>

---

## 💪 Core

### Exercise 6 — Books per genre

**Concepts:** GROUP BY, COUNT

**Prompt:** Count how many books are in each genre. Sort by count descending, then genre ascending.

<details>
<summary>Solution</summary>

```sql
SELECT genre, COUNT(*) AS book_count
FROM bookstore.books
GROUP BY genre
ORDER BY book_count DESC, genre ASC;
```

**Why:** `GROUP BY genre` collapses rows by genre. `COUNT(*)` counts each group.

</details>

---

### Exercise 7 — Average price per genre

**Concepts:** GROUP BY, AVG, ROUND

**Prompt:** Show the average book price per genre, rounded to 2 decimals. Only include genres with at least 2 books. Sort by average price descending.

<details>
<summary>Solution</summary>

```sql
SELECT
    genre,
    ROUND(AVG(price), 2) AS avg_price,
    COUNT(*)             AS num_books
FROM bookstore.books
GROUP BY genre
HAVING COUNT(*) >= 2
ORDER BY avg_price DESC;
```

**Why:** `HAVING` filters groups after aggregation. `ROUND` tidies the output. This is a preview of the "HAVING vs WHERE" distinction.

</details>

---

### Exercise 8 — Customers with no orders

**Concepts:** NULL, NOT IN

**Prompt:** List customers who have never placed an order. Show their name and email. Sort by last name.

<details>
<summary>Solution</summary>

```sql
SELECT first_name, last_name, email
FROM bookstore.customers
WHERE customer_id NOT IN (
    SELECT DISTINCT customer_id FROM bookstore.orders
)
ORDER BY last_name;
```

**Why:** the subquery lists all customer IDs that appear in orders. `NOT IN` excludes them. `DISTINCT` isn't strictly required but improves clarity.

**Note:** `NOT IN` is safe here because `orders.customer_id` is `NOT NULL`.

</details>

---

### Exercise 9 — Recent orders

**Concepts:** ORDER BY, LIMIT

**Prompt:** Show the 5 most recent orders. Include `order_id`, `customer_id`, `order_date`, `status`, and `total_amount`.

<details>
<summary>Solution</summary>

```sql
SELECT order_id, customer_id, order_date, status, total_amount
FROM bookstore.orders
ORDER BY order_date DESC
LIMIT 5;
```

**Why:** `ORDER BY order_date DESC` puts newest first. `LIMIT 5` caps it.

</details>

---

### Exercise 10 — Missing phone numbers

**Concepts:** NULL, COALESCE

**Prompt:** List all customers. Show `first_name`, `last_name`, and a `contact` column:
- If they have a phone, show the phone
- If not, show `'No phone on file'`

<details>
<summary>Solution</summary>

```sql
SELECT
    first_name,
    last_name,
    COALESCE(phone, 'No phone on file') AS contact
FROM bookstore.customers
ORDER BY customer_id;
```

**Why:** `COALESCE` returns the first non-null argument.

</details>

---

### Exercise 11 — Book price tiers

**Concepts:** CASE

**Prompt:** Show every book with a computed `price_tier`:
- `'Premium'` if price >= 20
- `'Standard'` if price >= 15
- `'Budget'` otherwise

Sort by tier (Premium → Standard → Budget), then price descending.

<details>
<summary>Solution</summary>

```sql
SELECT
    title,
    price,
    CASE
        WHEN price >= 20 THEN 'Premium'
        WHEN price >= 15 THEN 'Standard'
        ELSE 'Budget'
    END AS price_tier
FROM bookstore.books
ORDER BY
    CASE
        WHEN price >= 20 THEN 1
        WHEN price >= 15 THEN 2
        ELSE 3
    END,
    price DESC;
```

**Why:** two `CASE` expressions — one in `SELECT` for the label, one in `ORDER BY` for the sort order.

</details>

---

### Exercise 12 — Repeat customers

**Concepts:** GROUP BY, HAVING

**Prompt:** List `customer_id`s who have placed 3 or more orders. Show the ID and their order count. Sort by count descending.

<details>
<summary>Solution</summary>

```sql
SELECT customer_id, COUNT(*) AS order_count
FROM bookstore.orders
GROUP BY customer_id
HAVING COUNT(*) >= 3
ORDER BY order_count DESC;
```

**Why:** `HAVING` filters groups after `GROUP BY`. `WHERE` can't reference `COUNT(*)`.

</details>

---

## 🔥 Challenge

### Exercise 13 — Category report (pivot)

**Concepts:** CASE, GROUP BY, SUM

**Prompt:** For each genre, show:
- `genre`
- Total books
- Number with `stock_count > 0` (call it `in_stock_count`)
- Number with `stock_count = 0` (call it `out_of_stock_count`)

Sort by `out_of_stock_count` descending.

<details>
<summary>Solution</summary>

```sql
SELECT
    genre,
    COUNT(*)                                        AS total_books,
    SUM(CASE WHEN stock_count > 0  THEN 1 ELSE 0 END) AS in_stock_count,
    SUM(CASE WHEN stock_count = 0  THEN 1 ELSE 0 END) AS out_of_stock_count
FROM bookstore.books
GROUP BY genre
ORDER BY out_of_stock_count DESC, genre;
```

**Why:** `CASE` turns booleans into 1s and 0s. `SUM` aggregates them per genre.

</details>

---

### Exercise 14 — Customer summary with zero-order handling

**Concepts:** GROUP BY, LEFT JOIN preview, COUNT of a column, CASE

**Prompt:** Show each customer's `customer_id`, `first_name`, `country`, and a summary column:
- If they have orders: number of orders as a number
- If they have no orders: `'No orders'` (as text)

Sort by `customer_id`.

<details>
<summary>Solution</summary>

```sql
SELECT
    c.customer_id,
    c.first_name,
    c.country,
    CASE
        WHEN COUNT(o.order_id) = 0 THEN 'No orders'
        ELSE COUNT(o.order_id)::TEXT
    END AS order_summary
FROM bookstore.customers c
LEFT JOIN bookstore.orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.country
ORDER BY c.customer_id;
```

**Why:** `LEFT JOIN` keeps all customers. `COUNT(o.order_id)` counts non-null IDs. `CASE` produces a text summary. `::TEXT` casts the count to text so both branches return the same type.

**Note:** This is a preview of Lesson 16 (Joins). Don't worry if it feels advanced — you'll understand it fully then.

</details>

---

### Exercise 15 — Identify command types

**Concepts:** DDL vs DML vs DCL vs TCL

**Prompt:** Classify each of the following:

1. `ALTER TABLE books ADD COLUMN isbn VARCHAR(20)`
2. `SELECT * FROM books WHERE price > 20`
3. `REVOKE SELECT ON books FROM analyst`
4. `BEGIN`
5. `TRUNCATE TABLE books`
6. `INSERT INTO authors (first_name) VALUES ('Test')`
7. `ROLLBACK`
8. `DROP SCHEMA bookstore CASCADE`

<details>
<summary>Solution</summary>

| # | Command | Category |
|:--|:---|:---|
| 1 | `ALTER TABLE ...` | DDL |
| 2 | `SELECT ...` | DML |
| 3 | `REVOKE ...` | DCL |
| 4 | `BEGIN` | TCL |
| 5 | `TRUNCATE TABLE ...` | DDL |
| 6 | `INSERT ...` | DML |
| 7 | `ROLLBACK` | TCL |
| 8 | `DROP SCHEMA ...` | DDL |

**Why it matters:** DDL changes structure (not rollbackable in Postgres), DML changes data (rollbackable), DCL manages permissions, TCL controls transactions.

</details>

---

## 👑 Boss

### Exercise 16 — Safe inventory increase

**Difficulty:** Boss
**Concepts:** Transactions, UPDATE, CASE, NULL, verification

**Prompt:** Write a transaction that:

1. Increases the `stock_count` of every book by 5 units, but only for books currently in stock (`in_stock = TRUE`)
2. Records a snapshot of the affected books before and after
3. Includes a rollback in case the result looks wrong
4. Commits if everything looks correct
5. Prints before/after `stock_count` for a specific book (`book_id = 1`)

**Design it however you like.** Justify your choices.

<details>
<summary>Solution</summary>

```sql
-- Before
SELECT book_id, title, in_stock, stock_count
FROM bookstore.books
WHERE in_stock = TRUE
ORDER BY book_id
LIMIT 5;

-- Specific book before
SELECT book_id, stock_count AS before_count
FROM bookstore.books
WHERE book_id = 1;

-- Start the transaction
BEGIN;

-- Increase stock for in-stock books
UPDATE bookstore.books
SET stock_count = stock_count + 5
WHERE in_stock = TRUE;

-- Check inside the transaction
SELECT book_id, title, in_stock, stock_count
FROM bookstore.books
WHERE in_stock = TRUE
ORDER BY book_id
LIMIT 5;

-- Specific book after
SELECT book_id, stock_count AS after_count
FROM bookstore.books
WHERE book_id = 1;

-- If it looks wrong, uncomment this:
-- ROLLBACK;

-- If it looks right, commit:
COMMIT;

-- Verify final state
SELECT book_id, stock_count
FROM bookstore.books
WHERE book_id = 1;
```

**Why it works:**
- `BEGIN` starts the transaction
- The `UPDATE` runs inside it
- You can inspect the results
- `COMMIT` makes the change permanent, or `ROLLBACK` undoes it

**Design notes:**
- Only `in_stock = TRUE` books are updated — the restock only makes sense for items already in the catalog
- `stock_count` has a `CHECK (stock_count >= 0)` constraint — the update preserves this
- The `WHERE in_stock = TRUE` filter also excludes books with `NULL` values (though none exist in this dataset)

</details>

---

## 📊 Grading Yourself

After each exercise, compare your query to the solution. Ask:

1. **Did you get the right rows?** — Row count matches?
2. **Did you get the right columns?** — Names and order?
3. **Did you use the right operators?** — `HAVING` vs `WHERE`, `IS NULL` vs `= NULL`?
4. **Could your query be simpler?** — The solution isn't always the *only* answer

**You don't have to match exactly.** Different approaches can both be correct. The point is understanding *why* the query works.

