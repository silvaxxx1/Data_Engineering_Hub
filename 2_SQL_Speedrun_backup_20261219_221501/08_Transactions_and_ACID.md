# 8. Transactions and ACID

> **Prerequisite:** `7_SQL_Command_Categories.md` — you know what TCL is and
> why it exists.

---

## 🎯 What Is a Transaction?

A **transaction** is a group of SQL statements that succeed or fail **as a unit**.

You've been using transactions since Lesson 1 — every statement you ran was
implicitly wrapped in one. But we never stopped to explain it.

**A transaction guarantees:** either **all** statements inside it take effect,
or **none** do.

**Why this matters:** some operations aren't meaningful in a half-done state.

---

## 🧠 The Bank Transfer Example

You want to move $100 from Alice to Bob:

```sql
UPDATE accounts SET balance = balance - 100 WHERE account_id = 'alice';
UPDATE accounts SET balance = balance + 100 WHERE account_id = 'bob';
```

**What happens if the system crashes between the two `UPDATE`s?**

- Alice loses $100
- Bob doesn't get it
- $100 has vanished into thin air

**This is unacceptable.** Money doesn't disappear.

**A transaction fixes this:**

```sql
BEGIN;

UPDATE accounts SET balance = balance - 100 WHERE account_id = 'alice';
UPDATE accounts SET balance = balance + 100 WHERE account_id = 'bob';

COMMIT;
```

Now:
- If **both** succeed → money moves correctly
- If **either** fails → both are rolled back, money doesn't move

**All or nothing.**

---

## 📖 The Four Transaction Control Commands

### `BEGIN` — Start a transaction

```sql
BEGIN;
```

From this point, every DML statement is part of the transaction. Nothing is permanent until `COMMIT`.

### `COMMIT` — Save the changes permanently

```sql
COMMIT;
```

Makes every change in the transaction permanent. Once committed, it can't be rolled back.

### `ROLLBACK` — Undo the transaction

```sql
ROLLBACK;
```

Discards every change made since `BEGIN`. The database goes back to how it was before the transaction started.

### `SAVEPOINT` — A checkpoint inside the transaction

```sql
SAVEPOINT my_checkpoint;
```

Marks a point you can roll back to later, without losing the entire transaction.

### `ROLLBACK TO SAVEPOINT` — Partial rollback

```sql
ROLLBACK TO SAVEPOINT my_checkpoint;
```

Undoes everything after the savepoint, but keeps everything before it.

---

## 📖 ACID — The Four Guarantees

Every relational database advertises "ACID compliance." Here's what each letter means.

### A — Atomicity

**All statements in a transaction succeed, or none do.**

- If the system crashes mid-transaction, the whole thing rolls back
- You never see a partially applied transaction

**Example:** the bank transfer — either the $100 moves, or it doesn't.

### C — Consistency

**The database remains valid before and after the transaction.**

- Constraints are never violated mid-transaction
- Foreign keys stay intact
- `CHECK` conditions hold

**Example:** if a transaction inserts an order referencing a customer, that customer must exist before and after.

### I — Isolation

**Concurrent transactions don't interfere with each other.**

Two users running transactions at the same time see a consistent view. One's changes aren't visible to the other until committed.

**Example:**
- Alice starts a transaction to update her account
- Bob starts a separate transaction on the same account
- Bob's transaction waits until Alice commits (or rolls back)
- Neither sees the other's intermediate state

**Isolation levels** control how strictly this is enforced:
- `READ UNCOMMITTED` — sees uncommitted changes (rarely used)
- `READ COMMITTED` — sees only committed data (Postgres default)
- `REPEATABLE READ` — consistent snapshot throughout
- `SERIALIZABLE` — highest isolation, slowest

### D — Durability

**Once committed, changes survive crashes and restarts.**

- If Postgres crashes right after `COMMIT`, the change is still there when it restarts
- Backed by write-ahead logging (WAL) — changes are written to disk before the commit returns

**Example:** a bank says "your transfer is complete" — you trust that even if the server catches fire, the money moved.

---

## 📖 The Demo

Look at `sql/05_transactions.sql` — it walks through:

1. A basic `BEGIN ... COMMIT`
2. A `BEGIN ... ROLLBACK`
3. A `SAVEPOINT` with partial rollback
4. Seeing the effect of each on the actual data

Let's unpack each block.

---

### Block 1 — `BEGIN ... COMMIT`

```sql
BEGIN;
UPDATE ecommerce.products SET price = price * 1.1;
COMMIT;
```

**What happens:**
1. `BEGIN` starts a transaction
2. The `UPDATE` multiplies every price by 1.1
3. `COMMIT` makes the change permanent

**Result:** prices went up by 10%.

**Why it matters:** if we had omitted `COMMIT`, the change would be lost when the session ended.

---

### Block 2 — `BEGIN ... ROLLBACK`

```sql
BEGIN;
UPDATE ecommerce.products SET price = price * 1.1;
ROLLBACK;
```

**What happens:**
1. `BEGIN` starts a transaction
2. The `UPDATE` temporarily multiplies every price by 1.1
3. `ROLLBACK` undoes it — prices go back to their original values

