-- ============================================================================
-- EKEN Furniture Storefront - Procedural SQL (Procedures, Functions, Triggers, Cursors)
-- Course: Database Management System (24CSE0209)
-- Phases 6 & 7: Procedural SQL, Triggers, Cursors, Control Structures, Exception Handling
-- ============================================================================

USE eken_db;

DELIMITER $$

-- ============================================================================
-- A. STORED FUNCTIONS
-- ============================================================================

-- 1. Calculate total cart amount (in minor units / paise) for a given user
DROP FUNCTION IF EXISTS fn_calculate_cart_total$$
CREATE FUNCTION fn_calculate_cart_total(p_user_id VARCHAR(64))
RETURNS BIGINT
READS SQL DATA
BEGIN
  DECLARE v_total BIGINT DEFAULT 0;

  SELECT COALESCE(SUM(p.price_minor_units * c.quantity), 0)
    INTO v_total
    FROM cart_items c
    JOIN products p ON p.product_id = c.product_id
   WHERE c.user_id = p_user_id;

  RETURN v_total;
END$$

-- 2. Calculate final price after applying a percentage discount
DROP FUNCTION IF EXISTS fn_calculate_discounted_price$$
CREATE FUNCTION fn_calculate_discounted_price(
  p_product_id   VARCHAR(32),
  p_discount_pct DECIMAL(5,2)
)
RETURNS BIGINT
READS SQL DATA
BEGIN
  DECLARE v_base_price BIGINT DEFAULT NULL;
  DECLARE v_effective_pct DECIMAL(5,2);

  SELECT price_minor_units
    INTO v_base_price
    FROM products
   WHERE product_id = p_product_id;

  IF v_base_price IS NULL THEN
    RETURN 0;
  END IF;

  IF p_discount_pct < 0 THEN
    SET v_effective_pct = 0;
  ELSEIF p_discount_pct > 90 THEN
    SET v_effective_pct = 90;
  ELSE
    SET v_effective_pct = p_discount_pct;
  END IF;

  RETURN ROUND(v_base_price * (1 - (v_effective_pct / 100)));
END$$

-- 3. Calculate total number of products belonging to a category
DROP FUNCTION IF EXISTS fn_category_product_count$$
CREATE FUNCTION fn_category_product_count(p_category_id VARCHAR(32))
RETURNS INT
READS SQL DATA
BEGIN
  DECLARE v_count INT DEFAULT 0;

  SELECT COUNT(*)
    INTO v_count
    FROM products
   WHERE category_id = p_category_id;

  RETURN v_count;
END$$

-- ============================================================================
-- B. TRIGGERS
-- ============================================================================

-- 1. Validate quantity and available stock before inserting into cart_items
DROP TRIGGER IF EXISTS trg_before_cart_item_insert$$
CREATE TRIGGER trg_before_cart_item_insert
BEFORE INSERT ON cart_items
FOR EACH ROW
BEGIN
  DECLARE v_stock INT DEFAULT NULL;
  DECLARE v_in_stock BOOLEAN DEFAULT FALSE;

  SELECT stock_qty, in_stock
    INTO v_stock, v_in_stock
    FROM products
   WHERE product_id = NEW.product_id;

  IF v_stock IS NULL THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Referenced product does not exist.';
  END IF;

  IF NEW.quantity <= 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Cart item quantity must be at least 1.';
  END IF;

  IF v_in_stock = FALSE OR v_stock <= 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Cannot add out-of-stock furniture piece to cart.';
  END IF;

  IF NEW.quantity > v_stock THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Requested quantity exceeds available atelier stock.';
  END IF;
END$$

-- 2. Validate quantity and available stock before updating cart_items
DROP TRIGGER IF EXISTS trg_before_cart_item_update$$
CREATE TRIGGER trg_before_cart_item_update
BEFORE UPDATE ON cart_items
FOR EACH ROW
BEGIN
  DECLARE v_stock INT DEFAULT NULL;
  DECLARE v_in_stock BOOLEAN DEFAULT FALSE;

  SELECT stock_qty, in_stock
    INTO v_stock, v_in_stock
    FROM products
   WHERE product_id = NEW.product_id;

  IF v_stock IS NULL THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Referenced product does not exist.';
  END IF;

  IF NEW.quantity <= 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Cart item quantity must be at least 1.';
  END IF;

  IF v_in_stock = FALSE OR NEW.quantity > v_stock THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Updated cart quantity exceeds available atelier stock.';
  END IF;
