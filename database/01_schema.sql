-- ============================================================================
-- EKEN Furniture Storefront - Relational Database Schema (MySQL 8.0)
-- Course: Database Management System (24CSE0209)
-- Phase 4: Database, Tables, Constraints, and Indexes
-- ============================================================================

DROP DATABASE IF EXISTS eken_db;
CREATE DATABASE eken_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE eken_db;

-- ----------------------------------------------------------------------------
-- 1. CATEGORIES (Room / Space collections from src/data/categories.js)
-- ----------------------------------------------------------------------------
CREATE TABLE categories (
  category_id  VARCHAR(32)  NOT NULL,
  slug         VARCHAR(50)  NOT NULL,
  name         VARCHAR(100) NOT NULL,
  description  TEXT         NOT NULL,
  image_url    VARCHAR(255) NOT NULL,
  CONSTRAINT pk_categories PRIMARY KEY (category_id),
  CONSTRAINT uq_categories_slug UNIQUE (slug)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 2. SELLERS (Craft Ateliers & Workshops from src/data/sellers.js)
-- ----------------------------------------------------------------------------
CREATE TABLE sellers (
  seller_id        VARCHAR(32)   NOT NULL,
  name             VARCHAR(120)  NOT NULL,
  location         VARCHAR(80)   NOT NULL,
  state            VARCHAR(80)   NOT NULL,
  bio              TEXT          NOT NULL,
  specialty        TEXT          NOT NULL,
  established_year SMALLINT      NOT NULL,
  rating           DECIMAL(2,1)  NOT NULL DEFAULT 5.0,
  review_count     INT           NOT NULL DEFAULT 0,
  avatar_url       VARCHAR(255)  NOT NULL,
  cover_image_url  VARCHAR(255)  NOT NULL,
  phone            VARCHAR(30)   NULL,
  email            VARCHAR(150)  NOT NULL,
  featured_piece   VARCHAR(150)  NULL,
  CONSTRAINT pk_sellers PRIMARY KEY (seller_id),
  CONSTRAINT uq_sellers_email UNIQUE (email),
  CONSTRAINT chk_sellers_year CHECK (established_year >= 1800),
  CONSTRAINT chk_sellers_rating CHECK (rating BETWEEN 1.0 AND 5.0),
  CONSTRAINT chk_sellers_review_count CHECK (review_count >= 0)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 3. PRODUCTS (Furniture pieces from src/data/products.js)
--    Currency values are stored in integer minor units (paise), matching frontend.
-- ----------------------------------------------------------------------------
CREATE TABLE products (
  product_id                VARCHAR(32)  NOT NULL,
  category_id               VARCHAR(32)  NOT NULL,
  seller_id                 VARCHAR(32)  NOT NULL,
  title                     VARCHAR(150) NOT NULL,
  slug                      VARCHAR(160) NOT NULL,
  description               TEXT         NOT NULL,
  price_minor_units         BIGINT       NOT NULL,
  original_price_minor_units BIGINT      NOT NULL,
  currency                  CHAR(3)      NOT NULL DEFAULT 'INR',
  width_cm                  INT          NOT NULL,
  height_cm                 INT          NOT NULL,
  depth_cm                  INT          NOT NULL,
  dimension_unit            VARCHAR(10)  NOT NULL DEFAULT 'cm',
  lead_time                 VARCHAR(40)  NOT NULL,
  stock_qty                 INT          NOT NULL DEFAULT 10,
  in_stock                  BOOLEAN      NOT NULL DEFAULT TRUE,
  featured                  BOOLEAN      NOT NULL DEFAULT FALSE,
  popularity                INT          NOT NULL DEFAULT 0,
  room_type                 VARCHAR(60)  NOT NULL,
  created_at                TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_products PRIMARY KEY (product_id),
  CONSTRAINT uq_products_slug UNIQUE (slug),
  CONSTRAINT fk_products_category FOREIGN KEY (category_id)
    REFERENCES categories (category_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  CONSTRAINT fk_products_seller FOREIGN KEY (seller_id)
    REFERENCES sellers (seller_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  CONSTRAINT chk_products_price CHECK (price_minor_units > 0),
  CONSTRAINT chk_products_orig_price CHECK (original_price_minor_units >= price_minor_units),
  CONSTRAINT chk_products_dims CHECK (width_cm > 0 AND height_cm > 0 AND depth_cm > 0),
  CONSTRAINT chk_products_stock CHECK (stock_qty >= 0),
  CONSTRAINT chk_products_popularity CHECK (popularity >= 0)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 4. PRODUCT_IMAGES (1NF decomposition of products.images[])
-- ----------------------------------------------------------------------------
CREATE TABLE product_images (
  image_id      INT          NOT NULL AUTO_INCREMENT,
  product_id    VARCHAR(32)  NOT NULL,
  image_url     VARCHAR(255) NOT NULL,
  display_order TINYINT      NOT NULL DEFAULT 1,
  CONSTRAINT pk_product_images PRIMARY KEY (image_id),
  CONSTRAINT uq_product_image_order UNIQUE (product_id, display_order),
  CONSTRAINT fk_product_images_product FOREIGN KEY (product_id)
    REFERENCES products (product_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE,
  CONSTRAINT chk_image_order CHECK (display_order > 0)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 5. PRODUCT_MATERIALS (1NF decomposition of products.materials[])
-- ----------------------------------------------------------------------------
CREATE TABLE product_materials (
  product_id    VARCHAR(32)  NOT NULL,
  material_name VARCHAR(120) NOT NULL,
  CONSTRAINT pk_product_materials PRIMARY KEY (product_id, material_name),
  CONSTRAINT fk_product_materials_product FOREIGN KEY (product_id)
    REFERENCES products (product_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 6. USERS (Customer accounts from src/context/AuthContext.jsx)
--    Passwords are stored exclusively as 64-char SHA-256 hex digests.
-- ----------------------------------------------------------------------------
CREATE TABLE users (
  user_id       VARCHAR(64)  NOT NULL,
  full_name     VARCHAR(120) NOT NULL,
  email         VARCHAR(150) NOT NULL,
  phone         VARCHAR(30)  NOT NULL DEFAULT '',
  password_hash CHAR(64)     NOT NULL,
  role          VARCHAR(20)  NOT NULL DEFAULT 'customer',
  verified      BOOLEAN      NOT NULL DEFAULT TRUE,
  created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_users PRIMARY KEY (user_id),
  CONSTRAINT uq_users_email UNIQUE (email),
  CONSTRAINT chk_users_role CHECK (role IN ('customer'))
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 7. CART_ITEMS (M:N relationship between users and products with quantity)
-- ----------------------------------------------------------------------------
CREATE TABLE cart_items (
  cart_item_id INT         NOT NULL AUTO_INCREMENT,
  user_id      VARCHAR(64) NOT NULL,
  product_id   VARCHAR(32) NOT NULL,
  quantity     INT         NOT NULL,
  added_at     TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at   TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_cart_items PRIMARY KEY (cart_item_id),
  CONSTRAINT uq_cart_user_product UNIQUE (user_id, product_id),
  CONSTRAINT fk_cart_user FOREIGN KEY (user_id)
    REFERENCES users (user_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE,
  CONSTRAINT fk_cart_product FOREIGN KEY (product_id)
    REFERENCES products (product_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE,
  CONSTRAINT chk_cart_quantity CHECK (quantity > 0)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 8. WISHLIST_ITEMS (M:N saved favorites between users and products)
-- ----------------------------------------------------------------------------
CREATE TABLE wishlist_items (
  wishlist_item_id INT         NOT NULL AUTO_INCREMENT,
  user_id          VARCHAR(64) NOT NULL,
  product_id       VARCHAR(32) NOT NULL,
  added_at         TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_wishlist_items PRIMARY KEY (wishlist_item_id),
  CONSTRAINT uq_wishlist_user_product UNIQUE (user_id, product_id),
  CONSTRAINT fk_wishlist_user FOREIGN KEY (user_id)
    REFERENCES users (user_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE,
  CONSTRAINT fk_wishlist_product FOREIGN KEY (product_id)
    REFERENCES products (product_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- INDEXES FOR QUERY PERFORMANCE (Filtering, Sorting, Search, Joins)
-- ----------------------------------------------------------------------------
CREATE INDEX idx_products_category ON products (category_id);
CREATE INDEX idx_products_seller   ON products (seller_id);
CREATE INDEX idx_products_price    ON products (price_minor_units);
CREATE INDEX idx_products_featured ON products (featured, popularity DESC);
CREATE INDEX idx_products_title    ON products (title);
CREATE INDEX idx_cart_user         ON cart_items (user_id);
CREATE INDEX idx_wishlist_user     ON wishlist_items (user_id);
