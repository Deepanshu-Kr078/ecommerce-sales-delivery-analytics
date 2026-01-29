-- Calculates the total number of orders placed on the platform.
SELECT 
    COUNT(*) AS total_orders
FROM orders;

-- Shows the number of orders across different order statuses to analyze fulfillment performance.
SELECT 
    order_status,
    COUNT(*) AS order_count
FROM orders
GROUP BY order_status;

-- Computes total revenue generated from all items.
SELECT 
    ROUND(SUM(price)::NUMERIC, 2) AS total_revenue
FROM order_items;

ALTER TABLE orders
ALTER COLUMN order_purchase_timestamp
TYPE TIMESTAMP
USING order_purchase_timestamp::TIMESTAMP;


-- Analyzes month-wise revenue from delivered orders to identify sales trends and seasonality.
SELECT 
    TO_CHAR(
        DATE_TRUNC('month', o.order_purchase_timestamp),
        'YYYY-MM'
    ) AS month,
    ROUND(SUM(oi.price)::NUMERIC, 2) AS monthly_revenue
FROM orders o
JOIN order_items oi 
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY 1;

-- Calculates the average revenue generated per order.
SELECT 
    ROUND(
        (SUM(price) / COUNT(DISTINCT order_id))::NUMERIC,
        2
    ) AS avg_order_value
FROM order_items;

-- Identifies the top 10 product categories contributing the highest revenue.
SELECT 
    p.product_category_name,
    ROUND(SUM(oi.price)::NUMERIC, 2) AS revenue
FROM order_items oi
JOIN products p 
    ON oi.product_id = p.product_id
GROUP BY p.product_category_name
ORDER BY revenue DESC
LIMIT 10;

-- Ranks customers based on total revenue generated from delivered orders.
SELECT 
    c.customer_unique_id,
    ROUND(SUM(oi.price)::NUMERIC, 2) AS customer_revenue
FROM customers c
JOIN orders o 
    ON c.customer_id = o.customer_id
JOIN order_items oi 
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id
ORDER BY customer_revenue DESC
LIMIT 10;


-- Counts the number of orders delivered later than the expected delivery date.
SELECT 
    COUNT(*) AS delayed_orders
FROM orders
WHERE is_delayed = TRUE;


-- Calculates each product category’s percentage contribution to total revenue.
SELECT
    COALESCE(p.product_category_name, 'Unknown') AS product_category_name,
    ROUND(SUM(oi.price)::NUMERIC, 2) AS revenue,
    ROUND(
        (SUM(oi.price)::NUMERIC * 100)
        / SUM(SUM(oi.price)::NUMERIC) OVER (),
        2
    ) AS revenue_percentage
FROM order_items oi
JOIN products p 
    ON oi.product_id = p.product_id
GROUP BY p.product_category_name
ORDER BY revenue DESC;
