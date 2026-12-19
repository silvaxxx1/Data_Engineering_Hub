# 3. Create Database and Schema

> **Prerequisite:** `2_CRUD_Operations.md` — you can read, insert, update, and delete data.

---

## 🎯 What Are We Building?

Two things:

1. A **database** — a container for related data
2. A **schema** — a folder inside that database

You've already created both in Lesson 1 (`ecommerce_db` and `ecommerce`). Now we zoom in on *what they actually are* and *why they exist*.

---

## 🧱 The Hierarchy, Again

```
Server
 └── Database          ← top-level container
      └── Schema       ← folder inside the database
           └── Table   ← where data lives
```

Three facts that matter:

| Fact | Meaning |
|:---|:---|
| A server hosts **many** databases | `postgres`, `ecommerce_db`, `analytics_db` can all live on the same server |
| A database hosts **many** schemas | `ecommerce`, `staging`, `raw` can all live in `ecommerce_db` |
| A schema hosts **many** tables | `customers`, `orders`, `products` in `ecommerce` |

**Key insight:** Databases are siblings. `ecommerce_db` is not inside `postgres`.

---

## 🗂️ Why Schemas Exist (Not Just Folders)

Schemas look like folders. But they do more than organize.

### 1. Namespace

Two schemas can have tables with the same name:

```
ecommerce.customers     ← production
staging.customers       ← staging copy
```

Without schemas, you'd have to rename them: `ecommerce_customers`, `staging_customers`. Ugly.

### 2. Access control

You can grant permissions per schema:

```sql
GRANT SELECT ON ALL TABLES IN SCHEMA ecommerce TO analyst_role;
```

Now `analyst_role` can read `ecommerce` tables but not `staging` ones.

### 3. Organization at scale

A real warehouse might have:

```
raw          ← data as ingested
staging      ← cleaned and deduplicated
marts        ← business-ready tables
analytics    ← user-facing views
```

Same database, four schemas, clear separation.

---

## 🔨 Creating a Database

```sql
CREATE DATABASE analytics_db;
```

That's it. One line. Postgres creates the container.

### What Postgres does automatically

When you create a database, Postgres **also creates a default schema** called `public`. Anything you create without a schema prefix goes there.

```sql
-- Goes into the default schema
CREATE TABLE customers (...);

-- Same as
CREATE TABLE public.customers (...);
```

### The "already exists" error

```sql
CREATE DATABASE analytics_db;
-- ERROR: database "analytics_db" already exists
```

Postgres refuses to create a database twice. **It doesn't support `IF NOT EXISTS` for databases.** You handle this one of three ways:

**Option A — Drop first (destructive):**

```sql
DROP DATABASE IF EXISTS analytics_db;
CREATE DATABASE analytics_db;
```

⚠️ Deletes all data. Only for fresh starts.

**Option B — Check first:**

```sql
DO $$
BEGIN
   IF NOT EXISTS (SELECT FROM pg_database WHERE datname = 'analytics_db') THEN
      CREATE DATABASE analytics_db;
   END IF;
END
$$;
```

Ugly, but idempotent.

**Option C — Just skip it if it exists**

Most common in practice. Comment it out after the first run.

---

## 🔨 Creating a Schema

```sql
CREATE SCHEMA staging;
```

Or, idempotent version:

```sql
CREATE SCHEMA IF NOT EXISTS staging;
```

**Postgres supports `IF NOT EXISTS` for schemas.** Always use it.

### Using a schema

Prefix every object with the schema name:

```sql
CREATE TABLE staging.raw_orders (...);
CREATE TABLE staging.raw_customers (...);
```

### Setting the default schema

Instead of prefixing everything:

```sql
SET search_path TO ecommerce;
```

Now `customers` means `ecommerce.customers`.

You can also set this per-session in DBeaver by selecting the schema from the dropdown before running a query.

---

## ⚠️ Common Pitfalls

### 1. `CREATE DATABASE` can't be idempotent

No `IF NOT EXISTS` support. Use one of the three patterns above.

### 2. `CREATE SCHEMA` can be idempotent

```sql
CREATE SCHEMA IF NOT EXISTS my_schema;   -- ✅ always works
```

Always use `IF NOT EXISTS` for schemas.

### 3. Forgetting the schema prefix

```sql
-- ❌ Goes into `public`, not `ecommerce`
CREATE TABLE customers (...);

-- ✅ Goes into `ecommerce`
CREATE TABLE ecommerce.customers (...);
```

If you don't prefix, you'll end up with tables in the wrong schema.

### 4. Case sensitivity

```sql
CREATE DATABASE "MyDB";    -- ✅ creates "MyDB"
CREATE DATABASE MyDB;      -- ⚠️ creates "mydb" (lowercased)
```

Double quotes preserve case. Without them, Postgres lowercases everything. For consistency, **use lowercase names, unquoted**.

---

## 🧠 Rule of Thumb

| Statement | Idempotent version |
|:---|:---|
| `CREATE DATABASE x;` | Wrap in `DO $$ ... $$` or skip on rerun |
| `CREATE SCHEMA x;` | `CREATE SCHEMA IF NOT EXISTS x;` |
| `DROP DATABASE x;` | `DROP DATABASE IF EXISTS x;` |
| `DROP SCHEMA x;` | `DROP SCHEMA IF EXISTS x CASCADE;` |
| `CREATE TABLE x (...);` | `CREATE TABLE IF NOT EXISTS x (...);` |

**Rule:** Every `CREATE` and `DROP` should have an `IF NOT EXISTS` / `IF EXISTS` guard — except `CREATE DATABASE`, which needs a workaround.

---

## ✅ Practice

Run these in DBeaver:

```sql
-- 1. Create a staging schema inside ecommerce_db
CREATE SCHEMA IF NOT EXISTS staging;

-- 2. Create a table in it
CREATE TABLE IF NOT EXISTS staging.raw_orders (
    order_id    INT,
    customer_id INT,
    amount      NUMERIC(10,2),
    loaded_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Verify it exists
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'staging';

-- 4. Clean up (optional — drop the staging schema)
DROP SCHEMA IF EXISTS staging CASCADE;
```

**Expected:**

1. Schema created (or already existed — no error)
2. Table created
3. Query returns `raw_orders`
4. Schema dropped

---

## 🧩 Concepts Introduced

- `CREATE DATABASE` — and why it can't be idempotent
- `CREATE SCHEMA` — and why it can
- `IF NOT EXISTS` / `IF EXISTS`
- `DROP SCHEMA ... CASCADE`
- `SET search_path`
- The `public` default schema
- Case sensitivity with double quotes
- Namespacing and access control

---

## ➡️ Next

**`4_Tables_DataTypes_Constraints.md`** — the anatomy of a `CREATE TABLE` statement. Every data type Postgres supports, every constraint you can attach, and why each one matters.
