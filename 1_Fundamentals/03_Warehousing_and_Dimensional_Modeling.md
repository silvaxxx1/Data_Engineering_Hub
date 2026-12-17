# Data Warehousing and Dimensional Modeling

---

## 1. The Data Warehouse

### What Is a Data Warehouse?

A **data warehouse** is a central store of structured, cleaned data from many sources, built for analysis rather than for running an application. It is designed for analytical (OLAP) workloads, the opposite of the transactional (OLTP) systems from lesson 01.

The classic description, from Bill Inmon, gives a warehouse four properties:

| Property | Meaning |
|:---|:---|
| **Subject-oriented** | Organized around business subjects (sales, customers), not applications |
| **Integrated** | Data from different sources is made consistent |
| **Time-variant** | Keeps history, so you can compare over time |
| **Non-volatile** | Data is added, not edited in place |

### Architecture

![Data Warehouse Architecture](./assets/image-8.png)

```mermaid
flowchart LR
    S["Sources<br/>APIs, RDBMS, websites, IoT"] --> P["ETL or ELT pipeline"] --> W["Data warehouse<br/>structured, queryable, historical"]
```

Data reaches the warehouse through ETL or ELT pipelines, and analysts query it with SQL.

---

## 2. ETL vs ELT

ETL and ELT are two orders of the same three steps. This is the one lesson that compares them in full.

![ETL vs ELT Comparison](./assets/image-9.png)

```mermaid
flowchart TB
    subgraph ETL["ETL: transform before loading"]
        e1["Extract<br/>sources"] --> e2["Transform<br/>staging area"] --> e3["Load<br/>warehouse"]
    end
    subgraph ELT["ELT: transform after loading"]
        l1["Extract<br/>sources"] --> l2["Load<br/>raw data into warehouse"] --> l3["Transform<br/>inside the warehouse"]
    end
```

### ETL (Extract, Transform, Load)

1. **Extract** data from the sources
2. **Transform** it in a separate staging area: clean, join, aggregate
3. **Load** the finished result into the warehouse

**Strengths**
- Only clean, modeled data reaches the warehouse
- Sensitive fields can be removed or masked before they land
- Suits targets that cannot run heavy transformations

**Weaknesses**
- A separate transformation system to build and run
- Raw data is not kept unless you save it elsewhere, so reprocessing is harder

### ELT (Extract, Load, Transform)

1. **Extract** data from the sources
2. **Load** it as-is into the warehouse
3. **Transform** it inside the warehouse, usually with SQL

**Strengths**
- Uses the warehouse's own scalable compute
- Raw data stays available, so you can reprocess after a bug or a new requirement
- Analysts and tools such as dbt can build transformations in SQL

**Weaknesses**
- Raw data in the warehouse needs governance and access control
- Heavy transformations can raise compute costs
- Sensitive fields need handling before analysts see them

### Which to Choose?

| Situation | Lean toward |
|:---|:---|
| Cloud warehouse that scales on demand | ELT |
| You want to keep raw data and reprocess it | ELT |
| Transformations are SQL-friendly | ELT |
| Card numbers or personal data must never land in the warehouse | ETL, or mask at ingestion |
| Target system cannot run heavy processing | ETL |
| Transformation needs code SQL can't express (parsing, ML features) | ETL, or process it in Spark first |

> **Key insight:** ETL was the default when warehouse compute was fixed and expensive. With cloud warehouses that scale on demand, ELT is now the common default for analytics, and ETL remains for data that must be cleaned or masked before loading. Real platforms often mix both.

---

## 3. Dimensional Modeling

Dimensional modeling is a way of designing warehouse tables so analytical queries are simple and fast. It was popularized by Ralph Kimball. It splits data into **fact** and **dimension** tables.

### Why Not Reuse the OLTP Tables?

OLTP databases are **normalized**: split into many small tables so each fact is stored once. That protects writes, but an analytical question may need 4 or 5 joins, and row-oriented storage is not built for large aggregations.

Dimensional modeling reshapes the data for reading and aggregating.

