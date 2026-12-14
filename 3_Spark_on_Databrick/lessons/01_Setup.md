# Lesson 1: Setup

## 🎯 What Is It?

Getting two places to run Spark: **Databricks Free Edition** in the browser and **PySpark** on your own machine.

## 📖 Core Concept

Your code talks to a **SparkSession**, and Spark does the work on whatever compute sits behind it. The DataFrame code is the same in both places.

| | Free Edition | Local |
|:--|:--|:--|
| `spark` variable | Already created | You create it |
| Use it for | Most lessons | RDDs and the Spark UI |

```mermaid
flowchart LR
    C[Your DataFrame code] --> S[SparkSession]
    S --> D[Databricks serverless]
    S --> L[Your own machine]
```

Same code, two places to run it.

## 🔍 Example

### A. Databricks Free Edition

1. Sign up at https://www.databricks.com/learn/free-edition
2. Create a notebook. It runs on serverless compute, so there is no cluster to set up.
3. In the notebook's **Environment** panel, check that the version is 4 or later.
4. In **Catalog → workspace → default**, create a volume named `bookstore`. Your files will live in `/Volumes/workspace/default/bookstore/`.

### B. Local (Ubuntu)

```bash
sudo apt install openjdk-17-jdk python3-venv
cd ~/SILVA.AI/Data_Eng/3_Spark_on_Databrick
python3 -m venv .venv && source .venv/bin/activate
pip install pyspark jupyterlab "pandas<3" numpy scikit-learn
jupyter lab
```

### C. Check that it works (both places)

```python
from pyspark.sql import SparkSession

spark = SparkSession.builder.appName("setup_check").getOrCreate()

df = spark.createDataFrame([("Amna", 31), ("Omer", 27)], ["name", "age"])
df.show()
```

```
+----+---+
|name|age|
+----+---+
|Amna| 31|
|Omer| 27|
+----+---+
```

### D. Export the practice data

Start PostgreSQL, then run this from the module folder:

```bash
mkdir -p data
for t in authors books customers orders order_items reviews; do
  psql -h localhost -U postgres -d bookstore_db \
    -c "\copy $t TO 'data/$t.csv' CSV HEADER"
done
```

Upload the six CSV files to your `bookstore` volume.

## ⚠️ Pitfalls

- **Java missing or too old:** local Spark fails at startup. Check with `java -version`.
- **Forgetting to activate `.venv`:** you get `No module named pyspark`.
- **Running RDD code on Free Edition:** `spark.sparkContext` isn't supported there.

## 🧠 Rule of Thumb

> Free Edition by default, local when you need to look under the hood.

## 🧪 Run the Demo

This lesson is inline only. Run block **C** in both places.

## 🧩 Concepts Introduced

SparkSession · serverless compute · volume

## ➡️ Next

`02_Big_Data_and_Hadoop.md`: why one machine stops being enough.