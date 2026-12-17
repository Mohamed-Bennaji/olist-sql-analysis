-- Indexes so the joins run fast (run once after loading the CSVs)
CREATE INDEX IF NOT EXISTS ix_orders_customer   ON orders(customer_id);
CREATE INDEX IF NOT EXISTS ix_orders_id         ON orders(order_id);
CREATE INDEX IF NOT EXISTS ix_customers_id      ON customers(customer_id);
CREATE INDEX IF NOT EXISTS ix_customers_unique  ON customers(customer_unique_id);
CREATE INDEX IF NOT EXISTS ix_items_order       ON order_items(order_id);
CREATE INDEX IF NOT EXISTS ix_items_seller      ON order_items(seller_id);
CREATE INDEX IF NOT EXISTS ix_reviews_order     ON order_reviews(order_id);
CREATE INDEX IF NOT EXISTS ix_payments_order    ON order_payments(order_id);
CREATE INDEX IF NOT EXISTS ix_products_id       ON products(product_id);
CREATE INDEX IF NOT EXISTS ix_sellers_id        ON sellers(seller_id);
