-- 35 · Moving averages with window frames (run dataset/schema_and_data.sql first)

-- Q1. Revenue per order with a 3-order moving average
WITH order_revenue AS (
    SELECT o.order_id,
           o.order_date,
           SUM(oi.quantity * p.unit_price) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id  = o.order_id
    JOIN products p     ON p.product_id = oi.product_id
    WHERE o.status <> 'Cancelled'
    GROUP BY o.order_id, o.order_date
)
SELECT order_id,
       order_date,
       revenue,
       ROUND(AVG(revenue) OVER (ORDER BY order_date
                                ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS moving_avg_3
FROM order_revenue
ORDER BY order_date;

-- Q2. Monthly revenue with a 2-month moving average
WITH monthly AS (
    SELECT SUBSTR(CAST(o.order_date AS VARCHAR(10)), 1, 7) AS year_month,
           SUM(oi.quantity * p.unit_price) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id  = o.order_id
    JOIN products p     ON p.product_id = oi.product_id
    WHERE o.status <> 'Cancelled'
    GROUP BY SUBSTR(CAST(o.order_date AS VARCHAR(10)), 1, 7)
)
SELECT year_month,
       revenue,
       ROUND(AVG(revenue) OVER (ORDER BY year_month
                                ROWS BETWEEN 1 PRECEDING AND CURRENT ROW), 2) AS moving_avg_2m
FROM monthly
ORDER BY year_month;

-- Q3. Centered average: previous, current and next order
WITH order_revenue AS (
    SELECT o.order_id,
           o.order_date,
           SUM(oi.quantity * p.unit_price) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id  = o.order_id
    JOIN products p     ON p.product_id = oi.product_id
    WHERE o.status <> 'Cancelled'
    GROUP BY o.order_id, o.order_date
)
SELECT order_id,
       revenue,
       COUNT(*)     OVER w AS orders_in_window,
       ROUND(AVG(revenue) OVER w, 2) AS centered_avg
FROM order_revenue
WINDOW w AS (ORDER BY order_date ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING)
ORDER BY order_date;
