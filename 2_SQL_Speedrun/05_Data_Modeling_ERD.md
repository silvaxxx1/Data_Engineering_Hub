# 5. Data Modeling (ERD)

> **Prerequisite:** `4_Tables_DataTypes_Constraints.md` — you know what tables,
> data types, and constraints are.

---

## 🎯 What Is Data Modeling?

**Data modeling is planning your database before you build it.**

Before you write a single `CREATE TABLE`, you draw what you want the database
to look like. What tables exist, what columns each has, how they relate.

It's like an architect's blueprint before construction.

**Why it matters:**
- You catch design mistakes **before** writing code
- Everyone agrees on the structure upfront
- Changes are cheap on paper, expensive in production

---

## 📐 The ERD

The standard way to visualize a data model is an **ERD** — **Entity Relationship Diagram**.

An ERD shows:
- **Entities** (tables) — drawn as rectangles
- **Attributes** (columns) — listed inside each entity
- **Relationships** (foreign keys) — drawn as lines between entities

Here's our e-commerce model:

```
┌─────────────────┐         ┌─────────────────┐
│   customers     │         │    orders       │
├─────────────────┤         ├─────────────────┤
│ customer_id  PK │◄────────│ customer_id  FK │
│ first_name      │         │ order_id     PK │
│ last_name       │         │ product_id   FK │
│ email           │         │ quantity        │
│ phone           │         │ order_date      │
│ city            │         └─────────────────┘
│ state           │                  │
│ created_at      │                  │
└─────────────────┘                  │
                                     │
                                     ▼
┌─────────────────┐         ┌─────────────────┐
│   categories    │         │    products     │
├─────────────────┤         ├─────────────────┤
│ category_id  PK │◄────────│ product_id   PK │
│ category_name   │         │ product_name    │
└─────────────────┘         │ category        │
                            │ price           │
                            │ in_stock        │
                            │ created_at      │
                            └─────────────────┘
```

Reading it:
- `PK` = primary key
- `FK` = foreign key
- Arrows point from **child** to **parent** (the referenced table)

---

## 🔑 Relationship Types

Three kinds of relationships exist between tables.

### 1. One-to-Many (most common)

**Example:** one customer has many orders.

```
customers  ──────<  orders
  1                  many
```

- One customer can place many orders
- Each order belongs to exactly one customer

This is the **default** relationship in relational databases. It's expressed via a foreign key in the "many" table.

**In SQL:**
```sql
-- orders (the "many" side) holds the FK
customer_id INT REFERENCES ecommerce.customers(customer_id)
```

### 2. One-to-One (rare)

**Example:** a user and their profile.

```
users  ──────  profiles
  1              1
```

Each user has exactly one profile. Each profile belongs to exactly one user.

**Why rare?** Usually the data belongs in the same table. You split it only when:
- Some data is sensitive (kept in a separate table with different permissions)
- Some data is rarely accessed (split off for performance)

### 3. Many-to-Many

**Example:** students and courses. One student takes many courses; one course has many students.

```
students  >──────<  courses
   many    (M:N)    many
```

**A direct many-to-many can't be expressed with a single foreign key.** You need a **junction table** (also called a bridge or associative table) in between:

```
students  ──────<  enrollments  >──────  courses
  1                 many    many            1
```

`enrollments` has two foreign keys: one to `students`, one to `courses`.

**Our e-commerce example doesn't have one — but you'll see them constantly.** A real `orders` table would look like this if a single order could contain multiple products:

```
orders  ──────<  order_items  >──────  products
  1                many    many           1
```

---

## 🦶 Crow's Foot Notation

The transcript mentions **crow's foot notation** — the most common way to draw ERD relationships.

Each end of the line has a symbol that says how many:

| Symbol | Meaning |
|:---|:---|
| `│` (single line) | One |
| `││` (two lines) | One and only one (mandatory) |
| `○` (open circle) | Zero |
| `>` (three prongs) | Many |

**Combined:**

| Notation | Reads as |
|:---|:---|
| `│───` | One |
| `││───` | One and only one |
| `○───` | Zero or one |
| `>───` | Many |
| `○>───` | Zero or many |
| `│>───` | One or many |

The name "crow's foot" comes from the `>` symbol — it looks like a bird's foot.

---

## 🛒 Our E-Commerce Model — In Crow's Foot

