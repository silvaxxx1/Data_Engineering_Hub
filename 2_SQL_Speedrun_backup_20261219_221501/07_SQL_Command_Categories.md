# 7. SQL Command Categories

> **Prerequisite:** `2_CRUD_Operations.md`, `4_Tables_DataTypes_Constraints.md` —
> you've used `SELECT`, `INSERT`, `UPDATE`, `DELETE`, `CREATE`, `ALTER`,
> `DROP`, and `TRUNCATE`.

---

## 🎯 Why This Lesson Exists

Every SQL command you'll ever write falls into **one of four categories**:

| Category | Full Name | What It Controls |
|:---|:---|:---|ecommerce.customers
| **DDL** | Data Definition Language | The **structure** of the database |
| **DML** | Data Manipulation Language | The **data** inside tables |
| **DCL** | Data Control Language | **Permissions** and access |
| **TCL** | Transaction Control Language | **Transactions** and consistency |

Knowing which category a command belongs to tells you:
- What it affects (structure vs data vs permissions vs state)
- Whether it can be rolled back
- Whether it needs special privileges

This is the map. Everything you've already learned — and everything you'll learn — fits into it.

---

## 📖 DDL — Data Definition Language

**DDL defines and manages the structure of the database.** It's about *shape*, not data.

| Command | What It Does |
|:---|:---|
| `CREATE` | Make a new object (database, schema, table, view, index) |
| `ALTER` | Change an existing object's structure |
| `DROP` | Remove an object entirely |
| `TRUNCATE` | Remove all rows from a table — but keep the table |

### What DDL is For

- Setting up your database from scratch
- Evolving your schema as requirements change
- Cleaning up unused tables
- Resetting a table without dropping it

### Key Properties

- **Not transactional in Postgres** — most DDL commits immediately and can't be rolled back
- **Changes the structure** — not the data inside
- **Typically restricted** — in production, only admins run DDL

### Examples you've already seen

```sql
CREATE DATABASE ecommerce_db;
CREATE SCHEMA ecommerce;
CREATE TABLE ecommerce.customers (...);
ALTER TABLE ecommerce.products ADD COLUMN category_id INT;
DROP TABLE ecommerce.categories;
TRUNCATE TABLE ecommerce.categories CASCADE;
```

**Everything in `01_create_table.sql` and `03_ddl_demo.sql` was DDL.**

---

## 📖 DML — Data Manipulation Language

**DML works with the data inside tables.** It's the day-to-day operations.

| Command | What It Does |
|:---|:---|
| `SELECT` | Read data |
| `INSERT` | Add new rows |
| `UPDATE` | Modify existing rows |
| `DELETE` | Remove rows |

### What DML is For

- Querying data (SELECT — the most-used SQL command)
- Loading data (INSERT)
- Fixing data (UPDATE)
- Removing data (DELETE)

### Key Properties

- **Transactional** — can be rolled back (with TCL commands)
- **Doesn't change the structure** — only the rows inside
- **What most applications do** — 99% of SQL in production is DML
- **Fits inside transactions** — you can `BEGIN`, do DML, then `COMMIT` or `ROLLBACK`

### The "CRUD" mapping

DML *is* CRUD:

| CRUD | DML Command |
|:---|:---|
| Create | `INSERT` |
| Read | `SELECT` |
| Update | `UPDATE` |
| Delete | `DELETE` |

That's why Lesson 2 was about DML.

### Examples you've already seen

```sql
SELECT * FROM ecommerce.customers;
INSERT INTO ecommerce.customers (...) VALUES (...);
UPDATE ecommerce.customers SET city = 'Portland' WHERE ...;
DELETE FROM ecommerce.customers WHERE customer_id = 1;
```

**Everything in `02_crud_basics.sql` and `04_insert_demo.sql` was DML.**

---

## 📖 DCL — Data Control Language

**DCL manages permissions.** It's about *who* can do *what*.

| Command | What It Does |
|:---|:---|
| `GRANT` | Give a user a privilege |
| `REVOKE` | Take a privilege away |

### What DCL is For

- Giving a user read access to a table
- Removing write access from a role
- Setting up role-based access control (RBAC)

