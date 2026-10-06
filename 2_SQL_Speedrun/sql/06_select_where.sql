-- ============================================================
-- 06 — SELECT + WHERE Operators
-- Comparison | Range | Search | Membership | Logical
-- Prereq: 01_create_table.sql must have been run
-- ============================================================

-- ── Block 1 — Comparison operators ─────────────────────────

-- Equal
SELECT product_name, price FROM ecommerce.products WHERE in_stock = TRUE;

-- Not equal (both forms)
SELECT product_name, price FROM ecommerce.products WHERE in_stock != TRUE;
SELECT product_name, price FROM ecommerce.products WHERE in_stock <> TRUE;

-- Less than
SELECT product_name, price FROM ecommerce.products WHERE price < 15;

-- Greater than
SELECT product_name, price FROM ecommerce.products WHERE price > 15;

-- Less than or equal
SELECT product_name, price FROM ecommerce.products WHERE price <= 25.99;

-- Greater than or equal
SELECT product_name, price FROM ecommerce.products WHERE price >= 79.50;

-- ── Block 2 — Range operators ──────────────────────────────
SELECT product_name, price
FROM ecommerce.products
WHERE price BETWEEN 10 AND 30;

SELECT product_name, price
FROM ecommerce.products
WHERE price NOT BETWEEN 10 AND 30;

-- ── Block 3 — Search operators ─────────────────────────────

-- Contains 'Mug' anywhere (case-sensitive)
SELECT product_name FROM ecommerce.products WHERE product_name LIKE '%Mug%';

-- Contains 'MUG' anywhere (case-insensitive)
SELECT product_name FROM ecommerce.products WHERE product_name ILIKE '%MUG%';

-- Starts with 'Wireless'
SELECT product_name FROM ecommerce.products WHERE product_name LIKE 'Wireless%';

-- Ends with 'Mouse'
SELECT product_name FROM ecommerce.products WHERE product_name LIKE '%Mouse';

-- NOT LIKE
SELECT product_name FROM ecommerce.products WHERE product_name NOT LIKE '%Mug%';

-- ── Block 4 — Membership operators ─────────────────────────
SELECT product_name, category
FROM ecommerce.products
WHERE category IN ('Electronics', 'Home & Kitchen');

SELECT * FROM ecommerce.customers
WHERE city IN ('Chicago', 'Houston', 'Miami');

SELECT * FROM ecommerce.customers
WHERE city NOT IN ('Chicago', 'Houston');

-- ── Block 5 — Logical operators ────────────────────────────

-- AND
SELECT product_name, price
FROM ecommerce.products
WHERE price < 50 AND in_stock = TRUE;

-- OR
SELECT product_name, price
FROM ecommerce.products
WHERE price < 15 OR price > 50;

-- NOT
SELECT product_name, price
FROM ecommerce.products
WHERE NOT (price < 15);

-- Combining with parentheses (recommended)
SELECT product_name, price, category
FROM ecommerce.products
WHERE (category = 'Electronics' OR category = 'Home & Kitchen')
  AND price > 15
  AND in_stock = TRUE;

-- ── Block 6 — NULL handling ────────────────────────────────

-- ❌ Returns nothing — comparison to NULL is unknown
SELECT * FROM ecommerce.customers WHERE city = NULL;

-- ✅ Correct
SELECT * FROM ecommerce.customers WHERE city IS NULL;
SELECT * FROM ecommerce.customers WHERE city IS NOT NULL;

-- ── Block 7 — Bonus: ON CONFLICT (upsert) ──────────────────

-- Insert if new, do nothing if it conflicts
INSERT INTO ecommerce.customers (first_name, last_name, email)
VALUES ('Ava', 'Brown', 'ava.brown@example.com')
ON CONFLICT (email) DO NOTHING;

-- Insert or update if it conflicts
INSERT INTO ecommerce.customers (first_name, last_name, email)
VALUES ('Ava', 'Updated', 'ava.brown@example.com')
ON CONFLICT (email) DO UPDATE
SET first_name = EXCLUDED.first_name,
    last_name  = EXCLUDED.last_name;

-- Verify
SELECT * FROM ecommerce.customers WHERE email = 'ava.brown@example.com';

-- Clean up (optional)
-- DELETE FROM ecommerce.customers WHERE email = 'ava.brown@example.com';
