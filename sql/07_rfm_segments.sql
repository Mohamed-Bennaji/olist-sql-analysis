-- 07. RFM segmentation with NTILE (reference date = last order in the data)
WITH base AS (
  SELECT c.customer_unique_id AS cid,
         MAX(o.order_purchase_timestamp) AS last_ts,
         COUNT(DISTINCT o.order_id)      AS frequency,
         SUM(p.payment_value)            AS monetary
  FROM orders o
  JOIN customers c      ON c.customer_id = o.customer_id
  JOIN order_payments p ON p.order_id = o.order_id
  WHERE o.order_status = 'delivered'
  GROUP BY cid
),
scored AS (
  SELECT cid, frequency, monetary,
         julianday((SELECT MAX(order_purchase_timestamp) FROM orders)) - julianday(last_ts) AS recency_days,
         NTILE(4) OVER (ORDER BY last_ts)   AS r,      -- 4 = most recent
         NTILE(4) OVER (ORDER BY monetary)  AS m       -- 4 = biggest spenders
  FROM base
)
SELECT CASE
         WHEN frequency > 1 AND m >= 3  THEN '1 Loyal big spenders'
         WHEN r = 4 AND m = 4           THEN '2 New big spenders'
         WHEN r <= 2 AND m >= 3         THEN '3 At risk (high value)'
         WHEN r >= 3                    THEN '4 Recent, low value'
         ELSE                                '5 Lost, low value'
       END AS segment,
       COUNT(*) AS customers,
       ROUND(AVG(recency_days), 0) AS avg_recency_days,
       ROUND(AVG(monetary), 0) AS avg_spend,
       ROUND(100.0 * SUM(monetary) / SUM(SUM(monetary)) OVER (), 1) AS revenue_share_pct
FROM scored
GROUP BY segment
ORDER BY segment;
