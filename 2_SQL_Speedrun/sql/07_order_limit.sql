
-- ============================================================
-- 07 — ORDER BY / LIMIT / FETCH
-- Sort | Cap | Paginate
-- Prereq: 01_create_table.sql must have been run
-- ============================================================

-- ── Block 1 — ORDER BY single column ───────────────────────
SELECT product_name, price FROM ecommerce.products ORDER BY price;
SELECT product_name, price FROM ecommerce.products ORDER BY price DESC;

-- ── Block 2 — ORDER BY multiple columns ────────────────────
SELECT product_name, category, price
FROM ecommerce.products
ORDER BY category ASC, price DESC;

-- ── Block 3 — ORDER BY an expression ───────────────────────
SELECT product_name, price, price * 0.9 AS discounted
FROM ecommerce.products
ORDER BY price * 0.9 DESC;

-- ── Block 3b — ORDER BY an alias ───────────────────────────
SELECT product_name, price * 0.9 AS discounted
FROM ecommerce.products
ORDER BY discounted DESC;

-- ── Block 4 — NULL handling ────────────────────────────────
SELECT product_name, category
FROM ecommerce.products
ORDER BY category ASC NULLS LAST;

SELECT product_name, category
FROM ecommerce.products
ORDER BY category DESC NULLS LAST;

-- ── Block 5 — LIMIT ────────────────────────────────────────
SELECT product_name, price
FROM ecommerce.products
ORDER BY price DESC
LIMIT 3;

-- ── Block 6 — LIMIT with OFFSET ────────────────────────────
SELECT product_name, price
FROM ecommerce.products
ORDER BY price DESC
LIMIT 2
OFFSET 1;

-- ── Block 7 — FETCH ────────────────────────────────────────
SELECT product_name, price
FROM ecommerce.products
ORDER BY price DESC
FETCH FIRST 2 ROWS ONLY;

-- ── Block 7b — FETCH with OFFSET ───────────────────────────
SELECT product_name, price
FROM ecommerce.products
ORDER BY price DESC
OFFSET 1 ROWS
FETCH NEXT 2 ROWS ONLY;

-- ── Block 8 — FETCH ... WITH TIES ──────────────────────────
SELECT product_name, category, price
FROM ecommerce.products
ORDER BY category, price DESC
FETCH FIRST 2 ROWS WITH TIES;

-- ── Block 9 — Combined: WHERE + ORDER BY + LIMIT ───────────
SELECT product_name, category, price
FROM ecommerce.products
WHERE in_stock = TRUE
ORDER BY price DESC
LIMIT 3;