
-- ============================================================
-- 17 — Window Functions
-- RANK | LAG/LEAD | Running totals | Moving averages | CTE filters
-- Prereq: 10_phase1_setup.sql must have been run
-- Database: bookstore_db
-- ============================================================

-- ── Block 1 — ROW_NUMBER / RANK / DENSE_RANK ───────────────

SELECT
    title,
    genre,
    price,
    ROW_NUMBER() OVER (PARTITION BY genre ORDER BY price DESC) AS rn,
    RANK()       OVER (PARTITION BY genre ORDER BY price DESC) AS rnk,
    DENSE_RANK() OVER (PARTITION BY genre ORDER BY price DESC) AS dense_rnk
FROM bookstore.books
ORDER BY genre, rn;

-- ── Block 2 — Global vs partitioned rank ───────────────────

SELECT
    title,
    genre,
    price,
    RANK() OVER (ORDER BY price DESC)                    AS global_rank,
    RANK() OVER (PARTITION BY genre ORDER BY price DESC) AS genre_rank
FROM bookstore.books
ORDER BY price DESC
LIMIT 15;

-- ── Block 3 — LAG / LEAD ───────────────────────────────────

SELECT
    order_date::DATE AS order_date,
    total_amount,
    LAG(total_amount)  OVER (ORDER BY order_date) AS prev_amount,
    LEAD(total_amount) OVER (ORDER BY order_date) AS next_amount
FROM bookstore.orders
ORDER BY order_date
LIMIT 10;

-- ── Block 4 — LAG partitioned by customer ──────────────────

SELECT
    customer_id,
    order_date::DATE AS order_date,
    total_amount,
    LAG(total_amount) OVER (PARTITION BY customer_id ORDER BY order_date) AS prev_order_amt
FROM bookstore.orders
ORDER BY customer_id, order_date
LIMIT 15;

-- ── Block 5 — FIRST_VALUE / LAST_VALUE (with frame) ────────

SELECT
    genre,
    title,
    price,
    FIRST_VALUE(title) OVER (PARTITION BY genre ORDER BY price DESC) AS most_expensive,
    LAST_VALUE(title)  OVER (
        PARTITION BY genre ORDER BY price DESC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS least_expensive
FROM bookstore.books
ORDER BY genre, price DESC;

-- ── Block 6 — Running total ────────────────────────────────

SELECT
    order_date::DATE AS order_date,
    total_amount,
    SUM(total_amount) OVER (ORDER BY order_date) AS running_total
FROM bookstore.orders
ORDER BY order_date
LIMIT 10;

-- ── Block 7 — Running total per customer ───────────────────

SELECT
    customer_id,
    order_date::DATE AS order_date,
    total_amount,
    SUM(total_amount) OVER (
        PARTITION BY customer_id ORDER BY order_date
    ) AS customer_running_total
FROM bookstore.orders
ORDER BY customer_id, order_date
LIMIT 20;

-- ── Block 8 — Moving average (3-row window) ────────────────

SELECT
    order_date::DATE AS order_date,
    total_amount,
    ROUND(
        AVG(total_amount) OVER (
            ORDER BY order_date
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS moving_avg_3
FROM bookstore.orders
ORDER BY order_date
LIMIT 10;

-- ── Block 9 — NTILE quartiles ──────────────────────────────

SELECT
    title,
    price,
    NTILE(4) OVER (ORDER BY price DESC) AS quartile
FROM bookstore.books
ORDER BY price DESC;

-- ── Block 10 — Named window (WINDOW clause) ────────────────

SELECT
    title,
    genre,
    price,
    RANK()       OVER w AS rank_in_genre,
    DENSE_RANK() OVER w AS dense_rank_in_genre,
    ROUND(AVG(price) OVER w, 2) AS avg_in_genre
FROM bookstore.books
WINDOW w AS (PARTITION BY genre ORDER BY price DESC)
ORDER BY genre, rank_in_genre;

-- ── Block 11 — Top-N per group (CTE + ROW_NUMBER) ──────────

WITH ranked AS (
    SELECT
        genre,
        title,
        price,
        ROW_NUMBER() OVER (PARTITION BY genre ORDER BY price DESC) AS rn
    FROM bookstore.books
)
SELECT genre, title, price, rn
FROM ranked
WHERE rn <= 3
ORDER BY genre, rn;

-- ── Block 12 — Practical: customer order growth ────────────

WITH order_deltas AS (
    SELECT
        customer_id,
        order_id,
        order_date::DATE AS order_date,
        total_amount,
        LAG(total_amount) OVER (PARTITION BY customer_id ORDER BY order_date) AS prev_amount
    FROM bookstore.orders
)
SELECT
    customer_id,
    order_id,
    order_date,
    total_amount,
    prev_amount,
    total_amount - prev_amount AS growth
FROM order_deltas
WHERE prev_amount IS NOT NULL
ORDER BY growth DESC
LIMIT 10;
