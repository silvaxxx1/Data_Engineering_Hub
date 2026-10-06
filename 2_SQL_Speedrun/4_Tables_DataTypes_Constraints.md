# 4. Tables, Data Types, and Constraints

> **Prerequisite:** `1_Databases_and_Setup.md`, `3_Create_Database_and_Schema.md` —
> you have `ecommerce_db`, the `ecommerce` schema, and can read/write data.

---

## 🎯 What Is a Table?

A **table** is a structured collection of data organized into **rows** and **columns**.

| Term | Meaning | Example |
|:---|:---|:---|
| **Column** | A defined field — the "shape" of the data | `first_name`, `email` |
| **Row** | One record — one actual entry | A single customer's data |
| **Cell** | The intersection — one value | `'John'` in the `first_name` column |

A table is created with `CREATE TABLE`. It has:
- A **name**
- A **schema** it lives in
- A list of **columns**
- Each column has a **data type** and optional **constraints**

---

## 📖 The Anatomy of `CREATE TABLE`

Here's the customers table from our setup file:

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

Let's break it down:

| Line | What It Says |
|:---|:---|
| `CREATE TABLE ecommerce.customers` | Create a table named `customers` in the `ecommerce` schema |
| `(` … `)` | The column list — everything inside these parentheses defines the table |
| `customer_id SERIAL PRIMARY KEY` | Column named `customer_id`, auto-incrementing, uniquely identifies rows |
| `first_name VARCHAR(50)` | Text column, up to 50 characters |
| `email VARCHAR(100) UNIQUE` | Text column, no two rows can share a value |
| `created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP` | Timestamp column; if not provided, Postgres fills in "now" |
| `;` | Ends the statement |

**One statement. Multiple lines. Semicolon at the end.**

---

## 🧬 Data Types

Every column must declare a **data type** — what kind of data it can hold.

Postgres groups data types into four families.

### 1. Text

| Type | Description | Max length |
|:---|:---|:---|
| `CHAR(n)` | Fixed-length text | Exactly `n` characters |
| `VARCHAR(n)` | Variable-length text with a cap | Up to `n` characters |
| `TEXT` | Variable-length text, no cap | Unlimited |

**When to use each:**

| Scenario | Best type |
|:---|:---|
| A code with a fixed format, like `'US'` or `'NY'` | `CHAR(2)` |
| Names, emails, cities — known-ish length | `VARCHAR(n)` |
| Reviews, descriptions, JSON dumps — unknown length | `TEXT` |

**Why not always use `TEXT`?** `TEXT` takes more memory and can be slower to index. `VARCHAR` is more efficient for known-size data. But if the length is genuinely unknown, use `TEXT`.

**Pitfall:** The video mentions `VARCHAR` max length is 255. **That's wrong.** `VARCHAR` in Postgres supports up to **1 GB**. The 255 limit was a MySQL quirk. Always check the actual database.

### 2. Numeric

| Type | Description | Range |
|:---|:---|:---|
| `SMALLINT` | Small integer | -32,768 to 32,767 |
| `INT` / `INTEGER` | Standard integer | -2.1B to 2.1B |
| `BIGINT` | Large integer | -9.2 quintillion to 9.2 quintillion |
| `NUMERIC(p, s)` | Exact decimal with precision `p` and scale `s` | User-defined |
| `REAL` | 4-byte floating point | Approximate |
| `DOUBLE PRECISION` | 8-byte floating point | Approximate |
| `SERIAL` | Auto-incrementing integer (1, 2, 3, …) | Same as `INT` |

**Key rule for money:** Use `NUMERIC(p, s)`, never `FLOAT`/`REAL`/`DOUBLE`. Floats round and lose cents over time. `NUMERIC` keeps exact values.

Our `products.price` uses:
```sql
price NUMERIC(10, 2)
```

That means: **max 10 digits total, 2 after the decimal point** — up to `99,999,999.99`.

