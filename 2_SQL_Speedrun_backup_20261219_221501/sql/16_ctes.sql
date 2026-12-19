
-- ============================================================
-- 16 — CTEs (Common Table Expressions)
-- WITH | Multiple CTEs | MATERIALIZED | Recursive | WITH + DML
-- Prereq: 10_phase1_setup.sql must have been run
-- Database: bookstore_db
-- ============================================================

-- ── Block 1 — Simple CTE ───────────────────────────────────

WITH avg_price AS (
    SELECT AVG(price) AS value FROM bookstore.books
)
SELECT title, price
FROM bookstore.books, avg_price
WHERE price > avg_price.value
ORDER BY price DESC;

-- ── Block 2 — CTE replaces nested subquery ─────────────────

WITH genre_stats AS (
    SELECT genre, ROUND(AVG(price), 2) AS avg_price
    FROM bookstore.books
    GROUP BY genre
)
SELECT genre, avg_price
FROM genre_stats
WHERE avg_price > 15
ORDER BY avg_price DESC;

-- ── Block 3 — Multiple CTEs chained ────────────────────────

WITH
    usa_authors AS (
        SELECT author_id FROM bookstore.authors WHERE country = 'USA'
    ),
    usa_books AS (
        SELECT b.title, b.price, b.genre
        FROM bookstore.books b
        JOIN usa_authors ua ON ua.author_id = b.author_id
    ),
    avg_by_genre AS (
        SELECT genre, ROUND(AVG(price), 2) AS avg_price
        FROM usa_books
        GROUP BY genre
    )
SELECT *
FROM avg_by_genre
ORDER BY avg_price DESC;

-- ── Block 4 — CTE referenced twice ─────────────────────────

WITH big_spenders AS (
    SELECT customer_id, SUM(total_amount) AS total
    FROM bookstore.orders
    GROUP BY customer_id
    HAVING SUM(total_amount) > 100
)
SELECT
    c.first_name || ' ' || c.last_name AS customer,
    c.loyalty_tier,
    bs.total
FROM bookstore.customers c
JOIN big_spenders bs ON bs.customer_id = c.customer_id
WHERE c.loyalty_tier IN ('gold', 'platinum')
ORDER BY bs.total DESC;

-- ── Block 5 — MATERIALIZED hint ────────────────────────────

WITH genre_stats AS MATERIALIZED (
    SELECT genre, ROUND(AVG(price), 2) AS avg_price
    FROM bookstore.books
    GROUP BY genre
)
SELECT *
FROM genre_stats
WHERE avg_price > 15
ORDER BY avg_price DESC;

-- ── Block 6 — Recursive CTE: numbers 1–10 ──────────────────

WITH RECURSIVE nums AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM nums WHERE n < 10
)
SELECT n FROM nums;

-- ── Block 7 — Recursive CTE: date series ───────────────────

WITH RECURSIVE dates AS (
    SELECT DATE '2024-01-01' AS d
    UNION ALL
    SELECT d + INTERVAL '1 day' FROM dates WHERE d < DATE '2024-01-10'
)
SELECT d::DATE FROM dates;

-- ── Block 8 — WITH ... INSERT ... RETURNING ────────────────

WITH inserted AS (
    INSERT INTO bookstore.authors (first_name, last_name, country, birth_year)
    VALUES ('Octavia', 'Butler', 'USA', 1947)
    RETURNING author_id, first_name, last_name
)
SELECT * FROM inserted;

-- Verify
SELECT author_id, first_name, last_name
FROM bookstore.authors
WHERE first_name = 'Octavia' AND last_name = 'Butler';

-- Clean up (optional)
-- DELETE FROM bookstore.authors WHERE first_name = 'Octavia' AND last_name = 'Butler';

-- ── Block 9 — Chain DML with RETURNING ─────────────────────

WITH new_author AS (
    INSERT INTO bookstore.authors (first_name, last_name, country)
    VALUES ('Test', 'Chain', 'Testland')
    RETURNING author_id
),
new_book AS (
    INSERT INTO bookstore.books (title, author_id, genre, price)
    SELECT 'Chained Book', author_id, 'Fiction', 12.99
    FROM new_author
    RETURNING book_id, title
)
SELECT * FROM new_book;

-- Verify
SELECT b.book_id, b.title, a.first_name, a.last_name
FROM bookstore.books b
JOIN bookstore.authors a ON a.author_id = b.author_id
WHERE b.title = 'Chained Book';

-- Clean up (optional)
-- DELETE FROM bookstore.books WHERE title = 'Chained Book';
-- DELETE FROM bookstore.authors WHERE first_name = 'Test' AND last_name = 'Chain';

-- ── Block 10 — Practical: order summary with CTEs ──────────

WITH
    order_totals AS (
        SELECT
            o.order_id,
            o.customer_id,
            COUNT(oi.order_item_id) AS num_items,
            SUM(oi.quantity * oi.unit_price) AS computed_total
        FROM bookstore.orders o
        JOIN bookstore.order_items oi ON oi.order_id = o.order_id
        GROUP BY o.order_id, o.customer_id
    ),
    customer_totals AS (
        SELECT
            customer_id,
            COUNT(order_id) AS num_orders,
            ROUND(SUM(computed_total), 2) AS total_spent
        FROM order_totals
        GROUP BY customer_id
    )
SELECT
    c.first_name || ' ' || c.last_name AS customer,
    c.loyalty_tier,
    ct.num_orders,
    ct.total_spent
FROM customer_totals ct
JOIN bookstore.customers c ON c.customer_id = ct.customer_id
ORDER BY ct.total_spent DESC
LIMIT 10;
