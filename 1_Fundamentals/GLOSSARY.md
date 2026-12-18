# Glossary

Short definitions of the terms used across Module 1. The number is the lesson where the term is explained.

| Term | Meaning | Lesson |
|:---|:---|:---|
| **ACID** | Atomic, Consistent, Isolated, Durable: the guarantees of a reliable transaction | 01 |
| **Availability zone** | An isolated data center, or group of them, inside a cloud region | 07 |
| **Backfill** | Running a workflow for past dates | 06 |
| **Batch processing** | Processing a collected chunk of data on a schedule | 04 |
| **CDC** | Change data capture: reading a database's change log to get every insert, update and delete | 01, 04 |
| **Chunking** | Splitting documents into pieces for retrieval | 09 |
| **Columnar storage** | Storing each column's values together; fast for analytics | 01 |
| **Cron** | A compact format for time-based schedules | 06 |
| **DAG** | Directed acyclic graph: tasks and their dependencies, with no loops | 06 |
| **Data contract** | An agreement between a data producer and its consumers on schema, meaning and freshness | 05 |
| **Data leakage** | Test-set information reaching training, inflating results | 09 |
| **Data lake** | Cheap storage for raw data in its original format | 03 |
| **Data lakehouse** | A lake with a table format that adds transactions and warehouse-style SQL | 03 |
| **Data mart** | A subset of a warehouse for one team or subject | 03 |
| **Data pipeline** | Automated steps that move data from where it is made to where it is used | 01 |
| **Data warehouse** | A central store of structured data built for analytics | 03 |
| **Dimension table** | Descriptive attributes: product name, customer city | 03 |
| **Egress** | Data leaving a cloud provider or region, often charged | 07 |
| **ELT** | Extract, Load, Transform: load raw data first, transform inside the warehouse | 01, 03 |
| **Embedding** | A list of numbers representing the meaning of text or other data | 09 |
| **ERD** | Entity-relationship diagram: tables and how they relate | 01 |
| **ETL** | Extract, Transform, Load: transform before loading | 01, 03 |
| **Event time** | When something happened, as opposed to when your system saw it | 04 |
| **Fact table** | Measurable events: sales, clicks. Usually the largest table | 03 |
| **FinOps** | Treating cloud cost as part of the design | 02, 07 |
| **Grain** | What one row of a fact table represents | 03 |
| **IAM** | Identity and access management: who may do what in the cloud | 07 |
| **Idempotent** | Running it twice gives the same result as once | 04 |
| **Incremental load** | Loading only new or changed data | 04 |
| **Lineage** | Where data came from and what happened to it | 05 |
| **Logical date** | The slice of data a pipeline run is responsible for, not when it executes | 06 |
| **Medallion architecture** | Bronze (raw), silver (clean), gold (business-ready) layers | 03 |
| **Normalization** | Splitting data into small tables so each fact is stored once | 01 |
| **Object storage** | Storage for files as objects: S3, GCS, Azure Blob | 01, 07 |
| **OLAP** | Online analytical processing: big read-heavy queries | 01 |
| **OLTP** | Online transaction processing: many small reads and writes | 01 |
| **Orchestration** | Scheduling and monitoring workflows, such as with Airflow | 06 |
| **Parquet** | A columnar file format widely used for analytics | 08 |
| **PII** | Personally identifiable information | 05 |
| **RAG** | Retrieval-augmented generation: a model answers using retrieved documents | 09 |
| **Region** | A geographic area where a cloud provider runs data centers | 07 |
| **Schema-on-read** | Defining structure when you read data, not when you write it | 03 |
| **SCD** | Slowly changing dimension: a way to handle dimension values that change | 03 |
| **Serverless** | Running code or queries without managing servers, paying per use | 07 |
| **Star schema** | One fact table surrounded by dimension tables | 03 |
| **Streaming** | Processing events continuously as they arrive | 04 |
| **Surrogate key** | A warehouse-generated key, separate from the source system's ID | 03 |
| **Table format** | A layer such as Delta Lake or Iceberg that manages files as a transactional table | 03 |
| **Upsert** | Update the row if the key exists, otherwise insert | 04 |
| **Vector database** | A database that stores embeddings and finds the nearest ones | 09 |
| **Watermark** | The latest timestamp already processed, used to find what is new | 04 |