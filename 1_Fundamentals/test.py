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