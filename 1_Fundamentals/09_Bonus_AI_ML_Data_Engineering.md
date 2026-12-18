# Bonus: AI/ML Data Engineering

> *Last reviewed: December 2026. Tool names in this area change fast. Treat them as examples; the concepts are the lasting part.*

> A specialization roadmap for data engineers who build the data side of **AI/ML systems**: training data, retrieval (RAG), evaluation, features and AI data platforms. It assumes lessons 01 to 08.

---

## 1. How AI/ML Changes Data Engineering

A traditional data engineer builds systems for analysis:

```mermaid
flowchart LR
    S["Data sources"] --> E["ETL or ELT"] --> W["Data warehouse"] --> B["BI and analytics"]
```

An **AI/ML data engineer** builds data infrastructure that also feeds models and retrieval systems:

```mermaid
flowchart TB
    SRC["Data sources<br/>structured data, documents, events"] --> P["Data platform"]
    P --> A["Analytics<br/>warehouse"]
    P --> T["Training<br/>ML datasets"]
    P --> R["RAG<br/>vector database"]
    P --> EV["Evaluation<br/>eval datasets"]
    A --> AI["AI systems"]
    T --> AI
    R --> AI
    EV --> AI
    AI --> O["Training, evaluation, inference"]
```

The goal is not to become a generic "modern data stack" engineer. It is to understand **how data is collected, transformed, validated, versioned and delivered into AI systems.**

### What Is the Same and What Is New

| Area | Same as before | New for AI/ML |
|:---|:---|:---|
| **Pipelines** | Ingest, store, transform, serve | New outputs: training sets, embeddings, evaluation sets |
| **Data types** | Tables | Documents, images, audio, video |
| **Quality** | Nulls, keys, ranges | Duplicates, leakage, label quality, drift |
| **Reproducibility** | Nice to have | Essential: which exact data produced this model? |
| **Feedback** | Dashboards are read | Model outputs and user feedback flow back in as new data |

---

## 2. What Stays the Same

Most of the foundation is unchanged. Don't relearn it here; use the lesson that owns it.

| Foundation | Where it is covered | The AI/ML twist |
|:---|:---|:---|
| SQL, Python, Linux, Git | Lesson 08, Modules 2 and 3 | Dataset building, sampling and deduplication in SQL; Arrow, Polars and PyArrow in Python |
| Data modeling | Lesson 03 | New dataset types (below) next to facts and dimensions |
| Object storage, Parquet, lakehouse | Lessons 03 and 08 | Also holds images, audio and video; table formats give dataset snapshots |
| Spark | Module 3 | Large-scale cleaning, filtering and deduplication for training data |
| Orchestration | Lesson 06 | Also schedules embedding generation, evaluation and refreshes |
| dbt | Module 4 | Transformations for analytical data that feed ML datasets |
| Streaming (Kafka) | Lesson 04 | User events, feedback and model predictions flow through it |
| Cloud | Lesson 07 | Cloud knowledge matters earlier: GPUs, storage and cost drive design |

```mermaid
flowchart LR
    P["Python"] --> A["Arrow"] --> Q["Parquet"] --> O["Object storage"] --> S["Spark, DuckDB or Polars"] --> ML["ML and AI systems"]
```

---

## 3. Dataset Engineering

Building good datasets is the central new skill. A model is only as good as the data it learned from or retrieves from.

### New Dataset Types

| Dataset | Purpose |
|:---|:---|
| **Training datasets** | What a model learns from |
| **Feature datasets** | Computed inputs for models, reusable across training and serving |
| **Evaluation datasets** | A held-out set to measure quality |
| **Document and chunk datasets** | Source text and its pieces, for retrieval |
| **Embedding datasets** | Vector representations of text, images or other data |
| **Feedback datasets** | User ratings and corrections collected from the running system |

### What Dataset Engineering Involves

- **Deduplication:** remove exact duplicates, and near-duplicates (the same text with small changes)
- **Filtering and normalization:** drop low-quality or irrelevant records, standardize formats
- **Sampling and balancing:** make sure rare cases are represented
- **Labeling:** attach the correct answers, and check label quality
- **Splitting:** separate train, validation and test sets
- **Statistics:** know the size, distribution and coverage of what you built
- **Versioning:** be able to recreate the exact dataset (section 7)

