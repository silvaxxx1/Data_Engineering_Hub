-- ============================================================
-- 02 — CRUD Basics
-- SELECT | INSERT | UPDATE | DELETE
-- Prereq: 01_create_table.sql must have been run
-- ============================================================

-- ── READ ────────────────────────────────────────────────────
SELECT * FROM ecommerce.customers;
SELECT * FROM ecommerce.products;
SELECT * FROM ecommerce.orders;
SELECT * FROM ecommerce.categories;

-- ── CREATE ──────────────────────────────────────────────────
INSERT INTO ecommerce.customers (first_name, last_name, email, phone, city, state)
VALUES ('Ava', 'Brown', 'ava.brown@example.com', '555-0001', 'Seattle', 'WA');

-- ── UPDATE ──────────────────────────────────────────────────
UPDATE ecommerce.customers
SET city = 'Portland'
WHERE email = 'ava.brown@example.com';

-- ── DELETE ──────────────────────────────────────────────────
DELETE FROM ecommerce.customers
WHERE email = 'ava.brown@example.com';

-- ── VERIFY ──────────────────────────────────────────────────
SELECT * FROM ecommerce.customers;
