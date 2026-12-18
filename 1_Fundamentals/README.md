# Module 1: Fundamentals

> **The map before the territory.** What data engineering is, how a data platform fits together, and the vocabulary every later module relies on.

---

## 🎯 What This Module Is

A structured, progressive walkthrough of the ideas behind data engineering, written for someone who can program but is new to data platforms. It follows the lifecycle used in *Fundamentals of Data Engineering* by Joe Reis and Matt Housley, in its own words and with its own examples.

Every lesson is:
- **Self-contained**: you can read it standalone
- **Progressive**: each builds on the last
- **Visual**: key ideas are drawn as diagrams
- **Checkable**: each lesson ends with questions, answers and a hands-on task

There is no setup. Several lessons have small runnable examples in Python and SQLite.

---

## 📚 The Lessons

Read in order.

| ✓ | # | Lesson | Covers |
|:-:|:--|:---|:---|
| ☐ | 01 | `01_Intro_to_DE.md` | The role, the lifecycle, OLTP vs OLAP, SQL vs NoSQL, normalization, ETL and ELT, undercurrents |
| ☐ | 02 | `02_Data_Architecture_101.md` | Operational vs technical architecture, principles, start small, an e-commerce example |
| ☐ | 03 | `03_Warehousing_and_Dimensional_Modeling.md` | Warehouses, ETL vs ELT, facts and dimensions, grain, SCD, lakes, lakehouse, medallion |
| ☐ | 04 | `04_Batch_vs_Streaming.md` | Batch vs streaming, full vs incremental vs CDC, idempotency, event time |
| ☐ | 05 | `05_Data_Quality_and_Contracts.md` | Quality checks, data contracts, governance, handling personal data |
| ☐ | 06 | `06_Orchestration.md` | DAGs, scheduling, logical dates, retries, backfills |
| ☐ | 07 | `07_Cloud_Computing.md` | Service models, shared responsibility, cost, AWS, GCP and Azure, modern data stack |
| ☐ | 08 | `08_Skills_and_Tooling.md` | What to learn and in what order, file formats, types, time and NULLs |
| ☐ | 09 | `09_Bonus_AI_ML_Data_Engineering.md` | Dataset engineering, RAG data pipelines, vector databases, versioning |

Also: [`GLOSSARY.md`](GLOSSARY.md), the terms used across the module.

---

## 🔗 How This Module Connects to the Others

```mermaid
flowchart LR
    F["1_Fundamentals<br/>concepts"] --> S["2_SQL_Speedrun<br/>OLTP, PostgreSQL"]
    S --> P["3_Spark<br/>distributed processing"]
    P --> D["4_dbt<br/>ELT transformations"]
    D --> C["5_ClickHouse<br/>columnar OLAP"]
```

| Idea from this module | Where you practice it |
|:---|:---|
| OLTP databases, ERDs, normalization, transactions | `2_SQL_Speedrun` |
| Distributed processing, batch pipelines | `3_Spark` |
| ELT, tested transformations in the warehouse | `4_dbt` |
| Columnar storage and OLAP queries | `5_ClickHouse` |
| Streaming (Kafka), orchestration (Airflow), Docker, cloud services | Not covered yet |

---

## 🗂️ How This Module Is Organized

```
1_Fundamentals/
├── README.md
├── GLOSSARY.md
├── 01_Intro_to_DE.md
├── ...
├── 09_Bonus_AI_ML_Data_Engineering.md
└── assets/          ← images used by the lessons
```

---

## 🧠 The Learning Method

> **Read a lesson. Answer the check questions without scrolling up. Then open the answers.**

If you can't answer a question, reread that section before moving on. The practice task at the end of most lessons uses `bookstore_db` from Module 2, so the concepts attach to data you already know.

---

## ⚠️ What's NOT Here (By Design)

- Hands-on tool tutorials: Snowflake, Kafka, Airflow and cloud consoles each deserve their own module
- Deep SQL and Spark: see modules 2 and 3
- Distributed systems theory (replication, consensus, CAP): the practical side appears in the Spark module
- Legal advice on privacy: lesson 05 introduces the ideas, not the law

---

## 📝 Keeping It Fresh

Lessons 06 to 09 contain tool and product names that change. Each shows a "last reviewed" date. When you revisit them, check the vendor documentation first.

---

## 🔗 Related Modules

| Module | Relation |
|:---|:---|
| `2_SQL_Speedrun/` | Next: the SQL behind every lesson here |
| `3_Spark/` | Next: distributed processing |
| `4_dbt/` | Follow-up: ELT in practice |
| `5_ClickHouse/` | Follow-up: a columnar OLAP database |

---

*This README is the map. The lessons are the territory. Start at 01 and go.*