### Fact Tables

A fact table records **measurable events**.

- Examples of measures: sales amount, quantity, revenue, profit, units ordered
- Mostly numbers, plus foreign keys to the dimension tables
- Usually the largest table in the schema

### Dimension Tables

A dimension table holds **descriptions** that give the facts context.

- Examples: product name, category, customer city, order status, date parts
- Mostly text and categories
- Much smaller than the fact table

### Grain and Keys

**Grain** is what one row of a fact table represents, for example "one row per order item". Decide it before anything else. Mixing grains in one table causes double counting: an order total repeated on every item row inflates revenue when you sum it.

| Fact table type | One row represents | Example |
|:---|:---|:---|
| **Transaction** | One event | One order item sold |
| **Periodic snapshot** | One entity per period | Account balance at month end |
| **Accumulating snapshot** | One process, updated as it progresses | An order from placed to delivered |

**Surrogate keys.** Dimension tables usually get their own integer key (`customer_key`), generated in the warehouse, instead of reusing the source system's `customer_id` (the *natural key*). Source IDs can change or collide across systems, and with SCD Type 2 (below) one customer needs several rows, so the source ID cannot be unique.

**Degenerate dimensions.** An identifier such as `order_id` is often kept directly in the fact table, because it has no attributes of its own worth a separate table.

### Fact and Dimension Together

![Fact and Dimension Tables](./assets/image-10.png)

```mermaid
erDiagram
    DIM_PRODUCT ||--o{ FACT_SALES : describes
    DIM_USER ||--o{ FACT_SALES : describes
    DIM_DATE ||--o{ FACT_SALES : describes
    FACT_SALES {
        int order_id
        int product_key FK
        int user_key FK
        int date_key FK
        int quantity
        decimal revenue
    }
    DIM_PRODUCT {
        int product_key PK
        string name
        string category
    }
    DIM_USER {
        int user_key PK
        string name
        string city
    }
    DIM_DATE {
        int date_key PK
        int year
        int month
        int quarter
    }
```

The fact table holds the numbers. Each dimension holds the descriptions you filter and group by.

### A Query on a Star

Revenue by year and category needs one fact table and two dimensions:

```sql
SELECT d.year, p.category, SUM(f.revenue) AS revenue
FROM fact_sales f
JOIN dim_date d    ON d.date_key = f.date_key
JOIN dim_product p ON p.product_key = f.product_key
GROUP BY d.year, p.category
ORDER BY d.year, revenue DESC;
```

```
 year | category | revenue
------+----------+--------
 2024 | Fiction  |   30.0
 2025 | Fiction  |   36.0
 2025 | Tech     |   30.0
```

Every question has the same shape: join facts to the dimensions you need, group by their attributes, aggregate the measures.

---

## 4. Star Schema vs Snowflake Schema

![Star vs Snowflake Schema](./assets/image-11.png)

### Star Schema

One central fact table with dimension tables attached directly. The diagram looks like a star.

- **Pros:** simple to understand, few joins, fast queries, easy to build
- **Cons:** some repeated values in dimensions (every product row repeats its category name)

### Snowflake Schema

Dimension tables are themselves normalized into sub-tables.

```mermaid
erDiagram
    FACT_SALES }o--|| DIM_PRODUCT : product_key
    DIM_PRODUCT }o--|| DIM_CATEGORY : category_key
    FACT_SALES }o--|| DIM_DATE : date_key
```

- **Pros:** less repeated data, easier to keep consistent
- **Cons:** more joins and more complex queries, harder to maintain

> **In practice:** star schemas are the usual default, because storage is cheap and simple queries are worth more than the saved space.

> **Note:** the *snowflake schema* is unrelated to *Snowflake*, the cloud data warehouse company.

---

## 5. Slowly Changing Dimensions (SCD)

Dimension values change over time: customers move, products are renamed, employees change teams. **SCD** techniques decide whether to keep the history.

![Slowly Changing Dimensions](./assets/image-12.png)

