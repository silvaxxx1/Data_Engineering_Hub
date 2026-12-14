
# Chapter 8 — Creating Databases & Tables

> **Module 5: ClickHouse Fundamentals** · Chapter 8 of 14
> Part of the [Data Engineering Journey](../../README.md)
> 🎯 **Goal:** Design high-performance tables — the foundation of everything you'll build.

> 📋 **Assumes:** `CREATE TABLE`, `INSERT`, basic DDL from [`2_SQL_Speedrun`](../2_SQL_Speedrun/).
> **Teaches:** the **three pillars** — how engine + `ORDER BY` turn a table into an analytics machine.

---

## 🗺️ Your Game Plan for This Chapter

```mermaid
flowchart LR
    A["1. The big idea:<br/>CREATE TABLE = strategy"] --> B["2. The three<br/>non-negotiable pillars"]
    B --> C["3. Engine choice:<br/>MergeTree rule"]
    C --> D["4. ORDER BY:<br/>the sparse index"]
    D --> E["5. Daily table<br/>commands"]
```

---

## 🔑 The Big Idea

> In ClickHouse, `CREATE TABLE` is an **active declaration of your performance strategy** — not a passive bucket for data.

You already know how to write `CREATE TABLE`. In ClickHouse, you are **also telling the database how you plan to query the data** so it can optimize the heck out of storage.

```mermaid
flowchart LR
    A["Traditional DB<br/>CREATE TABLE = passive bucket"] --> B["ClickHouse<br/>CREATE TABLE = performance contract"]
    B --> C["You declare query patterns"]
    C --> D["Engine optimizes storage"]
    D --> E["⚡ Millisecond queries"]
```

---

## 1️⃣ The Three Non-Negotiable Pillars

Every `CREATE TABLE` in ClickHouse is built on three components — **two of them are ClickHouse-specific**.

```mermaid
flowchart TB
    CT["CREATE TABLE statement"] --> S["1️⃣ SCHEMA<br/>(assumed — you know types)"]
    CT --> E["2️⃣ ENGINE<br/>⭐ ClickHouse-specific"]
    CT --> O["3️⃣ ORDER BY KEY<br/>⭐ ClickHouse-specific"]

    E --> Magic["🎯 Engine + Order Key<br/>= high-performance<br/>analytics machine"]
    O --> Magic
```

| Pillar | What it defines | Why it matters |
|---|---|---|
| *Schema* | *(assumed — you know types)* | Correctness & compression |
| **Engine** | Storage mechanism | Indexing, partitioning, merging |
| **ORDER BY key** | Physical sort order | Sparse index → query speed |

> The **schema** is obviously important — but your choice of **engine** and **order key** is what turns a simple table into a high-performance analytics machine.

---

## 2️⃣ A Complete Production-Ready Example

```sql
CREATE TABLE sales
(
    order_date   DateTime,
    customer_id  UInt32,
    product_id   UInt32,
    amount       Decimal(10, 2),
    status       Enum8('pending' = 1, 'success' = 2, 'failed' = 3)
)
ENGINE = MergeTree()
PARTITION BY toYYYYMM(order_date)
ORDER BY (order_date, customer_id);
```

Breaking it down:

```mermaid
flowchart TB
    Q["CREATE TABLE sales"] --> S["Schema<br/>order_date DateTime<br/>customer_id UInt32<br/>product_id UInt32<br/>amount Decimal(10,2)<br/>status Enum8"]
    Q --> E["ENGINE = MergeTree()"]
    Q --> P["PARTITION BY toYYYYMM(order_date)"]
    Q --> O["ORDER BY (order_date, customer_id)"]
```

---

## 3️⃣ Pillar 2 Deep Dive: Choosing the Engine

### The Golden Rule

```mermaid
flowchart LR
    E{"Engine choice"} --> L["Log engine<br/>Quick tests / trivial data"]
    E --> M["MergeTree family<br/>✅ ANYTHING serious"]
    M --> Good["Indexing<br/>Partitioning<br/>Background merging"]
```

**Why MergeTree for production?**
- ✅ **Indexing** — sparse index for fast data skipping
- ✅ **Partitioning** — split data by time/range for efficient management
- ✅ **Background data merging** — essential for high performance at scale

> 🚫 Sure, you might use a Log engine for a quick test.
> ✅ But for **anything production-grade**, you use a **MergeTree family engine. Period.**

### MergeTree Family Cheat Sheet

| Engine | Use case |
|---|---|
| `MergeTree` | Standard analytics table |
| `ReplacingMergeTree` | Deduplicate on merge |
| `SummingMergeTree` | Pre-aggregate sums |
| `AggregatingMergeTree` | Pre-aggregate complex states |
| `CollapsingMergeTree` | Track updates/deletes |

---

## 4️⃣ Pillar 3 Deep Dive: The `ORDER BY` Key

