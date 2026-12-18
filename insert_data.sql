-- ============================================================================
-- PROJECT: E-Commerce Sales & Customer Analytics (PostgreSQL)
-- FILE 2: insert_data.sql
-- PURPOSE: Populates realistic synthetic data across all 5 tables
-- ============================================================================
-- 1. Seed 200 Customers across 8 Indian Cities
INSERT INTO Customers (customer_id, name, email, city, registration_date)
SELECT
 gs AS customer_id,
 (ARRAY['Aarav','Vivaan','Aditya','Vihaan','Arjun','Sai','Reyansh','Ayaan','Krishna','Ishaan',
 'Ananya','Diya','Saanvi','Aadhya','Kiara','Myra','Pari','Avni','Riya','Navya'])[1 + (gs %
20)] || ' ' ||
 (ARRAY['Sharma','Verma','Patel','Nair','Singh','Reddy','Kulkarni','Iyer','Gupta','Mehta',
 'Joshi','Deshmukh','Chatterjee','Bose','Rao','Menon','Malhotra','Kapoor','Das','Jain'])[1 +
((gs * 7) % 20)] AS name,
 'customer' || gs || '@example.com' AS email,
 (ARRAY['Mumbai','Bangalore','Delhi','Hyderabad','Pune','Chennai','Kolkata','Ahmedabad'])[1 + (gs %
8)] AS city,
 DATE '2025-01-01' + ((gs * 3) % 365) AS registration_date
FROM generate_series(1, 200) AS gs;

-- 2. Seed 40 Products across 5 Categories
INSERT INTO Products (product_id, product_name, category, price, stock)
SELECT
 100 + gs AS product_id,
 CASE
 WHEN gs <= 10 THEN (ARRAY['Wireless Headphones','Mechanical Keyboard','4K Monitor','Gaming
Mouse','Webcam HD','Bluetooth Speaker','Smartwatch','Power Bank 20000mAh','SSD 1TB','Router WiFi 6'])
[gs]
 WHEN gs <= 20 THEN (ARRAY['USB-C Hub','Laptop Stand','HDMI Cable','Wireless Charger','Phone
Case','Screen Protector','Laptop Sleeve','Cable Organizer','Mouse Pad XL','Stylus Pen'])[gs - 10]
 WHEN gs <= 28 THEN (ARRAY['Ergonomic Office Chair','Standing Desk','Bookshelf','Desk
Lamp','Monitor Arm','Footrest','Filing Cabinet','Acoustic Panel'])[gs - 20]
 WHEN gs <= 34 THEN (ARRAY['Cotton T-Shirt','Denim Jacket','Running
Shoes','Backpack','Sunglasses','Travel Duffel'])[gs - 28]
 ELSE (ARRAY['Coffee Maker','Air Fryer','Water Bottle Insulated','Electric
Kettle','Blender','Toaster'])[gs - 34]
 END AS product_name,
 CASE
 WHEN gs <= 10 THEN 'Electronics'
 WHEN gs <= 20 THEN 'Accessories'
 WHEN gs <= 28 THEN 'Furniture'
 WHEN gs <= 34 THEN 'Apparel'
 ELSE 'Home & Kitchen'
 END AS category,
 ROUND((500 + (gs * 375) + ((gs % 5) * 250))::NUMERIC, 2) AS price,
 20 + (gs * 4) AS stock
FROM generate_series(1, 40) AS gs;

-- 3. Seed 1,000 Orders across 2026
INSERT INTO Orders (order_id, customer_id, order_date, status, payment_method)
SELECT
 1000 + gs AS order_id,
 1 + (gs % 190) AS customer_id,
 DATE '2026-01-01' + ((gs * 11) % 345) AS order_date,
 CASE
 WHEN gs % 10 = 0 THEN 'Cancelled'
 WHEN gs % 17 = 0 THEN 'Pending'
 ELSE 'Completed'
 END AS status,
 (ARRAY['UPI','Credit Card','Debit Card','Net Banking','Cash on Delivery'])[1 + (gs % 5)] AS
payment_method
FROM generate_series(1, 1000) AS gs;

-- 4. Seed Order_Items (2 to 3 distinct items per order)
INSERT INTO Order_Items (order_item_id, order_id, product_id, quantity, unit_price)
WITH GeneratedItems AS (
 SELECT
 o.order_id,
 101 + ((o.order_id + item_num * 7) % 40) AS product_id,
 1 + ((o.order_id + item_num) % 3) AS quantity
 FROM Orders o
 CROSS JOIN generate_series(1, 3) AS item_num
 WHERE NOT (item_num = 3 AND o.order_id % 2 = 0)
)
SELECT
 ROW_NUMBER() OVER (ORDER BY gi.order_id, gi.product_id) AS order_item_id,
 gi.order_id,
 gi.product_id,
 gi.quantity,
 p.price AS unit_price
FROM GeneratedItems gi
JOIN Products p ON gi.product_id = p.product_id;

-- 5. Seed Payments matching exact Order totals
INSERT INTO Payments (payment_id, order_id, payment_date, amount, payment_status)
SELECT
 5000 + o.order_id AS payment_id,
 o.order_id,
 o.order_date AS payment_date,
 SUM(oi.quantity * oi.unit_price) AS amount,
 CASE
 WHEN o.status = 'Completed' THEN 'Paid'
 WHEN o.status = 'Cancelled' THEN 'Refunded'
 ELSE 'Failed'
 END AS payment_status
FROM Orders o
JOIN Order_Items oi ON o.order_id = oi.order_id
GROUP BY o.order_id, o.order_date, o.status;