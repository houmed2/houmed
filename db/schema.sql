-- LUMA storefront database schema (SQLite 3.35+)
-- Apply with: sqlite3 luma.db < db/schema.sql
PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS categories (
  id          INTEGER PRIMARY KEY,
  name        TEXT NOT NULL UNIQUE,
  slug        TEXT NOT NULL UNIQUE,
  created_at  TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS products (
  id             INTEGER PRIMARY KEY,
  category_id    INTEGER REFERENCES categories(id) ON DELETE SET NULL,
  name           TEXT NOT NULL,
  slug           TEXT NOT NULL UNIQUE,
  description    TEXT NOT NULL DEFAULT '',
  price_cents    INTEGER NOT NULL CHECK (price_cents >= 0),
  compare_at_cents INTEGER CHECK (compare_at_cents IS NULL OR compare_at_cents >= price_cents),
  image_url      TEXT NOT NULL DEFAULT '',
  color          TEXT NOT NULL DEFAULT '',
  inventory      INTEGER NOT NULL DEFAULT 0 CHECK (inventory >= 0),
  is_featured    INTEGER NOT NULL DEFAULT 0 CHECK (is_featured IN (0, 1)),
  is_active      INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
  created_at     TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at     TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS customers (
  id            INTEGER PRIMARY KEY,
  email         TEXT NOT NULL COLLATE NOCASE UNIQUE,
  first_name    TEXT NOT NULL DEFAULT '',
  last_name     TEXT NOT NULL DEFAULT '',
  phone         TEXT,
  created_at    TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- A cart can belong to a signed-in customer or an anonymous browser session.
CREATE TABLE IF NOT EXISTS cart_items (
  id            INTEGER PRIMARY KEY,
  customer_id   INTEGER REFERENCES customers(id) ON DELETE CASCADE,
  session_key   TEXT,
  product_id    INTEGER NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  quantity      INTEGER NOT NULL DEFAULT 1 CHECK (quantity > 0),
  created_at    TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at    TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CHECK (customer_id IS NOT NULL OR session_key IS NOT NULL)
);
CREATE UNIQUE INDEX IF NOT EXISTS idx_cart_customer_product
  ON cart_items(customer_id, product_id) WHERE customer_id IS NOT NULL;
CREATE UNIQUE INDEX IF NOT EXISTS idx_cart_session_product
  ON cart_items(session_key, product_id) WHERE session_key IS NOT NULL;

CREATE TABLE IF NOT EXISTS orders (
  id                INTEGER PRIMARY KEY,
  order_number      TEXT NOT NULL UNIQUE,
  customer_id       INTEGER REFERENCES customers(id) ON DELETE SET NULL,
  email             TEXT NOT NULL COLLATE NOCASE,
  status            TEXT NOT NULL DEFAULT 'pending'
                    CHECK (status IN ('pending', 'paid', 'processing', 'shipped', 'completed', 'cancelled', 'refunded')),
  subtotal_cents    INTEGER NOT NULL CHECK (subtotal_cents >= 0),
  shipping_cents    INTEGER NOT NULL DEFAULT 0 CHECK (shipping_cents >= 0),
  tax_cents         INTEGER NOT NULL DEFAULT 0 CHECK (tax_cents >= 0),
  total_cents       INTEGER NOT NULL CHECK (total_cents >= 0),
  shipping_name     TEXT NOT NULL DEFAULT '',
  shipping_address  TEXT NOT NULL DEFAULT '',
  shipping_city     TEXT NOT NULL DEFAULT '',
  shipping_region   TEXT NOT NULL DEFAULT '',
  shipping_postal   TEXT NOT NULL DEFAULT '',
  shipping_country  TEXT NOT NULL DEFAULT '',
  created_at        TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at        TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Product name and price are snapshotted so past receipts remain accurate.
CREATE TABLE IF NOT EXISTS order_items (
  id                    INTEGER PRIMARY KEY,
  order_id              INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  product_id            INTEGER REFERENCES products(id) ON DELETE SET NULL,
  product_name          TEXT NOT NULL,
  unit_price_cents      INTEGER NOT NULL CHECK (unit_price_cents >= 0),
  quantity              INTEGER NOT NULL CHECK (quantity > 0),
  line_total_cents      INTEGER NOT NULL CHECK (line_total_cents >= 0)
);

CREATE TABLE IF NOT EXISTS newsletter_subscribers (
  id            INTEGER PRIMARY KEY,
  email         TEXT NOT NULL COLLATE NOCASE UNIQUE,
  subscribed_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  unsubscribed_at TEXT
);

CREATE INDEX IF NOT EXISTS idx_products_category_active
  ON products(category_id, is_active);
CREATE INDEX IF NOT EXISTS idx_orders_customer_created
  ON orders(customer_id, created_at);
CREATE INDEX IF NOT EXISTS idx_order_items_order
  ON order_items(order_id);
CREATE INDEX IF NOT EXISTS idx_cart_customer
  ON cart_items(customer_id);
