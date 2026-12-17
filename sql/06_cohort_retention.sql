-- 06. Monthly cohorts: % of customers who order again within 3 / 6 months of their first order
WITH cust_orders AS (
  SELECT c.customer_unique_id AS cid, o.order_purchase_timestamp AS ts
  FROM orders o JOIN customers c ON c.customer_id = o.customer_id
  WHERE o.order_status = 'delivered'
),
first AS (
  SELECT cid, MIN(ts) AS first_ts FROM cust_orders GROUP BY cid
),
flags AS (
  SELECT f.cid, strftime('%Y-%m', f.first_ts) AS cohort,
         MAX(co.ts > f.first_ts AND julianday(co.ts) - julianday(f.first_ts) <= 90)  AS back_3m,
         MAX(co.ts > f.first_ts AND julianday(co.ts) - julianday(f.first_ts) <= 180) AS back_6m
  FROM first f JOIN cust_orders co ON co.cid = f.cid
  GROUP BY f.cid
)
SELECT cohort, COUNT(*) AS new_customers,
       ROUND(100.0 * AVG(back_3m), 2) AS retained_3m_pct,
       ROUND(100.0 * AVG(back_6m), 2) AS retained_6m_pct
FROM flags
WHERE cohort BETWEEN '2017-01' AND '2018-02'
GROUP BY cohort
ORDER BY cohort;
