-- ============================================================================
-- EKEN Furniture Storefront - Trigger & Exception Handling Verification Tests
-- Course: Database Management System (24CSE0209)
-- Phase 8: Negative / Guardrail Test Cases (run with mysql --force)
-- ============================================================================

USE eken_db;

-- Test 1: Trigger trg_before_product_stock_update rejects negative stock_qty
UPDATE products SET stock_qty = -5 WHERE product_id = 'prod-01';

-- Test 2: Trigger trg_before_cart_item_insert rejects quantity > available stock
INSERT INTO cart_items (user_id, product_id, quantity)
VALUES ('user-kabir-mathur', 'prod-05', 999);

-- Test 3: Trigger trg_before_cart_item_insert rejects non-existent product_id
INSERT INTO cart_items (user_id, product_id, quantity)
VALUES ('user-kabir-mathur', 'prod-999', 1);

-- Test 4: Stored Procedure sp_add_to_cart validates and rolls back invalid product
CALL sp_add_to_cart('user-kabir-mathur', 'prod-999', 1);

-- Test 5: Stored Procedure sp_move_wishlist_to_cart rejects non-wishlisted item
CALL sp_move_wishlist_to_cart('user-kabir-mathur', 'prod-01');
