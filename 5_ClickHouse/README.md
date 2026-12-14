# 🏠 ClickHouse Mastery — Module 5

> **Part of the [Data Engineering Journey](../README.md)**
> Module 1 of the ClickHouse Mastery Bundle (340 chapters total)
> A complete, visual, hands-on study guide for **ultra-fast OLAP analytics**.

> 🎉 **Status: COMPLETE** — all 14 lessons + 8 runnable SQL scripts

---

## 📖 About This Module

This module covers **ClickHouse Fundamentals** — the 14 chapters that build the bedrock for everything else in the ClickHouse Mastery program.

Every lesson is:

- ✅ **Self-contained** — one `.md` file per chapter in [`lessons/`](./lessons/)
- ✅ **Visual** — enhanced with Mermaid diagrams (108 across the module)
- ✅ **Practical** — CLI commands, SQL snippets, cheat sheets, common-mistake tables
- ✅ **Review-ready** — key takeaways + review questions at the end of every chapter
- ✅ **Hands-on** — 8 runnable SQL scripts in [`sql/`](./sql/) + sample dataset in [`data/`](./data/)

> 🎯 **Module goal:** Go beyond theory — understand *why* ClickHouse is fast, *how* to install and operate it, and *how* to design tables and queries for production-grade performance.

---

## 📋 Prerequisites

Before starting this module, you should be comfortable with:

- ✅ **Basic SQL** — `SELECT`, `WHERE`, `GROUP BY`, `ORDER BY`, `LIMIT`
- ✅ **DDL basics** — `CREATE TABLE`, `INSERT INTO`
- ✅ **Aggregates** — `SUM`, `COUNT`, `AVG`, `MIN`, `MAX`
- ✅ **`EXPLAIN` basics** — reading a query plan

**New to SQL?** Start with [`2_SQL_Speedrun`](../2_SQL_Speedrun/) first — 14 lessons covering everything above.

**Not required (taught here or in Ch 5):**
- ❌ ClickHouse-specific syntax
- ❌ Docker / Linux CLI
- ❌ Distributed systems
- ❌ Columnar internals

> ⚠️ **Anti-redundancy principle:** This module **assumes SQL basics** from `2_SQL_Speedrun` and focuses purely on the **ClickHouse-specific angle**. Ch 1–4 are concept-only (zero SQL assumed); from Ch 7 onward the lessons explicitly declare what's assumed vs taught.

---

## 🗺️ Module Structure

```mermaid
flowchart TB
    M["5_ClickHouse/"] --> R["README.md<br/>📖 Module index (you are here)"]
    M --> L["lessons/<br/>📚 14 chapter .md files"]
    M --> S["sql/<br/>🔧 8 runnable SQL scripts"]
    M --> D["data/<br/>📄 sample dataset"]
```

---

## 📚 Chapters — ClickHouse Fundamentals

