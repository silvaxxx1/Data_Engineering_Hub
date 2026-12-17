# Orchestration

---

## 🎯 What Is It?

**Orchestration** is scheduling, running and monitoring the steps of a data workflow in the right order, and dealing with failures when they happen.

A single pipeline script is easy to run by hand. A real platform has dozens of jobs that depend on each other: the revenue report must not run before the orders have loaded, and a failed load must not silently produce yesterday's numbers. Orchestration is what keeps all of that coordinated.

In lesson 01 it appeared as one of the undercurrents. This lesson teaches the concepts, so that when you meet a tool such as Airflow you will recognise every idea in it.

---

## 1. The Core Ideas

### Tasks and Dependencies: the DAG

A workflow is a set of **tasks**. Some must wait for others, and those relationships form a **DAG**: a *directed acyclic graph*. "Directed" means each arrow has a direction. "Acyclic" means there are no loops: a task can never depend, directly or indirectly, on itself.

```mermaid
flowchart LR
    E["extract"] --> C["clean"] --> L["load"] --> Q["quality_check"] --> R["report"]
    L --> M["update_ml_features"]
```

Tasks with no dependency between them, such as `report` and `update_ml_features` above, can run **in parallel**.

### What an Orchestrator Does

```mermaid
flowchart TB
    S["Scheduler<br/>decides what should run, and when"] --> W["Workers<br/>run the tasks"]
    W --> DB[("Metadata store<br/>records every run and its state")]
    S --> DB
    DB --> UI["UI and alerts<br/>what ran, what failed"]
```

- **Scheduler:** knows the DAG and the schedule, and starts tasks when their dependencies are done.
- **Workers:** execute the tasks.
- **Metadata store:** remembers which runs succeeded, failed or are waiting. This state is what makes reruns and backfills possible.
- **UI and alerts:** show you the state and tell you when something breaks.

### Orchestration Is Not Processing

An orchestrator **tells** other systems to do work. It should not do heavy work itself. A task typically says "run this Spark job", "run these dbt models" or "execute this SQL", then waits for the result. Putting large data processing inside the orchestrator's own workers is a common mistake.

---

## 2. Scheduling

### Time-Based Schedules

The classic format is **cron**: five fields for minute, hour, day of month, month and day of week.

| Cron | Meaning |
|:---|:---|
| `0 6 * * *` | Every day at 06:00 |
| `*/15 * * * *` | Every 15 minutes |
| `0 2 * * 1` | Every Monday at 02:00 |
| `30 1 1 * *` | The 1st of each month at 01:30 |

Always know which **time zone** a schedule runs in. Many teams use UTC for jobs to avoid daylight-saving surprises.

### Event-Driven Schedules

Instead of a clock, a workflow can start when something happens:

- **A file arrives** in a bucket, using a *sensor* that waits and checks
- **Upstream data is updated**, often called data-aware or asset-based scheduling
- **A message arrives** on a queue

Waiting for the real condition is more reliable than guessing "the file is usually there by 06:00".

### The Logical Date

Every run is tied to a **logical date** (also called the data interval): the slice of data it is responsible for, not the moment it executes. A daily run for 2024-06-01 may execute at 06:00 on 2024-06-02, because the day had to finish first.

Use the logical date in your queries, **never** "now":

```sql
-- Wrong: gives a different answer depending on when you run it
SELECT * FROM orders WHERE created_at >= CURRENT_DATE;

-- Right: the run's logical date is passed in as a parameter
SELECT * FROM orders WHERE created_at >= :run_date AND created_at < :run_date + 1;
```

This is what makes retries and backfills correct. It builds on the idempotency idea from lesson 04.

---

## 3. When Things Go Wrong

### Retries

Many failures are temporary: a network blip, a rate limit, a database restart. **Retries** run a failed task again, usually with a delay that grows each time (*backoff*). Permanent errors, such as a bug or a bad credential, should fail fast after a few attempts and alert someone.

**Retries are only safe if the task is idempotent** (lesson 04). A retry of a task that appends rows would duplicate them.

### Timeouts and Alerts

- **Timeout:** stop a task that hangs, so it does not block everything behind it.
- **Alerting:** notify a person (Slack, email, a pager) when a task fails after its retries, or when a run takes far longer than usual.
- **SLA or deadline:** "the report must be ready by 08:00". Alert if it will not be.

### Dependencies When Something Fails

By default, a task runs only if all its upstream tasks succeeded, and downstream tasks are skipped when something fails. This is what stops a report from being built on a failed load. Orchestrators also let you choose other rules, such as "run anyway" for a cleanup task.

### Backfills

A **backfill** runs a workflow for past dates. You need one when you fix a bug and must recompute history, when you add a new pipeline that needs past data, or after an outage.

A backfill works only if:
- tasks are **idempotent**, so reruns are safe
- tasks use the **logical date**, so each run processes the right slice
- you limit how many run at once, so you do not overload the source system

---

## 4. A Worked Example

A tiny orchestrator in plain Python, so every idea is visible: a DAG, dependency order, retries, state, and a backfill. Run it, then change it.