### The Biggest Trap: Data Leakage

**Leakage** happens when information from the test set sneaks into training, so the model looks better than it really is. A common cause is duplicates: the same record lands in both sets.

```python
import random

records = ["a", "b", "c", "a", "d", "b", "e", "c"]          # note the repeats

random.seed(3)
shuffled = records[:]
random.shuffle(shuffled)
train, test = shuffled[:6], shuffled[6:]
print("split first, duplicates leak:", sorted(set(train) & set(test)))

unique = sorted(set(records))                                # deduplicate first
random.shuffle(unique)
train, test = unique[:4], unique[4:]
print("deduplicate first, no leak :", sorted(set(train) & set(test)))
```

```
split first, duplicates leak: ['a']
deduplicate first, no leak : []
```

The same record `a` appears in both sets in the first version, so a model could simply memorize it. **Deduplicate before you split.** Time is another source of leakage: if you predict next week, don't train on data from after the test period.

---

## 4. Data for LLMs and RAG

**RAG** (retrieval-augmented generation) lets a language model answer using your documents. The model does not memorize them: a retrieval system finds relevant passages, and the model reads them. The data engineer builds the pipeline that makes retrieval work.

```mermaid
flowchart LR
    D["Documents"] --> P["Parse"] --> C["Clean"] --> CH["Chunk"] --> M["Add metadata"] --> E["Embed"] --> V["Vector database"]
    Q["User question"] --> R["Retriever"] --> RR["Reranker"] --> L["LLM"]
    V --> R
```

### The Steps

| Step | What it does | What goes wrong |
|:---|:---|:---|
| **Ingest and parse** | Read PDFs, web pages, wikis into text | Bad OCR, broken tables, lost structure |
| **Clean** | Remove boilerplate and duplicates | Navigation menus and footers in every chunk |
| **Chunk** | Split text into retrievable pieces | Chunks too small lose context, too large dilute meaning |
| **Metadata** | Attach source, date, owner, access level | Missing metadata means no filtering and no citations |
| **Embed** | Turn each chunk into a vector with an embedding model | Re-embedding is needed when the model changes |
| **Index** | Store vectors in a vector database | Stale entries after documents change |
| **Retrieve and rerank** | Find the best chunks for a question | Wrong chunks are retrieved |

### Chunking

A simple fixed-size chunker with overlap, so ideas cut at a boundary appear in both neighbours:

```python
def chunk(text, size=40, overlap=10):
    chunks, start = [], 0
    while start < len(text):
        chunks.append(text[start:start + size])
        start += size - overlap
    return chunks

text = "Data engineering builds the pipelines that feed analytics and AI systems reliably."
for i, c in enumerate(chunk(text)):
    print(i, repr(c))
```

```
0 'Data engineering builds the pipelines th'
1 'pelines that feed analytics and AI syste'
2 'd AI systems reliably.'
```

Cutting by characters splits words, which is why real pipelines chunk by sentences, sections or tokens, and keep headings with their text.

### Embeddings and Similarity

An **embedding** is a list of numbers that represents the meaning of a piece of text, produced by an embedding model. Texts with similar meaning get similar vectors, and **cosine similarity** measures how close two vectors are (1.0 means pointing the same way).

```python
import math

def cosine(a, b):
    dot = sum(x * y for x, y in zip(a, b))
    return dot / (math.sqrt(sum(x * x for x in a)) * math.sqrt(sum(y * y for y in b)))

# Tiny made-up 3-number "embeddings". Real ones have hundreds or thousands of numbers.
chunks = {
    "Our refund policy lasts 30 days":   [0.90, 0.10, 0.00],
    "Shipping takes 3 to 5 days":        [0.10, 0.90, 0.10],
    "Returns and refunds are free":      [0.70, 0.30, 0.10],
}
query = [0.85, 0.15, 0.05]       # pretend embedding of "how do I get my money back?"

ranked = sorted(chunks, key=lambda c: cosine(query, chunks[c]), reverse=True)
for c in ranked:
    print(round(cosine(query, chunks[c]), 3), c)
```

