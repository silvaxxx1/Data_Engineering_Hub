# Cloud for Data Engineering

> *Last reviewed: December 2026. Product names, prices and company strategies change often; confirm details in the provider's documentation.*

---

## 1. Why Cloud Computing for Data Engineering?

**Cloud computing** means renting computing resources, storage and services over the internet instead of buying and running your own hardware. For data engineering that changes everything: you can create a cluster for a one-hour job, store petabytes without buying disks, and pay only for what you use.

### Benefits

| Benefit | What it means |
|:---|:---|
| **Pay-as-you-go** | No upfront hardware cost; you pay for what you use |
| **Elastic scaling** | Add or remove capacity as demand changes |
| **Availability** | Providers run many data centers with redundancy |
| **Built-in security features** | Encryption, identity controls, compliance certifications |
| **Choice** | A large catalog of ready-made services |
| **Global reach** | Teams and data in many regions |

### Before the Cloud

```mermaid
flowchart LR
    O["On-premise data center"] --> a["High upfront cost"]
    O --> b["Manual maintenance and upgrades"]
    O --> c["Outages and hardware failures"]
    O --> d["Slow to scale"]
    O --> e["Hard disaster recovery"]
    O --> f["Runs 24/7 even for small jobs"]
```

With cloud you can rent resources for a specific workload, stop paying when you don't need them, scale automatically, and spend more time on code than on machines.

> **The trade-off:** the cloud does not remove cost or risk. It changes them. Bills can grow quickly when nobody is watching, and mistakes in configuration can expose data. Sections 3 and 4 cover both.

---

## 2. Cloud Service Models

Cloud services are grouped by how much the provider manages for you.

| Layer | On-premise | IaaS | PaaS | SaaS |
|:---|:---:|:---:|:---:|:---:|
| Application code | You | You | You | Provider |
| Your data | You | You | You | You |
| Runtime and OS | You | You | Provider | Provider |
| Servers, storage, network | You | Provider | Provider | Provider |

### Infrastructure as a Service (IaaS)

Virtual machines, storage and networks over the internet. You manage the operating system, applications and data; the provider manages the hardware. Maximum control.

- **Examples:** AWS EC2, Google Compute Engine, Azure Virtual Machines
- **Typical use:** custom applications, self-run data clusters

### Platform as a Service (PaaS)

A platform for building and running applications without managing the servers underneath. The provider handles the runtime, scaling and maintenance; you manage the code and data.

- **Examples:** AWS Elastic Beanstalk, Google App Engine, Azure App Service
- **Typical use:** web applications, API backends, microservices

### Software as a Service (SaaS)

Finished software delivered through a browser. The provider manages everything except your data and configuration.

- **Examples:** Google Workspace, Microsoft 365, Salesforce
- **Typical use:** email, collaboration, CRM

### Two More Terms You Will Meet

- **Serverless:** you run code or queries without managing any servers, and you pay per use. Examples: AWS Lambda, Amazon Athena, Google BigQuery.
- **Managed service:** the provider runs a familiar product for you. Running Kafka yourself on virtual machines is *self-managed*. Amazon MSK is *managed* Kafka.

For data engineers, managed and serverless services often mean fewer 3 a.m. pages and a bigger bill per unit. That is a trade-off to weigh, not an obvious win.

---

## 3. Responsibility, Security and Cost

### The Shared Responsibility Model

The provider secures the cloud itself: buildings, hardware and the base services. **You** secure what you put in it: who has access, how services are configured, how data is encrypted. A common cause of cloud data leaks is a misconfigured permission, such as a public storage bucket, not a break-in at the provider.

### Identity and Access (IAM)

Every provider has an identity and access management service. The basics:

- **Least privilege:** give each person or service only the permissions it needs
- **Roles instead of shared passwords:** services assume a role with temporary credentials
- **No long-lived keys in code**, and never use the account's root credentials day to day
- **Audit logs:** record who did what

Lesson 05 covers governance and personal data in more depth.

### Regions and Availability Zones

- A **region** is a geographic area where a provider runs data centers.
- An **availability zone (AZ)** is an isolated data center, or group of them, inside a region.

Spreading a service across zones keeps it running if one fails. Choosing a region also matters for **latency**, **price**, and **data residency** laws that may require data to stay within a country or bloc.

### Cost Basics