**Why `SERIAL` for IDs?** It auto-increments. You don't provide a value; Postgres generates the next integer. We'll cover this fully in Lesson 6.

### 3. Date and Time

| Type | Stores | Example |
|:---|:---|:---|
| `DATE` | Date only | `2025-11-06` |
| `TIME` | Time only | `17:28:00` |
| `TIMESTAMP` | Date + time | `2025-11-06 17:28:00` |
| `TIMESTAMPTZ` | Date + time + timezone | `2025-11-06 17:28:00+03` |

**Pitfall:** `TIMESTAMP` has no timezone. If your data crosses time zones, use `TIMESTAMPTZ`.

### 4. Boolean and Others

| Type | Description |
|:---|:---|
| `BOOLEAN` | True/false |
| `JSON` | JSON text |
| `JSONB` | JSON binary — faster queries |
| `ARRAY` | Lists of any type |
| `UUID` | Universally unique identifier |

**Boolean example from our table:**
```sql
in_stock BOOLEAN DEFAULT TRUE
```

**JSON example (not in our tables yet, but you'll see it later):**
```sql
metadata JSONB
```

---

## 🔒 Constraints

A **constraint** is a rule that data must satisfy. Constraints make tables more than just containers — they enforce correctness.

### `NOT NULL` — the column must have a value

```sql
product_name VARCHAR(100) NOT NULL
```

Empty strings are allowed. `NULL` (missing) is not.

### `UNIQUE` — no duplicate values

```sql
email VARCHAR(100) UNIQUE
```

No two rows can have the same email. But `NULL`s are treated as distinct, so multiple rows can have `NULL` email.

### `PRIMARY KEY` — uniquely identifies each row

```sql
customer_id SERIAL PRIMARY KEY
```

**A `PRIMARY KEY` is:**
- `NOT NULL`
- `UNIQUE`
- The primary way to reference a row

Every table should have one. It's the row's identity.

### `FOREIGN KEY` — links to another table

```sql
customer_id INT REFERENCES ecommerce.customers(customer_id)
```

The value in this column must exist in the referenced table's referenced column.

**Why it matters:** prevents orphan rows — you can't have an order pointing to a customer who doesn't exist.

### `CHECK` — validates a condition

```sql
price NUMERIC(10, 2) CHECK (price >= 0)
quantity INT CHECK (quantity > 0)
```

Any insert or update must satisfy the condition. Postgres rejects the row otherwise.

**Good for:**
- Prices can't be negative
- Ages must be positive
- Status must be one of a known set: `CHECK (status IN ('pending', 'shipped', 'delivered'))`

### `DEFAULT` — value if none is provided

```sql
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
in_stock BOOLEAN DEFAULT TRUE
```

If the `INSERT` doesn't provide a value, Postgres uses the default.

**Good for:**
- Timestamps (auto-"now")
- Booleans (default `true`/`false`)
- Status fields (default `'pending'`)
- Counters (default `0`)

### `ON DELETE CASCADE` — propagate deletes

```sql
customer_id INT REFERENCES ecommerce.customers(customer_id) ON DELETE CASCADE
```

**If you delete a customer, their orders are automatically deleted too.**

Options for `ON DELETE`:

| Option | What Happens |
|:---|:---|
| (nothing) | Postgres blocks the delete — the referencing row must be deleted first |
| `CASCADE` | Delete child rows too |
| `SET NULL` | Set the foreign key column to `NULL` |
| `SET DEFAULT` | Set the foreign key to its default value |
| `RESTRICT` | Same as nothing (default) |

**Our `orders` table uses `CASCADE` for `customer_id`** — so deleting a customer removes their orders. It does **not** cascade for `product_id` — so deleting a product is blocked if orders reference it (safer for history).

---

## 🧩 Full Constraint Reference

| Constraint | Prevents | Allows |
|:---|:---|:---|
| `NOT NULL` | Missing values | Any non-null value |
| `UNIQUE` | Duplicates | Multiple `NULL`s |
| `PRIMARY KEY` | Duplicates + nulls | Unique non-null values |
| `FOREIGN KEY` | Orphans | Values that exist in the referenced table |
| `CHECK` | Conditions violated | Values that pass the check |
| `DEFAULT` | Missing values | Any value, with a fallback |
| `ON DELETE CASCADE` | Blocks parent delete | Deletes child rows with parent |

---

## ⚠️ Common Pitfalls

### 1. Spaces in identifiers

```sql
first name VARCHAR(50)   -- ❌ two tokens
first_name VARCHAR(50)   -- ✅ one token
```

Use underscores. If you must have a space, wrap it in double quotes — but then you'll need quotes everywhere.

### 2. Reserved keywords as column names

```sql
create TIMESTAMP         -- ❌ `create` is a keyword
created_at TIMESTAMP     -- ✅
```

Common reserved words to avoid: `create`, `select`, `from`, `where`, `order`, `group`, `user`, `table`.

### 3. Semicolons inside the parentheses

```sql
CREATE TABLE t (
    id INT;               -- ❌ semicolon ends the statement
    name VARCHAR(50)
);

CREATE TABLE t (
    id INT,               -- ✅ comma separates columns
    name VARCHAR(50)
);
```

**Commas separate columns. Semicolons end statements.**

### 4. Forgetting `IF NOT EXISTS`

```sql
CREATE TABLE ecommerce.customers (...);        -- ❌ errors on second run
CREATE TABLE IF NOT EXISTS ecommerce.customers (...);  -- ✅ safe to re-run
```

### 5. Using `FLOAT` for money

```sql
price FLOAT              -- ❌ rounding errors over time
price NUMERIC(10, 2)     -- ✅ exact
```

### 6. Mismatched types in foreign keys

```sql
-- customers.customer_id is INT
-- orders.customer_id must also be INT
customer_id INT REFERENCES ecommerce.customers(customer_id)  -- ✅
customer_id VARCHAR(50) REFERENCES ...                        -- ❌
```

**Referenced and referencing columns must have the same type.**

---

## 🧠 Rule of Thumb

| Situation | Choice |
|:---|:---|
| A name, email, city | `VARCHAR(n)` |
| A review, description | `TEXT` |
| A fixed short code | `CHAR(n)` |
| Money | `NUMERIC(p, s)` |
| A counter or ID | `SERIAL` or `INT` |
| True/false | `BOOLEAN` |
| Timestamp | `TIMESTAMPTZ` |
| A known set of values | `CHECK (col IN (...))` |

---

## 🧪 Run the Demo

This lesson has a matching SQL file:

📄 **`sql/03_ddl_demo.sql`**

It demonstrates three DDL commands in sequence:
`ALTER`, `TRUNCATE`, `DROP`.

Run it in DBeaver after finishing the reading. Below is what each block does.

---

### Block 1 — `ALTER TABLE ... ADD COLUMN`

```sql
ALTER TABLE ecommerce.products
ADD COLUMN IF NOT EXISTS category_id INT;
```

Adds a new column to an **existing** table.

- `ALTER TABLE` — modifies an existing table
- `ADD COLUMN` — what kind of change
- `IF NOT EXISTS` — skip if the column already exists
- `INT` — the new column's type

**Why:** the original `products` table didn't have a `category_id` — it only had a text `category`. This adds the proper foreign key column.

**After this runs:** every existing product has `category_id = NULL`.

---

### Block 2 — `ALTER TABLE ... ADD CONSTRAINT`

```sql
ALTER TABLE ecommerce.products
ADD CONSTRAINT fk_products_category
FOREIGN KEY (category_id)
REFERENCES ecommerce.categories(category_id);
```

Adds a **foreign key constraint** to an existing column.

- `fk_products_category` — a name you give the constraint
- `FOREIGN KEY (category_id)` — which column
- `REFERENCES ecommerce.categories(category_id)` — what it points to

**Why:** this enforces integrity. From now on, `products.category_id` must reference a real `categories.category_id`.

**Pitfall:** the constraint fails if any existing row has a `category_id` that doesn't exist in `categories`. Since all values are still `NULL`, it passes.

---

### Block 3 — `UPDATE` to populate

```sql
UPDATE ecommerce.products SET category_id = 1 WHERE category = 'Electronics';
UPDATE ecommerce.products SET category_id = 2 WHERE category = 'Home & Kitchen';
```

Two `UPDATE` statements that fill the new column with actual values, based on the old text `category`.

**Why:** the new column starts empty. This backfills it.

**Note:** this assumes `categories.category_id` = 1 for `'Electronics'` and 2 for `'Home & Kitchen'`. Those IDs were auto-generated by `SERIAL` when the seed data was inserted.

---

### Block 4 — `TRUNCATE TABLE`

```sql
TRUNCATE TABLE ecommerce.categories;
```

Removes **all rows** from the table but keeps the table itself.

- The table still exists
- The columns, constraints, indexes — everything stays
- Only the data is gone

**Why it's useful:** faster than `DELETE` (no row-by-row logging) when you want to wipe a table cleanly.

**Pitfall:** `TRUNCATE` can't be used on a table referenced by a foreign key — unless you add `CASCADE`.

---

### Block 5 — `DROP TABLE`

```sql
DROP TABLE ecommerce.categories;
```

Removes the table **entirely** — data, structure, constraints, indexes.

**Why it's shown:** so you can see the difference from `TRUNCATE`:
- `TRUNCATE` removes data only
- `DROP` removes everything

**Pitfall:** if `products.category_id` references `categories`, `DROP` fails. You need `CASCADE`.

---

### Block 6 — Recreate

```sql
CREATE TABLE IF NOT EXISTS ecommerce.categories (
    category_id   SERIAL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL
);

INSERT INTO ecommerce.categories (category_name) VALUES
('Electronics'), ('Home & Kitchen');
```

Rebuilds the table and re-inserts the two categories.

**Why:** so the database is left in a working state. Without this, the next demo would fail.

---

## 🧠 Rule of Thumb — Command Comparison

| Command | Keeps table? | Keeps data? | Removes structure? |
|:---|:---|:---|:---|
| `TRUNCATE` | ✅ Yes | ❌ No | ❌ No |
| `DROP` | ❌ No | ❌ No | ✅ Yes |
| `ALTER` | ✅ Yes | ✅ Yes | Modifies structure only |

---

## ✅ Practice

Run the matching SQL file: `sql/03_ddl_demo.sql`

It demonstrates:
1. **ALTER** — add a column to `products`
2. **ALTER** — add a foreign key constraint
3. **TRUNCATE** — wipe `categories` data
4. **DROP** — remove `categories` entirely
5. **Recreate** — restore the `categories` table
6. **INSERT** — restore the seed data

**After running it, verify** that `products` now has a `category_id` column.

---

## 🧩 Concepts Introduced

- **Tables** — rows, columns, cells
- **Data types** — text, numeric, date/time, boolean, JSON, arrays
- **`VARCHAR` vs `TEXT` vs `CHAR`** — when to use each
- **`NUMERIC` vs `FLOAT`** — why money needs `NUMERIC`
- **`SERIAL`** — auto-incrementing integer
- **Constraints** — `NOT NULL`, `UNIQUE`, `PRIMARY KEY`, `FOREIGN KEY`, `CHECK`, `DEFAULT`
- **`ON DELETE CASCADE`** — and the alternatives
- **`ALTER TABLE`** — modifying tables after creation
- **`TRUNCATE`** — wipe data, keep structure
- **`DROP TABLE`** — remove table entirely

---

## ➡️ Next

**`5_Data_Modeling_ERD.md`** — before building a database, you plan it. This lesson
shows you how to diagram tables and relationships, using our e-commerce
database as the example.
