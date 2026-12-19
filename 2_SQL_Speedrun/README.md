# Module 2: SQL Speedrun

> **Breadth over depth.** This module covers the full SQL surface a Data
> Engineer needs — from databases to window functions — in one pass.
> Deep dives live in `6_SQL_Deep_Dive/` (later).

---

## 🎯 What This Module Is

A structured, progressive walkthrough of SQL — written for someone who
already knows how to program (Python) but has never touched a database.

Every lesson is:
- **Self-contained** — you can read it standalone
- **Progressive** — each builds on the last
- **Practical** — every concept has runnable SQL
- **Reference-ready** — you can come back and skim later

This is **not** a course. It's my personal learning journal — and I'm
writing it the way I wish SQL had been taught to me.

---

## 🧰 Setup

You need two things:

| Tool | Purpose | Link |
|:---|:---|:---|
| **PostgreSQL** | The database server | https://www.postgresql.org/download/ |
| **DBeaver** | GUI client to write and run queries | https://dbeaver.io/download/ |

Setup instructions are in `phase1_foundations/01_Databases_and_Setup.md`.

**Note:** PostgreSQL must be running before DBeaver can connect. On
Ubuntu: `sudo pg_ctlcluster 16 main start`. Check the version first with
`ls /etc/postgresql/` and adjust the command if needed.

---

## 📚 The Lessons

Read in order. Each `.md` maps to a matching `.sql` file in `sql/` (when
it has one). Lessons 1–14 form **Phase 1: Foundations**. Lessons 15–21
form **Phase 2: Query Power**. Lessons 22–25 form **Phase 3: Encapsulation**.

**Current state:** Phase 1 complete ✅ · Phase 2 complete ✅ · Phase 3 ready to start.

### Phase 1 — Foundations ✅ (complete)

| # | Lesson | SQL file | Status |
|:--|:---|:---|:---|
| 1 | `phase1_foundations/01_Databases_and_Setup.md` | `01_create_table.sql` | ✅ |
| 2 | `phase1_foundations/02_CRUD_Operations.md` | `02_crud_basics.sql` | ✅ |
| 3 | `phase1_foundations/03_Create_Database_and_Schema.md` | *(inline only)* | ✅ |
| 4 | `phase1_foundations/04_Tables_DataTypes_Constraints.md` | `03_ddl_demo.sql` | ✅ |
| 5 | `phase1_foundations/05_Data_Modeling_ERD.md` | *(inline only)* | ✅ |
| 6 | `phase1_foundations/06_Insert_and_Serial.md` | `04_insert_demo.sql` | ✅ |
| 7 | `phase1_foundations/07_SQL_Command_Categories.md` | *(inline only)* | ✅ |
| 8 | `phase1_foundations/08_Transactions_and_ACID.md` | `05_transactions.sql` | ✅ |
| 9 | `phase1_foundations/09_Select_Where_Operators.md` | `06_select_where.sql` | ✅ |
| 10 | `phase1_foundations/10_Order_By_Limit_Fetch.md` | `07_order_limit.sql` | ✅ |
| 11 | `phase1_foundations/11_Aggregations_GroupBy_Having.md` | `08_aggregations.sql` | ✅ |
| 12 | `phase1_foundations/12_Null_Handling.md` | `09_null_case.sql` | ✅ |
| 13 | `phase1_foundations/13_Case_Conditional_Logic.md` | *(same file as 12)* | ✅ |
| 14 | `phase1_foundations/14_Phase1_Exercises.md` | `10_phase1_setup.sql` + `11_phase1_exercises.sql` | ✅ |

### Phase 2 — Query Power ✅ (complete)

| # | Lesson | SQL file | Status |
|:--|:---|:---|:---|
| 15 | `phase2_query_power/15_Functions.md` | `12_functions.sql` | ✅ |
| 16 | `phase2_query_power/16_Subqueries.md` | `13_subqueries.sql` | ✅ |
| 17 | `phase2_query_power/17_Joins.md` | `14_joins.sql` | ✅ |
| 18 | `phase2_query_power/18_Set_Operators.md` | `15_set_operators.sql` | ✅ |
| 19 | `phase2_query_power/19_CTEs.md` | `16_ctes.sql` | ✅ |
| 20 | `phase2_query_power/20_Window_Functions.md` | `17_window_functions.sql` | ✅ |
| 21 | `phase2_query_power/21_Phase2_Exercises.md` | `18_phase2_exercises.sql` | ✅ |

### Phase 3 — Encapsulation 📝 (planned)

| # | Lesson | SQL file | Status |
|:--|:---|:---|:---|
| 22 | `phase3_encapsulation/22_Views_and_Materialized_Views.md` | `19_views.sql` | 📝 planned |
| 23 | `phase3_encapsulation/23_Functions_and_Procedures.md` | `20_functions_procedures.sql` | 📝 planned |
| 24 | `phase3_encapsulation/24_Exception_Handling.md` | *(same file as 23)* | 📝 planned |
| 25 | `phase3_encapsulation/25_Exercises.md` | `99_exercises.sql` | 📝 planned |

---

## 🗂️ How This Module Is Organized

**On-disk structure** (21 `.md` files across 3 phase folders + 18 `.sql` files):