END$$

-- 3. Prevent negative stock updates and automatically sync in_stock flag
DROP TRIGGER IF EXISTS trg_before_product_stock_update$$
CREATE TRIGGER trg_before_product_stock_update
BEFORE UPDATE ON products
FOR EACH ROW
BEGIN
  IF NEW.stock_qty < 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Invalid stock update: stock_qty cannot be negative.';
  END IF;

  SET NEW.in_stock = (NEW.stock_qty > 0);
END$$

-- ============================================================================
-- C. STORED PROCEDURES (with Exception Handling & Control Structures)
-- ============================================================================

-- 1. Add a product to a user's shopping cart (upsert + stock check + transaction)
DROP PROCEDURE IF EXISTS sp_add_to_cart$$
CREATE PROCEDURE sp_add_to_cart(
  IN p_user_id    VARCHAR(64),
  IN p_product_id VARCHAR(32),
  IN p_qty        INT
)
BEGIN
  DECLARE v_user_exists INT DEFAULT 0;
  DECLARE v_stock_qty   INT DEFAULT NULL;
  DECLARE v_existing_qty INT DEFAULT NULL;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  IF p_qty IS NULL OR p_qty <= 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Quantity to add must be greater than zero.';
  END IF;

  SELECT COUNT(*) INTO v_user_exists
    FROM users
   WHERE user_id = p_user_id;

  IF v_user_exists = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'User account not found.';
  END IF;

  SELECT stock_qty INTO v_stock_qty
    FROM products
   WHERE product_id = p_product_id;

  IF v_stock_qty IS NULL THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Requested product does not exist.';
  END IF;

  START TRANSACTION;

  SELECT quantity INTO v_existing_qty
    FROM cart_items
   WHERE user_id = p_user_id AND product_id = p_product_id
   FOR UPDATE;

  IF v_existing_qty IS NOT NULL THEN
    IF (v_existing_qty + p_qty) > v_stock_qty THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Combined cart quantity exceeds available stock.';
    END IF;

    UPDATE cart_items
       SET quantity = v_existing_qty + p_qty
     WHERE user_id = p_user_id AND product_id = p_product_id;
  ELSE
    INSERT INTO cart_items (user_id, product_id, quantity)
    VALUES (p_user_id, p_product_id, p_qty);
  END IF;

  COMMIT;

  SELECT c.cart_item_id,
         c.user_id,
         c.product_id,
         p.title,
         c.quantity,
         p.price_minor_units,
         (p.price_minor_units * c.quantity) AS line_total_minor_units,
         fn_calculate_cart_total(p_user_id) AS cart_total_minor_units
    FROM cart_items c
    JOIN products p ON p.product_id = c.product_id
   WHERE c.user_id = p_user_id AND c.product_id = p_product_id;
END$$

-- 2. Retrieve products belonging to a category with CASE-based sorting
DROP PROCEDURE IF EXISTS sp_get_products_by_category$$
CREATE PROCEDURE sp_get_products_by_category(
  IN p_category_slug VARCHAR(50),
  IN p_sort_by       VARCHAR(20)
)
BEGIN
  DECLARE v_cat_count INT DEFAULT 0;

  SELECT COUNT(*) INTO v_cat_count
    FROM categories
   WHERE slug = p_category_slug;

  IF v_cat_count = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Category slug not found.';
  END IF;

  SELECT p.product_id,
         p.title,
         p.slug,
         p.price_minor_units,
         p.original_price_minor_units,
         p.in_stock,
         p.stock_qty,
         p.featured,
         p.popularity,
         s.name AS seller_name,
         s.location AS seller_location,
         pi.image_url AS primary_image
    FROM products p
    JOIN categories c ON c.category_id = p.category_id
    JOIN sellers s    ON s.seller_id = p.seller_id
    LEFT JOIN product_images pi
      ON pi.product_id = p.product_id AND pi.display_order = 1
   WHERE c.slug = p_category_slug
   ORDER BY
     CASE WHEN p_sort_by = 'price-asc'  THEN p.price_minor_units END ASC,
     CASE WHEN p_sort_by = 'price-desc' THEN p.price_minor_units END DESC,
     CASE WHEN p_sort_by = 'popularity' THEN p.popularity END DESC,
     CASE WHEN p_sort_by = 'name'       THEN p.title END ASC,
     CASE WHEN p_sort_by = 'featured' OR p_sort_by IS NULL THEN p.featured END DESC,
     p.product_id ASC;
