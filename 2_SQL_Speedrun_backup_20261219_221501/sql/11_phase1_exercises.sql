
-- ============================================================
-- 11 — Phase 1 Exercises (Lessons 1–13)
-- Database: bookstore_db
-- Prereq: 10_phase1_setup.sql has been run
-- Instructions: Write each query yourself before looking at
-- the solutions in 14_Phase1_Exercises.md
-- ============================================================

-- ── WARM-UP ────────────────────────────────────────────────

-- Exercise 1 — US customers
-- List all customers from the USA, sorted by last name.
-- Show full name, city, and loyalty tier.

-- Exercise 2 — Expensive books
-- Find the 5 most expensive books. Show title, price, genre.

-- Exercise 3 — Books in a price range
-- List all books priced between $15 and $20 (inclusive).
-- Show title and price, sorted by price.

-- Exercise 4 — Insert a new author
-- Insert 'Octavia' 'Butler' from USA, born 1947.
-- Return the generated author_id and created_at.

-- Exercise 5 — Upsert a customer
-- Insert with email 'alice.a@example.com'.
-- If the email exists, update loyalty_tier to 'platinum'.

-- ── CORE ───────────────────────────────────────────────────

-- Exercise 6 — Books per genre
-- Count how many books are in each genre.
-- Sort by count descending, then genre ascending.

-- Exercise 7 — Average price per genre
-- Show the average book price per genre, rounded to 2 decimals.
-- Only include genres with at least 2 books.
-- Sort by average price descending.

-- Exercise 8 — Customers with no orders
-- List customers who have never placed an order.
-- Show name and email, sorted by last name.

-- Exercise 9 — Recent orders
-- Show the 5 most recent orders.
-- Include order_id, customer_id, order_date, status, total_amount.

-- Exercise 10 — Missing phone numbers
-- List all customers with a `contact` column:
--   if phone exists, show it
--   if not, show 'No phone on file'

-- Exercise 11 — Book price tiers
-- Show every book with a `price_tier`:
--   'Premium'  if price >= 20
--   'Standard' if price >= 15
--   'Budget'   otherwise
-- Sort by tier (Premium -> Standard -> Budget), then price descending.

-- Exercise 12 — Repeat customers
-- List customer_ids who have placed 3 or more orders.
-- Show the id and their order count. Sort descending.

-- ── CHALLENGE ──────────────────────────────────────────────

-- Exercise 13 — Category report (pivot)
-- For each genre:
--   genre, total_books, in_stock_count, out_of_stock_count
-- Sort by out_of_stock_count descending.

-- Exercise 14 — Customer summary with zero-order handling
-- For each customer:
--   customer_id, first_name, country, order_summary
--   order_summary is the order count as text, or 'No orders' if zero.
-- Sort by customer_id.

-- Exercise 15 — Identify command types
-- Classify as DDL, DML, DCL, or TCL:
--   1. ALTER TABLE books ADD COLUMN isbn VARCHAR(20)
--   2. SELECT * FROM books WHERE price > 20
--   3. REVOKE SELECT ON books FROM analyst
--   4. BEGIN
--   5. TRUNCATE TABLE books
--   6. INSERT INTO authors (first_name) VALUES ('Test')
--   7. ROLLBACK
--   8. DROP SCHEMA bookstore CASCADE

-- ── BOSS ───────────────────────────────────────────────────

-- Exercise 16 — Safe inventory increase
-- Write a transaction that:
--   1. Increases stock_count by 5 for all in-stock books
--   2. Shows before/after stock_count for book_id = 1
--   3. Allows rollback if something goes wrong
--   4. Commits when satisfied

-- ── END OF EXERCISES ───────────────────────────────────────