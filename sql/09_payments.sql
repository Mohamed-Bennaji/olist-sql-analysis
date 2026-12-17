-- 09. How do customers pay? Share of orders and average installments by payment type
SELECT payment_type,
       COUNT(DISTINCT order_id) AS orders,
       ROUND(100.0 * COUNT(DISTINCT order_id) / (SELECT COUNT(DISTINCT order_id) FROM order_payments), 1) AS pct_orders,
       ROUND(AVG(payment_installments), 1) AS avg_installments,
       ROUND(AVG(payment_value), 0) AS avg_value
FROM order_payments
WHERE payment_type <> 'not_defined'
GROUP BY payment_type
ORDER BY orders DESC;
