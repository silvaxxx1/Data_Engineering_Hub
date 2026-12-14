```

---

# 📁 `sql/02_client_tools.sql` — Client Tools Practice

```sql
-- ============================================================
--  sql/02_client_tools.sql
--  Companion to Chapter 6 — Server & Client Tools
--
--  Run with:
--    clickhouse-client --multiquery < sql/02_client_tools.sql
--
--  Purpose:
--    Practice the interactive client, explore system tables,
--    and see what the server is doing right now.
-- ============================================================


-- ------------------------------------------------------------
-- 1. THE SURVIVAL KIT: NAVIGATION
-- ------------------------------------------------------------
-- Where am I?
SHOW DATABASES;

-- What's in the current database?
SHOW TABLES;

-- Switch to the module database (created in 01_setup.sql)
USE clickhouse_mastery;


-- ------------------------------------------------------------
-- 2. THE LIFESAVER: WHAT IS THE SERVER DOING RIGHT NOW?
-- ------------------------------------------------------------
-- system.processes = queries currently running
-- (Use this when a query is slow and you don't know why.)
SELECT
    query_id,
    user,
    elapsed,
    formatReadableQuantity(read_rows) AS rows_read,
    substring(query, 1, 100)          AS query_preview
FROM system.processes
ORDER BY elapsed DESC
LIMIT 10;

-- What has recently run?
SELECT
    event_time,
    type,
    query_duration_ms,
    formatReadableSize(memory_usage) AS memory_used,
    substring(query, 1, 80)          AS query_preview
FROM system.query_log
WHERE type IN ('QueryFinish', 'ExceptionWhileProcessing')
ORDER BY event_time DESC
LIMIT 10;


-- ------------------------------------------------------------
-- 3. EXPLORE THE SYSTEM: WHAT DOES THE SERVER KNOW?
-- ------------------------------------------------------------
-- List available system tables (your diagnostic toolbox)
SELECT name
FROM system.tables
WHERE database = 'system'
ORDER BY name
LIMIT 30;

-- How many tables in the module database?
SELECT count() AS table_count
FROM system.tables
WHERE database = 'clickhouse_mastery';

-- Disk usage of your databases
SELECT
    database,
    formatReadableSize(sum(bytes_on_disk)) AS size,
    count()                                AS parts
FROM system.parts
WHERE active
GROUP BY database
ORDER BY sum(bytes_on_disk) DESC;


-- ------------------------------------------------------------
-- 4. PRACTICE INTERACTIVE MODE PATTERNS
-- ------------------------------------------------------------
-- These are the kinds of queries you'd type in interactive mode (:)

-- 4a. Quick "what version am I on?" check
SELECT version() AS server_version;

-- 4b. Check current user
SELECT currentUser() AS me;

-- 4c. Check timezone
SELECT timezone() AS server_timezone;

-- 4d. Simple calculation
SELECT
    now()                      AS current_time,
    toDate(now())              AS current_date,
    now() - INTERVAL 1 DAY     AS yesterday;


-- ------------------------------------------------------------
-- 5. OUTPUT FORMATS (from Chapter 10 preview)
-- ------------------------------------------------------------
-- ClickHouse can format results right in the query.
-- Try these in interactive mode by appending FORMAT at the end:
--
--   SELECT * FROM clickhouse_mastery.sales LIMIT 5 FORMAT JSON;
--   SELECT * FROM clickhouse_mastery.sales LIMIT 5 FORMAT Vertical;
--   SELECT * FROM clickhouse_mastery.sales LIMIT 5 FORMAT CSV;

-- Here we demonstrate FORMAT Vertical inline
SELECT
    'Vertical format demo' AS title,
    'Each row is pivoted for readability' AS description
FORMAT Vertical;


-- ------------------------------------------------------------
-- 6. SHELL COMMANDS REFERENCE (run in terminal, not SQL)
-- ------------------------------------------------------------
-- These are the shell-side companions to the client:
--
--   # Interactive client
--   clickhouse-client
--
--   # Run a single query non-interactively
--   clickhouse-client --query "SELECT version()"
--
--   # Run a SQL file
--   clickhouse-client --multiquery < sql/02_client_tools.sql
--
--   # Pipe CSV directly into a table (batch mode)
--   cat data.csv | clickhouse-client --query "INSERT INTO sales FORMAT CSV"
--
--   # Docker helpers
--   docker ps                        # is the container running?
--   docker logs clickhouse-server    # see server logs
--   docker exec -it clickhouse-server clickhouse-client  # jump in
--
--   # Built-in Web UI
--   # open http://localhost:8123/play in your browser
-- ------------------------------------------------------------


SELECT
    'Client tools practice complete ✅' AS status,
    now()                                AS completed_at;
```
