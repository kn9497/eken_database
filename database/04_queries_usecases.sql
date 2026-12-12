-- ============================================================================
-- EKEN Furniture Storefront - Practical Use Cases & SQL Queries
-- Course: Database Management System (24CSE0209)
-- Phases 5 & 8: Schema Verification, DML, Joins, Aggregations, Subqueries & Procedural SQL
-- ============================================================================

USE eken_db;

-- ----------------------------------------------------------------------------
-- Schema & Seed Verification
-- ----------------------------------------------------------------------------
SHOW TABLES;
DESCRIBE products;
DESCRIBE cart_items;

SELECT
  (SELECT COUNT(*) FROM categories)        AS total_categories,
  (SELECT COUNT(*) FROM sellers)           AS total_sellers,
  (SELECT COUNT(*) FROM products)          AS total_products,
  (SELECT COUNT(*) FROM product_images)    AS total_images,
  (SELECT COUNT(*) FROM product_materials) AS total_materials,
  (SELECT COUNT(*) FROM users)             AS total_users;

-- ----------------------------------------------------------------------------
-- UC-01: Register a New Customer Account (INSERT)
-- ----------------------------------------------------------------------------
INSERT INTO users (user_id, full_name, email, phone, password_hash, role, verified)
VALUES (
  'user-kabir-mathur',
  'Kabir Mathur',
  'kabir@example.com',
  '+91 9810098100',
  '2c26b46b68ffc68ff99b453c1d30413413422d706483bfa0f98a5e886266e7ae',
  'customer',
  TRUE
);

SELECT user_id, full_name, email, role, verified
  FROM users
 WHERE email = 'kabir@example.com';

-- ----------------------------------------------------------------------------
-- UC-02: Catalog Search, In-Stock Filtering & Price Sorting (SELECT, WHERE, ORDER BY, EXISTS)
-- Matches src/pages/ProductsPage.jsx (Compatible with MySQL 8.0 ONLY_FULL_GROUP_BY)
-- ----------------------------------------------------------------------------
SELECT p.product_id,
       p.title,
       ROUND(p.price_minor_units / 100, 0) AS price_inr,
       p.stock_qty,
       p.popularity
  FROM products p
 WHERE p.in_stock = TRUE
   AND (
     p.title LIKE '%Teak%'
     OR p.description LIKE '%Teak%'
     OR EXISTS (
       SELECT 1
         FROM product_materials pm
        WHERE pm.product_id = p.product_id
          AND pm.material_name LIKE '%Teak%'
     )
   )
 ORDER BY p.price_minor_units ASC;

-- ----------------------------------------------------------------------------
-- UC-03: Retrieve Complete Product Details by ID (Multi-Table INNER/LEFT JOIN)
-- Matches src/pages/ProductDetailPage.jsx
-- ----------------------------------------------------------------------------
SELECT p.product_id,
       p.title,
       c.name AS category_name,
       s.name AS seller_name,
       s.location AS atelier_city,
       ROUND(p.price_minor_units / 100, 0) AS price_inr,
       CONCAT(p.width_cm, ' x ', p.height_cm, ' x ', p.depth_cm, ' ', p.dimension_unit) AS dimensions,
       GROUP_CONCAT(DISTINCT pm.material_name ORDER BY pm.material_name SEPARATOR ', ') AS materials,
       MIN(pi.image_url) AS primary_image
  FROM products p
  JOIN categories c ON c.category_id = p.category_id
  JOIN sellers s    ON s.seller_id = p.seller_id
  LEFT JOIN product_materials pm ON pm.product_id = p.product_id
  LEFT JOIN product_images pi    ON pi.product_id = p.product_id
 WHERE p.product_id = 'prod-01'
 GROUP BY p.product_id, p.title, c.name, s.name, s.location,
          p.price_minor_units, p.width_cm, p.height_cm, p.depth_cm, p.dimension_unit;

-- ----------------------------------------------------------------------------
-- UC-04: Atelier Product Portfolio & Pricing Statistics (GROUP BY, HAVING, Aggregates)
-- ----------------------------------------------------------------------------
SELECT s.seller_id,
       s.name AS atelier_name,
       s.location,
       COUNT(p.product_id) AS total_pieces,
       SUM(p.stock_qty) AS total_units_in_stock,
       ROUND(AVG(p.price_minor_units) / 100, 0) AS avg_price_inr,
       ROUND(MAX(p.price_minor_units) / 100, 0) AS max_price_inr
  FROM sellers s
  JOIN products p ON p.seller_id = s.seller_id
 GROUP BY s.seller_id, s.name, s.location
