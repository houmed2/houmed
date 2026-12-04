# Database

The storefront currently runs as a static HTML/CSS/JavaScript page. This folder provides a SQLite schema and sample catalog data as a starting point for adding a server/API; the current browser page does not connect to this database yet.

## Create and seed a local database

Requires SQLite 3.35 or newer. From the repository root:

```bash
sqlite3 luma.db < db/schema.sql
sqlite3 luma.db < db/seed.sql
```

Check the catalog:

```bash
sqlite3 luma.db 'SELECT name, printf("$%.2f", price_cents / 100.0) AS price FROM products;'
```

The schema covers product categories and inventory, customers, anonymous or signed-in carts, orders and immutable order-item price snapshots, and newsletter subscriptions. Prices are stored as integer cents to avoid floating-point currency errors. Do not store payment-card details in this database; use a payment provider and retain only its safe transaction reference in a future backend.
