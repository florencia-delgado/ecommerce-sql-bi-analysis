-- E-commerce sales analysis (Online Retail II, cleaned into SQLite)
-- Schema: fact_sales(invoice, stock_code, customer_id, invoice_date, quantity, price, revenue, country)
--         dim_product(stock_code, description)
--         dim_customer(customer_id, country)

-- Q1: Monthly revenue trend with month-over-month growth (window function LAG)
WITH monthly AS (
    SELECT strftime('%Y-%m', invoice_date) AS month,
           COUNT(DISTINCT invoice)          AS orders,
           ROUND(SUM(revenue), 2)           AS revenue
    FROM fact_sales
    GROUP BY month
)
SELECT month, orders, revenue,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month), 1) AS mom_growth_pct
FROM monthly
ORDER BY month;

-- Q2: Top 10 products by revenue (join fact to product dimension)
SELECT p.description,
       SUM(f.quantity)            AS units_sold,
       ROUND(SUM(f.revenue), 2)   AS revenue
FROM fact_sales f
JOIN dim_product p ON p.stock_code = f.stock_code
GROUP BY p.description
ORDER BY revenue DESC
LIMIT 10;

-- Q3: Top 10 customers by revenue
SELECT customer_id,
       COUNT(DISTINCT invoice)  AS orders,
       ROUND(SUM(revenue), 2)   AS revenue
FROM fact_sales
GROUP BY customer_id
ORDER BY revenue DESC
LIMIT 10;

-- Q4: Repeat-customer rate (CTE: orders per customer)
WITH per_customer AS (
    SELECT customer_id, COUNT(DISTINCT invoice) AS orders
    FROM fact_sales
    GROUP BY customer_id
)
SELECT COUNT(*)                                            AS customers,
       SUM(CASE WHEN orders > 1 THEN 1 ELSE 0 END)         AS repeat_customers,
       ROUND(100.0 * SUM(CASE WHEN orders > 1 THEN 1 ELSE 0 END)
             / COUNT(*), 1)                                AS repeat_rate_pct
FROM per_customer;

-- Q5: Revenue share by country (window SUM over total)
SELECT country,
       COUNT(DISTINCT invoice) AS orders,
       ROUND(SUM(revenue), 2)  AS revenue,
       ROUND(100.0 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 1) AS revenue_share_pct
FROM fact_sales
GROUP BY country
ORDER BY revenue DESC
LIMIT 10;

-- Q6: RFM-style segmentation (recency / frequency / monetary, NTILE scoring)
WITH rfm AS (
    SELECT customer_id,
           CAST(julianday((SELECT MAX(invoice_date) FROM fact_sales))
                - julianday(MAX(invoice_date)) AS INTEGER) AS recency_days,
           COUNT(DISTINCT invoice) AS frequency,
           ROUND(SUM(revenue), 2)  AS monetary
    FROM fact_sales
    GROUP BY customer_id
),
scored AS (
    SELECT *,
           NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,
           NTILE(5) OVER (ORDER BY frequency)         AS f_score,
           NTILE(5) OVER (ORDER BY monetary)          AS m_score
    FROM rfm
)
SELECT CASE
           WHEN r_score >= 4 AND f_score >= 4 THEN 'Champions'
           WHEN r_score >= 3 AND f_score >= 3 THEN 'Loyal'
           WHEN r_score >= 4 AND f_score <= 2 THEN 'Recent / promising'
           WHEN r_score <= 2 AND f_score >= 3 THEN 'At risk'
           ELSE 'Needs attention'
       END AS segment,
       COUNT(*)                 AS customers,
       ROUND(SUM(monetary), 2)  AS revenue,
       ROUND(AVG(monetary), 2)  AS avg_customer_revenue
FROM scored
GROUP BY segment
ORDER BY revenue DESC;

-- Q7: Cohort size and revenue by first-purchase month (CTE + join)
WITH first_purchase AS (
    SELECT customer_id,
           strftime('%Y-%m', MIN(invoice_date)) AS cohort_month
    FROM fact_sales
    GROUP BY customer_id
)
SELECT fp.cohort_month,
       COUNT(DISTINCT fp.customer_id) AS new_customers,
       ROUND(SUM(f.revenue), 2)       AS lifetime_revenue
FROM first_purchase fp
JOIN fact_sales f ON f.customer_id = fp.customer_id
GROUP BY fp.cohort_month
ORDER BY fp.cohort_month;
