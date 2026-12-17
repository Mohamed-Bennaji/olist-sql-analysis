-- 01. Monthly revenue and month-over-month growth (delivered orders, Jan 2017 - Aug 2018)
WITH monthly AS (
  SELECT strftime('%Y-%m', o.order_purchase_timestamp) AS month,
         COUNT(DISTINCT o.order_id)                     AS orders,
         ROUND(SUM(oi.price + oi.freight_value), 2)     AS revenue
  FROM orders o
  JOIN order_items oi ON oi.order_id = o.order_id
  WHERE o.order_status = 'delivered'
    AND o.order_purchase_timestamp BETWEEN '2017-01-01' AND '2018-08-31 23:59:59'
  GROUP BY month
)
SELECT month, orders, revenue,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month), 1) AS mom_growth_pct
FROM monthly
ORDER BY month;
