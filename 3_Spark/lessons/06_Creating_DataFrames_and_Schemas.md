# Lesson 6: Creating DataFrames and Schemas

## 🎯 What Is It?

A **schema** is the list of a DataFrame's column names, types and whether each may be null.

## 📖 Core Concept

### Why care about schemas?

If you don't give one, Spark guesses. A wrong guess means salaries stored as text, or IDs that lose their leading zeros. For CSV, guessing also needs an extra pass over the file.

```mermaid
flowchart LR
    A[Python list] --> D[DataFrame]
    B[Rows] --> D
    C[Files] --> D
    S[Schema] -.->|sets names and types| D
```

Several sources, and one schema that describes the result.

### Two ways to write a schema

**DDL string**, short and SQL-like:

```python
schema = "name STRING, salary INT"
```

**StructType**, more explicit:

```python
from pyspark.sql.types import StructType, StructField, StringType, IntegerType

schema = StructType([
    StructField("name", StringType(), False),
    StructField("salary", IntegerType(), True),
])
```

The third argument says whether nulls are allowed.

### Common types

| DDL | Class |
|:--|:--|
| `STRING` | `StringType` |
| `INT` | `IntegerType` |
| `DOUBLE` | `DoubleType` |
| `BOOLEAN` | `BooleanType` |
| `DATE` | `DateType` |

## 🔍 Example

```python
data = [("Amna", 900), ("Omer", 750)]
df = spark.createDataFrame(data, "name STRING, salary INT")
df.printSchema()
```

```
root
 |-- name: string (nullable = true)
 |-- salary: integer (nullable = true)
```

```mermaid
flowchart TB
    V["CSV text: 'abc' in an INT column"] --> P{read mode}
    P -->|PERMISSIVE, the default| N[value becomes null]
    P -->|FAILFAST| E[error]
```

A bad value in a file can turn into a null without any warning.

## ⚠️ Pitfalls

- **Relying on inference for important data:** state the schema.
- **Trusting `nullable = False` on file reads:** Spark doesn't reliably enforce it there. Check for nulls yourself.
- **Mismatched Python types:** `createDataFrame` with `"900"` in an `INT` column raises an error.

## 🧠 Rule of Thumb

> Explore with inference. Build with an explicit schema.

## 🧪 Run the Demo

Run the **Lesson 6** section of `notebooks/02_dataframe_basics.ipynb`.

## 🧩 Concepts Introduced

Schema · DDL string · `StructType` · `StructField` · inference · read mode

## ➡️ Next

`07_Reading_and_Writing.md`: files and formats.