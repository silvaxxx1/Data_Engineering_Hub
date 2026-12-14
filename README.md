# Data Engineering Master Class

<div align="center">

![Data Engineering](https://img.shields.io/badge/Data_Engineering-Master_Class-blue?style=for-the-badge)
![Python](https://img.shields.io/badge/Python-3.9+-green?style=flat-square)
![Status](https://img.shields.io/badge/Status-Active-brightgreen?style=flat-square)

**My personal learning journey through Data Engineering, documented step by step.**

</div>

---

## 📖 About This Repository

This is my **personal learning journal** for Data Engineering. I'm documenting everything I learn as I go — from fundamentals to advanced concepts. This is my way of solidifying knowledge and creating a reference I can come back to.

**This is not a polished course or tutorial.** It's my raw, honest learning journey with all the notes, diagrams, and insights I've gathered along the way.

> 🧭 **Note:** This is **not a serial curriculum** — I work across modules in parallel as my interests and needs dictate. Some modules are complete, some are in progress, some are just starting. Status badges below reflect reality, not a planned sequence.

---

## 🗺️ The Roadmap

| # | Module | Focus | Status |
|:--|:---|:---|:---|
| 1 | **[Fundamentals](1_Fundamentals/)** | Broad DE survey | ✅ Done |
| 2 | **[SQL Speedrun](2_SQL_Speedrun/)** | Full SQL surface, breadth-first | 🚧 In Progress — large chunk done |
| 3 | **[Spark](3_Spark/)** | PySpark, DataFrames, MLlib | 🚧 In Progress — just started |
| 4 | **[dbt](4_dbt/)** | Transformations, models, tests, snapshots | ⏳ Planned |
| 5 | **[ClickHouse](5_ClickHouse/)** | OLAP analytics, columnar DB, MergeTree | ✅ Done |
| 6 | Orchestration | Airflow, scheduling, DAGs | ⏳ Planned |
| 7 | Streaming | Kafka, event-driven pipelines | ⏳ Planned |
| 8 | Production DE | CI/CD, monitoring, security | ⏳ Planned |
| 9 | SQL Deep Dive | Optimization, indexing, MERGE, CDC | ⏳ Planned |

> Each module has its own `README.md` — open it for the full lesson list,
> setup, dataset, and progress tracker.

---

## 🗂️ Repo Structure

```
Data_Eng/
├── 1_Fundamentals/        → broad DE survey (notes + assets/)          ✅
├── 2_SQL_Speedrun/        → SQL breadth (notes + flat sql/)            🚧
├── 3_Spark/               → PySpark, DataFrames (lessons/ + notebooks) 🚧
├── 4_dbt/                 → transformations, models, tests, snapshots  ⏳
├── 5_ClickHouse/          → OLAP analytics (lessons/ + sql/ + data/)   ✅
├── main.py
├── pyproject.toml
└── README.md
```

---

## 🧠 My Learning Principles

1. **Breadth first, depth later** — speedruns cover the map, deep dives fill it in
2. **Notes teach, code executes** — `.md` files explain; `.sql`/`.ipynb` files run
3. **One concept per file** — every lesson is self-contained
4. **Practice over theory** — run every query, break things, fix them
5. **Write for future-me** — clear enough to skim a year from now
6. **Tool modules look different** — some modules are time-boxed, not lesson-by-lesson
7. **Assume prior modules** — later modules don't re-teach earlier basics (e.g., ClickHouse assumes SQL from SQL Speedrun)
8. **Parallel, not serial** — I work across modules in parallel based on interest and need

---

## 🎯 Why I'm Doing This

- **To learn** – Writing things down helps me remember
- **To reference** – I can come back to these notes anytime
- **To share** – Maybe someone else finds this useful too
- **To track progress** – I can see how far I've come

*I'll keep adding as I learn more.*

---

## 📄 License

MIT License – Feel free to use these notes for your own learning!
```

---

## 📋 Deploy Steps

1. Open `Data_Eng/README.md`
2. Select all (Ctrl+A) + delete
3. Paste the block above
4. Save

---

## 🎉 What You Now Have

| File | Status |
|---|---|
| `Data_Eng/README.md` | ✅ Updated — journey index |
| `5_ClickHouse/README.md` | ✅ Complete — 14 lessons + 8 SQL scripts |
| `2_SQL_Speedrun/README.md` | ✅ (existing) |
| `3_Spark/README.md` | ✅ (existing) |
| `4_dbt/README.md` | ⏳ placeholder |

> 🟢 **Repo-level documentation is now consistent.** The journey README accurately reflects that you work in parallel, and Module 5 (ClickHouse) is properly listed as complete.

---

## 🚀 What's Next?

Options:
- **"commit"** — draft a commit message for the ClickHouse module + README updates
- **"module 6 plan"** — sketch Module 6 (Orchestration / Airflow) when you're ready
- **"continue sql"** — go back to `2_SQL_Speedrun` (still in progress)
- **"continue spark"** — continue `3_Spark`

Which one? 🚀