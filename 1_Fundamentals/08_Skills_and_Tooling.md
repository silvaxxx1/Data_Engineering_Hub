# Skills and Tooling for Data Engineering

> *Last reviewed: December 2026. The tool landscape moves quickly. Treat tool lists as examples and the concepts as the lasting part.*

---

## 🎯 What Is It?

A map of what to learn and in what order, tied to the lifecycle from lesson 01. It does not teach each tool. It tells you which ones matter, what to learn inside each, and where you practice them.

---

## 1. How to Choose What to Learn

You cannot learn every tool, so aim for a **T shape**: a little knowledge across the whole lifecycle, and real depth in a few places.

| Lifecycle stage | Skills and tools |
|:---|:---|
| **Generation** | SQL, relational databases, APIs |
| **Ingestion** | Python, Kafka, ingestion tools |
| **Storage** | Object storage, warehouses, file formats |
| **Transformation** | SQL, dbt, Spark |
| **Serving** | BI tools, APIs, ML handoff |
| **Across all** | Orchestration, data quality, security, cost, Git, Docker, Linux |

Choose one tool per category, learn the concept behind it, and the next tool in that category takes days, not months.

### Where You Practice in This Repo

| Skill | Module |
|:---|:---|
| SQL, relational design, transactions | `2_SQL_Speedrun` |
| Distributed processing with PySpark | `3_Spark` |
| Warehouse transformations with dbt | `4_dbt` |
| Columnar analytical database | `5_ClickHouse` |
| Kafka, Airflow, Docker, cloud services | Not covered yet |

---

## 2. Core Skills

| Skill | Why | Depth to aim for |
|:---|:---|:---|
| **SQL** | The backbone of data work | Joins, aggregations, window functions, CTEs, reading query plans |
| **Python** | Pipelines, automation, glue code | Data structures, files and APIs, pandas, testing, packaging |
| **Linux and the command line** | Servers, containers and CI all run on it | Files, processes, permissions, SSH, shell scripts |
| **Git** | Pipelines are code | Branches, pull requests, resolving conflicts |

### Engineering Practice

Data engineers write production code, so software habits matter as much as tool knowledge:

- **Version control** everything: code, SQL, configuration
- **Test** transformations and pipeline logic (for example with `pytest`, and dbt tests)
- **Use environments:** development, staging and production, with different credentials
- **Keep secrets out of code:** use environment variables or a secrets manager
- **Containers (Docker)** give you reproducible environments and deployments
- **CI/CD** runs your tests automatically on every change

---

## 3. Data Warehousing

Pick **one** warehouse and learn it well: Snowflake, BigQuery, Redshift or Databricks SQL. The ideas transfer. Snowflake is a common choice because it runs on all three major clouds and is widely used.

### What to Learn

| Topic | Description |
|:---|:---|
| **Basics** | What a warehouse is, OLTP vs OLAP (lesson 01) |
| **Dimensional modeling** | Facts, dimensions, grain, star schema, SCD (lesson 03) |
| **Loading data** | Staging areas, bulk loads, continuous loading |
| **File formats** | CSV, JSON, Parquet (section 6 below) |
| **Compute and storage** | Separation of the two, and how compute is sized and billed |
| **Performance** | Clustering or partitioning, caching, materialized views |
| **Cloud storage integration** | Reading from S3, GCS or Azure Blob |
| **Data sharing and cloning** | Secure sharing and cheap copies, where offered |
| **Time travel** | Querying or restoring earlier versions, where offered |

### Other Options

| Tool | Note |
|:---|:---|
| **Amazon Redshift** | AWS native warehouse |
| **Google BigQuery** | Serverless, GCP native |
| **Azure Synapse / Microsoft Fabric** | Azure native (lesson 07) |
| **Databricks SQL** | Warehouse-style SQL on a lakehouse |
| **ClickHouse** | Open-source columnar database for fast analytics |

---

## 4. Data Processing

### Apache Spark

