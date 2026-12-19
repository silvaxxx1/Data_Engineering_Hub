
- ============================================================
-- 14 — Joins
-- INNER | LEFT | RIGHT | FULL | CROSS | SELF | Anti | Semi
-- Prereq: 10_phase1_setup.sql must have been run
-- Database: bookstore_db
-- ============================================================

-- ── Block 1 — INNER JOIN basics ────────────────────────────

SELECT b.title, a.first_name, a.last_name
FROM bookstore.books b
JOIN bookstore.authors a ON a.author_id = b.author_id
ORDER BY b.title
LIMIT 5;

-- ── Block 2 — USING shortcut ───────────────────────────────

SELECT b.title, a.last_name
FROM bookstore.books b
JOIN bookstore.authors a USING (author_id)
LIMIT 5;

-- ── Block 3 — LEFT JOIN ────────────────────────────────────

SELECT c.first_name, c.last_name, o.order_id, o.total_amount
FROM bookstore.customers c
LEFT JOIN bookstore.orders o ON c.customer_id = o.customer_id
ORDER BY c.customer_id, o.order_id
LIMIT 10;

-- ── Block 4 — RIGHT JOIN ───────────────────────────────────

SELECT c.first_name, o.order_id
FROM bookstore.customers c
RIGHT JOIN bookstore.orders o ON c.customer_id = o.customer_id
ORDER BY o.order_id
LIMIT 10;

-- ── Block 5 — FULL OUTER JOIN ──────────────────────────────

SELECT c.first_name, c.last_name, o.order_id
FROM bookstore.customers c
FULL OUTER JOIN bookstore.orders o ON c.customer_id = o.customer_id
ORDER BY c.customer_id NULLS LAST, o.order_id
LIMIT 20;

-- ── Block 6 — CROSS JOIN ───────────────────────────────────

SELECT c.first_name, b.title
FROM bookstore.customers c
CROSS JOIN bookstore.books b
LIMIT 5;

-- ── Block 7 — SELF JOIN ────────────────────────────────────
-- Pairs of authors from the same country

SELECT a1.last_name AS author_a,
       a2.last_name AS author_b,
       a1.country
FROM bookstore.authors a1
JOIN bookstore.authors a2
  ON a1.country = a2.country
 AND a1.author_id < a2.author_id
ORDER BY a1.country, author_a, author_b;

-- SELF JOIN: pairs of books in the same genre where one is pricier

SELECT b1.title AS cheaper,
       b2.title AS pricier,
       b1.genre,
       b1.price AS cheaper_price,
       b2.price AS pricier_price
FROM bookstore.books b1
JOIN bookstore.books b2
  ON b1.genre = b2.genre
 AND b1.book_id < b2.book_id
 AND b1.price < b2.price
ORDER BY b1.genre, b1.price
LIMIT 10;

-- ── Block 8 — ON vs WHERE in a LEFT JOIN ───────────────────

-- ❌ WHERE on right table collapses to INNER JOIN
SELECT c.first_name, o.order_id
FROM bookstore.customers c
LEFT JOIN bookstore.orders o ON c.customer_id = o.customer_id
WHERE o.status = 'delivered'
ORDER BY c.customer_id;

-- ✅ Filter in ON keeps all left rows
SELECT c.first_name, o.order_id
FROM bookstore.customers c
LEFT JOIN bookstore.orders o
  ON c.customer_id = o.customer_id
 AND o.status = 'delivered'
ORDER BY c.customer_id;

-- ── Block 9 — Multi-join (3 tables) ────────────────────────
-- Books with their author and review count

SELECT b.title,
       a.last_name AS author,
       COUNT(r.review_id) AS num_reviews
FROM bookstore.books b
JOIN bookstore.authors a ON a.author_id = b.author_id
LEFT JOIN bookstore.reviews r ON r.book_id = b.book_id
GROUP BY b.book_id, b.title, a.last_name
ORDER BY num_reviews DESC, b.title
LIMIT 10;

-- ── Block 10 — Full order detail (4 tables) ────────────────
-- Order + customer + number of items + computed total

SELECT
    o.order_id,
    c.first_name || ' ' || c.last_name AS customer,
    o.order_date::DATE AS order_date,
    COUNT(oi.order_item_id) AS num_items,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS computed_total
FROM bookstore.orders o
JOIN bookstore.customers   c  ON c.customer_id = o.customer_id
JOIN bookstore.order_items oi ON oi.order_id  = o.order_id
JOIN bookstore.books       b  ON b.book_id    = oi.book_id
GROUP BY o.order_id, c.first_name, c.last_name, o.order_date
ORDER BY o.order_id
LIMIT 10;

-- ── Block 11 — Anti-join ───────────────────────────────────
-- Customers with no orders

-- Method 1: LEFT JOIN ... IS NULL
SELECT c.customer_id, c.first_name, c.last_name
FROM bookstore.customers c
LEFT JOIN bookstore.orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id;

-- Method 2: NOT EXISTS (null-safe, often faster)
SELECT c.customer_id, c.first_name, c.last_name
FROM bookstore.customers c
WHERE NOT EXISTS (
    SELECT 1 FROM bookstore.orders o WHERE o.customer_id = c.customer_id
)
ORDER BY c.customer_id;

-- ── Block 12 — Semi-join ───────────────────────────────────
-- Books that have at least one review

-- EXISTS — one row per book
SELECT b.title
FROM bookstore.books b
WHERE EXISTS (
    SELECT 1 FROM bookstore.reviews r WHERE r.book_id = b.book_id
)
ORDER BY b.title;

-- IN — equivalent
SELECT b.title
FROM bookstore.books b
WHERE b.book_id IN (SELECT book_id FROM bookstore.reviews)
ORDER BY b.title;

-- ── Block 13 — Fan-out / row multiplication ────────────────
-- Show how a join inflates counts

-- Raw INNER JOIN inflates customer rows
SELECT c.customer_id, c.first_name, COUNT(*) AS joined_rows
FROM bookstore.customers c
JOIN bookstore.orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name
ORDER BY joined_rows DESC
LIMIT 5;

-- Multi-join fan-out: order totals get DOUBLE-COUNTED per line item
SELECT c.customer_id,
       COUNT(*) AS num_joined_rows,
       SUM(o.total_amount) AS sum_total_amount
FROM bookstore.customers c
JOIN bookstore.orders o ON c.customer_id = o.customer_id
JOIN bookstore.order_items oi ON oi.order_id = o.order_id
GROUP BY c.customer_id
ORDER BY c.customer_id
LIMIT 5;

-- ── Block 14 — Practical: book + author + review summary ───

SELECT
    b.title,
    a.first_name || ' ' || a.last_name AS author,
    a.country,
    COUNT(r.review_id)                          AS num_reviews,
    ROUND(AVG(r.rating)::NUMERIC, 2)            AS avg_rating
FROM bookstore.books b
JOIN bookstore.authors a ON a.author_id = b.author_id
LEFT JOIN bookstore.reviews r ON r.book_id = b.book_id
GROUP BY b.book_id, b.title, a.first_name, a.last_name, a.country
ORDER BY num_reviews DESC, b.title
LIMIT 15;