### Key Properties

- **Admin-level commands** — you need privileges to grant privileges
- **Not commonly used in single-user setups** — but essential in production
- **Per-object and per-privilege** — you grant specific commands on specific tables

### The syntax

**Grant:**

```sql
GRANT SELECT, INSERT ON ecommerce.products TO analyst_role;
```

**Revoke:**

```sql
REVOKE INSERT ON ecommerce.products FROM analyst_role;
```

### The privilege types

| Privilege | What It Allows |
|:---|:---|
| `SELECT` | Read rows |
| `INSERT` | Add rows |
| `UPDATE` | Change rows |
| `DELETE` | Remove rows |
| `TRUNCATE` | Wipe a table |
| `ALL` | Everything |

### Why we can't demo it here

DCL requires **multiple users**. In our single-user setup (`postgres` superuser), there's no one else to grant to or revoke from.

**In production:** a data engineer sets up roles like:
- `analyst_role` — read-only on `marts` schema
- `etl_role` — read/write on `staging` and `raw`
- `admin_role` — everything

Then `GRANT` and `REVOKE` manage membership.

### Named-role example (for reference)

```sql
-- Create a role
CREATE ROLE analyst_role;

-- Grant read access
GRANT SELECT ON ALL TABLES IN SCHEMA ecommerce TO analyst_role;

-- Create a user and add them to the role
CREATE USER alice WITH PASSWORD 'secret';
GRANT analyst_role TO alice;
```

Alice now has SELECT on everything in `ecommerce` — but nothing else.

---

## 📖 TCL — Transaction Control Language

**TCL manages transactions.** It's about grouping DML into atomic units.

| Command | What It Does |
|:---|:---|
| `BEGIN` | Start a transaction |
| `COMMIT` | Save the transaction permanently |
| `ROLLBACK` | Undo the transaction |
| `SAVEPOINT` | Set a checkpoint inside a transaction |
| `ROLLBACK TO SAVEPOINT` | Undo back to a specific checkpoint |

### What TCL is For

- Grouping multiple DML statements into one atomic unit
- Undoing mistakes before they're permanent
- Partial rollbacks (SAVEPOINT)
- Ensuring consistency across related changes

### Key Properties

- **Only affects DML** — you can't roll back DDL (`CREATE`, `ALTER`, `DROP`)
- **Auto-commit is the default** — every statement is its own transaction unless you `BEGIN`
- **Critical for production** — bank transfers, order processing, batch loads

### The bank transfer example

```sql
BEGIN;

UPDATE accounts SET balance = balance - 100 WHERE account_id = 1;
UPDATE accounts SET balance = balance + 100 WHERE account_id = 2;

COMMIT;
```

If the second `UPDATE` fails, the `ROLLBACK` (implicit, on error) undoes the first. **Both succeed, or neither does.** That's atomicity.

### Auto-commit — what happens without TCL

Every statement you've run so far has been its own transaction:

```sql
UPDATE ecommerce.products SET price = 99.99 WHERE product_id = 1;
-- ↑ Postgres implicitly: BEGIN; UPDATE ...; COMMIT;
```

You don't see it, but it happens. The change is permanent the moment the statement returns.

### With TCL — explicit control

```sql
BEGIN;
UPDATE ecommerce.products SET price = 99.99 WHERE product_id = 1;
-- Not permanent yet. Roll back if you change your mind.
ROLLBACK;
-- Price is back to the original.
```

Or:

```sql
BEGIN;
UPDATE ecommerce.products SET price = 99.99 WHERE product_id = 1;
COMMIT;
-- Now it's permanent.
```

### SAVEPOINT — partial rollback

```sql
BEGIN;

UPDATE ecommerce.products SET price = price * 1.1;
SAVEPOINT before_discount;

UPDATE ecommerce.products SET price = price * 0.5 WHERE category = 'clearance';

ROLLBACK TO SAVEPOINT before_discount;
-- Only the discount is rolled back. The 1.1x change is still pending.

COMMIT;
-- The 1.1x change is now permanent.
```

**This is covered in detail in Lesson 8.**

