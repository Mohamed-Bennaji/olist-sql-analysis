-- 08. Top sellers by revenue and their customer ratings: who sells a lot but disappoints?
WITH seller_rev AS (
  SELECT oi.seller_id, SUM(oi.price) AS revenue, COUNT(DISTINCT oi.order_id) AS orders
  FROM order_items oi JOIN orders o ON o.order_id = oi.order_id AND o.order_status = 'delivered'
  GROUP BY oi.seller_id
),
seller_score AS (
  SELECT oi.seller_id, AVG(r.review_score) AS avg_score
  FROM (SELECT DISTINCT order_id, seller_id FROM order_items) oi
  JOIN (SELECT order_id, AVG(review_score) AS review_score FROM order_reviews GROUP BY order_id) r
    ON r.order_id = oi.order_id
  GROUP BY oi.seller_id
)
SELECT DENSE_RANK() OVER (ORDER BY s.revenue DESC) AS rnk,
       substr(s.seller_id, 1, 8) AS seller, sl.seller_state AS state,
       s.orders, ROUND(s.revenue, 0) AS revenue, ROUND(sc.avg_score, 2) AS avg_score,
       CASE WHEN sc.avg_score < 4.0 THEN 'watch' ELSE 'ok' END AS flag
FROM seller_rev s
JOIN seller_score sc ON sc.seller_id = s.seller_id
JOIN sellers sl      ON sl.seller_id = s.seller_id
ORDER BY s.revenue DESC
LIMIT 10;
