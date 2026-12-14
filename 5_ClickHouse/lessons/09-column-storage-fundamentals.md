# Chapter 9 — Column Storage Fundamentals

> **Module 5: ClickHouse Fundamentals** · Chapter 9 of 14
> Part of the [Data Engineering Journey](../../README.md)
> 🎯 **Goal:** See what *physically happens on disk* when you insert data — and why it makes queries fast.

> 📋 **Assumes:** columnar vs row storage (Ch 3), `MergeTree` + `ORDER BY` (Ch 8).
> **Teaches:** `.bin`/`.mrk` files, granules (8192 rows), the sparse index in RAM, immutable parts, background merging.

---

## 🗺️ Your Game Plan for This Chapter

```mermaid
flowchart LR
    A["1. The journey of<br/>an INSERT"] --> B["2. One file per column:<br/>.bin + .mrk"]
    B --> C["3. Granules:<br/>the 8192-row unit"]
    C --> D["4. The sparse index<br/>(lives in RAM)"]
    D --> E["5. Writes:<br/>immutable parts + merging"]
    E --> F["6. Two actionable<br/>rules"]
```

---

## 1️⃣ The Journey of an INSERT

> You run a basic `INSERT`. Data goes into the database. Easy, right?
> **What really happens behind the scenes?**

To understand why ClickHouse is so fast, we follow the data from the moment you hit Enter **all the way down to the physical disk**.

```mermaid
sequenceDiagram
    participant You
    participant Server as ClickHouse Server
    participant Disk as Disk

    You->>Server: INSERT INTO sales VALUES (...)
    Server->>Server: Build a new data part (in memory)
    Server->>Disk: Write .bin + .mrk files per column
    Disk-->>Server: ✅ Part written (immutable)
    Note over Disk: Background merger later<br/>combines small parts into big ones
```

---

## 2️⃣ One File Per Column: `.bin` + `.mrk`

### The Radical Rule

> For **MergeTree tables**, ClickHouse creates a **separate dedicated file for every single column**.

> If your table has **50 columns**, you're going to have **50 different data files** on disk.

For each column, ClickHouse creates **two essential file types** — like a super-organized file cabinet:

```mermaid
flowchart TB
    subgraph Column["One column (e.g. user_id)"]
        BIN[".bin file<br/>📦 actual compressed column data<br/>— the meat, the content"]
        MRK[".mrk file<br/>🔖 bookmarks / index tabs<br/>— tells ClickHouse where to find things"]
    end

    BIN --> Q["Query reads ONLY the .bin<br/>that matches your filter"]
    MRK --> Q
```

| File | Holds | Analogy |
|---|---|---|
| **`.bin`** | Raw compressed column data | The content of your folders |
| **`.mrk`** | Pointers / bookmarks | Index tabs telling you where to find things |

---

## 3️⃣ Granules: The 8192-Row Unit

### How ClickHouse Thinks About Reading

> Unlike traditional row-based DBs that read **one record at a time**, ClickHouse doesn't think in terms of individual rows when reading from disk. **It thinks in granules.**

```mermaid
flowchart LR
    subgraph Trad["Traditional DB"]
        T1["Read 1 record"]
        T2["Read 1 record"]
        T3["Read 1 record"]
    end

    subgraph CH["ClickHouse"]
        G1["Read granule<br/>8,192 values"]
    end

    Trad -->|"slow, high overhead"| Bad["❌"]
    CH -->|"efficient batching"| Good["✅"]
```

### What Is a Granule?

> A **granule** is the **smallest chunk of column values** ClickHouse will ever read from disk in one go.

- **Standard size:** by default, **8,192 rows** per granule (for any given column)
- When ClickHouse goes to disk, it's **not asking for a single value** — it's asking for a **block of 8,192 values at a time**
- This batching makes every read operation **incredibly efficient**

```mermaid
flowchart TB
    Col["user_id column (.bin file)"] --> G1["Granule 1<br/>rows 1–8192"]
    Col --> G2["Granule 2<br/>rows 8193–16384"]
    Col --> G3["Granule 3<br/>rows 16385–24576"]
    Col --> G4["..."]
```

### How `.mrk` Files Connect to Granules

> Each mark in the `.mrk` file is a **pointer** — an address that says: *"Granule number 5 for the `user_id` column starts at this exact byte offset in the `.bin` file."*

```mermaid
flowchart LR
    MRK[".mrk file<br/>(bookmarks)"] --> P1["Mark 1 → byte offset 0<br/>(Granule 1)"]
    MRK --> P2["Mark 2 → byte offset 10240<br/>(Granule 2)"]
    MRK --> P3["Mark 5 → byte offset 51200<br/>(Granule 5)"]
    P3 --> BIN[".bin file<br/>(data)"]
    BIN --> Skip["ClickHouse jumps directly<br/>to Granule 5,<br/>skips everything else"]
```

> This lets ClickHouse **jump directly to the granules it needs** and **completely ignore** — literally skip over — potentially terabytes of other data that don't match your query.

---

## 4️⃣ The Sparse Index (Lives in RAM)

### The Navigational Tool

> If granules are the **paragraphs** and marks are the **page numbers**, then the **sparse index** is the **table of contents**.

```mermaid
flowchart TB
    Col["Column data"] -->|"divided into"| G["Granules (8192 rows each)"]
    G -->|"bookmarked by"| M["Marks (.mrk)"]
    M -->|"summarized by"| SI["Sparse Index<br/>(table of contents)"]
```

### Sparse Index vs Traditional B-Tree

