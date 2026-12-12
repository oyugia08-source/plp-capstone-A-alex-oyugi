
-- QUERY 1: Total revenue and orders by customer state
SELECT c.customer_state,
       COUNT(DISTINCT o.order_id) AS total_orders,
       ROUND(SUM(oi.price),2) AS revenue
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY revenue DESC;

-- QUERY 2: Revenue by product category
SELECT p.product_category_name,
       ROUND(SUM(oi.price),2) AS revenue
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.order_status = 'delivered'
GROUP BY p.product_category_name
ORDER BY revenue DESC;

-- QUERY 3: Customers with more than one delivered order
SELECT c.customer_unique_id,
       COUNT(DISTINCT o.order_id) AS order_count
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id
HAVING COUNT(DISTINCT o.order_id) > 1;

-- QUERY 4: Monthly revenue
SELECT STRFTIME('%Y-%m', o.order_purchase_timestamp) AS month,
       ROUND(SUM(oi.price),2) AS revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY month
ORDER BY month;

-- QUERY 5: Rank product categories by revenue using a window function
WITH category_sales AS (
    SELECT p.product_category_name AS category,
           SUM(oi.price) AS revenue
    FROM order_items oi
    JOIN orders o ON oi.order_id = o.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.order_status = 'delivered'
    GROUP BY p.product_category_name
)
SELECT category, ROUND(revenue,2) AS revenue,
       RANK() OVER (ORDER BY revenue DESC) AS revenue_rank
FROM category_sales;

-- QUERY 6: Delivery performance and customer reviews
SELECT
    CASE WHEN o.order_delivered_customer_date <=
                   o.order_estimated_delivery_date
         THEN 'On Time' ELSE 'Late' END AS delivery_status,
    ROUND(AVG(r.review_score),2) AS average_review
FROM orders o
JOIN reviews r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
GROUP BY delivery_status;
