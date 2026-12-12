# EKEN DBMS Project — Viva Preparation Guide (24CSE0209)

> **Scope:** 8-Table MySQL Relational Backend for the EKEN Handcrafted Solid-Wood Furniture Storefront (`categories`, `sellers`, `products`, `product_images`, `product_materials`, `users`, `cart_items`, `wishlist_items`).

---

## 1. Core Database Components Explained Simply

### A. Normalization (1NF, 2NF, 3NF)
- **What it is:** Organizing tables and columns to eliminate redundant data and update/insert/delete anomalies.
- **Why it is required:** In the frontend (`src/data/products.js`, `src/data/categories.js`, `CartContext.jsx`), arrays like `images[]` and `materials[]`, nested objects like `dimensions`, and derived counts like `productCount` are embedded directly inside objects. Storing them as-is in a database causes repeating groups and inconsistent updates.
- **How it works in EKEN:**
  - **1NF:** Split `images[]` into `product_images` and `materials[]` into `product_materials`; split `dimensions` into `width_cm`, `height_cm`, `depth_cm`, `dimension_unit`.
  - **2NF:** Every non-key column in composite-key / bridge tables (`product_materials`, `cart_items`, `wishlist_items`) depends on the entire key (e.g., `quantity` depends on both `user_id` and `product_id`).
  - **3NF:** Removed `productCount` from `categories` (computed dynamically via `COUNT(*)` / `fn_category_product_count`) and kept only `product_id` in `cart_items` and `wishlist_items` instead of duplicating product title or price.

### B. Stored Procedures (`sp_add_to_cart`, `sp_get_products_by_category`, `sp_move_wishlist_to_cart`)
- **What it is:** Precompiled SQL routines stored inside the database that accept parameters (`IN`) and execute multi-step logic or transactions.
- **Why it is required:** Operations like adding to cart or moving an item from wishlist to cart involve multiple checks and writes (`SELECT` + `INSERT`/`UPDATE` + `DELETE`). Putting them in a procedure ensures atomicity and consistency.
- **Where used:** `CartContext` (`sp_add_to_cart`), `CategoryPage` (`sp_get_products_by_category`), and `WishlistPage` (`sp_move_wishlist_to_cart`).
- **How to demonstrate:**
  ```sql
  CALL sp_add_to_cart('user-aditya-sharma', 'prod-01', 1);
  CALL sp_get_products_by_category('dining', 'price-asc');
  CALL sp_move_wishlist_to_cart('user-aditya-sharma', 'prod-03');
  ```

### C. Stored Functions (`fn_calculate_cart_total`, `fn_calculate_discounted_price`, `fn_category_product_count`)
- **What it is:** Subroutines that accept inputs, perform a calculation/lookup, and **always return a single value** (`RETURNS BIGINT` / `INT`), so they can be called directly inside `SELECT` queries.
- **Why it is required:** Centralizes business formulas like cart subtotal (`price_minor_units * quantity`) and category product count so they aren't duplicated or stale.
- **How to demonstrate:**
  ```sql
  SELECT fn_calculate_cart_total('user-aditya-sharma');
  SELECT fn_calculate_discounted_price('prod-01', 15.00);
  SELECT name, fn_category_product_count(category_id) FROM categories;
  ```

### D. Triggers (`trg_before_cart_item_insert`, `trg_before_cart_item_update`, `trg_before_product_stock_update`)
- **What it is:** Database blocks that fire automatically `BEFORE` or `AFTER` an `INSERT`, `UPDATE`, or `DELETE` on a table.
- **Why it is required:** Even if a developer writes a raw SQL query directly (bypassing the backend API), the database itself must reject invalid stock quantities (`stock_qty < 0`), keep `in_stock` synced with `stock_qty`, and block adding out-of-stock or excess quantities to `cart_items`.
- **How to demonstrate:**
  ```sql
  UPDATE products SET stock_qty = 0 WHERE product_id = 'prod-02'; -- automatically sets in_stock = 0
  UPDATE products SET stock_qty = -5 WHERE product_id = 'prod-01'; -- rejected by trigger
  ```

### E. Cursors & Control Structures (`sp_generate_category_catalog_summary`)
- **What it is:** A pointer that fetches rows from a `SELECT` result set one row at a time inside a loop (`DECLARE CURSOR`, `OPEN`, `FETCH`, `CLOSE`).
- **Why it is required:** Useful when iterating over every category to compute per-category product counts, stock totals, and average prices, then classify inventory health (`Empty`, `Limited`, `Moderate`, `Abundant`) via `CASE`.
- **How to demonstrate:**
  ```sql
  CALL sp_generate_category_catalog_summary();
  ```

### F. Exception Handling (`DECLARE EXIT HANDLER`, `CONTINUE HANDLER`, `SIGNAL`, `RESIGNAL`)
- **What it is:** Structured error handling inside MySQL routines.
- **Where used:**
  - `DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;` tells the cursor loop when all rows have been read.
  - `DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;` rolls back failed transactions in `sp_add_to_cart` and `sp_move_wishlist_to_cart` so partial changes never persist.
  - `SIGNAL SQLSTATE '45000'` raises custom user-friendly validation errors from triggers and procedures.

---

## 2. Likely Viva Questions & Crisp Answers

1. **Q: Why did you create 8 tables instead of keeping everything in 3–4 tables?**
   **A:** The frontend has multi-valued fields (`images[]`, `materials[]`) and two many-to-many user relationships (`cart_items`, `wishlist_items`). Decomposing them into separate tables satisfies **1NF** (no arrays/repeating groups) and **M:N mapping** without storing duplicate JSON.