Spark processes data too big for one machine, in batch and as streams. It is the usual choice for large-scale transformation. You learn it in Module 3.

| Topic | Description |
|:---|:---|
| **Basics** | What Spark is, and why a cluster is needed |
| **Architecture** | Driver, executors, cluster managers |
| **DataFrame API and Spark SQL** | The everyday interface |
| **Lazy evaluation** | Transformations vs actions |
| **Partitioning and shuffles** | The main driver of performance |
| **Data sources and types** | Reading and writing files and tables |
| **UDFs** | User-defined functions and their cost |
| **Structured Streaming** | Continuous processing |
| **Running in production** | Clusters, Databricks, tuning |

### Apache Kafka

Kafka is the standard platform for streaming events. It is distributed, fault-tolerant and high-throughput, and it is used together with Spark, Flink and other processors.

| Topic | Description |
|:---|:---|
| **Basics** | What Kafka is and when to use it |
| **Architecture** | Brokers, topics, partitions |
| **Producers and consumers** | Writing and reading events |
| **Consumer groups** | Scaling consumption |
| **Offsets** | Tracking position, replaying data |
| **Integration** | Kafka with Spark and Flink |

### Other Options

| Tool | Use |
|:---|:---|
| **Apache Flink** | Low-latency stream processing |
| **Apache Beam** | One model for batch and streaming |
| **Apache NiFi** | Visual data-flow automation |
| **dbt** | SQL transformations inside the warehouse (lesson 07) |

---

## 5. Orchestration, Quality and Security

### Orchestration

Learn the concepts in lesson 06, then one tool. **Apache Airflow** is the usual first choice because so many teams use it.

| Airflow topic | Description |
|:---|:---|
| **DAGs and tasks** | Defining and chaining work |
| **Operators** | Python, Bash, SQL and provider operators |
| **Scheduling** | Cron expressions, logical dates |
| **Retries and monitoring** | The UI, logs, alerts |
| **Connections and secrets** | Reaching databases without hard-coding credentials |
| **XComs** | Passing small values between tasks |
| **Best practice** | Idempotent, small, testable tasks |

Dagster, Prefect and Mage are alternatives. Once you understand Airflow's concepts, the newer tools are much easier to pick up.

### Data Quality and Governance

Lesson 05 covers quality checks, contracts, lineage, catalogs and handling personal data. Common tools: dbt tests, Great Expectations, Soda, DataHub and OpenLineage.

### Security

Lessons 05 and 07 cover access control, encryption, masking and the shared responsibility model. Whatever you build, apply least privilege and keep secrets out of code.

---

## 6. File Formats and Table Formats

### File Formats

| Format | Layout | Strengths | Typical use |
|:---|:---|:---|:---|
| **CSV** | Rows of text | Human-readable, universal | Exchange, small data |
| **JSON** | Nested text | Flexible, common in APIs | APIs, events, semi-structured data |
| **Avro** | Row-based, binary, with schema | Compact, schema evolution | Streaming, Kafka |
| **Parquet** | Columnar, binary, with schema | Compresses well, reads only needed columns | Analytics, data lakes |
| **ORC** | Columnar, binary | Similar to Parquet, common in Hive | Hadoop and Hive workloads |

A quick measurement on one million generated rows (your numbers will differ, and real data usually compresses better than random numbers):

```python
import os, time
import numpy as np
import pandas as pd

rng = np.random.default_rng(0)
n = 1_000_000
df = pd.DataFrame({
    "order_id": np.arange(n),
    "customer_id": rng.integers(1, 50_000, n),
    "amount": rng.normal(50, 15, n).round(2),
    "country": rng.choice(["SD", "EG", "KE", "NG", "ZA"], n),
})

df.to_csv("orders.csv", index=False)
df.to_parquet("orders.parquet")        # needs: pip install pyarrow

print("CSV     :", round(os.path.getsize("orders.csv") / 1e6, 1), "MB")
print("Parquet :", round(os.path.getsize("orders.parquet") / 1e6, 1), "MB")

t = time.perf_counter(); pd.read_csv("orders.csv", usecols=["amount"])["amount"].sum()
csv_t = time.perf_counter() - t
t = time.perf_counter(); pd.read_parquet("orders.parquet", columns=["amount"])["amount"].sum()
pq_t = time.perf_counter() - t
print(f"sum of one column: CSV {csv_t:.2f}s, Parquet {pq_t:.2f}s")
```

