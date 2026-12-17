# Data Architecture 101

---

## 1. What Is Data Architecture?

### The Definition

Reis and Housley, in *Fundamentals of Data Engineering*, describe data architecture as the design of systems that support an organization's changing data needs, through flexible, reversible decisions made by weighing trade-offs.

Three ideas sit inside that sentence:

- **Systems that support needs:** the design serves the business, not the other way round.
- **Changing needs:** what is right today will need to change.
- **Reversible decisions and trade-offs:** every choice gives something up. Prefer choices you can undo.

### The Blueprint Analogy

Before building a house, an architect draws a blueprint: foundation, floor plans, stairs, rooms. Nobody lays bricks first and decides where the kitchen goes later.

Data architecture is the same exercise for data. Instead of rooms, you decide:

- Where data is stored
- Which tools process it
- How data flows between them
- How people and applications get access
- How it is secured and monitored

### Key Terms

| Term | Meaning |
|:---|:---|
| **Trade-off** | What you gain versus what you give up when you pick a technology |
| **Data assets** | All the data an organization owns: structured, unstructured, raw, processed |
| **Blueprint** | A diagram of how data flows through the system |
| **Requirements** | What the business needs the system to do, and how well |
| **Scalability** | Handling more data or users without a redesign |
| **Loose coupling** | Components that depend on each other as little as possible, so one can be replaced alone |

---

## 2. Two Sides of Data Architecture

Data architecture has a business side and a technical side. You need both.

```mermaid
flowchart LR
    subgraph O["Operational architecture: WHAT and WHY"]
        o1["Business goals"]
        o2["Stakeholder requirements"]
        o3["Business impact"]
    end
    subgraph T["Technical architecture: HOW"]
        t1["Tools and technologies"]
        t2["Data flow design"]
        t3["Scalability, security, governance"]
    end
    O --> T
```

**Operational architecture** is what the business needs the data system to do, and why. It answers questions such as:
- "What is the impact of product category XYZ?"
- "Why are shipments delayed?"
- "How do we keep third-party vendor data trustworthy?"

**Technical architecture** is how the system does it. It answers:
- "How do we ingest data from several sources?"
- "How do we store and transform it?"
- "What happens during a sudden spike in orders?"

---

## 3. Operational Architecture: Start From the Business

Operational architecture keeps your technical choices tied to real goals.

### Three Principles

**1. Start with the end in mind.** Begin with the business problem. Before choosing between Snowflake and Redshift, ask what you are trying to achieve.

**2. Iterate and evolve.** Product lines, markets and customers change, so the architecture must be able to change too. Build for today's needs and leave room to grow.

**3. Focus on impact.** Every part of the system should connect to a measurable result: happier customers, lower cost, faster decisions, more revenue.

> **Key insight:** If you cannot name the business result a pipeline serves, ask whether to build it.

### Turn Requirements Into Decisions

Asking the right questions up front shapes the technical design:

| Ask | Why it matters | Decision it drives |
|:---|:---|:---|
| How fresh must the data be? | Waiting has a cost | Batch or streaming (lesson 04) |
| How much data, and how fast does it grow? | Volume changes what is practical | One database, a warehouse, or a lake |
| Who queries it, and how? | Workloads differ | Warehouse, BI tool, or an API |
| How correct must it be? | Wrong data has a cost | Validation, fail or warn (lesson 05) |
| Who may see which fields? | Privacy and law | Access control, masking |
| What does downtime cost? | Reliability is expensive | Redundancy, monitoring, retries |

---

## 4. Technical Architecture: The Building Blocks

Technical architecture is the how: the technologies and methods that deliver the requirements.

> **Note:** There are thousands of data tools. You never need most of them. Pick what solves your problem.

### Principles for Good Technical Architecture

#### 1. Keep It Simple

> Complexity is often the enemy of effectiveness.

Simple systems are easier to maintain, debug, scale and hand to a new teammate. You do not need Apache Spark for 10,000 rows. A short Python script or a SQL query may be all you need.

#### 2. Choose the Right Tool for the Job

There is no one-size-fits-all solution. Weigh data volume and speed, structure, query patterns (OLTP or OLAP), team skills, budget and integration with what exists.

