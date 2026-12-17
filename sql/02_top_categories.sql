-- 02. Top 10 product categories by revenue, with share of total
WITH cat AS (
  SELECT COALESCE(t.product_category_name_english, 'unknown') AS category,
         SUM(oi.price) AS revenue,
         COUNT(DISTINCT oi.order_id) AS orders
  FROM order_items oi
  JOIN orders o   ON o.order_id = oi.order_id AND o.order_status = 'delivered'
  JOIN products p ON p.product_id = oi.product_id
  LEFT JOIN category_translation t ON t.product_category_name = p.product_category_name
  GROUP BY category
)
SELECT category, orders, ROUND(revenue, 0) AS revenue,
       ROUND(100.0 * revenue / SUM(revenue) OVER (), 1) AS share_pct,
       RANK() OVER (ORDER BY revenue DESC) AS rnk
FROM cat
ORDER BY revenue DESC
LIMIT 10;
