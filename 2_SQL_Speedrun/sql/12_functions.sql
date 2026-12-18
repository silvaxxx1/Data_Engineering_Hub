
-- ============================================================
-- 12 — Functions (string / numeric / date)
-- String | Numeric | Date
-- Prereq: 10_phase1_setup.sql must have been run
-- Database: bookstore_db
-- ============================================================

-- ── Block 1 — String: case + trim ──────────────────────────

-- UPPER / LOWER
SELECT title,
       UPPER(title) AS upper_title,
       LOWER(title) AS lower_title
FROM bookstore.books
LIMIT 3;

-- TRIM / LTRIM / RTRIM
SELECT TRIM('  hello  ')  AS trimmed,
       LTRIM('  hello  ') AS left_trimmed,
       RTRIM('  hello  ') AS right_trimmed;

-- Practical: normalize names
SELECT first_name,
       INITCAP(LOWER(first_name)) AS normalized
FROM bookstore.customers
LIMIT 5;

-- ── Block 2 — String: length + substring ───────────────────

-- LENGTH
SELECT title, LENGTH(title) AS chars
FROM bookstore.books
ORDER BY chars DESC
LIMIT 5;

-- SUBSTRING (1-indexed)
SELECT SUBSTRING('PostgreSQL', 1, 4) AS s1,
       SUBSTRING('PostgreSQL', 5)    AS s2;

-- LEFT / RIGHT
SELECT LEFT('PostgreSQL', 4)  AS l,
       RIGHT('PostgreSQL', 4) AS r;

-- Practical: first 20 chars of each title
SELECT title, LEFT(title, 20) AS preview
FROM bookstore.books
LIMIT 5;

-- ── Block 3 — String: concatenation + replace ──────────────

-- || operator
SELECT first_name || ' ' || last_name AS full_name
FROM bookstore.customers
LIMIT 3;

-- CONCAT function
SELECT CONCAT(first_name, ' ', last_name) AS full_name
FROM bookstore.customers
LIMIT 3;

-- REPLACE
SELECT title, REPLACE(title, 'The ', '') AS no_the
FROM bookstore.books
WHERE title LIKE 'The %';

-- Practical: author label
SELECT first_name || ' ' || last_name AS author,
       country
FROM bookstore.authors
LIMIT 5;

-- ── Block 4 — String: pattern utilities ────────────────────

-- POSITION
SELECT POSITION('a' IN title) AS first_a_pos
FROM bookstore.books
WHERE title LIKE '%a%'
LIMIT 3;

-- SPLIT_PART
SELECT SPLIT_PART('2024-06-30', '-', 1) AS year,
       SPLIT_PART('2024-06-30', '-', 2) AS month,
       SPLIT_PART('2024-06-30', '-', 3) AS day;

-- INITCAP
SELECT INITCAP('the handmaid''s tale') AS title_case;

-- ── Block 5 — Numeric: rounding + floor/ceil ───────────────

-- ROUND
SELECT title,
       price,
       ROUND(price)    AS rounded,
       ROUND(price, 1) AS one_dp
FROM bookstore.books
LIMIT 5;

-- CEIL / FLOOR / TRUNC
SELECT CEIL(18.99)  AS up,
       FLOOR(18.99) AS down,
       TRUNC(18.99) AS chopped;

-- Practical: ceiling price for each book
SELECT title, price, CEIL(price) AS ceil_price
FROM bookstore.books
LIMIT 5;

-- ── Block 6 — Numeric: abs / mod / power / sqrt ────────────

SELECT ABS(-5)      AS abs_neg,
       MOD(10, 3)   AS mod_10_3,
       POWER(2, 10) AS pow_2_10,
       SQRT(16)     AS sqrt_16;

-- Practical: net price after a 10% discount
SELECT title,
       price,
       ROUND(price * 0.9, 2) AS discounted
FROM bookstore.books
LIMIT 5;

-- ── Block 7 — Date: current + extraction ───────────────────

-- Today
SELECT CURRENT_DATE      AS today,
       CURRENT_TIMESTAMP AS now_ts,
       NOW()             AS now_fn;

-- EXTRACT fields
SELECT order_id,
       order_date,
       EXTRACT(YEAR  FROM order_date) AS year,
       EXTRACT(MONTH FROM order_date) AS month,
       EXTRACT(DAY   FROM order_date) AS day
FROM bookstore.orders
LIMIT 5;

-- DATE_PART (alternative syntax)
SELECT order_id,
       DATE_PART('year',  order_date) AS year,
       DATE_PART('month', order_date) AS month
FROM bookstore.orders
LIMIT 5;

-- Practical: orders per year
SELECT EXTRACT(YEAR FROM order_date) AS year,
       COUNT(*) AS num_orders
FROM bookstore.orders
GROUP BY year
ORDER BY year;

-- ── Block 8 — Date: age + difference ───────────────────────

-- AGE (human-readable)
SELECT AGE(CURRENT_DATE, '2003-01-15') AS age_string;

-- Practical: customer tenure
SELECT customer_id,
       first_name,
       signup_date,
       AGE(CURRENT_DATE, signup_date) AS tenure
FROM bookstore.customers
LIMIT 5;

-- Date subtraction: DATE - DATE → integer days
SELECT order_id,
       order_date::DATE,
       CURRENT_DATE - order_date::DATE AS days_since
FROM bookstore.orders
LIMIT 5;

-- ── Block 9 — Date: truncate + format ──────────────────────

-- DATE_TRUNC
SELECT order_date,
       DATE_TRUNC('month', order_date) AS month_start,
       DATE_TRUNC('week',  order_date) AS week_start,
       DATE_TRUNC('day',   order_date) AS day_start
FROM bookstore.orders
LIMIT 5;

-- TO_CHAR
SELECT order_date,
       TO_CHAR(order_date, 'YYYY-MM')      AS yyyymm,
       TO_CHAR(order_date, 'Mon DD, YYYY') AS pretty
FROM bookstore.orders
LIMIT 5;

-- Practical: orders per month
SELECT TO_CHAR(DATE_TRUNC('month', order_date), 'YYYY-MM') AS month,
       COUNT(*) AS num_orders
FROM bookstore.orders
GROUP BY month
ORDER BY month;

-- ── Block 10 — Date arithmetic with INTERVAL ───────────────

SELECT CURRENT_DATE                      AS today,
       CURRENT_DATE + INTERVAL '7 days'  AS next_week,
       CURRENT_DATE - INTERVAL '1 month' AS last_month,
       CURRENT_DATE + INTERVAL '1 year'  AS next_year;

-- Practical: estimated due date for each order
SELECT order_id,
       order_date,
       order_date + INTERVAL '30 days' AS due_date
FROM bookstore.orders
LIMIT 5;

-- Practical: orders from the last 12 months
SELECT order_id, order_date
FROM bookstore.orders
WHERE order_date >= CURRENT_DATE - INTERVAL '12 months'
ORDER BY order_date DESC;
