# Data Quality, Contracts and Governance

---

## 🎯 What Is It?

Three connected ideas that make data **trustworthy**:

- **Data quality:** the data is fit for the way it will be used.
- **Data contracts:** a written agreement between the team that produces data and the teams that consume it.
- **Data governance:** the rules and tools for who owns data, who may see it, and how people find and trace it.

In lesson 01 these appeared as undercurrents. Here they get their own lesson, because most pipeline incidents are data problems, not code problems.

---

## 1. Data Quality

### Dimensions of Quality

Quality has several dimensions, and each one needs a different check.

| Dimension | Question | Example check |
|:---|:---|:---|
| **Completeness** | Is anything missing? | No NULL `email` |
| **Uniqueness** | Are there duplicates? | `order_id` appears once |
| **Validity** | Do values follow the rules? | `amount >= 0` |
| **Consistency** | Do related tables agree? | Every order has a customer |
| **Timeliness** | Is it fresh enough? | Latest row is under 24 hours old |
| **Accuracy** | Does it match reality? | Hardest to test; compare with a trusted source |

Quality is relative to use. A missing phone number is harmless in a revenue report and fatal in a call-centre list.

### Where to Check

```mermaid
flowchart LR
    S["Source"] --> I["Ingestion"] --> R["Raw"] --> T["Transform"] --> C["Clean"] --> V["Serving"]
    I -.->|"1. contract: schema and types"| X1(("check"))
    T -.->|"2. tests: nulls, keys, ranges"| X2(("check"))
    V -.->|"3. freshness and volume"| X3(("check"))
```

Check at several points. A bad value caught at ingestion costs minutes. The same value found in a board report costs trust.

### Kinds of Checks

| Kind | Looks at | Example |
|:---|:---|:---|
| **Schema** | Column names and types | A new column appeared; `price` became text |
| **Row-level** | Each row on its own | NULLs, ranges, formats |
| **Table-level** | The table as a whole | Duplicates, row count, freshness |
| **Cross-table** | Relationships | Orders without customers |
| **Distribution** | Shape of the data over time | Average order value suddenly halves |

### Example: Checks as SQL

Each check is a query that counts bad rows. Zero means pass. This is the same pattern dbt tests use. SQLite is used so it runs anywhere.

```python
import sqlite3

db = sqlite3.connect(":memory:")
db.executescript("""
CREATE TABLE customers (id INTEGER, email TEXT);
CREATE TABLE orders (id INTEGER, customer_id INTEGER, amount REAL, created_at TEXT);
INSERT INTO customers VALUES (1, 'a@x.com'), (2, NULL);
INSERT INTO orders VALUES (10, 1, 50.0, '2024-06-01'),
                          (10, 1, 50.0, '2024-06-01'),
                          (11, 3, -5.0, '2024-06-02');
""")

checks = {
    "no NULL emails":         "SELECT COUNT(*) FROM customers WHERE email IS NULL",
    "no NULL amounts":        "SELECT COUNT(*) FROM orders WHERE amount IS NULL",
    "unique order id":        "SELECT COUNT(*) - COUNT(DISTINCT id) FROM orders",
    "amount is not negative": "SELECT COUNT(*) FROM orders WHERE amount < 0",
    "every order has a customer": """
        SELECT COUNT(*) FROM orders o
        LEFT JOIN customers c ON c.id = o.customer_id
        WHERE c.id IS NULL""",
    "latest order is at most 1 day old": """
        SELECT CASE WHEN julianday('2024-06-03') - julianday(MAX(created_at)) > 1
                    THEN 1 ELSE 0 END FROM orders""",
}

for name, sql in checks.items():
    bad = db.execute(sql).fetchone()[0]
    print("PASS" if bad == 0 else "FAIL", name, f"({bad} bad)")
```

```
FAIL no NULL emails (1 bad)
PASS no NULL amounts (0 bad)
FAIL unique order id (1 bad)
FAIL amount is not negative (1 bad)
FAIL every order has a customer (1 bad)
PASS latest order is at most 1 day old (0 bad)
```

### What to Do When a Check Fails

| Action | Use when |
|:---|:---|
| **Fail the pipeline** | Wrong data is worse than no data (finance, billing) |
| **Quarantine bad rows** | Most rows are fine and you can review the rest later |
| **Warn and continue** | The issue is minor, but someone should look |

Quarantining keeps good data flowing and keeps the bad rows, with a reason, for review:

```python
rows = [(10, 1, 50.0), (11, 3, -5.0), (12, None, 20.0)]   # (order_id, customer_id, amount)
known_customers = {1, 2}

good, quarantine = [], []
for order_id, customer_id, amount in rows:
    if customer_id is None:
        quarantine.append((order_id, "missing customer"))
    elif customer_id not in known_customers:
        quarantine.append((order_id, "unknown customer"))
    elif amount < 0:
        quarantine.append((order_id, "negative amount"))
    else:
        good.append(order_id)

print("loaded    :", good)
print("quarantine:", quarantine)
```

```
loaded    : [10]
quarantine: [(11, 'unknown customer'), (12, 'missing customer')]
```

Order 11 is also negative, but only the first matching rule is recorded.

### Tools

dbt tests, Great Expectations and Soda run checks like these automatically. The ideas matter more than the tool.

---

## 2. Data Contracts

A **data contract** spells out what the producer promises: the **schema**, the **meaning** of each field, **freshness**, an **owner**, and what happens when something changes. It turns "the column disappeared and our dashboard broke" into a conversation that happens *before* the change.

An illustrative contract (there is no single standard format):

```yaml
dataset: orders
owner: orders-team@example.com
freshness: loaded by 06:00 UTC daily
schema:
  - name: order_id
    type: integer
    required: true
    unique: true
  - name: amount
    type: decimal
    rules: ["amount >= 0"]
breaking_changes: announced 14 days ahead
```