```
0.996 Our refund policy lasts 30 days
0.971 Returns and refunds are free
0.286 Shipping takes 3 to 5 days
```

The question shares no words with the refund chunks, yet it finds them. That is the point of embeddings.

### Vector Databases

A vector database stores embeddings and finds the nearest ones quickly. Concepts to know:

- **Similarity search** and **approximate nearest neighbour (ANN)** search, which trades a little accuracy for speed (HNSW is a common index type)
- **Metadata filtering:** "only documents this user may see", "only from 2024"
- **Hybrid search:** combining keyword and vector search
- **Updates and deletes:** documents change, and removed documents must disappear from retrieval
- **Retrieval evaluation:** measuring whether the right chunks come back

Examples: Qdrant, Weaviate, Milvus, Pinecone, and pgvector (vector search inside PostgreSQL). You do not need to master all of them. Pick one, and understand the flow: documents, chunks, embeddings, index, retrieval.

### Evaluation Datasets

To know whether retrieval works, build a set of questions with the passages that should answer them. A common measure is **recall@k**: the share of questions for which the right passage appears in the top *k* results. If it does for 80 of 100 questions at k = 5, recall@5 is 0.8.

Other LLM datasets a data engineer may build: **fine-tuning** datasets (examples of desired behavior), **preference** datasets (which of two answers is better), and **synthetic** data (generated examples, which needs its own quality checks).

---

## 5. Features and Streaming

A **feature** is a computed input to a model, such as "orders in the last 30 days". A **feature store** keeps features so that training and live prediction use the same definitions.

```mermaid
flowchart LR
    K["Kafka<br/>user events, feedback, predictions"] --> S["Spark Structured Streaming"] --> D["Data lake, warehouse or feature store"]
```

Kafka often carries user events, model predictions, feedback and application logs. Learn it as in lesson 04, and add Flink later only if a job needs deeper streaming.

---

## 6. AI Data Quality and Governance

Everything from lesson 05 still applies. AI systems add checks:

| Traditional | Added for AI |
|:---|:---|
| Null checks | Empty or near-empty chunks |
| Schema validation | Bad OCR, broken or unreadable documents |
| Uniqueness | Near-duplicate documents |
| Referential integrity | Incorrect or missing metadata |
| Range checks | Label quality, language detection |
| Freshness | Distribution drift: live data stops looking like training data |
| (none) | Data leakage between train and test |
| (none) | PII in training data or documents |

Governance has AI-specific questions too: **PII** that must be removed before training or indexing, whether you have the **right or licence** to use a source, and whether each user may see the documents their answers draw on (access levels in metadata).

This is one of the most important intersections between data engineering and ML engineering.

---

## 7. Versioning and Reproducibility

A critical question in AI systems:

> **Which exact data produced this model?**

If you cannot answer that, you cannot reproduce a result, debug a regression or explain a decision.

- **Dataset versioning:** every training set has an identifier
- **Immutable snapshots:** don't edit a dataset in place; create a new version
- **Lineage:** record the sources and transformations behind each dataset
- **Experiment tracking:** record which dataset version, code and settings produced each model
- **Dataset metadata:** size, date, filters applied, known issues

Tools include DVC, lakeFS, the time travel of Delta Lake and Apache Iceberg (lesson 03), and MLflow for experiments. Learn the **concepts first**, then pick one tool.

---

## 8. The Whole Picture

```mermaid
flowchart TB
    D["Data"] --> I["Ingestion"] --> S["Storage"] --> T["Transformation"] --> V["Validation"] --> VER["Versioning"]
    VER --> AN["Analytics"]
    VER --> AI["AI / ML: training, RAG, evaluation"]
    AI --> SYS["AI system"] --> INF["Inference"] --> FB["Feedback"]
    FB -.-> D
```

This feedback loop is what makes the role different. The data is not only stored and analyzed. It continuously feeds the training, retrieval, evaluation and inference of the AI system, and the system's outputs flow back in as new data.

Seen as one platform:

