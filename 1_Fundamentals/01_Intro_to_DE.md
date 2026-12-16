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

### Where Data Engineering Fits

```mermaid
flowchart TB
    A["Applications, IoT, APIs, logs"] -->|data generation| B["OLTP databases - software engineers, DBAs"]
    B --> C["Data engineering - builds pipelines and infrastructure"]
    C --> D["Data warehouse or data lake"]
    D --> E["Analytics, data science, ML - analysts, scientists"]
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
    G["1. Generation - RDBMS, APIs, IoT, logs"] --> I["2. Ingestion - connect to sources"]
    I --> S["3. Storage - landing zone"]
    S --> T["4. Transformation - clean, join, aggregate"]
    T --> V["5. Serving - warehouse, dashboards, ML"]
```

> **A note on storage.** We list storage third because that is where data first lands in your platform. In practice, storage is not a single step: data sits in storage after ingestion, between transformations, and when it is served. The book draws it as a foundation underneath the other stages. Keep both views in mind.

### Stage 1: Generation

Data starts in source systems you usually don't control:

- **Relational databases:** application databases such as PostgreSQL and MySQL
- **APIs:** third-party services, payment gateways
- **IoT devices:** sensors on vehicles, machines, wearables
- **Logs and machine data:** server logs, application telemetry
- **Social and behavioral data:** clicks, comments, shares

### Stage 2: Ingestion

Ingestion is connecting to those sources and pulling or receiving their data into your infrastructure.

- **Batch ingestion:** scheduled extracts, such as a nightly job
- **Streaming ingestion:** a continuous feed, such as events through Apache Kafka

Lesson 04 covers when to use which.

### Stage 3: Storage

Raw data needs a place to land. The right choice depends on the type, volume and speed of the data.