HAVING COUNT(p.product_id) >= 5
 ORDER BY avg_price_inr DESC;

-- ----------------------------------------------------------------------------
-- UC-05: Find Premium Pieces Priced Above Catalog Average (Subquery)
-- ----------------------------------------------------------------------------
SELECT product_id,
       title,
       ROUND(price_minor_units / 100, 0) AS price_inr
  FROM products
 WHERE price_minor_units > (SELECT AVG(price_minor_units) FROM products)
 ORDER BY price_minor_units DESC
 LIMIT 10;

-- ----------------------------------------------------------------------------
-- UC-06: Update Product Stock to Zero & Observe Auto-Sync Trigger (UPDATE + Trigger)
-- ----------------------------------------------------------------------------
UPDATE products
   SET stock_qty = 0
 WHERE product_id = 'prod-02';

SELECT product_id, title, stock_qty, in_stock
  FROM products
 WHERE product_id = 'prod-02';

-- Restore stock so subsequent cart tests remain valid
UPDATE products
   SET stock_qty = 8
 WHERE product_id = 'prod-02';

-- ----------------------------------------------------------------------------
-- UC-07: Remove an Item from User Wishlist (DELETE)
-- Matches src/pages/WishlistPage.jsx
-- ----------------------------------------------------------------------------
DELETE FROM wishlist_items
 WHERE user_id = 'user-patron-default'
   AND product_id = 'prod-11';

SELECT * FROM wishlist_items WHERE user_id = 'user-patron-default';

-- ----------------------------------------------------------------------------
-- UC-08: Stored Functions Demonstration
-- ----------------------------------------------------------------------------
SELECT u.full_name,
       fn_calculate_cart_total(u.user_id) AS cart_total_paise,
       ROUND(fn_calculate_cart_total(u.user_id) / 100, 0) AS cart_total_inr
  FROM users u
 WHERE u.user_id = 'user-aditya-sharma';

SELECT product_id,
       title,
       ROUND(price_minor_units / 100, 0) AS current_price_inr,
       ROUND(fn_calculate_discounted_price(product_id, 15.00) / 100, 0) AS festive_15pct_off_inr
  FROM products
 WHERE product_id IN ('prod-01', 'prod-05', 'prod-33');

SELECT category_id,
       name,
       fn_category_product_count(category_id) AS product_count
  FROM categories;

-- ----------------------------------------------------------------------------
-- UC-09: Stored Procedure - Add Item to Cart (Upsert + Transaction)
-- ----------------------------------------------------------------------------
CALL sp_add_to_cart('user-kabir-mathur', 'prod-01', 1);
CALL sp_add_to_cart('user-kabir-mathur', 'prod-01', 1);

-- ----------------------------------------------------------------------------
-- UC-10: Stored Procedure - Filter & Sort Products by Category Slug
-- ----------------------------------------------------------------------------
CALL sp_get_products_by_category('dining', 'price-asc');

-- ----------------------------------------------------------------------------
-- UC-11: Stored Procedure - Move Saved Item from Wishlist to Cart Atomically
-- ----------------------------------------------------------------------------
CALL sp_move_wishlist_to_cart('user-aditya-sharma', 'prod-03');

SELECT cart_item_id, user_id, product_id, quantity FROM cart_items WHERE user_id = 'user-aditya-sharma';
SELECT wishlist_item_id, user_id, product_id FROM wishlist_items WHERE user_id = 'user-aditya-sharma';

-- ----------------------------------------------------------------------------
-- UC-12: Cursor & Control Structures - Category Inventory Summary Report
-- ----------------------------------------------------------------------------
CALL sp_generate_category_catalog_summary();

-- ----------------------------------------------------------------------------
-- UC-13: User Cart Engagement Overview (LEFT JOIN + COALESCE + CASE Expression)
-- Identifies both active shoppers and patrons with empty carts.
-- ----------------------------------------------------------------------------
SELECT u.user_id,
       u.full_name,
       COALESCE(SUM(c.quantity), 0) AS total_cart_units,
       ROUND(fn_calculate_cart_total(u.user_id) / 100, 0) AS cart_value_inr,
       CASE
         WHEN COALESCE(SUM(c.quantity), 0) = 0 THEN 'Empty Cart'
         WHEN SUM(c.quantity) = 1 THEN 'Single Piece Selected'
         ELSE 'Multi-Piece Selection'
       END AS cart_status
  FROM users u
  LEFT JOIN cart_items c ON c.user_id = u.user_id
 GROUP BY u.user_id, u.full_name
 ORDER BY cart_value_inr DESC, u.full_name ASC;
