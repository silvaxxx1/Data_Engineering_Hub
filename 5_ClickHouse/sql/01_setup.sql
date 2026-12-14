
-- ============================================================
--  sql/01_setup.sql
--  Companion to Chapter 5 — Installing ClickHouse
--
--  Run with:
--    clickhouse-client --multiquery < sql/01_setup.sql
--
--  Purpose:
--    Verify your ClickHouse install is alive and well,
--    get oriented with the system, and confirm ports work.
-- ============================================================


-- ------------------------------------------------------------
-- 1. VERIFY THE SERVER IS ALIVE
-- ------------------------------------------------------------
SELECT 'Hello, ClickHouse!' AS greeting;

-- Definitive confirmation: prints the server version
SELECT version() AS clickhouse_version;


-- ------------------------------------------------------------
-- 2. LOOK AROUND THE SYSTEM
-- ------------------------------------------------------------
-- What databases exist?
SHOW DATABASES;

-- Switch to the default database (already exists)
USE default;

-- What tables exist here? (probably empty)
SHOW TABLES;


-- ------------------------------------------------------------
-- 3. CHECK THE SYSTEM TABLES (your diagnostic toolkit)
-- ------------------------------------------------------------
-- See the current processes running on the server
-- (essential when a query is slow — Chapter 6 survival kit)
SELECT
    query_id,
    user,
    elapsed,
    formatReadableQuantity(read_rows) AS rows_read,
    substring(query, 1, 80)            AS query_preview
FROM system.processes
LIMIT 10;

-- How much memory / time are recent queries taking?
SELECT
    event_time,
    type,
    query_duration_ms,
    formatReadableSize(memory_usage) AS memory,
    substring(query, 1, 80)          AS query_preview
FROM system.query_log
WHERE type != 'QueryStart'
ORDER BY event_time DESC
LIMIT 10;


-- ------------------------------------------------------------
-- 4. CREATE THE MODULE DATABASE (for later chapters)
-- ------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS clickhouse_mastery;

-- Confirm it exists
SHOW DATABASES LIKE 'clickhouse_mastery';

-- Quick sanity check: create + drop a throwaway table
-- (proves you can write DDL, not just read)
CREATE TABLE IF NOT EXISTS clickhouse_mastery.hello
(
    message  String,
    ts       DateTime DEFAULT now()
)
ENGINE = MergeTree()
ORDER BY ts;

INSERT INTO clickhouse_mastery.hello (message) VALUES ('It works! 🎉');

SELECT * FROM clickhouse_mastery.hello ORDER BY ts DESC LIMIT 5;

DROP TABLE IF EXISTS clickhouse_mastery.hello;


-- ------------------------------------------------------------
-- 5. ENVIRONMENT SUMMARY
-- ------------------------------------------------------------
-- Ports in use (for reference — run in your terminal, not SQL):
--   8123 → HTTP / Web UI  (http://localhost:8123/play)
--   9000 → Native client  (clickhouse-client)
--
-- Useful shell commands (not SQL, run in terminal):
--   docker ps                         # is the container running?
--   docker logs clickhouse-server     # see server logs
--   docker stop clickhouse-server     # stop it
--   docker start clickhouse-server    # start it again
-- ------------------------------------------------------------

SELECT
    'Setup verification complete ✅' AS status,
    now()                            AS verified_at;
