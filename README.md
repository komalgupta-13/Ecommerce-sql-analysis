# E-Commerce Sales & Customer Analytics (PostgreSQL)
## Project Overview
This project simulates a relational database for an e-commerce platform using PostgreSQL. It models 200
customers, 40 products across 5 categories, 1,000 orders, ~2,500 order line items, and 1,000 payment
transactions to answer 19 real-world business questions around revenue growth, product affinity,
customer retention, and segmentation.
## Metric Definitions & Reproducibility Notes
- Completed-Order Revenue: Calculated as SUM(quantity * unit_price) across orders with status =
'Completed' (gross revenue from completed orders before taxes, shipping, or discounts).
- Historical Customer Lifetime Spend: In Q12, customer lifetime spend represents historical cumulative
spending based on completed orders rather than a predictive CLV model.
- Reproducible Analysis Window: Churn detection in Q18 uses a fixed reference date (DATE '2026-12-31')
via an analysis_params CTE so results remain deterministic whenever the project is executed.
## Repository Structure
ecommerce-sql-analysis/
├── README.md # Project documentation, metric definitions, and setup guide
├── schema.sql # DDL script with PK/FK/CHECK constraints and B-Tree indexes
├── insert_data.sql # Set-based synthetic data generator (1,000 orders)
├── analysis_queries.sql # 19 analytical queries + reporting View + EXPLAIN ANALYZE
├── business_questions.md # Detailed breakdown of business problems and SQL logic
├── insights.md # Executive summary of key data findings & recommendations
├── er_diagram.png # Entity-Relationship Diagram
└── screenshots/ # Query result & EXPLAIN ANALYZE screenshots from pgAdmin
 └── explain_analyze.png # Captured execution plan output for vw_customer_sales_summary
## Database Schema & Optimization
- 5 Normalized Tables: Customers, Products, Orders, Order_Items, and Payments.
- Data Integrity: Enforced via PRIMARY KEY, FOREIGN KEY (with ON DELETE CASCADE), UNIQUE, NOT NULL, and
domain CHECK constraints.
- Performance Tuning: B-Tree indexes created on foreign keys and filter columns (orders.customer_id,
orders.order_date, orders.status, order_items.order_id, order_items.product_id, payments.order_id).
Execution plans are inspected via EXPLAIN ANALYZE (see screenshots/explain_analyze.png).
- Reusable Reporting Layer: Created vw_customer_sales_summary view for BI integration