-- 03. Do late deliveries hurt review scores?
WITH review AS (            -- some orders have several reviews: keep one score per order
  SELECT order_id, AVG(review_score) AS score
  FROM order_reviews
  GROUP BY order_id
),
deliv AS (
  SELECT o.order_id,
         CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
              THEN 'late' ELSE 'on time' END AS delivery
  FROM orders o
  WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
)
SELECT d.delivery,
       COUNT(*)                                        AS orders,
       ROUND(AVG(r.score), 2)                          AS avg_score,
       ROUND(100.0 * AVG(CASE WHEN r.score <= 2 THEN 1 ELSE 0 END), 1) AS pct_bad_reviews
FROM deliv d
JOIN review r ON r.order_id = d.order_id
GROUP BY d.delivery;
