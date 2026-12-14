# Lesson 3: Spark Overview

## 🎯 What Is It?

**Apache Spark** is a distributed processing engine. It replaces the MapReduce part of Hadoop, not Hadoop as a whole: it can still read from HDFS and run on YARN.

## 📖 Core Concept

### Why it is faster

MapReduce writes results to disk between jobs. Spark can keep intermediate data **in memory** and plans a whole chain of steps before running it.

| | MapReduce | Spark |
|:--|:--|:--|
| Between steps | Writes to disk | Keeps in memory where it can |
| Repeated passes over data | Slow | Fast, especially if cached |
| Code | Verbose map and reduce functions | DataFrames and SQL |

The often-quoted "up to 100x faster" applies to favorable in-memory workloads. Don't expect it everywhere.

```mermaid
flowchart LR
    subgraph MapReduce
        A1[Read] --> B1[Job 1] --> C1[(Disk)] --> D1[Job 2] --> E1[Write]
    end
    subgraph Spark
        A2[Read] --> B2[Step 1] --> C2([Memory]) --> D2[Step 2] --> E2[Write]
    end
```

The difference is where the intermediate result waits.

### Disk spill

If data doesn't fit in memory during a step, Spark writes the overflow to disk. The job usually survives, but slows down. Shuffles still write to disk too.

Why it matters: many machine learning algorithms pass over the same data again and again. With MapReduce each pass goes back to disk.

### Storage is separate

Spark doesn't store your data. It reads from and writes to HDFS, cloud storage such as AWS S3, databases, and file formats such as Parquet, CSV and JSON.

### The ecosystem

```mermaid
flowchart TB
    P[PySpark: your code] --> SQL[Spark SQL and DataFrames]
    P --> SS[Structured Streaming]
    P --> ML[MLlib]
    SQL --> CORE[Spark Core]
    SS --> CORE
    ML --> CORE
    CORE --> DATA[(HDFS, S3, files, databases)]
```

Libraries sit on one engine, and the data stays outside it.

| Library | For |
|:--|:--|
| Spark SQL | DataFrames and SQL |
| Structured Streaming | Data that keeps arriving |
| MLlib | Machine learning |
| GraphX | Graphs (Scala and Java, no Python API) |

Spark is written in Scala. **PySpark** is its Python API.

## 🔍 Example

The word count from lesson 2, in PySpark:

```python
from pyspark.sql import SparkSession
from pyspark.sql import functions as F

spark = SparkSession.builder.appName("wordcount").getOrCreate()

lines = spark.createDataFrame(
    [("spark is fast",), ("hadoop is reliable",), ("spark is popular",)],
    ["line"],
)

words = lines.select(F.explode(F.split("line", " ")).alias("word"))
words.groupBy("word").count().orderBy(F.desc("count"), "word").show()
```

```
+--------+-----+
|    word|count|
+--------+-----+
|      is|    3|
|   spark|    2|
|    fast|    1|
|  hadoop|    1|
| popular|    1|
|reliable|    1|
+--------+-----+
```

You wrote no map, shuffle or reduce code. Spark planned those from `groupBy`.

## ⚠️ Pitfalls

- **"Spark is in-memory, so it never touches disk":** it does, for shuffles and spills.
- **"Spark is a database":** it processes data that lives elsewhere.
- **"Spark always beats pandas":** not on small data.

## 🧠 Rule of Thumb

> Spark is the engine. Your data lives somewhere else.

## 🧪 Run the Demo

Inline only. Run the example, then change it to show only words that appear more than once.

## 🧩 Concepts Introduced

In-memory processing · disk spill · Spark SQL · MLlib · PySpark

## ➡️ Next

`04_RDDs_and_Laziness.md`: what happens under a DataFrame, with your first notebook.