These are rules of thumb, not hard limits:

```mermaid
flowchart TB
    Q1{"Data fits on one machine<br/>(say under 100 GB)<br/>and queries are modest?"} -->|Yes| A["PostgreSQL or a small warehouse"]
    Q1 -->|No| Q2{"Mostly structured data<br/>and analytical queries?"}
    Q2 -->|Yes| B["Cloud warehouse<br/>Snowflake, BigQuery, Redshift"]
    Q2 -->|"No: files, logs, images"| C["Data lake on object storage"]
    A --> Q3{"Must results be<br/>fresh within seconds?"}
    B --> Q3
    C --> Q3
    Q3 -->|Yes| D["Add streaming<br/>Kafka plus Flink or Spark Streaming"]
    Q3 -->|No| E["Stay with batch"]
```

**Build or buy?** Build what makes your business different. Buy or use managed services for common needs, such as loading data from popular SaaS tools. Count the whole cost: engineer time and upkeep, not only the license price.

#### 3. Build for Scale and Flexibility

Even if you are small now, choose technologies that can grow:

- Prefer tools that **scale out** (add more machines) over only **scaling up** (a bigger machine)
- Keep components modular
- Start small, but make growth easy

#### 4. Plan for Failure

Disks fail, networks drop, and upstream data arrives broken. Design for it:

- Retry failed steps, and make loads **idempotent**, so a retry causes no duplicates (lesson 04)
- Alert on failures, so people hear about them before users do
- Keep raw data, so you can reprocess after a bug

#### 5. Loose Coupling

Let components talk through simple, stable interfaces: files in storage, a table, a message topic. Then you can swap one component without rewriting the rest. Landing raw data in storage between stages is a cheap way to get this.

#### 6. Automate and Orchestrate

Do not check by hand whether a pipeline ran. Automate ingestion, transformation, quality checks, alerting and monitoring. An orchestrator such as Airflow schedules the work, handles dependencies and retries, and notifies you.

```
Instead of checking each morning whether the job ran:
    → An orchestrator schedules and monitors it
    → Slack or email alerts fire on failure
    → Retries run automatically
```

#### 7. Security and Governance From Day One

- Encrypt data in transit and at rest
- Use role-based access control (RBAC): people get the access their role needs, and nothing more
- Mask sensitive fields such as card numbers
- Follow the regulations that apply (GDPR, HIPAA, CCPA, SOX)
- Track lineage (where data came from), quality and ownership

#### 8. Treat Cost as a Design Input

Cloud bills are a design outcome. Estimate cost before you build, set budgets and alerts, and shut down idle compute. This habit is often called **FinOps**.

### One-Way and Two-Way Doors

Not every decision deserves the same care. Borrowing an idea from Amazon:

| Door | Examples | How to decide |
|:---|:---|:---|
| **Two-way** (cheap to undo) | Picking a BI tool, trying a new orchestrator, naming a table | Decide quickly and learn |
| **One-way** (hard to undo) | Choosing a cloud provider, the core data model many systems depend on, a public data contract | Slow down and weigh the trade-offs |

Spend your analysis time on one-way doors.

---

## 5. Example: Architecture for an E-Commerce Platform

Let's apply everything to a realistic case.

### Step 1: Define the Business Needs (Operational)

| Business goal | Specific requirements |
|:---|:---|
| **Customer experience** | Improve navigation, personalize recommendations, support customers better |
| **Operational efficiency** | Manage inventory, speed up order processing, cut shipping costs |
| **Marketing insight** | Understand customer behavior, tune campaigns, improve product placement |
| **Vendor management** | Exchange data with vendors, keep products available, optimize pricing |
| **Compliance and security** | Protect customer data, comply with GDPR and CCPA |

### Step 2: Design the Technical Architecture

#### Layer 1: Ingestion

![Data Ingestion with Apache Kafka](./assets/image-4.png)

**Purpose:** collect data from many sources.

- **Sources:** website events, server logs, vendor systems, inventory, customer support
- **Typical tools:** Apache Kafka or Amazon Kinesis for event streams; managed connectors such as Fivetran or Airbyte for databases and SaaS tools; file drops for vendors

