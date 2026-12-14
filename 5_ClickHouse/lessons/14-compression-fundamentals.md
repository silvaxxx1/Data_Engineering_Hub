# Chapter 14 — Compression Fundamentals

> **Module 5: ClickHouse Fundamentals** · Chapter 14 of 14
> Part of the [Data Engineering Journey](../../README.md)
> 🎯 **Goal:** Understand why compression is the key to *speed* — not just disk savings.

> 📋 **Assumes:** columnar storage (Ch 3), granules (Ch 9), vectorized execution (Ch 13).
> **Teaches:** compression as a *performance* lever, the disk I/O trade-off, why columnar enables 10× ratios, and the codec landscape.

---

## 🗺️ Your Game Plan for This Chapter

```mermaid
flowchart LR
    A["1. The common<br/>assumption (wrong)"] --> B["2. The real job:<br/>make queries faster"]
    B --> C["3. The 10× math:<br/>disk I/O vs CPU"]
    C --> D["4. Why columnar<br/>compresses so well"]
    D --> E["5. Codecs &<br/>practical guidance"]
```

---

## 1️⃣ The Common Assumption (Wrong)

> If you've come from other database systems, you're probably hardwired to think that **compression is all about shrinking your data to save on storage costs**.
>
> In the ClickHouse world, that's **just scratching the surface**.

```mermaid
flowchart LR
    subgraph Old["❌ Traditional mindset"]
        O1["Compression =<br/>save disk space"]
        O2["Nice-to-have"]
        O3["Storage cost optimization"]
    end

    subgraph New["✅ ClickHouse mindset"]
        N1["Compression =<br/>make queries FASTER"]
        N2["Performance lever"]
        N3["Disk I/O reduction"]
    end

    Old -->|"flip the framing"| New
```

---

## 2️⃣ The Real Job: Make Queries Faster

> **The most important thing to get straight right from the beginning:**
> In ClickHouse, compression's **number one job** is to make your queries **run faster**. Period.

> Saving disk space is a **fantastic side effect**.
> The **real win** — the main event — is **performance**.
> And it all comes down to **one thing**: **reducing disk I/O**.

```mermaid
flowchart TB
    C["Compression"] --> S["Side effect:<br/>disk savings ✅"]
    C --> P["MAIN EVENT:<br/>⚡ faster queries"]
    P --> IO["Reduces disk I/O"]
    IO --> Speed["Less data to read<br/>= faster"]
```

---

## 3️⃣ The 10× Math: Disk I/O vs CPU

### The Bottleneck

> To really get this, we need to talk about the **biggest, baddest bottleneck** in almost any analytical query: **reading data off disk**.

### The Scenario

> Your query needs to scan a **10 GB dataset**.
> - **Without compression:** the system has to physically pull all **10 GB** off disk. No way around it.

Now apply a **typical 10× compression ratio**:

```mermaid
flowchart LR
    subgraph Uncompressed["❌ No compression"]
        U1["Read 10 GB from disk"]
        U2["Slow disk I/O"]
    end

    subgraph Compressed["✅ 10× compression"]
        C1["Read only 1 GB from disk"]
        C2["⚡ 10× less I/O"]
    end

    Uncompressed -->|"compress"| Compressed
```

> All of a sudden, the system only needs to read **1 GB** from disk.

### "But doesn't the CPU have to decompress?"

> You're absolutely right — **it does**. But here's the **magic**:

```mermaid
flowchart LR
    Disk["Disk read<br/>10 GB vs 1 GB"] -->|"10× saving"| Wins["Win"]
    CPU["CPU decompression<br/>🧠 insanely fast"] -->|"tiny cost"| Wins
    Wins --> Result["🎯 Fantastic trade:<br/>tiny CPU time<br/>for huge disk-wait savings"]
```

> **Modern CPUs are insanely fast.** They can decompress data **orders of magnitude faster** than even the quickest SSDs can read it.
>
> We're making a **fantastic trade**: a **tiny bit of CPU time** to save a **huge amount of time waiting on disk**.

---

## 4️⃣ Why Columnar Compresses So Well

> This is where ClickHouse's **columnar architecture** becomes a total superpower.

### Homogeneous Streams

> Because it stores data **by column**, you get **beautiful homogeneous streams of data** — **all the integers lined up together, all the timestamps together, and so on**.

```mermaid
flowchart LR
    subgraph Col["Columnar = homogeneous"]
        C1["country column:<br/>India, India, India, ..."]
        C2["Same type, similar values"]
        C3["👉 compression algorithms<br/>LOVE this"]
    end
```

### What Compression Algorithms Can Do

| Algorithm | Exploits | Example |
|---|---|---|
| **RLE** (Run-Length Encoding) | Repeats | `India × 200M` → 1 value + count |
| **Delta** | Monotonic numeric sequences | timestamps: store `+1s, +1s, +1s` |
| **Dictionary** | Low-cardinality strings | `'Mumbai'` → `1`, `'Delhi'` → `2` |
| **LZ4** (default) | General-purpose | fast + moderate ratio |
| **ZSTD** | Stronger compression | slower but smaller |

