# Lesson 4: RDDs and Laziness

## 🎯 What Is It?

An **RDD** (Resilient Distributed Dataset) is Spark's low-level data structure: a collection split across machines and processed in parallel.

## 📖 Core Concept

| Property | Meaning |
|:--|:--|
| Distributed | Split into **partitions** that are processed in parallel |
| Immutable | Never changed; each operation makes a new RDD |
| Fault-tolerant | A lost partition is rebuilt from its **lineage**, the recorded steps |
| Lazy | Nothing runs until you ask for a result |

```mermaid
flowchart TB
    R["RDD: 1 2 3 4 5 6"] --> P1["Partition 0: 1 2 3"]
    R --> P2["Partition 1: 4 5 6"]
    P1 --> T1[Task on a core]
    P2 --> T2[Task on a core]
```

Each partition gets its own task, so they can run at the same time.

### Why immutable?

Because an RDD never changes, Spark can always rebuild a lost piece by replaying the same steps on the same source. Parallel tasks also can't overwrite each other's data.

```mermaid
flowchart LR
    S[Source partition 1] -->|map| A[squares partition 1]
    A -->|filter| X[evens partition 1: lost]
    S -.->|replay map and filter| N[evens partition 1: rebuilt]
```

Only the lost partition is recomputed.

### Two kinds of operation

| Transformations (lazy) | Actions (run the work) |
|:--|:--|
| `map`, `filter`, `flatMap` | `collect`, `count`, `reduce`, `take` |
| Return a new RDD | Return a value or write output |

Actions do one of three things: **show** data, **write** it to storage, or **bring** it into Python.

### From RDDs to DataFrames

Since Spark 2.0 the usual way to work is the **DataFrame**, which adds named columns and query optimization on top of the same distributed, lazy model.

You'll mostly write DataFrames from here on. The same laziness applies to them.

### Narrow and wide transformations

| | Narrow | Wide |
|:--|:--|:--|
| Each output partition needs | One input partition | Data from many partitions |
| Shuffle | No | Yes |
| RDD examples | `map`, `filter`, `flatMap` | `reduceByKey`, `distinct`, `sortByKey` |

```mermaid
flowchart LR
    subgraph Narrow: map
        A0[partition 0] --> B0[partition 0]
        A1[partition 1] --> B1[partition 1]
    end
    subgraph Wide: reduceByKey
        C0[partition 0] --> D0[partition 0]
        C0 --> D1[partition 1]
        C1[partition 1] --> D0
        C1 --> D1
    end
```

Crossing arrows mean data has to move between partitions: the shuffle from lesson 2.

Spark runs a chain of narrow steps together as one **stage**. A wide step starts a new stage. Shuffles cost disk and network time, so filter early to move less data.

`reduceByKey` combines values inside each partition first, then shuffles the partial results.

## 🔍 Example

```python
nums = sc.parallelize([1, 2, 3, 4, 5, 6], 2)
evens = nums.map(lambda x: x * x).filter(lambda x: x % 2 == 0)  # nothing runs
print(evens.collect())                                          # now it runs
```

```
[4, 16, 36]
```

```mermaid
flowchart LR
    A[nums] -->|map| B[squares]
    B -->|filter| C[evens]
    C -->|collect| D([result])
```

The first two arrows only record lineage. `collect` makes all three steps run.

## ⚠️ Pitfalls

- **`collect()` on big data:** everything lands on the driver and can exhaust its memory. Use `take(n)` to peek.
- **Expecting an error right away:** a bug inside `map` only appears when an action runs.
- **Repeating actions:** each one recomputes the lineage unless you cache.

## 🧠 Rule of Thumb

> Transformations describe. Actions do.

## 🧪 Run the Demo

Run `notebooks/01_rdds_local.ipynb` locally. While the session is running, open `localhost:4040` to see one job per action or more.

## 🧩 Concepts Introduced

RDD · partition · narrow · wide · stage · lineage · transformation · action · lazy evaluation

## ➡️ Next

`05_SparkSession_and_Rows.md`: moving to DataFrames.