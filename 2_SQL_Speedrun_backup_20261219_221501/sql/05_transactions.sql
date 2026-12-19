
-- ============================================================
-- 05 — Transactions Demo
-- BEGIN | COMMIT | ROLLBACK | SAVEPOINT
-- Prereq: 01_create_table.sql must have been run
-- ============================================================

-- See prices before we start
SELECT product_id, product_name, price
FROM ecommerce.products
ORDER BY product_id;

-- ── Block 1 — BEGIN ... COMMIT (changes persist) ───────────
BEGIN;

UPDATE ecommerce.products SET price = price * 1.1;

-- Optional: see the change inside the transaction
SELECT product_id, product_name, price
FROM ecommerce.products
ORDER BY product_id;

COMMIT;

-- Confirm the change is now permanent
SELECT product_id, product_name, price
FROM ecommerce.products
ORDER BY product_id;

-- ── Block 2 — BEGIN ... ROLLBACK (changes undone) ──────────
BEGIN;

UPDATE ecommerce.products SET price = price * 1.1;

-- Change is visible inside the transaction
SELECT product_id, product_name, price
FROM ecommerce.products
ORDER BY product_id;

ROLLBACK;

-- Confirm prices are back to the pre-Block-2 values
SELECT product_id, product_name, price
FROM ecommerce.products
ORDER BY product_id;

-- ── Block 3 — SAVEPOINT (partial rollback) ─────────────────
BEGIN;

-- First change: +10%
UPDATE ecommerce.products SET price = price * 1.1;

-- Checkpoint
SAVEPOINT after_first_increment;

-- Second change: +50%
UPDATE ecommerce.products SET price = price * 1.5;

-- See both changes inside the transaction
SELECT product_id, product_name, price
FROM ecommerce.products
ORDER BY product_id;

-- Undo only the second change
ROLLBACK TO SAVEPOINT after_first_increment;

-- Confirm only the first change remains
SELECT product_id, product_name, price
FROM ecommerce.products
ORDER BY product_id;

-- Save the transaction
COMMIT;

-- Final state: prices are 1.1x what they were at the start
SELECT product_id, product_name, price
FROM ecommerce.products
ORDER BY product_id;

-- ── Reset prices (optional) ────────────────────────────────
-- To restore original prices, uncomment and run:
-- UPDATE ecommerce.products SET price = price / 1.1;