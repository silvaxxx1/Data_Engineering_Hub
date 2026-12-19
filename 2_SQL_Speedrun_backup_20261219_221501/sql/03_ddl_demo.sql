-- ============================================================
-- 03 — DDL Demo
-- ALTER | TRUNCATE | DROP | Recreate
-- Prereq: 01_create_table.sql must have been run
-- ============================================================

-- ── ALTER — add a column to products ───────────────────────
ALTER TABLE ecommerce.products
ADD COLUMN IF NOT EXISTS category_id INT;

-- Confirm the new column exists (all NULL for now)
SELECT product_id, product_name, category, category_id
FROM ecommerce.products;

-- ── ALTER — add a foreign key constraint ───────────────────
ALTER TABLE ecommerce.products
ADD CONSTRAINT fk_products_category
FOREIGN KEY (category_id)
REFERENCES ecommerce.categories(category_id);

-- ── UPDATE — populate the new column ───────────────────────
UPDATE ecommerce.products
SET category_id = 1
WHERE category = 'Electronics';

UPDATE ecommerce.products
SET category_id = 2
WHERE category = 'Home & Kitchen';

-- Confirm
SELECT product_id, product_name, category, category_id
FROM ecommerce.products;

-- ── TRUNCATE — wipe data, keep structure ───────────────────
-- Note: CASCADE needed because products.category_id → categories.category_id
-- This will ALSO wipe the products table.
SELECT * FROM ecommerce.categories;    -- 2 rows before
TRUNCATE TABLE ecommerce.categories CASCADE;
SELECT * FROM ecommerce.categories;    -- 0 rows after

-- ── Restore data (both tables, since CASCADE wiped both) ───
INSERT INTO ecommerce.categories (category_name) VALUES
('Electronics'), ('Home & Kitchen');

INSERT INTO ecommerce.products (product_name, category, price, in_stock) VALUES
('Wireless Mouse', 'Electronics', 25.99, TRUE),
('Bluetooth Headphones', 'Electronics', 79.50, TRUE),
('Coffee Mug', 'Home & Kitchen', 12.99, TRUE),
('Desk Lamp', 'Home & Kitchen', 0, FALSE);

-- Re-populate the FK column (CASCADE wipe removed it)
UPDATE ecommerce.products
SET category_id = 1
WHERE category = 'Electronics';

UPDATE ecommerce.products
SET category_id = 2
WHERE category = 'Home & Kitchen';

-- ── DROP — remove table entirely ───────────────────────────
-- CASCADE needed because products.category_id references categories
DROP TABLE ecommerce.categories CASCADE;
-- Note: this also drops the FK constraint on products.category_id
-- but leaves the column itself intact.
-- SELECT * FROM ecommerce.categories;   -- would error

-- ── Recreate — bring it back ───────────────────────────────
CREATE TABLE IF NOT EXISTS ecommerce.categories (
    category_id   SERIAL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL
);

INSERT INTO ecommerce.categories (category_name) VALUES
('Electronics'), ('Home & Kitchen');

-- Re-add the FK constraint that CASCADE dropped
ALTER TABLE ecommerce.products
ADD CONSTRAINT fk_products_category
FOREIGN KEY (category_id)
REFERENCES ecommerce.categories(category_id);

-- Confirm everything is back
SELECT * FROM ecommerce.categories;
SELECT product_id, product_name, category, category_id FROM ecommerce.products;