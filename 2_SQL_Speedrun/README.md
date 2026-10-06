# Module 2: SQL Speedrun

> **Breadth over depth.** This module covers the full SQL surface a Data
> Engineer needs — from databases to window functions — in one pass.
> Deep dives live in `SQL_Deep_Dive/`-->(later).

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

Setup instructions are in `1_Databases_and_Setup.md`.

**Note:** PostgreSQL must be running before DBeaver can connect. On
Ubuntu: `sudo pg_ctlcluster 16 main start`. Check the version first with
`ls /etc/postgresql/` and adjust the command if needed.

---

## 📚 The Lessons

Read in order. Each `.md` maps to a matching `.sql` file in `sql/` (when
it has one). Lessons 1–14 form **Phase 1: Foundations**. Lessons 15–24
form **Phase 2: Query Power** and **Phase 3: Encapsulation**.

### Phase 1 — Foundations ✅

| # | Lesson | SQL file | Status |
|:--|:---|:---|:---|
| 1 | `1_Databases_and_Setup.md` | `01_create_table.sql` | ✅ |
| 2 | `2_CRUD_Operations.md` | `02_crud_basics.sql` | ✅ |
| 3 | `3_Create_Database_and_Schema.md` | *(inline only)* | ✅ |
| 4 | `4_Tables_DataTypes_Constraints.md` | `03_ddl_demo.sql` | ✅ |
| 5 | `5_Data_Modeling_ERD.md` | *(inline only)* | ✅ |
| 6 | `6_Insert_and_Serial.md` | `04_insert_demo.sql` | ✅ |
| 7 | `7_SQL_Command_Categories.md` | *(inline only)* | ✅ |
| 8 | `8_Transactions_and_ACID.md` | `05_transactions.sql` | ✅ |
| 9 | `9_Select_Where_Operators.md` | `06_select_where.sql` | ✅ |
| 10 | `10_Order_By_Limit_Fetch.md` | `07_order_limit.sql` | ✅ |
| 11 | `11_Aggregations_GroupBy_Having.md` | `08_aggregations.sql` | ✅ |
| 12 | `12_Null_Handling.md` | `09_null_case.sql` | ✅ |
| 13 | `13_Case_Conditional_Logic.md` | *(same file)* | ✅ |
| 14 | `14_Phase1_Exercises.md` | `10_phase1_setup.sql` + `11_phase1_exercises.sql` | ✅ |

### Phase 2 — Query Power ⏳

| # | Lesson | SQL file | Status |
|:--|:---|:---|:---|
| 15 | Functions (string / numeric / date) | `12_functions.sql` | ⏳ |
| 16 | Subqueries | `13_subqueries.sql` | ⏳ |
| 17 | Joins | `14_joins.sql` | ⏳ |
| 18 | Set Operators | `15_set_operators.sql` | ⏳ |
| 19 | CTEs | `16_ctes.sql` | ⏳ |
| 20 | Window Functions | `17_window_functions.sql` | ⏳ |

### Phase 3 — Encapsulation ⏳

| # | Lesson | SQL file | Status |
|:--|:---|:---|:---|
| 21 | Views and Materialized Views | `18_views.sql` | ⏳ |
| 22 | Functions and Procedures | `19_functions_procedures.sql` | ⏳ |
| 23 | Exception Handling | *(same file)* | ⏳ |
| 24 | Exercises | `99_exercises.sql` | ⏳ |

---

## 🗂️ How This Module Is Organized

```
2_SQL_Speedrun/
├── README.md                          ← you are here
├── 1_Databases_and_Setup.md           ← Phase 1
├── 2_CRUD_Operations.md
├── ...
├── 14_Phase1_Exercises.md
├── 15_Functions.md                    ← Phase 2
├── ...
├── 20_Window_Functions.md
├── 21_Views_and_Materialized_Views.md ← Phase 3
├── ...
├── 24_Exercises.md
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
    ├── 12_functions.sql               ← Phase 2 onward
    ├── 13_subqueries.sql
    ├── 14_joins.sql
    ├── 15_set_operators.sql
    ├── 16_ctes.sql
    ├── 17_window_functions.sql
    ├── 18_views.sql
    ├── 19_functions_procedures.sql
    └── 99_exercises.sql
```

**Two tracks:**

| Track | Purpose | Style |
|:---|:---|:---|
| **`.md` (root)** | Teach the concept | Long, progressive, one idea at a time |
| **`sql/` (flat)** | Run the concept | Compact, all-in-one, top-to-bottom runnable |

Every `.md` points to its matching `.sql` (when it has one). Every `.sql`
assumes the relevant database exists:

- **`ecommerce_db`** — created by `01_create_table.sql`; used by Lessons 1–13
- **`bookstore_db`** — created by `10_phase1_setup.sql`; used by the Phase 1 exercises (and Phase 2)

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

Created by `10_phase1_setup.sql`. Used by Phase 1 exercises and Phase 2.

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
following are intentionally deferred to `SQL_Deep_Dive/`:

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