```
CSV     : 21.6 MB
Parquet : 8.7 MB
sum of one column: CSV 0.10s, Parquet 0.02s
```

Parquet is smaller, and reading one column skips the others. That is the columnar idea from lesson 01, on disk.

### Table Formats

A **table format** (Delta Lake, Apache Iceberg, Apache Hudi) is not a file format. It sits on top of Parquet files and adds transactions, schema evolution and time travel, which is what turns a lake into a lakehouse (lesson 03).

---

## 7. Data Types, Time and NULLs

Many real pipeline bugs come from a few basic details. Learn them early.

### Money Is Not a Float

```python
from decimal import Decimal
print(0.1 + 0.2)                        # 0.30000000000000004
print(Decimal("0.1") + Decimal("0.2"))  # 0.3
```

Use exact decimal types for money, never floating point.

### Time Zones Change the Date

```python
from datetime import datetime, timezone
from zoneinfo import ZoneInfo

t = datetime(2024, 6, 1, 23, 30, tzinfo=ZoneInfo("America/New_York"))
print(t.date(), "->", t.astimezone(timezone.utc).date())   # 2024-06-01 -> 2024-06-02
```

The same moment is a different calendar day in UTC. This is how "daily" totals end up wrong. Store timestamps in **UTC**, convert for display, and be explicit about which zone a "day" means.

### IDs Are Strings

```python
print(int("00123"), "00123")   # 123 00123
```

Postal codes, phone numbers and many IDs have leading zeros that integers drop. If you don't do arithmetic on it, store it as text.

### NULL Is Not a Value

```python
import sqlite3
db = sqlite3.connect(":memory:")
db.executescript("CREATE TABLE scores (name TEXT, score INT);"
                 "INSERT INTO scores VALUES ('a', 10), ('b', 20), ('c', NULL);")
print(db.execute("SELECT NULL = NULL").fetchone())
print(db.execute("SELECT COUNT(*), COUNT(score), AVG(score) FROM scores").fetchone())
print(db.execute("SELECT COUNT(*) FROM scores WHERE score <> 10").fetchone())
```

```
(None,)
(3, 2, 15.0)
(1,)
```

- `NULL = NULL` is unknown, not true. Test with `IS NULL`.
- `COUNT(*)` counts rows (3). `COUNT(score)` skips NULLs (2). `AVG` ignores them too (15.0, not 10).
- `score <> 10` returns only the row with 20: the NULL row is neither equal nor unequal.

Also remember **character encoding**: use UTF-8 everywhere, and test with names that contain accents or non-Latin scripts.

---

## 8. Skills Roadmap

### Priority Order

| Priority | Skill | Why |
|:---:|:---|:---|
| **1** | **SQL** | The backbone of data work |
| **2** | **Python** | Pipelines and automation |
| **3** | **Linux and Git** | Everything runs on and is versioned with them |
| **4** | **A warehouse** (Snowflake, BigQuery or similar) | Where analytics happens |
| **5** | **Apache Spark** | Large-scale processing |
| **6** | **Orchestration** (Airflow) | Reliable scheduled workflows |
| **7** | **Cloud basics** | Where it all runs |
| **8** | **Kafka** | Real-time streaming, when the job needs it |

### Skill Levels