```python
from graphlib import TopologicalSorter

# task -> the tasks it depends on
dag = {
    "extract":       set(),
    "clean":         {"extract"},
    "load":          {"clean"},
    "quality_check": {"load"},
    "report":        {"quality_check"},
}

attempts = {}      # how many times each (task, date) has been tried
done = set()       # state: which (task, date) already succeeded

def run_task(name, run_date):
    attempts[(name, run_date)] = attempts.get((name, run_date), 0) + 1
    if name == "extract" and run_date == "2024-06-01" and attempts[(name, run_date)] == 1:
        raise ConnectionError("source timed out")        # a flaky first attempt
    print(f"  {run_date}  {name:<14} ok")

def run_dag(run_date, retries=2):
    for name in TopologicalSorter(dag).static_order():   # dependencies first
        if (name, run_date) in done:
            print(f"  {run_date}  {name:<14} skipped (already done)")
            continue
        for attempt in range(1, retries + 2):
            try:
                run_task(name, run_date)
                done.add((name, run_date))
                break
            except Exception as err:
                print(f"  {run_date}  {name:<14} failed: {err} (attempt {attempt})")
                if attempt == retries + 1:
                    raise

print("Backfill two days:")
for day in ["2024-06-01", "2024-06-02"]:
    run_dag(day)

print("Run 2024-06-01 again:")
run_dag("2024-06-01")
```

```
Backfill two days:
  2024-06-01  extract        failed: source timed out (attempt 1)
  2024-06-01  extract        ok
  2024-06-01  clean          ok
  2024-06-01  load           ok
  2024-06-01  quality_check  ok
  2024-06-01  report         ok
  2024-06-02  extract        ok
  2024-06-02  clean          ok
  2024-06-02  load           ok
  2024-06-02  quality_check  ok
  2024-06-02  report         ok
Run 2024-06-01 again:
  2024-06-01  extract        skipped (already done)
  2024-06-01  clean          skipped (already done)
  2024-06-01  load           skipped (already done)
  2024-06-01  quality_check  skipped (already done)
  2024-06-01  report         skipped (already done)
```

What each part maps to in a real orchestrator:

| In the example | In an orchestrator |
|:---|:---|
| `dag` and `TopologicalSorter` | The DAG definition and dependency ordering |
| The retry loop | Retry settings on a task |
| `done` | The metadata store |
| The two dates in a loop | A backfill |
| `run_date` parameter | The logical date |

A real orchestrator adds what this sketch lacks: parallel workers, persistent state, a UI, alerts, timeouts and a scheduler that triggers runs on its own.

---

## 5. Tools

The concepts above are the same everywhere. Tools differ in how you describe the work.

| Tool | Style | Notes |
|:---|:---|:---|
| **cron / systemd timers** | A schedule that starts a script | Simple and fine for one job; no dependencies, retries or UI |
| **Apache Airflow** | Python-defined DAGs of tasks | The most widely used; also supports data-aware scheduling |
| **Dagster** | Describes the data assets that should exist | Asset-centric rather than task-centric |
| **Prefect** | Python functions as flows | Flexible, dynamic workflows |
| **Managed services** | Hosted versions or cloud-native options | Examples: Cloud Composer and Amazon MWAA (managed Airflow), Azure Data Factory |

> *Last reviewed: December 2026. Features and versions change; check each project's documentation.*

**Is dbt an orchestrator?** No. dbt runs and tests SQL transformations in the right dependency order, but something else usually schedules it.

**Which should you learn first?** Learn the concepts here, then one tool well. Airflow is the usual first choice because so many teams use it, and the ideas transfer to the others.

---

## ⚠️ Pitfalls

- **Using "now" instead of the logical date.** Reruns and backfills silently process the wrong data.
- **Non-idempotent tasks with retries.** A retry duplicates rows.
- **Doing heavy processing inside the orchestrator.** Trigger Spark or SQL, don't replace them.
- **Guessing arrival times.** "The file is there by 06:00" works until it isn't. Wait for the file.
- **Alerts nobody reads.** Alert on what needs a person, and route it to someone responsible.
- **No limit on backfill parallelism.** Two hundred days at once can overload the source.
- **Hard-coded secrets in DAG code.** Use the orchestrator's secrets or connections feature.

## 🧠 Rule of Thumb

> Make every task idempotent and tied to a logical date. Then retries and backfills are safe, and the orchestrator can do its job.

## 🧩 Concepts Introduced

Orchestration · task · DAG · dependency · scheduler · worker · metadata store · cron · sensor · event-driven scheduling · logical date · retry and backoff · timeout · SLA · backfill

---

## ✅ Check Yourself

1. Why must a DAG have no cycles?
2. What is the difference between the time a run executes and its logical date?
3. Why are retries dangerous for tasks that are not idempotent?
4. Write the cron expression for "every weekday at 07:30".
5. When would you use a sensor instead of a fixed schedule?
6. **Practice:** draw the DAG for a nightly `bookstore_db` pipeline: load new orders, run the quality checks from lesson 05, refresh the sales summary, then update a dashboard. Mark which tasks could run in parallel. Then extend the worked example with your tasks and a task that fails permanently, and see what happens to its downstream tasks.

<details>
<summary>Answers</summary>

1. If a task depended on itself, directly or through others, it could never start: each would wait for the other.
2. The logical date is the slice of data the run covers. The run usually executes later, after that slice has finished.
3. A retry runs the task again, and a task that appends rows will add them a second time.
4. `30 7 * * 1-5`
5. When the real trigger is an event, such as a file arriving or upstream data updating, and the arrival time varies.
6. Quality checks come after the load. The summary refresh comes after the checks pass. The dashboard update follows the summary. If you add a separate task that only needs the loaded data, it can run in parallel with the checks. In the example, the permanently failing task raises after its retries, so nothing downstream runs.

</details>

**Next:** `07_Cloud_Computing.md`