*This README is the map. The lessons are the territory. Start at 1 and go.*
```

---

## 🧠 What Changed

| Section | Before | After |
|:---|:---|:---|
| **Lesson list** | Flat 24-row table | Split into 3 phases with SQL file column |
| **File tree** | Example names, not real | Matches actual disk state |
| **Datasets** | One (e-commerce) | Two (e-commerce + bookstore) |
| **Lesson structure** | 8-point, but "Practice" | Changed "Practice" → "Run the Demo" |
| **PostgreSQL note** | Basic | Added port/cluster hint |
| **Related modules** | Missing | Added |
| **Closing line** | None | Added |

---

## ✅ Your Turn

Save this over `2_SQL_Speedrun/README.md`.

Then verify the whole directory is consistent:

```bash
cd ~/SILVA.AI/Data_Eng/2_SQL_Speedrun
tree
```

You should see all 14 lessons at the root + 11 SQL files. If everything matches, you're set.

---

Say **"next"** when you're ready to run the Phase 1 setup and exercises. Or if you'd rather move to Phase 2 directly (Lesson 15 — Functions), tell me and we'll go.# Module 2: SQL Speedrun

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

Setup instructions are in `1_Databases_and_Setup.md`.

**Note:** PostgreSQL must be running before DBeaver can connect. On
Ubuntu: `sudo pg_ctlcluster 16 main start`. Check the version first with
`ls /etc/postgresql/` and adjust the command if needed.

---

## 📚 The Lessons

Read in order. Each `.md` maps to a matching `.sql` file in `sql/` (when
it has one). Lessons 1–14 form **Phase 1: Foundations**. Lessons 15–24
form **Phase 2: Query Power** and **Phase 3: Encapsulation**.

### Phase 1 — Foundations ✅

| # | Lesson | SQL file | Status |
|:--|:---|:---|:---|
| 1 | `1_Databases_and_Setup.md` | `01_create_table.sql` | ✅ |
| 2 | `2_CRUD_Operations.md` | `02_crud_basics.sql` | ✅ |
| 3 | `3_Create_Database_and_Schema.md` | *(inline only)* | ✅ |
| 4 | `4_Tables_DataTypes_Constraints.md` | `03_ddl_demo.sql` | ✅ |
| 5 | `5_Data_Modeling_ERD.md` | *(inline only)* | ✅ |
| 6 | `6_Insert_and_Serial.md` | `04_insert_demo.sql` | ✅ |
| 7 | `7_SQL_Command_Categories.md` | *(inline only)* | ✅ |
| 8 | `8_Transactions_and_ACID.md` | `05_transactions.sql` | ✅ |
| 9 | `9_Select_Where_Operators.md` | `06_select_where.sql` | ✅ |
| 10 | `10_Order_By_Limit_Fetch.md` | `07_order_limit.sql` | ✅ |
| 11 | `11_Aggregations_GroupBy_Having.md` | `08_aggregations.sql` | ✅ |
| 12 | `12_Null_Handling.md` | `09_null_case.sql` | ✅ |
| 13 | `13_Case_Conditional_Logic.md` | *(same file)* | ✅ |
| 14 | `14_Phase1_Exercises.md` | `10_phase1_setup.sql` + `11_phase1_exercises.sql` | ✅ |

### Phase 2 — Query Power ⏳

| # | Lesson | SQL file | Status |
|:--|:---|:---|:---|
| 15 | Functions (string / numeric / date) | `12_functions.sql` | ⏳ |
| 16 | Subqueries | `13_subqueries.sql` | ⏳ |
| 17 | Joins | `14_joins.sql` | ⏳ |
| 18 | Set Operators | `15_set_operators.sql` | ⏳ |
| 19 | CTEs | `16_ctes.sql` | ⏳ |
| 20 | Window Functions | `17_window_functions.sql` | ⏳ |

### Phase 3 — Encapsulation ⏳

| # | Lesson | SQL file | Status |
|:--|:---|:---|:---|
| 21 | Views and Materialized Views | `18_views.sql` | ⏳ |
| 22 | Functions and Procedures | `19_functions_procedures.sql` | ⏳ |
| 23 | Exception Handling | *(same file)* | ⏳ |
| 24 | Exercises | `99_exercises.sql` | ⏳ |

---

## 🗂️ How This Module Is Organized

```
2_SQL_Speedrun/
├── README.md                          ← you are here
├── 1_Databases_and_Setup.md           ← Phase 1
├── 2_CRUD_Operations.md
├── ...
├── 14_Phase1_Exercises.md
├── 15_Functions.md                    ← Phase 2
├── ...
├── 20_Window_Functions.md
├── 21_Views_and_Materialized_Views.md ← Phase 3
├── ...
├── 24_Exercises.md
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
    ├── 12_functions.sql               ← Phase 2 onward
    ├── 13_subqueries.sql
    ├── 14_joins.sql
    ├── 15_set_operators.sql
    ├── 16_ctes.sql
    ├── 17_window_functions.sql
    ├── 18_views.sql
    ├── 19_functions_procedures.sql
    └── 99_exercises.sql
```

**Two tracks:**

| Track | Purpose | Style |
|:---|:---|:---|
| **`.md` (root)** | Teach the concept | Long, progressive, one idea at a time |
| **`sql/` (flat)** | Run the concept | Compact, all-in-one, top-to-bottom runnable |

Every `.md` points to its matching `.sql` (when it has one). Every `.sql`
assumes the relevant database exists:

- **`ecommerce_db`** — created by `01_create_table.sql`; used by Lessons 1–13
- **`bookstore_db`** — created by `10_phase1_setup.sql`; used by the Phase 1 exercises (and Phase 2)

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

Created by `10_phase1_setup.sql`. Used by Phase 1 exercises and Phase 2.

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