| Skill | Beginner | Intermediate | Advanced |
|:---|:---|:---|:---|
| **SQL** | SELECT, filters, GROUP BY | Joins, CTEs | Window functions, query plans |
| **Python** | Basics, data structures | pandas, files, APIs | Testing, packaging, async |
| **Git and Linux** | Core commands | Branching, shell scripts | CI/CD, containers |
| **Warehouse** | Loading and querying | Modeling, SCD | Performance and cost tuning |
| **Spark** | DataFrames, SQL | Joins, UDFs, windows | Partitioning, tuning, streaming |
| **Airflow** | DAGs, operators | Scheduling, monitoring | Custom operators, best practice |
| **Cloud** | Storage, IAM | Managed data services | Architecture and cost control |

### Learning Path

```mermaid
flowchart TB
    P1["Phase 1: Foundation<br/>SQL, Python, Linux, Git"] --> P2["Phase 2: Data engineering<br/>warehouse, dimensional modeling, ETL and ELT"]
    P2 --> P3["Phase 3: Big data<br/>Spark, Kafka, data lake"]
    P3 --> P4["Phase 4: Production<br/>Airflow, data quality, Docker, governance"]
    P4 --> P5["Phase 5: Cloud<br/>one cloud deeply, a second lightly"]
```

### Tools by Stage

| Stage | Common tools |
|:---|:---|
| **Ingestion** | Kafka, Kinesis, Fivetran, Airbyte |
| **Storage** | S3, GCS, Azure Blob (lake); Snowflake, BigQuery, Redshift (warehouse) |
| **Processing** | Spark (batch and streaming), Flink (streaming), AWS Glue (serverless) |
| **Transformation** | dbt (in the warehouse), Python and pandas, Spark SQL |
| **Orchestration** | Airflow; Dagster, Prefect, Mage |
| **BI** | Tableau, Power BI, Looker, QuickSight |
| **Quality and lineage** | Great Expectations, Soda; OpenLineage, DataHub |

The modern data stack, which combines several of these, is explained in lesson 07.

---

## ⚠️ Common Mistakes

- **Learning tools in the order they trend.** SQL and Python first, always.
- **Collecting tool names instead of skills.** Know what each tool is for and what it replaces.
- **Skipping the engineering habits.** Untested, unversioned pipelines break.
- **Learning five warehouses.** Learn one, and understand the concepts.
- **Learning Kafka before you need it.** Batch comes first (lesson 04).
- **Ignoring the small details.** Time zones, NULLs and types cause more incidents than exotic tools.

## 🧠 Rule of Thumb

> Go deep on SQL and Python, understand the lifecycle end to end, and add each tool when a project needs it.

## 🧩 Concepts Introduced

T-shaped skills · engineering practice (Git, tests, environments, CI/CD) · file format vs table format · Parquet · UTC · NULL semantics · decimal vs float

---

## ✅ Check Yourself

1. Which two skills come first, and why?
2. Why is Parquet usually better than CSV for analytics?
3. What is the difference between a file format and a table format?
4. Why can a "daily" sales total be wrong even if the data is complete?
5. Explain why `COUNT(*)` and `COUNT(col)` can return different numbers.
6. **Practice:** write your own six-month learning plan for the job you want, naming one tool per category and the module where you'll practice it. Run the Parquet vs CSV comparison on your own machine.

<details>
<summary>Answers</summary>

1. SQL and Python. Nearly every other tool is built on them.
2. It is columnar and compressed, and it keeps types, so queries read less data and need no guessing.
3. A file format (Parquet, CSV) describes how data is stored in a file. A table format (Delta, Iceberg, Hudi) manages many files as one table with transactions and history.
4. Time zones: events near midnight can land on a different date in another zone. Store UTC and define the business day explicitly.
5. `COUNT(*)` counts all rows. `COUNT(col)` skips rows where `col` is NULL.
6. There is no single right answer. Check that SQL and Python come before Spark and Airflow, and that each skill maps to a project you will build.

</details>

**Next:** `09_Bonus_AI_ML_Data_Engineering.md`

---

*End of Part 8: Skills and Tooling for Data Engineering*