---

## 🧩 The Full Map

| Category | Command | Type of Change | Transactional? |
|:---|:---|:---|:---|
| **DDL** | `CREATE` | Structure | ❌ No |
| | `ALTER` | Structure | ❌ No |
| | `DROP` | Structure | ❌ No |
| | `TRUNCATE` | Data | ❌ No (in Postgres) |
| **DML** | `SELECT` | Read | ✅ Yes |
| | `INSERT` | Data | ✅ Yes |
| | `UPDATE` | Data | ✅ Yes |
| | `DELETE` | Data | ✅ Yes |
| **DCL** | `GRANT` | Permissions | ❌ No |
| | `REVOKE` | Permissions | ❌ No |
| **TCL** | `BEGIN` | Transaction | — (starts one) |
| | `COMMIT` | Transaction | — (ends one) |
| | `ROLLBACK` | Transaction | — (undoes one) |
| | `SAVEPOINT` | Transaction | — (checkpoint) |

---

## 🧠 Rules of Thumb

| Question | Answer |
|:---|:---|
| Changes table shape? | DDL |
| Changes rows? | DML |
| Changes permissions? | DCL |
| Manages transactions? | TCL |
| Can I roll it back? | Yes for DML, no for DDL/DCL |
| Can I put it inside `BEGIN...COMMIT`? | Yes for DML, mostly no for DDL/DCL |

---

## ⚠️ Common Pitfalls

### 1. Assuming DDL can be rolled back

```sql
BEGIN;
DROP TABLE ecommerce.customers;
ROLLBACK;
-- ❌ ERROR: the table is still gone
```

In Postgres, **DDL auto-commits** — you can't undo it with `ROLLBACK`.

**In some databases** (Oracle, SQL Server), DDL *can* be transactional. Postgres and MySQL can't.

### 2. Forgetting that `SELECT` is DML

Many people think `SELECT` is in its own category ("DQL" — Data Query Language). Most databases group it under DML. Treat it as DML.

### 3. Thinking `TRUNCATE` is DML

`TRUNCATE` feels like `DELETE` — but it's classified as DDL because it acts on the table structure (resets sequences, for example). And unlike `DELETE`, it's not transactional.

### 4. Confusing `DELETE` and `TRUNCATE`

| | `DELETE` | `TRUNCATE` |
|:---|:---|:---|
| Category | DML | DDL |
| Rollbackable? | ✅ Yes | ❌ No |
| Can have `WHERE`? | ✅ Yes | ❌ No |
| Resets `SERIAL`? | ❌ No | ✅ Yes |
| Speed | Row-by-row | Instant |

### 5. Running DCL on the wrong object

```sql
-- ❌ Only works on tables/views
GRANT SELECT ON ecommerce.customers TO analyst_role;
```

You grant privileges on **objects** (tables, views, sequences), not databases.

---

## 🧩 Concepts Introduced

- **DDL** — Data Definition Language (`CREATE`, `ALTER`, `DROP`, `TRUNCATE`)
- **DML** — Data Manipulation Language (`SELECT`, `INSERT`, `UPDATE`, `DELETE`)
- **DCL** — Data Control Language (`GRANT`, `REVOKE`)
- **TCL** — Transaction Control Language (`BEGIN`, `COMMIT`, `ROLLBACK`, `SAVEPOINT`)
- **Auto-commit** — every statement is its own transaction by default
- **DDL is not transactional in Postgres** — can't roll back `CREATE`/`DROP`/`ALTER`
- **Privileges** — what DCL grants and revokes

---

## 🧪 No Demo File

This lesson is **concept-only**. There's no matching `.sql` file — you've already run examples of every category in previous lessons.

If you want to see DCL in action, you'd need a multi-user setup. That's covered in production DE (later module).

If you want to see TCL in action, Lesson 8 has the demo.

---

## ➡️ Next

**`8_Transactions_and_ACID.md`** — the deep dive into TCL. What a transaction
actually is, what ACID means, and how `BEGIN`, `COMMIT`, `ROLLBACK`, and
`SAVEPOINT` work in practice. This is where the real power of relational
databases shows up.
