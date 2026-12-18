-- ============================================================================
-- PROJECT: E-Commerce Sales & Customer Analytics (PostgreSQL)
-- FILE 1: schema.sql
-- PURPOSE: Creates tables, constraints, relationships, and performance indexes
-- ============================================================================
DROP TABLE IF EXISTS Payments CASCADE;
DROP TABLE IF EXISTS Order_Items CASCADE;
DROP TABLE IF EXISTS Orders CASCADE;
DROP TABLE IF EXISTS Products CASCADE;
DROP TABLE IF EXISTS Customers CASCADE;
CREATE TABLE Customers (
 customer_id INT PRIMARY KEY,
 name VARCHAR(100) NOT NULL,
 email VARCHAR(100) UNIQUE NOT NULL,
 city VARCHAR(50) NOT NULL,
 registration_date DATE NOT NULL
);
CREATE TABLE Products (
 product_id INT PRIMARY KEY,
 product_name VARCHAR(100) NOT NULL,
 category VARCHAR(50) NOT NULL,
 price DECIMAL(10, 2) NOT NULL CHECK (price > 0),
 stock INT NOT NULL CHECK (stock >= 0)
);
CREATE TABLE Orders (
 order_id INT PRIMARY KEY,
 customer_id INT NOT NULL,
 order_date DATE NOT NULL,
 status VARCHAR(20) NOT NULL CHECK (status IN ('Completed', 'Cancelled', 'Pending')),
 payment_method VARCHAR(30) NOT NULL CHECK (payment_method IN ('UPI', 'Credit Card', 'Debit Card',
'Net Banking', 'Cash on Delivery')),
 CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES Customers(customer_id) ON DELETE
CASCADE
);
CREATE TABLE Order_Items (
 order_item_id INT PRIMARY KEY,
 order_id INT NOT NULL,
 product_id INT NOT NULL,
 quantity INT NOT NULL CHECK (quantity > 0),
 unit_price DECIMAL(10, 2) NOT NULL CHECK (unit_price > 0),
 CONSTRAINT fk_items_order FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE,
 CONSTRAINT fk_items_product FOREIGN KEY (product_id) REFERENCES Products(product_id)
);
CREATE TABLE Payments (
 payment_id INT PRIMARY KEY,
 order_id INT NOT NULL,
 payment_date DATE NOT NULL,
 amount DECIMAL(10, 2) NOT NULL CHECK (amount > 0),
 payment_status VARCHAR(20) NOT NULL CHECK (payment_status IN ('Paid', 'Failed', 'Refunded')),
 CONSTRAINT fk_payments_order FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE
);
-- Performance Indexes
CREATE INDEX idx_orders_customer_id ON Orders(customer_id);
CREATE INDEX idx_orders_order_date ON Orders(order_date);
CREATE INDEX idx_orders_status ON Orders(status);
CREATE INDEX idx_order_items_order_id ON Order_Items(order_id);
CREATE INDEX idx_order_items_product_id ON Order_Items(product_id);
CREATE INDEX idx_payments_order_id ON Payments(order_id);