What makes a contract work:

- **Named owners** on both sides
- **Versioning:** changes get a version, and breaking changes get notice
- **Enforcement:** checked automatically in the pipeline or in CI, otherwise it is just a document

---

## 3. Data Governance Basics

Governance sounds bureaucratic, but each part answers a practical question.

```mermaid
flowchart TB
    G["Trusted data"]
    O["Ownership<br/>who is responsible?"] --> G
    C["Catalog and metadata<br/>can I find and understand it?"] --> G
    L["Lineage<br/>where did it come from?"] --> G
    A["Access control<br/>who may see it?"] --> G
    Q["Quality<br/>can I rely on it?"] --> G
```

| Part | What it means | Example |
|:---|:---|:---|
| **Ownership** | Every dataset has a named person or team | "Orders belong to the orders team" |
| **Catalog and metadata** | A searchable inventory describing each dataset and column | A catalog entry explaining what `status = 3` means |
| **Lineage** | A map of which datasets feed which | Shows what is affected if `clean_orders` is wrong |
| **Access control** | People get only what their role needs (least privilege) | Analysts see masked emails |
| **Retention** | How long data is kept, and when it is deleted | Delete raw logs after 90 days |

### Lineage Example

```mermaid
flowchart LR
    S["orders (source)"] --> R["raw_orders"] --> C["clean_orders"] --> D["daily_revenue"] --> B["revenue dashboard"]
    C --> M["churn model features"]
```

If `clean_orders` turns out to be wrong, the lineage shows that the revenue dashboard and the churn model are both affected.

### Handling Personal Data (PII)

**PII** is personally identifiable information: names, emails, phone numbers, addresses, national IDs, and so on. Laws such as GDPR and CCPA put obligations on how it is stored and used, including limits on retention and, in many cases, a person's right to ask for their data to be deleted. This is not legal advice: involve your privacy or legal team.

| Technique | What it does | Note |
|:---|:---|:---|
| **Don't collect it** | No data, no risk | The best option when you can |
| **Masking** | Hide part of a value (`XXXX-1111`) | Good for display and for analysts |
| **Pseudonymization** | Replace a value with a stable token | Still joinable; still treated as personal data under GDPR |
| **Encryption** | Scramble data, with a key to unscramble | Protects data at rest and in transit |
| **Aggregation** | Share totals, not individuals | Safest for broad access |
| **Deletion and retention** | Remove data when its purpose ends | Needs a plan for backups and copies too |

A pseudonymization sketch. A plain hash of an email is easy to guess by hashing a list of known emails, so use a **keyed** hash:

```python
import hmac, hashlib

SECRET = b"keep-this-in-a-secrets-manager"      # never hard-code a real key

def pseudonymize(value: str) -> str:
    return hmac.new(SECRET, value.lower().encode(), hashlib.sha256).hexdigest()[:12]

print(pseudonymize("amna@example.com"))
print(pseudonymize("AMNA@example.com"))          # same token: it can still be joined
print(pseudonymize("omer@example.com"))          # different person, different token
```

```
ea5bab7d04b2
ea5bab7d04b2
6d66aa25b53d
```

The same person always gets the same token, so tables can still be joined, but the email is not readable. Whoever holds the secret key can recreate the tokens, so protect it.

---

## ⚠️ Pitfalls

- **Checking only at the end.** By then bad data has spread to many tables.
- **Too many checks.** If every run raises ten warnings, people stop reading them. Start with the checks that would hurt most.
- **Silent type coercion.** A badly formatted date that quietly becomes `NULL` (you will see this in the Spark module) passes through unless you check for NULLs.
- **No owner.** A failing check nobody owns is ignored.
- **Contracts nobody enforces.** Run them automatically, or they are just documents.
- **Treating a hash as anonymous.** Hashes of guessable values can be reversed by guessing. Use keyed hashes, and remember pseudonymized data is still personal data.
- **Governance as a one-off project.** Catalogs and ownership go stale unless someone maintains them.

## 🧠 Rule of Thumb

> Test what would hurt most, as early as you can, and make someone responsible for the result.

## 🧩 Concepts Introduced

Completeness · uniqueness · validity · consistency · timeliness · data contract · quarantine · data catalog · lineage · ownership · least privilege · PII · masking · pseudonymization · retention

---

## ✅ Check Yourself

1. Which quality dimension does "every order has a customer" test?
2. Why check at ingestion *and* before serving?
3. When should a failed check stop the pipeline instead of just warning?
4. Write a SQL check that finds customers with no orders. Which dimension is it?
5. What does lineage let you do when a table turns out to be wrong?
6. Why is a plain SHA-256 hash of an email a weak way to protect it?
7. **Practice:** write five quality checks for `bookstore_db` (for example: unique order ids, every order item points to an existing book, no negative prices), and run them as in the example.

<details>
<summary>Answers</summary>

1. Consistency, also called referential integrity.
2. Ingestion catches problems at the source cheaply. The serving check catches problems your own transforms introduced and verifies freshness.
3. When wrong data is worse than no data, such as billing or financial reports.
4. `SELECT c.id FROM customers c LEFT JOIN orders o ON o.customer_id = c.id WHERE o.id IS NULL`. This is a business-rule check, not always an error: some customers simply haven't ordered yet.
5. Find everything downstream of it that is affected, and who owns each, so you can fix or warn them.
6. Anyone can hash a list of known emails and compare, so the value can be guessed. A keyed hash needs the secret to do that.
7. Compare with your own schema. Good first checks are primary-key uniqueness, foreign-key validity, and non-negative amounts and prices.

</details>

**Next:** `06_Orchestration.md`