| Storage type | Examples | Typical use |
|:---|:---|:---|
| **Relational DB** | PostgreSQL, MySQL | Transactional systems |
| **NoSQL DB** | MongoDB, Cassandra | Flexible or high-velocity data |
| **Data warehouse** | Snowflake, BigQuery, Redshift | Structured analytics |
| **Object storage** | AWS S3, GCS, Azure Blob | Cheap, scalable file storage |
| **Data lake** | Object storage with Parquet files, often managed with Delta Lake or Iceberg | Raw data in many formats |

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
    A["Business requirements"] --> B["Identify data"]
    B --> C["Define entities and attributes"]
    C --> D["Define relationships"]
    D --> E["Create the visual model - ERD"]
    E --> F["Query and analysis"]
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
        string name
        string email
    }
    PRODUCT {
        int product_id PK
        string name
        string category
        float price
    }
    ORDER {
        int order_id PK
        int user_id FK
        date order_date
        float total_amount
    }
    ORDER_ITEM {
        int item_id PK
        int order_id FK
        int product_id FK
        int quantity
        float unit_price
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
        float amount
        string method
    }
    SHIPPING {
        int shipping_id PK
        int order_id FK
        string address
        string status
    }
    USER ||--o{ ORDER : places
    USER ||--o{ REVIEW : writes
    PRODUCT ||--o{ ORDER_ITEM : contains
    PRODUCT ||--o{ REVIEW : receives
    ORDER ||--o{ ORDER_ITEM : contains
    ORDER ||--o{ PAYMENT : has
    ORDER ||--o{ SHIPPING : has
```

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
| **ACID transactions** | Strong | Varies: many support transactions, some default to eventual consistency |
| **Scaling** | Traditionally vertical; many modern engines scale out | Designed to scale out |
| **Typical use** | Structured data, OLTP, analytics | High volume, flexible or fast-changing data |
| **Examples** | PostgreSQL, MySQL, Snowflake | MongoDB, Redis, Cassandra, Neo4j |

### NoSQL Data Models

| Model | Description | Examples |
|:---|:---|:---|
| **Key-value** | A key maps to a value | Redis, DynamoDB |
| **Document** | JSON-like documents | MongoDB, Firestore |
| **Wide-column** | Sparse, distributed columns | Cassandra, HBase |
| **Graph** | Nodes and relationships | Neo4j, Amazon Neptune |

---

## 6. OLTP vs OLAP

This is one of the most important distinctions in the field. The two systems are built for different work.

```text
OLTP = the source of truth   -> records the current state of the business
OLAP = the analytical copy   -> answers questions using history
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
| **Transactions** | ACID, many small concurrent transactions | Read-heavy; data arrives in bulk loads, so transactions matter less |
| **Hardware focus** | Fast CPU and storage for low latency | Parallel processing and memory for big scans |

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
    S["Sources - Postgres, APIs, logs"] -->|Extract| T["Transform - clean, join, aggregate"]
    T -->|Load| W["Data warehouse - Snowflake, BigQuery"]
```

### Extract

Read data from the sources:
- Relational databases, by query or by change data capture (CDC)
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

```text
Extract -> Load -> Transform
```

In **ELT**, raw data is loaded into the warehouse first and transformed there, using the warehouse's own compute. With modern cloud warehouses this is now the common approach for analytics, and tools such as dbt are built around it. Lesson 03 compares ETL and ELT in detail.

---

## 8. The Undercurrents

Six practices run underneath every stage of the lifecycle. These are the book's "undercurrents".

```mermaid
flowchart TB
    subgraph LC["Lifecycle"]
        direction LR
        g["Generation"] --> i["Ingestion"]
        i --> s["Storage"]
        s --> t["Transformation"]
        t --> v["Serving"]
    end
    U["Undercurrents: security, data management, DataOps, data architecture, orchestration, software engineering"] -.-> g
```

### Security
- Who can access which data?
- Authentication and authorization
- Encryption at rest and in transit
- Compliance (GDPR, HIPAA and others)

### Data Management and Governance
- **Discoverability:** can people find the data?
- **Definitions:** what does each column mean?
- **Lineage:** where did this data come from?
- **Ownership:** who is responsible for it?
- **Quality:** is it accurate and complete?

### DataOps
- Automate deployment and monitoring
- Observability: know what your pipelines are doing
- Detect and respond to incidents
- Keep improving

### Data Architecture
- System design at a high level
- Choosing technology by trade-offs
- Planning for scale
- Controlling cost

### Orchestration
- Schedule jobs and workflows
- Manage dependencies: job B runs after job A
- Retry on failure, handle errors
- Common tools: Apache Airflow, Prefect, Dagster

### Software Engineering
- Write clean, modular, testable code
- CI/CD for pipelines
- Version control with Git
- Code review

---

## Summary: Quick Reference

| Concept | Key takeaway |
|:---|:---|
| **Data engineering** | Building systems that collect, store and prepare data |
| **Lifecycle** | Generation -> Ingestion -> Storage -> Transformation -> Serving |
| **Data modeling** | Designing entities, attributes and relationships (ERD) |
| **SQL vs NoSQL** | Structured relationships and strong guarantees vs flexible models that scale out |
| **OLTP** | Many small transactions, row-based, current state |
| **OLAP** | Big analytical reads, column-based, historical |
| **ETL** | Transform before loading |
| **ELT** | Load first, transform inside the warehouse |
| **Undercurrents** | Security, data management, DataOps, architecture, orchestration, software engineering |

---

## ✅ Check Yourself

1. Name the five lifecycle stages and one tool for each.
2. Why is a column store faster for `SUM(Payment)` but slower for fetching one full customer record?
3. Analysts' reports are slowing down the shop's application database. Which idea from this lesson explains it, and what is the fix?
4. In your own words, what is the difference between ETL and ELT?
5. **Practice:** sketch the ERD for `bookstore_db` from Module 2 (authors, books, customers, orders, order_items, reviews). Mark every primary key and foreign key.

<details>
<summary>Answers</summary>

1. Generation (PostgreSQL), ingestion (Kafka), storage (S3), transformation (Spark or dbt), serving (a BI dashboard). Other tools are fine if they fit the stage.
2. A sum reads one column block and skips the rest, and similar values compress well. A full record needs one value from every column block.
3. OLTP and OLAP workloads differ, and heavy analytical scans compete with the application's small fast transactions. Copy the data into a separate analytical system and report from there.
4. ETL transforms data before it is loaded into the warehouse. ELT loads raw data first and transforms it inside the warehouse.
5. Compare with the schema you built in Module 2. `order_items` should connect orders and books, and `books` should reference `authors`.

</details>

**Next:** `02_Data_Architecture_101.md`

---

*End of Part 1: Fundamentals of Data Engineering*