# Lesson 2: Big Data and Hadoop

## 🎯 What Is It?

**Big data** is data too large for one machine to handle comfortably. **Hadoop** is an early, widely used framework for storing and processing it across many machines.

## 📖 Core Concept

### Why your usual tools struggle

pandas, NumPy and scikit-learn are mainly built for **one machine** and expect the data to fit in its memory. A crash partway through also loses the work in progress.

### When is it "big"?

| Data size | Sensible choice |
|:--|:--|
| Fits in RAM | pandas |
| Bigger than RAM, fits on one disk | A database such as PostgreSQL |
| Too big or too slow for one machine | A distributed system such as Spark |

These are rough lines. What matters is your machine and your deadline.

### Local vs distributed

- **Scale up:** buy a bigger machine. Simple, but there is a ceiling.
- **Scale out:** add more machines. A group working together is a **cluster**, and each machine is a **node**.

One node coordinates (the **master**; Spark calls its coordinating program the **driver**). The **workers** do the processing. If a worker fails, its work moves to another.

```mermaid
flowchart TB
    D[Driver: plans and assigns] --> W1[Worker 1]
    D --> W2[Worker 2]
    D --> W3[Worker 3]
    W1 -.->|results| D
    W2 -.->|results| D
    W3 -.->|results| D
```

One machine coordinates, the others do the work.

### HDFS: storing the data

Hadoop has two core parts: one stores the data, the other processes it. The machines that hold blocks are called **data nodes**.

The Hadoop Distributed File System cuts a file into **blocks** (128 MB by default) and keeps copies of each on different nodes (3 by default).

A 1 GB file becomes 8 blocks, stored as 24 block copies. Lose one node and the other copies are still there.

```mermaid
flowchart TB
    F[File] --> B1[Block 1]
    F --> B2[Block 2]
    B1 -.-> N1[Node A]
    B1 -.-> N2[Node B]
    B1 -.-> N3[Node C]
    B2 -.-> N2
    B2 -.-> N3
    B2 -.-> N4[Node D]
```

Each block has three copies, so losing any one node loses no data.

### MapReduce: processing the data

1. **Map:** each node processes its own blocks and emits key-value pairs.
2. **Shuffle:** pairs with the same key are brought together.
3. **Reduce:** each group is combined into a result.

The idea is to send the code to the data, because moving code is far cheaper than moving terabytes.

> In Hadoop 1, a *JobTracker* assigned work to *TaskTrackers*. Since Hadoop 2, **YARN** does the resource management.

```mermaid
flowchart LR
    B1["spark is"] --> M1["map: (spark,1) (is,1)"]
    B2["spark runs"] --> M2["map: (spark,1) (runs,1)"]
    M1 --> K1["spark: 1, 1"]
    M2 --> K1
    M1 --> K2["is: 1"]
    M2 --> K3["runs: 1"]
    K1 --> R1["spark = 2"]
    K2 --> R2["is = 1"]
    K3 --> R3["runs = 1"]
```

The crossing arrows are the shuffle: both `spark` pairs have to meet in one place.

## 🔍 Example

Word count in plain Python. No cluster is needed to see the three steps.

```python
from collections import defaultdict

blocks = ["spark is fast", "hadoop is reliable", "spark is popular"]

# Map
pairs = [(word, 1) for block in blocks for word in block.split()]

# Shuffle
groups = defaultdict(list)
for word, n in pairs:
    groups[word].append(n)

# Reduce
counts = {word: sum(ns) for word, ns in groups.items()}
print(counts)
```

```
{'spark': 2, 'is': 3, 'fast': 1, 'hadoop': 1, 'reliable': 1, 'popular': 1}
```

In SQL terms, this is `SELECT word, COUNT(*) ... GROUP BY word`.

## ⚠️ Pitfalls

- **Using a cluster for small data:** coordination overhead can make it slower than pandas.
- **Treating Hadoop as one thing:** storage (HDFS), processing (MapReduce) and resource management (YARN) are separate parts.
- **Ignoring the shuffle:** it moves data over the network and is often the slowest step.

## 🧠 Rule of Thumb

> Split the data, work on the pieces in parallel, combine the results.

## 🧪 Run the Demo

Inline only. Run the word count, then predict the result after adding a fourth block.

## 🧩 Concepts Introduced

Cluster · node · driver · worker · block · replication · map · shuffle · reduce

## ➡️ Next

`03_Spark_Overview.md`: why Spark replaced MapReduce for most work.