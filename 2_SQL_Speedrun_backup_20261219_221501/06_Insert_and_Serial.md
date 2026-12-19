# 6. Insert and Serial

> **Prerequisite:** `4_Tables_DataTypes_Constraints.md` — you know what tables,
> data types, and constraints are.

---

## 🎯 What Is `INSERT`?

`INSERT` adds **new rows** to a table.

You've been using it since Lesson 1 — every seed data block was an `INSERT`.
But we never stopped to explain it properly. Now we do.

---

## 📖 The Anatomy of `INSERT`

```sql
INSERT INTO ecommerce.customers (first_name, last_name, email, phone, city, state)
VALUES ('Ava', 'Brown', 'ava.brown@example.com', '555-0001', 'Seattle', 'WA');
```

Breaking it down:

| Part | Meaning |
|:---|:---|
| `INSERT INTO ecommerce.customers` | Which table |
| `(first_name, last_name, email, phone, city, state)` | Which columns you're providing |
| `VALUES` | The actual data |
| `('Ava', 'Brown', ...)` | One row's values, in column order |
| `;` | End of statement |

**Rules:**
- The **number** of values must match the **number** of columns
- The **order** of values must match the **order** of columns
- Columns not listed are filled with their `DEFAULT` — or `NULL` if no default

---

## 📝 What Happens to Unlisted Columns

Our `customers` table:

```sql
CREATE TABLE ecommerce.customers (
    customer_id SERIAL PRIMARY KEY,
    first_name  VARCHAR(50),
    last_name   VARCHAR(50),
    email       VARCHAR(100) UNIQUE,
    phone       VARCHAR(20),
    city        VARCHAR(50),
    state       VARCHAR(50),
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

You insert:

```sql
INSERT INTO ecommerce.customers (first_name, last_name, email)
VALUES ('Ava', 'Brown', 'ava@example.com');
```

What happens:

| Column | Value | Why |
|:---|:---|:---|
| `customer_id` | Auto-generated (e.g. 7) | `SERIAL` |
| `first_name` | `'Ava'` | Provided |
| `last_name` | `'Brown'` | Provided |
| `email` | `'ava@example.com'` | Provided |
| `phone` | `NULL` | Not provided, no default |
| `city` | `NULL` | Not provided, no default |
| `state` | `NULL` | Not provided, no default |
| `created_at` | Current timestamp | `DEFAULT CURRENT_TIMESTAMP` |

**Key insight:** unlisted columns get their default, or `NULL`.

---

## 🧬 `SERIAL` — Auto-Incrementing IDs

Every `*_id` column in our tables uses `SERIAL`:

```sql
customer_id SERIAL PRIMARY KEY
```

### What `SERIAL` Actually Does

When you write `SERIAL`, Postgres does **three things behind the scenes**:

1. Creates the column as `INTEGER`
2. Creates a **sequence** (a counter) with that name
3. Sets the column's default to `nextval('sequence_name')`

So when you `INSERT` without providing an ID, Postgres asks the sequence for the next number.

### The Sequence

A **sequence** is a counter that lives in the database. It tracks "what's the next number to give out."

```sql
-- See the current value of the customers sequence
SELECT last_value FROM ecommerce.customers_customer_id_seq;
```

**Important:** the sequence is **not** the same as the max ID in the table. It only goes up. It never reuses numbers.

### Why `SERIAL`?

Because manual IDs are painful and error-prone:

```sql
-- ❌ Manual — you have to track what's next
INSERT INTO customers (customer_id, ...) VALUES (7, ...);

-- ✅ SERIAL — Postgres handles it
INSERT INTO customers (first_name, ...) VALUES ('Ava', ...);
```

**Rule:** never insert into a `SERIAL` column unless you have a specific reason. Let the database generate it.

### `SERIAL` variants

| Type | Underlying type | Range |
|:---|:---|:---|
| `SMALLSERIAL` | `SMALLINT` | -32,768 to 32,767 |
| `SERIAL` | `INT` | -2.1B to 2.1B |
| `BIGSERIAL` | `BIGINT` | -9.2 quintillion to 9.2 quintillion |

For most tables, `SERIAL` is enough. Use `BIGSERIAL` when you expect more than 2 billion rows.

### Modern alternative: `GENERATED ... AS IDENTITY`

Postgres 10+ introduced a standards-compliant alternative:

```sql
customer_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY
```

**The difference:** `SERIAL` is a Postgres-specific convenience; `IDENTITY` is the SQL standard. For learning, `SERIAL` is fine. In new production code, `IDENTITY` is preferred.

---

## 📝 Multi-Row `INSERT`

You can insert multiple rows in one statement:

```sql
INSERT INTO ecommerce.categories (category_name) VALUES
('Electronics'),
('Home & Kitchen'),
('Books'),
('Clothing'),
('Sports');
```

**Why this is better than five separate `INSERT`s:**
- One network round trip instead of five
- One transaction instead of five
- Faster for bulk loading

**Rule:** whenever you can, batch inserts.

---

## 🔙 `INSERT ... RETURNING`

Normally, `INSERT` doesn't tell you what it did. If you want to see the row that was inserted — including auto-generated values — use `RETURNING`:

```sql
INSERT INTO ecommerce.customers (first_name, last_name, email)
VALUES ('Ava', 'Brown', 'ava@example.com')
RETURNING customer_id, first_name, created_at;
```

Output:
```
customer_id | first_name |          created_at
------------+------------+-------------------------------
          7 | Ava        | 2025-11-06 17:28:00.123456+03
