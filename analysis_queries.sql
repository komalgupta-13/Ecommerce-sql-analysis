-- ============================================================================
-- PROJECT: E-Commerce Sales & Customer Analytics (PostgreSQL)
-- FILE 3: analysis_queries.sql (19 Business Queries + View + EXPLAIN ANALYZE)
-- ============================================================================

-- Q1. Monthly Sales Trend & Month-over-Month (MoM) Growth
WITH MonthlySales AS (
 SELECT TO_CHAR(o.order_date, 'YYYY-MM') AS sales_month,
 SUM(oi.quantity * oi.unit_price) AS monthly_revenue
 FROM Orders o JOIN Order_Items oi ON o.order_id = oi.order_id
 WHERE o.status = 'Completed' GROUP BY sales_month
)
SELECT sales_month, monthly_revenue,
 LAG(monthly_revenue) OVER (ORDER BY sales_month) AS previous_month_revenue,
 ROUND(((monthly_revenue - LAG(monthly_revenue) OVER (ORDER BY sales_month)) /
 NULLIF(LAG(monthly_revenue) OVER (ORDER BY sales_month), 0)) * 100, 2) AS mom_growth_pct
FROM MonthlySales ORDER BY sales_month;


-- Q2. Running Cumulative Revenue Over Time
WITH MonthlyRevenue AS (
 SELECT TO_CHAR(o.order_date, 'YYYY-MM') AS sales_month,
 SUM(oi.quantity * oi.unit_price) AS monthly_revenue
 FROM Orders o JOIN Order_Items oi ON o.order_id = oi.order_id
 WHERE o.status = 'Completed' GROUP BY sales_month
)
SELECT sales_month, monthly_revenue,
 SUM(monthly_revenue) OVER (ORDER BY sales_month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
AS cumulative_revenue
FROM MonthlyRevenue ORDER BY sales_month;

-- Q3. Average Order Value (AOV) & Order Size Summary
WITH OrderTotals AS (
 SELECT o.order_id, SUM(oi.quantity * oi.unit_price) AS order_total
 FROM Orders o JOIN Order_Items oi ON o.order_id = oi.order_id
 WHERE o.status = 'Completed' GROUP BY o.order_id
)
SELECT COUNT(order_id) AS total_completed_orders,
 ROUND(AVG(order_total), 2) AS average_order_value,
 MIN(order_total) AS smallest_order, MAX(order_total) AS largest_order
FROM OrderTotals;

-- Q4. Order Cancellation Rate
SELECT COUNT(*) AS total_orders,
 SUM(CASE WHEN status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_orders,
 SUM(CASE WHEN status = 'Completed' THEN 1 ELSE 0 END) AS completed_orders,
 SUM(CASE WHEN status = 'Pending' THEN 1 ELSE 0 END) AS pending_orders,
 ROUND(SUM(CASE WHEN status = 'Cancelled' THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(*), 0), 2) AS
cancellation_rate_pct
FROM Orders;

-- Q5. Revenue Breakdown by Payment Method
SELECT o.payment_method, COUNT(DISTINCT o.order_id) AS total_orders,
 SUM(oi.quantity * oi.unit_price) AS total_revenue,
 ROUND(AVG(oi.quantity * oi.unit_price), 2) AS avg_item_value
FROM Orders o JOIN Order_Items oi ON o.order_id = oi.order_id
WHERE o.status = 'Completed' GROUP BY o.payment_method ORDER BY total_revenue DESC;

-- Q6. Top Revenue-Generating Cities
SELECT c.city, COUNT(DISTINCT c.customer_id) AS active_customers,
 COUNT(DISTINCT o.order_id) AS total_orders,
 SUM(oi.quantity * oi.unit_price) AS city_revenue
FROM Customers c JOIN Orders o ON c.customer_id = o.customer_id
JOIN Order_Items oi ON o.order_id = oi.order_id
WHERE o.status = 'Completed' GROUP BY c.city ORDER BY city_revenue DESC;

-- Q7. Top 10 Revenue-Generating Products
SELECT p.product_id, p.product_name, p.category,
 SUM(oi.quantity) AS total_units_sold,
 SUM(oi.quantity * oi.unit_price) AS total_revenue,
 RANK() OVER (ORDER BY SUM(oi.quantity * oi.unit_price) DESC) AS revenue_rank
FROM Products p JOIN Order_Items oi ON p.product_id = oi.product_id
JOIN Orders o ON oi.order_id = o.order_id
WHERE o.status = 'Completed' GROUP BY p.product_id, p.product_name, p.category
ORDER BY total_revenue DESC LIMIT 10;

-- Q8. Category Performance & Revenue Share (%)
SELECT p.category, COUNT(DISTINCT o.order_id) AS total_orders,
 SUM(oi.quantity) AS total_units_sold,
 SUM(oi.quantity * oi.unit_price) AS category_revenue,
 ROUND(SUM(oi.quantity * oi.unit_price) * 100.0 / NULLIF((
 SELECT SUM(oi2.quantity * oi2.unit_price) FROM Order_Items oi2
 JOIN Orders o2 ON oi2.order_id = o2.order_id WHERE o2.status = 'Completed'
 ), 0), 2) AS revenue_share_pct
FROM Products p JOIN Order_Items oi ON p.product_id = oi.product_id
JOIN Orders o ON oi.order_id = o.order_id
WHERE o.status = 'Completed' GROUP BY p.category ORDER BY category_revenue DESC;

-- Q9. Product Ranking Within Each Category
SELECT p.category, p.product_name, SUM(oi.quantity * oi.unit_price) AS product_revenue,
 RANK() OVER (PARTITION BY p.category ORDER BY SUM(oi.quantity * oi.unit_price) DESC) AS
category_rank
FROM Products p JOIN Order_Items oi ON p.product_id = oi.product_id
JOIN Orders o ON oi.order_id = o.order_id
WHERE o.status = 'Completed' GROUP BY p.category, p.product_name
ORDER BY p.category, category_rank;

-- Q10. Frequently Purchased Together (Market Basket Analysis)
SELECT p1.product_name AS product_a, p2.product_name AS product_b, COUNT(*) AS times_bought_together
FROM Order_Items oi1
JOIN Order_Items oi2 ON oi1.order_id = oi2.order_id AND oi1.product_id < oi2.product_id
JOIN Products p1 ON oi1.product_id = p1.product_id
JOIN Products p2 ON oi2.product_id = p2.product_id
JOIN Orders o ON oi1.order_id = o.order_id
WHERE o.status = 'Completed' GROUP BY p1.product_name, p2.product_name
ORDER BY times_bought_together DESC LIMIT 10;

-- Q11. Top 5 Customers by Total Spending
SELECT c.customer_id, c.name, c.city, SUM(oi.quantity * oi.unit_price) AS total_spent
FROM Customers c JOIN Orders o ON c.customer_id = o.customer_id
JOIN Order_Items oi ON o.order_id = oi.order_id
WHERE o.status = 'Completed' GROUP BY c.customer_id, c.name, c.city
ORDER BY total_spent DESC LIMIT 5;

-- Q12. Historical Customer Lifetime Spend & Order Metrics
SELECT c.customer_id, c.name, c.city, COUNT(DISTINCT o.order_id) AS total_orders,
 SUM(oi.quantity * oi.unit_price) AS historical_lifetime_spend,
 ROUND(SUM(oi.quantity * oi.unit_price) / COUNT(DISTINCT o.order_id), 2) AS avg_order_value
FROM Customers c JOIN Orders o ON c.customer_id = o.customer_id
JOIN Order_Items oi ON o.order_id = oi.order_id
WHERE o.status = 'Completed' GROUP BY c.customer_id, c.name, c.city
ORDER BY historical_lifetime_spend DESC LIMIT 15;

-- Q13. Repeat Customer Rate (%)
WITH CustomerOrderCounts AS (
 SELECT customer_id, COUNT(order_id) AS completed_orders
 FROM Orders WHERE status = 'Completed' GROUP BY customer_id
)
SELECT COUNT(*) AS total_buying_customers,
 SUM(CASE WHEN completed_orders > 1 THEN 1 ELSE 0 END) AS repeat_customers,
 ROUND(SUM(CASE WHEN completed_orders > 1 THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(*), 0), 2) AS
repeat_customer_rate_pct
FROM CustomerOrderCounts;

-- Q14. Monthly Active Customers (MAC)
SELECT TO_CHAR(order_date, 'YYYY-MM') AS sales_month,
 COUNT(DISTINCT customer_id) AS monthly_active_customers,
 COUNT(order_id) AS total_completed_orders
FROM Orders WHERE status = 'Completed' GROUP BY sales_month ORDER BY sales_month;

-- Q15. Top Customer per Product Category
WITH CategoryCustomerSpend AS (
 SELECT p.category, c.customer_id, c.name, SUM(oi.quantity * oi.unit_price) AS category_spend,
 RANK() OVER (PARTITION BY p.category ORDER BY SUM(oi.quantity * oi.unit_price) DESC) AS rnk
 FROM Customers c JOIN Orders o ON c.customer_id = o.customer_id JOIN Order_Items oi ON o.order_id = oi.order_id
 JOIN Products p ON oi.product_id = p.product_id
 WHERE o.status = 'Completed' GROUP BY p.category, c.customer_id, c.name
)
SELECT category, customer_id, name, category_spend FROM CategoryCustomerSpend WHERE rnk = 1 ORDER BY
category_spend DESC;

-- Q16. Customer Purchase Frequency (Average Days Between Orders)
WITH OrderDates AS (
 SELECT customer_id, order_date,
 LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date) AS previous_order_date
 FROM Orders WHERE status = 'Completed'
)
SELECT c.customer_id, c.name, COUNT(od.order_date) AS total_orders,
 ROUND(AVG(od.order_date - od.previous_order_date), 1) AS avg_days_between_orders
FROM Customers c JOIN OrderDates od ON c.customer_id = od.customer_id
WHERE od.previous_order_date IS NOT NULL GROUP BY c.customer_id, c.name
HAVING COUNT(od.order_date) >= 2 ORDER BY avg_days_between_orders ASC LIMIT 15;

-- Q17. First Purchase vs. Latest Purchase Span
SELECT c.customer_id, c.name, MIN(o.order_date) AS first_purchase_date,
 MAX(o.order_date) AS latest_purchase_date,
 (MAX(o.order_date) - MIN(o.order_date)) AS customer_tenure_days,
 COUNT(o.order_id) AS completed_orders
FROM Customers c JOIN Orders o ON c.customer_id = o.customer_id
WHERE o.status = 'Completed' GROUP BY c.customer_id, c.name
ORDER BY customer_tenure_days DESC LIMIT 15;

-- Q18. Inactive & Churned Customers (Reproducible Fixed Analysis Date: 2026-12-31)
WITH analysis_params AS (
 SELECT DATE '2026-12-31' AS analysis_date
)
SELECT c.customer_id, c.name, c.email, c.city, MAX(o.order_date) AS last_order_date,
 COALESCE((ap.analysis_date - MAX(o.order_date))::TEXT, 'Never Ordered') AS days_since_last_order
FROM Customers c
CROSS JOIN analysis_params ap
LEFT JOIN Orders o ON c.customer_id = o.customer_id AND o.status = 'Completed'
GROUP BY c.customer_id, c.name, c.email, c.city, ap.analysis_date
HAVING MAX(o.order_date) IS NULL OR MAX(o.order_date) < ap.analysis_date - INTERVAL '60 days'
ORDER BY last_order_date ASC NULLS FIRST;

-- Q19. Customer Segmentation Using CASE
WITH CustomerSummary AS (
 SELECT c.customer_id, c.name,
 COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS total_spent,
 COUNT(DISTINCT o.order_id) AS order_count
 FROM Customers c LEFT JOIN Orders o ON c.customer_id = o.customer_id AND o.status = 'Completed'
 LEFT JOIN Order_Items oi ON o.order_id = oi.order_id
 GROUP BY c.customer_id, c.name
)
SELECT CASE
 WHEN total_spent >= 100000 THEN 'VIP (₹100k+)'
 WHEN total_spent >= 50000 THEN 'Regular (₹50k–₹99.9k)'
 WHEN total_spent > 0 THEN 'Low Spend (<₹50k)'
 ELSE 'Inactive (₹0)'
 END AS customer_segment,
 COUNT(*) AS customer_count, SUM(total_spent) AS segment_revenue
FROM CustomerSummary GROUP BY customer_segment ORDER BY segment_revenue DESC;

-- SECTION D: POSTGRESQL VIEWS & QUERY OPTIMIZATION
CREATE OR REPLACE VIEW vw_customer_sales_summary AS
SELECT 
    c.customer_id, 
    c.name, 
    c.city,
    COUNT(DISTINCT o.order_id) AS completed_orders,
    COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS total_revenue,
    MAX(o.order_date) AS last_order_date
FROM Customers c 
LEFT JOIN Orders o ON c.customer_id = o.customer_id AND o.status = 'Completed'
LEFT JOIN Order_Items oi ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.name, c.city;

EXPLAIN ANALYZE
SELECT * FROM vw_customer_sales_summary 
WHERE city = 'Mumbai' 
ORDER BY total_revenue DESC;
