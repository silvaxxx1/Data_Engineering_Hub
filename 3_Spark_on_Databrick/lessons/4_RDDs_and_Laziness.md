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

### Two kinds of operation

| Transformations (lazy) | Actions (run the work) |
|:--|:--|
| `map`, `filter`, `flatMap` | `collect`, `count`, `reduce`, `take` |
| Return a new RDD | Return a value or write output |

You'll mostly write DataFrames from here on. The same laziness applies to them.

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

RDD · partition · lineage · transformation · action · lazy evaluation

## ➡️ Next

`5_SparkSession_and_Rows.md`: moving to DataFrames.