```mermaid
flowchart LR
    subgraph BTree["❌ Traditional B-tree"]
        BT1["Points to EVERY row"]
        BT2["Massive index"]
        BT3["Lives on disk → slow to search"]
    end

    subgraph Sparse["✅ ClickHouse sparse index"]
        SP1["Stores primary key only<br/>at START of each granule"]
        SP2["Tiny index"]
        SP3["Lives in RAM → instant lookups"]
    end

    BTree --> Slow["Slow"]
    Sparse --> Fast["⚡ Instant"]
```

| | Traditional B-tree | ClickHouse sparse index |
|---|---|---|
| Points to | **Every row** | **Start of each 8192-row granule** |
| Size | Massive | **Tiny** |
| Lives | On disk | **In RAM** |
| Lookup speed | Slow (disk search) | **Instant** |

> The sparse index is **genius in its simplicity** — so small it lives **entirely in RAM**, making lookups almost instantaneous.

---

## 5️⃣ Writes: Immutable Parts + Background Merging

### The Write Path

> Every time you run an `INSERT`, ClickHouse creates a **new self-contained directory** on disk called a **data part**.

```mermaid
flowchart LR
    I1["INSERT #1"] --> P1["Data Part 1<br/>(.bin + .mrk + metadata)"]
    I2["INSERT #2"] --> P2["Data Part 2"]
    I3["INSERT #3"] --> P3["Data Part 3"]
    P1 --> Immutable["🔒 Once written,<br/>NEVER modified"]
    P2 --> Immutable
    P3 --> Immutable
```

### Why Immutability Matters

> Once a part is written, it is **never ever modified**. This **totally eliminates complex locking mechanisms** and makes writes **blazing fast**.

### The "Small Files" Problem — and the Solution

> You might be thinking: *"Doesn't this create a ton of small files?"* — **You'd be absolutely right.**
> But ClickHouse has a **really clever solution** for this.

```mermaid
flowchart LR
    S1["Small Part 1"] --> M["Background Merger<br/>(always running)"]
    S2["Small Part 2"] --> M
    S3["Small Part 3"] --> M
    M --> Big["Big Optimized Part<br/>(sorted, merged)"]
```

> In the background, a **completely separate process** is always running — looking for small, similar parts and **merging them together** into new, larger, more optimized parts — **sorting the data as it goes**.

---

## 6️⃣ Two Actionable Rules

> Understanding this architecture isn't just academic — it **directly tells you how to design your tables and data pipelines**.

```mermaid
flowchart TB
    Arch["Storage architecture<br/>(what you just learned)"] --> R1["Rule 1:<br/>INSERT IN LARGE BATCHES"]
    Arch --> R2["Rule 2:<br/>CHOOSE ORDER BY CAREFULLY"]

    R1 --> R1a["10,000+ rows per INSERT<br/>→ fewer tiny parts<br/>→ less background merge work"]
    R2 --> R2a["More selective ORDER BY key<br/>→ more granules skipped<br/>→ massive perf gains"]
```

### Rule 1: Insert in Large Batches

> Think **10,000 rows or more** as a good starting point.
> This prevents creating tons of tiny parts and **reduces the work the background merge process has to do**.

### Rule 2: Choose Your `ORDER BY` Key Very Carefully

> This is your **primary key** — and the **more selective it is**, the **more granules your queries can skip**, which leads to massive performance gains.

---

## 🧠 The Big Picture

> Every single feature we've talked about — the column files, the 8,192-row granules, the in-memory sparse index, the background merging — is designed to do **one simple thing**:
>
> **Minimize the amount of work and physical distance the system has to travel** to find the exact data your query needs on that disk.

```mermaid
mindmap
  root((Column Storage<br/>Fundamentals))
    One file per column
      .bin = data
      .mrk = bookmarks
    Granules
      8192 rows each
      Smallest read unit
    Sparse index
      Table of contents
      Lives in RAM
      Instant lookups
    Immutable parts
      Write once, never change
      Fast inserts
    Background merging
      Combines small parts
      Sorts as it goes
    Actionable rules
      Large batch INSERTs
      Selective ORDER BY key
```

---

## 🧠 Key Takeaways

1. **One file per column** — `.bin` (data) + `.mrk` (bookmarks).
2. **Granules** = the smallest read unit — **8,192 rows** by default.
3. **`.mrk` marks** = byte-offset pointers into `.bin`.
4. **Sparse index** = table of contents — one key per granule — lives **in RAM**.
5. **Immutable data parts** — writes are fast because nothing is modified in place.
6. **Background merging** combines small parts into big optimized ones.
7. **Two rules:** batch your `INSERT`s (10k+ rows); choose a **selective `ORDER BY` key**.

---

## 📝 Review Questions

1. What are the two file types created per column, and what does each hold?
2. What is a **granule**, and what is its default size?
3. How does a `.mrk` mark connect a granule to its bytes in the `.bin` file?
4. Why does ClickHouse's sparse index fit **in RAM** while a B-tree doesn't?
5. What is an **immutable data part**, and why does immutability make writes fast?
6. What problem does background merging solve, and how?
7. What are the **two actionable rules** for table design from this chapter?

---

## 🔮 What's Next

> Storing data is only half the battle. In **Chapter 10**, we pull data back out efficiently — **basic SQL queries** and our first real analytics commands.

```mermaid
flowchart LR
    C9["Chapter 9<br/>Column Storage Fundamentals ✅"] --> C10["Chapter 10<br/>Basic SQL Queries<br/>🔜 Next"]
```

---

[← Back to Module README](../README.md) · [Next → Chapter 10: Basic SQL Queries](./10-basic-sql-queries.md)
