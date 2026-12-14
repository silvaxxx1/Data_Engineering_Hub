# Chapter 13 — Query Execution Basics

> **Module 5: ClickHouse Fundamentals** · Chapter 13 of 14
> Part of the [Data Engineering Journey](../../README.md)
> 🎯 **Goal:** See *how* ClickHouse turns SQL into sub-second results — and read the plan.

> 📋 **Assumes:** `EXPLAIN` syntax basics from [`2_SQL_Speedrun`](../2_SQL_Speedrun/).
> **Teaches:** the 4-stage query journey, vectorized execution + SIMD, massive parallelism, the pull-based execution pipeline, and `EXPLAIN` / `EXPLAIN PIPELINE` as diagnostic tools.

---

## 🗺️ Your Game Plan for This Chapter

```mermaid
flowchart LR
    A["1. The 4-stage<br/>query journey"] --> B["2. Secret 1:<br/>vectorized execution"]
    B --> C["3. Secret 2:<br/>massive parallelism"]
    C --> D["4. The pull-based<br/>execution pipeline"]
    D --> E["5. X-ray vision:<br/>EXPLAIN / PIPELINE"]
```

---

## 1️⃣ The 4-Stage Query Journey

> Every query — no matter how simple or complex — follows the **exact same path** from the SQL text you type to the results on your screen.

### The Restaurant Analogy

```mermaid
flowchart TB
    Q["Your SQL query"] --> S1["1. PARSE<br/>waiter writes your order<br/>on a structured ticket<br/>(AST)"]
    S1 --> S2["2. ANALYZE & OPTIMIZE<br/>head chef finds efficiencies<br/>— which indexes to use,<br/>what to skip"]
    S2 --> S3["3. PLAN GENERATION<br/>chef writes the exact recipe<br/>— the sequence of steps"]
    S3 --> S4["4. EXECUTION<br/>kitchen staff fires up the<br/>stoves and runs the plan<br/>on all burners at once"]
    S4 --> R["Results"]
```

| Stage | What happens | Restaurant analogy |
|---|---|---|
| **1. Parse** | SQL → **Abstract Syntax Tree** | Waiter writes a structured ticket |
| **2. Analyze & Optimize** | Find efficiencies, choose indexes | Head chef reviews the order |
| **3. Plan Generation** | Build the execution plan | Chef writes the exact recipe |
| **4. Execution** | Run the plan across all CPU cores | Kitchen staff runs all burners |

---

## 2️⃣ Secret 1: Vectorized Execution

> A **fundamental concept** that **completely separates ClickHouse** from many traditional databases.

### Row-by-Row vs Vectorized

```mermaid
flowchart LR
    subgraph Row["❌ Traditional row-by-row"]
        R1["Process 1 value"]
        R2["Process 1 value"]
        R3["Tons of overhead per value"]
    end

    subgraph Vec["✅ ClickHouse vectorized"]
        V1["Grab big block<br/>(vector) of values"]
        V2["Process ALL at once"]
        V3["Slash overhead<br/>Let CPUs fly"]
    end

    Row -->|"slow"| Bad["❌"]
    Vec -->|"fast"| Good["✅"]
```

### The Secret Weapon: SIMD

> ClickHouse uses a special CPU feature called **SIMD** — *Single Instruction, Multiple Data*. One operation (like addition) can be applied to a **whole vector of values at once**.

```mermaid
flowchart LR
    A["SIMD =<br/>Single Instruction,<br/>Multiple Data"] --> B["One ADD instruction<br/>applied to 8 or 16 values<br/>in parallel"]
    B --> C["Like a nail gun vs<br/>hammering nails one by one"]
```

> It's the difference between **hammering in a thousand nails one by one** vs using a **nail gun that drives them all in with a single super-optimized action**.

---

## 3️⃣ Secret 2: Massive Parallelism

> A lot of older systems are **single-threaded** — one query gets one CPU core. ClickHouse was designed from the very beginning to **completely saturate every core** on a modern multi-core CPU.

### The Kitchen Analogy

```mermaid
flowchart TB
    Data["Query data"] --> S1["1. SPLIT<br/>into chunks<br/>(chef splits huge order<br/>into separate dishes)"]
    S1 --> S2["2. PROCESS<br/>each chunk on a different<br/>CPU core at once<br/>(each chef works one dish)"]
    S2 --> S3["3. MERGE<br/>partial results<br/>(plate everything together)"]
    S3 --> R["Final result"]
```

### The Big Rule

> 🔑 **More cores = more speed.** And it's an **almost perfectly straight line**.

```mermaid
flowchart LR
    C1["2 cores"] --> P1["Base speed"]
    C2["4 cores"] --> P2["~2×"]
    C4["8 cores"] --> P4["~4×"]
    C8["16 cores"] --> P8["~8×"]
```

> If you **double the number of cores**, you can pretty much expect your query performance to **double too**. For scaling your analytics, this is an **absolute game-changer**.

---

## 4️⃣ The Pull-Based Execution Pipeline

> We've got **vectorized processing** and **parallel execution** — but how do they get orchestrated? How does the data flow between them?