```
customers                    orders
┌──────────────┐            ┌──────────────┐
│ customer_id  ││──────────○<│ customer_id  │
│ ...          │            │ order_id     │
└──────────────┘            │ ...          │
                            └──────────────┘

products                     orders
┌──────────────┐            ┌──────────────┐
│ product_id   ││──────────○<│ product_id   │
│ ...          │            │ ...          │
└──────────────┘            └──────────────┘

categories                   products
┌──────────────┐            ┌──────────────┐
│ category_id  ││──────────○<│ category_id  │
│ ...          │            │ ...          │
└──────────────┘            └──────────────┘
```

Reading each line right-to-left:

| Line | Meaning |
|:---|:---|
| `customers ││────○< orders` | **One** customer has **zero or many** orders |
| `products ││────○< orders` | **One** product appears in **zero or many** orders |
| `categories ││────○< products` | **One** category contains **zero or many** products |

---

## ⚠️ Common Pitfalls

### 1. Forgetting to plan

Jumping straight into `CREATE TABLE` often produces a database you have to redesign. **Draw first. Write SQL second.**

### 2. Mixing up which side holds the FK

**Rule:** the **many** side holds the foreign key.

```
✅ Correct
customers (1) ──< orders (many)
                 orders.customer_id = FK

❌ Wrong
customers.customer_id = FK to orders
```

### 3. Forgetting the junction table for M:N

If two entities relate many-to-many, you **must** have a third table in between. Trying to squeeze it into two tables produces either:
- Duplicate rows (one per pair)
- An array column that breaks normalization

### 4. Missing keys on the diagram

An ERD should always show:
- **PK** on every entity
- **FK** on every relationship
- **Cardinality** on every line (the crow's foot)

If any of these is missing, the diagram is incomplete.

### 5. Over-engineering

Beginners sometimes add 20 tables to a simple app. Start with the 3–4 tables you actually need. Add more only when a real requirement demands it.

---

## 🧠 Rules of Thumb

| Situation | Relationship |
|:---|:---|
| A has many Bs, B belongs to one A | **One-to-many** — FK on B |
| A has one B, B belongs to one A | **One-to-one** — FK on either, usually merged into one table |
| A has many Bs, B has many As | **Many-to-many** — needs a junction table |

| Detail | Where it goes |
|:---|:---|
| Primary key | One per table |
| Foreign key | On the "many" side |
| Junction table | Between two "many" sides |
| Crow's foot | On every relationship line |

---

## 🛠️ Tools for Drawing ERDs

You don't need fancy software. Any of these work:

| Tool | Cost | Notes |
|:---|:---|:---|
| **dbdiagram.io** | Free | Best for quick ERDs — text-based DSL |
| **draw.io** | Free | General diagramming |
| **Lucid Chart** | Free tier | What the transcript uses |
| **DBeaver** | Free | Auto-generates ERDs from your existing schema |
| **Paper** | Free | Honestly the fastest for small models |

**DBeaver tip:** Right-click your schema → **View Diagram** → it renders your existing tables as an ERD. Useful for verifying what you built.

---

## ✅ Practice

1. **Draw our e-commerce ERD by hand** (or on paper)
   - 4 entities: customers, products, orders, categories
   - Mark PKs and FKs
   - Draw crow's foot on each relationship

2. **Add a new entity:** suppose we want to track **reviews** — a customer reviews a product, with a rating (1–5) and a comment.

   Design the ERD:
   - What columns does `reviews` have?
   - What are its foreign keys?
   - What's the cardinality between `reviews` and `customers`?
   - What's the cardinality between `reviews` and `products`?

3. **Challenge:** design the ERD for `order_items` (multi-product orders)
   - What changes in the `orders` table?
   - What does the junction table look like?
   - What's the cardinality between `orders` and `order_items`? Between `products` and `order_items`?

*(No SQL file for this lesson — data modeling is a design activity.)*

---

## 🧩 Concepts Introduced

- **Data modeling** — planning before building
- **ERD** — Entity Relationship Diagram
- **Entity** — a table in ERD terms
- **Attribute** — a column in ERD terms
- **Relationship** — a foreign key link between entities
- **One-to-many** — the default relationship type
- **One-to-one** — rare, split for sensitivity or performance
- **Many-to-many** — requires a junction table
- **Junction table** — the bridge table between two M:N sides
- **Crow's foot notation** — how to draw cardinality

---

## ➡️ Next

**`6_Insert_and_Serial.md`** — we've been inserting data since Lesson 1, but
we haven't stopped to explain *how* it works. This lesson covers `INSERT`
in depth, and the `SERIAL` type that powers every `*_id` column we've used.