```mermaid
flowchart TB
    Col["Columnar data<br/>(homogeneous)"] --> RLE["RLE<br/>repeats"]
    Col --> Delta["Delta<br/>sorted sequences"]
    Col --> Dict["Dictionary<br/>low-cardinality strings"]
    Col --> LZ["LZ4 / ZSTD<br/>general-purpose"]
    RLE --> High["🎯 10×+ compression"]
    Delta --> High
    Dict --> High
    LZ --> High
```

---

## 5️⃣ Codecs & Practical Guidance

### ClickHouse Compression Codecs

```mermaid
flowchart LR
    subgraph Codecs["Available codecs"]
        LZ4["LZ4<br/>⭐ default<br/>fast, moderate ratio"]
        ZSTD["ZSTD<br/>stronger ratio<br/>slower"]
        LZ["LZ4HC<br/>LZ4 high compression"]
        DL["Delta / DoubleDelta<br/>for numeric sequences"]
        T64["T64<br/>for integers"]
        GZIP["GZIP / Brotli<br/>compatibility"]
    end
```

### Choosing a Codec

| Codec | Speed | Ratio | When to use |
|---|---|---|---|
| **`LZ4`** (default) | ⚡ Fast | Good | Most cases — great default |
| **`ZSTD`** | Slower | Better | Archive, cold data |
| **`Delta`** | Fast | Excellent | Sorted numeric/timestamp columns |
| **`DoubleDelta`** | Fast | Excellent | Monotonic sequences |
| **`T64`** | Fast | Good | Integer columns |
| **`GZIP`/`Brotli`** | Slow | High | Interop, rare |

### Default Behavior

> ClickHouse applies **LZ4** to columns by default — a **great trade** between compression ratio and decompression speed.

### Per-Column Codecs

> You can override per column via `CODEC(...)`:

```sql
CREATE TABLE metrics
(
    ts     DateTime CODEC(Delta, ZSTD),
    value  Float64  CODEC(ZSTD),
    label  String   CODEC(LZ4)
)
ENGINE = MergeTree()
ORDER BY ts;
```

> 💡 **Pro tip:** match the codec to the data shape — `Delta` for sorted timestamps, `ZSTD` for high-value-slow-to-decompress columns, `LZ4` for the rest.

---

## 🧠 The Virtuous Cycle (Closing the Loop)

> Look at how everything from this module fits together — **the complete picture**:

```mermaid
flowchart LR
    A["Columnar storage<br/>(Ch 3)"] --> B["Homogeneous<br/>column files"]
    B --> C["10× compression<br/>(Ch 14)"]
    C --> D["Less data on disk"]
    D --> E["Less disk I/O"]
    E --> F["Faster queries ⚡"]
    F --> G["Still columns, still homogeneous"]
    G --> B
```

> Compression isn't a separate optimization — it's **the natural consequence of columnar storage**. And once you have it, **less data means faster queries**.

---

## 🧠 Key Takeaways

1. **Compression in ClickHouse is a PERFORMANCE feature** — disk savings is a side effect.
2. **The bottleneck is disk I/O** — compression reduces bytes read.
3. **10× compression** = 10× less disk read — **CPU decompression is virtually free** compared to disk.
4. **Columnar = homogeneous data** = compression algorithms' dream.
5. **LZ4 is the default** — fast, moderate ratio — a great default.
6. **Match codec to data** — `Delta` for sorted timestamps, `ZSTD` for cold data, `LZ4` for most.
7. **Virtuous cycle**: columnar → compression → less data → faster queries → (loop).

---

## 📝 Review Questions

1. What is compression's **number one job** in ClickHouse?
2. Why is saving disk space described as a "side effect"?
3. Walk through the **10× math**: 10 GB dataset → how much is read with 10× compression?
4. Why isn't CPU decompression a bottleneck?
5. Why does **columnar storage** compress so well? Give two examples of algorithms that exploit it.
6. What is the **default codec** in ClickHouse, and why is it a good default?
7. When would you choose `Delta` over `LZ4` for a column?
8. Describe the **virtuous cycle** linking Ch 3 (columnar), Ch 9 (granules), and Ch 14 (compression).

---

## 🔮 End of Module 5: ClickHouse Fundamentals

> You've completed **all 14 chapters** of the ClickHouse Fundamentals module.

```mermaid
flowchart LR
    C1["Ch 1–4<br/>Concepts"] --> C2["Ch 5–6<br/>Setup"]
    C2 --> C3["Ch 7–9<br/>Types & Storage"]
    C3 --> C4["Ch 10–14<br/>Querying & Speed"]
    C4 --> Done["🎉 Module Complete"]
```

> **What you now know:**
> - Why ClickHouse is uniquely fast (columnar, vectorized, parallel, compressed)
> - How to install, connect, and configure it
> - How to design types and tables with MergeTree
> - What physically happens on disk (`.bin`/`.mrk`, granules, sparse index, immutable parts)
> - How to query, filter, aggregate, and explain ClickHouse *the ClickHouse way*
> - Why compression is the final piece of the performance puzzle
>
> **Next:** Advanced ClickHouse (Module 6) — deeper SQL, distributed clusters, real-time pipelines.

---

[← Back to Module README](../README.md) · [↑ Module 5 Complete](../README.md)

---

*End of Module 5: ClickHouse Fundamentals*
```