```mermaid
flowchart TB
    SRC["Sources: databases, documents, events"] --> OS["Object storage"]
    OS --> SP["Spark"]
    OS --> DBT["dbt"]
    SP --> L["Data lake or lakehouse"]
    DBT --> L
    L --> W["Warehouse"]
    L --> ML["ML datasets"]
    L --> RAG["RAG data"]
    ML --> TR["Training"]
    RAG --> EM["Embeddings"] --> VDB["Vector database"]
    W --> AI["AI system"]
    TR --> AI
    VDB --> AI
    AI --> OUT["Training, evaluation, inference"]
```

---

## 9. Priorities and Learning Path

### What to Learn First

| Tier | Skills |
|:---|:---|
| **1: Master** | SQL, Python, data modeling, PostgreSQL, Parquet, PyArrow, object storage, Spark, Airflow, Docker, Git |
| **2: Strong working knowledge** | dbt, Kafka, one warehouse (Snowflake, BigQuery or Databricks), data quality, lineage, lakehouse and Iceberg, cloud |
| **3: AI/ML specialization** | ML datasets, RAG pipelines, vector databases, embeddings, dataset versioning, evaluation datasets, fine-tuning data, synthetic data, AI data quality |
| **4: Situational** | Flink, Beam, Hive, Fivetran, Dagster, Mage, several clouds or warehouses |

### Learning Path

```mermaid
flowchart TB
    P1["Phase 1: Core data engineering<br/>Python, SQL, Linux, data modeling, PostgreSQL"] --> P2["Phase 2: Data platform<br/>object storage, Parquet, PyArrow, warehouse, dbt"]
    P2 --> P3["Phase 3: Distributed data<br/>Spark, partitioning, shuffles, tuning"]
    P3 --> P4["Phase 4: Production<br/>Airflow, Kafka, data quality, lineage, Docker, cloud"]
    P4 --> P5["Phase 5: AI data engineering<br/>ML datasets, versioning, RAG pipelines, embeddings, vector databases, evaluation"]
```

You are following this path already: SQL (Module 2), Spark (Module 3), dbt (Module 4) and a columnar database (Module 5) are Phases 1 to 3, and this module is the map for the rest.

---

## ⚠️ Common Mistakes

- **Skipping the foundation to chase AI tools.** RAG pipelines are data pipelines first.
- **Splitting before deduplicating,** which leaks data and inflates results.
- **Chunking blindly.** Check what your chunks look like before you embed thousands of them.
- **Embedding once and forgetting.** Documents change, and embedding models get replaced.
- **No evaluation set.** Without one you cannot tell whether a change helped.
- **No versioning.** You will not be able to reproduce your best model.
- **Ignoring PII and licences** in training and retrieval data.

## 🧠 Rule of Thumb

> The model is only as good as its data. Build reliable data pipelines first, then add the AI-specific steps on top.

## 🧩 Concepts Introduced

Training, feature and evaluation datasets · data leakage · deduplication · RAG · chunking · embedding · cosine similarity · vector database · ANN · recall@k · feature store · dataset versioning · drift

---

## ✅ Check Yourself

1. What is data leakage, and how can duplicates cause it?
2. Why does a RAG pipeline chunk documents, and what goes wrong with chunks that are too large or too small?
3. What does an embedding represent, and how does cosine similarity use it?
4. What does "recall@5 = 0.8" mean?
5. Why is "Which exact data produced this model?" hard to answer without versioning?
6. **Practice:** take the text of lesson 02 as your "documents". Write a script that splits it into chunks by heading, removes duplicate chunks, and prints how many chunks remain and their average length.

<details>
<summary>Answers</summary>

1. Information from the test set reaching training, which makes results look better than they are. If the same record appears in both sets, the model can memorize it.
2. Retrieval works on small pieces, not whole documents. Too small and a chunk lacks context. Too large and it mixes topics, so its meaning is diluted.
3. A list of numbers capturing the meaning of text. Cosine similarity measures how close two such lists are, so similar meanings rank near each other.
4. For 80% of the test questions, the right passage appeared in the top 5 retrieved results.
5. Datasets are edited and overwritten. Without immutable versions and lineage, nobody can recreate the exact training data.
6. Split on lines starting with `#`, strip whitespace, use a `set` to drop duplicates, and report `len` and the mean of the chunk lengths.

</details>


---

*End of Part 9: Bonus AI/ML Data Engineering*