| # | Chapter | Lesson | SQL | Key Concepts |
|---|---|---|---|---|
| 01 | Introduction to ClickHouse | [`lessons/01-introduction-to-clickhouse.md`](./lessons/01-introduction-to-clickhouse.md) | — | OLAP, Yandex origin, 4 pillars, use cases |
| 02 | OLTP vs OLAP Systems | [`lessons/02-oltp-vs-olap.md`](./lessons/02-oltp-vs-olap.md) | — | Row vs column, disk I/O, dual-DB architecture |
| 03 | Columnar Databases Explained | [`lessons/03-columnar-databases-explained.md`](./lessons/03-columnar-databases-explained.md) | — | Column files, RLE compression, trade-offs |
| 04 | ClickHouse Architecture Overview | [`lessons/04-clickhouse-architecture-overview.md`](./lessons/04-clickhouse-architecture-overview.md) | — | Query processor, storage engines, sharding, replication |
| 05 | Installing ClickHouse | [`lessons/05-installing-clickhouse.md`](./lessons/05-installing-clickhouse.md) | [`sql/01_setup.sql`](./sql/01_setup.sql) | Docker, native Linux, Homebrew, ports |
| 06 | Server & Client Tools | [`lessons/06-server-and-client-tools.md`](./lessons/06-server-and-client-tools.md) | [`sql/02_client_tools.sql`](./sql/02_client_tools.sql) | Interactive vs batch, Web UI, CLI survival kit |
| 07 | ClickHouse Data Types | [`lessons/07-clickhouse-data-types.md`](./lessons/07-clickhouse-data-types.md) | [`sql/03_data_types.sql`](./sql/03_data_types.sql) | Int sizing, Decimal, Array, Map, Enum, Nullable trap |
| 08 | Creating Databases & Tables | [`lessons/08-creating-databases-and-tables.md`](./lessons/08-creating-databases-and-tables.md) | [`sql/04_create_tables.sql`](./sql/04_create_tables.sql) | Three pillars, MergeTree, ORDER BY, sparse index |
| 09 | Column Storage Fundamentals | [`lessons/09-column-storage-fundamentals.md`](./lessons/09-column-storage-fundamentals.md) | — | Granules, .bin/.mrk files, immutable parts, merging |
| 10 | Basic SQL Queries | [`lessons/10-basic-sql-queries.md`](./lessons/10-basic-sql-queries.md) | [`sql/05_basic_queries.sql`](./sql/05_basic_queries.sql) | Projection, alias reuse, LIMIT vs SAMPLE, FORMAT |
| 11 | Filtering & Sorting Data | [`lessons/11-filtering-and-sorting-data.md`](./lessons/11-filtering-and-sorting-data.md) | [`sql/06_filter_sort.sql`](./sql/06_filter_sort.sql) | Data skipping, PREWHERE, multiSearchAny, top-N |
| 12 | Aggregation Basics | [`lessons/12-aggregation-basics.md`](./lessons/12-aggregation-basics.md) | [`sql/07_aggregations.sql`](./sql/07_aggregations.sql) | count(), uniq(), argMax(), -If suffix, memory limits |
| 13 | Query Execution Basics | [`lessons/13-query-execution-basics.md`](./lessons/13-query-execution-basics.md) | [`sql/08_explain.sql`](./sql/08_explain.sql) | 4-stage journey, vectorization, parallelism, EXPLAIN |
| 14 | Compression Fundamentals | [`lessons/14-compression-fundamentals.md`](./lessons/14-compression-fundamentals.md) | — | Compression for speed, disk I/O trade-off, codecs |

**Legend:** ✅ = complete · 🔧 = runnable SQL script · — = conceptual chapter (no SQL)

---

## 🧭 Learning Path

```mermaid
flowchart LR
    subgraph P1["Phase 1: Concepts (Ch 1–4)"]
        C1["What & Why"]
    end
    subgraph P2["Phase 2: Setup (Ch 5–6)"]
        C2["Install & Tools"]
    end
    subgraph P3["Phase 3: Types & Tables (Ch 7–9)"]
        C3["Design & Storage"]
    end
    subgraph P4["Phase 4: Querying (Ch 10–14)"]
        C4["SQL, Filters, Aggs,<br/>Execution, Compression"]
    end

    P1 --> P2 --> P3 --> P4
```

---

## 🎯 How to Use This Module

1. **Read the lesson** — start with the goal and big idea.
2. **Trace the diagrams** — Mermaid renders natively on GitHub/GitLab/VS Code.
3. **Run the SQL** — execute the matching script in [`sql/`](./sql/) against your local instance.
4. **Review key takeaways** — the condensed summary at the end of each lesson.
5. **Answer review questions** — test yourself before moving on.

> 💡 **Tip:** For best rendering, open in **VS Code** with the *Markdown Preview Mermaid Support* extension, or push to **GitHub** (Mermaid renders natively).

---

## 🛠️ Quick Start

