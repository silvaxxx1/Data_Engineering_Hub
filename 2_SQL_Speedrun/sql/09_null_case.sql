
-- ============================================================
-- 09 — NULL Handling + CASE
-- IS NULL | COALESCE | NULLIF | CASE WHEN ... END
-- Prereq: 01_create_table.sql must have been run
-- ============================================================

-- ============================================================
-- PART 1 — NULL HANDLING
-- ============================================================

-- ── Block 1 — Comparing to NULL ────────────────────────────
-- ❌ Returns nothing
SELECT * FROM ecommerce.customers WHERE city = NULL;

-- ✅ Correct
SELECT * FROM ecommerce.customers WHERE city IS NULL;
SELECT * FROM ecommerce.customers WHERE city IS NOT NULL;

-- ── Block 2 — NULL arithmetic ──────────────────────────────
SELECT 5 + NULL AS result;          -- NULL
SELECT NULL * 10 AS result;         -- NULL
SELECT 'a' || NULL AS result;       -- NULL

-- ── Block 3 — COALESCE ─────────────────────────────────────
SELECT
    customer_id,
    first_name,
    COALESCE(phone, 'No phone') AS phone
FROM ecommerce.customers
ORDER BY customer_id;

SELECT
    customer_id,
    COALESCE(phone, email, 'No contact') AS best_contact
FROM ecommerce.customers
ORDER BY customer_id;

-- ── Block 4 — NULLIF ───────────────────────────────────────
SELECT
    product_name,
    price,
    NULLIF(price, 0) AS price_if_not_free
FROM ecommerce.products
ORDER BY product_id;

SELECT 100 / NULLIF(0, 0) AS safe_division;

-- ── Block 5 — COALESCE + NULLIF ────────────────────────────
SELECT
    customer_id,
    COALESCE(NULLIF(phone, ''), 'No phone') AS phone
FROM ecommerce.customers
ORDER BY customer_id;

-- ── Block 6 — NULL in aggregates ───────────────────────────
SELECT
    COUNT(*)          AS all_rows,
    COUNT(phone)      AS rows_with_phone,
    COUNT(city)       AS rows_with_city
FROM ecommerce.customers;

SELECT SUM(price) AS total
FROM ecommerce.products
WHERE 1 = 0;

SELECT COALESCE(SUM(price), 0) AS total
FROM ecommerce.products
WHERE 1 = 0;

-- ── Block 7 — NULL in ORDER BY ─────────────────────────────
SELECT product_name, category
FROM ecommerce.products
ORDER BY category ASC NULLS LAST;

SELECT product_name, category
FROM ecommerce.products
ORDER BY category DESC NULLS FIRST;

-- ── Block 8 — NULL in GROUP BY ─────────────────────────────
SELECT
    COALESCE(category, 'Uncategorized') AS cat,
    COUNT(*) AS num
FROM ecommerce.products
GROUP BY category
ORDER BY cat;

-- ── Block 9 — IS DISTINCT FROM ─────────────────────────────
SELECT * FROM ecommerce.customers WHERE city IS DISTINCT FROM 'Chicago';
SELECT * FROM ecommerce.customers WHERE city IS NOT DISTINCT FROM 'Chicago';

-- ============================================================
-- PART 2 — CASE CONDITIONAL LOGIC
-- ============================================================

-- ── Block 10 — Simple CASE ─────────────────────────────────
SELECT
    product_name,
    category,
    CASE category
        WHEN 'Electronics'    THEN 'Tech'
        WHEN 'Home & Kitchen' THEN 'Home'
        ELSE 'Other'
    END AS category_group
FROM ecommerce.products
ORDER BY product_id;

-- ── Block 11 — Searched CASE ───────────────────────────────
SELECT
    product_name,
    price,
    CASE
        WHEN price >= 50 THEN 'Premium'
        WHEN price >= 20 THEN 'Standard'
        ELSE 'Budget'
    END AS price_tier
FROM ecommerce.products
ORDER BY price DESC;

-- ── Block 12 — CASE in ORDER BY ────────────────────────────
SELECT product_name, category, price
FROM ecommerce.products
ORDER BY
    CASE category
        WHEN 'Electronics'    THEN 1
        WHEN 'Home & Kitchen' THEN 2
        ELSE 3
    END,
    price DESC;

-- ── Block 13 — CASE in GROUP BY ────────────────────────────
SELECT
    CASE
        WHEN price >= 50 THEN 'Premium'
        WHEN price >= 20 THEN 'Standard'
        ELSE 'Budget'
    END AS price_tier,
    COUNT(*)   AS num_products,
    AVG(price) AS avg_price
FROM ecommerce.products
GROUP BY
    CASE
        WHEN price >= 50 THEN 'Premium'
        WHEN price >= 20 THEN 'Standard'
        ELSE 'Budget'
    END;

-- ── Block 14 — Pivot with CASE ─────────────────────────────
SELECT
    category,
    SUM(CASE WHEN in_stock = TRUE  THEN 1 ELSE 0 END) AS in_stock,
    SUM(CASE WHEN in_stock = FALSE THEN 1 ELSE 0 END) AS out_of_stock
FROM ecommerce.products
GROUP BY category;

-- ── Block 15 — CASE + NULL ─────────────────────────────────
SELECT
    customer_id,
    first_name,
    COALESCE(phone, 'No phone') AS phone,
    CASE
        WHEN phone IS NULL THEN 'Missing'
        ELSE 'On file'
    END AS phone_status
FROM ecommerce.customers
ORDER BY customer_id;

-- ── Block 16 — Order matters pitfall ───────────────────────
-- ❌ Wrong order — everything >= 20 gets 'Standard'
SELECT
    product_name,
    price,
    CASE
        WHEN price >= 20 THEN 'Standard'
        WHEN price >= 50 THEN 'Premium'
        ELSE 'Budget'
    END AS tier_wrong
FROM ecommerce.products
ORDER BY price DESC;

-- ✅ Right order — most specific first
SELECT
    product_name,
    price,
    CASE
        WHEN price >= 50 THEN 'Premium'
        WHEN price >= 20 THEN 'Standard'
        ELSE 'Budget'
    END AS tier_right
FROM ecommerce.products
ORDER BY price DESC;