### The Pull Model

> ClickHouse uses something called a **pull model**. It's **really elegant**.

```mermaid
sequenceDiagram
    participant Agg as Aggregator
    participant Expr as Expression stage
    participant Fil as Filter stage
    participant Src as Source (disk)

    Agg->>Expr: "Give me a block of data"
    Expr->>Fil: "Give me a block"
    Fil->>Src: "Give me a block"
    Src-->>Fil: Block of data
    Fil-->>Expr: Filtered block
    Expr-->>Agg: Computed block
    Note over Agg: Process, repeat
```

> **Demand-driven flow:** each stage only does work **when the stage above it asks for data**. It's a **smooth, seamless pipeline**.

### Why This Design Works

| Property | Benefit |
|---|---|
| Demand-driven | No wasted work — only pull when ready |
| Block-by-block | Natural fit for vectorized execution |
| Composable | Stages can be optimized independently |

---

## 5️⃣ X-Ray Vision: `EXPLAIN` / `EXPLAIN PIPELINE`

> This is where you get your **superpowers**. `EXPLAIN` needs to become your **best friend** as a professional.

> **Anytime a query is running slow, this is your first diagnostic tool.** It **completely eliminates guesswork** and shows you the **precise execution plan**.

### Two Forms — Know the Difference

```mermaid
flowchart LR
    subgraph E1["EXPLAIN"]
        A1["High-level LOGICAL plan"]
        A2["Chef's recipe notes"]
        A3["Which stages, in what order"]
    end

    subgraph E2["EXPLAIN PIPELINE"]
        B1["Detailed PHYSICAL plan"]
        B2["Which columns are read,<br/>how many parts scanned,<br/>how stages connect"]
        B3["⚡ For serious perf tuning"]
    end

    E1 -->|"add PIPELINE"| E2
```

### `EXPLAIN` — the logical view

```sql
EXPLAIN
SELECT toDate(order_date) AS day, sum(amount) AS revenue
FROM sales
WHERE status = 'success'
GROUP BY day;
```

> Gives you the **high-level logical plan** — the stages, in order.

### `EXPLAIN PIPELINE` — the physical view

```sql
EXPLAIN PIPELINE
SELECT toDate(order_date) AS day, sum(amount) AS revenue
FROM sales
WHERE status = 'success'
GROUP BY day;
```

> Shows you the **detailed physical plan**: which columns are being read, **how many data parts** are getting scanned, and how all the stages are connected.

### What to Look For in `EXPLAIN PIPELINE`

| Pattern | What it tells you |
|---|---|
| **`ReadFromMergeTree`** | The source — check how many granules/parts it reads |
| `Expression` | Vectorized computation stages |
| `Filter` | `WHERE`/`PREWHERE` filter |
| `Aggregating` | Group-by stage |
| `Limit` | `LIMIT`/`SAMPLE` stage |
| **`(×N)`** next to a stage | Parallelism — that stage runs N times across cores |

> For serious performance tuning, **mastering `EXPLAIN PIPELINE` is a must-have skill**.

---

## 🧠 Key Takeaways

1. **Every query goes through 4 stages**: parse → analyze/optimize → plan → execute.
2. **Vectorized execution** — process big blocks at once, not one value at a time.
3. **SIMD** applies one CPU instruction to **many values in parallel**.
4. **Massive parallelism** — ClickHouse saturates every CPU core; more cores ≈ more speed.
5. **Pull model** — demand-driven pipeline where each stage requests data from below.
6. **`EXPLAIN`** = logical plan; **`EXPLAIN PIPELINE`** = physical plan (the tuning tool).
7. Read the pipeline: find `ReadFromMergeTree`, look at the `(×N)` parallelism multiplier, and spot the slow stage.

---

## 📝 Review Questions

1. What are the **4 stages** of query execution, and what's the restaurant analogy?
2. What does **SIMD** stand for, and how does it make vectorized execution fast?
3. Explain **massive parallelism** and the "more cores = more speed" rule.
4. How does the **pull model** work? What does each stage wait for?
5. What is the difference between `EXPLAIN` and `EXPLAIN PIPELINE`?
6. In `EXPLAIN PIPELINE` output, what does `(×N)` next to a stage mean?
7. When a query is slow, what's your **first diagnostic tool**?

---

## 🔧 Try It: `sql/08_explain.sql`

> The runnable companion script — see the logical plan, the physical pipeline, compare `EXPLAIN` output across fast vs slow queries (key filter vs non-key filter), and read parallelism multipliers.

```bash
clickhouse-client --multiquery < sql/08_explain.sql
```

---

## 🔮 What's Next

> In **Chapter 14**, we explore **compression fundamentals** — why compression is the key to *speed* (not just disk savings) and how ClickHouse achieves 10× ratios.

```mermaid
flowchart LR
    C13["Chapter 13<br/>Query Execution Basics ✅"] --> C14["Chapter 14<br/>Compression Fundamentals<br/>🔜 Next"]
```

---

[← Back to Module README](../README.md) · [Next → Chapter 14: Compression Fundamentals](./14-compression-fundamentals.md)