You pay for **storage**, **compute** and **data transfer**. Moving data *out* of a provider, or between regions (egress), is often charged. Habits that save money:

| Habit | Why |
|:---|:---|
| Shut down idle clusters and use autoscaling | Idle compute is the most common waste |
| Set budgets and alerts | You hear about a runaway bill early |
| Use storage tiers and lifecycle rules | Old data moves to cheaper storage |
| Prefer columnar formats such as Parquet | Queries read less data, and some services charge per data scanned |
| Choose serverless for spiky workloads | You don't pay while nothing runs |
| Tag resources by team or project | You can see who spends what |

Treating cost as a design input is often called **FinOps**.

---

## 4. The Three Major Providers

### Overview

| | AWS | Azure | GCP |
|:---|:---|:---|:---|
| **Market position** | Largest share | Second | Third |
| **Often chosen for** | Breadth of services, startups | Microsoft-centric enterprises | Analytics and AI/ML |
| **Warehouse** | Redshift | Synapse Analytics, Fabric | BigQuery |

### Which Should You Learn?

Pick the one your target employers use. If you don't know yet, AWS has the largest market share and community, Azure is strong where Microsoft products dominate, and GCP is known for BigQuery. The concepts transfer, and most companies use more than one cloud for some purpose.

### Equivalent Services

The same job has a different name on each cloud:

| Job | AWS | Azure | GCP |
|:---|:---|:---|:---|
| **Object storage** | S3 | Blob Storage, ADLS Gen2 | Cloud Storage |
| **Data warehouse** | Redshift | Synapse Analytics (Fabric is the newer platform) | BigQuery |
| **Managed Spark and Hadoop** | EMR | Databricks, HDInsight | Dataproc |
| **Serverless ETL and processing** | Glue | Data Factory | Dataflow, Data Fusion |
| **Streaming and messaging** | Kinesis, MSK | Event Hubs | Pub/Sub, Managed Service for Apache Kafka |
| **Serverless functions** | Lambda | Functions | Cloud Functions (Cloud Run functions) |
| **Managed relational database** | RDS | SQL Database | Cloud SQL |
| **Query data in the lake with SQL** | Athena | Synapse serverless SQL | BigQuery external tables |
| **Orchestration** | MWAA, Step Functions | Data Factory | Cloud Composer |
| **BI** | QuickSight | Power BI | Looker |

> **Azure note:** Microsoft's stated direction is Microsoft Fabric, an all-in-one data platform, with Synapse still supported. Check the current status before starting a new Synapse project.

---

## 5. AWS Services for Data Engineering

![AWS Data Engineering Services](./assets/Screenshot%20from%202026-08-28%2016-03-58.png)

| Area | Service | Purpose |
|:---|:---|:---|
| **Storage** | S3 | Object storage for data lakes |
| | EBS | Block storage attached to a virtual machine |
| | EFS | Shared file storage |
| **Compute** | EC2 | Virtual machines |
| | Lambda | Serverless functions for event-driven tasks |
| | EMR | Managed Spark and Hadoop clusters |
| **Processing** | Glue | Serverless ETL and Spark jobs |
| | Kinesis | Real-time streaming |
| | MSK | Managed Apache Kafka |
| **Warehouse and analytics** | Redshift | Data warehouse |
| | Athena | Serverless SQL over files in S3 |
| | QuickSight | BI and dashboards |
| **Databases** | RDS | Managed relational databases |
| | DynamoDB | Key-value and document NoSQL |
| | ElastiCache | In-memory caching (Redis, Memcached) |
| **Messaging and APIs** | SNS, SQS | Publish-subscribe and queues |
| | API Gateway | Create and manage APIs |
| **Security** | IAM | Identity and access control |

---

## 6. Case Study: Dream11 on AWS

![Dream11 Data Architecture on AWS](./assets/image-17.png)

Dream11, an Indian fantasy sports platform, has described a data architecture on AWS. *This section follows the architecture diagram above. Add its source and date here, because company architectures change over time and the details below come from that diagram, not from current documentation.*

Reading it through the lifecycle from lesson 01:

```mermaid
flowchart LR
    A["Android app"] --> K
    B["iOS app"] --> K
    W["Web"] --> K
    M["MySQL"] --> K
    C["Cassandra"] --> K
    K["Apache Kafka<br/>real-time ingestion"] --> S3["Amazon S3<br/>data lake: raw, Parquet, JSON, CSV"]
    S3 --> SP["Apache Spark on EMR<br/>batch ETL"] --> RS["Amazon Redshift<br/>warehouse"] --> LK["Looker and BI tools"]
    K --> FL["Apache Flink<br/>streaming"] --> ES["Elasticsearch<br/>real-time analysis"]
    S3 --> AT["Amazon Athena<br/>ad hoc queries"] --> JN["Jupyter notebooks<br/>data science and ML"]
```

| Lifecycle stage | Implementation in the diagram |
|:---|:---|
| **Generation** | Android and iOS apps, MySQL, Cassandra, third-party vendors |
| **Ingestion** | Apache Kafka (real-time streaming) |
| **Storage** | Amazon S3 (data lake) |
| **Batch processing** | Apache Spark on EMR, loading Redshift |
| **Real-time processing** | Apache Flink |
| **Structured serving** | Amazon Redshift |
| **Ad hoc analysis** | Amazon Athena |
| **Visualization** | Looker and BI tools |
| **Data science** | Jupyter notebooks |

> **The lesson:** every architecture follows the lifecycle: generation, ingestion, storage, transformation, serving. The tools change; the shape stays. Notice also that this is a company with huge traffic spikes. Your architecture should match *your* scale (lesson 02).

---

## 7. GCP and Azure Data Pipelines

The same shape, with each provider's services.

### GCP

```mermaid
flowchart LR
    CS["Cloud Storage<br/>data lake"] --> PS["Pub/Sub<br/>ingest"] --> DF["Dataflow<br/>processing"] --> BQ["BigQuery<br/>data warehouse"]
    BQ --> L["Looker (BI)"]
    BQ --> J["Jupyter (data science)"]
    BQ --> A["Apps"]
```

**Why BigQuery is distinctive:**
- Serverless: no cluster to manage
- Storage and compute are separate
- Scales to petabytes
- Built-in machine learning (BigQuery ML)

### Azure

```mermaid
flowchart LR
    L["ADLS<br/>data lake"] --> DF["Data Factory<br/>ETL"] --> DB["Databricks<br/>processing"] --> SY["Synapse Analytics<br/>data warehouse"]
    SY --> P["Power BI"]
    SY --> ML["Azure ML"]
    SY --> A["Apps"]
```

| Azure service | Purpose |
|:---|:---|
| **Azure Databricks** | Managed Apache Spark |
| **Azure Data Factory** | ETL and orchestration |
| **Azure Synapse Analytics** | Warehouse and analytics |
| **Azure Data Lake Storage (ADLS)** | Scalable lake storage |
| **Microsoft Fabric** | All-in-one data platform; Microsoft's stated direction |

---

## 8. The Modern Data Stack

The **modern data stack** is a set of specialised, mostly cloud-based tools that each do one job, built around **ELT**: load raw data into a cloud warehouse first, then transform it there with SQL.

![Modern Data Stack](./assets/Screenshot%20from%202026-08-28%2016-32-22.png)

```mermaid
flowchart TB
    subgraph ETL["Traditional: ETL"]
        e1["Extract<br/>sources"] --> e2["Transform<br/>staging area"] --> e3["Load<br/>warehouse"]
    end
    subgraph ELT["Modern: ELT"]
        l1["Extract<br/>sources"] --> l2["Load<br/>warehouse"] --> l3["Transform<br/>inside the warehouse"]
    end
```

(Lesson 03 compares ETL and ELT in full.)

| Layer | Example tools | Purpose |
|:---|:---|:---|
| **Ingestion** | Fivetran, Airbyte, Stitch | Connect to sources and load data |
| **Storage** | Snowflake, BigQuery, Redshift | Warehouse or lakehouse |
| **Transformation** | dbt | Transform in the warehouse with tested SQL |
| **Orchestration** | Airflow, Dagster, Prefect | Schedule and manage workflows (lesson 06) |
| **BI** | Looker, Tableau, Power BI | Dashboards and reporting |
| **Reverse ETL** | Hightouch, Census | Send warehouse data back into operational tools |

> **Note (2026):** The stack is consolidating. Fivetran acquired Census (reverse ETL) in 2025 and completed a merger with dbt Labs in June 2026. The concepts here still apply, but expect the vendor map to keep shifting.

### Ideas Worth Knowing