**Why it matters:** if a customer moved from New York to Miami last year and you overwrite the city, last year's New York sales now look like Miami sales.

### Type 1: Overwrite

Update the value. History is lost.

```
Before: city = New York
After:  city = New Jersey
```

```sql
UPDATE dim_customer SET city = 'New Jersey' WHERE customer_id = 42;
```

**Use for:** corrections and attributes where history does not matter, such as a phone number.

### Type 2: Keep Full History

Add a **new row** for each change and mark which row is current.

| customer_key | customer_id | city | valid_from | valid_to | is_current |
|:---|:---|:---|:---|:---|:---|
| 1 | 42 | New York | 2020-01-01 | 2024-06-01 | false |
| 2 | 42 | Miami | 2024-06-01 | NULL | true |

Ways to track the current row: a flag column, a version number, or start and end dates (usually all together).

**In SQL (PostgreSQL):**

```sql
CREATE TABLE dim_customer (
    customer_key  SERIAL PRIMARY KEY,        -- surrogate key
    customer_id   INT  NOT NULL,             -- natural key from the source
    city          TEXT NOT NULL,
    valid_from    DATE NOT NULL,
    valid_to      DATE,                      -- NULL means current
    is_current    BOOLEAN NOT NULL DEFAULT TRUE
);

-- Customer 42 moves to Miami on 2024-06-01: close the old row, add a new one
BEGIN;
UPDATE dim_customer
SET valid_to = DATE '2024-06-01', is_current = FALSE
WHERE customer_id = 42 AND is_current;

INSERT INTO dim_customer (customer_id, city, valid_from)
VALUES (42, 'Miami', DATE '2024-06-01');
COMMIT;
```

The transaction (Module 2, lesson 8) makes sure you never end up with two current rows, or none.

To see where a customer lived on a given date, filter by validity:

```sql
SELECT city FROM dim_customer
WHERE customer_id = 42
  AND DATE '2023-03-01' >= valid_from
  AND (DATE '2023-03-01' < valid_to OR valid_to IS NULL);
-- New York
```

**Use for:** anything where history matters: addresses, prices, employee roles.

### Type 3: Keep Limited History

Add a column for the **previous** value. Only one step of history is kept.

```
Before: current_city = New York, previous_city = NULL
After:  current_city = New Jersey, previous_city = New York
```

**Use for:** when you only ever need "current and previous", such as a customer's current and previous plan.

### Type 6: Hybrid

Type 6 combines types 1, 2 and 3 (1 + 2 + 3 = 6). Each change creates a new row (type 2), and every row also carries the **current** value (type 1), so you can group history by either the value at the time or today's value.

| customer_key | city_at_the_time | current_city | valid_from | valid_to | is_current |
|:---|:---|:---|:---|:---|:---|
| 1 | New York | Miami | 2020-01-01 | 2024-06-01 | false |
| 2 | Miami | Miami | 2024-06-01 | NULL | true |

Row 1's `current_city` was updated to Miami when the move happened. Definitions of type 6 vary slightly between authors, so check which version a team means.

![SCD Type 6 Design](./assets/image-13.png)

### Which Type?

| Type | History kept | Cost | Typical use |
|:---|:---|:---|:---|
| **1** | None | Lowest | Corrections, unimportant attributes |
| **2** | All | More rows, more complex joins | Address, price, role |
| **3** | Previous value only | One extra column | Current vs previous plan |
| **6** | All, plus current value on every row | Most complex | Reports that need both views |

Other types exist (0 keeps the original forever, 4 uses a separate history table, 7 is another hybrid). Types 1 and 2 cover most real work.

---

## 6. Data Marts

A **data mart** is a slice of the warehouse built for one team or subject.

![Data Marts](./assets/image-14.png)

```mermaid
flowchart TB
    subgraph DW["Data warehouse"]
        a["Product dimension"]
        b["Order dimension"]
        c["User dimension"]
        d["Payment dimension"]
    end
    DW --> M["Data mart: shipping<br/>order, product, user, status, delivery date"]
    M --> R["Shipping reports and dashboards"]
```