END$$

-- 3. Move a saved item from wishlist_items to cart_items atomically
DROP PROCEDURE IF EXISTS sp_move_wishlist_to_cart$$
CREATE PROCEDURE sp_move_wishlist_to_cart(
  IN p_user_id    VARCHAR(64),
  IN p_product_id VARCHAR(32)
)
BEGIN
  DECLARE v_in_wishlist INT DEFAULT 0;
  DECLARE v_existing_qty INT DEFAULT NULL;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  SELECT COUNT(*) INTO v_in_wishlist
    FROM wishlist_items
   WHERE user_id = p_user_id AND product_id = p_product_id;

  IF v_in_wishlist = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Product is not present in the user wishlist.';
  END IF;

  START TRANSACTION;

  SELECT quantity INTO v_existing_qty
    FROM cart_items
   WHERE user_id = p_user_id AND product_id = p_product_id
   FOR UPDATE;

  IF v_existing_qty IS NOT NULL THEN
    UPDATE cart_items
       SET quantity = v_existing_qty + 1
     WHERE user_id = p_user_id AND product_id = p_product_id;
  ELSE
    INSERT INTO cart_items (user_id, product_id, quantity)
    VALUES (p_user_id, p_product_id, 1);
  END IF;

  DELETE FROM wishlist_items
   WHERE user_id = p_user_id AND product_id = p_product_id;

  COMMIT;

  SELECT 'Moved from wishlist to cart successfully.' AS status_message,
         p_user_id AS user_id,
         p_product_id AS product_id,
         fn_calculate_cart_total(p_user_id) AS updated_cart_total_minor_units;
END$$

-- ============================================================================
-- D. CURSOR + LOOP + CONTROL STRUCTURES PROCEDURE
-- ============================================================================

-- 4. Summarize category inventory and price metrics using a SQL Cursor
DROP PROCEDURE IF EXISTS sp_generate_category_catalog_summary$$
CREATE PROCEDURE sp_generate_category_catalog_summary()
BEGIN
  DECLARE v_done       BOOLEAN DEFAULT FALSE;
  DECLARE v_cat_id     VARCHAR(32);
  DECLARE v_cat_name   VARCHAR(100);
  DECLARE v_prod_count INT DEFAULT 0;
  DECLARE v_total_stk  INT DEFAULT 0;
  DECLARE v_avg_price  BIGINT DEFAULT 0;
  DECLARE v_stock_tier VARCHAR(20);

  DECLARE cur_categories CURSOR FOR
    SELECT category_id, name
      FROM categories
     ORDER BY name ASC;

  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;

  DROP TEMPORARY TABLE IF EXISTS tmp_category_summary;
  CREATE TEMPORARY TABLE tmp_category_summary (
    category_id      VARCHAR(32),
    category_name    VARCHAR(100),
    product_count    INT,
    total_stock_qty  INT,
    avg_price_inr    DECIMAL(12,2),
    inventory_status VARCHAR(20)
  );

  OPEN cur_categories;

  read_loop: LOOP
    FETCH cur_categories INTO v_cat_id, v_cat_name;

    IF v_done THEN
      LEAVE read_loop;
    END IF;

    SET v_prod_count = fn_category_product_count(v_cat_id);

    SELECT COALESCE(SUM(stock_qty), 0),
           COALESCE(ROUND(AVG(price_minor_units)), 0)
      INTO v_total_stk, v_avg_price
      FROM products
     WHERE category_id = v_cat_id;

    CASE
      WHEN v_prod_count = 0 THEN SET v_stock_tier = 'Empty';
      WHEN v_total_stk < 20 THEN SET v_stock_tier = 'Limited';
      WHEN v_total_stk BETWEEN 20 AND 80 THEN SET v_stock_tier = 'Moderate';
      ELSE SET v_stock_tier = 'Abundant';
    END CASE;

    INSERT INTO tmp_category_summary
      (category_id, category_name, product_count, total_stock_qty, avg_price_inr, inventory_status)
    VALUES
      (v_cat_id, v_cat_name, v_prod_count, v_total_stk, v_avg_price / 100.0, v_stock_tier);
  END LOOP;

  CLOSE cur_categories;

  SELECT * FROM tmp_category_summary ORDER BY product_count DESC;
  DROP TEMPORARY TABLE IF EXISTS tmp_category_summary;
END$$

DELIMITER ;
