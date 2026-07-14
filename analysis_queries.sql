-- ============================================================
-- Olist E-Commerce Analysis Queries
-- Companion file to README.md findings
-- ============================================================

-- ------------------------------------------------------------
-- 1. Orders with no associated review (LEFT JOIN)
-- ------------------------------------------------------------
SELECT COUNT(*) AS orders_without_reviews
FROM orders o
LEFT JOIN order_reviews r ON o.order_id = r.order_id
WHERE r.review_id IS NULL;

-- ------------------------------------------------------------
-- 2. Total revenue and items sold by product category
-- ------------------------------------------------------------
SELECT 
    t.product_category_name_english,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    COUNT(*) AS items_sold
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN product_category_name_translation t ON p.product_category_name = t.product_category_name
GROUP BY t.product_category_name_english
ORDER BY total_revenue DESC
LIMIT 10;

-- ------------------------------------------------------------
-- 3. Late delivery rate by product category
-- ------------------------------------------------------------
SELECT 
    t.product_category_name_english,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END) AS late_orders,
    ROUND(
        SUM(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END) 
        / COUNT(*) * 100, 2
    ) AS late_delivery_pct
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
JOIN product_category_name_translation t ON p.product_category_name = t.product_category_name
WHERE o.order_delivered_customer_date IS NOT NULL
GROUP BY t.product_category_name_english
HAVING total_orders > 100
ORDER BY late_delivery_pct DESC
LIMIT 10;

-- ------------------------------------------------------------
-- 4. Repeat customer rate (subquery + aggregation)
-- ------------------------------------------------------------
SELECT 
    COUNT(*) AS total_customers,
    SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END) AS repeat_customers,
    ROUND(
        SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END) 
        / COUNT(*) * 100, 2
    ) AS repeat_customer_pct
FROM (
    SELECT customer_unique_id, COUNT(order_id) AS order_count
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY customer_unique_id
) AS customer_orders;

-- ------------------------------------------------------------
-- 5. Payment method breakdown
-- ------------------------------------------------------------
SELECT 
    payment_type,
    COUNT(*) AS total_transactions,
    ROUND(SUM(payment_value), 2) AS total_value,
    ROUND(AVG(payment_installments), 1) AS avg_installments,
    ROUND(COUNT(*) / (SELECT COUNT(*) FROM order_payments) * 100, 2) AS pct_of_transactions
FROM order_payments
GROUP BY payment_type
ORDER BY total_transactions DESC;

-- ------------------------------------------------------------
-- 6. Average review score by state (lowest first)
-- ------------------------------------------------------------
SELECT 
    c.customer_state,
    COUNT(*) AS total_reviews,
    ROUND(AVG(r.review_score), 2) AS avg_review_score
FROM order_reviews r
JOIN orders o ON r.order_id = o.order_id
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_state
HAVING total_reviews > 100
ORDER BY avg_review_score ASC
LIMIT 10;
