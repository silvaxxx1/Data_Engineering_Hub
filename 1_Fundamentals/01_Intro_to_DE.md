# Fundamentals of Data Engineering: Introduction

---

## 1. What Is Data Engineering?

### The Big Picture

Data engineering is the discipline of building systems that collect, store and prepare data so that other people can use it. It sits between software engineering and data science: it takes the raw data that applications generate and turns it into something analysts and models can rely on.

### Why Do Companies Need It?

Every business, from Amazon to a local startup, wants the same things:

- **Understand customers** to give them a better experience
- **Increase profit** by spotting opportunities
- **Remove bottlenecks** and improve operations
- **Decide with data** instead of assumptions

> **Key insight:** Experts can make educated guesses, but data gives checkable answers. The catch is that raw data is rarely ready to use. Making it ready is the data engineer's job.

### What Is a Data Pipeline?

A **data pipeline** is a series of automated steps that moves data from where it is created to where it is used, changing it along the way. Most of a data engineer's work is building, running and fixing pipelines.

### What Data Engineers Actually Do

- Build and maintain pipelines that move data between systems
- Design how data is stored and modeled so it is easy to query
- Check that data is correct, complete and on time
- Control who can see what, and keep costs under control
- Work with the people who produce the data and the people who use it

### Where Data Engineering Fits

```mermaid
flowchart TB
    A["Applications, IoT, APIs, logs"] -->|data generation| B["OLTP databases<br/>(software engineers, DBAs)"]
    B --> C["Data engineering<br/>builds pipelines and infrastructure"]
    C --> D["Data warehouse or data lake"]
    D --> E["Analytics, data science, ML<br/>(analysts, scientists)"]
```

### Key Roles

| Role | Main responsibility |
|:---|:---|
| **Software Engineer** | Builds the applications that generate data |
| **Database Administrator (DBA)** | Runs and tunes the transactional databases |
| **Data Engineer** | Builds pipelines, integrates sources, keeps data reliable |
| **Data Analyst** | Answers "What happened?" with reports and dashboards |
| **Data Scientist** | Answers "What might happen?" with statistical and predictive models |
| **ML Engineer** | Puts models into production and keeps them running |

> **Note:** In small teams one person often holds several of these roles. Focus on the responsibilities, not the titles.

---

## 2. The Data Engineering Lifecycle

The lifecycle follows data from the moment it is created to the moment someone uses it. It is the framework this whole module uses, and it follows the one in *Fundamentals of Data Engineering* by Joe Reis and Matt Housley.

![Data Engineering Lifecycle](./assets/image.png)

```mermaid
flowchart LR
    G["1. Generation<br/>RDBMS, APIs, IoT, logs"] --> I["2. Ingestion<br/>connect to sources"]
    I --> S["3. Storage<br/>landing zone"]
    S --> T["4. Transformation<br/>clean, join, aggregate"]
    T --> V["5. Serving<br/>warehouse, dashboards, ML"]
```

> **A note on storage.** We list storage third because that is where data first lands in your platform. In practice, storage is not a single step: data sits in storage after ingestion, between transformations, and when it is served. The book draws it as a foundation underneath the other stages. Keep both views in mind.

### Stage 1: Generation

Data starts in source systems you usually don't control:

- **Relational databases (RDBMS):** application databases such as PostgreSQL and MySQL
- **APIs:** third-party services, payment gateways
- **IoT (Internet of Things) devices:** sensors on vehicles, machines, wearables
- **Logs and machine data:** server logs, application telemetry
- **Social and behavioral data:** clicks, comments, shares

### Stage 2: Ingestion

Ingestion is connecting to those sources and pulling or receiving their data into your infrastructure.

- **Batch ingestion:** scheduled extracts, such as a nightly job
- **Streaming ingestion:** a continuous feed, such as events through Apache Kafka, a platform for streaming events

Lesson 04 covers when to use which.

### Stage 3: Storage

Raw data needs a place to land. The right choice depends on the type, volume and speed of the data.