### The Crucial Point

> Your **most common query patterns must drive your table's physical design.**

Think about your `WHERE` clauses:
- Always filtering by a **date range**? → `order_date` goes first
- Always filtering by a **specific customer**? → `customer_id` goes next

### How the Sparse Index Works

```mermaid
flowchart TB
    OB["ORDER BY (order_date, customer_id)"] --> SI["Creates a SPARSE INDEX<br/>(hyper-efficient table of contents)"]
    SI --> Read["Instead of reading terabytes,<br/>ClickHouse looks at the table of contents"]
    Read --> Jump["Jumps directly to relevant<br/>data blocks (granules)"]
    Jump --> Skip["Skips huge irrelevant blocks"]
    Skip --> Fast["⚡ Scans billions of rows<br/>in milliseconds"]
```

**Analogy:** A sparse index is like a **table of contents** — it doesn't list every page, just the start of each chapter. ClickHouse uses it to **skip entire chapters** of irrelevant data.

---

## 5️⃣ Daily Table Commands

### 1. Clone a table

```sql
CREATE TABLE sales_backup AS sales;
```

> Copies **schema + engine + order key + all data** in one command. Perfect for backups or staging experiments.

### 2. Auto-create from a file (CSV)

```sql
-- Point at a CSV → ClickHouse infers schema + creates table + loads data
```

> Makes ad-hoc analysis and getting data in **remarkably efficient**.

### 3. The Big Three

```mermaid
flowchart LR
    subgraph Daily["Daily Commands"]
        D["DESCRIBE table<br/>👀 Peek at structure"]
        T["TRUNCATE table<br/>🧹 Wipe data, keep table"]
        Dr["DROP TABLE table<br/>💥 Nuke table + data forever"]
    end
```

```sql
DESCRIBE sales;        -- structure
TRUNCATE TABLE sales;  -- wipe rows, keep table
DROP TABLE sales;      -- delete table entirely
```

---

## 💡 Pro Tips

```mermaid
flowchart TB
    Tips["Pro Tips for Table Design"] --> T1["1. Always use MergeTree<br/>for production"]
    Tips --> T2["2. Put most-filtered columns<br/>first in ORDER BY"]
    Tips --> T3["3. Partition by time<br/>(toYYYYMM) for large tables"]
    Tips --> T4["4. Use IF NOT EXISTS<br/>for idempotent scripts"]
    Tips --> T5["5. Clone with CREATE TABLE AS<br/>for quick backups"]
```

---

## ⚠️ Common Mistakes to Avoid

| ❌ Mistake | ✅ Fix |
|---|---|
| Using a Log engine in production | Use `MergeTree` family |
| Ignoring WHERE patterns in `ORDER BY` | Put most-filtered columns first |
| No partitioning on huge tables | `PARTITION BY toYYYYMM(date)` |
| `Nullable` everywhere | Use sensible defaults |
| `Float64` for money | `Decimal` |

---

## 🧠 Key Takeaways

1. **`CREATE TABLE` = performance contract.** You're telling ClickHouse how you'll query.
2. **Three pillars:** *Schema* (assumed) + **Engine** + **ORDER BY key**.
3. **MergeTree family** is non-negotiable for production.
4. **ORDER BY key** drives the sparse index → the secret to skipping data.
5. **Your most common `WHERE` patterns** must shape your physical design.
6. Master `DESCRIBE`, `TRUNCATE`, `DROP` — you'll use them daily.
7. **`CREATE TABLE ... AS`** = instant clone (schema + engine + data).

---

## 📝 Review Questions

1. What are the **three non-negotiable pillars** of a ClickHouse `CREATE TABLE` — and which two are ClickHouse-specific?
2. Why is **MergeTree** the right engine for production tables?
3. How does the `ORDER BY` key connect to the **sparse index**?
4. What should drive your choice of `ORDER BY` columns?
5. What does `CREATE TABLE ... AS` do, and when would you use it?
6. Name the **three "daily use" table commands** and what each does.
7. What is the trade-off of putting a low-cardinality column first in `ORDER BY`?

---

## 🔧 Try It: `sql/04_create_tables.sql`

> The runnable companion script — design the `sales` table with all three pillars, load sample data, and practice the daily commands.

```bash
clickhouse-client --multiquery < sql/04_create_tables.sql
```

---

## 🔮 What's Next

> In **Chapter 9**, we dive into **column storage fundamentals** — what physically happens on your disk when you insert data.

```mermaid
flowchart LR
    C8["Chapter 8<br/>Creating DBs & Tables ✅"] --> C9["Chapter 9<br/>Column Storage Fundamentals<br/>🔜 Next"]
```

---

[← Back to Module README](../README.md) · [Next → Chapter 9: Column Storage Fundamentals](./09-column-storage-fundamentals.md)
