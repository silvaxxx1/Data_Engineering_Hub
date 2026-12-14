
# Chapter 7 — ClickHouse Data Types

> **Module 5: ClickHouse Fundamentals** · Chapter 7 of 14
> Part of the [Data Engineering Journey](../../README.md)
> 🎯 **Goal:** Learn why data types are a *performance decision* — and pick the right ones.

> 📋 **Assumes:** basic SQL types (INT, VARCHAR, DATE, etc.) from [`2_SQL_Speedrun`](../2_SQL_Speedrun/).
> **Teaches:** which ClickHouse types to pick and *why it matters more here*.

---

## 🗺️ Your Game Plan for This Chapter

```mermaid
flowchart LR
    A["1. Why types matter<br/>MORE in columnar"] --> B["2. Standard<br/>toolkit"]
    B --> C["3. Advanced<br/>power tools"]
    C --> D["4. The Nullable<br/>trap ⚠️"]
    D --> E["5. Cheat sheet"]
```

---

## 1️⃣ Why Types Matter More Here

> You already know data types exist. The ClickHouse question is **which type, and why it matters more here** — because in a columnar store, the type decides how the **entire column file** is compressed.

### The Impact

```mermaid
flowchart LR
    T["Wrong type<br/>(e.g. Int64 for age)"] --> W["Wastes disk space<br/>CPU reads more than needed"]
    G["Right tight type<br/>(e.g. Int8 for age)"] --> B["Better compression<br/>⚡ Lightning-fast queries"]
```

> In a row-based DB, a fat type costs you a few bytes per row.
> In ClickHouse, it costs you **bytes × rows** across an entire column file — and that file is what gets read.

---

## 2️⃣ The Standard Toolkit

### Numbers — Be Precise, Be Efficient

> 💡 It's so tempting to default to `Int64` and call it a day. But **every single time you do, a little performance bleeds away**. In ClickHouse, **being precise means being efficient**.

### The 7-Byte Revelation

```mermaid
flowchart LR
    A["Age column:<br/>Int8 instead of Int64"] --> B["Saves 7 bytes/row"]
    B --> C["1 billion rows"]
    C --> D["= 7 GB saved on disk<br/>+ 7 GB less to read per query"]
    D --> E["🎯 A genuine game-changer"]
```

> Scale that 7-byte saving to a **billion-row table**: you just saved **7 GB of disk space** — and **7 GB of memory** that doesn't have to be read during a query.

### Integer / Float / Decimal Picks

| Type | Use for |
|---|---|
| **`UInt32`** | Positive integers only — user IDs (never negative) |
| **`Int8` / `UInt8`** | Small ranges (age 0–120) |
| **`Float64`** | Scientific data where absolute precision isn't #1 |
| **`Decimal`** | 💰 **MONEY — non-negotiable** |

> ⚠️ Using a **Float for financial data** can create tiny rounding errors that become **huge problems** down the line. Trust me — that's not a conversation you want to have.

### Text — String vs FixedString

```mermaid
flowchart TB
    T{"Text length?"} --> S["Variable length<br/>(user comment, log message)"]
    T --> F["Always exact length<br/>(3-letter currency code)"]
    S --> ST["Use String<br/>Simple"]
    F --> FS["Use FixedString(N)<br/>Skips length-checking every value"]
    FS --> Perf["Small but real perf bump<br/>across millions of rows"]
```

### Dates — Stored as Numbers!

> ClickHouse doesn't see `January 1st, 2024` — it sees **a number**: days or seconds since a specific epoch.

```mermaid
flowchart LR
    D["'2024-01-01'"] --> N["Stored as number<br/>(days/seconds since epoch)"]
    N --> M["date + 7 days = integer add"]
    M --> S["⚡ Super fast simple integer math"]
    S --> R["Huge reason date-based<br/>analytics are so fast"]
```

---

## 3️⃣ Advanced Power Tools

> Specialized data types that let you **solve complex analytics problems** in ways that would be slow or awkward in a traditional database.

```mermaid
mindmap
  root((Specialized Types))
    Array
      List inside a single row
      Blog post + tags
      Avoids expensive JOINs
    Map
      Mini key-value DB in a cell
      Semi-structured events
      No dozens of columns
    Enum
      Small fixed set
      Integer speed
      String readability
```

### 📦 Array — A Total Game-Changer

Store a **whole list of items inside a single row**.

**Example:** A blog post with tags.
- **Traditional:** separate `tags` table + expensive JOIN every time
- **ClickHouse:** store an **array of tag IDs right inside the row** → avoids the JOIN = **massive performance win**

```mermaid
flowchart LR
    subgraph Trad["❌ Traditional"]
        P1["blog_posts"] -->|JOIN| T1["tags"]
        T1 --> R1["Expensive every query"]
    end

    subgraph CH["✅ Array"]
        P2["blog_posts<br/>tags: [101, 202, 303]"]
        P2 --> R2["Read together, no JOIN"]
    end
```

