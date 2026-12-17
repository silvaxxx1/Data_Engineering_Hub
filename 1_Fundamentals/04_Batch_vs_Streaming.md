# Batch vs Streaming and Ingestion Patterns

![alt text](assets/image18.png)
---

## 🎯 What Is It?

**Ingestion** is how data gets from a source into your platform. Three decisions shape every pipeline:

1. **When** you process data: in batches or continuously (batch or streaming)
2. **How much** you move each time: everything, only what changed, or every change as it happens
3. **How safely** you can run it again after a failure (idempotency)

---

## 1. Where Data Comes From

| Source | Typical ingestion approach | Watch out for |
|:---|:---|:---|
| **Database** | Query it on a schedule, or read its change log (CDC) | Load on the production database |
| **API** | Call it repeatedly and page through results | Rate limits, pagination, changing responses |
| **Files** | Pick up files that appear in a folder or bucket | Half-written files, duplicates, renamed columns |
| **Events** | Subscribe to a stream such as Kafka | Ordering, duplicates, late arrival |

**Pull or push?** In a **pull** model your pipeline asks the source for data. In a **push** model the source sends data to you. Pulling gives you control over timing and rate. Pushing gives fresher data but requires the source to cooperate.

---

## 2. Batch vs Streaming

- **Batch:** collect data for a period, then process it in one run. Example: a nightly job that loads yesterday's orders.
- **Streaming:** process each event shortly after it happens. Example: a fraud check on every payment.
- **Micro-batch:** very small batches every few seconds. Spark Structured Streaming works this way by default.

```mermaid
flowchart LR
    subgraph Batch
        b1["Events pile up<br/>all day"] --> b2["Nightly job"] --> b3["Report ready next morning"]
    end
    subgraph Streaming
        s1["Event"] --> s2["Processed in seconds"] --> s3["Dashboard updates"]
    end
```

| | Batch | Streaming |
|:---|:---|:---|
| **Latency** | Minutes to hours | Seconds or less |
| **Complexity** | Lower | Higher: ordering, late data, state |
| **Cost** | Compute runs only during the job | Compute runs all the time |
| **Reprocessing** | Rerun the job | Harder; needs replayable storage such as Kafka |
| **Typical use** | Reports, warehouse loads, ML training sets | Alerts, fraud, live features |

**The question to ask:** *what does it cost the business if this data is an hour late?* If the answer is "nothing", use batch.

---

## 3. How Much to Load

```mermaid
flowchart TB
    Q{"Does the source<br/>mark changes?"} -->|"No, and the table is small"| F["Full load<br/>copy everything each run"]
    Q -->|"Yes: an updated_at column"| I["Incremental load<br/>only rows newer than the last run"]
    Q -->|"Need deletes and every change"| C["CDC<br/>read the database change log"]
```

| Pattern | How it works | Watch out for |
|:---|:---|:---|
| **Full load** | Replace the target with a fresh copy | Slow and costly as data grows |
| **Incremental** | Remember a *watermark* (the latest `updated_at` seen) and fetch rows after it | Misses deletes; relies on a trustworthy `updated_at` |
| **CDC** (change data capture, from lesson 01) | Read inserts, updates and deletes from the database's log, for example with Debezium | More moving parts to run |
| **Insert-only** | Append every new version as a new row | Table grows; query for the latest row |

---

## 4. Idempotency: Safe to Run Twice

A pipeline is **idempotent** if running it twice gives the same result as running it once.

You need this because jobs fail halfway, get retried, or are rerun to fix a bug. A pipeline that duplicates rows on every retry cannot be trusted.

Two common ways to get it:

- **Overwrite the slice you are rewriting.** For example, replace the whole partition for 2024-06-01 on each run.
- **Upsert by key.** Update the row if the key exists, insert it if not.

### A Worked Example

An incremental load with a watermark and an upsert, using SQLite so it runs anywhere. The same `ON CONFLICT` syntax works in PostgreSQL (write `EXCLUDED` instead of `excluded`).

```python
import sqlite3

db = sqlite3.connect(":memory:")
db.executescript("""
CREATE TABLE source (id INTEGER PRIMARY KEY, name TEXT, updated_at TEXT);
CREATE TABLE target (id INTEGER PRIMARY KEY, name TEXT, updated_at TEXT);
CREATE TABLE etl_state (last_seen TEXT);
INSERT INTO etl_state VALUES ('1970-01-01');
INSERT INTO source VALUES (1, 'Amna', '2024-06-01'), (2, 'Omer', '2024-06-02');
""")

def load_incremental():
    (last_seen,) = db.execute("SELECT last_seen FROM etl_state").fetchone()
    rows = db.execute(
        "SELECT id, name, updated_at FROM source WHERE updated_at > ?", (last_seen,)
    ).fetchall()
    db.executemany(
        """INSERT INTO target VALUES (?, ?, ?)
           ON CONFLICT(id) DO UPDATE
           SET name = excluded.name, updated_at = excluded.updated_at""",
        rows,
    )
    if rows:
        db.execute("UPDATE etl_state SET last_seen = ?", (max(r[2] for r in rows),))
    return len(rows)

print("run 1 loaded", load_incremental())   # 2
print("run 2 loaded", load_incremental())   # 0: nothing new

db.execute("UPDATE source SET name = 'Amna K', updated_at = '2024-06-03' WHERE id = 1")
print("run 3 loaded", load_incremental())   # 1: only the changed row

db.execute("UPDATE etl_state SET last_seen = '1970-01-01'")   # simulate a retry from scratch
print("retry loaded", load_incremental())   # 2 rows again...
print(db.execute("SELECT COUNT(*) FROM target").fetchone()[0], "rows in target")  # ...but still 2

try:   # what a plain INSERT would have done on that retry
    db.executemany("INSERT INTO target VALUES (?, ?, ?)",
                   db.execute("SELECT * FROM source").fetchall())
except sqlite3.IntegrityError as e:
    print("plain INSERT on retry fails:", e)
```

