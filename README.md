# Olist E-Commerce Analysis with SQL

**Why do customers of a Brazilian marketplace leave bad reviews, and why don't they come back?**
An end-to-end SQL project on ~100,000 real orders (2016–2018) from Olist, using CTEs, window functions, cohort analysis and RFM segmentation.

*Author: Mohamed Bennaji · Channel: [Analyst to AI](https://www.youtube.com/@AnalysttoAI)*

### ▶ Watch the 9-minute video walkthrough

[![Real SQL Project: Why Customers Leave Bad Reviews (100K Orders)](https://img.youtube.com/vi/VuQy1TKcB2w/hqdefault.jpg)](https://youtu.be/VuQy1TKcB2w)

---

## Key findings

| # | Finding | Number |
|---|---|---|
| 1 | Late deliveries destroy ratings | **2.57 / 5** when late vs **4.29 / 5** on time; **54%** of late orders get a 1–2 star review (vs 9.2%) |
| 2 | Customers almost never come back | Only **3.0%** of customers placed a second order; under **4%** return within 6 months in every cohort |
| 3 | Revenue is exposed | **37.3%** of revenue comes from high-value customers whose last order is, on average, 413 days old ("at risk") |
| 4 | The North-East waits the longest | Pará averages **23.8 days** to delivery; Maranhão has **19.7%** late orders |
| 5 | Growth stalled in 2018 | Revenue grew strongly through 2017 (Black Friday: **+53.6%** month over month), then plateaued around R$1.0–1.1M per month |
| 6 | Some top sellers disappoint | 3 of the 10 biggest sellers by revenue average **below 4.0** stars |

**Recommendation:** the cheapest growth lever is logistics, not acquisition. Fixing late deliveries in the North-East protects ratings, and a win-back campaign aimed at the "at risk" high-value segment targets more than a third of revenue.

---

## Dataset

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle), 8 tables used:

| Table | Rows | What it holds |
|---|---:|---|
| orders | 99,441 | status and timestamps (purchase, delivery, estimated delivery) |
| order_items | 112,650 | product, seller, price, freight per item |
| order_payments | 103,886 | payment type, installments, value |
| order_reviews | 99,224 | review score 1–5 and comments |
| customers | 99,441 | customer location; `customer_unique_id` identifies the person |
| products | 32,951 | category and dimensions |
| sellers | 3,095 | seller location |
| category_translation | 71 | Portuguese to English category names |

```
customers ──< orders ──< order_items >── products
                │  │            │
                │  └──< order_payments      sellers
                └──< order_reviews
```

### Data quality notes (and how they were handled)

- **`customer_id` is per order, not per person.** 99,441 customer_ids map to 96,096 real customers. Every retention query uses `customer_unique_id`, otherwise every customer looks new.
- **551 orders have more than one review.** Scores are averaged per order before joining, so those orders are not double-counted.
- **Only "delivered" orders (96,478) count as revenue.** Canceled, unavailable and in-transit orders are excluded.
- **2016 and Sept–Oct 2018 are incomplete months**, so the trend analysis covers Jan 2017 – Aug 2018.
- 610 products have no category: they appear as `unknown`.

---

## Analysis

Each question is one file in [`sql/`](sql). Results are saved in [`results/`](results).

### 1. Monthly revenue and growth — `01_monthly_revenue.sql`
CTE + `LAG()` window function for month-over-month growth.
![Monthly revenue](charts/01_monthly_revenue.png)

### 2. Top categories — `02_top_categories.sql`
`SUM() OVER ()` gives each category's share of total revenue; `RANK()` orders them.
![Top categories](charts/02_top_categories.png)

### 3. Late deliveries vs review scores — `03_late_delivery_reviews.sql`
The core finding. Reviews are de-duplicated per order, then compared for late vs on-time orders.
```sql
WITH review AS (
  SELECT order_id, AVG(review_score) AS score
  FROM order_reviews GROUP BY order_id
),
deliv AS (
  SELECT order_id,
         CASE WHEN order_delivered_customer_date > order_estimated_delivery_date
              THEN 'late' ELSE 'on time' END AS delivery
  FROM orders
  WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
)
SELECT d.delivery, COUNT(*) AS orders, ROUND(AVG(r.score), 2) AS avg_score,
       ROUND(100.0 * AVG(CASE WHEN r.score <= 2 THEN 1 ELSE 0 END), 1) AS pct_bad_reviews
FROM deliv d JOIN review r ON r.order_id = d.order_id
GROUP BY d.delivery;
```
![Late deliveries](charts/03_late_delivery_reviews.png)

### 4. Delivery time by state — `04_delivery_by_state.sql`
`julianday()` date arithmetic, with `HAVING` to keep states with 500+ orders.
![Delivery by state](charts/04_delivery_by_state.png)

### 5. Repeat customers — `05_repeat_customers.sql`
93,358 customers with a delivered order; 2,801 (3.0%) ordered more than once.

### 6. Cohort retention — `06_cohort_retention.sql`
Each customer's first purchase month defines a cohort; flags show who returned within 90 and 180 days.
![Cohort retention](charts/06_cohort_retention.png)

### 7. RFM segmentation — `07_rfm_segments.sql`
`NTILE(4)` scores recency and spend; customers are grouped into 5 business segments.
![RFM segments](charts/07_rfm_segments.png)

### 8. Top sellers and their ratings — `08_top_sellers.sql`
`DENSE_RANK()` by revenue, joined to each seller's average review score.

### 9. Payment behaviour — `09_payments.sql`
Credit card is used on 76.9% of orders, with 3.5 installments on average; boleto (bank slip) on 19.9%.

---

## SQL techniques used

CTEs · multi-table JOINs · `LEFT JOIN` + `COALESCE` · `CASE WHEN` · aggregation with `HAVING` · window functions (`LAG`, `RANK`, `DENSE_RANK`, `NTILE`, `SUM() OVER ()`) · date arithmetic · de-duplication before joins · indexing for performance

## How to run

1. Download the dataset from Kaggle and unzip the CSVs into a `data/` folder.
2. `pip install -r requirements.txt`
3. `python load_data.py data` creates `olist.db` (SQLite) with indexes.
4. `python run_all.py` runs every query and writes `results/*.csv`.
5. `python make_charts.py` rebuilds the charts.

The queries are written in SQLite. They port to PostgreSQL by replacing `strftime` / `julianday` with `DATE_TRUNC` / date subtraction.