2. **Q: Why didn't you create a separate `carts` table in addition to `cart_items`?**
   **A:** Each registered user has only one active shopping cart, and the cart total is derived using `fn_calculate_cart_total(user_id)`. Adding a `carts` header table would create unnecessary complexity without storing any extra meaningful data.

3. **Q: Why are prices stored as `BIGINT` (`price_minor_units`, e.g., `6200000`) instead of `FLOAT` or `DECIMAL`?**
   **A:** The EKEN frontend (`src/utils/formatPrice.js`) stores prices in integer paise (`₹62,000 = 6200000`) to avoid floating-point rounding errors during subtotal arithmetic. Matching that in `BIGINT` keeps backend and frontend calculations exact.

4. **Q: What is the difference between a Stored Procedure and a Stored Function in your project?**
   **A:** A **Function** (e.g., `fn_calculate_cart_total`) returns exactly one value, cannot manage transactions (`COMMIT`/`ROLLBACK`), and can be used inside a `SELECT` query. A **Procedure** (e.g., `sp_move_wishlist_to_cart`) is invoked with `CALL`, can modify tables, return result sets, and handle transactions with `ROLLBACK`.

5. **Q: Why did you remove `productCount` from `categories`?**
   **A:** `productCount` is a derived attribute computable from `products`. Storing it directly creates an update anomaly whenever a product is added, deleted, or moved to another category. Computing it via `fn_category_product_count()` keeps the schema in **3NF**.

6. **Q: What happens if a `products` row is deleted? What happens to `product_images` and `categories`?**
   **A:** `product_images` and `product_materials` have `ON DELETE CASCADE`, so child images/materials are removed automatically. Conversely, `products` references `categories` and `sellers` with `ON DELETE RESTRICT`, preventing accidental deletion of a category or atelier that still has furniture pieces.

7. **Q: How does `CONTINUE HANDLER` differ from `EXIT HANDLER` in your SQL scripts?**
   **A:** In `sp_generate_category_catalog_summary`, `CONTINUE HANDLER FOR NOT FOUND` sets `v_done = TRUE` and lets execution continue to `LEAVE read_loop` and `CLOSE cur_categories`. In `sp_add_to_cart`, `EXIT HANDLER FOR SQLEXCEPTION` immediately runs `ROLLBACK; RESIGNAL;` and exits the procedure on any SQL error.

8. **Q: Why store SHA-256 `CHAR(64)` hashes in `users.password_hash` instead of plaintext passwords?**
   **A:** The frontend (`src/utils/authCrypto.js`) hashes passwords with SHA-256 (`64` hex characters) so plaintext passwords are never stored or exposed. Using `CHAR(64)` matches this fixed-length hash format efficiently.

---

## 3. Step-by-Step Live Demonstration Sequence (For 3 Marks: Demonstration Skill)

Follow this exact 5-minute sequence during evaluation so every concept flows logically:

1. **Step 1 — Context & ERD (`docs/eken_erd.png`):** Briefly introduce EKEN (handcrafted furniture storefront) and walk through the 8 entities, primary/foreign keys, and `1:N` / `M:N` cardinalities.
2. **Step 2 — Normalized Relational Schema (`01_schema.sql`):** Show `SHOW TABLES;` and `DESCRIBE products;` in MySQL, explaining why `product_images` and `product_materials` satisfy **1NF**, composite/bridge tables satisfy **2NF**, and removing `productCount` from `categories` satisfies **3NF**.
3. **Step 3 — Real Frontend Dataset (`02_seed_data.sql`):** Run the row-count summary (`5` categories, `5` sellers, `40` products, `80` images, `123` materials, `4` users).
4. **Step 4 — Core Queries & Aggregations (`04_queries_usecases.sql`):** Demonstrate `UC-02` (search + `EXISTS`), `UC-03` (multi-table `JOIN` for product detail), `UC-04` (`GROUP BY` + `HAVING`), `UC-05` (subquery), and `UC-13` (`LEFT JOIN` + `CASE`).
5. **Step 5 — Procedural SQL (`03_procedural_sql.sql` & `05_trigger_exception_tests.sql`):**
   - Call `fn_calculate_cart_total('user-aditya-sharma')` and `fn_category_product_count('living-room')`.
   - Call `sp_add_to_cart` and `sp_move_wishlist_to_cart`, showing atomic cart/wishlist updates.
   - Show trigger behavior: `UPDATE products SET stock_qty = 0` auto-syncs `in_stock = 0`, and negative `stock_qty = -5` or over-stock cart insertion is blocked via `SIGNAL SQLSTATE '45000'`.
   - Call `sp_generate_category_catalog_summary()` to demonstrate the `CURSOR` + `LOOP` + `CONTINUE HANDLER` + `CASE`.

---

## 4. Team Contribution & Engagement Matrix (For 3 Marks: Level of Engagement)

| Team Member | Roll Number | Assigned DBMS Module & Deliverables |
|---|---|---|
| *Member 1* | *Roll No.* | Frontend analysis, Entity identification, ER Diagram (`eken_erd.png`) |
| *Member 2* | *Roll No.* | Relational mapping, Normalization (1NF–3NF), DDL Schema (`01_schema.sql`) |
| *Member 3* | *Roll No.* | Seed data extraction (`02_seed_data.sql`), Use Cases & Queries (`04_queries_usecases.sql`) |
| *Member 4* | *Roll No.* | Stored Procedures, Functions, Triggers, Cursors (`03_procedural_sql.sql`), Report & Testing |

