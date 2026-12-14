# Lesson 7: Reading and Writing

## 🎯 What Is It?

Loading data into a DataFrame with `spark.read`, and saving it with `df.write`.

## 📖 Core Concept

### Why the format matters

| Format | Stores types? | Layout | Good for |
|:--|:--|:--|:--|
| CSV | No | Rows of text | Exchanging with other tools |
| JSON | Partly | One object per line | Nested or semi-structured data |
| Parquet | Yes | Columns | Analytics and pipelines |

Parquet keeps the schema, compresses well and lets Spark read only the columns it needs.

```mermaid
flowchart LR
    R[Raw CSV] -->|spark.read| D[DataFrame]
    D -->|df.write| P[(Parquet)]
    D -->|saveAsTable| T[(Table)]
```

A common pattern: read raw text once, then keep a typed copy.

### One path, many files

Spark writes a **folder**, not a single file, because each task writes its own part.

```mermaid
flowchart TB
    D[DataFrame] --> P0[Partition 0] --> F0[part-00000]
    D --> P1[Partition 1] --> F1[part-00001]
    F0 --- O[folder: people_parquet/]
    F1 --- O
```

You read the folder back as one dataset.

### Write modes

| Mode | If the target exists |
|:--|:--|
| `errorifexists` (default) | Fail |
| `overwrite` | Replace it |
| `append` | Add to it |
| `ignore` | Do nothing |

## 🔍 Example

```python
from pyspark.sql import SparkSession

spark = SparkSession.builder.getOrCreate()

df = spark.createDataFrame([("Amna", 900), ("Omer", 750)], "name STRING, salary INT")
df.write.mode("overwrite").parquet("people_parquet")
spark.read.parquet("people_parquet").orderBy("name").show()
```

```
+----+------+
|name|salary|
+----+------+
|Amna|   900|
|Omer|   750|
+----+------+
```

### CSV options

```python
df.write.mode("overwrite").csv("people_csv", header=True)

people = spark.read.csv("people_csv", header=True, inferSchema=True, escape='"')
people.printSchema()
```

```
root
 |-- name: string (nullable = true)
 |-- salary: integer (nullable = true)
```

| Option | Meaning |
|:--|:--|
| `header` | The first line holds column names |
| `inferSchema` | Read the data to guess types; otherwise all strings |
| `schema` | State the types yourself (preferred) |
| `sep` | Field separator, comma by default |
| `escape` | Character that escapes quotes inside quoted text |

### JSON

```python
df.write.mode("overwrite").json("people_json")
spark.read.json("people_json").printSchema()
```

```
root
 |-- name: string (nullable = true)
 |-- salary: long (nullable = true)
```

JSON has numbers but no `INT` type, so Spark reads whole numbers as `long`.

### Tables

A table has a name, so you don't need to remember a path.

```python
df.write.mode("overwrite").saveAsTable("people_table")
spark.table("people_table").orderBy("name").show()
```

```
+----+------+
|name|salary|
+----+------+
|Amna|   900|
|Omer|   750|
+----+------+
```

On Databricks the table appears in the catalog. Locally it's stored in a `spark-warehouse` folder, and a new session may not list it unless you configure a persistent catalog.

## ⚠️ Pitfalls

- **`overwrite` on the wrong path:** the old data is replaced. Check the path first.
- **`append` run twice:** you get duplicate rows.
- **Quotes inside CSV text:** PostgreSQL doubles them, so read with `escape='"'`.
- **Expecting a row order:** use `orderBy` if order matters.

## 🧠 Rule of Thumb

> Read what you're given. Write Parquet or tables.

## 🧪 Run the Demo

Run the **Lesson 7** section of `notebooks/03_read_write_inspect.ipynb`.

## 🧩 Concepts Introduced

`spark.read` · `df.write` · Parquet · write mode · part files · table

## ➡️ Next

`08_Inspecting_DataFrames.md`: looking at what you loaded.