# Module 3: Spark Deep Dive

> **From "my data doesn't fit in RAM" to "I trained an ML pipeline on Spark."**
> Deeper than a speedrun: DataFrames, analytics and MLlib, built one lesson at a time.

---

## 🎯 What This Module Is

A structured, progressive walkthrough of Apache Spark with PySpark, written for someone who already knows Python and SQL (Module 2).

Every lesson is:
- **Self-contained**: you can read it standalone
- **Progressive**: each builds on the last
- **Practical**: every concept has runnable code
- **Reference-ready**: you can come back and skim later

---

## 🧰 Setup

| Tool | Purpose |
|:---|:---|
| **Databricks Free Edition** | Main workspace: DataFrames, SQL, ML |
| **Local PySpark + Jupyter** | RDDs and the Spark UI (`localhost:4040`) |

```bash
# Local: needs Java 17 or 21
python -m venv .venv && source .venv/bin/activate
pip install pyspark jupyterlab "pandas<3" numpy scikit-learn
```

**Note:** Free Edition is serverless, so it has no RDD API and no Spark UI. `pyspark.ml` needs environment version 4 or later.

---

## 📚 The Lessons

Read in order. Each `.md` points to its own headed section in a notebook in `notebooks/` (when it has one). Run that section, then stop.

### Phase 1: Foundations ⏳

| # | Lesson | Notebook | Status |
|:--|:---|:---|:---|
| 1 | `01_Setup.md` | *(inline only)* | ⏳ |
| 2 | `02_Big_Data_and_Hadoop.md` | *(inline only)* | ⏳ |
| 3 | `03_Spark_Overview.md` | *(inline only)* | ⏳ |
| 4 | `04_RDDs_and_Laziness.md` | `01_rdds_local.ipynb` | ⏳ |
| 5 | `05_SparkSession_and_Rows.md` | `02_dataframe_basics.ipynb` | ⏳ |
| 6 | `06_Creating_DataFrames_and_Schemas.md` | *(same notebook)* | ⏳ |
| 7 | `07_Reading_and_Writing.md` | `03_read_write_inspect.ipynb` | ⏳ |
| 8 | `08_Inspecting_DataFrames.md` | *(same notebook)* | ⏳ |
| 9 | `09_Column_Operations.md` | `04_columns_conditions.ipynb` | ⏳ |
| 10 | `10_Conditions_and_Strings.md` | *(same notebook)* | ⏳ |
| 11 | `11_Filtering_and_Sorting.md` | `05_filter_and_clean.ipynb` | ⏳ |
| 12 | `12_Duplicates_and_Missing_Data.md` | *(same notebook)* | ⏳ |
| 13 | `13_Phase1_Exercises.md` | `06_phase1_exercises.ipynb` | ⏳ |

### Phase 2: Analytics ⏳

| # | Lesson | Notebook | Status |
|:--|:---|:---|:---|
| 14 | `14_GroupBy_and_Pivot.md` | `07_groupby_joins.ipynb` | ⏳ |
| 15 | `15_Joins_and_Unions.md` | *(same notebook)* | ⏳ |
| 16 | `16_Window_Functions.md` | `08_windows.ipynb` | ⏳ |
| 17 | `17_Window_Frames_and_Offsets.md` | *(same notebook)* | ⏳ |
| 18 | `18_Spark_SQL.md` | `09_spark_sql.ipynb` | ⏳ |
| 19 | `19_Phase2_Exercises.md` | `10_phase2_exercises.ipynb` | ⏳ |

### Phase 3: Machine Learning ⏳

| # | Lesson | Notebook | Status |
|:--|:---|:---|:---|
| 20 | `20_MLlib_and_Features.md` | `11_regression.ipynb` | ⏳ |
| 21 | `21_Linear_Regression.md` | *(same notebook)* | ⏳ |
| 22 | `22_Logistic_Regression.md` | `12_classification_pipelines.ipynb` | ⏳ |
| 23 | `23_ML_Pipelines.md` | *(same notebook)* | ⏳ |
| 24 | `24_Other_Models.md` *(optional)* | *(inline only)* | ⏳ |
| 25 | `25_Capstone.md` | `13_capstone.ipynb` | ⏳ |

---

## 🗂️ How This Module Is Organized

```
3_Spark_on_Databrick/
├── README.md                 ← you are here
├── 1_Setup.md
├── ...
├── 25_Capstone.md
├── notebooks/                ← flat folder, 13 files, numbered 01 to 13
└── data/                     ← practice CSVs
```

| Track | Purpose | Style |
|:---|:---|:---|
| **`.md` (root)** | Teach the concept | Long, progressive, one idea at a time |
| **`notebooks/`** | Run the concept | Compact, top-to-bottom runnable |

---

## 🗃️ The Datasets

| Dataset | Size | Used for |
|:---|:---|:---|
| `employees` + `departments` | A few rows, created in code | Learning: you can check every row by eye |
| `bookstore` (from Module 2) | Six tables, exported to `data/` as CSV | Practice: joins, aggregations, windows |

Reusing `bookstore_db` lets you solve a question you know in SQL again in PySpark. The ML lessons generate their own data.

---

## 🧠 The Learning Method

> **Read a lesson. Run its notebook. Confirm it worked. Move on.**

Every lesson has the same structure:

1. **🎯 What Is It?**: plain-English definition
2. **📖 Core Concept**: broken into digestible pieces
3. **🔍 Example**: small, focused illustration with output
4. **⚠️ Pitfalls**: the mistakes beginners make
5. **🧠 Rule of Thumb**: one-line takeaway
6. **🧪 Run the Demo**: points to the matching notebook
7. **🧩 Concepts Introduced**: what you just learned
8. **➡️ Next**: what comes next

---

## ⚠️ What's NOT Here (By Design)

Deferred to `6_Production_DE` or a future internals module:

- DAG scheduler, Catalyst, Tungsten
- Partitioning and shuffle tuning
- Broadcast joins and caching strategy
- Structured Streaming
- Cluster management and cost tuning

---

## 🔗 Related Modules

| Module | Relation |
|:---|:---|
| `2_SQL_Speedrun/` | Prerequisite: the same query ideas |
| `4_Big_Data_Tools/` | Next: Airflow and Kafka alongside Spark |
| `5_Modern_Data_Stack/` | Follow-up: Databricks as a platform |
| `6_Production_DE/` | Follow-up: job tuning and optimization |

---

*This README is the map. The lessons are the territory. Start at 1 and go.*