#### Layer 2: Storage

![Data Storage Layer - Data Lake & Warehouse](./assets/image-5.png)

**Purpose:** keep data where it can be found and queried.

| Storage type | Purpose | Examples |
|:---|:---|:---|
| **Data lake** | Raw data in any format | Amazon S3, Google Cloud Storage, Azure Blob |
| **Data warehouse** | Structured, fast analytical queries | Snowflake, BigQuery, Redshift |
| **Lakehouse** | Lake storage with warehouse-style tables | Delta Lake, Apache Iceberg, Hudi |

Lesson 03 explains these in depth.

#### Layer 3: Processing and Transformation

![Data Processing with Apache Spark](./assets/image-6.png)

**Purpose:** clean, validate and reshape raw data.

| Type | Tools | Use |
|:---|:---|:---|
| **Batch** | Apache Spark, AWS Glue, dbt | Large scheduled jobs |
| **Real-time** | Apache Flink, Spark Structured Streaming, Kafka Streams | Low-latency processing |
| **Small scale** | Python (pandas), SQL | Datasets under about a million rows |

Typical steps: remove duplicates and NULLs, standardize formats, validate, enrich, aggregate.

#### Layer 4: Analysis and Business Intelligence

**Purpose:** turn data into decisions.

| Function | Tools | Example question |
|:---|:---|:---|
| **Dashboards** | Tableau, Power BI, Looker | "Which products sell best?" |
| **Predictive analytics** | scikit-learn, TensorFlow, PyTorch | "What will revenue be next quarter?" |
| **Ad hoc analysis** | Jupyter, SQL tools | "Why are shipments delayed?" |

#### Layer 5: Security and Compliance

**Purpose:** protect data and follow the law.

- Regulations: GDPR, CCPA, HIPAA, SOX
- Access: role-based access and multi-factor authentication
- Encryption: TLS in transit, AES-256 at rest
- Auditing: who accessed what and when
- Masking of sensitive fields

Build these checks into the pipelines, not around them.

#### Layer 6: Integration and APIs

**Purpose:** exchange data with other systems.

- **REST APIs:** simple, flexible integration
- **GraphQL:** one query that pulls from several sources
- **Webhooks:** event-driven exchange
- **Message queues:** reliable, asynchronous communication

### Step 3: The Final Architecture

![Final E-Commerce Data Architecture](./assets/image-7.png)

```mermaid
flowchart TB
    SRC["Sources: web, mobile, IoT, logs, vendors"] --> ING["Ingestion<br/>Kafka or Kinesis"]
    ING --> LAKE["Data lake<br/>S3 or GCS"] --> TR["Transform<br/>Spark or Glue"] --> WH["Warehouse<br/>Snowflake or BigQuery"]
    WH --> BI["BI dashboards"]
    WH --> ML["ML models"]
    WH --> ADH["Ad hoc queries"]
    BI --> U["Users: analysts and the business"]
    ML --> U
    ADH --> U
```

### Start Small, Grow When Needed

That architecture suits a large platform. A small shop should not begin there. Compare:

```mermaid
flowchart LR
    subgraph Day1["Day 1: a small shop"]
        d1["PostgreSQL<br/>orders database"] --> d2["Nightly incremental job<br/>Python and SQL"] --> d3["Analytics tables<br/>same or small warehouse"] --> d4["Dashboard"]
    end
```

Add pieces only when a real problem appears:

| Add this | When |
|:---|:---|
| **A separate warehouse** | Reports slow down the application database, or data outgrows one machine |
| **A data lake** | You must keep raw files, logs or images cheaply |
| **Kafka and streaming** | Waiting for the nightly job costs money, such as fraud checks or live inventory |
| **Spark** | Data no longer fits in one machine's memory or jobs take too long |
| **An orchestrator** | Jobs have dependencies, or you have more than a few |

Your `bookstore_db` from Module 2 is an architecture of one box. Growing it is the same process.

---

## 6. Key Takeaways

### Principles

