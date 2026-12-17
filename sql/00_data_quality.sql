-- 00. Data quality checks
-- Orders per status, period covered, duplicates, and why customer_unique_id matters
SELECT order_status, COUNT(*) AS orders
FROM orders
GROUP BY order_status
ORDER BY orders DESC;
