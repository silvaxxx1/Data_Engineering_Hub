-- ============================================================
-- 18 — Phase 2 Exercises (Lessons 15–20)
-- Database: bookstore_db
-- Prereq: 10_phase1_setup.sql has been run
-- Instructions: Write each query yourself before looking at
-- the solutions in 21_Phase2_Exercises.md
-- ============================================================

-- ── WARM-UP ────────────────────────────────────────────────

-- Exercise 1 — Author name formatting
-- Show every author's full name as "LASTNAME, Firstname" —
-- last name in uppercase, first name in title case.
-- Sort by last name.

-- Exercise 2 — Books published before 1960
-- List all books published before 1960.
-- Show title, published_year, price.
-- Sort by published_year, then title.

-- Exercise 3 — Average price per decade
-- For each decade (e.g. '1940s'), show:
--   decade, num_books, avg_price (rounded to 2 decimals).
-- Sort by decade ascending.

-- Exercise 4 — Books above average price
-- List all books priced above the overall average.
-- Show title, genre, price. Sort by price descending.

-- Exercise 5 — Books by USA authors
-- List all books written by authors from 'USA'.
-- Show title and author last name. Sort by title.

-- ── CORE ───────────────────────────────────────────────────

-- Exercise 6 — Top 3 most expensive books per genre
-- For each genre, show the 3 most expensive books.
-- Include genre, title, price, and rn (1, 2, 3).
-- Sort by genre, then rn.

-- Exercise 7 — Orders with previous-order delta
-- For each order, show customer_id, order_id, order_date,
-- total_amount, and the previous order's amount for that customer.
-- Sort by customer, then date.

-- Exercise 8 — Genres above global average
-- For each genre, show genre, num_books, avg_price
-- (rounded to 2 decimals).
-- Only include genres whose average price is above the
-- global average price of all books.
-- Sort by average price descending.

-- Exercise 9 — Customers who never ordered
-- List customers who have never placed an order.
-- Show customer_id, first_name, last_name.
-- Sort by customer_id.

-- Exercise 10 — Books reviewed by USA customers
-- List books reviewed by at least one customer from 'USA'.
-- Show title and number of USA reviews.
-- Sort by title.

-- Exercise 11 — Sci-Fi or Dystopian titles
-- Combine Sci-Fi and Dystopian books into one result
-- with a category column ('Sci-Fi' or 'Dystopian')
-- and a title column.
-- Sort by category, then title.

-- Exercise 12 — Authors with 2+ books
-- List authors who have published 2 or more books.
-- Show author_id, first_name, last_name, num_books.
-- Sort by num_books descending.

-- ── CHALLENGE ──────────────────────────────────────────────

-- Exercise 13 — Customer lifetime value ranking
-- For each customer, show:
--   customer_id, full_name, loyalty_tier, num_orders,
--   total_spent, spend_rank (1 = highest spender).
-- Only include customers with at least one order.
-- Sort by spend_rank.

-- Exercise 14 — Best-selling book per genre
-- For each genre, show the single best-selling book
-- (highest total revenue from order_items).
-- Show genre, title, total_revenue (rounded to 2 decimals).
-- Sort by genre.

-- Exercise 15 — Month-over-month revenue growth
-- For each month in 2024 where orders exist, show:
--   month (YYYY-MM), revenue, prev_revenue, mom_growth.
-- Sort by month ascending.

-- ── BOSS ───────────────────────────────────────────────────

-- Exercise 16 — Customer 360 report
-- Build a complete customer report — one row per customer with:
--   customer_id, full_name, country, loyalty_tier,
--   num_orders (0 if none), total_spent (0 if none),
--   avg_order_value (NULL if none), last_order_date (NULL if none),
--   spend_rank (RANK by total spent),
--   activity_status ('active' or 'never ordered').
-- Include ALL customers. Sort by spend_rank, then customer_id.

-- ── END OF EXERCISES ───────────────────────────────────────