| Principle | In practice |
|:---|:---|
| **Start with the business** | Name the result a pipeline serves |
| **Keep it simple** | Choose the simplest thing that meets the requirement |
| **Right tool for the job** | Decide from your constraints, not from trends |
| **Plan for failure** | Retries, idempotent loads, alerts, raw data kept |
| **Loose coupling** | Swap one component without rewriting the rest |
| **Reversible decisions** | Be careful with one-way doors, quick with two-way doors |
| **Plan for scale** | Know the next step, but don't build it yet |
| **Automate** | Fewer manual steps means fewer errors |
| **Security first** | Build it in from day one |
| **Watch the cost** | Treat spend as part of the design |

### The Architecture Mindset

```mermaid
flowchart TB
    A["1. Start with business goals"] --> B["2. Define operational requirements (WHAT)"]
    B --> C["3. Design technical architecture (HOW)"] --> D["4. Choose technologies from the requirements"]
    D --> E["5. Build, test, iterate"] --> F["6. Monitor and evolve"]
    F -.-> A
```

---

## ⚠️ Common Mistakes

| Mistake | Better approach |
|:---|:---|
| Choosing technology first | Start with the business need |
| Over-engineering on day one | Start simple, add pieces when a problem appears |
| Copying a big company's architecture | Their scale and team are not yours |
| Ignoring growth | Know the next step, even if you don't build it |
| No documentation | Keep the blueprint current |
| No monitoring | Build observability in from the start |
| Security as an afterthought | Put it in every layer |

---

## Summary: Quick Reference

| Component | Purpose | Example tools | Consider |
|:---|:---|:---|:---|
| **Ingestion** | Collect data from sources | Kafka, Kinesis, Fivetran, Airbyte | Batch or streaming |
| **Storage** | Lake and warehouse | S3, Snowflake, BigQuery | Structured or unstructured |
| **Transformation** | Clean and enrich | Spark, AWS Glue, dbt | Batch or streaming |
| **Analysis** | Generate insight | Tableau, Power BI, scikit-learn | Dashboards or ML |
| **Security** | Protect data | IAM, KMS, data masking | Encryption, access control |
| **Integration** | Connect systems | APIs, webhooks | Request-driven or event-driven |
| **Orchestration** | Schedule workflows | Airflow, Prefect, Dagster | Dependencies, retries |

---

## 🧠 Rule of Thumb

> Start from the business need, build the simplest thing that meets it, and make every decision as reversible as you can.

## 🧩 Concepts Introduced

Data architecture · operational vs technical architecture · trade-off · scalability · loose coupling · build vs buy · plan for failure · FinOps · one-way and two-way doors

---

## ✅ Check Yourself

1. Explain operational and technical architecture in one sentence each. Which of these questions belongs to which: "How fresh must the report be?" and "Which tool loads the data?"
2. A team receives one 50,000-row CSV every day and wants a dashboard. What would you propose, and why not Kafka plus Spark?
3. Name two one-way door decisions in the e-commerce example.
4. On the final architecture diagram, point to the five lifecycle stages from lesson 01.
5. **Practice:** for a "daily sales dashboard" on `bookstore_db`, answer the six requirement questions from section 3, then sketch the Day-1 architecture.

<details>
<summary>Answers</summary>

1. Operational: what the business needs and why. Technical: how tools and systems deliver it. "How fresh must the report be?" is operational. "Which tool loads the data?" is technical.
2. A scheduled Python or SQL job loading into PostgreSQL or a small warehouse, feeding a BI tool. Kafka and Spark add cost and complexity that the data volume does not justify.
3. Choosing the cloud provider, and the core data model that many systems depend on. A BI tool is easier to swap.
4. The sources are generation, Kafka is ingestion, the lake is storage, Spark or Glue is transformation, and the warehouse with dashboards, ML and ad hoc queries is serving.
5. Freshness: daily is enough. Volume: tiny. Users: a few analysts. Correctness: totals must match the orders table. Access: sales data, no customer emails. Downtime: a missed morning refresh is tolerable. Architecture: `bookstore_db` → a nightly job → summary tables → a dashboard.

</details>

**Next:** `03_Warehousing_and_Dimensional_Modeling.md`

---

*End of Part 2: Data Architecture 101*