### 🗝️ Map — Mini Key-Value DB in a Cell

> Like having a **tiny little key-value database tucked inside a single cell**.

Perfect for **semi-structured data** where attributes vary:

- Event 1 → `{user_id: 42, page: '/home'}`
- Event 2 → `{item_id: 501, price: 25.00}`

A Map handles all that flexibility **without dozens of columns**.

### 🏷️ Enum — Integer Speed, String Readability

For columns with a **small fixed set** of values — like `status`:
- Behind the scenes: a super-efficient **tiny number**
- When queried: **human-readable text**

| Stored | Displayed |
|---|---|
| `1` | `pending` |
| `2` | `success` |
| `3` | `failed` |

> **The best of both worlds** — the performance of an integer with the readability of a string.

---

## 4️⃣ ⚠️ The Nullable Trap

> A feature that looks totally harmless — but can **quietly kill your query performance** if you're not paying attention.

**Question from Postgres/SQL Server devs:** *"Can I just use NULLs?"*

**Short answer:** Yes — but with a **huge flashing neon asterisk** that says *performance warning*.

### Why Nullable Hurts

When you make a column `Nullable`, ClickHouse creates a **separate file on disk** called a `null_map` — to track which rows have values and which are null.

```mermaid
flowchart LR
    N["Nullable column"] --> F1["data.bin<br/>(actual values)"]
    N --> F2["null_map.bin<br/>(separate file!)"]
    F1 --> R["Query reads TWO files<br/>instead of one"]
    F2 --> R
    R --> S["⚠️ Extra disk I/O<br/>adds up + slows you down"]
```

> Every time you query that column, ClickHouse has to **read from two files instead of just one**.

### ✅ The Pro Move

> **Avoid `Nullable` if you can.** Use a **sensible default value** instead.

| Instead of Nullable... | Use... |
|---|---|
| `Nullable(Int32)` | `Int32` with `0` default |
| `Nullable(String)` | `String` with `''` default |
| `Nullable(Date)` | `Date` with epoch or sentinel date |

---

## 5️⃣ 📋 Cheat Sheet: Common Data → Best Type

| Data | Best ClickHouse type |
|---|---|
| IDs | `UInt32` |
| Age | `Int8` / `UInt8` |
| Event timestamps | `DateTime` |
| Money | `Decimal(10, 2)` |
| Lists of things | `Array` |
| Semi-structured events | `Map` |
| Status (fixed set) | `Enum8` |
| Fixed-length codes | `FixedString(N)` |
| Web traffic | `IPv4` (purpose-built!) |
| Scientific measurements | `Float64` |

---

## 🧠 Key Takeaways

1. In columnar DBs, **type choice = performance decision** (bytes × rows per column file).
2. Prefer **tight, precise integers** (Int8 vs Int64 saves GBs at scale).
3. **Money → Decimal**, never Float.
4. **`String`** for variable text, **`FixedString(N)`** for exact length.
5. Dates are stored as **numbers** → fast integer math.
6. **Array** avoids JOINs; **Map** handles semi-structured; **Enum** = integer speed + string readability.
7. **Avoid `Nullable`** — it creates a `null_map` file → doubles disk I/O. Use sensible defaults.

---

## 📝 Review Questions

1. Why is data type choice **more critical** in ClickHouse than in a traditional row-based DB?
2. How much space do you save on a **billion-row table** by using `Int8` for age instead of `Int64`?
3. Why must money use `Decimal` and never `Float`?
4. When would you choose `FixedString(N)` over `String`?
5. How does ClickHouse store dates internally, and why does it matter?
6. What does `Array` save you from in the blog-post-tags example?
7. What problem does `Map` solve for semi-structured events?
8. Why is `Enum` described as "the best of both worlds"?
9. What is the `null_map` file, and what does it cost you?
10. What's the pro move to avoid `Nullable`?

---

## 🔧 Try It: `sql/03_data_types.sql`

> The runnable companion script — create tables exercising **every type**, measure storage, and see the Nullable vs non-Nullable difference firsthand.

```bash
clickhouse-client --multiquery < sql/03_data_types.sql
```

---

## 🔮 What's Next

> In **Chapter 8**, we take this entire toolkit and use it to construct our **very first databases and tables** — introducing **table engines**.

```mermaid
flowchart LR
    C7["Chapter 7<br/>Data Types ✅"] --> C8["Chapter 8<br/>Creating DBs & Tables<br/>🔜 Next"]
```

---

[← Back to Module README](../README.md) · [Next → Chapter 8: Creating Databases & Tables](./08-creating-databases-and-tables.md)

