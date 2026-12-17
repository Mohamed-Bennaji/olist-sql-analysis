-- 05. How many customers come back? (customer_id is per order -> use customer_unique_id)
WITH per_customer AS (
  SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS n_orders
  FROM orders o
  JOIN customers c ON c.customer_id = o.customer_id
  WHERE o.order_status = 'delivered'
  GROUP BY c.customer_unique_id
)
SELECT COUNT(*) AS customers,
       SUM(n_orders > 1) AS repeat_customers,
       ROUND(100.0 * SUM(n_orders > 1) / COUNT(*), 2) AS repeat_rate_pct,
       MAX(n_orders) AS max_orders_one_customer
FROM per_customer;