**Requirements:**
- **Docker** (recommended) — or native Linux / macOS with Homebrew
- A terminal
- Basic SQL knowledge (see [Prerequisites](#-prerequisites) above)

```bash
# 1. Start ClickHouse (Chapter 5)
docker run -d --name clickhouse-server \
  -p 8123:8123 -p 9000:9000 \
  clickhouse/clickhouse-server

# 2. Connect
clickhouse-client

# 3. Verify + explore (sql/01_setup.sql)
clickhouse-client --multiquery < sql/01_setup.sql

# 4. Run any companion script
clickhouse-client --multiquery < sql/04_create_tables.sql
```

---

## 🧠 Core Mental Models

Recurring themes across all 14 chapters — internalize these and everything clicks:

```mermaid
mindmap
  root((ClickHouse<br/>Mental Models))
    Columnar Storage
      Read only what you need
      Better compression
      Skip up to 99% of data
    Immutable Parts
      Write once, never change
      Background merging
      Fast inserts
    Sparse Index
      Table of contents
      Granules (8192 rows)
      In-memory index
    Vectorization
      Process chunks, not rows
      SIMD CPU instructions
      Slash overhead
    Parallelism
      Every CPU core
      MPP architecture
      More cores = more speed
    Disk I/O is the Enemy
      Minimize reads
      Compress to speed up
      Skip irrelevant data
    Query Strategy
      Filter on ORDER BY key
      Be specific in SELECT
      PREWHERE for selective filters
```

---

## 📊 Module Progress

```mermaid
flowchart LR
    A["Module 5<br/>ClickHouse Fundamentals"] --> P["14 lessons"]
    P --> D["14 / 14 ✅"]
    D --> S["8 / 8 SQL scripts ✅"]
    S --> N["🎉 COMPLETE"]
```

| Metric | Count |
|---|---|
| Lessons planned | 14 |
| **Lessons completed** | **14 ✅** |
| **SQL scripts completed** | **8 ✅** |
| Sample datasets | 1 (`data/sales_sample.csv`) |
| Mermaid diagrams | 108 |
| Total ClickHouse course chapters | 340 |
| **Module progress** | **14 / 340 (4.1%)** |
| **Module status** | **✅ COMPLETE** |

---

## 📁 Repository Layout

```
5_ClickHouse/
│
├── README.md                              ← module index (you are here)
│
├── lessons/                               ← 14 chapter study notes
│   ├── 01-introduction-to-clickhouse.md
│   ├── 02-oltp-vs-olap.md
│   ├── 03-columnar-databases-explained.md
│   ├── 04-clickhouse-architecture-overview.md
│   ├── 05-installing-clickhouse.md
│   ├── 06-server-and-client-tools.md
│   ├── 07-clickhouse-data-types.md
│   ├── 08-creating-databases-and-tables.md
│   ├── 09-column-storage-fundamentals.md
│   ├── 10-basic-sql-queries.md
│   ├── 11-filtering-and-sorting-data.md
│   ├── 12-aggregation-basics.md
│   ├── 13-query-execution-basics.md
│   └── 14-compression-fundamentals.md
│
├── sql/                                   ← 8 runnable SQL scripts
│   ├── 01_setup.sql
│   ├── 02_client_tools.sql
│   ├── 03_data_types.sql
│   ├── 04_create_tables.sql
│   ├── 05_basic_queries.sql
│   ├── 06_filter_sort.sql
│   ├── 07_aggregations.sql
│   └── 08_explain.sql
│
└── data/                                  ← sample dataset
    └── sales_sample.csv
```

---

## 🗂️ SQL Scripts Index

| Script | Companion to | What you'll practice |
|---|---|---|
| [`01_setup.sql`](./sql/01_setup.sql) | Ch 5 | Verify install, explore `system.*`, create the module DB |
| [`02_client_tools.sql`](./sql/02_client_tools.sql) | Ch 6 | System tables, interactive patterns, `FORMAT Vertical` |
| [`03_data_types.sql`](./sql/03_data_types.sql) | Ch 7 | Int sizing, Decimal, Array, Map, Enum, Nullable trap |
| [`04_create_tables.sql`](./sql/04_create_tables.sql) | Ch 8 | 3 pillars, `CREATE TABLE ... AS`, DESCRIBE/TRUNCATE/DROP |
| [`05_basic_queries.sql`](./sql/05_basic_queries.sql) | Ch 10 | Projection, alias reuse, `LIMIT` vs `SAMPLE`, `FORMAT` |
| [`06_filter_sort.sql`](./sql/06_filter_sort.sql) | Ch 11 | `multiSearchAny`, `PREWHERE` I/O comparison, top-N |
| [`07_aggregations.sql`](./sql/07_aggregations.sql) | Ch 12 | `uniq` vs `uniqExact`, `argMax`, `-If`, memory limits |
| [`08_explain.sql`](./sql/08_explain.sql) | Ch 13 | `EXPLAIN` vs `EXPLAIN PIPELINE`, parallelism `(×N)` |

---

## 🔮 What's Next

```mermaid
flowchart LR
    M5["Module 5<br/>ClickHouse Fundamentals ✅<br/>14 lessons · 8 SQL scripts"] --> M6["Module 6<br/>Advanced ClickHouse<br/>(Advanced SQL, Distributed Clusters,<br/>Real-time Pipelines) 🔜"]
```

> Module 5 establishes the bedrock. Next up: **advanced SQL**, **distributed clusters**, and **real-time pipelines** — the path to production mastery.

---

## 📜 Credits

- **Course:** ClickHouse Mastery Bundle — Durga Analytics
- **Notes format:** Study-note style with Mermaid visualizations
- **Source:** Course transcripts, condensed and enhanced
- **Runnable SQL:** Synthesized to fill transcript gaps (see `sql/`)

---

*Module 5 status: **✅ COMPLETE** — all 14 lessons + 8 runnable SQL scripts + sample dataset.*