**Result:** nothing changed.

**Why it matters:** this is the "undo" button. You can experiment inside a transaction and back out if you don't like the result.

**Important:** `ROLLBACK` only works for DML. If you'd done a `DROP TABLE` or `ALTER TABLE` inside the transaction, `ROLLBACK` wouldn't undo it (Postgres auto-commits DDL).

---

### Block 3 — `SAVEPOINT`

```sql
BEGIN;
UPDATE ecommerce.products SET price = price * 1.1;

SAVEPOINT after_first_increment;

UPDATE ecommerce.products SET price = price * 1.5;

ROLLBACK TO SAVEPOINT after_first_increment;

COMMIT;
```

**What happens:**
1. `BEGIN` starts a transaction
2. First `UPDATE` multiplies prices by 1.1
3. `SAVEPOINT` marks a checkpoint — prices are now 1.1x original
4. Second `UPDATE` multiplies those prices by 1.5 (so they're now 1.65x original)
5. `ROLLBACK TO SAVEPOINT` undoes the second `UPDATE` — prices are back to 1.1x
6. `COMMIT` saves the transaction — the 1.1x change is permanent

**Result:** prices are 1.1x original. The 1.5x change was undone.

**Why it matters:** savepoints let you do partial rollbacks inside a transaction. You can experiment and only undo part of what you did.

---

## 🧠 Rules of Thumb

| Situation | Do this |
|:---|:---|
| Single DML statement | No `BEGIN` needed — auto-commits |
| Multiple related DML statements | Wrap in `BEGIN ... COMMIT` |
| Want to test something safely | `BEGIN ... ROLLBACK` |
| Complex change with multiple stages | `BEGIN ... SAVEPOINT ... COMMIT` |
| Something went wrong | `ROLLBACK` (or `ROLLBACK TO SAVEPOINT`) |

---

## ⚠️ Common Pitfalls

### 1. Forgetting to `COMMIT`

```sql
BEGIN;
UPDATE ecommerce.products SET price = 99.99;
-- (walk away, close the connection)
```

**The change is lost.** Because you never `COMMIT`ted, the transaction rolls back when the session ends.

**In DBeaver:** the SQL editor may keep the transaction open if you don't `COMMIT`. Always check the transaction state indicator.

### 2. Assuming DDL rolls back

```sql
BEGIN;
DROP TABLE ecommerce.customers;
ROLLBACK;   -- ❌ The table is still gone
```

Postgres **auto-commits DDL.** You can't undo `CREATE`, `ALTER`, `DROP`, or `TRUNCATE` with `ROLLBACK`.

### 3. Long-running transactions

```sql
BEGIN;
UPDATE big_table SET ...;
-- (leave it running for hours)
```

Long transactions:
- Hold locks other queries need
- Bloat the write-ahead log
- Slow down everything

**Rule:** keep transactions short. `BEGIN ... do work ... COMMIT` — never leave one open.

### 4. Forgetting that `SAVEPOINT` names are case-sensitive

```sql
SAVEPOINT MyPoint;
ROLLBACK TO SAVEPOINT mypoint;   -- ❌ Name doesn't match
```

Savepoint names follow identifier rules — lowercase if unquoted.

### 5. Confusing transaction with statement

Every statement is its own transaction if you don't wrap it in `BEGIN`. That's fine for simple operations. It becomes a problem when two statements must succeed together.

**Rule:** if two DML statements depend on each other, wrap them in a transaction.

---

## 📖 Isolation — A Quick Preview

You won't deal with isolation levels for most day-to-day work, but here's a peek.

**Scenario:** two users update the same row at the same time.

```sql
-- User A
BEGIN;
UPDATE accounts SET balance = balance - 100 WHERE account_id = 1;

-- User B (in another session)
BEGIN;
UPDATE accounts SET balance = balance + 50 WHERE account_id = 1;
-- ^ This waits until User A commits or rolls back
```

Postgres's default isolation (`READ COMMITTED`) holds locks. User B waits. When A commits, B proceeds. **The balance is never corrupted.**

You can read more in Lesson 8's "Next" section — but for the rest of this module, you won't need to tune isolation levels.

---

## 🧩 Concepts Introduced

- **Transaction** — a group of statements that succeed or fail together
- **`BEGIN` / `COMMIT` / `ROLLBACK`** — transaction boundaries
- **`SAVEPOINT` / `ROLLBACK TO SAVEPOINT`** — partial rollback
- **ACID** — Atomicity, Consistency, Isolation, Durability
- **Atomicity** — all or nothing
- **Consistency** — valid states preserved
- **Isolation** — concurrent transactions don't interfere
- **Durability** — committed changes survive crashes
- **Auto-commit** — the default (each statement is its own transaction)
- **DDL is not transactional in Postgres**

---

## ➡️ Next

**`9_CRUD_Deep_Dive.md`** — we've covered `INSERT`, `UPDATE`, `DELETE` and
transactions. This lesson puts it all together and adds the remaining pieces:
`RETURNING`, `ON CONFLICT`, and how to safely modify data in production.
