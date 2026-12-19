# 2. CRUD Operations

> **Prerequisite:** `1_Databases_and_Setup.md` — you have `ecommerce_db` created with 4 tables and seed data.

---

## 🎯 What Is CRUD?

Every database interaction boils down to four operations:

| Letter | Operation | SQL Command |
|:---|:---|:---|
| **C** | Create | `INSERT` |
| **R** | Read | `SELECT` |
| **U** | Update | `UPDATE` |
| **D** | Delete | `DELETE` |

If you can do these four, you can interact with any table in any database.

---

## 📖 Read — SELECT

The most common operation. You use it constantly.

### All columns, all rows

```sql
SELECT * FROM ecommerce.customers;
```

- `SELECT *` → every column
- `FROM ecommerce.customers` → from this table
- No filter → every row comes back

### Specific columns

```sql
SELECT first_name, email FROM ecommerce.customers;
```

Only the columns you ask for come back. Fewer columns = less data to move.

### With a filter (preview of things to come)

```sql
SELECT first_name, email
FROM ecommerce.customers
WHERE city = 'Chicago';
```

`WHERE` narrows the result. We'll cover it in detail later.

---

## ➕ Create — INSERT

Add a new row to a table.

```sql
INSERT INTO ecommerce.customers (first_name, last_name, email, phone, city, state)
VALUES ('Ava', 'Brown', 'ava.brown@example.com', '555-0001', 'Seattle', 'WA');
```

### What's happening

- **Column list** in parentheses — the columns you're providing values for
- **`VALUES`** — the actual data, in the same order
- **Missing columns are auto-filled**:
  - `customer_id` uses `SERIAL` → Postgres generates the next number
  - `created_at` uses `DEFAULT CURRENT_TIMESTAMP` → Postgres fills in "now"

### Rule

The number of columns must match the number of values. Order matters.

---

## ✏️ Update — UPDATE

Change existing data.

```sql
UPDATE ecommerce.customers
SET city = 'Portland'
WHERE email = 'ava.brown@example.com';
```

### Structure

- **`UPDATE table`** — which table
- **`SET column = value`** — what to change
- **`WHERE condition`** — which rows to change

### ⚠️ The Most Important Warning in SQL

**If you forget `WHERE`, every row gets updated.**

```sql
UPDATE ecommerce.customers SET city = 'Portland';
-- ☠️ Every customer is now in Portland.
```

Always write the `WHERE` first, then the `SET`. Muscle memory saves you.

---

## ❌ Delete — DELETE

Remove rows from a table.

```sql
DELETE FROM ecommerce.customers
WHERE email = 'ava.brown@example.com';
```

### Structure

- **`DELETE FROM table`** — which table
- **`WHERE condition`** — which rows to remove

### ⚠️ Same Warning

**No `WHERE` = every row deleted.**

```sql
DELETE FROM ecommerce.customers;
-- ☠️ Table is empty. Structure remains. Data is gone.
```

---

## 🧠 Rule of Thumb

| Command | `WHERE` needed? | Risk if forgotten |
|:---|:---|:---|
| `SELECT` | Optional | Just returns too many rows |
| `INSERT` | N/A | No risk — inserts one row |
| `UPDATE` | **Almost always** | Overwrites every row |
| `DELETE` | **Almost always** | Deletes every row |

**Habit:** Write `WHERE` before you write `SET` or the delete condition.

---

## ✅ Practice

Run the matching SQL file: `sql/02_crud_basics.sql`

It does this in order:

1. `SELECT` from all 4 tables — see the seed data
2. `INSERT` a new customer (Ava)
3. `UPDATE` Ava's city to Portland
4. `DELETE` Ava
5. `SELECT` again — confirm Ava is gone
