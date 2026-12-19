
-- ============================================================
-- 15 — Set Operators
-- UNION | UNION ALL | INTERSECT | EXCEPT
-- Prereq: 10_phase1_setup.sql must have been run
-- Database: bookstore_db
-- ============================================================

-- ── Block 1 — UNION ────────────────────────────────────────
-- Combine Sci-Fi and Dystopian titles (duplicates removed — none here)

SELECT title FROM bookstore.books WHERE genre = 'Sci-Fi'
UNION
SELECT title FROM bookstore.books WHERE genre = 'Dystopian'
ORDER BY title;

-- ── Block 2 — UNION ALL ────────────────────────────────────
-- Same, but keep all rows (faster, no deduplication)

SELECT title FROM bookstore.books WHERE genre = 'Sci-Fi'
UNION ALL
SELECT title FROM bookstore.books WHERE genre = 'Dystopian'
ORDER BY title;

-- ── Block 3 — INTERSECT ────────────────────────────────────
-- Books above average price AND rated 5 stars

SELECT b.title
FROM bookstore.books b
WHERE b.price > (SELECT AVG(price) FROM bookstore.books)
INTERSECT
SELECT b.title
FROM bookstore.books b
JOIN bookstore.reviews r ON r.book_id = b.book_id
WHERE r.rating = 5
ORDER BY title;

-- ── Block 4 — EXCEPT ───────────────────────────────────────
-- Books above average price that do NOT have a 5-star review

SELECT b.title
FROM bookstore.books b
WHERE b.price > (SELECT AVG(price) FROM bookstore.books)
EXCEPT
SELECT b.title
FROM bookstore.books b
JOIN bookstore.reviews r ON r.book_id = b.book_id
WHERE r.rating = 5
ORDER BY title;

-- ── Block 5 — UNION ALL + label column ─────────────────────
-- Tag the source of each row

SELECT 'Sci-Fi' AS category, title FROM bookstore.books WHERE genre = 'Sci-Fi'
UNION ALL
SELECT 'Dystopian' AS category, title FROM bookstore.books WHERE genre = 'Dystopian'
ORDER BY category, title;

-- ── Block 6 — EXCEPT as anti-join ──────────────────────────
-- Customers who have never ordered

SELECT customer_id, first_name FROM bookstore.customers
EXCEPT
SELECT c.customer_id, c.first_name
FROM bookstore.customers c
JOIN bookstore.orders o ON c.customer_id = o.customer_id;

-- (0 rows expected — all 20 customers have ordered)

-- ── Block 7 — ORDER BY at the end ──────────────────────────

SELECT title, price FROM bookstore.books WHERE genre = 'Sci-Fi'
UNION ALL
SELECT title, price FROM bookstore.books WHERE genre = 'Dystopian'
ORDER BY price DESC, title
LIMIT 5;

-- ── Block 8 — Precedence with parentheses ──────────────────

(SELECT title FROM bookstore.books WHERE genre = 'Sci-Fi')
UNION
(SELECT title FROM bookstore.books WHERE genre = 'Dystopian')
EXCEPT
(SELECT title FROM bookstore.books WHERE price > 30)
ORDER BY title;
