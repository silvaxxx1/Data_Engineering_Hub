
-- 13 — Subqueries
-- WHERE | SELECT | FROM | HAVING | Correlated | EXISTS
-- Prereq: 10_phase1_setup.sql must have been run
-- Database: bookstore_db
-- ============================================================

-- ── Block 1 — Scalar subquery in WHERE ─────────────────────
-- Books priced above the overall average

SELECT title, price
FROM bookstore.books
WHERE price > (SELECT AVG(price) FROM bookstore.books)
ORDER BY price DESC;

-- ── Block 2 — IN subquery ──────────────────────────────────
-- Books by USA authors

SELECT title, price
FROM bookstore.books
WHERE author_id IN (
    SELECT author_id FROM bookstore.authors WHERE country = 'USA'
)
ORDER BY title;

-- ── Block 3 — EXISTS subquery ──────────────────────────────
-- Books that have at least one review

SELECT title
FROM bookstore.books b
WHERE EXISTS (
    SELECT 1 FROM bookstore.reviews r WHERE r.book_id = b.book_id
)
ORDER BY title;

-- ── Block 4 — Subquery in SELECT ───────────────────────────
-- Compare each book's price to the global average

SELECT
    title,
    price,
    (SELECT ROUND(AVG(price), 2) FROM bookstore.books) AS avg_price
FROM bookstore.books
LIMIT 5;

-- ── Block 5 — Subquery in FROM (derived table) ─────────────
-- Average price per genre, sorted

SELECT genre, avg_price
FROM (
    SELECT genre, ROUND(AVG(price), 2) AS avg_price
    FROM bookstore.books
    GROUP BY genre
) AS genre_stats
ORDER BY avg_price DESC;

-- ── Block 6 — Correlated subquery ──────────────────────────
-- Books priced above their own genre's average

SELECT b.title, b.genre, b.price
FROM bookstore.books b
WHERE b.price > (
    SELECT AVG(b2.price)
    FROM bookstore.books b2
    WHERE b2.genre = b.genre
)
ORDER BY b.genre, b.price DESC;

-- ── Block 7 — EXISTS correlated ────────────────────────────
-- Books reviewed by at least one USA customer

SELECT title
FROM bookstore.books b
WHERE EXISTS (
    SELECT 1
    FROM bookstore.reviews r
    JOIN bookstore.customers c ON c.customer_id = r.customer_id
    WHERE r.book_id = b.book_id
      AND c.country = 'USA'
)
ORDER BY title;

-- ── Block 8 — Subquery in HAVING ───────────────────────────
-- Authors with more books than the average author

SELECT author_id, COUNT(*) AS num_books
FROM bookstore.books
GROUP BY author_id
HAVING COUNT(*) > (
    SELECT AVG(book_count)
    FROM (
        SELECT COUNT(*) AS book_count
        FROM bookstore.books
        GROUP BY author_id
    ) AS per_author
)
ORDER BY num_books DESC;

-- ── Block 9 — NOT IN vs NOT EXISTS ─────────────────────────

-- NOT IN (safe here — author_id is PRIMARY KEY, no NULLs)
SELECT title FROM bookstore.books
WHERE author_id NOT IN (
    SELECT author_id FROM bookstore.authors WHERE country = 'USA'
)
ORDER BY title;

-- NOT EXISTS (null-safe equivalent)
SELECT title FROM bookstore.books b
WHERE NOT EXISTS (
    SELECT 1 FROM bookstore.authors a
    WHERE a.author_id = b.author_id AND a.country = 'USA'
)
ORDER BY title;

-- ── Block 10 — INSERT ... SELECT ───────────────────────────
-- Create a summary table from a query

CREATE TABLE IF NOT EXISTS bookstore.genre_summary (
    genre      VARCHAR(50),
    num_books  INT,
    avg_price  NUMERIC(8,2)
);

INSERT INTO bookstore.genre_summary (genre, num_books, avg_price)
SELECT
    genre,
    COUNT(*),
    ROUND(AVG(price), 2)
FROM bookstore.books
GROUP BY genre;

SELECT * FROM bookstore.genre_summary ORDER BY genre;

-- Clean up (optional)
-- DROP TABLE bookstore.genre_summary;