**Why use them?**
- **Focused:** only the data and columns that team needs
- **Faster and simpler queries:** a smaller dataset to search
- **Independent:** teams can build their own reports
- **Easier access control:** share one mart, not the whole warehouse

---

## 7. The Data Lake

A **data lake** stores a large amount of data in its **original format**: structured, semi-structured and unstructured.

![Data Lake Architecture](./assets/image-15.png)

- Usually built on object storage such as Amazon S3, Azure Data Lake Storage or Google Cloud Storage
- Holds CSV, Parquet, JSON, images, logs, audio, and more
- Needs no transformation before storage

### Schema-on-Read

A warehouse uses **schema-on-write**: data must fit the table definition when it is loaded. A lake uses **schema-on-read**: you store the data first and define its structure when you read it.

```mermaid
flowchart TB
    RAW["Raw data in native format<br/>CSV, Parquet, JSON, images, logs"] --> SOR["Schema-on-read<br/>define the schema when querying"]
    SOR --> A["Data analysts"]
    SOR --> B["Data scientists"]
    SOR --> C["ML engineers"]
```

**Advantages**
- Stores any kind of data
- No schema needed up front
- Data scientists can reach raw data for ML
- Cheap storage, especially in the cloud

**Disadvantages**
- Without governance it becomes a **data swamp**: files nobody can find, trust or explain
- Plain files have no transactions, updates or deletes
- Queries over raw files can be slower than over a tuned warehouse

---

## 8. Lake vs Warehouse

| Feature | Data lake | Data warehouse |
|:---|:---|:---|
| **Data structure** | Unstructured, semi-structured, structured | Structured (modern warehouses also store semi-structured data such as JSON) |
| **Storage format** | Raw files as-is (CSV, Parquet, JSON, logs) | Managed tables with defined schemas |
| **Schema** | Schema-on-read | Schema-on-write |
| **Typical users** | Data scientists, ML engineers, data engineers | Analysts and BI users |
| **Typical uses** | Machine learning, raw archives, large-scale processing | Reporting, dashboards, historical analysis |
| **Scale and cost** | Very large, cheap storage | Terabytes to petabytes, higher cost per TB |
| **Processing** | Batch and stream, with engines like Spark | SQL engines; most support streaming ingestion |
| **Examples** | Amazon S3, Azure Data Lake, GCS | Snowflake, Redshift, BigQuery |

![Data Lake vs Data Warehouse vs Lakehouse](./assets/image-16.png)

The lines have blurred: warehouses now hold semi-structured data and enormous volumes, and lakes gain table features. That is where the next section comes from.

---

## 9. Lakehouse and the Medallion Pattern

### Lakehouse

Lakes are cheap but plain files have no transactions. Warehouses are reliable but cost more per terabyte. A **lakehouse** puts an open **table format** (Delta Lake, Apache Iceberg or Apache Hudi) on top of Parquet files in object storage. The table format adds ACID transactions, updates and deletes, schema evolution and time travel, so you get warehouse-style SQL on lake storage.

```mermaid
flowchart TB
    OS["Object storage<br/>S3, GCS, Azure Blob"] --> P["Parquet files"]
    P --> TF["Table format<br/>Delta, Iceberg, Hudi"]
    TF --> E1["Spark"]
    TF --> E2["SQL engines"]
    E1 --> OUT["BI and ML"]
    E2 --> OUT
```

### The Medallion Pattern

A common way to organize a lakehouse in layers:

```mermaid
flowchart LR
    S["Sources"] --> B["Bronze<br/>raw, as landed"] --> SL["Silver<br/>cleaned, typed, deduplicated"] --> G["Gold<br/>business-ready tables and aggregates"] --> U["BI and ML"]
```

| Layer | Contents | Typical users |
|:---|:---|:---|
| **Bronze** | Raw data exactly as it arrived | Data engineers |
| **Silver** | Cleaned, deduplicated, with proper types | Engineers, data scientists |
| **Gold** | Aggregates and marts shaped for a use case | Analysts, dashboards |