- **Extract and load first:** faster time to a first result, and raw data stays available.
- **dbt:** transformations written as SQL, with version control, tests and documentation.
- **Reverse ETL:** closing the loop by sending customer segments and metrics back to marketing and sales tools.
- **Lakehouse:** a lake with a table format that adds transactions and warehouse-style SQL (lesson 03).

---

## 9. Multi-Cloud and Hybrid

Many companies use more than one provider, or combine cloud with their own data centers (*hybrid*).

```mermaid
flowchart LR
    subgraph AWS
        s3["S3<br/>data lake"]
    end
    subgraph GCP
        bq["BigQuery<br/>warehouse"]
    end
    subgraph Azure
        dbx["Databricks<br/>processing"]
    end
```

Each provider has strengths, so you can choose the best one for each component. But multi-cloud has real costs: more skills to maintain, more security surface, and egress charges every time data crosses a provider boundary. Companies often end up multi-cloud through acquisitions or team preferences, not by design.

---

## Summary: Quick Reference

| Concept | Key points |
|:---|:---|
| **Why cloud** | Pay-as-you-go, elastic scaling, no upfront hardware, global reach |
| **Service models** | IaaS (infrastructure), PaaS (platform), SaaS (software) |
| **Serverless and managed** | Less operations work, pay per use or per unit |
| **Shared responsibility** | Provider secures the cloud; you secure what you put in it |
| **Cost** | Storage + compute + transfer; watch idle compute and egress |
| **AWS** | S3, Redshift, Glue and EMR, Kinesis and MSK, Athena |
| **GCP** | Cloud Storage, BigQuery, Dataflow, Pub/Sub |
| **Azure** | ADLS, Synapse and Fabric, Databricks, Event Hubs |
| **Modern data stack** | ELT, dbt, reverse ETL; a consolidating vendor landscape |
| **Fundamental rule** | Every architecture follows the lifecycle |

---

## ⚠️ Common Mistakes

- **Leaving clusters running.** Idle compute is the most common waste.
- **Public storage buckets.** The classic cause of cloud data leaks.
- **Ignoring egress.** Moving data between regions or clouds can cost more than storing it.
- **Over-using managed services before you need them,** or under-using them when your team is small. Weigh cost against operations effort.
- **Copying a large company's architecture.** Their scale and team are not yours.
- **Treating vendor names as knowledge.** Learn the job each service does; the names change.

## 🧠 Rule of Thumb

> Learn the job each service does, not just its name. Then you can read any cloud's architecture.

## 🧩 Concepts Introduced

Cloud · IaaS, PaaS, SaaS · serverless · managed service · shared responsibility · IAM and least privilege · region and availability zone · egress · FinOps · modern data stack · reverse ETL · multi-cloud

---

## ✅ Check Yourself

1. Classify EC2, Salesforce and Google App Engine as IaaS, PaaS or SaaS.
2. Who is responsible for a public S3 bucket that exposes customer data: the provider or you?
3. Map the Dream11 pipeline (Kafka, S3, Spark on EMR, Redshift, Athena) to Azure or GCP services.
4. Why can moving data between clouds be expensive?
5. Name two ways to cut the cost of a Spark cluster.
6. **Practice:** take the e-commerce architecture from lesson 02 and replace each component with the equivalent service on one cloud of your choice, using the equivalence table. Note one place where serverless would help and one where it might cost more.

<details>
<summary>Answers</summary>

1. EC2 is IaaS, Google App Engine is PaaS, Salesforce is SaaS.
2. You. Configuration of access is the customer's side of the shared responsibility model.
3. On GCP, for example: Pub/Sub or Managed Service for Apache Kafka, Cloud Storage, Dataproc or Dataflow, BigQuery, and BigQuery external tables for ad hoc queries. On Azure: Event Hubs, ADLS, Databricks, Synapse, and Synapse serverless SQL.
4. Providers usually charge for data leaving their network (egress).
5. Shut it down when idle, use autoscaling, and pick the right instance size. Using spot or preemptible capacity for fault-tolerant jobs is another.
6. Your answer depends on the cloud. Serverless helps with spiky or occasional jobs (for example Athena or Lambda). It can cost more for constant, heavy workloads, where a provisioned cluster is cheaper per unit.

</details>

**Next:** `08_Skills_and_Tooling.md`

---

*End of Part 7: Cloud for Data Engineering*