```

**Why this matters:**
- You see the ID Postgres generated
- You confirm the row was actually inserted
- Essential when other code depends on the new ID

**Common pattern:**
```sql
INSERT INTO ecommerce.orders (customer_id, product_id, quantity)
VALUES (2, 1, 3)
RETURNING order_id;
-- Now you have the new order_id for logging or further processing
```

---

## ⚠️ Common Pitfalls

### 1. Forgetting the column list

```sql
-- ❌ Fragile — depends on table column order
INSERT INTO ecommerce.customers
VALUES (7, 'Ava', 'Brown', 'ava@example.com', NULL, NULL, NULL, now());
```

This **only works if the values match the exact column order** — and it breaks the moment someone adds a column. **Always use the column list.**

### 2. Wrong number of values

```sql
-- ❌ 3 columns, 2 values
INSERT INTO ecommerce.customers (first_name, last_name, email)
VALUES ('Ava', 'Brown');

-- Error: INSERT has more target columns than expressions
```

### 3. Duplicate `UNIQUE` values

```sql
-- ❌ Second insert fails — email must be unique
INSERT INTO ecommerce.customers (first_name, email)
VALUES ('Ava', 'ava@example.com');

INSERT INTO ecommerce.customers (first_name, email)
VALUES ('Ben', 'ava@example.com');

-- Error: duplicate key value violates unique constraint "customers_email_key"
```

### 4. Referencing a row that doesn't exist

```sql
-- ❌ customer_id 999 doesn't exist
INSERT INTO ecommerce.orders (customer_id, product_id, quantity)
VALUES (999, 1, 2);

-- Error: insert or update on table "orders" violates foreign key constraint
```

### 5. Providing a value for `SERIAL`

```sql
-- ⚠️ Works, but usually wrong
INSERT INTO ecommerce.customers (customer_id, first_name)
VALUES (999, 'Ava');
```

This inserts with ID 999. The sequence is now **out of sync** — the next auto-insert will try ID 7 (or whatever the sequence was at), and if 999 was already taken, you'll get conflicts.

**Rule:** don't insert into `SERIAL` columns.

### 6. Mismatched types

```sql
-- ❌ 'Ava' is a string; product_id expects an INT
INSERT INTO ecommerce.orders (customer_id, product_id, quantity)
VALUES (2, 'Wireless Mouse', 3);
```

Types must match the column type.

---

## 🧠 Rule of Thumb

| Situation | Do this |
|:---|:---|
| Inserting a new row | Always list the columns |
| Inserting many rows | One `INSERT` with multiple `VALUES` tuples |
| Need the generated ID | Add `RETURNING` |
| `SERIAL` column | Omit it from the column list — let Postgres fill it |
| Recurring inserts | Consider `ON CONFLICT DO NOTHING` (Lesson 8) |

---

## 🧪 Run the Demo

This lesson has a matching SQL file:

📄 **`sql/04_insert_demo.sql`**

It demonstrates the following patterns:

---

### Block 1 — Basic `INSERT`

```sql
INSERT INTO ecommerce.customers (first_name, last_name, email, phone, city, state)
VALUES ('Ava', 'Brown', 'ava.brown@example.com', '555-0001', 'Seattle', 'WA');
```

Standard insert. All columns except the auto-generated ones.

---

### Block 2 — `INSERT` with `RETURNING`

```sql
INSERT INTO ecommerce.customers (first_name, last_name, email)
VALUES ('Ben', 'Carter', 'ben.carter@example.com')
RETURNING customer_id, first_name, created_at;
```

Confirms what was inserted — including the auto-generated ID and timestamp.

---

### Block 3 — Multi-Row `INSERT`

```sql
INSERT INTO ecommerce.categories (category_name) VALUES
('Books'),
('Clothing'),
('Sports');
```

Adds three categories in a single statement.

---

### Block 4 — `INSERT` relying on `DEFAULT` values

```sql
INSERT INTO ecommerce.products (product_name, category, price)
VALUES ('Notebook', 'Office', 4.99);
```

Omits `in_stock` — uses its `DEFAULT TRUE`.
Omits `created_at` — uses its `DEFAULT CURRENT_TIMESTAMP`.
Omits `product_id` — `SERIAL` generates it.

---

### Block 5 — Verify with `SELECT`

```sql
SELECT customer_id, first_name, last_name, created_at
FROM ecommerce.customers
WHERE email IN ('ava.brown@example.com', 'ben.carter@example.com');

SELECT product_id, product_name, in_stock, created_at
FROM ecommerce.products
WHERE product_name = 'Notebook';

SELECT * FROM ecommerce.categories;
```

Confirms every insert worked and shows what Postgres auto-generated.

---

## 🧠 Rule of Thumb — `INSERT` Checklist

Before running an `INSERT`:

| Check | Why |
|:---|:---|
| Did I list the columns? | Safer than relying on column order |
| Are values in the same order as columns? | Postgres positions match by order |
| Did I skip auto-generated columns? | `SERIAL` and `DEFAULT` handle them |
| Are `UNIQUE` values actually unique? | Will error if not |
| Do foreign keys point to real rows? | Will error if not |
| Types match column types? | Will error if not |

---

## 🧩 Concepts Introduced

- **`INSERT INTO ... VALUES`** — adding rows
- **Column list vs no column list** — always use the column list
- **Multi-row `INSERT`** — one statement, many rows
- **`INSERT ... RETURNING`** — see what was inserted
- **`SERIAL`** — auto-incrementing integer
- **Sequence** — the counter behind `SERIAL`
- **`DEFAULT`** — fills columns you don't list
- **`NULL` vs `DEFAULT`** — how unlisted columns are handled
- **`GENERATED ... AS IDENTITY`** — modern alternative to `SERIAL`
- **`ON CONFLICT`** — hint at Lesson 8

---

## ➡️ Next

**`7_SQL_Command_Categories.md`** — DDL, DML, DCL, TCL. Every SQL command
belongs to one of four categories. This lesson gives you the map.
