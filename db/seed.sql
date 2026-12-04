-- Sample products matching the storefront's initial Best sellers section.
-- Apply after schema.sql: sqlite3 luma.db < db/seed.sql
PRAGMA foreign_keys = ON;

INSERT OR IGNORE INTO categories (name, slug) VALUES
  ('Women', 'women'),
  ('Men', 'men'),
  ('Accessories', 'accessories');

INSERT OR IGNORE INTO products
  (category_id, name, slug, description, price_cents, image_url, color, inventory, is_featured)
VALUES
  ((SELECT id FROM categories WHERE slug = 'men'), 'Classic relaxed tee', 'classic-relaxed-tee',
   'A soft, everyday tee with an easy relaxed fit.', 4800,
   'https://images.unsplash.com/photo-1523398002811-999ca8dec234?auto=format&fit=crop&w=700&q=85', 'Washed black', 40, 1),
  ((SELECT id FROM categories WHERE slug = 'accessories'), 'Everyday leather bag', 'everyday-leather-bag',
   'A versatile carryall made for everyday use.', 14800,
   'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?auto=format&fit=crop&w=700&q=85', 'Cognac', 18, 1),
  ((SELECT id FROM categories WHERE slug = 'women'), 'Straight-leg denim', 'straight-leg-denim',
   'Vintage-inspired denim with a timeless straight leg.', 9800,
   'https://images.unsplash.com/photo-1542272604-787c3835535d?auto=format&fit=crop&w=700&q=85', 'Vintage blue', 24, 1),
  ((SELECT id FROM categories WHERE slug = 'men'), 'Court sneakers', 'court-sneakers',
   'Clean, comfortable court sneakers in a versatile neutral.', 11200,
   'https://images.unsplash.com/photo-1549298916-b41d501d3772?auto=format&fit=crop&w=700&q=85', 'Cloud / Natural', 16, 1);
