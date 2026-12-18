# Business Questions & SQL Methodology (19 Queries)
SECTION A: REVENUE & ORDER ANALYTICS
1. Monthly Sales Trend & MoM Growth: CTE + TO_CHAR() + LAG() window function to track month-over-month
completed-order revenue percentage change.
2. Running Cumulative Revenue: Window frame SUM() OVER (ORDER BY sales_month ROWS BETWEEN UNBOUNDED
PRECEDING AND CURRENT ROW) to track YTD revenue buildup.
3. Average Order Value (AOV): CTE aggregating line items per order first so AVG() computes true basket
value alongside MIN() and MAX().
4. Order Cancellation Rate: Conditional aggregation using CASE WHEN to calculate completed, cancelled,
and pending rates in one scan.
5. Revenue by Payment Method: Compares order volume and completed-order revenue across UPI, Credit Card,
Debit Card, Net Banking, and COD.
6. Top Revenue-Generating Cities: Joins Customers, Orders, and Order_Items to rank geographic demand
across 8 Indian cities.
SECTION B: PRODUCT & CATEGORY PERFORMANCE
7. Top 10 Revenue-Generating Products: Ranks flagship SKUs by completed-order revenue and units sold
using RANK() OVER().
8. Category Performance & Revenue Share: Uses a scalar subquery denominator to compute each category's
percentage share of completed-order revenue.
9. Product Ranking Within Each Category: Uses RANK() OVER (PARTITION BY category ORDER BY revenue DESC)
to identify category leaders.
10. Frequently Purchased Together (Market Basket Analysis): Self-join on Order_Items with oi1.product_id
< oi2.product_id to uncover product affinities.
SECTION C: CUSTOMER ANALYTICS, RETENTION & SEGMENTATION
11. Top 5 Customers by Total Spending: Identifies top VIP spenders across completed orders.
12. Historical Customer Lifetime Spend: Combines completed order count, historical cumulative spend, and
per-customer AOV.
13. Repeat Customer Rate (%): CTE counting completed orders per user to measure multi-order retention
percentage.
14. Monthly Active Customers (MAC): Tracks unique purchasing customers per month via COUNT(DISTINCT
customer_id).
15. Top Customer per Product Category: Partitioned window ranking to find the #1 buyer in each product
category.
16. Customer Purchase Frequency: Uses LAG(order_date) OVER (PARTITION BY customer_id) to compute average
days between repeat orders.
17. First Purchase vs. Latest Purchase Span: Measures customer lifespan in days via MAX(order_date) -
MIN(order_date).
18. Inactive & Churned Customers: LEFT JOIN + HAVING + COALESCE() using a fixed analysis_date
('2026-12-31') to flag never-ordered users and buyers inactive for 60+ days.
19. Customer Segmentation Using CASE: Classifies customers into VIP (₹100k+), Regular (₹50k–₹99.9k), Low
Spend (<₹50k), and Inactive (₹0) tiers.