| Storage type | Examples | Typical use |
|:---|:---|:---|
| **Relational DB** | PostgreSQL, MySQL | Transactional systems |
| **NoSQL DB** | MongoDB, Cassandra | Flexible or high-velocity data |
| **Data warehouse** | Snowflake, BigQuery, Redshift | Structured analytics |
| **Object storage** | AWS S3, GCS, Azure Blob | Cheap, scalable file storage |
| **Data lake** | Object storage with Parquet files (a columnar file format), often managed with Delta Lake or Iceberg | Raw data in many formats |

> **Perspective note:** A relational database plays two roles. To the application it is *storage*. To the data engineer it is a *source system*.

### Stage 4: Transformation

This is where raw data becomes useful. You apply business logic to:

- **Standardize** formats, for example all dates as `YYYY-MM-DD`
- **Clean** the data: remove duplicates, handle NULLs
- **Join** data from different sources
- **Aggregate**, for example daily total sales
- **Filter** out irrelevant records
- **Enrich** with extra context

### Stage 5: Serving

Finished data goes to the people and systems that use it:

- **Analysts** build dashboards (Tableau, Power BI)
- **Data scientists** train models
- **ML engineers** deploy models
- **Business users** read reports and KPIs

### Follow One Order Through the Lifecycle

Amna buys the book *Dune* for $12 in a shop's app. This is what happens to order #1042:

| Stage | What happens to order #1042 |
|:---|:---|
| **Generation** | The app writes a row to the `orders` table in PostgreSQL |
| **Ingestion** | A nightly job (or a CDC stream, which reads the database's change log) copies new orders out of PostgreSQL |
| **Storage** | The raw copy lands in object storage as a Parquet file |
| **Transformation** | It is joined with customers and books, test orders are removed, currencies are converted |
| **Serving** | It appears in the "Daily revenue" dashboard and in a recommendation model's training data |

Each later lesson zooms in on one of these rows.

---

## 3. Database Management Systems (DBMS)

A DBMS is software for defining, creating, maintaining and controlling access to databases. Think of it as a spreadsheet built to handle huge volumes of data, many users at once, and strict rules about correctness.

| Category | Examples |
|:---|:---|
| **Open source** | PostgreSQL, MySQL |
| **Enterprise** | Oracle, Microsoft SQL Server |
| **Cloud-native** | Amazon Aurora, Google Cloud Spanner |

### SQL

SQL (Structured Query Language) is the standard language for relational databases. Four operations cover everyday use:

| Command | Purpose |
|:---|:---|
| `SELECT` | Read data |
| `INSERT` | Add data |
| `UPDATE` | Change data |
| `DELETE` | Remove data |

You practice all of these in Module 2.

---

## 4. Data Modeling

Data modeling is designing how data is organized: the entities, their attributes and the relationships between them. A good model makes data easy to query and hard to get wrong.

![Data Modeling Process](./assets/image-1.png)

```mermaid
flowchart TB
    A["Business requirements"] --> B["Identify data"] --> C["Define entities and attributes"]
    C --> D["Define relationships"] --> E["Create the visual model (ERD)"] --> F["Query and analysis"]
```

### Example: An E-Commerce Model

Typical entities:

- **Users:** customer information
- **Products:** catalog items
- **Orders:** purchases
- **Order items:** the lines within an order
- **Payments:** transaction details
- **Shipping:** delivery information
- **Reviews:** customer feedback

### Normalization in One Example

Imagine one wide `orders` table:

| order_id | customer_name | customer_email | book | price |
|:---|:---|:---|:---|:---|
| 1 | Amna | a@x.com | Dune | 12 |
| 2 | Amna | a@x.com | Emma | 9 |

Amna's details are repeated on every order. If her email changes, you must update every row, and one typo creates two "different" Amnas. **Normalization** fixes this by splitting the data so each fact is stored once:

| customers | | |
|:---|:---|:---|
| **customer_id** | name | email |
| 1 | Amna | a@x.com |

| orders | | | |
|:---|:---|:---|:---|
| **order_id** | customer_id (FK) | book | price |
| 1 | 1 | Dune | 12 |
| 2 | 1 | Emma | 9 |

A common target is **third normal form (3NF)**: every column depends on the key, the whole key, and nothing but the key. OLTP systems are normalized so writes are safe and small. Analytical systems often undo some of this (*denormalize*) so queries need fewer joins. You will see why in lesson 03.

### Keys and Relationships

| Term | Meaning |
|:---|:---|
| **PK** (primary key) | Uniquely identifies a row in its table |
| **FK** (foreign key) | A column that points to the primary key of another table |
| **1:N** | One-to-many: one user places many orders |
| **N:M** | Many-to-many: orders and products, resolved with an order-items table |

### Business Questions This Model Answers

- How many orders did each user place?
- What are our best-selling products?
- How much revenue did each product generate?
- Which payment methods are most common?
- What is the shipping status of each order?

### Entity-Relationship Diagram

An **ERD** shows the entities, their attributes and how they relate.

```mermaid
erDiagram

    USER {
        int user_id PK
        varchar name
        varchar email
    }

    PRODUCT {
        int product_id PK
        varchar name
        varchar category
        decimal price
    }

    ORDER {
        int order_id PK
        int user_id FK
        date order_date
        decimal total_amount
    }

    ORDER_ITEM {
        int item_id PK
        int order_id FK
        int product_id FK
        int quantity
        decimal unit_price
    }

    REVIEW {
        int review_id PK
        int user_id FK
        int product_id FK
        int rating
    }

    PAYMENT {
        int payment_id PK
        int order_id FK
        decimal amount
        varchar method
    }

    SHIPPING {
        int shipping_id PK
        int order_id FK
        varchar address
        varchar status
    }

    USER ||--o{ ORDER : places
    USER ||--o{ REVIEW : writes
    PRODUCT ||--o{ ORDER_ITEM : contains
    PRODUCT ||--o{ REVIEW : receives
    ORDER ||--o{ ORDER_ITEM : contains
    ORDER ||--o{ PAYMENT : has
    ORDER ||--o{ SHIPPING : has
```

> **Practical note:** `USER` and `ORDER` are reserved words in SQL, so real tables are usually named `users` and `orders`. The diagram uses singular names to read well.

The goal of data modeling is a structure that **represents the business accurately and makes the data easier to query, analyze and trust.**

---

## 5. SQL vs NoSQL Databases

The difference is bigger than the query language. It is about how data is structured and what the system is optimized for.

![SQL vs NoSQL Comparison](./assets/image-2.png)

| Feature | SQL (relational) | NoSQL (non-relational) |
|:---|:---|:---|
| **Schema** | Defined up front, enforced | Flexible, often schema-less |
| **Data model** | Tables with relationships | Key-value, document, graph, wide-column |
| **Query language** | SQL | Varies by product |
| **ACID transactions** (all-or-nothing, reliable updates) | Strong | Varies: many support transactions, some default to eventual consistency |
| **Scaling** | Traditionally vertical; many modern engines scale out | Designed to scale out |
| **Typical use** | Structured data, OLTP, analytics | High volume, flexible or fast-changing data |
| **Examples** | PostgreSQL, MySQL, Snowflake | MongoDB, Redis, Cassandra, Neo4j |

**Which should you choose?** Start with a relational database unless you have a specific reason not to: it gives you a schema, joins and transactions for free, and most data problems fit. Reach for NoSQL when you need a particular strength, such as extremely high write rates, a very flexible document shape, or a graph. Many platforms use both.

### NoSQL Data Models

| Model | Description | Examples |
|:---|:---|:---|
| **Key-value** | A key maps to a value | Redis, DynamoDB |
| **Document** | JSON-like documents | MongoDB, Firestore |
| **Wide-column** | Sparse, distributed columns | Cassandra, HBase |
| **Graph** | Nodes and relationships | Neo4j, Amazon Neptune |

---

## 6. OLTP vs OLAP

**OLTP** (Online Transaction Processing) systems run the day-to-day business. **OLAP** (Online Analytical Processing) systems answer questions about it. This is one of the most important distinctions in the field, because the two are built for different work.

```
OLTP = the source of truth   → records the current state of the business
OLAP = the analytical copy   → answers questions using history
```

| Aspect | OLTP (transactional) | OLAP (analytical) |
|:---|:---|:---|
| **Goal** | Run daily operations | Support decisions |
| **Motto** | "Write fast, read recent" | "Read a lot, write in bulk" |
| **Main operations** | `INSERT`, `UPDATE`, `DELETE`, point lookups | Large `SELECT` queries with joins and aggregates |
| **Rows touched per query** | A handful | Millions or more |
| **Users** | Many concurrent users and applications | Fewer users running heavier queries |
| **Latency** | Milliseconds | Seconds to minutes |
| **Data age** | Current state | History over time |
| **Schema** | Normalized (often 3NF) | Denormalized (star or snowflake) |
| **Storage layout** | Row-oriented | Column-oriented |
| **Transactions** | ACID (a transaction is all-or-nothing, consistent, isolated and durable), many small concurrent transactions | Read-heavy; data arrives in bulk loads, so transactions matter less |
| **Hardware focus** | Fast CPU and storage for low latency | Parallel processing and memory for big scans |

> **Do you always need a separate analytical system?** No. For small data, running reports on a copy of the PostgreSQL database is often enough, and simpler is better (lesson 02). The split matters when analytics start to slow the application, or when the data outgrows one machine.

> **Why not just run reports on the application database?** Heavy analytical queries compete with the small, fast transactions the application depends on, and the schema is not shaped for analysis. That is why data is copied into a separate analytical system.

### Why Storage Layout Matters

**Row-oriented (OLTP):** all values of a row are stored together. Fetching one complete record is fast.
Example: `SELECT * FROM Users WHERE UserID = 12345`

**Column-oriented (OLAP):** all values of a column are stored together. Aggregating one column skips the rest, and similar values compress well.
Example: `SELECT SUM(Sales) FROM Orders WHERE Year = 2024`

```mermaid
flowchart TB
    subgraph Row["Row-oriented: the values of one row sit together"]
        R1["1, Alice, 30, NYC, 100"]
        R2["2, Bob, 25, LA, 200"]
    end
    subgraph Col["Column-oriented: the values of one column sit together"]
        C1["ID: 1, 2"]
        C2["Name: Alice, Bob"]
        C3["Age: 30, 25"]
        C4["City: NYC, LA"]
        C5["Payment: 100, 200"]
    end
```

A lookup by ID reads one row block. A `SUM(Payment)` reads one column block and skips the rest.

---

## 7. ETL and ELT

**ETL** (Extract, Transform, Load) is the classic way of moving data from source systems into an analytical system.

![ETL Process](./assets/image-3.png)

```mermaid
flowchart LR
    S["Sources<br/>Postgres, APIs, logs"] -->|Extract| T["Transform<br/>clean, join, aggregate"]
    T -->|Load| W["Data warehouse<br/>Snowflake, BigQuery"]
```

### Extract

Read data from the sources:
- Relational databases, by query or by **change data capture (CDC)**, which reads the database's log of changes
- APIs (REST, SOAP)
- Log files
- Sensors and IoT telemetry

### Transform

Turn raw data into something usable:
- Handle missing values (NULLs)
- Remove duplicates
- Standardize formats (dates, currencies)
- Join datasets, such as users and orders
- Aggregate metrics
- Enrich with external data
- Validate quality

### Load

Write the result to the target:
- **Full load:** replace everything
- **Incremental load:** add only what is new or changed
- **Insert-only:** append new versions, which preserves history

### ELT

```
Extract → Load → Transform
```

In **ELT**, raw data is loaded into the warehouse first and transformed there, using the warehouse's own compute. With modern cloud warehouses this is now the common approach for analytics, and tools such as dbt (which runs SQL transformations inside the warehouse) are built around it. Lesson 03 compares ETL and ELT in detail.

---

## 8. The Undercurrents

Six practices run underneath every stage of the lifecycle. These are the book's "undercurrents".

```mermaid
flowchart TB
    subgraph LC["Lifecycle"]
        direction LR
        g["Generation"] --> i["Ingestion"] --> s["Storage"] --> t["Transformation"] --> v["Serving"]
    end
    U["Undercurrents: security, data management, DataOps, data architecture, orchestration, software engineering"] -.-> LC
```

### Security
*Why it matters:* an analyst should see masked card numbers, not real ones.

- Who can access which data?
- Authentication and authorization
- Encryption at rest and in transit
- Compliance with privacy and data laws (GDPR in the EU, HIPAA for US health data, and others)

### Data Management and Governance
*Why it matters:* if nobody knows what `status = 3` means, nobody can trust the report.

- **Discoverability:** can people find the data?
- **Definitions:** what does each column mean?
- **Lineage:** where did this data come from?
- **Ownership:** who is responsible for it?
- **Quality:** is it accurate and complete?

### DataOps
*Why it matters:* a pipeline that breaks at 2 a.m. should alert someone before the CEO opens the dashboard.

- Automate deployment and monitoring
- Observability: know what your pipelines are doing
- Detect and respond to incidents
- Keep improving

### Data Architecture
*Why it matters:* a design that suits ten thousand rows may collapse at ten billion, or cost far more than it should.

- System design at a high level
- Choosing technology by trade-offs
- Planning for scale
- Controlling cost

### Orchestration
*Why it matters:* the revenue job must not run before the orders have loaded.

- Schedule jobs and workflows
- Manage dependencies: job B runs after job A
- Retry on failure, handle errors
- Common tools: Apache Airflow, Prefect, Dagster

### Software Engineering
*Why it matters:* pipelines are code, and untested, unreviewed code breaks.

- Write clean, modular, testable code
- CI/CD for pipelines
- Version control with Git
- Code review

---

## Summary: Quick Reference

| Concept | Key takeaway |
|:---|:---|
| **Data engineering** | Building systems that collect, store and prepare data |
| **Lifecycle** | Generation → Ingestion → Storage → Transformation → Serving |
| **Data modeling** | Designing entities, attributes and relationships (ERD) |
| **SQL vs NoSQL** | Structured relationships and strong guarantees vs flexible models that scale out |
| **OLTP** | Many small transactions, row-based, current state |
| **OLAP** | Big analytical reads, column-based, historical |
| **ETL** | Transform before loading |
| **ELT** | Load first, transform inside the warehouse |
| **Undercurrents** | Security, data management, DataOps, architecture, orchestration, software engineering |

---

## ⚠️ Common Misconceptions

- **"Data engineering is just ETL."** ETL is one part. Storage, modeling, quality, security, orchestration and cost are also the job.
- **"A data warehouse is just a bigger database."** It uses a different layout and is built for a different kind of query.
- **"More tools make a better platform."** Every tool is something you must run and fix. Start simple (lesson 02).
- **"NoSQL replaces SQL."** They solve different problems, and many platforms use both.

## 🧠 Rule of Thumb

> Move data from where it is made to where it is used, and make it trustworthy on the way.

## 🧩 Concepts Introduced

Data pipeline · lifecycle · RDBMS · DBMS · data model · ERD · primary and foreign key · normalization · 3NF · OLTP · OLAP · row vs column storage · ETL · ELT · CDC · undercurrents

---

## ✅ Check Yourself

1. Name the five lifecycle stages and one tool for each.
2. Why is a column store faster for `SUM(Payment)` but slower for fetching one full customer record?
3. Analysts' reports are slowing down the shop's application database. Which idea from this lesson explains it, and what is the fix?
4. In your own words, what is the difference between ETL and ELT?
5. What problem does normalization solve, and why do analytical systems sometimes undo it?
6. **Practice:** sketch the ERD for `bookstore_db` from Module 2 (authors, books, customers, orders, order_items, reviews). Mark every primary key and foreign key.

<details>
<summary>Answers</summary>

1. Generation (PostgreSQL), ingestion (Kafka), storage (S3), transformation (Spark or dbt), serving (a BI dashboard). Other tools are fine if they fit the stage.
2. A sum reads one column block and skips the rest, and similar values compress well. A full record needs one value from every column block.
3. OLTP and OLAP workloads differ, and heavy analytical scans compete with the application's small fast transactions. Copy the data into a separate analytical system and report from there.
4. ETL transforms data before it is loaded into the warehouse. ELT loads raw data first and transforms it inside the warehouse.
5. It stores each fact once, so updates are safe and inconsistencies can't creep in. Analytical systems denormalize so queries need fewer joins and run faster on large scans.
6. Compare with the schema you built in Module 2. `order_items` should connect orders and books, and `books` should reference `authors`.

</details>

**Next:** `02_Data_Architecture_101.md`

---

*End of Part 1: Fundamentals of Data Engineering*