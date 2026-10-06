
-- ============================================================
-- 04 — Insert Demo
-- INSERT | RETURNING | Multi-row | DEFAULTs | SERIAL
-- Prereq: 01_create_table.sql must have been run
-- ============================================================

-- ── Block 1 — Basic INSERT ─────────────────────────────────
INSERT INTO ecommerce.customers (first_name, last_name, email, phone, city, state)
VALUES ('Ava', 'Brown', 'ava.brown@example.com', '555-0001', 'Seattle', 'WA');

-- Verify
SELECT * FROM ecommerce.customers WHERE email = 'ava.brown@example.com';

-- ── Block 2 — INSERT with RETURNING ────────────────────────
INSERT INTO ecommerce.customers (first_name, last_name, email)
VALUES ('Ben', 'Carter', 'ben.carter@example.com')
RETURNING customer_id, first_name, created_at;

-- ── Block 3 — Multi-row INSERT ─────────────────────────────
INSERT INTO ecommerce.categories (category_name) VALUES
('Books'),
('Clothing'),
('Sports');

-- Verify
SELECT * FROM ecommerce.categories;

-- ── Block 4 — INSERT relying on DEFAULTs ───────────────────
-- product_id is SERIAL — auto-generated
-- in_stock has DEFAULT TRUE — auto-filled
-- created_at has DEFAULT CURRENT_TIMESTAMP — auto-filled
INSERT INTO ecommerce.products (product_name, category, price)
VALUES ('Notebook', 'Office', 4.99);

-- Verify
SELECT product_id, product_name, in_stock, created_at
FROM ecommerce.products
WHERE product_name = 'Notebook';

-- ── Block 5 — See the sequence behind SERIAL ───────────────
SELECT last_value FROM ecommerce.customers_customer_id_seq;
SELECT last_value FROM ecommerce.products_product_id_seq;
SELECT last_value FROM ecommerce.categories_category_id_seq;

-- ── Block 6 — Clean up the demo rows (optional) ────────────
-- Comment out if you want to keep them
-- DELETE FROM ecommerce.customers WHERE email IN ('ava.brown@example.com', 'ben.carter@example.com');
-- DELETE FROM ecommerce.categories WHERE category_name IN ('Books', 'Clothing', 'Sports');
-- DELETE FROM ecommerce.products WHERE product_name = 'Notebook';