Names vary between teams. The idea is what matters: keep the raw data, clean it in steps, and serve the result. Your Spark and dbt modules are where you build these layers.

---

## Summary: Quick Reference

| Concept | Definition | Key takeaway |
|:---|:---|:---|
| **Data warehouse** | Central store of structured data for analysis | Optimized for analytics |
| **ETL** | Extract → Transform → Load | Classic; still used when data must be processed before loading |
| **ELT** | Extract → Load → Transform | Common default with cloud warehouses |
| **Fact table** | Measurable business events | Sales amount, quantity, revenue |
| **Dimension table** | Descriptive attributes | Product name, user city, date |
| **Grain** | What one fact row represents | Decide it first |
| **Surrogate key** | Warehouse-generated key | Needed for SCD Type 2 |
| **Star schema** | Fact plus directly attached dimensions | Simple, fast, the usual default |
| **Snowflake schema** | Normalized dimensions | Less repetition, more joins |
| **SCD Type 1** | Overwrite | No history |
| **SCD Type 2** | New row per change | Full history |
| **SCD Type 3** | Previous-value column | Limited history |
| **SCD Type 6** | Types 1 + 2 + 3 | History plus current value on every row |
| **Data mart** | Slice of the warehouse | Department-specific |
| **Data lake** | Raw data repository | Any data type, schema-on-read |
| **Lakehouse** | Lake plus a table format | Transactions and warehouse-style SQL on lake files |
| **Medallion** | Bronze, silver, gold layers | Keep raw data, then clean it, then serve it |

---

## ⚠️ Common Mistakes

- **Skipping the grain decision.** Mixed grains cause double counting.
- **Using source IDs as dimension keys.** They break under SCD Type 2 and when sources change.
- **Overwriting history that someone will need.** Decide per attribute whether you need type 1 or type 2.
- **Treating the lake as a dumping ground.** Without ownership, naming and documentation it becomes a swamp.
- **Snowflaking by reflex.** Start with a star.

## 🧠 Rule of Thumb

> Facts are what you measure. Dimensions are how you slice it. Decide the grain first.

## 🧩 Concepts Introduced

Data warehouse · ETL vs ELT · fact table · dimension table · grain · surrogate key · star schema · snowflake schema · slowly changing dimensions · data mart · data lake · schema-on-read · lakehouse · medallion architecture

---

## ✅ Check Yourself

1. Which would you choose, ETL or ELT, for (a) card numbers that must never reach the warehouse, and (b) a cloud warehouse transformed with dbt?
2. What is the grain of a fact table, and why decide it first?
3. A customer changes city and you must keep history. Which SCD type fits, and what are the two SQL statements?
4. Name one difference between a lake and a warehouse that is still true today.
5. What do bronze, silver and gold mean?
6. **Practice:** design a star schema from `bookstore_db` with the grain "one row per order item". List the fact table, the dimensions and their columns, then write the query for revenue per author.

<details>
<summary>Answers</summary>

1. (a) ETL, or mask the fields at ingestion, so they never land. (b) ELT: load raw data, then transform in SQL inside the warehouse.
2. The grain is what one row represents. Mixing grains causes double counting.
3. SCD Type 2: an `UPDATE` that closes the current row and an `INSERT` of the new row, inside one transaction.
4. Schema-on-read versus schema-on-write; or the cost per terabyte of raw storage.
5. Bronze is raw data, silver is cleaned and typed, gold is business-ready tables.
6. A reasonable design: `fact_order_items` (order_id, book_key, customer_key, date_key, quantity, revenue), `dim_book` (book_key, title, author_name, category), `dim_customer` (customer_key, name, city), `dim_date` (date_key, year, month). Revenue per author joins the fact table to `dim_book` and groups by `author_name`. Your column names will follow your Module 2 schema.

</details>

**Next:** `04_Batch_vs_Streaming.md`

---

*End of Part 3: Data Warehousing and Dimensional Modeling*