```
run 1 loaded 2
run 2 loaded 0
run 3 loaded 1
retry loaded 2
2 rows in target
plain INSERT on retry fails: UNIQUE constraint failed: target.id
```

The retry processed rows again, yet the target has no duplicates. That is idempotency. A table without a primary key would not have complained: it would have silently held four rows.

---

## 5. Streaming Vocabulary

### Event Time vs Processing Time

**Event time** is when something happened. **Processing time** (or arrival time) is when your system saw it. They differ whenever a phone is offline, a network is slow, or a queue backs up.

Count events in 10-minute windows, once by each clock:

```python
from collections import Counter

# (event_time, arrival_time) in minutes after 12:00
events = [(1, 1), (4, 4), (9, 12), (11, 11)]   # the third event arrived 3 minutes late
window = lambda minute: f"12:{(minute // 10) * 10:02d}"

by_event   = Counter(window(e) for e, a in events)
by_arrival = Counter(window(a) for e, a in events)
print("by event time  :", dict(sorted(by_event.items())))
print("by arrival time:", dict(sorted(by_arrival.items())))
```

```
by event time  : {'12:00': 3, '12:10': 1}
by arrival time: {'12:00': 2, '12:10': 2}
```

The late event belongs to the 12:00 window. Counting by arrival time puts it in the wrong one. For business questions, use event time.

### Late Data and Watermarks

A streaming job cannot wait forever for late events. A **watermark** is a rule such as "wait up to 10 minutes for stragglers, then close the window." Events later than that are dropped or handled separately.

### Delivery Guarantees

| Guarantee | Meaning | Risk |
|:---|:---|:---|
| **At-most-once** | Each message is delivered zero or one time | Can lose data |
| **At-least-once** | Delivered one or more times | Can duplicate |
| **Exactly-once** | Delivered once | Hard and costly to achieve |

A common recipe: **at-least-once delivery plus idempotent writes.** You get the effect of exactly-once without needing it from the transport.

---

## 6. Ingesting From APIs and Files

### APIs

- **Pagination:** results come in pages. Loop until there are no more, and save your position.
- **Rate limits:** the API allows only so many calls a minute. Slow down or you will be blocked.
- **Retries with backoff:** when a call fails, wait, then retry, waiting longer each time.
- **Changing responses:** fields get added or renamed. Don't let that crash the pipeline silently.

### Files

- **Half-written files:** only process a file once its upload is complete (for example, wait for a marker file or a stable size).
- **Duplicates:** the same file can arrive twice. Track which files you have already loaded.
- **Schema drift:** a new or renamed column shows up. Decide in advance whether to fail, ignore it, or load it.

For data quality checks on what you load, see lesson 05. For scheduling and retrying these jobs, see lesson 06.

---

## ⚠️ Pitfalls

- **Choosing streaming because it sounds modern.** It costs more to build and run. Prove you need low latency first.
- **Trusting `updated_at`.** If some code path forgets to set it, those changes are never loaded.
- **Forgetting deletes.** Incremental loads can't see deleted rows. Use CDC or soft-delete flags.
- **Non-idempotent loads.** A plain `INSERT` that is retried creates duplicates or errors.
- **Counting by arrival time** in streaming windows, which gives wrong totals around boundaries.
- **Ignoring schema changes.** A renamed column is a common cause of silent bad data.

## 🧠 Rule of Thumb

> Start with batch. Make every load idempotent. Move to streaming only when waiting costs real money.

## 🧩 Concepts Introduced

Ingestion · pull vs push · batch · streaming · micro-batch · full load · incremental load · watermark · CDC · idempotency · upsert · event time vs processing time · delivery guarantees · schema drift

---

## ✅ Check Yourself

1. A dashboard is read once a day at 9 a.m. Batch or streaming? Why?
2. Name two things an incremental load based on `updated_at` can get wrong.
3. Why is a plain `INSERT` a bad choice for a job that may be retried?
4. A mobile app sends events that sometimes arrive hours late. Should you count daily active users by event time or arrival time?
5. What does "at-least-once delivery plus idempotent writes" give you?
6. **Practice:** adapt the worked example to load `orders` from `bookstore_db` incrementally, and prove it is idempotent by resetting the watermark and rerunning.

<details>
<summary>Answers</summary>

1. Batch. Nobody benefits from fresher data than the next morning.
2. It misses deleted rows, and it misses changes made without updating `updated_at`.
3. A retry inserts the same rows again, creating duplicates or key errors.
4. Event time. Arrival time would count a day's activity on the wrong day.
5. The effect of exactly-once processing, without needing exactly-once delivery.
6. Use the order's primary key for the upsert and its update timestamp (or creation time, if updates don't exist) as the watermark. The row count in the target must not change after resetting the watermark and rerunning.

</details>

**Next:** `05_Data_Quality_and_Contracts.md`