```
2_SQL_Speedrun/
├── README.md                          ← you are here
│
├── phase1_foundations/                ← 01–14
│   ├── 01_Databases_and_Setup.md
│   ├── 02_CRUD_Operations.md
│   ├── 03_Create_Database_and_Schema.md
│   ├── 04_Tables_DataTypes_Constraints.md
│   ├── 05_Data_Modeling_ERD.md
│   ├── 06_Insert_and_Serial.md
│   ├── 07_SQL_Command_Categories.md
│   ├── 08_Transactions_and_ACID.md
│   ├── 09_Select_Where_Operators.md
│   ├── 10_Order_By_Limit_Fetch.md
│   ├── 11_Aggregations_GroupBy_Having.md
│   ├── 12_Null_Handling.md
│   ├── 13_Case_Conditional_Logic.md
│   └── 14_Phase1_Exercises.md
│
├── phase2_query_power/                ← 15–21
│   ├── 15_Functions.md
│   ├── 16_Subqueries.md
│   ├── 17_Joins.md
│   ├── 18_Set_Operators.md
│   ├── 19_CTEs.md
│   ├── 20_Window_Functions.md
│   └── 21_Phase2_Exercises.md
│
├── phase3_encapsulation/              ← 22–25 (planned)
│   └── (empty — ready for Phase 3)
│
└── sql/                               ← flat folder, one file per lesson
    ├── 01_create_table.sql            ← e-commerce DB (setup)
    ├── 02_crud_basics.sql
    ├── 03_ddl_demo.sql
    ├── 04_insert_demo.sql
    ├── 05_transactions.sql
    ├── 06_select_where.sql
    ├── 07_order_limit.sql
    ├── 08_aggregations.sql
    ├── 09_null_case.sql
    ├── 10_phase1_setup.sql            ← bookstore DB (practice)
    ├── 11_phase1_exercises.sql
    ├── 12_functions.sql               ← Phase 2
    ├── 13_subqueries.sql
    ├── 14_joins.sql
    ├── 15_set_operators.sql
    ├── 16_ctes.sql
    ├── 17_window_functions.sql
    └── 18_phase2_exercises.sql
```

**Two tracks:**

| Track | Purpose | Style |
|:---|:---|:---|
| **`.md` (phase folders)** | Teach the concept | Long, progressive, one idea at a time |
| **`sql/` (flat)** | Run the concept | Compact, all-in-one, top-to-bottom runnable |

Every `.md` points to its matching `.sql` (when it has one). Every `.sql`
assumes the relevant database exists:

- **`ecommerce_db`** — created by `01_create_table.sql`; used by Lessons 1–13
- **`bookstore_db`** — created by `10_phase1_setup.sql`; used by the Phase 1 exercises and Phase 2 onward

---

## 🗃️ The Datasets

This module uses **two** databases:

### 1 — `ecommerce_db` (small, for learning)

| Table | What It Stores |
|:---|:---|
| `customers` | 6 customers |
| `products` | 4 products |
| `orders` | 6 orders linking customers ↔ products |
| `categories` | 2 categories |

Created by `01_create_table.sql`. Used by Lessons 1–13.

### 2 — `bookstore_db` (larger, for practice)

| Table | What It Stores |
|:---|:---|
| `authors` | 15 authors |
| `books` | 25 books |
| `customers` | 20 customers |
| `orders` | 40 orders |
| `order_items` | ~80 order line items |
| `reviews` | 40 reviews |

Created by `10_phase1_setup.sql`. Used by Phase 1 exercises and Phase 2 onward.

**Why two datasets?**
- `ecommerce_db` is small enough to eyeball every row while learning
- `bookstore_db` has enough rows to make aggregations, grouping, and
  joins meaningful

---

## 🧠 The Learning Method

This module follows one rule:

> **Read a lesson. Run its SQL. Confirm it worked. Move on.**

No skipping. No "I'll come back to that." Each lesson assumes the one
before it is understood and practiced.

Every lesson has the same structure:

1. **🎯 What Is It?** — plain-English definition
2. **📖 Core Concept** — broken into digestible pieces
3. **🔍 Example** — small, focused illustration
4. **⚠️ Pitfalls** — the mistakes beginners make
5. **🧠 Rule of Thumb** — one-line takeaway
6. **🧪 Run the Demo** — points to the matching SQL file
7. **🧩 Concepts Introduced** — what you just learned
8. **➡️ Next** — what comes next

This structure keeps every lesson predictable and skimmable.

---

## ⚠️ What's NOT Here (By Design)

This module is a **speedrun**. It covers breadth, not depth. The
following are intentionally deferred to `6_SQL_Deep_Dive/`:

- Query optimization and `EXPLAIN` plans
- Indexing internals and performance tuning
- `MERGE` / `UPSERT` and idempotent load patterns
- Incremental loads and CDC (change data capture)
- Table partitioning
- Advanced patterns (gaps-and-islands, sessionization, SCD in SQL)
- Data quality checks in SQL

If you find yourself needing one of those mid-module, that's fine —
finish the speedrun first, then dive deep.

---

## 🔗 Related Modules

| Module | Relation |
|:---|:---|
| `1_Fundamentals/` | Prerequisite — broad DE concepts |
| `3_Spark_on_Databrick/` | Next — distributed computing with PySpark |
| `4_dbt/` | Follow-up — transformations on top of SQL |
| `6_SQL_Deep_Dive/` | Follow-up — optimization, indexing, patterns |

---

## 🗺️ Roadmap

| Phase | Lessons | Status |
|:---|:---|:---|
| Phase 1 — Foundations | 1–14 | ✅ Complete |
| Phase 2 — Query Power | 15–21 | ✅ Complete |
| Phase 3 — Encapsulation | 22–25 | 📝 Planned |

Next up: **Lesson 22 — Views and Materialized Views** (`phase3_encapsulation/22_Views_and_Materialized_Views.md` + `sql/19_views.sql`).
